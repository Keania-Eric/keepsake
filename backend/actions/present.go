package actions

import (
	"context"
	"time"
	"uuid"

	"go.laravel.com/model"
	"go.laravel.com/storage"

	"app/models"
)

// BookJSON is the openapi Book.
type BookJSON struct {
	ID           uuid.UUID         `json:"id"`
	Status       models.BookStatus `json:"status"`
	Title        string            `json:"title"`
	Subtitle     *string           `json:"subtitle"`
	SpineText    *string           `json:"spine_text"`
	Format       string            `json:"format"`
	Cover        models.Cover      `json:"cover"`
	PhotoCount   int               `json:"photo_count"`
	PageCount    int64             `json:"page_count"`
	PrintReady   float64           `json:"print_ready"`
	CoverPhotoID *uuid.UUID        `json:"cover_photo_id"`
	Edition      *int64            `json:"edition"`
	EditedAt     time.Time         `json:"edited_at"`
	Revision     int64             `json:"revision"`
}

func PresentBook(ctx context.Context, book models.Book) (BookJSON, error) {
	count, err := model.Query[models.BookPhoto]().WhereEq("book_id", book.ID).Count(ctx)

	return BookJSON{
		ID: book.ID, Status: book.Status, Title: book.Title, Subtitle: book.Subtitle,
		SpineText: book.SpineText, Format: book.Format, Cover: book.Cover.V,
		PhotoCount: count, PageCount: book.PageCount, PrintReady: float64(book.PrintScore) / 100,
		CoverPhotoID: book.CoverPhotoID, Edition: book.Edition, EditedAt: book.EditedAt.UTC(),
		Revision: book.Revision,
	}, err
}

// PhotoJSON is the openapi Photo. URL is a signed link once uploaded.
type PhotoJSON struct {
	ID        uuid.UUID          `json:"id"`
	ClientRef string             `json:"client_ref"`
	TakenAt   *string            `json:"taken_at"`
	Width     int64              `json:"width"`
	Height    int64              `json:"height"`
	Status    models.PhotoStatus `json:"status"`
	URL       *string            `json:"url"`
}

func PresentPhoto(ctx context.Context, photo models.Photo) (PhotoJSON, error) {
	out := PhotoJSON{
		ID: photo.ID, ClientRef: photo.ClientRef, Width: photo.Width, Height: photo.Height, Status: photo.Status,
	}
	if t := photo.LocalTakenAt(); t != nil {
		s := t.Format(time.RFC3339)
		out.TakenAt = &s
	}
	if photo.Status == models.PhotoUploaded && photo.Path != nil {
		link, err := storage.TemporaryURL(ctx, *photo.Path, ViewLifetime)
		if err != nil {
			return out, err
		}
		out.URL = &link
	}

	return out, nil
}
