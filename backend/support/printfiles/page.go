package printfiles

import (
	"image"
	"image/color"
	"image/draw"
	"math"
	"strings"

	"app/models"
)

// Print geometry. Pages are 8 in square (bookmaker's print size), drawn
// from the editor's 179 × 178 pt page, with a 1/8 in bleed all round.
const (
	PageInches  = 8.0
	BleedInches = 0.125
	pagePoints  = 179.0
	pageHeight  = 178.0
)

var (
	white = color.RGBA{0xFF, 0xFF, 0xFF, 0xFF}
	ink   = color.RGBA{0x1C, 0x1C, 0x1C, 0xFF}
	muted = color.RGBA{0x55, 0x52, 0x4C, 0xFF}
	faint = color.RGBA{0x6B, 0x68, 0x62, 0xFF}
	// What the editor shows behind a photo it can't draw (AppPage.photoBacking).
	backing = color.RGBA{0xD8, 0xD2, 0xC6, 0xFF}
)

type rect struct{ x, y, w, h float64 }

// slotRects are each layout's photo frames in page points (app_page.dart).
var slotRects = map[string][]rect{
	"full_bleed": {{0, 0, 179, 178}},
	"gallery":    {{21, 22, 137, 110}},
	"pair":       {{14, 34, 73, 96}, {92, 34, 73, 96}},
	"grid":       {{14, 14, 73, 72}, {92, 14, 73, 72}, {14, 92, 73, 72}, {92, 92, 73, 72}},
}

// Caption tops per layout (AppPage.*CaptionTop) and its side inset.
const captionInset = 18.0

func bleed() int { return int(math.Round(BleedInches * DPI)) }

// PagePhoto is what goes in one frame: the decoded photo (nil when the
// server can't draw it) and the customer's crop.
type PagePhoto struct {
	Photo  *Photo
	Adjust models.Adjust
}

// RenderPage draws one printed page as the editor shows it (mobile
// page_canvas.dart): its photos cropped into their frames, the caption, or
// the title or text block. photos holds one entry per slot; nil is empty.
// Paper is left white: the stock gives the colour.
func RenderPage(p models.Page, photos []*PagePhoto, title, subtitle string) *image.RGBA {
	trim := int(math.Round(PageInches * DPI))
	b := bleed()
	img := image.NewRGBA(image.Rect(0, 0, trim+2*b, trim+2*b))
	draw.Draw(img, img.Bounds(), image.NewUniform(white), image.Point{}, draw.Src)
	k := float64(trim) / pagePoints
	c := canvas{img: img, k: k, ox: float64(b), oy: float64(b) + (float64(trim)-pageHeight*k)/2}

	switch p.Layout {
	case "title":
		titlePage(c, title, subtitle)
	case "text":
		textPage(c, p)
	}
	rects := slotRects[p.Layout]
	for i, r := range rects {
		var placed *PagePhoto
		if i < len(photos) {
			placed = photos[i]
		}
		if placed == nil {
			continue
		}
		box := c.box(r)
		if p.Layout == "full_bleed" {
			box = img.Bounds() // into the bleed, so the trim never shows paper
		}
		if placed.Photo == nil {
			draw.Draw(img, box, image.NewUniform(backing), image.Point{}, draw.Src)
			continue
		}
		cropped := Crop(*placed.Photo, box.Size(), placed.Adjust)
		draw.Draw(img, box, cropped, image.Point{}, draw.Src)
	}
	if p.Caption != "" && len(rects) > 0 {
		caption(c, p)
	}

	return img
}

func (c canvas) box(r rect) image.Rectangle {
	x0, y0 := c.px(r.x, r.y)
	x1, y1 := c.px(r.x+r.w, r.y+r.h)

	return image.Rect(round(x0), round(y0), round(x1), round(y1))
}

// captionStyle is AppPage.caption: the size is the layout's, each style
// scales it its own way.
func captionStyle(style string, size float64, col color.Color) textStyle {
	switch style {
	case "clean_sans":
		return textStyle{font: sans, size: size * 0.9, line: size * 1.3, color: col}
	case "handwritten":
		return textStyle{font: hand, size: size * 1.2, line: size * 1.3, color: col}
	default:
		return textStyle{font: serifItalic, size: size, line: size * 1.3, color: col}
	}
}

func caption(c canvas, p models.Page) {
	size := 10.0
	switch p.Layout {
	case "pair":
		size = 9.5
	case "grid":
		size = 7.5
	}
	onPhoto := p.Layout == "full_bleed" || p.Place == "on_photo"
	top := 142.0
	switch {
	case p.Layout == "full_bleed":
		top = 148
	case p.Layout == "pair":
		top = 143
	case p.Layout == "grid":
		top = 168
	case p.Place == "on_photo":
		top = 22 + 110 - captionInset
	}
	col := color.Color(muted)
	if onPhoto {
		col = white
	}
	s := captionStyle(p.Style, size, col)
	a := alignCenter
	if p.Place == "beside" {
		a = alignRight
	}
	left, right := captionInset, pagePoints-captionInset
	for _, l := range c.wrap(s, p.Caption, right-left, 2) {
		top += c.line(s, l, left, right, top, a)
	}
}

// titlePage is PageTitleBlock: eyebrow, title and subtitle, centred from
// 58.9 pt. The editor's dedication is demo copy, so it isn't printed.
func titlePage(c canvas, title, subtitle string) {
	top := 58.9
	top += c.line(textStyle{font: sans, size: 6.5, line: 8.5, tracking: 20, color: faint}, "A KEEPSAKE EDITION", 0, pagePoints, top, alignCenter)
	top += 8
	c.fitLine(textStyle{font: serif, size: 21, line: 22, color: ink}, title, captionInset, pagePoints-captionInset, top, alignCenter)
	top += 22 + 6
	if strings.TrimSpace(subtitle) != "" {
		c.line(textStyle{font: sans, size: 9.5, line: 12.4, color: muted}, subtitle, 0, pagePoints, top, alignCenter)
	}
}

// textPage is PageTextBlock: the heading and a line, centred on the page.
func textPage(c canvas, p models.Page) {
	heading := textStyle{font: serif, size: 21, line: 22, color: ink}
	body := captionStyle(p.Style, 10.5, muted)
	width := pagePoints - 2*captionInset
	var hl, bl []string
	if p.Heading != "" {
		hl = c.wrap(heading, p.Heading, width, 0)
	}
	if p.Caption != "" {
		bl = c.wrap(body, p.Caption, width, 0)
	}
	height := float64(len(hl))*heading.line + 6 + float64(len(bl))*body.line
	top := captionInset + (pageHeight-2*captionInset-height)/2
	for _, l := range hl {
		top += c.line(heading, l, captionInset, pagePoints-captionInset, top, alignCenter)
	}
	top += 6
	for _, l := range bl {
		top += c.line(body, l, captionInset, pagePoints-captionInset, top, alignCenter)
	}
}
