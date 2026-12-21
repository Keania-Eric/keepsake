package bookmaker

import (
	"strings"
	"uuid"

	"app/models"
)

// Page layouts and how many photos each holds (openapi Page.layout).
var Slots = map[string]int{
	"title": 0, "full_bleed": 1, "gallery": 1, "pair": 2, "grid": 4, "text": 0,
}

// OpeningChapter is the eyebrow over spread 1, as the app shows it (09).
const OpeningChapter = "OPENING SPREAD · TITLE PAGE"

// Layout lays a new book out (09): the title page opposite the cover photo,
// then every other photo in date order, one to a page. When there are more
// photos than pages, evenly spaced pages take a pair (then a grid); when
// there are fewer, the last pages get an empty slot to fill or remove (10f).
func Layout(pics []Pic, cover uuid.UUID, pages int) []models.Spread {
	byID := map[uuid.UUID]Pic{}
	for _, p := range pics {
		byID[p.ID] = p
	}
	chapterOf := map[uuid.UUID]string{}
	for _, c := range Chapters(pics) {
		for _, id := range c.Photos {
			chapterOf[id] = strings.ToUpper(c.Title)
		}
	}

	var rest []Pic
	for _, p := range Chronological(pics) {
		if p.ID != cover {
			rest = append(rest, p)
		}
	}
	counts := spreadOut(len(rest), max(pages-2, 0))

	spreads := []models.Spread{{
		Number:  1,
		Chapter: OpeningChapter,
		Left:    NewPage("title", nil),
		Right:   NewPage("gallery", []*models.Placed{place(cover)}),
	}}
	next, chapter := 0, OpeningChapter
	fill := func(n int) models.Page {
		if n == 0 {
			return NewPage("gallery", []*models.Placed{nil})
		}
		slots := make([]*models.Placed, Slots[layoutFor(n, Pic{})])
		for i := range slots {
			if next < len(rest) {
				slots[i] = place(rest[next].ID)
				next++
			}
		}
		layout := layoutFor(n, byID[slots[0].PhotoID])
		if c, ok := chapterOf[slots[0].PhotoID]; ok {
			chapter = c
		}

		return NewPage(layout, slots)
	}
	for i := 0; i+1 < len(counts); i += 2 {
		left := fill(counts[i])
		eyebrow := chapter
		right := fill(counts[i+1])
		spreads = append(spreads, models.Spread{Number: i + 3, Chapter: eyebrow, Left: left, Right: right})
	}

	return spreads
}

// NewPage is a page with the app's defaults (09): caption below, serif italic.
func NewPage(layout string, slots []*models.Placed) models.Page {
	if slots == nil {
		slots = []*models.Placed{}
	}

	return models.Page{Layout: layout, Slots: slots, Place: "below", Style: "serif_italic"}
}

func place(id uuid.UUID) *models.Placed {
	return &models.Placed{PhotoID: id, Adjust: models.Adjust{Zoom: 1}}
}

// layoutFor picks a single photo's layout by its shape: landscape shots sit
// in the gallery frame, the rest fill the page.
func layoutFor(n int, p Pic) string {
	switch n {
	case 1:
		if p.Width*100 > p.Height*115 {
			return "gallery"
		}
		return "full_bleed"
	case 2:
		return "pair"
	default:
		return "grid"
	}
}

// spreadOut gives each of n pages a photo count (0, 1, 2 or 4) adding up to
// photos where it fits, upgrading evenly spaced pages first.
func spreadOut(photos, n int) []int {
	counts := make([]int, n)
	for i := range min(photos, n) {
		counts[i] = 1
	}
	extra := photos - n
	for _, step := range []struct{ from, to int }{{1, 2}, {2, 4}} {
		gain := step.to - step.from
		for extra > 0 {
			var open []int
			for i, c := range counts {
				if c == step.from {
					open = append(open, i)
				}
			}
			if len(open) == 0 {
				break
			}
			take := min((extra+gain-1)/gain, len(open))
			for k := range take {
				counts[open[k*len(open)/take]] = step.to
			}
			extra -= take * gain
		}
	}

	return counts
}
