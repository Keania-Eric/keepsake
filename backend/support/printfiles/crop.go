// Package printfiles turns a placed photo into the file the bindery prints.
package printfiles

import (
	"image"
	"image/color"
	"image/jpeg"
	"io"
	"math"

	"golang.org/x/image/draw"
	"golang.org/x/image/math/f64"

	"app/models"
	"app/support/bookmaker"
)

// DPI is the resolution of the cropped files; the print check warns below 250.
const DPI = 300

// paper fills what the photo doesn't cover, as the editor's page does.
var paper = image.NewUniform(color.White)

// SlotSize is a layout's photo slot in print pixels.
func SlotSize(layout string) (image.Point, bool) {
	w, h, ok := bookmaker.SlotInches(layout)

	return image.Pt(int(math.Round(w*DPI)), int(math.Round(h*DPI))), ok
}

// Crop draws p into a slot of size the way the editor shows it
// (mobile page_blocks.dart AdjustedPhoto): fill (or fit) the slot, then
// pan, zoom, flip and turn about its centre. What you see is what prints.
func Crop(p Photo, size image.Point, a models.Adjust) *image.RGBA {
	dst := image.NewRGBA(image.Rectangle{Max: size})
	draw.Draw(dst, dst.Bounds(), paper, image.Point{}, draw.Src)

	up, iw, ih := p.upright()
	w, h := float64(size.X), float64(size.Y)
	k := math.Max(w/iw, h/ih)
	if a.Fit {
		k = math.Min(w/iw, h/ih)
	}
	zoom := math.Max(a.Zoom, 1)
	flip := 1.0
	if a.Flipped {
		flip = -1
	}
	turn := float64(a.QuarterTurns) * math.Pi / 2
	cos, sin := math.Round(math.Cos(turn)), math.Round(math.Sin(turn))

	// slot = T(offset) · S(zoom·flip, zoom) · R(turn) · k·(upright − centre) + slot centre
	m00, m01 := zoom*flip*cos*k, -zoom*flip*sin*k
	m10, m11 := zoom*sin*k, zoom*cos*k
	place := f64.Aff3{
		m00, m01, w/2 + a.OffsetX*w - m00*iw/2 - m01*ih/2,
		m10, m11, h/2 + a.OffsetY*h - m10*iw/2 - m11*ih/2,
	}
	draw.BiLinear.Transform(dst, then(up, place), p.Image, p.shown(up, iw, ih, w/k, h/k), draw.Over, nil)

	return dst
}

// shown is the part of the decoded image the editor draws: a fill crops the
// photo to the slot before it's zoomed or panned, so panning shows paper.
func (p Photo) shown(up f64.Aff3, iw, ih, w, h float64) image.Rectangle {
	w, h = math.Min(w, iw), math.Min(h, ih)
	x0, y0 := (iw-w)/2, (ih-h)/2
	inv := invert(up)
	ax, ay := apply(inv, x0, y0)
	bx, by := apply(inv, x0+w, y0+h)

	return image.Rect(
		int(math.Round(math.Min(ax, bx))), int(math.Round(math.Min(ay, by))),
		int(math.Round(math.Max(ax, bx))), int(math.Round(math.Max(ay, by))),
	).Intersect(p.Image.Bounds())
}

func apply(m f64.Aff3, x, y float64) (float64, float64) {
	return m[0]*x + m[1]*y + m[2], m[3]*x + m[4]*y + m[5]
}

// invert undoes an orientation: a quarter turn or mirror, so its inverse
// is its transpose.
func invert(m f64.Aff3) f64.Aff3 {
	inv := f64.Aff3{m[0], m[3], 0, m[1], m[4], 0}
	inv[2] = -(inv[0]*m[2] + inv[1]*m[5])
	inv[5] = -(inv[3]*m[2] + inv[4]*m[5])

	return inv
}

// then is the transform that applies a, then b.
func then(a, b f64.Aff3) f64.Aff3 {
	return f64.Aff3{
		b[0]*a[0] + b[1]*a[3], b[0]*a[1] + b[1]*a[4], b[0]*a[2] + b[1]*a[5] + b[2],
		b[3]*a[0] + b[4]*a[3], b[3]*a[1] + b[4]*a[4], b[3]*a[2] + b[4]*a[5] + b[5],
	}
}

// WriteJPEG encodes a cropped photo for print.
func WriteJPEG(w io.Writer, img image.Image) error {
	return jpeg.Encode(w, img, &jpeg.Options{Quality: 95})
}
