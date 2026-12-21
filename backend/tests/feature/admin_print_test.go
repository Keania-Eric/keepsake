package feature_test

import (
	"bytes"
	"fmt"
	"image"
	"regexp"
	"strings"
	"testing"

	_ "image/jpeg"

	"go.laravel.com/laraveltest"
	"go.laravel.com/model"

	"app/database/factories"
	"app/models"
	"app/tests"
)

// pdfImages decodes every page image of a print file, in order.
func pdfImages(t *testing.T, pdf string) []image.Image {
	t.Helper()
	var out []image.Image
	for _, m := range regexp.MustCompile(`(?s)/DCTDecode /Length (\d+) >>\nstream\n`).FindAllStringSubmatchIndex(pdf, -1) {
		var n int
		fmt.Sscan(pdf[m[2]:m[3]], &n)
		img, _, err := image.Decode(bytes.NewReader([]byte(pdf[m[1] : m[1]+n])))
		if err != nil {
			t.Fatal(err)
		}
		out = append(out, img)
	}

	return out
}

func TestTheBinderyDownloadsThePagesAndCoverAsPrintPDFs(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret), laraveltest.FakeDisk())
	printing, _, awaiting := adminOrders(t, client)
	withPhotoFiles(t, client, printing.ID)
	binder := staff(t, client)
	admin := client.ActingAs(&binder)
	order, err := model.Query[models.Order]().Find(client.Context(), printing.ID)
	if err != nil || order.Job == nil {
		t.Fatalf("order %+v: %v", order, err)
	}
	name := fmt.Sprintf("job-%04d", *order.Job)

	pages := admin.Get("/admin/orders/" + printing.ID + "/print/pages").AssertOK().AssertDownload(name + "-pages.pdf")
	if !strings.HasPrefix(pages.Body, "%PDF-") {
		t.Fatal("pages aren't a PDF")
	}
	images := pdfImages(t, pages.Body)
	if len(images) != 32 {
		t.Fatalf("%d pages, want the book's 32", len(images))
	}
	// Page 2 is the cover photo in the gallery frame (a grey test JPEG).
	b := images[1].Bounds()
	r, g, bl, _ := images[1].At(b.Dx()/2, b.Dy()*2/5).RGBA()
	if r>>8 < 185 || r>>8 > 215 || g>>8 < 185 || bl>>8 > 215 {
		t.Errorf("page 2's frame is (%d, %d, %d), want the grey photo", r>>8, g>>8, bl>>8)
	}
	if b.Dx() != 2476 {
		t.Errorf("pages are %d px wide, want 8 in + bleed at 300 DPI", b.Dx())
	}

	cover := admin.Get("/admin/orders/" + printing.ID + "/print/cover").AssertOK().AssertDownload(name + "-cover.pdf")
	if n := len(pdfImages(t, cover.Body)); n != 1 {
		t.Errorf("cover has %d pages, want 1", n)
	}

	admin.Get("/admin/orders/" + printing.ID + "/print/spine").AssertNotFound()
	admin.Get("/admin/orders/" + awaiting.ID + "/print/pages").AssertNotFound()
	customer := client.Create(factories.User)
	client.ActingAs(&customer).Get("/admin/orders/" + printing.ID + "/print/pages").AssertForbidden()
	client.NewBrowser().Get("/admin/orders/" + printing.ID + "/print/cover").AssertRedirect("/admin/login")
}
