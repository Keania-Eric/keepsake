package bookmaker

import (
	"slices"
	"testing"
	"time"
	"uuid"

	"app/models"
)

var lagos = time.FixedZone("WAT", 3600)

// day makes n 12 MP photos taken on December d, an hour apart from 10:00.
func day(d, n int) []Pic {
	out := make([]Pic, n)
	for i := range out {
		t := time.Date(2025, 12, d, 10+i%12, 0, 0, 0, lagos)
		out[i] = Pic{ID: uuid.New(), Taken: &t, Width: 4032, Height: 3024}
	}

	return out
}

func TestChaptersFollowDaysAndMergeSmallOnes(t *testing.T) {
	pics := slices.Concat(day(20, 8), day(24, 11), day(26, 2), day(27, 6), day(31, 9))
	undated := Pic{ID: uuid.New(), Width: 10, Height: 10}
	pics = append([]Pic{undated}, pics...)

	var got []string
	var counts []int
	for _, c := range Chapters(pics) {
		got = append(got, c.Title)
		counts = append(counts, len(c.Photos))
	}
	want := []string{"20 Dec", "24–26 Dec", "27 Dec", "31 Dec", "More moments"}
	if !slices.Equal(got, want) || !slices.Equal(counts, []int{8, 13, 6, 9, 1}) {
		t.Fatalf("chapters = %v %v", got, counts)
	}
}

func TestChaptersAreCappedAtEight(t *testing.T) {
	var pics []Pic
	for d := 1; d <= 12; d++ {
		pics = append(pics, day(d, 3)...)
	}
	if n := len(Chapters(pics)); n != maxChapters {
		t.Fatalf("got %d chapters", n)
	}
}

func TestDateRangeAcrossMonths(t *testing.T) {
	a := time.Date(2025, 12, 30, 0, 0, 0, 0, lagos)
	b := time.Date(2026, 1, 2, 0, 0, 0, 0, lagos)
	if got := dateRange(a, b); got != "30 Dec – 2 Jan" {
		t.Fatal(got)
	}
}

func TestIdeas(t *testing.T) {
	got := Ideas(day(20, 3))
	if got.Title != "December 2025" || got.Subtitle != "2025" || len(got.Ideas) != 3 {
		t.Fatalf("%+v", got)
	}
	if got := Ideas([]Pic{{ID: uuid.New()}}); got.Title != Untitled || got.Ideas == nil {
		t.Fatalf("%+v", got)
	}
}

func TestPagesFor(t *testing.T) {
	for n, want := range map[int]int{20: 24, 34: 32, 45: 42, 60: 56, 200: 60} {
		if got := PagesFor(n); got != want {
			t.Errorf("PagesFor(%d) = %d, want %d", n, got, want)
		}
	}
}

func TestSpreadOutUsesEveryPhotoOnce(t *testing.T) {
	for _, tc := range []struct{ photos, pages int }{{19, 22}, {33, 30}, {59, 54}, {80, 22}, {0, 22}} {
		counts := spreadOut(tc.photos, tc.pages)
		sum := 0
		for _, c := range counts {
			sum += c
		}
		if want := min(tc.photos, tc.pages*4); sum < want || sum > want+1 || len(counts) != tc.pages {
			t.Errorf("%d photos on %d pages: %v", tc.photos, tc.pages, counts)
		}
	}
}

func TestLayoutPlacesEachPhotoOnce(t *testing.T) {
	pics := slices.Concat(day(20, 8), day(24, 11), day(27, 6), day(31, 9))
	spreads := Layout(pics, pics[0].ID, PagesFor(len(pics)))
	if len(spreads) != 16 || spreads[0].Left.Layout != "title" || spreads[0].Right.Slots[0].PhotoID != pics[0].ID {
		t.Fatalf("opening spread: %+v", spreads[0])
	}
	seen := map[uuid.UUID]int{}
	for i, s := range spreads {
		if s.Number != 2*i+1 {
			t.Errorf("spread %d numbered %d", i, s.Number)
		}
		for _, p := range []models.Page{s.Left, s.Right} {
			if len(p.Slots) != Slots[p.Layout] {
				t.Errorf("spread %d: %s page with %d slots", i, p.Layout, len(p.Slots))
			}
			for _, slot := range p.Slots {
				if slot != nil {
					seen[slot.PhotoID]++
				}
			}
		}
	}
	if len(seen) != len(pics) {
		t.Fatalf("placed %d of %d photos", len(seen), len(pics))
	}
	for id, n := range seen {
		if n != 1 {
			t.Errorf("%s placed %d times", id, n)
		}
	}
	if spreads[1].Chapter != "20 DEC" || spreads[15].Chapter != "31 DEC" {
		t.Errorf("chapters %q … %q", spreads[1].Chapter, spreads[15].Chapter)
	}
}

func TestSoft(t *testing.T) {
	big := Pic{Width: 4032, Height: 3024}
	small := Pic{Width: 1200, Height: 900}
	cases := []struct {
		p      Pic
		layout string
		a      models.Adjust
		want   bool
	}{
		{big, "full_bleed", models.Adjust{Zoom: 1}, false},        // 378 DPI
		{big, "full_bleed", models.Adjust{Zoom: 2}, true},         // 189
		{small, "grid", models.Adjust{Zoom: 1}, false},            // 275
		{small, "gallery", models.Adjust{Zoom: 1}, true},          // 183
		{small, "grid", models.Adjust{Zoom: 1, Fit: true}, false}, // 368
		{big, "title", models.Adjust{Zoom: 1}, false},
	}
	for i, c := range cases {
		if got := Soft(c.p, c.layout, c.a); got != c.want {
			t.Errorf("case %d: Soft = %v", i, got)
		}
	}
}

func TestCheckScoresSoftPhotosAndSpine(t *testing.T) {
	pics := day(20, 23)                      // the cover and one a page: no empty frames
	pics[0].Width, pics[0].Height = 600, 400 // the cover, first in the strip
	spreads := Layout(pics, pics[0].ID, 24)
	byID := map[uuid.UUID]Pic{}
	for _, p := range pics {
		byID[p.ID] = p
	}
	MarkSoft(spreads, byID)

	got := Check(pics, spreads, nil)
	if got.BlurryCount != 1 || got.Score != 100-2-4 || !got.NeedsSpineText || !got.Spreads[0].Flagged {
		t.Fatalf("%+v", got)
	}
	for i := range spreads {
		for _, p := range []*models.Page{&spreads[i].Left, &spreads[i].Right} {
			p.SoftAccepted = true
		}
	}
	spine := "Dec"
	if got := Check(pics, spreads, &spine); got.Score != 100 || got.BlurryCount != 0 {
		t.Fatalf("%+v", got)
	}
}

func TestCheckCountsEmptyFrames(t *testing.T) {
	pics := day(20, 20) // 24 pages: the title page, then 19 photos for 22 pages
	spreads := Layout(pics, pics[0].ID, 24)
	spine := "Dec"

	got := Check(pics, spreads, &spine)
	if got.EmptySlots != 3 || got.Score != 100-3*2 {
		t.Fatalf("%+v", got)
	}
	if page := FirstEmptyPage(spreads); page != 22 {
		t.Fatalf("first empty page %d, want 22", page)
	}
	full := Layout(day(20, 23), day(20, 23)[0].ID, 24)
	if page := FirstEmptyPage(full); page != 0 {
		t.Fatalf("first empty page %d, want 0", page)
	}
}
