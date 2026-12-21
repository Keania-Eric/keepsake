package printfiles

import (
	"bytes"
	"encoding/binary"
	"image"
	"image/color"
	"testing"

	"app/models"
)

var (
	red  = color.RGBA{255, 0, 0, 255}
	blue = color.RGBA{0, 0, 255, 255}
)

// halves is a w×h photo, red then blue, split down the middle (or across).
func halves(w, h int, across bool) image.Image {
	img := image.NewRGBA(image.Rect(0, 0, w, h))
	for y := range h {
		for x := range w {
			c := red
			if (!across && x >= w/2) || (across && y >= h/2) {
				c = blue
			}
			img.Set(x, y, c)
		}
	}

	return img
}

func colour(t *testing.T, img image.Image, x, y int) string {
	t.Helper()
	r, g, b, _ := img.At(x, y).RGBA()
	switch {
	case r > 0xE000 && g < 0x2000 && b < 0x2000:
		return "red"
	case b > 0xE000 && r < 0x2000 && g < 0x2000:
		return "blue"
	case r > 0xE000 && g > 0xE000 && b > 0xE000:
		return "paper"
	}

	return "mixed"
}

func TestCropMatchesTheEditor(t *testing.T) {
	wide := Photo{Image: halves(400, 200, false)}
	slot := image.Pt(100, 100)
	cases := []struct {
		name   string
		photo  Photo
		adjust models.Adjust
		want   map[image.Point]string
	}{
		{"fill crops the sides", wide, models.Adjust{Zoom: 1},
			map[image.Point]string{{10, 50}: "red", {90, 50}: "blue"}},
		{"fit leaves paper", wide, models.Adjust{Zoom: 1, Fit: true},
			map[image.Point]string{{50, 10}: "paper", {10, 50}: "red", {90, 50}: "blue"}},
		{"flip mirrors", wide, models.Adjust{Zoom: 1, Flipped: true},
			map[image.Point]string{{10, 50}: "blue", {90, 50}: "red"}},
		{"a quarter turn is clockwise", wide, models.Adjust{Zoom: 1, QuarterTurns: 1},
			map[image.Point]string{{50, 10}: "red", {50, 90}: "blue"}},
		// Red over blue: a clockwise turn puts the top on the right (a mirror would put it left).
		{"a quarter turn is not a mirror", Photo{Image: halves(400, 200, true)}, models.Adjust{Zoom: 1, QuarterTurns: 1},
			map[image.Point]string{{90, 50}: "red", {10, 50}: "blue"}},
		{"zoom and pan", wide, models.Adjust{Zoom: 2, OffsetX: 0.25},
			map[image.Point]string{{70, 50}: "red", {90, 50}: "blue"}},
		{"zoom without pan", wide, models.Adjust{Zoom: 2},
			map[image.Point]string{{70, 50}: "blue", {30, 50}: "red"}},
		{"panning past the edge shows paper", wide, models.Adjust{Zoom: 1, OffsetX: 0.5},
			map[image.Point]string{{20, 50}: "paper", {70, 50}: "red"}},
		// Camera held sideways: stored 200×400 red over blue, shown turned clockwise.
		{"camera orientation", Photo{Image: halves(200, 400, true), Orientation: 6}, models.Adjust{Zoom: 1},
			map[image.Point]string{{10, 50}: "blue", {90, 50}: "red"}},
		{"mirrored orientation", Photo{Image: halves(400, 200, false), Orientation: 2}, models.Adjust{Zoom: 1},
			map[image.Point]string{{10, 50}: "blue", {90, 50}: "red"}},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			out := Crop(c.photo, slot, c.adjust)
			if out.Bounds().Size() != slot {
				t.Fatalf("size %v", out.Bounds().Size())
			}
			for at, want := range c.want {
				if got := colour(t, out, at.X, at.Y); got != want {
					t.Errorf("at %v: %s, want %s", at, got, want)
				}
			}
		})
	}
}

func TestSlotsPrintAt300DPI(t *testing.T) {
	if s, _ := SlotSize("full_bleed"); s != image.Pt(2400, 2387) {
		t.Errorf("full bleed %v", s)
	}
	if _, ok := SlotSize("title"); ok {
		t.Error("a title page has no photo slot")
	}
}

// exifJPEG is the start of a JPEG whose EXIF says orientation o.
func exifJPEG(order binary.AppendByteOrder, mark string, o uint16) []byte {
	tiff := []byte(mark)
	tiff = order.AppendUint16(tiff, 42)
	tiff = order.AppendUint32(tiff, 8)
	tiff = order.AppendUint16(tiff, 1)
	tiff = order.AppendUint16(tiff, 0x0112)
	tiff = order.AppendUint16(tiff, 3)
	tiff = order.AppendUint32(tiff, 1)
	tiff = order.AppendUint16(tiff, o)
	tiff = append(tiff, 0, 0)
	seg := append([]byte("Exif\x00\x00"), tiff...)
	out := []byte{0xFF, 0xD8, 0xFF, 0xE1}
	out = binary.BigEndian.AppendUint16(out, uint16(len(seg)+2))

	return append(append(out, seg...), 0xFF, 0xDA, 0, 2)
}

func TestReadsTheCameraOrientation(t *testing.T) {
	for _, c := range []struct {
		data []byte
		want int
	}{
		{exifJPEG(binary.BigEndian, "MM", 6), 6},
		{exifJPEG(binary.LittleEndian, "II", 8), 8},
		{[]byte{0xFF, 0xD8, 0xFF, 0xDA, 0, 2}, 1},
		{[]byte("\x89PNG\r\n\x1a\n"), 1},
		{bytes.Repeat([]byte{0xFF}, 3), 1},
	} {
		if got := orientation(c.data); got != c.want {
			t.Errorf("orientation %d, want %d", got, c.want)
		}
	}
}
