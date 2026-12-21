package printfiles

import (
	"bytes"
	"image"
	"image/color"
	"image/draw"
	"math"
	"strings"

	xdraw "golang.org/x/image/draw"

	"app/models"
)

// The front cover is the editor's 210 × 262 pt face (app_cover.dart),
// printed 8 in wide, with a 1/8 in bleed.
const (
	faceWidth  = 210.0
	faceHeight = 262.0
	textInset  = 24.1 // AppCover.photoTextLeft: every cover line's side inset
)

// CoverInches is the printed front cover's trim size.
func CoverInches() (w, h float64) { return PageInches, PageInches * faceHeight / faceWidth }

// Cover art is screen resolution until print files exist: the job sheet
// says so for these templates.
var ArtTemplates = map[string]string{
	"petal":         "assets/covers/cover_petal.jpg",
	"bold_shapes":   "assets/covers/cover_bold_shapes.jpg",
	"pressed_bloom": "assets/covers/cover_pressed_bloom.jpg",
}

var shades = map[string]color.RGBA{
	"sand":       {0xD9, 0xCF, 0xBD, 0xFF},
	"terracotta": {0xC2, 0x51, 0x2F, 0xFF},
	"espresso":   {0x4A, 0x2E, 0x22, 0xFF},
	"sage":       {0x8A, 0x9B, 0x78, 0xFF},
	"charcoal":   {0x3A, 0x3A, 0x3A, 0xFF},
}

var (
	printedBoard = color.RGBA{0xC9, 0xBB, 0xA8, 0xFF}
	bloomFill    = color.RGBA{0x8C, 0x9C, 0x78, 0xFF}
	photoBoard   = color.RGBA{0x5A, 0x4A, 0x3A, 0xFF}
	linenInk     = color.NRGBA{0xE9, 0xDC, 0xC4, 0xFF}
	plateInk     = color.NRGBA{0x2E, 0x24, 0x20, 0xFF}
	plateMeta    = color.NRGBA{0x6B, 0x68, 0x62, 0xFF}
	bloomInk     = color.NRGBA{0xF1, 0xEC, 0xDF, 0xFF}
	photoInk     = color.NRGBA{0xF4, 0xF1, 0xE8, 0xFF}
	aboveInk     = color.NRGBA{0x2E, 0x2A, 0x24, 0xFF}
	plate        = color.NRGBA{0xFF, 0xFF, 0xFF, 0xE6}
	aboveTop     = color.RGBA{0xF3, 0xEF, 0xE6, 0xFF}
	aboveBottom  = color.RGBA{0xE6, 0xE0, 0xD3, 0xFF}
)

func withAlpha(c color.NRGBA, a float64) color.NRGBA {
	c.A = uint8(math.Round(255 * a))

	return c
}

// coverTitle is AppCover.title for the 08 type choice.
func coverTitle(kind string, size, line float64, col color.Color) textStyle {
	switch kind {
	case "classic":
		return textStyle{font: classic, size: size, line: line, color: col}
	case "quiet":
		return textStyle{font: sans, size: size, line: line, tracking: 2, color: col}
	default:
		return textStyle{font: serif, size: size, line: line, tracking: -1.5, color: col}
	}
}

func coverMeta(size, line float64, col color.Color) textStyle {
	return textStyle{font: sans, size: size, line: line, tracking: 22, color: col}
}

// RenderCover draws the front cover as AppCoverFace does: the template's
// cloth, art or photo, then its title and subtitle. photo is the Photo wrap
// shot (nil for other templates, or when it can't be drawn). The editor's
// light sheen is a screen effect and isn't printed.
func RenderCover(design models.Cover, title, subtitle string, photo *Photo) *image.RGBA {
	w, h := CoverInches()
	b := bleed()
	img := image.NewRGBA(image.Rect(0, 0, int(math.Round(w*DPI))+2*b, int(math.Round(h*DPI))+2*b))
	k := math.Round(w*DPI) / faceWidth
	c := canvas{img: img, k: k, ox: float64(b), oy: float64(b)}
	all := img.Bounds()
	meta := strings.ToUpper(subtitle)
	line := func(s textStyle, text string, top float64) {
		c.fitLine(s, text, textInset, faceWidth-textInset, top, alignCenter)
	}

	switch design.Template {
	case "petal", "bold_shapes":
		cover(img, all, art(design.Template))
		pr := rect{35, 95, 140, 72}
		c.fill(pr.x, pr.y, pr.w, pr.h, plate)
		in := func(s textStyle, text string, top float64) {
			c.fitLine(s, text, pr.x+textInset, pr.x+pr.w-textInset, pr.y+top, alignCenter)
		}
		in(coverTitle(design.Type, 20, 21, plateInk), title, 16)
		in(coverMeta(7.2, 9.4, plateMeta), meta, 47)
	case "pressed_bloom":
		draw.Draw(img, all, image.NewUniform(bloomFill), image.Point{}, draw.Src)
		cover(img, all, art(design.Template))
		line(coverTitle(design.Type, 20, 21, bloomInk), title, 196)
		line(coverMeta(7.2, 9.2, withAlpha(bloomInk, 0.75)), meta, 227)
	case "photo_wrap":
		if design.WrapMode == "above_title" {
			aboveTitle(c, design, title, meta, photo)
		} else {
			fullPhoto(c, design, title, meta, photo)
		}
	default:
		linen(c, design, title, meta)
	}

	return img
}

func linen(c canvas, design models.Cover, title, meta string) {
	shade, ok := shades[design.Shade]
	if !ok {
		shade = printedBoard
	}
	all := c.img.Bounds()
	cover(c.img, all, art("linen"))
	// Design guide: the texture tinted by the shade (multiply), at 45% over it.
	const opacity = 0.45
	px := c.img.Pix
	for i := 0; i+3 < len(px); i += 4 {
		for ch, s := range []uint8{shade.R, shade.G, shade.B} {
			tinted := float64(px[i+ch]) * float64(s) / 255
			px[i+ch] = uint8(math.Round(float64(s)*(1-opacity) + tinted*opacity))
		}
		px[i+3] = 0xFF
	}
	line := func(s textStyle, text string, top float64) {
		c.fitLine(s, text, textInset, faceWidth-textInset, top, alignCenter)
	}
	line(coverTitle(design.Type, 23, 24.1, linenInk), title, 97.4)
	line(coverMeta(8.28, 10.8, withAlpha(linenInk, 0.7)), meta, 133.5)
}

func fullPhoto(c canvas, design models.Cover, title, meta string, photo *Photo) {
	all := c.img.Bounds()
	draw.Draw(c.img, all, image.NewUniform(photoBoard), image.Point{}, draw.Src)
	if photo != nil {
		draw.Draw(c.img, all, Crop(*photo, all.Size(), models.Adjust{Zoom: 1}), image.Point{}, draw.Src)
	}
	// Scrim: the bottom 122 pt, clear to 45% black, into the bleed.
	_, top := c.px(0, faceHeight-122)
	bottom := float64(c.img.Bounds().Max.Y)
	for y := int(top); y < int(bottom); y++ {
		t := (float64(y) - top) / (c.oy + faceHeight*c.k - top)
		a := uint8(math.Round(math.Min(t, 1) * 0x73))
		draw.Draw(c.img, image.Rect(all.Min.X, y, all.Max.X, y+1), image.NewUniform(color.NRGBA{A: a}), image.Point{}, draw.Over)
	}
	left := func(s textStyle, text string, top float64) {
		c.fitLine(s, text, textInset, faceWidth-textInset, top, alignLeft)
	}
	left(coverTitle(design.Type, 25, 26.2, photoInk), title, 195.9)
	left(coverMeta(9, 11.7, withAlpha(photoInk, 0.8)), meta, 234.4)
}

func aboveTitle(c canvas, design models.Cover, title, meta string, photo *Photo) {
	all := c.img.Bounds()
	for y := all.Min.Y; y < all.Max.Y; y++ {
		t := float64(y-all.Min.Y) / float64(all.Dy()-1)
		mix := func(a, b uint8) uint8 { return uint8(math.Round(float64(a) + (float64(b)-float64(a))*t)) }
		col := color.RGBA{mix(aboveTop.R, aboveBottom.R), mix(aboveTop.G, aboveBottom.G), mix(aboveTop.B, aboveBottom.B), 0xFF}
		draw.Draw(c.img, image.Rect(all.Min.X, y, all.Max.X, y+1), image.NewUniform(col), image.Point{}, draw.Src)
	}
	mat := rect{52, 58, 118, 88}
	c.fill(mat.x, mat.y, mat.w, mat.h, plate)
	if photo != nil {
		box := c.box(rect{mat.x + 3, mat.y + 3, mat.w - 6, mat.h - 6})
		draw.Draw(c.img, box, Crop(*photo, box.Size(), models.Adjust{Zoom: 1}), image.Point{}, draw.Src)
	}
	line := func(s textStyle, text string, top float64) {
		c.fitLine(s, text, textInset, faceWidth-textInset, top, alignCenter)
	}
	line(coverTitle(design.Type, 23, 24.1, aboveInk), title, 159.8)
	line(coverMeta(8.28, 10.8, plateMeta), meta, 195.3)
}

// art is a bundled cover image ("linen" is the cloth texture).
func art(template string) image.Image {
	name := ArtTemplates[template]
	if template == "linen" {
		name = "assets/covers/cover_linen.jpg"
	}
	data, err := assets.ReadFile(name)
	if err != nil {
		panic(err)
	}
	img, _, err := image.Decode(bytes.NewReader(data))
	if err != nil {
		panic(err)
	}

	return img
}

// cover scales src to fill box (BoxFit.cover), cropping the overflow evenly.
func cover(dst *image.RGBA, box image.Rectangle, src image.Image) {
	sb := src.Bounds()
	scale := math.Max(float64(box.Dx())/float64(sb.Dx()), float64(box.Dy())/float64(sb.Dy()))
	w, h := float64(box.Dx())/scale, float64(box.Dy())/scale
	x0, y0 := float64(sb.Min.X)+(float64(sb.Dx())-w)/2, float64(sb.Min.Y)+(float64(sb.Dy())-h)/2
	part := image.Rect(int(x0), int(y0), int(math.Ceil(x0+w)), int(math.Ceil(y0+h)))
	xdraw.CatmullRom.Scale(dst, box, src, part, xdraw.Src, nil)
}
