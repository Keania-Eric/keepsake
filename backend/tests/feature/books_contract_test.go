package feature_test

import (
	"testing"

	"go.laravel.com/laraveltest"
	"go.laravel.com/model"

	"app/models"
	"app/tests"
)

// TestBooksContract produces every documented books and photos response.
// Run with CONTRACT_OUT set, then: python3 -I openapi/check.py --responses <dir>
func TestBooksContract(t *testing.T) {
	client := tests.New(t, laraveltest.FakeDisk())
	_, app := signedIn(t, client)
	_, other := signedIn(t, client)
	anon := client.WithToken("")
	rec := tests.Contract(t)
	missing := "/api/v1/books/01a29700-0000-7000-8000-000000000001"

	rec.Record("listBooks", anon.GetJSON("/api/v1/books")).AssertUnauthorized()
	rec.Record("currentDraft", anon.GetJSON("/api/v1/books/current-draft")).AssertUnauthorized()
	rec.Record("currentDraft", app.GetJSON("/api/v1/books/current-draft")).AssertNoContent()
	rec.Record("startDraft", anon.PostJSON("/api/v1/books", map[string]any{"photos": picks(10, 10)})).AssertUnauthorized()
	rec.Record("startDraft", app.PostJSON("/api/v1/books", map[string]any{"photos": picks(10, 10)[:3]})).AssertUnprocessable()
	draft := rec.Record("startDraft", app.PostJSON("/api/v1/books", map[string]any{"photos": picks(4032, 3024)})).AssertCreated().JSON[newDraft]()
	book := "/api/v1/books/" + draft.Book.ID
	rec.Record("currentDraft", app.GetJSON("/api/v1/books/current-draft")).AssertOK()

	for op, path := range map[string]string{"listBookPhotos": "/photos", "listChapters": "/chapters", "nameIdeas": "/name-ideas", "printCheck": "/print-check", "listSpreads": "/spreads"} {
		rec.Record(op, app.GetJSON(book+path)).AssertOK()
		rec.Record(op, app.GetJSON(missing+path)).AssertNotFound()
		rec.Record(op, anon.GetJSON(book+path)).AssertUnauthorized()
	}

	rec.Record("updateBook", app.PatchJSON(book, map[string]any{"title": "Detty December", "subtitle": "Lagos · 2025"})).AssertOK()
	rec.Record("updateBook", app.PatchJSON(book, map[string]any{"format": "spiral"})).AssertUnprocessable()
	rec.Record("updateBook", app.PatchJSON(missing, map[string]any{"title": "x"})).AssertNotFound()
	rec.Record("updateBook", anon.PatchJSON(book, map[string]any{"title": "x"})).AssertUnauthorized()

	spreads := app.GetJSON(book + "/spreads").AssertOK().JSON[spreadsJSON]()
	stale := spreads
	spreads = rec.Record("saveSpreads", app.PutJSON(book+"/spreads", spreads)).AssertOK().JSON[spreadsJSON]()
	rec.Record("saveSpreads", app.PutJSON(book+"/spreads", stale)).AssertConflict()
	rec.Record("saveSpreads", app.PutJSON(book+"/spreads", spreadsJSON{Revision: spreads.Revision})).AssertUnprocessable()
	rec.Record("saveSpreads", app.PutJSON(missing+"/spreads", spreads)).AssertNotFound()
	rec.Record("saveSpreads", anon.PutJSON(book+"/spreads", spreads)).AssertUnauthorized()

	photo := "/api/v1/photos/" + draft.Photos[0].ID
	rec.Record("confirmPhotoUpload", app.PostJSON(photo+"/uploaded", nil)).AssertUnprocessable()
	rec.Record("photoUploadTarget", app.PostJSON(photo+"/upload", map[string]any{"content_type": "image/gif", "bytes": 1})).AssertUnprocessable()
	to := rec.Record("photoUploadTarget", app.PostJSON(photo+"/upload", map[string]any{"content_type": "image/jpeg", "bytes": len(jpeg)})).AssertOK().JSON[target]()
	put(t, client, to, jpeg)
	rec.Record("confirmPhotoUpload", app.PostJSON(photo+"/uploaded", nil)).AssertOK()
	rec.Record("photoUploadTarget", app.PostJSON(photo+"/upload", map[string]any{"content_type": "image/jpeg", "bytes": 1})).AssertConflict()
	for op, path := range map[string]string{"photoUploadTarget": "/upload", "confirmPhotoUpload": "/uploaded"} {
		rec.Record(op, other.PostJSON(photo+path, map[string]any{"content_type": "image/jpeg", "bytes": 1})).AssertNotFound()
		rec.Record(op, anon.PostJSON(photo+path, nil)).AssertUnauthorized()
	}

	copied := rec.Record("duplicateBook", app.PostJSON(book+"/copies", nil)).AssertCreated().JSON[bookJSON]()
	rec.Record("duplicateBook", app.PostJSON(missing+"/copies", nil)).AssertNotFound()
	rec.Record("duplicateBook", anon.PostJSON(book+"/copies", nil)).AssertUnauthorized()
	rec.Record("listBooks", app.GetJSON("/api/v1/books")).AssertOK()

	if _, err := model.Query[models.Book]().WhereEq("id", draft.Book.ID).Update(client.Context(), map[string]any{"status": models.BookOrdered, "edition": 1}); err != nil {
		t.Fatal(err)
	}
	rec.Record("updateBook", app.PatchJSON(book, map[string]any{"title": "x"})).AssertConflict()
	rec.Record("deleteDraft", app.DeleteJSON(book)).AssertConflict()
	rec.Record("deleteDraft", app.DeleteJSON(missing)).AssertNotFound()
	rec.Record("deleteDraft", anon.DeleteJSON(book)).AssertUnauthorized()
	rec.Record("deleteDraft", app.DeleteJSON("/api/v1/books/"+copied.ID)).AssertNoContent()
	rec.Record("listBooks", app.GetJSON("/api/v1/books")).AssertOK()
}
