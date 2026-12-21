package actions

import (
	"context"
	"io"
	"uuid"

	"go.laravel.com/storage"

	"app/models"
	"app/support/printfiles"
)

// Print files the bindery downloads: every page laid out as the customer
// left it, and the front cover.
const (
	PrintPages = "pages"
	PrintCover = "cover"
)

// WritePrintFile streams one of the job's print files as a PDF.
func WritePrintFile(ctx context.Context, w io.Writer, job Job, file string) error {
	pdf := printfiles.NewPDF(w)
	title, subtitle := job.Book.Title, deref(job.Book.Subtitle)
	switch file {
	case PrintCover:
		var photo *printfiles.Photo
		if job.Book.Cover.V.Template == "photo_wrap" {
			id := job.Book.CoverPhotoID
			if wrap := job.Book.Cover.V.WrapPhotoID; wrap != nil {
				id = wrap
			}
			if id != nil {
				var err error
				if photo, err = job.decoded(ctx, *id); err != nil {
					return err
				}
			}
		}
		if err := pdf.AddPage(printfiles.RenderCover(job.Book.Cover.V, title, subtitle, photo)); err != nil {
			return err
		}
	default:
		for _, s := range job.spreads {
			for _, page := range []models.Page{s.Left, s.Right} {
				photos := make([]*printfiles.PagePhoto, len(page.Slots))
				for i, slot := range page.Slots {
					if slot == nil {
						continue
					}
					photo, err := job.decoded(ctx, slot.PhotoID)
					if err != nil {
						return err
					}
					photos[i] = &printfiles.PagePhoto{Photo: photo, Adjust: slot.Adjust}
				}
				if err := pdf.AddPage(printfiles.RenderPage(page, photos, title, subtitle)); err != nil {
					return err
				}
			}
		}
	}

	return pdf.Close()
}

// decoded is a photo ready to draw, or nil when it's missing or a format
// the server can't open (HEIC): its frame prints grey and the job sheet
// already says to place it by hand.
func (job Job) decoded(ctx context.Context, id uuid.UUID) (*printfiles.Photo, error) {
	p, ok := job.photos[id]
	if !ok || p.Status != models.PhotoUploaded || p.Path == nil || !printfiles.Decodable(deref(p.ContentType)) {
		return nil, nil
	}
	data, err := storage.GetWithLimit(ctx, *p.Path, MaxPhotoBytes)
	if err != nil {
		return nil, err
	}
	photo, err := printfiles.Decode(data)

	return &photo, err
}
