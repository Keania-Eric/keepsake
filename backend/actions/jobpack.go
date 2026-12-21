package actions

import (
	"archive/zip"
	"context"
	"fmt"
	"io"
	"strings"
	"time"
	"uuid"

	"go.laravel.com/model"
	"go.laravel.com/storage"

	"app/models"
	"app/support/printfiles"
)

// Job is what the bindery needs to make an order: every page in order, the
// files to print and what to check first.
type Job struct {
	Order    models.Order
	Book     models.Book
	Customer models.User
	Pages    []JobPage
	Cover    []JobFile
	Warnings []string
	spreads  []models.Spread
	photos   map[uuid.UUID]models.Photo
}

type JobPage struct {
	Number  int       `json:"number"`
	Chapter string    `json:"chapter"`
	Layout  string    `json:"layout"`
	Heading string    `json:"heading"`
	Caption string    `json:"caption"`
	Place   string    `json:"place"`
	Style   string    `json:"style"`
	Photos  []JobFile `json:"photos"`
	Empty   int       `json:"empty"`
}

// JobFile is one photo the bindery prints, named for where it goes.
type JobFile struct {
	Name       string        `json:"name"`
	Soft       bool          `json:"soft"`
	KeptAnyway bool          `json:"keptAnyway"`
	ByHand     bool          `json:"byHand"`
	Adjust     models.Adjust `json:"adjust"`
	Missing    bool          `json:"missing"`
	layout     string
	photo      models.Photo
}

// LoadJob gathers a paid order's job. Unpaid orders have no job (ErrNotFound).
func LoadJob(ctx context.Context, order models.Order) (Job, error) {
	if order.Status != models.OrderPaid {
		return Job{}, ErrNotFound
	}
	book, err := model.Find[models.Book](ctx, order.BookID)
	if err != nil {
		return Job{}, err
	}
	customer, err := model.Find[models.User](ctx, order.UserID)
	if err != nil {
		return Job{}, err
	}
	spreads, _, err := Spreads(ctx, book)
	if err != nil {
		return Job{}, err
	}
	photos, err := PhotosOf(ctx, book)
	if err != nil {
		return Job{}, err
	}
	byID := map[uuid.UUID]models.Photo{}
	for _, p := range photos {
		byID[p.ID] = p
	}

	job := Job{Order: order, Book: book, Customer: customer, spreads: spreads, photos: byID}
	file := func(name string, p models.Photo, layout string) JobFile {
		f := JobFile{Name: name, photo: p, layout: layout}
		f.Missing = p.Status != models.PhotoUploaded || p.Path == nil
		f.ByHand = !f.Missing && layout != "" && !printfiles.Decodable(deref(p.ContentType))

		return f
	}
	for si, s := range spreads {
		for i, page := range []models.Page{s.Left, s.Right} {
			n := 2*si + 1 + i
			jp := JobPage{
				Number: n, Chapter: s.Chapter, Layout: page.Layout, Heading: page.Heading,
				Caption: page.Caption, Place: page.Place, Style: page.Style, Photos: []JobFile{},
			}
			for k, slot := range page.Slots {
				if slot == nil {
					jp.Empty++
					job.Warnings = append(job.Warnings, fmt.Sprintf("Page %d has an empty photo slot.", n))
					continue
				}
				f := file(fmt.Sprintf("page-%03d-%c", n, 'a'+k), byID[slot.PhotoID], page.Layout)
				f.Adjust, f.Soft, f.KeptAnyway = slot.Adjust, slot.Soft, slot.Soft && page.SoftAccepted
				jp.Photos = append(jp.Photos, f)
				job.Warnings = append(job.Warnings, f.warnings(n)...)
			}
			job.Pages = append(job.Pages, jp)
		}
	}
	if book.CoverPhotoID != nil {
		job.Cover = append(job.Cover, file("cover-photo", byID[*book.CoverPhotoID], ""))
	}
	if id := book.Cover.V.WrapPhotoID; id != nil {
		job.Cover = append(job.Cover, file("wrap-photo", byID[*id], ""))
	}
	for _, f := range job.Cover {
		if f.Missing {
			job.Warnings = append(job.Warnings, "The "+strings.ReplaceAll(f.Name, "-", " ")+" isn't in the photos.")
		}
	}
	if _, ok := printfiles.ArtTemplates[book.Cover.V.Template]; ok {
		job.Warnings = append(job.Warnings, "The cover art is screen resolution (about 77 DPI): it may print soft.")
	}
	if book.SpineText == nil || strings.TrimSpace(*book.SpineText) == "" {
		job.Warnings = append(job.Warnings, "No spine text: leave the spine blank.")
	}

	return job, nil
}

func (f JobFile) warnings(page int) []string {
	var out []string
	switch {
	case f.Missing:
		out = append(out, fmt.Sprintf("Page %d: %s isn't in the photos.", page, f.Name))
	case f.ByHand:
		out = append(out, fmt.Sprintf("Page %d: %s is a HEIC photo; crop it by hand.", page, f.Name))
	}
	if f.KeptAnyway {
		out = append(out, fmt.Sprintf("Page %d: %s may print soft; the customer kept it.", page, f.Name))
	} else if f.Soft {
		out = append(out, fmt.Sprintf("Page %d: %s may print soft.", page, f.Name))
	}

	return out
}

// WritePhotos streams the job's photos as a zip: pages/ cropped for print
// in page order, crop-by-hand/ for photos the server can't open, cover/ and
// originals/ as uploaded. A photo that can't be read is left out; the job
// sheet already warns about missing ones.
func WritePhotos(ctx context.Context, w io.Writer, job Job) error {
	z := zip.NewWriter(w)
	now := time.Now()
	add := func(name string, write func(io.Writer) error) error {
		out, err := z.CreateHeader(&zip.FileHeader{Name: name, Method: zip.Store, Modified: now})
		if err != nil {
			return err
		}

		return write(out)
	}
	original := func(dir string, f JobFile) error {
		if f.Missing {
			return nil
		}
		data, err := storage.GetWithLimit(ctx, *f.photo.Path, MaxPhotoBytes)
		if err != nil {
			return err
		}

		return add(dir+f.Name+"."+extensions[deref(f.photo.ContentType)], func(w io.Writer) error {
			_, err := w.Write(data)
			return err
		})
	}
	for _, page := range job.Pages {
		for _, f := range page.Photos {
			if f.Missing {
				continue
			}
			if f.ByHand {
				if err := original("crop-by-hand/", f); err != nil {
					return err
				}
				continue
			}
			data, err := storage.GetWithLimit(ctx, *f.photo.Path, MaxPhotoBytes)
			if err != nil {
				return err
			}
			photo, err := printfiles.Decode(data)
			if err != nil {
				return err
			}
			size, _ := printfiles.SlotSize(f.layout)
			cropped := printfiles.Crop(photo, size, f.Adjust)
			if err := add("pages/"+f.Name+".jpg", func(w io.Writer) error { return printfiles.WriteJPEG(w, cropped) }); err != nil {
				return err
			}
			if err := add("originals/"+f.Name+"."+extensions[deref(f.photo.ContentType)], func(w io.Writer) error {
				_, err := w.Write(data)
				return err
			}); err != nil {
				return err
			}
		}
	}
	for _, f := range job.Cover {
		if err := original("cover/", f); err != nil {
			return err
		}
	}

	return z.Close()
}

func deref(s *string) string {
	if s == nil {
		return ""
	}

	return *s
}
