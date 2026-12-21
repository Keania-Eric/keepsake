package printfiles

import (
	"bytes"
	"encoding/binary"
	"errors"
	"hash/crc32"
	"testing"
)

// jpegHeader is the start of a baseline JPEG claiming w×h pixels: enough for
// the decoder to allocate, with no picture behind it.
func jpegHeader(w, h uint16) []byte {
	b := []byte{0xFF, 0xD8, 0xFF, 0xE0, 0, 16, 'J', 'F', 'I', 'F', 0, 1, 1, 0, 0, 1, 0, 1, 0, 0}
	b = append(b, 0xFF, 0xC0, 0, 17, 8)
	b = binary.BigEndian.AppendUint16(b, h)
	b = binary.BigEndian.AppendUint16(b, w)

	return append(b, 3, 1, 0x11, 0, 2, 0x11, 0, 3, 0x11, 0)
}

func pngHeader(w, h uint32) []byte {
	ihdr := binary.BigEndian.AppendUint32([]byte("IHDR"), w)
	ihdr = binary.BigEndian.AppendUint32(ihdr, h)
	ihdr = append(ihdr, 16, 6, 0, 0, 0) // 16-bit RGBA: 8 bytes a pixel
	b := append([]byte("\x89PNG\r\n\x1a\n"), 0, 0, 0, 13)
	b = append(b, ihdr...)

	return binary.BigEndian.AppendUint32(b, crc32.ChecksumIEEE(ihdr))
}

func TestPhotosTooLargeToDecodeAreRefusedFromTheirHeader(t *testing.T) {
	for name, data := range map[string][]byte{
		"jpeg 65535×65535": jpegHeader(65535, 65535),
		"png 10000×10000":  pngHeader(10000, 10000),
	} {
		if err := CheckSize(bytes.NewReader(data)); !errors.Is(err, ErrTooLarge) {
			t.Errorf("%s: CheckSize = %v, want ErrTooLarge", name, err)
		}
		if _, err := Decode(data); !errors.Is(err, ErrTooLarge) {
			t.Errorf("%s: Decode = %v, want ErrTooLarge", name, err)
		}
	}
	// The largest phone photos (200 MP) and ordinary PNGs still print.
	for name, data := range map[string][]byte{
		"jpeg 16320×12240": jpegHeader(16320, 12240),
		"png 4000×3000":    pngHeader(4000, 3000),
		"not an image":     []byte("hello"),
	} {
		if err := CheckSize(bytes.NewReader(data)); err != nil {
			t.Errorf("%s: CheckSize = %v, want nil", name, err)
		}
	}
}
