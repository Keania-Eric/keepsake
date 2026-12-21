package printfiles

import (
	"bytes"
	"encoding/binary"
	"errors"
	"image"
	"io"

	_ "image/jpeg"
	_ "image/png"

	"golang.org/x/image/math/f64"
)

// Photo is a decoded JPEG or PNG and its EXIF orientation: the editor shows
// photos the right way up, but Go's decoder ignores the orientation.
type Photo struct {
	Image       image.Image
	Orientation int
}

// ErrTooLarge is a photo with more pixels than the server will decode. The
// decoder allocates every pixel up front, so a small crafted file claiming
// 65535×65535 would otherwise take gigabytes.
var ErrTooLarge = errors.New("the photo has more pixels than the server decodes")

// Pixel limits: above any phone camera's JPEG (200 MP); PNGs (screenshots,
// edits) can hold 8 bytes a pixel, so theirs is lower.
const (
	MaxJPEGPixels = 210_000_000
	MaxPNGPixels  = 60_000_000
)

// CheckSize reads only an image's header. It returns ErrTooLarge for one
// past the limits; a header it can't read is left to the decoder, which
// fails on it before allocating.
func CheckSize(r io.Reader) error {
	cfg, format, err := image.DecodeConfig(r)
	if err != nil {
		return nil
	}
	limit := int64(MaxJPEGPixels)
	if format == "png" {
		limit = MaxPNGPixels
	}
	if int64(cfg.Width)*int64(cfg.Height) > limit {
		return ErrTooLarge
	}

	return nil
}

func Decode(data []byte) (Photo, error) {
	if err := CheckSize(bytes.NewReader(data)); err != nil {
		return Photo{}, err
	}
	img, _, err := image.Decode(bytes.NewReader(data))

	return Photo{Image: img, Orientation: orientation(data)}, err
}

// upright maps the decoded pixels onto the photo the right way up, and
// returns that photo's size.
func (p Photo) upright() (f64.Aff3, float64, float64) {
	b := p.Image.Bounds()
	w, h := float64(b.Dx()), float64(b.Dy())
	x0, y0 := float64(b.Min.X), float64(b.Min.Y)
	// Each row: where raw (x, y) lands, as x' = a·x + b·y + c, y' = d·x + e·y + f,
	// with x, y counted from the image's corner.
	var m f64.Aff3
	switch p.Orientation {
	case 2:
		m = f64.Aff3{-1, 0, w, 0, 1, 0}
	case 3:
		m = f64.Aff3{-1, 0, w, 0, -1, h}
	case 4:
		m = f64.Aff3{1, 0, 0, 0, -1, h}
	case 5:
		m = f64.Aff3{0, 1, 0, 1, 0, 0}
	case 6:
		m = f64.Aff3{0, -1, h, 1, 0, 0}
	case 7:
		m = f64.Aff3{0, -1, h, -1, 0, w}
	case 8:
		m = f64.Aff3{0, 1, 0, -1, 0, w}
	default:
		m = f64.Aff3{1, 0, 0, 0, 1, 0}
	}
	m[2] -= m[0]*x0 + m[1]*y0
	m[5] -= m[3]*x0 + m[4]*y0
	if p.Orientation >= 5 && p.Orientation <= 8 {
		return m, h, w
	}

	return m, w, h
}

// orientation reads the EXIF Orientation tag of a JPEG, or 1.
func orientation(data []byte) int {
	if len(data) < 4 || data[0] != 0xFF || data[1] != 0xD8 {
		return 1
	}
	for i := 2; i+4 <= len(data); {
		if data[i] != 0xFF {
			return 1
		}
		marker := data[i+1]
		size := int(binary.BigEndian.Uint16(data[i+2:]))
		if marker == 0xDA || size < 2 || i+2+size > len(data) {
			return 1
		}
		seg := data[i+4 : i+2+size]
		if marker == 0xE1 && bytes.HasPrefix(seg, []byte("Exif\x00\x00")) {
			return tiffOrientation(seg[6:])
		}
		i += 2 + size
	}

	return 1
}

func tiffOrientation(t []byte) int {
	if len(t) < 8 {
		return 1
	}
	var order binary.ByteOrder
	switch string(t[:2]) {
	case "II":
		order = binary.LittleEndian
	case "MM":
		order = binary.BigEndian
	default:
		return 1
	}
	ifd := int(order.Uint32(t[4:]))
	if ifd+2 > len(t) {
		return 1
	}
	n := int(order.Uint16(t[ifd:]))
	for e := range n {
		at := ifd + 2 + 12*e
		if at+12 > len(t) {
			return 1
		}
		if order.Uint16(t[at:]) == 0x0112 {
			return int(order.Uint16(t[at+8:]))
		}
	}

	return 1
}

// Decodable reports whether the server can crop a photo of this type.
// HEIC can't be read without a C library, so the app uploads JPEG instead.
func Decodable(contentType string) bool {
	return contentType == "image/jpeg" || contentType == "image/png"
}
