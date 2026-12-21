// Package bookmaker is the server's smart work on a book: chapters, title
// ideas, the first layout and the print check. It works from photo metadata
// alone (date, pixel size), so it runs before any photo has uploaded.
package bookmaker

import (
	"fmt"
	"slices"
	"time"
	"uuid"
)

// Pic is what the bookmaker knows about a photo. Taken is in the camera's
// own time zone, so a photo's day is the day it was where it was taken.
type Pic struct {
	ID     uuid.UUID
	Taken  *time.Time
	Width  int64
	Height int64
}

type Chapter struct {
	Title  string
	Photos []uuid.UUID
}

const (
	minChapter  = 3 // smaller days join a neighbour
	maxChapters = 8
	undated     = "More moments"
)

// Chronological orders pics by time taken; undated ones keep their picked
// order at the end.
func Chronological(pics []Pic) []Pic {
	out := slices.Clone(pics)
	slices.SortStableFunc(out, func(a, b Pic) int {
		switch {
		case a.Taken == nil && b.Taken == nil:
			return 0
		case a.Taken == nil:
			return 1
		case b.Taken == nil:
			return -1
		}
		return a.Taken.Compare(*b.Taken)
	})

	return out
}

type run struct {
	first, last time.Time
	pics        []Pic
}

// Chapters groups photos by the day they were taken (04, 06). Days with
// fewer than three photos join the day before (or after), and there are at
// most eight chapters. Titles are dates until places are added (openapi README).
func Chapters(pics []Pic) []Chapter {
	var runs []run
	var loose []Pic
	for _, p := range Chronological(pics) {
		if p.Taken == nil {
			loose = append(loose, p)
			continue
		}
		if n := len(runs); n > 0 && sameDay(runs[n-1].last, *p.Taken) {
			runs[n-1].last = *p.Taken
			runs[n-1].pics = append(runs[n-1].pics, p)
			continue
		}
		runs = append(runs, run{first: *p.Taken, last: *p.Taken, pics: []Pic{p}})
	}

	for len(runs) > 1 {
		i := slices.IndexFunc(runs, func(r run) bool { return len(r.pics) < minChapter })
		if i < 0 {
			break
		}
		runs = mergeAt(runs, max(i-1, 0))
	}
	for len(runs) > maxChapters {
		smallest := 0
		for i := range len(runs) - 1 {
			if size(runs, i) < size(runs, smallest) {
				smallest = i
			}
		}
		runs = mergeAt(runs, smallest)
	}

	out := make([]Chapter, 0, len(runs)+1)
	for _, r := range runs {
		out = append(out, Chapter{Title: dateRange(r.first, r.last), Photos: ids(r.pics)})
	}
	if len(loose) > 0 {
		out = append(out, Chapter{Title: undated, Photos: ids(loose)})
	}

	return out
}

func mergeAt(runs []run, i int) []run {
	runs[i].last = runs[i+1].last
	runs[i].pics = append(runs[i].pics, runs[i+1].pics...)

	return slices.Delete(runs, i+1, i+2)
}

func size(runs []run, i int) int { return len(runs[i].pics) + len(runs[i+1].pics) }

func sameDay(a, b time.Time) bool {
	ay, am, ad := a.Date()
	by, bm, bd := b.Date()

	return ay == by && am == bm && ad == bd
}

// dateRange reads "20 Dec", "20–22 Dec" or "30 Dec – 2 Jan".
func dateRange(a, b time.Time) string {
	switch {
	case sameDay(a, b):
		return a.Format("2 Jan")
	case a.Month() == b.Month() && a.Year() == b.Year():
		return fmt.Sprintf("%d–%s", a.Day(), b.Format("2 Jan"))
	default:
		return a.Format("2 Jan") + " – " + b.Format("2 Jan")
	}
}

func ids(pics []Pic) []uuid.UUID {
	out := make([]uuid.UUID, len(pics))
	for i, p := range pics {
		out[i] = p.ID
	}

	return out
}

// NameIdeas suggests a title from the photos' dates (05). Place names come
// later with reverse geocoding (openapi README, open question 2).
type NameIdeas struct {
	Title    string   `json:"title"`
	Ideas    []string `json:"ideas"`
	Subtitle string   `json:"subtitle"`
}

const Untitled = "Untitled book"

func Ideas(pics []Pic) NameIdeas {
	var dated []time.Time
	for _, p := range pics {
		if p.Taken != nil {
			dated = append(dated, *p.Taken)
		}
	}
	if len(dated) == 0 {
		return NameIdeas{Title: Untitled, Ideas: []string{}, Subtitle: ""}
	}
	first := slices.MinFunc(dated, func(a, b time.Time) int { return a.Compare(b) })
	last := slices.MaxFunc(dated, func(a, b time.Time) int { return a.Compare(b) })
	month, year := first.Month().String(), first.Year()

	switch {
	case first.Year() == last.Year() && first.Month() == last.Month():
		return NameIdeas{
			Title:    fmt.Sprintf("%s %d", month, year),
			Ideas:    []string{"Our " + month, month + " Days", fmt.Sprintf("%s '%02d", first.Format("Jan"), year%100)},
			Subtitle: fmt.Sprint(year),
		}
	case first.Year() == last.Year():
		return NameIdeas{
			Title:    fmt.Sprintf("%s to %s", month, last.Month()),
			Ideas:    []string{fmt.Sprintf("Our %d", year), fmt.Sprintf("%d in Pictures", year)},
			Subtitle: fmt.Sprint(year),
		}
	default:
		span := fmt.Sprintf("%d–%d", year, last.Year())
		return NameIdeas{
			Title:    span,
			Ideas:    []string{"The Years Between", "Looking Back"},
			Subtitle: span,
		}
	}
}

// PagesFor is the first page count for n photos, as the app's mock had it:
// Figma lays 34 photos on 32 pages. Even, from 24 (the print minimum, 10f) to 60.
func PagesFor(n int) int {
	pages := int(float64(n)*32/34 + 0.5)
	pages += pages % 2

	return min(max(pages, MinPages), MaxPages)
}

const (
	MinPages = 24
	MaxPages = 60
)
