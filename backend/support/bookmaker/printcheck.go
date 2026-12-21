package bookmaker

import (
	"strings"
	"uuid"

	"app/models"
)

// Print size. The designs don't give one; 8 in square pages match the
// editor's 179 × 178 page (logged in mobile/docs/DECISIONS.md).
const (
	pageInches = 8.0
	pagePoints = 179.0
	minDPI     = 250 // Design Guide's print warning
)

// slotPoints is each layout's photo slot in editor points (app_page.dart).
var slotPoints = map[string][2]float64{
	"full_bleed": {179, 178},
	"gallery":    {137, 110},
	"pair":       {73, 96},
	"grid":       {73, 72},
}

// SlotInches is the printed size of a layout's photo slot.
func SlotInches(layout string) (w, h float64, ok bool) {
	slot, ok := slotPoints[layout]

	return slot[0] / pagePoints * pageInches, slot[1] / pagePoints * pageInches, ok
}

// Soft reports whether p prints under 250 DPI in a slot of layout, with its crop.
func Soft(p Pic, layout string, a models.Adjust) bool {
	sw, sh, ok := SlotInches(layout)
	if !ok || p.Width <= 0 || p.Height <= 0 {
		return false
	}
	w, h := float64(p.Width), float64(p.Height)
	if a.QuarterTurns%2 == 1 {
		w, h = h, w
	}
	dpi := min(w/sw, h/sh) // fill: the photo's short side covers the slot
	if a.Fit {
		dpi = max(w/sw, h/sh)
	}

	return dpi/max(a.Zoom, 1) < minDPI
}

// MarkSoft sets every placed photo's Soft flag.
func MarkSoft(spreads []models.Spread, pics map[uuid.UUID]Pic) {
	for i := range spreads {
		for _, page := range []*models.Page{&spreads[i].Left, &spreads[i].Right} {
			for _, s := range page.Slots {
				if s != nil {
					s.Soft = Soft(pics[s.PhotoID], page.Layout, s.Adjust)
				}
			}
		}
	}
}

type StripSpread struct {
	Left    uuid.UUID `json:"left_photo_id"`
	Right   uuid.UUID `json:"right_photo_id"`
	Flagged bool      `json:"flagged"`
}

type PrintCheck struct {
	Score          int           `json:"score"`
	PhotoCount     int           `json:"photo_count"`
	PageCount      int           `json:"page_count"`
	ChapterCount   int           `json:"chapter_count"`
	BlurryCount    int           `json:"blurry_count"`
	EmptySlots     int           `json:"empty_slots"`
	NeedsSpineText bool          `json:"needs_spine_text"`
	Spreads        []StripSpread `json:"spreads"`
}

// Check scores a book for print (06). Each soft photo costs 2 points unless
// its page's warning was kept anyway (09g), each empty photo frame 2 (it
// prints blank, and the book can't be ordered with one); a missing spine
// text costs 4, as the app's mock scored it. Spreads must already have
// their Soft flags.
func Check(pics []Pic, spreads []models.Spread, spineText *string) PrintCheck {
	blurry := map[uuid.UUID]bool{}
	empty := 0
	for _, s := range spreads {
		for _, page := range []models.Page{s.Left, s.Right} {
			for _, slot := range page.Slots {
				if slot == nil {
					empty++
				}
				if slot != nil && slot.Soft && !page.SoftAccepted {
					blurry[slot.PhotoID] = true
				}
			}
		}
	}
	chapters := Chapters(pics)
	strip := []StripSpread{}
	for _, c := range chapters {
		if len(c.Photos) >= 2 {
			l, r := c.Photos[0], c.Photos[1]
			strip = append(strip, StripSpread{Left: l, Right: r, Flagged: blurry[l] || blurry[r]})
		}
	}
	noSpine := spineText == nil || strings.TrimSpace(*spineText) == ""
	score := 100 - 2*len(blurry) - 2*empty
	if noSpine {
		score -= 4
	}

	return PrintCheck{
		Score:          max(score, 0),
		PhotoCount:     len(pics),
		PageCount:      2 * len(spreads),
		ChapterCount:   len(chapters),
		BlurryCount:    len(blurry),
		EmptySlots:     empty,
		NeedsSpineText: noSpine,
		Spreads:        strip,
	}
}

// FirstEmptyPage is the number of the first page with an empty photo frame,
// or 0 when every frame has a photo.
func FirstEmptyPage(spreads []models.Spread) int {
	for i, s := range spreads {
		for k, page := range []models.Page{s.Left, s.Right} {
			for _, slot := range page.Slots {
				if slot == nil {
					return 2*i + 1 + k
				}
			}
		}
	}

	return 0
}
