package printfiles

import (
	"embed"
	"image"
	"image/color"
	"image/draw"
	"strings"

	"golang.org/x/image/font"
	"golang.org/x/image/font/opentype"
	"golang.org/x/image/math/fixed"
)

// The app's bundled fonts (mobile/assets/fonts). Variable fonts draw at
// their default instance: DM Sans' 300 and 500 weights print at 400.
//
//go:embed assets
var assets embed.FS

var (
	serif       = mustFont("assets/fonts/instrument_serif_regular.ttf")
	serifItalic = mustFont("assets/fonts/instrument_serif_italic.ttf")
	sans        = mustFont("assets/fonts/dm_sans_variable.ttf")
	hand        = mustFont("assets/fonts/caveat_variable.ttf")
	classic     = mustFont("assets/fonts/liberation_serif_regular.ttf")
)

func mustFont(name string) *opentype.Font {
	data, err := assets.ReadFile(name)
	if err != nil {
		panic(err)
	}
	f, err := opentype.Parse(data)
	if err != nil {
		panic(err)
	}

	return f
}

// textStyle is a Flutter TextStyle in design points: size, line height,
// letter spacing as a percent of the size.
type textStyle struct {
	font     *opentype.Font
	size     float64
	line     float64
	tracking float64
	color    color.Color
}

func (s textStyle) scaled(r float64) textStyle {
	s.size, s.line = s.size*r, s.line*r

	return s
}

// canvas draws design points onto print pixels: k pixels a point, from an
// origin in pixels.
type canvas struct {
	img    *image.RGBA
	k      float64
	ox, oy float64
}

func (c canvas) px(x, y float64) (float64, float64) { return c.ox + x*c.k, c.oy + y*c.k }

func (c canvas) face(s textStyle) font.Face {
	f, err := opentype.NewFace(s.font, &opentype.FaceOptions{Size: s.size * c.k, DPI: 72, Hinting: font.HintingNone})
	if err != nil {
		panic(err)
	}

	return f
}

// width is a line's advance in points, letter spacing included.
func (c canvas) width(s textStyle, text string) float64 {
	face := c.face(s)
	defer face.Close()
	n := len([]rune(text))
	w := float64(font.MeasureString(face, text)) / 64 / c.k

	return w + float64(max(n-1, 0))*s.size*s.tracking/100
}

type align int

const (
	alignCenter align = iota
	alignLeft
	alignRight
)

// line draws one line in the box [left, right] whose top is top, all in
// points, with Flutter's even leading. It returns the line's height.
func (c canvas) line(s textStyle, text string, left, right, top float64, a align) float64 {
	w := c.width(s, text)
	x := left
	switch a {
	case alignCenter:
		x = left + (right-left-w)/2
	case alignRight:
		x = right - w
	}
	face := c.face(s)
	defer face.Close()
	m := face.Metrics()
	asc, desc := float64(m.Ascent)/64, float64(m.Descent)/64
	px, py := c.px(x, top)
	baseline := py + (s.line*c.k-(asc+desc))/2 + asc
	d := font.Drawer{Dst: c.img, Src: image.NewUniform(s.color), Face: face, Dot: fixed.P(0, 0)}
	d.Dot = fixed.Point26_6{X: fixed.Int26_6(px * 64), Y: fixed.Int26_6(baseline * 64)}
	if s.tracking == 0 {
		d.DrawString(text)
	} else {
		gap := fixed.Int26_6(s.size * s.tracking / 100 * c.k * 64)
		for _, r := range text {
			d.DrawString(string(r))
			d.Dot.X += gap
		}
	}

	return s.line
}

// fitLine is the cover's one-line title: shrunk to fit, never wrapped.
func (c canvas) fitLine(s textStyle, text string, left, right, top float64, a align) {
	if w := c.width(s, text); w > right-left {
		s = s.scaled((right - left) / w)
	}
	c.line(s, text, left, right, top, a)
}

// wrap breaks text into lines no wider than width points, at most max
// lines; the last one ends in "…" when text is left over.
func (c canvas) wrap(s textStyle, text string, width float64, most int) []string {
	var lines []string
	for _, para := range strings.Split(text, "\n") {
		cur := ""
		for _, word := range strings.Fields(para) {
			try := strings.TrimSpace(cur + " " + word)
			if cur != "" && c.width(s, try) > width {
				lines = append(lines, cur)
				cur = word
				continue
			}
			cur = try
		}
		lines = append(lines, cur)
	}
	if most > 0 && len(lines) > most {
		last := []rune(strings.Join(lines[most-1:], " "))
		for len(last) > 0 && c.width(s, string(last)+"…") > width {
			last = last[:len(last)-1]
		}
		lines = append(lines[:most-1], strings.TrimRight(string(last), " ")+"…")
	}

	return lines
}

// fill paints a rectangle in points.
func (c canvas) fill(x, y, w, h float64, col color.Color) {
	x0, y0 := c.px(x, y)
	x1, y1 := c.px(x+w, y+h)
	r := image.Rect(round(x0), round(y0), round(x1), round(y1))
	draw.Draw(c.img, r, image.NewUniform(col), image.Point{}, draw.Over)
}

func round(v float64) int {
	if v < 0 {
		return int(v - 0.5)
	}

	return int(v + 0.5)
}
