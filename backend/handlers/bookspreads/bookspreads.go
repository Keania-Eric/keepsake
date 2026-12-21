// Package bookspreads serves a book's pages (openapi: listSpreads, saveSpreads).
package bookspreads

import (
	"fmt"
	"uuid"

	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
	"app/support/bookmaker"
)

// Show returns the pages (openapi: listSpreads).
func Show(r *web.Request) *web.Response {
	book, err := actions.OwnBook(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	spreads, _, err := actions.Spreads(r, book)
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(map[string]any{"revision": book.Revision, "spreads": spreads})
}

type SpreadsForm struct {
	Revision int64        `json:"revision"`
	Spreads  []SpreadForm `json:"spreads"`
}

func (f *SpreadsForm) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Revision, rule.Required, rule.Min(1)),
		rule.Field(&f.Spreads, rule.Required, rule.Min(bookmaker.MinPages/2), rule.Max(bookmaker.MaxPages/2)),
	)
}

type SpreadForm struct {
	Chapter string   `json:"chapter"`
	Left    PageForm `json:"left"`
	Right   PageForm `json:"right"`
}

func (f *SpreadForm) Rules() validation.Rules {
	return validation.For(f, rule.Field(&f.Chapter, rule.Max(80)))
}

type PageForm struct {
	Layout       string        `json:"layout"`
	Slots        []*PlacedForm `json:"slots"`
	Caption      string        `json:"caption"`
	Place        string        `json:"place"`
	Style        string        `json:"style"`
	Heading      string        `json:"heading"`
	SoftAccepted bool          `json:"soft_accepted"`
}

func (f *PageForm) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Layout, rule.Required, rule.In("title", "full_bleed", "gallery", "pair", "grid", "text")),
		rule.Field(&f.Slots, rule.Max(4)),
		rule.Field(&f.Caption, rule.Max(280)),
		rule.Field(&f.Place, rule.Required, rule.In("below", "beside", "on_photo")),
		rule.Field(&f.Style, rule.Required, rule.In("serif_italic", "clean_sans", "handwritten")),
		rule.Field(&f.Heading, rule.Max(80)),
	)
}

type PlacedForm struct {
	PhotoID string     `json:"photo_id"`
	Adjust  AdjustForm `json:"adjust"`
}

func (f *PlacedForm) Rules() validation.Rules {
	return validation.For(f, rule.Field(&f.PhotoID, rule.Required, rule.UUID))
}

type AdjustForm struct {
	Zoom         float64 `json:"zoom"`
	OffsetX      float64 `json:"offset_x"`
	OffsetY      float64 `json:"offset_y"`
	QuarterTurns int     `json:"quarter_turns"`
	Flipped      bool    `json:"flipped"`
	Fit          bool    `json:"fit"`
}

func (f *AdjustForm) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Zoom, rule.Between(1, 3)),
		rule.Field(&f.OffsetX, rule.Between(-1, 1)),
		rule.Field(&f.OffsetY, rule.Between(-1, 1)),
		rule.Field(&f.QuarterTurns, rule.Between(0, 3)),
	)
}

// Update replaces the pages if the book is still at the sent revision
// (openapi: saveSpreads). Spreads are renumbered and soft flags recomputed.
func Update(r *web.Request) *web.Response {
	book, err := actions.OwnBook(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	form, err := r.Validate[SpreadsForm]()
	if err != nil {
		return web.Fail(err)
	}
	photos, err := actions.PhotosOf(r, book)
	if err != nil {
		return web.Fail(err)
	}
	inBook := map[uuid.UUID]bool{}
	for _, p := range photos {
		inBook[p.ID] = true
	}

	var errs validation.Errors
	spreads := make([]models.Spread, len(form.Spreads))
	for i, s := range form.Spreads {
		spreads[i] = models.Spread{Number: 2*i + 1, Chapter: s.Chapter}
		for side, page := range map[string]PageForm{"left": s.Left, "right": s.Right} {
			field := fmt.Sprintf("spreads.%d.%s", i, side)
			out, ok := toPage(page, inBook, field, &errs)
			if !ok {
				continue
			}
			if side == "left" {
				spreads[i].Left = out
			} else {
				spreads[i].Right = out
			}
		}
	}
	if len(errs) > 0 {
		return web.InvalidErrors(errs)
	}

	book.Revision = form.Revision
	if err := actions.UpdateBook(r, &book, map[string]any{}, spreads); err != nil {
		return apierrors.Fail(err)
	}

	return Show(r)
}

func toPage(f PageForm, inBook map[uuid.UUID]bool, field string, errs *validation.Errors) (models.Page, bool) {
	if want := bookmaker.Slots[f.Layout]; len(f.Slots) != want {
		errs.Add(field+".slots", fmt.Sprintf("A %s page has %d photo slots.", f.Layout, want))
		return models.Page{}, false
	}
	page := bookmaker.NewPage(f.Layout, nil)
	page.Caption, page.Place, page.Style, page.Heading, page.SoftAccepted = f.Caption, f.Place, f.Style, f.Heading, f.SoftAccepted
	for j, s := range f.Slots {
		if s == nil {
			page.Slots = append(page.Slots, nil)
			continue
		}
		id, err := uuid.Parse(s.PhotoID)
		if err != nil || !inBook[id] {
			errs.Add(fmt.Sprintf("%s.slots.%d.photo_id", field, j), "Pick a photo from this book.")
			return models.Page{}, false
		}
		a := s.Adjust
		page.Slots = append(page.Slots, &models.Placed{PhotoID: id, Adjust: models.Adjust{
			Zoom: max(a.Zoom, 1), OffsetX: a.OffsetX, OffsetY: a.OffsetY,
			QuarterTurns: a.QuarterTurns, Flipped: a.Flipped, Fit: a.Fit,
		}})
	}

	return page, true
}
