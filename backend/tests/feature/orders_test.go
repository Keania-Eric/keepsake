package feature_test

import (
	"fmt"
	"go.laravel.com/laraveltest"
	"strings"
	"testing"
	"time"

	"go.laravel.com/date"
	"go.laravel.com/httpclienttest"

	"app/support/paystack"
	"app/tests"
)

func TestPlacingAnOrderStartsAPaystackPaymentInNaira(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	paystack := newFakePaystack(client)
	_, app := signedIn(t, client)
	book := uploadedDraft(t, client, app)

	got := app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertCreated().JSON[pendingJSON]()

	// 32-page hardcover (₦45,000) delivered in Lagos (₦3,500).
	if got.Total != 48500 || got.Payment.AccessCode == "" || got.Payment.Reference != "ks-"+got.ID {
		t.Fatalf("pending order = %+v", got)
	}
	paystack.AssertSent(func(req *httpclienttest.Request) bool {
		d := req.Data()
		ch, _ := d["channels"].([]any)
		return req.URL == "https://api.paystack.co/transaction/initialize" &&
			req.HasHeader("Authorization", "Bearer "+testSecretKey) &&
			d["amount"] == "4850000" && d["currency"] == "NGN" && d["email"] == "dami@example.com" &&
			d["reference"] == got.Payment.Reference && len(ch) == 1 && ch[0] == "card" &&
			strings.HasSuffix(d["callback_url"].(string), "/payments/return")
	})
	// Not paid yet: the book is still a draft and nothing is tracked.
	app.GetJSON("/api/v1/orders/active").AssertNoContent()
	app.PatchJSON("/api/v1/books/"+book, map[string]any{"title": "Still mine"}).AssertOK()
}

func TestDeliveryOutsideLagosAndLongerBooksCostMore(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	newFakePaystack(client)
	_, app := signedIn(t, client)
	book := uploadedDraft(t, client, app)
	app.PatchJSON("/api/v1/books/"+book, map[string]any{"format": "softcover"}).AssertOK()

	body := orderBody(book, "me")
	body["delivery"].(map[string]any)["city"] = "Abuja, FCT"
	body["expected_total"] = 28500 + 5000
	got := app.PostJSON("/api/v1/orders", body).AssertCreated().JSON[pendingJSON]()
	if got.Total != 28500+5000 {
		t.Fatalf("total = %d, want 33500", got.Total)
	}
}

func TestAnOrderWaitsForEveryPhotoToUpload(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	paystack := newFakePaystack(client)
	_, app := signedIn(t, client)
	draft := startDraft(t, app)

	app.PostJSON("/api/v1/orders", orderBody(draft.Book.ID, "gift")).AssertConflict()
	paystack.AssertNothingSent()
}

func TestConfirmingAPaidOrderOrdersTheBookOnce(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	client.Freeze()
	paystack := newFakePaystack(client)
	_, app := signedIn(t, client)
	book := uploadedDraft(t, client, app)
	pending := app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertCreated().JSON[pendingJSON]()
	confirm := "/api/v1/orders/" + pending.ID + "/confirmations"

	got := app.PostJSON(confirm, nil).AssertOK().JSON[orderJSON]()
	want := orderJSON{
		ID: pending.ID, BookID: book, Edition: 1, Stage: "printing",
		Arrival:  date.Today(client.Context()).AddDays(5).String(),
		PlacedAt: "2026-12-21T10:24:00Z", DeliverTo: "Gift to Tolu Adeyemi, Ikoyi",
		Recipient: "Tolu Adeyemi", IsGift: true, Total: 48500,
	}
	if got != want {
		t.Fatalf("order = %+v\nwant    %+v", got, want)
	}

	// Again is harmless and doesn't ask Paystack twice.
	app.PostJSON(confirm, nil).AssertOK().AssertJSON(map[string]any{"edition": 1})
	verifies := 0
	for _, req := range paystack.Sent() {
		if req.Method == "GET" {
			verifies++
		}
	}
	if verifies != 1 {
		t.Fatalf("verified %d times, want 1", verifies)
	}

	app.GetJSON("/api/v1/orders/active").AssertOK().AssertJSON(map[string]any{"id": pending.ID})
	app.PatchJSON("/api/v1/books/"+book, map[string]any{"title": "Too late"}).AssertConflict()
	app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertConflict()
}

func TestTheSecondPaidOrderIsTheSecondEdition(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	newFakePaystack(client)
	_, app := signedIn(t, client)
	for edition := 1; edition <= 2; edition++ {
		book := uploadedDraft(t, client, app)
		pending := app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertCreated().JSON[pendingJSON]()
		app.PostJSON("/api/v1/orders/"+pending.ID+"/confirmations", nil).AssertOK().
			AssertJSON(map[string]any{"edition": edition})
	}
}

func TestAnUnpaidShortOrForeignPaymentDoesNotConfirm(t *testing.T) {
	for name, tweak := range map[string]func(*fakePaystack){
		"abandoned": func(f *fakePaystack) { f.Status = "abandoned" },
		"short":     func(f *fakePaystack) { f.Kobo = 100 },
		"dollars":   func(f *fakePaystack) { f.Currency = "USD" },
	} {
		t.Run(name, func(t *testing.T) {
			client := tests.New(t, paystackEnv(testWebhookSecret))
			paystack := newFakePaystack(client)
			tweak(paystack)
			_, app := signedIn(t, client)
			book := uploadedDraft(t, client, app)
			pending := app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertCreated().JSON[pendingJSON]()

			app.PostJSON("/api/v1/orders/"+pending.ID+"/confirmations", nil).AssertConflict()
			app.GetJSON("/api/v1/orders/active").AssertNoContent()
			app.PatchJSON("/api/v1/books/"+book, map[string]any{"title": "Still a draft"}).AssertOK()
		})
	}
}

func TestOrdersBelongToTheirBuyer(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	newFakePaystack(client)
	_, app := signedIn(t, client)
	_, other := signedIn(t, client)
	book := uploadedDraft(t, client, app)
	pending := app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertCreated().JSON[pendingJSON]()

	other.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertNotFound()
	other.PostJSON("/api/v1/orders/"+pending.ID+"/confirmations", nil).AssertNotFound()
	client.WithToken("").PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertUnauthorized()
}

func TestAnOrderNeedsADeliveryEmailAndMethod(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	paystack := newFakePaystack(client)
	_, app := signedIn(t, client)
	book := uploadedDraft(t, client, app)

	body := orderBody(book, "friend")
	body["email"] = "not-an-email"
	body["method"] = "cash"
	delete(body["delivery"].(map[string]any), "name")
	app.PostJSON("/api/v1/orders", body).
		AssertInvalid("email", "method", "delivery.for", "delivery.name")
	paystack.AssertNothingSent()
}

func TestPaymentsAreUnavailableWithoutAKeyOrWhenPaystackFails(t *testing.T) {
	client := tests.New(t)
	_, app := signedIn(t, client)
	book := uploadedDraft(t, client, app)
	app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertStatus(503)

	client = tests.New(t, paystackEnv(testWebhookSecret))
	httpclienttest.New(client).Respond("api.paystack.co/*", httpclienttest.Status(500))
	_, app = signedIn(t, client)
	book = uploadedDraft(t, client, app)
	app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertStatus(503)
}

func TestASignedChargeSuccessWebhookConfirmsTheOrder(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	client.Freeze()
	newFakePaystack(client)
	_, app := signedIn(t, client)
	book := uploadedDraft(t, client, app)
	pending := app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertCreated().JSON[pendingJSON]()
	body := chargeSuccess(pending.Payment.Reference)
	now := date.Now(client.Context()).Unix()
	hook := func(header, value string, body []byte) int {
		return client.WithToken("").WithHeader(header, value).
			PostBody("/api/v1/webhooks/paystack", "application/json", body).Status
	}

	// Forged, tampered, replayed or legacy-only events are refused.
	for name, status := range map[string]int{
		"wrong secret": hook("Paystack-Signature", signature(now, body, "whsec_other"), body),
		"tampered":     hook("Paystack-Signature", signature(now, body, testWebhookSecret), chargeSuccess("ks-other")),
		"replayed":     hook("Paystack-Signature", signature(now-int64(6*time.Minute/time.Second), body, testWebhookSecret), body),
		"legacy only":  hook("X-Paystack-Signature", legacySignature(body, testSecretKey), body),
	} {
		if status != 401 {
			t.Errorf("%s: status %d, want 401", name, status)
		}
	}
	app.GetJSON("/api/v1/orders/active").AssertNoContent()

	if got := hook("Paystack-Signature", signature(now, body, testWebhookSecret), body); got != 204 {
		t.Fatalf("signed event: status %d, want 204", got)
	}
	app.GetJSON("/api/v1/orders/active").AssertOK().AssertJSON(map[string]any{"id": pending.ID, "edition": 1})
}

func TestTheLegacySignatureWorksUntilAWebhookSecretIsSet(t *testing.T) {
	client := tests.New(t, paystackEnv(""))
	newFakePaystack(client)
	_, app := signedIn(t, client)
	book := uploadedDraft(t, client, app)
	pending := app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertCreated().JSON[pendingJSON]()
	body := chargeSuccess(pending.Payment.Reference)
	post := func(sig string) int {
		return client.WithToken("").WithHeader("X-Paystack-Signature", sig).
			PostBody("/api/v1/webhooks/paystack", "application/json", body).Status
	}

	if got := post(legacySignature(body, "sk_test_other")); got != 401 {
		t.Fatalf("wrong key: status %d, want 401", got)
	}
	if got := post(legacySignature(body, testSecretKey)); got != 204 {
		t.Fatalf("signed: status %d, want 204", got)
	}
	app.GetJSON("/api/v1/orders/active").AssertOK()
}

func TestPaystacksReturnPageConfirmsThePayment(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	paystack := newFakePaystack(client)
	paystack.Status = "abandoned"
	_, app := signedIn(t, client)
	book := uploadedDraft(t, client, app)
	pending := app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertCreated().JSON[pendingJSON]()
	back := "/payments/return?trxref=" + pending.Payment.Reference + "&reference=" + pending.Payment.Reference

	client.Get(back).AssertOK().AssertSee("waiting for your payment")
	app.GetJSON("/api/v1/orders/active").AssertNoContent()

	paystack.Status = "success"
	client.Get(back).AssertOK().AssertSee("Payment received")
	app.GetJSON("/api/v1/orders/active").AssertOK().AssertJSON(map[string]any{"id": pending.ID})

	// Unknown references aren't echoed back.
	client.Get("/payments/return?reference=<script>x</script>").AssertNotFound().AssertDontSee("<script>")
}

func TestAWebBuyerReturnsToTheWebApp(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret),
		laraveltest.Env(map[string]string{"APP_WEB_ORIGINS": "http://localhost:8081, https://app.keepsake.test/"}))
	paystack := newFakePaystack(client)
	_, app := signedIn(t, client)

	for _, back := range []string{"http://localhost:8081/", "https://app.keepsake.test/"} {
		body := orderBody(uploadedDraft(t, client, app), "gift")
		body["return_url"] = back
		app.PostJSON("/api/v1/orders", body).AssertCreated()
		paystack.AssertSent(func(req *httpclienttest.Request) bool {
			return strings.HasSuffix(req.URL, "/transaction/initialize") && req.Data()["callback_url"] == back
		})
	}

	book := uploadedDraft(t, client, app)
	for _, back := range []string{"https://evil.example/", "http://localhost:9999/", "javascript:alert(1)", "http://localhost:8081.evil.example/"} {
		body := orderBody(book, "gift")
		body["return_url"] = back
		app.PostJSON("/api/v1/orders", body).AssertInvalid("return_url")
	}
}

func TestAnEmailPaystackRefusesIsSaidPlainly(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	fake := newFakePaystack(client)
	_, app := signedIn(t, client)
	book := uploadedDraft(t, client, app)

	fake.Refuse = `"email" must be a valid email`
	app.PostJSON("/api/v1/orders", orderBody(book, "gift")).
		AssertUnprocessable().
		AssertJSONPath("errors.email.0", "Paystack won't send a receipt to this email. Check it, or use another.").
		AssertReportedWhere(func(err paystack.Rejected) bool { return err.AboutEmail() })

	fake.Refuse = "No active channel to process transaction"
	app.PostJSON("/api/v1/orders", orderBody(book, "gift")).
		AssertStatus(503).
		AssertReportedWhere(func(err paystack.Rejected) bool { return strings.Contains(err.Message, "No active channel") })
	client.AssertDatabaseCount("orders", 0)
}

func TestABookWithAnEmptyPhotoFrameCantBeOrdered(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	newFakePaystack(client)
	_, app := signedIn(t, client)
	book := uploadedDraft(t, client, app)

	spreads := app.GetJSON("/api/v1/books/" + book + "/spreads").AssertOK().JSON[spreadsJSON]()
	last := spreads.Spreads[len(spreads.Spreads)-1]
	last["right"] = map[string]any{"layout": "full_bleed", "slots": []any{nil}, "caption": "", "place": "below", "style": "serif_italic"}
	app.PutJSON("/api/v1/books/"+book+"/spreads", spreads).AssertOK()
	app.GetJSON("/api/v1/books/"+book+"/print-check").AssertOK().AssertJSONPath("empty_slots", 1)

	page := 2 * len(spreads.Spreads)
	app.PostJSON("/api/v1/orders", orderBody(book, "gift")).
		AssertConflict().
		AssertJSONPath("message", fmt.Sprintf("Page %d has an empty photo frame. Add a photo or remove the page, then order.", page))
	client.AssertDatabaseCount("orders", 0)
}

func TestEveryPaidOrderGetsTheNextBinderyJobNumber(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	first, _ := paidOrder(t, client) // starts the fake Paystack
	_, app := signedIn(t, client)
	second := app.PostJSON("/api/v1/orders", orderBody(uploadedDraft(t, client, app), "gift")).
		AssertCreated().JSON[pendingJSON]()
	app.PostJSON("/api/v1/orders/"+second.ID+"/confirmations", nil).AssertOK()

	boss := owner(t, client)
	admin := client.ActingAs(&boss)
	for job, o := range []pendingJSON{first, second} {
		admin.Get("/admin/orders/"+o.ID).AssertOK().
			AssertProp("order.edition", 1). // each customer's first book
			AssertProp("order.job", job+1)
		admin.Get("/admin/orders/"+o.ID+"/job").AssertOK().AssertProp("order.job", job+1)
	}
}
