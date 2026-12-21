package printfiles

import (
	"bytes"
	"image"
	"image/color"
	"regexp"
	"strconv"
	"strings"
	"testing"

	"app/models"
)

func solid(w, h int, c color.RGBA) *Photo {
	img := image.NewRGBA(image.Rect(0, 0, w, h))
	for y := range h {
		for x := range w {
			img.SetRGBA(x, y, c)
		}
	}

	return &Photo{Image: img}
}

// at is a point given in page points, in print pixels.
func at(c canvas, x, y float64) (int, int) {
	px, py := c.px(x, y)

	return int(px), int(py)
}

func pageCanvas(img *image.RGBA) canvas {
	trim := PageInches * DPI
	k := trim / pagePoints

	return canvas{img: img, k: k, ox: float64(bleed()), oy: float64(bleed()) + (trim-pageHeight*k)/2}
}

func TestPagesPrintAtSizeWithTheirPhotosInTheirFrames(t *testing.T) {
	page := models.Page{Layout: "pair", Slots: []*models.Placed{{}, nil}}
	img := RenderPage(page, []*PagePhoto{{Photo: solid(300, 400, red), Adjust: models.Adjust{Zoom: 1}}, nil}, "", "")
	if got, want := img.Bounds().Dx(), 2400+2*38; got != want || img.Bounds().Dy() != want {
		t.Fatalf("page is %v, want %d px square (8 in + 1/8 in bleed at 300 DPI)", img.Bounds(), want)
	}
	c := pageCanvas(img)
	for _, p := range []struct {
		x, y float64
		want string
	}{
		{50, 80, "red"},    // inside the first frame
		{10, 80, "paper"},  // beside it
		{50, 30, "paper"},  // above it
		{128, 80, "paper"}, // the empty frame prints blank
	} {
		x, y := at(c, p.x, p.y)
		if got := colour(t, img, x, y); got != p.want {
			t.Errorf("at (%v, %v) pt: %s, want %s", p.x, p.y, got, p.want)
		}
	}
}

func TestFullBleedPhotosRunIntoTheBleed(t *testing.T) {
	page := models.Page{Layout: "full_bleed", Slots: []*models.Placed{{}}}
	img := RenderPage(page, []*PagePhoto{{Photo: solid(500, 500, blue), Adjust: models.Adjust{Zoom: 1}}}, "", "")
	for _, p := range []image.Point{{0, 0}, {img.Bounds().Dx() - 1, img.Bounds().Dy() - 1}} {
		if got := colour(t, img, p.X, p.Y); got != "blue" {
			t.Errorf("corner %v: %s, want blue", p, got)
		}
	}
}

func TestAPhotoTheServerCantOpenPrintsAsAGreyFrame(t *testing.T) {
	page := models.Page{Layout: "gallery", Slots: []*models.Placed{{}}}
	img := RenderPage(page, []*PagePhoto{{Photo: nil}}, "", "")
	x, y := at(pageCanvas(img), 90, 77)
	if got := img.RGBAAt(x, y); got != backing {
		t.Fatalf("frame is %v, want the editor's backing %v", got, backing)
	}
}

// inked counts pixels darker than paper in a band of page points.
func inked(img *image.RGBA, c canvas, x0, y0, x1, y1 float64) int {
	ax, ay := at(c, x0, y0)
	bx, by := at(c, x1, y1)
	n := 0
	for y := ay; y < by; y++ {
		for x := ax; x < bx; x++ {
			if p := img.RGBAAt(x, y); p.R < 200 {
				n++
			}
		}
	}

	return n
}

func TestCaptionsAndTheTitlePagePrintWhereTheEditorShowsThem(t *testing.T) {
	gallery := models.Page{Layout: "gallery", Slots: []*models.Placed{nil}, Caption: "Christmas lunch at Mama's", Place: "below", Style: "serif_italic"}
	img := RenderPage(gallery, []*PagePhoto{nil}, "", "")
	c := pageCanvas(img)
	if inked(img, c, 18, 142, 161, 155) == 0 {
		t.Error("no caption under the gallery photo")
	}
	if n := inked(img, c, 0, 0, 179, 140); n != 0 {
		t.Errorf("%d inked pixels above the caption", n)
	}

	title := RenderPage(models.Page{Layout: "title"}, nil, "December Days", "Lagos · 2025")
	tc := pageCanvas(title)
	for _, band := range []struct {
		name   string
		y0, y1 float64
	}{{"eyebrow", 59, 67}, {"title", 75, 97}, {"subtitle", 103, 115}} {
		if inked(title, tc, 18, band.y0, 161, band.y1) == 0 {
			t.Errorf("no %s on the title page", band.name)
		}
	}
	if n := inked(title, tc, 0, 120, 179, 178); n != 0 {
		t.Errorf("%d inked pixels under the subtitle: the demo dedication must not print", n)
	}
}

func TestCoversFollowTheirTemplate(t *testing.T) {
	linen := RenderCover(models.Cover{Template: "linen", Shade: "terracotta", Type: "editorial"}, "December Days", "Lagos · 2025", nil)
	w, h := CoverInches()
	if linen.Bounds().Dx() != int(w*DPI)+76 || linen.Bounds().Dy() != int(h*DPI+0.5)+76 {
		t.Fatalf("cover is %v", linen.Bounds())
	}
	// Away from the type, the cloth reads as the shade (a little darker for the weave).
	p := linen.RGBAAt(100, 100)
	if p.R < 120 || p.R > 0xC2 || p.G > 0x51 || p.B > 0x2F {
		t.Errorf("terracotta linen reads %v", p)
	}

	photo := RenderCover(models.Cover{Template: "photo_wrap", WrapMode: "full_photo"}, "Title", "", solid(400, 500, red))
	if got := colour(t, photo, photo.Bounds().Dx()/2, 200); got != "red" {
		t.Errorf("photo wrap top: %s, want the photo", got)
	}
	if p := photo.RGBAAt(photo.Bounds().Dx()-20, photo.Bounds().Dy()-20); p.R > 160 {
		t.Errorf("photo wrap bottom %v: want the dark scrim", p)
	}
}

func TestThePDFHasOnePageAnImageEachWithTrimAndBleed(t *testing.T) {
	var buf bytes.Buffer
	pdf := NewPDF(&buf)
	for range 3 {
		if err := pdf.AddPage(image.NewRGBA(image.Rect(0, 0, 2476, 2476))); err != nil {
			t.Fatal(err)
		}
	}
	if err := pdf.Close(); err != nil {
		t.Fatal(err)
	}
	out := buf.String()
	if !strings.HasPrefix(out, "%PDF-1.4") || !strings.HasSuffix(out, "%%EOF\n") {
		t.Fatal("not a PDF")
	}
	if n := strings.Count(out, "/Type /Page "); n != 3 {
		t.Errorf("%d pages, want 3", n)
	}
	if !strings.Contains(out, "/MediaBox [0 0 594.240 594.240] /BleedBox [0 0 594.240 594.240] /TrimBox [9.000 9.000 585.240 585.240]") {
		t.Error("page boxes aren't 8 in trim inside a 1/8 in bleed")
	}
	// Every cross-reference points at its object.
	xref := out[strings.LastIndex(out, "xref\n"):]
	rows := regexp.MustCompile(`(?m)^(\d{10}) 00000 n `).FindAllStringSubmatch(xref, -1)
	for i, row := range rows {
		at, _ := strconv.Atoi(row[1])
		if want := strconv.Itoa(i+1) + " 0 obj"; !strings.HasPrefix(out[at:], want) {
			t.Errorf("xref %d points at %q", i+1, out[at:at+12])
		}
	}
}
