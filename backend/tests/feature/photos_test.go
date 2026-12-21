package feature_test

import (
	"bytes"
	"net/http"
	"net/http/httptest"
	"net/url"
	"testing"

	"go.laravel.com/laraveltest"

	"app/tests"
)

var jpeg = append([]byte{0xFF, 0xD8, 0xFF, 0xE0, 0, 0x10, 'J', 'F', 'I', 'F', 0, 1}, bytes.Repeat([]byte{7}, 500)...)

type target struct {
	URL       string            `json:"url"`
	Method    string            `json:"method"`
	Headers   map[string]string `json:"headers"`
	ExpiresIn int               `json:"expires_in"`
}

// put sends body to a signed upload URL the way the app will: no token, the
// signed headers only.
func put(t *testing.T, client *laraveltest.Client, to target, body []byte) {
	t.Helper()
	u, err := url.Parse(to.URL)
	if err != nil || to.Method != "PUT" {
		t.Fatalf("target %+v", to)
	}
	client.WithToken("").PutBody(u.RequestURI(), to.Headers["Content-Type"], body).AssertSuccessful()
}

func TestUploadingAPhotoInTheBackground(t *testing.T) {
	client := tests.New(t, laraveltest.FakeDisk())
	user, app := signedIn(t, client)
	draft := startDraft(t, app)
	photo, book := draft.Photos[0], draft.Book.ID
	base := "/api/v1/photos/" + photo.ID

	to := app.PostJSON(base+"/upload", map[string]any{"content_type": "image/jpeg", "bytes": len(jpeg)}).AssertOK().JSON[target]()
	if to.ExpiresIn != 900 || to.Headers["Content-Type"] != "image/jpeg" {
		t.Fatalf("%+v", to)
	}
	put(t, client, to, jpeg)
	client.Disk("local").AssertExists("photos/" + user.ID.String() + "/" + photo.ID + ".jpg")

	got := app.PostJSON(base+"/uploaded", nil).AssertOK().JSON[photoJSON]()
	if got.Status != "uploaded" || got.URL == nil || got.ClientRef != photo.ClientRef {
		t.Fatalf("%+v", got)
	}
	app.PostJSON(base+"/uploaded", nil).AssertOK()
	listed := app.GetJSON("/api/v1/books/" + book + "/photos").AssertOK().JSON[map[string][]photoJSON]()["photos"]
	if len(listed) != 34 || listed[0].ID != photo.ID || listed[0].URL == nil || listed[1].Status != "pending" {
		t.Fatalf("listed: %+v", listed[:2])
	}
	app.PostJSON(base+"/upload", map[string]any{"content_type": "image/jpeg", "bytes": 10}).AssertConflict()
}

func TestABadUploadIsRefusedAndCanBeRetried(t *testing.T) {
	client := tests.New(t, laraveltest.FakeDisk())
	user, app := signedIn(t, client)
	photo := startDraft(t, app).Photos[1]
	base := "/api/v1/photos/" + photo.ID
	path := "photos/" + user.ID.String() + "/" + photo.ID + ".jpg"

	app.PostJSON(base+"/uploaded", nil).AssertUnprocessable().AssertInvalid("photo")
	app.PostJSON(base+"/upload", map[string]any{"content_type": "image/gif", "bytes": 0}).
		AssertUnprocessable().AssertInvalid("content_type", "bytes")
	app.PostJSON(base+"/upload", map[string]any{"content_type": "image/jpeg", "bytes": 60 << 20}).AssertUnprocessable()

	// Not a JPEG, though the header said so.
	text := bytes.Repeat([]byte("not a photo "), 40)
	put(t, client, app.PostJSON(base+"/upload", map[string]any{"content_type": "image/jpeg", "bytes": len(text)}).AssertOK().JSON[target](), text)
	app.PostJSON(base+"/uploaded", nil).AssertUnprocessable().AssertInvalid("photo")
	client.Disk("local").AssertMissing(path)

	// Fewer bytes than declared.
	put(t, client, app.PostJSON(base+"/upload", map[string]any{"content_type": "image/jpeg", "bytes": len(jpeg) + 1}).AssertOK().JSON[target](), jpeg)
	app.PostJSON(base+"/uploaded", nil).AssertUnprocessable()

	// An image bomb: a tiny file claiming 65535×65535 pixels.
	bomb := []byte{0xFF, 0xD8, 0xFF, 0xE0, 0, 16, 'J', 'F', 'I', 'F', 0, 1, 1, 0, 0, 1, 0, 1, 0, 0,
		0xFF, 0xC0, 0, 17, 8, 0xFF, 0xFF, 0xFF, 0xFF, 3, 1, 0x11, 0, 2, 0x11, 0, 3, 0x11, 0}
	put(t, client, app.PostJSON(base+"/upload", map[string]any{"content_type": "image/jpeg", "bytes": len(bomb)}).AssertOK().JSON[target](), bomb)
	app.PostJSON(base+"/uploaded", nil).AssertUnprocessable().AssertInvalid("photo").AssertSee("too large")
	client.Disk("local").AssertMissing(path)

	put(t, client, app.PostJSON(base+"/upload", map[string]any{"content_type": "image/jpeg", "bytes": len(jpeg)}).AssertOK().JSON[target](), jpeg)
	app.PostJSON(base+"/uploaded", nil).AssertOK().AssertJSONPath("status", "uploaded")
}

func TestPhotosBelongToTheirOwner(t *testing.T) {
	client := tests.New(t, laraveltest.FakeDisk())
	_, mine := signedIn(t, client)
	_, theirs := signedIn(t, client)
	id := startDraft(t, mine).Photos[0].ID

	theirs.PostJSON("/api/v1/photos/"+id+"/upload", map[string]any{"content_type": "image/jpeg", "bytes": 10}).AssertNotFound()
	theirs.PostJSON("/api/v1/photos/"+id+"/uploaded", nil).AssertNotFound()
	mine.WithToken("").PostJSON("/api/v1/photos/"+id+"/uploaded", nil).AssertUnauthorized()
}

// The app's browser build uploads from another origin.
func TestSignedUploadsAnswerCORS(t *testing.T) {
	client := tests.New(t, laraveltest.FakeDisk())
	_, app := signedIn(t, client)
	photo := startDraft(t, app).Photos[0]
	to := app.PostJSON("/api/v1/photos/"+photo.ID+"/upload", map[string]any{"content_type": "image/jpeg", "bytes": len(jpeg)}).AssertOK().JSON[target]()
	u, _ := url.Parse(to.URL)

	client.WithHeader("Origin", "http://localhost:8081").WithHeader("Access-Control-Request-Method", "PUT").
		Do(httptest.NewRequest(http.MethodOptions, u.RequestURI(), nil)).
		AssertHeader("Access-Control-Allow-Origin", "*")
}
