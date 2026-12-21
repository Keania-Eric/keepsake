package actions

import (
	"context"
	"errors"
	"slices"
	"time"
	"unicode/utf8"
	"uuid"

	"go.laravel.com/date"
	"go.laravel.com/db"
	"go.laravel.com/model"

	"app/models"
	"app/support/bookmaker"
)

var (
	ErrNotFound = errors.New("not found")
	ErrNotDraft = errors.New("this book has been ordered and can't be changed")
	ErrStale    = errors.New("this book changed on another device")
)

// OwnBook loads one of user's books by its route id; anyone else's is ErrNotFound.
func OwnBook(ctx context.Context, user models.User, id string) (models.Book, error) {
	key, err := uuid.Parse(id)
	if err != nil {
		return models.Book{}, ErrNotFound
	}
	book, err := model.Query[models.Book]().WhereEq("id", key).WhereEq("user_id", user.ID).First(ctx)
	if db.IsNotFound(err) {
		return book, ErrNotFound
	}

	return book, err
}

// Shelf lists user's books: ordered and delivered first, then drafts, oldest first (02).
func Shelf(ctx context.Context, user models.User) ([]models.Book, error) {
	books, err := model.Query[models.Book]().WhereEq("user_id", user.ID).OrderBy("created_at").Get(ctx)
	slices.SortStableFunc(books, func(a, b models.Book) int {
		return boolInt(a.Status == models.BookDraft) - boolInt(b.Status == models.BookDraft)
	})

	return books, err
}

// CurrentDraft is user's newest draft, or ErrNotFound.
func CurrentDraft(ctx context.Context, user models.User) (models.Book, error) {
	book, err := model.Query[models.Book]().
		WhereEq("user_id", user.ID).WhereEq("status", models.BookDraft).
		OrderByDesc("created_at").First(ctx)
	if db.IsNotFound(err) {
		return book, ErrNotFound
	}

	return book, err
}

type PhotoInput struct {
	ClientRef string
	TakenAt   *time.Time // with the camera's UTC offset
	Width     int64
	Height    int64
	Lat, Lng  *float64
}

// StartDraft makes a draft from picked photos (03 → 04) and lays it out.
func StartDraft(ctx context.Context, user models.User, inputs []PhotoInput) (models.Book, []models.Photo, error) {
	var book models.Book
	photos := make([]models.Photo, len(inputs))
	for i, in := range inputs {
		photos[i] = models.Photo{
			UserID: user.ID, ClientRef: in.ClientRef, Width: in.Width, Height: in.Height,
			Lat: in.Lat, Lng: in.Lng, Status: models.PhotoPending,
		}
		if in.TakenAt != nil {
			utc, offset := in.TakenAt.UTC(), in.TakenAt.Format("-07:00")
			photos[i].TakenAt, photos[i].TakenOffset = &utc, &offset
		}
	}

	err := db.Transaction(ctx, func(ctx context.Context) error {
		if err := model.CreateMany(ctx, photos); err != nil {
			return err
		}
		pics := Pics(photos)
		cover := photos[0].ID
		pages := bookmaker.PagesFor(len(photos))
		spreads := bookmaker.Layout(pics, cover, pages)
		bookmaker.MarkSoft(spreads, byID(pics))
		book = models.Book{
			UserID: user.ID, Status: models.BookDraft, Title: bookmaker.Untitled, Format: "hardcover",
			Cover:        db.NewJSON(models.Cover{Template: "linen", WrapMode: "full_photo", Shade: "espresso", Type: "editorial"}),
			CoverPhotoID: &cover, PageCount: int64(pages), Revision: 1,
			PrintScore: int64(bookmaker.Check(pics, spreads, nil).Score),
			Spreads:    db.NewJSON(spreads), EditedAt: date.Now(ctx),
		}
		if err := model.Create(ctx, &book); err != nil {
			return err
		}

		return linkPhotos(ctx, book.ID, photos)
	})

	return book, photos, err
}

func linkPhotos(ctx context.Context, book uuid.UUID, photos []models.Photo) error {
	links := make([]models.BookPhoto, len(photos))
	for i, p := range photos {
		links[i] = models.BookPhoto{BookID: book, PhotoID: p.ID, Position: int64(i)}
	}

	return model.InsertMany(ctx, links)
}

// PhotosOf lists a book's photos in picked order.
func PhotosOf(ctx context.Context, book models.Book) ([]models.Photo, error) {
	ids, err := model.Query[models.BookPhoto]().WhereEq("book_id", book.ID).OrderBy("position").Pluck[uuid.UUID](ctx, "photo_id")
	if err != nil {
		return nil, err
	}
	photos, err := model.Query[models.Photo]().WhereIn("id", ids).Get(ctx)
	slices.SortFunc(photos, func(a, b models.Photo) int {
		return slices.Index(ids, a.ID) - slices.Index(ids, b.ID)
	})

	return photos, err
}

func Pics(photos []models.Photo) []bookmaker.Pic {
	pics := make([]bookmaker.Pic, len(photos))
	for i, p := range photos {
		pics[i] = bookmaker.Pic{ID: p.ID, Taken: p.LocalTakenAt(), Width: p.Width, Height: p.Height}
	}

	return pics
}

func byID(pics []bookmaker.Pic) map[uuid.UUID]bookmaker.Pic {
	out := make(map[uuid.UUID]bookmaker.Pic, len(pics))
	for _, p := range pics {
		out[p.ID] = p
	}

	return out
}

// Spreads returns a book's spreads with fresh Soft flags, and its pics.
func Spreads(ctx context.Context, book models.Book) ([]models.Spread, []bookmaker.Pic, error) {
	photos, err := PhotosOf(ctx, book)
	if err != nil {
		return nil, nil, err
	}
	pics := Pics(photos)
	spreads := book.Spreads.V
	bookmaker.MarkSoft(spreads, byID(pics))

	return spreads, pics, nil
}

// UpdateBook applies changes to a draft, bumping its revision, only if the
// book is still at book.Revision (else ErrStale). spreads, when not nil,
// replaces the layout and resets the page count.
func UpdateBook(ctx context.Context, book *models.Book, changes db.Values, spreads []models.Spread) error {
	if book.Status != models.BookDraft {
		return ErrNotDraft
	}
	if spreads != nil {
		changes["spreads"] = db.NewJSON(spreads)
		changes["page_count"] = 2 * len(spreads)
	}
	changes["revision"] = book.Revision + 1
	changes["edited_at"] = date.Now(ctx)

	return db.Transaction(ctx, func(ctx context.Context) error {
		n, err := model.Query[models.Book]().WhereEq("id", book.ID).WhereEq("revision", book.Revision).Update(ctx, changes)
		if err != nil {
			return err
		}
		if n == 0 {
			return ErrStale
		}
		if *book, err = model.Find[models.Book](ctx, book.ID); err != nil {
			return err
		}
		laid, pics, err := Spreads(ctx, *book)
		if err != nil {
			return err
		}
		score := int64(bookmaker.Check(pics, laid, book.SpineText).Score)
		if score == book.PrintScore {
			return nil
		}
		book.PrintScore = score
		_, err = model.Query[models.Book]().WhereEq("id", book.ID).Update(ctx, db.Values{"print_score": score})

		return err
	})
}

// Duplicate copies book into a new draft that shares its photos (06a).
func Duplicate(ctx context.Context, book models.Book) (models.Book, error) {
	title := book.Title + " (copy)"
	for utf8.RuneCountInString(title) > 60 {
		_, size := utf8.DecodeLastRuneInString(book.Title)
		book.Title = book.Title[:len(book.Title)-size]
		title = book.Title + " (copy)"
	}
	copied := book
	copied.ID, copied.Title, copied.Status, copied.Edition = uuid.UUID{}, title, models.BookDraft, nil
	copied.Revision, copied.EditedAt = 1, date.Now(ctx)

	err := db.Transaction(ctx, func(ctx context.Context) error {
		photos, err := PhotosOf(ctx, book)
		if err != nil {
			return err
		}
		if err := model.Create(ctx, &copied); err != nil {
			return err
		}

		return linkPhotos(ctx, copied.ID, photos)
	})

	return copied, err
}

// DeleteDraft deletes a draft and the photos no other book uses. It returns
// the storage paths of uploaded photos to delete once the transaction commits.
func DeleteDraft(ctx context.Context, book models.Book) ([]string, error) {
	if book.Status != models.BookDraft {
		return nil, ErrNotDraft
	}
	var paths []string
	err := db.Transaction(ctx, func(ctx context.Context) error {
		photos, err := PhotosOf(ctx, book)
		if err != nil {
			return err
		}
		if err := model.Delete(ctx, &book); err != nil {
			return err
		}
		ids := make([]uuid.UUID, len(photos))
		for i, p := range photos {
			ids[i] = p.ID
		}
		shared, err := model.Query[models.BookPhoto]().WhereIn("photo_id", ids).Pluck[uuid.UUID](ctx, "photo_id")
		if err != nil {
			return err
		}
		var orphans []uuid.UUID
		for _, p := range photos {
			if !slices.Contains(shared, p.ID) {
				orphans = append(orphans, p.ID)
				if p.Path != nil {
					paths = append(paths, *p.Path)
				}
			}
		}
		_, err = model.Query[models.Photo]().WhereIn("id", orphans).Delete(ctx)

		return err
	})

	return paths, err
}

func boolInt(b bool) int {
	if b {
		return 1
	}

	return 0
}

// BookPics loads one of user's books and what the bookmaker needs of its photos.
func BookPics(ctx context.Context, user models.User, id string) (models.Book, []bookmaker.Pic, error) {
	book, err := OwnBook(ctx, user, id)
	if err != nil {
		return book, nil, err
	}
	photos, err := PhotosOf(ctx, book)

	return book, Pics(photos), err
}
