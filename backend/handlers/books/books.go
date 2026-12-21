// Package books serves the shelf, drafts and their pages (openapi paths/books.yaml).
package books

import (
	"slices"
	"strconv"
	"time"
	"uuid"

	"go.laravel.com/db"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
)

// Index lists the shelf (openapi: listBooks).
func Index(r *web.Request) *web.Response {
	books, err := actions.Shelf(r, *models.CurrentUser(r))
	if err != nil {
		return web.Fail(err)
	}
	out := make([]actions.BookJSON, len(books))
	for i, b := range books {
		if out[i], err = actions.PresentBook(r, b); err != nil {
			return web.Fail(err)
		}
	}

	return web.JSON(map[string]any{"books": out})
}

type NewDraft struct {
	Photos []PhotoInput `json:"photos"`
}

func (f *NewDraft) Rules() validation.Rules {
	return validation.For(f, rule.Field(&f.Photos, rule.Required, rule.Min(20), rule.Max(60)))
}

type PhotoInput struct {
	ClientRef string    `json:"client_ref"`
	TakenAt   *string   `json:"taken_at"`
	Width     int64     `json:"width"`
	Height    int64     `json:"height"`
	Location  *Location `json:"location"`
}

func (f *PhotoInput) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.ClientRef, rule.Required, rule.Max(255)),
		rule.Field(&f.TakenAt, rule.DateTime),
		rule.Field(&f.Width, rule.Required, rule.Min(1)),
		rule.Field(&f.Height, rule.Required, rule.Min(1)),
	)
}

type Location struct {
	Lat *float64 `json:"lat"`
	Lng *float64 `json:"lng"`
}

func (f *Location) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Lat, rule.Required, rule.Between(-90, 90)),
		rule.Field(&f.Lng, rule.Required, rule.Between(-180, 180)),
	)
}

// Store starts a draft from picked photos (openapi: startDraft).
func Store(r *web.Request) *web.Response {
	form, err := r.Validate[NewDraft]()
	if err != nil {
		return web.Fail(err)
	}
	inputs := make([]actions.PhotoInput, len(form.Photos))
	for i, p := range form.Photos {
		inputs[i] = actions.PhotoInput{ClientRef: p.ClientRef, Width: p.Width, Height: p.Height}
		if p.TakenAt != nil {
			t, err := time.Parse(time.RFC3339, *p.TakenAt)
			if err != nil {
				return web.Invalid("photos."+strconv.Itoa(i)+".taken_at", "Send a date and time with a UTC offset.")
			}
			inputs[i].TakenAt = &t
		}
		if p.Location != nil {
			inputs[i].Lat, inputs[i].Lng = p.Location.Lat, p.Location.Lng
		}
	}

	book, photos, err := actions.StartDraft(r, *models.CurrentUser(r), inputs)
	if err != nil {
		return web.Fail(err)
	}
	out := map[string]any{}
	if out["book"], err = actions.PresentBook(r, book); err != nil {
		return web.Fail(err)
	}
	list := make([]actions.PhotoJSON, len(photos))
	for i, p := range photos {
		if list[i], err = actions.PresentPhoto(r, p); err != nil {
			return web.Fail(err)
		}
	}
	out["photos"] = list

	return web.Created(out)
}

type Changes struct {
	Title     validation.Sometimes[string]  `json:"title"`
	Subtitle  validation.Sometimes[*string] `json:"subtitle"`
	SpineText validation.Sometimes[*string] `json:"spine_text"`
	Format    validation.Sometimes[string]  `json:"format"`
	Cover     *Cover                        `json:"cover"`
}

func (f *Changes) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Title, rule.Required, rule.Max(60)),
		rule.Field(&f.Subtitle, rule.Max(60)),
		rule.Field(&f.SpineText, rule.Max(40)),
		rule.Field(&f.Format, rule.Required, rule.In("softcover", "hardcover")),
	)
}

type Cover struct {
	Template    string  `json:"template"`
	WrapMode    string  `json:"wrap_mode"`
	Shade       string  `json:"shade"`
	Type        string  `json:"type"`
	WrapPhotoID *string `json:"wrap_photo_id"`
}

func (f *Cover) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Template, rule.Required, rule.In("linen", "petal", "bold_shapes", "pressed_bloom", "photo_wrap")),
		rule.Field(&f.WrapMode, rule.Required, rule.In("full_photo", "above_title")),
		rule.Field(&f.Shade, rule.Required, rule.In("sand", "terracotta", "espresso", "sage", "charcoal")),
		rule.Field(&f.Type, rule.Required, rule.In("editorial", "classic", "quiet")),
		rule.Field(&f.WrapPhotoID, rule.UUID),
	)
}

// Update changes a draft's title, subtitle, spine text, cover or format (openapi: updateBook).
func Update(r *web.Request) *web.Response {
	book, err := actions.OwnBook(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	form, err := r.Validate[Changes]()
	if err != nil {
		return web.Fail(err)
	}

	changes := db.Values{}
	if form.Title.Present {
		changes["title"] = form.Title.Value
	}
	if form.Subtitle.Present {
		changes["subtitle"] = form.Subtitle.Value
	}
	if form.SpineText.Present {
		changes["spine_text"] = form.SpineText.Value
	}
	if form.Format.Present {
		changes["format"] = form.Format.Value
	}
	if form.Cover != nil {
		cover := models.Cover{Template: form.Cover.Template, WrapMode: form.Cover.WrapMode, Shade: form.Cover.Shade, Type: form.Cover.Type}
		if id := form.Cover.WrapPhotoID; id != nil {
			photo, ok, err := bookPhoto(r, book, *id)
			if err != nil {
				return web.Fail(err)
			}
			if !ok {
				return web.Invalid("cover.wrap_photo_id", "Pick a photo from this book.")
			}
			cover.WrapPhotoID = &photo
		}
		changes["cover"] = db.NewJSON(cover)
	}
	if len(changes) == 0 {
		return web.Invalid("title", "Send at least one change.")
	}

	err = actions.UpdateBook(r, &book, changes, nil)

	return respond(r, book, err)
}

// Destroy deletes a draft (openapi: deleteDraft).
func Destroy(r *web.Request) *web.Response {
	book, err := actions.OwnBook(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	paths, err := actions.DeleteDraft(r, book)
	if err != nil {
		return apierrors.Fail(err)
	}
	actions.DeleteFiles(r, paths)

	return web.NoContent()
}

func respond(r *web.Request, book models.Book, err error) *web.Response {
	if err != nil {
		return apierrors.Fail(err)
	}
	out, err := actions.PresentBook(r, book)
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(out)
}

// bookPhoto parses id and reports whether it's one of book's photos.
func bookPhoto(r *web.Request, book models.Book, id string) (uuid.UUID, bool, error) {
	key, err := uuid.Parse(id)
	if err != nil {
		return key, false, nil
	}
	photos, err := actions.PhotosOf(r, book)

	return key, slices.ContainsFunc(photos, func(p models.Photo) bool { return p.ID == key }), err
}
