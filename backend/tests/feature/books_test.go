package feature_test

import (
	"testing"

	"go.laravel.com/model"

	"app/models"
	"app/tests"
)

func TestStartingADraftDoesTheSmartWork(t *testing.T) {
	_, client := signedIn(t, tests.New(t))

	draft := startDraft(t, client)
	b := draft.Book
	if b.Status != "draft" || b.Title != "Untitled book" || b.PhotoCount != 34 || b.PageCount != 32 || b.Revision != 1 || b.PrintReady != 0.96 {
		t.Fatalf("book: %+v", b)
	}
	if len(draft.Photos) != 34 || draft.Photos[9].ClientRef != "ph_1_1" || draft.Photos[0].Status != "pending" ||
		*draft.Photos[0].TakenAt != "2025-12-20T10:00:00+01:00" || draft.Photos[0].URL != nil {
		t.Fatalf("photos: %+v", draft.Photos[:2])
	}

	current := client.GetJSON("/api/v1/books/current-draft").AssertOK().JSON[bookJSON]()
	if current.ID != b.ID {
		t.Fatalf("current draft %s, want %s", current.ID, b.ID)
	}

	client.GetJSON("/api/v1/books/" + b.ID + "/chapters").AssertOK().AssertJSON(map[string]any{"chapters": []map[string]any{
		{"title": "20 Dec", "photo_count": 8}, {"title": "24 Dec", "photo_count": 11},
		{"title": "27 Dec", "photo_count": 6}, {"title": "31 Dec", "photo_count": 9},
	}})
	client.GetJSON("/api/v1/books/"+b.ID+"/name-ideas").AssertOK().
		AssertJSONPath("title", "December 2025").AssertJSONPath("subtitle", "2025")
	client.GetJSON("/api/v1/books/"+b.ID+"/print-check").AssertOK().
		AssertJSONPath("score", 96).AssertJSONPath("chapter_count", 4).AssertJSONPath("blurry_count", 0).
		AssertJSONPath("needs_spine_text", true)

	spreads := client.GetJSON("/api/v1/books/" + b.ID + "/spreads").AssertOK().JSON[spreadsJSON]()
	if spreads.Revision != 1 || len(spreads.Spreads) != 16 {
		t.Fatalf("spreads: revision %d, %d spreads", spreads.Revision, len(spreads.Spreads))
	}
}

func TestNoDraftIsNoContent(t *testing.T) {
	_, client := signedIn(t, tests.New(t))
	client.GetJSON("/api/v1/books/current-draft").AssertNoContent()
	client.GetJSON("/api/v1/books").AssertOK().AssertJSON(map[string]any{"books": []any{}})
}

func TestADraftNeedsTwentyToSixtyGoodPhotos(t *testing.T) {
	_, client := signedIn(t, tests.New(t))
	all := picks(4032, 3024)

	client.PostJSON("/api/v1/books", map[string]any{"photos": all[:19]}).AssertUnprocessable()
	client.PostJSON("/api/v1/books", map[string]any{"photos": append(all, all...)}).AssertUnprocessable()
	all[3]["width"] = 0
	all[4]["taken_at"] = "yesterday"
	all[5]["location"] = map[string]any{"lat": 91, "lng": 0}
	client.PostJSON("/api/v1/books", map[string]any{"photos": all}).AssertUnprocessable().
		AssertInvalid("photos.3.width", "photos.4.taken_at", "photos.5.location.lat")
	client.WithToken("").PostJSON("/api/v1/books", map[string]any{"photos": all}).AssertUnauthorized()
}

func TestSoftPhotosLowerTheScore(t *testing.T) {
	_, client := signedIn(t, tests.New(t))
	draft := client.PostJSON("/api/v1/books", map[string]any{"photos": picks(1600, 1200)}).AssertCreated().JSON[newDraft]()
	check := client.GetJSON("/api/v1/books/" + draft.Book.ID + "/print-check").AssertOK()
	if blurry := check.JSON[map[string]any]()["blurry_count"].(float64); blurry < 1 || draft.Book.PrintReady >= 0.96 {
		t.Fatalf("blurry %v, print ready %v", blurry, draft.Book.PrintReady)
	}
}

func TestBooksBelongToTheirOwner(t *testing.T) {
	client := tests.New(t)
	_, mine := signedIn(t, client)
	_, theirs := signedIn(t, client)
	id := startDraft(t, mine).Book.ID

	theirs.GetJSON("/api/v1/books/" + id + "/chapters").AssertNotFound()
	theirs.PatchJSON("/api/v1/books/"+id, map[string]any{"title": "Mine now"}).AssertNotFound()
	theirs.DeleteJSON("/api/v1/books/" + id).AssertNotFound()
	theirs.GetJSON("/api/v1/books/current-draft").AssertNoContent()
	mine.GetJSON("/api/v1/books/not-a-uuid/spreads").AssertNotFound()
	mine.GetJSON("/api/v1/books/01a29700-0000-7000-8000-000000000001/spreads").AssertNotFound()
}

func TestEditingADraft(t *testing.T) {
	_, client := signedIn(t, tests.New(t))
	draft := startDraft(t, client)
	url := "/api/v1/books/" + draft.Book.ID

	got := client.PatchJSON(url, map[string]any{"title": "Detty December", "subtitle": "Lagos · 2025"}).AssertOK().JSON[bookJSON]()
	if got.Title != "Detty December" || *got.Subtitle != "Lagos · 2025" || got.Revision != 2 {
		t.Fatalf("%+v", got)
	}
	got = client.PatchJSON(url, map[string]any{"spine_text": "DETTY DECEMBER", "subtitle": nil}).AssertOK().JSON[bookJSON]()
	if got.PrintReady != 1 || got.Subtitle != nil || got.Title != "Detty December" {
		t.Fatalf("%+v", got)
	}

	cover := map[string]any{"template": "photo_wrap", "wrap_mode": "above_title", "shade": "sage", "type": "quiet", "wrap_photo_id": draft.Photos[5].ID}
	client.PatchJSON(url, map[string]any{"cover": cover}).AssertOK().AssertJSONPath("cover.wrap_photo_id", draft.Photos[5].ID)
	cover["wrap_photo_id"] = "01a29700-0000-7000-8000-000000000001"
	client.PatchJSON(url, map[string]any{"cover": cover}).AssertUnprocessable().AssertInvalid("cover.wrap_photo_id")
	cover["shade"] = "pink"
	client.PatchJSON(url, map[string]any{"cover": cover}).AssertUnprocessable().AssertInvalid("cover.shade")
	client.PatchJSON(url, map[string]any{}).AssertUnprocessable()
	client.PatchJSON(url, map[string]any{"title": ""}).AssertUnprocessable()
	client.PatchJSON(url, map[string]any{"format": "spiral"}).AssertUnprocessable()
}

func TestOrderedBooksCantChangeButCanBeCopied(t *testing.T) {
	_, client := signedIn(t, tests.New(t))
	draft := startDraft(t, client)
	url := "/api/v1/books/" + draft.Book.ID
	if _, err := model.Query[models.Book]().WhereEq("id", draft.Book.ID).Update(client.Context(), map[string]any{"status": models.BookOrdered, "edition": 1}); err != nil {
		t.Fatal(err)
	}
	spreads := client.GetJSON(url + "/spreads").AssertOK().JSON[spreadsJSON]()

	client.PatchJSON(url, map[string]any{"title": "Too late"}).AssertConflict()
	client.DeleteJSON(url).AssertConflict()
	client.PutJSON(url+"/spreads", spreads).AssertConflict()
	client.GetJSON("/api/v1/books/current-draft").AssertNoContent()

	copied := client.PostJSON(url+"/copies", nil).AssertCreated().JSON[bookJSON]()
	if copied.Status != "draft" || copied.Title != "Untitled book (copy)" || copied.PhotoCount != 34 || copied.Revision != 1 {
		t.Fatalf("%+v", copied)
	}
	shelf := client.GetJSON("/api/v1/books").AssertOK().JSON[map[string][]bookJSON]()["books"]
	if len(shelf) != 2 || shelf[0].Status != "ordered" || shelf[1].ID != copied.ID {
		t.Fatalf("shelf: %+v", shelf)
	}
}

func TestDeletingADraftKeepsPhotosAnotherBookUses(t *testing.T) {
	_, client := signedIn(t, tests.New(t))
	original := startDraft(t, client).Book.ID
	copied := client.PostJSON("/api/v1/books/"+original+"/copies", nil).AssertCreated().JSON[bookJSON]().ID

	client.DeleteJSON("/api/v1/books/" + original).AssertNoContent()
	client.GetJSON("/api/v1/books/"+copied+"/chapters").AssertOK().AssertJSONPath("chapters.0.photo_count", 8)
	if n, _ := model.Query[models.Photo]().Count(client.Context()); n != 34 {
		t.Fatalf("%d photos left", n)
	}

	client.DeleteJSON("/api/v1/books/" + copied).AssertNoContent()
	if n, _ := model.Query[models.Photo]().Count(client.Context()); n != 0 {
		t.Fatalf("%d photos left", n)
	}
}
