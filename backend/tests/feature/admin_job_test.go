package feature_test

import (
	"archive/zip"
	"bytes"
	"image"
	"image/color"
	jpg "image/jpeg"
	"slices"
	"strings"
	"testing"

	"go.laravel.com/db"
	"go.laravel.com/laraveltest"
	"go.laravel.com/model"
	"go.laravel.com/storage"

	"app/database/factories"
	"app/models"
	"app/tests"
)

// withPhotoFiles stores a small JPEG for every photo of the order's book,
// except the second photo, sent as HEIC, and the third, never uploaded.
func withPhotoFiles(t *testing.T, client *laraveltest.Client, orderID string) (heic, missing string) {
	t.Helper()
	ctx := client.Context()
	order, err := model.Query[models.Order]().Find(ctx, orderID)
	if err != nil {
		t.Fatal(err)
	}
	ids, err := model.Query[models.BookPhoto]().WhereEq("book_id", order.BookID).OrderBy("position").Pluck[string](ctx, "photo_id")
	if err != nil {
		t.Fatal(err)
	}
	img := image.NewRGBA(image.Rect(0, 0, 400, 300))
	for i := range img.Pix {
		img.Pix[i] = 200
	}
	img.Set(0, 0, color.Black)
	var file bytes.Buffer
	if err := jpg.Encode(&file, img, nil); err != nil {
		t.Fatal(err)
	}
	for i, id := range ids {
		path, kind, content := "photos/"+id+".jpg", "image/jpeg", file.Bytes()
		switch i {
		case 1:
			path, kind, content = "photos/"+id+".heic", "image/heic", []byte("\x00\x00\x00\x18ftypheic")
		case 2:
			if _, err := model.Query[models.Photo]().WhereEq("id", id).Update(ctx, db.Values{"status": models.PhotoPending}); err != nil {
				t.Fatal(err)
			}
			continue
		}
		if err := storage.Put(ctx, path, content); err != nil {
			t.Fatal(err)
		}
		if _, err := model.Query[models.Photo]().WhereEq("id", id).Update(ctx, db.Values{"path": path, "content_type": kind}); err != nil {
			t.Fatal(err)
		}
	}

	return ids[1], ids[2]
}

func TestTheJobSheetListsEveryPageAndWhatToCheck(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret), laraveltest.FakeDisk())
	printing, _, awaiting := adminOrders(t, client)
	withPhotoFiles(t, client, printing.ID)
	binder := staff(t, client)
	admin := client.ActingAs(&binder)

	res := admin.Get("/admin/orders/"+printing.ID+"/job").AssertOK().AssertInertia("Admin/Orders/Job").
		AssertPropCount("pages", 32).
		AssertProp("pages.0.number", 1).
		AssertProp("pages.0.layout", "title").
		AssertProp("pages.1.photos.0.name", "page-002-a").
		AssertProp("slip.name", "Tolu Adeyemi").
		AssertProp("slip.isGift", true).
		AssertProp("slip.from", customerName(t, client, printing.ID)).
		AssertProp("slip.total", nil) // the gift hides its price
	for _, want := range []string{"HEIC photo; crop it by hand", "isn't in the photos", "No spine text"} {
		if !strings.Contains(res.Body, want) {
			t.Errorf("the warnings don't say %q", want)
		}
	}

	order, _ := model.Query[models.Order]().Find(client.Context(), printing.ID)
	order.Delivery.V.HidePrice = false
	if err := model.Save(client.Context(), &order); err != nil {
		t.Fatal(err)
	}
	admin.Get("/admin/orders/"+printing.ID+"/job").AssertProp("slip.total", 48500)

	admin.Get("/admin/orders/" + awaiting.ID + "/job").AssertNotFound()
	admin.Get("/admin/orders/" + awaiting.ID + "/photos").AssertNotFound()
	customer := client.Create(factories.User)
	client.ActingAs(&customer).Get("/admin/orders/" + printing.ID + "/job").AssertForbidden()
	client.ActingAs(&customer).Get("/admin/orders/" + printing.ID + "/photos").AssertForbidden()
	client.NewBrowser().Get("/admin/orders/" + printing.ID + "/photos").AssertRedirect("/admin/login")
}

func TestThePhotosDownloadCroppedInPageOrder(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret), laraveltest.FakeDisk())
	printing, _, _ := adminOrders(t, client)
	heic, missing := withPhotoFiles(t, client, printing.ID)
	binder := staff(t, client)

	order, err := model.Query[models.Order]().Find(client.Context(), printing.ID)
	if err != nil {
		t.Fatal(err)
	}
	res := client.ActingAs(&binder).Get("/admin/orders/" + printing.ID + "/photos").AssertOK().
		AssertDownload(order.Reference + "-photos.zip")
	z, err := zip.NewReader(strings.NewReader(res.Body), int64(len(res.Body)))
	if err != nil {
		t.Fatal(err)
	}
	files := map[string]*zip.File{}
	var names []string
	for _, f := range z.File {
		files[f.Name] = f
		names = append(names, f.Name)
	}

	// Page 2 is the cover photo in a gallery slot: 137 × 110 points at 300 DPI.
	page2, ok := files["pages/page-002-a.jpg"]
	if !ok {
		t.Fatalf("no page 2 in %v", names)
	}
	r, _ := page2.Open()
	cfg, err := jpg.DecodeConfig(r)
	if err != nil || cfg.Width != 1837 || cfg.Height != 1475 {
		t.Errorf("page 2 is %dx%d (%v), want 1837x1475", cfg.Width, cfg.Height, err)
	}
	for _, want := range []string{"originals/page-002-a.jpg", "cover/cover-photo.jpg"} {
		if files[want] == nil {
			t.Errorf("no %s", want)
		}
	}
	var byHand int
	var pages []string
	for _, n := range names {
		if strings.HasPrefix(n, "crop-by-hand/") && strings.HasSuffix(n, ".heic") {
			byHand++
		}
		if strings.HasPrefix(n, "pages/") {
			pages = append(pages, n)
		}
	}
	if byHand != 1 {
		t.Errorf("%d HEIC photos to crop by hand, want 1 (%s)", byHand, heic)
	}
	// 34 photos fill 32 pages less the title page; the HEIC and the missing one aren't cropped.
	if want := countPlaced(t, client, printing.ID) - 2; len(pages) != want {
		t.Errorf("%d cropped pages, want %d (missing %s)", len(pages), want, missing)
	}
	if !slices.IsSorted(pages) || pages[len(pages)-1] > "pages/page-033" {
		t.Errorf("pages aren't in page order, numbered 1–32: %v", pages)
	}
}

func countPlaced(t *testing.T, client *laraveltest.Client, orderID string) int {
	t.Helper()
	order, _ := model.Query[models.Order]().Find(client.Context(), orderID)
	book, err := model.Find[models.Book](client.Context(), order.BookID)
	if err != nil {
		t.Fatal(err)
	}
	n := 0
	for _, s := range book.Spreads.V {
		for _, p := range []models.Page{s.Left, s.Right} {
			for _, slot := range p.Slots {
				if slot != nil {
					n++
				}
			}
		}
	}

	return n
}

func customerName(t *testing.T, client *laraveltest.Client, orderID string) string {
	t.Helper()
	order, _ := model.Query[models.Order]().Find(client.Context(), orderID)
	u, err := model.Find[models.User](client.Context(), order.UserID)
	if err != nil {
		t.Fatal(err)
	}

	return u.DisplayName()
}
