package feature_test

import (
	"net/url"
	"strings"
	"testing"

	"go.laravel.com/laraveltest"
	"go.laravel.com/webtest"

	"app/database/factories"
	"app/tests"
)

// call sends method to path with an empty body.
func call(c *laraveltest.Client, method, path string) *webtest.Response {
	switch method {
	case "POST":
		return c.PostJSON(path, map[string]any{})
	case "PUT":
		return c.PutJSON(path, map[string]any{})
	case "PATCH":
		return c.PatchJSON(path, map[string]any{})
	case "DELETE":
		return c.DeleteJSON(path)
	}

	return c.GetJSON(path)
}

func TestNoCustomerCanReachAnotherCustomersBook(t *testing.T) {
	client := tests.New(t)
	_, owner := signedIn(t, client)
	_, other := signedIn(t, client)
	draft := startDraft(t, owner)
	book := "/api/v1/books/" + draft.Book.ID

	for _, r := range []struct{ method, path string }{
		{"POST", book + "/copies"},
		{"GET", book + "/photos"},
		{"GET", book + "/chapters"},
		{"GET", book + "/name-ideas"},
		{"GET", book + "/print-check"},
		{"GET", book + "/spreads"},
		{"PUT", book + "/spreads"},
		{"POST", "/api/v1/photos/" + draft.Photos[0].ID + "/upload"},
		{"POST", "/api/v1/photos/" + draft.Photos[0].ID + "/uploaded"},
		{"PATCH", book},
		{"DELETE", book}, // last: if it got through, the rest would 404 anyway
	} {
		if res := call(other, r.method, r.path); res.Status != 404 {
			t.Errorf("%s %s by another customer: %d, want 404", r.method, r.path, res.Status)
		}
		if res := call(client, r.method, r.path); res.Status != 401 {
			t.Errorf("%s %s signed out: %d, want 401", r.method, r.path, res.Status)
		}
	}

	// Their lists never show it, and it's still the owner's, unchanged.
	if body := other.GetJSON("/api/v1/books").AssertOK().Body; strings.Contains(body, draft.Book.ID) {
		t.Error("another customer's book list shows it")
	}
	other.GetJSON("/api/v1/books/current-draft").AssertNoContent()
	other.GetJSON("/api/v1/orders/active").AssertNoContent()
	owner.GetJSON(book + "/spreads").AssertOK()
	client.AssertDatabaseCount("books", 1)
}

func TestABookCanOnlyUseItsOwnPhotos(t *testing.T) {
	client := tests.New(t)
	_, owner := signedIn(t, client)
	_, other := signedIn(t, client)
	mine := startDraft(t, owner)
	theirPhoto := startDraft(t, other).Photos[0].ID
	book := "/api/v1/books/" + mine.Book.ID

	spreads := owner.GetJSON(book + "/spreads").AssertOK().JSON[spreadsJSON]()
	page := spreads.Spreads[1]["left"].(map[string]any)
	slots := page["slots"].([]any)
	slots[0] = map[string]any{"photo_id": theirPhoto, "adjust": map[string]any{"zoom": 1}}
	owner.PutJSON(book+"/spreads", spreads).AssertInvalid("spreads.1.left.slots.0.photo_id")

	cover := map[string]any{"template": "photo_wrap", "wrap_mode": "full_photo", "shade": "sage", "type": "quiet", "wrap_photo_id": theirPhoto}
	owner.PatchJSON(book, map[string]any{"cover": cover}).AssertInvalid("cover.wrap_photo_id")
}

func TestCustomersCantOpenTheAdmin(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	order, app := paidOrder(t, client)
	report := app.PostJSON("/api/v1/support/reports", map[string]any{"order_id": order.ID, "reason": "delivery", "message": "Where is it?"}).
		AssertCreated().JSON[struct {
		ID string `json:"id"`
	}]().ID
	customer := client.Create(factories.User)
	asCustomer, signedOut := client.ActingAs(&customer), client.NewBrowser()

	o, s := "/admin/orders/"+order.ID, "/admin/support/"+report
	for _, r := range []struct{ method, path string }{
		{"GET", "/admin"},
		{"GET", "/admin/orders"},
		{"GET", o},
		{"PATCH", o},
		{"POST", o + "/stages"},
		{"GET", o + "/job"},
		{"GET", o + "/photos"},
		{"GET", o + "/print/pages"},
		{"GET", o + "/print/cover"},
		{"PATCH", o + "/delivery"},
		{"GET", "/admin/customers"},
		{"GET", "/admin/customers/" + customer.ID.String()},
		{"GET", "/admin/support"},
		{"GET", s},
		{"PATCH", s},
		{"POST", s + "/notes"},
		{"GET", "/admin/settings"},
		{"PATCH", "/admin/settings"},
		{"GET", "/admin/prices"},
		{"POST", "/admin/prices"},
		{"GET", "/admin/staff"},
		{"PATCH", "/admin/staff/" + customer.ID.String()},
		{"DELETE", "/admin/staff/" + customer.ID.String()},
	} {
		var res, out *webtest.Response
		switch r.method {
		case "GET":
			res, out = asCustomer.Get(r.path), signedOut.Get(r.path)
		case "POST":
			res, out = asCustomer.Post(r.path, url.Values{}), signedOut.Post(r.path, url.Values{})
		case "PATCH":
			res, out = asCustomer.Patch(r.path, url.Values{}), signedOut.Patch(r.path, url.Values{})
		case "DELETE":
			res, out = asCustomer.Delete(r.path), signedOut.Delete(r.path)
		}
		if res.Status != 403 {
			t.Errorf("customer %s %s: %d, want 403", r.method, r.path, res.Status)
		}
		first := out
		if len(out.Redirects) > 0 {
			first = out.Redirects[0]
		}
		if first.Status == 419 {
			continue // refused before sign-in is checked: no CSRF token
		}
		if loc := first.Header.Get("Location"); first.Status < 300 || first.Status >= 400 || !strings.HasSuffix(loc, "/admin/login") {
			t.Errorf("signed out %s %s: %d to %q, want a redirect to /admin/login", r.method, r.path, first.Status, loc)
		}
	}
}
