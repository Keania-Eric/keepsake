package printfiles

import (
	"bytes"
	"fmt"
	"image"
	"image/jpeg"
	"io"
)

// PDF writes a print file one page at a time: each page is a single image
// at 300 DPI, its trim box inside a 1/8 in bleed. Pages are streamed, so a
// 60-page book never sits in memory whole.
type PDF struct {
	w       io.Writer
	n       int64
	err     error
	offsets map[int]int64
	next    int
	kids    []int
}

// Object 1 is the catalog and 2 the page tree, written last.
func NewPDF(w io.Writer) *PDF {
	p := &PDF{w: w, offsets: map[int]int64{}, next: 3}
	p.printf("%%PDF-1.4\n%%\xe2\xe3\xcf\xd3\n")

	return p
}

func (p *PDF) printf(format string, args ...any) {
	if p.err != nil {
		return
	}
	n, err := fmt.Fprintf(p.w, format, args...)
	p.n += int64(n)
	p.err = err
}

func (p *PDF) write(b []byte) {
	if p.err != nil {
		return
	}
	n, err := p.w.Write(b)
	p.n += int64(n)
	p.err = err
}

func (p *PDF) begin(id int) {
	p.offsets[id] = p.n
	p.printf("%d 0 obj\n", id)
}

func (p *PDF) alloc() int {
	p.next++

	return p.next - 1
}

// AddPage adds img as one page, at DPI.
func (p *PDF) AddPage(img image.Image) error {
	var buf bytes.Buffer
	if err := jpeg.Encode(&buf, img, &jpeg.Options{Quality: 92}); err != nil {
		return err
	}
	b := img.Bounds()
	w, h := pt(b.Dx()), pt(b.Dy())
	bl := BleedInches * 72

	im, content, page := p.alloc(), p.alloc(), p.alloc()
	p.begin(im)
	p.printf("<< /Type /XObject /Subtype /Image /Width %d /Height %d /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /DCTDecode /Length %d >>\nstream\n", b.Dx(), b.Dy(), buf.Len())
	p.write(buf.Bytes())
	p.printf("\nendstream\nendobj\n")

	draw := fmt.Sprintf("q %.3f 0 0 %.3f 0 0 cm /Im0 Do Q", w, h)
	p.begin(content)
	p.printf("<< /Length %d >>\nstream\n%s\nendstream\nendobj\n", len(draw), draw)

	p.begin(page)
	p.printf("<< /Type /Page /Parent 2 0 R /MediaBox [0 0 %.3f %.3f] /BleedBox [0 0 %.3f %.3f] /TrimBox [%.3f %.3f %.3f %.3f] /Resources << /XObject << /Im0 %d 0 R >> >> /Contents %d 0 R >>\nendobj\n",
		w, h, w, h, bl, bl, w-bl, h-bl, im, content)
	p.kids = append(p.kids, page)

	return p.err
}

// Close writes the page tree, catalog and cross-reference table.
func (p *PDF) Close() error {
	p.begin(2)
	p.printf("<< /Type /Pages /Count %d /Kids [", len(p.kids))
	for _, k := range p.kids {
		p.printf(" %d 0 R", k)
	}
	p.printf(" ] >>\nendobj\n")
	p.begin(1)
	p.printf("<< /Type /Catalog /Pages 2 0 R >>\nendobj\n")

	xref := p.n
	p.printf("xref\n0 %d\n0000000000 65535 f \n", p.next)
	for id := 1; id < p.next; id++ {
		p.printf("%010d 00000 n \n", p.offsets[id])
	}
	p.printf("trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n", p.next, xref)

	return p.err
}

// pt converts print pixels to PDF points.
func pt(px int) float64 { return float64(px) * 72 / DPI }
