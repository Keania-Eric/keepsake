package feature_test

import (
	"testing"

	"app/tests"
)

type checkoutDetailsJSON struct {
	Me    *map[string]any `json:"me"`
	Gift  *map[string]any `json:"gift"`
	Email *string         `json:"email"`
}

func TestCheckoutDetailsPrefillFromPaidOrders(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	paystack := newFakePaystack(client)
	_, app := signedIn(t, client)
	_, other := signedIn(t, client)
	rec := tests.Contract(t)
	paystack.Status = "success"

	rec.Record("checkoutDetails", client.WithToken("").GetJSON("/api/v1/checkout-details")).AssertUnauthorized()
	empty := rec.Record("checkoutDetails", app.GetJSON("/api/v1/checkout-details")).AssertOK().JSON[checkoutDetailsJSON]()
	if empty.Me != nil || empty.Gift != nil || empty.Email != nil {
		t.Fatalf("no orders yet, got %+v", empty)
	}

	// An unpaid order isn't checkout's answer yet.
	app.PostJSON("/api/v1/orders", orderBody(uploadedDraft(t, client, app), "gift")).AssertCreated()
	if got := app.GetJSON("/api/v1/checkout-details").AssertOK().JSON[checkoutDetailsJSON](); got.Gift != nil {
		t.Fatalf("unpaid gift prefilled: %+v", got)
	}

	gift := app.PostJSON("/api/v1/orders", orderBody(uploadedDraft(t, client, app), "gift")).AssertCreated().JSON[pendingJSON]()
	app.PostJSON("/api/v1/orders/"+gift.ID+"/confirmations", nil).AssertOK()
	me := orderBody(uploadedDraft(t, client, app), "me")
	me["email"] = "tolu@example.com"
	mine := app.PostJSON("/api/v1/orders", me).AssertCreated().JSON[pendingJSON]()
	app.PostJSON("/api/v1/orders/"+mine.ID+"/confirmations", nil).AssertOK()

	got := rec.Record("checkoutDetails", app.GetJSON("/api/v1/checkout-details")).AssertOK().JSON[checkoutDetailsJSON]()
	if got.Me == nil || (*got.Me)["address"] != "14 Bourdillon Rd, Ikoyi" || (*got.Me)["for"] != "me" {
		t.Fatalf("me = %+v", got.Me)
	}
	if got.Gift == nil || (*got.Gift)["name"] != "Tolu Adeyemi" || (*got.Gift)["note"] != "" {
		t.Fatalf("gift = %+v, want the recipient without the note", got.Gift)
	}
	if got.Email == nil || *got.Email != "tolu@example.com" {
		t.Fatalf("email = %v, want the newest", got.Email)
	}

	if theirs := other.GetJSON("/api/v1/checkout-details").AssertOK().JSON[checkoutDetailsJSON](); theirs.Me != nil || theirs.Email != nil {
		t.Fatalf("another buyer sees %+v", theirs)
	}
}
