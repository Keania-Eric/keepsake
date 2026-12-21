package feature_test

import (
	"testing"

	"app/models"
	"app/tests"
)

// TestOrdersContract produces every documented orders response.
// Run with CONTRACT_OUT set, then: python3 -I openapi/check.py --responses <dir>
func TestOrdersContract(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	paystack := newFakePaystack(client)
	_, app := signedIn(t, client)
	_, other := signedIn(t, client)
	anon := client.WithToken("")
	rec := tests.Contract(t)
	missing := "01a29700-0000-7000-8000-000000000001"

	waiting := startDraft(t, app).Book.ID
	book := uploadedDraft(t, client, app)

	rec.Record("activeOrder", anon.GetJSON("/api/v1/orders/active")).AssertUnauthorized()
	rec.Record("activeOrder", app.GetJSON("/api/v1/orders/active")).AssertNoContent()

	rec.Record("placeOrder", anon.PostJSON("/api/v1/orders", orderBody(book, "gift"))).AssertUnauthorized()
	rec.Record("placeOrder", app.PostJSON("/api/v1/orders", map[string]any{"book_id": book})).AssertUnprocessable()
	rec.Record("placeOrder", app.PostJSON("/api/v1/orders", orderBody(missing, "gift"))).AssertNotFound()
	rec.Record("placeOrder", app.PostJSON("/api/v1/orders", orderBody(waiting, "gift"))).AssertConflict()
	stale := orderBody(book, "gift")
	stale["expected_total"] = 40000
	rec.Record("placeOrder", app.PostJSON("/api/v1/orders", stale)).AssertConflict()
	rec.Record("getPrices", anon.GetJSON("/api/v1/prices")).AssertOK()
	pending := rec.Record("placeOrder", app.PostJSON("/api/v1/orders", orderBody(book, "gift"))).AssertCreated().JSON[pendingJSON]()
	confirm := "/api/v1/orders/" + pending.ID + "/confirmations"

	rec.Record("confirmOrderPayment", anon.PostJSON(confirm, nil)).AssertUnauthorized()
	rec.Record("confirmOrderPayment", other.PostJSON(confirm, nil)).AssertNotFound()
	paystack.Status = "abandoned"
	rec.Record("confirmOrderPayment", app.PostJSON(confirm, nil)).AssertConflict()
	paystack.Status = "down"
	rec.Record("confirmOrderPayment", app.PostJSON(confirm, nil)).AssertStatus(503)
	paystack.Status = "success"
	rec.Record("confirmOrderPayment", app.PostJSON(confirm, nil)).AssertOK()
	rec.Record("activeOrder", app.GetJSON("/api/v1/orders/active")).AssertOK()

	delivery := "/api/v1/orders/" + pending.ID + "/delivery"
	rec.Record("changeDelivery", anon.PutJSON(delivery, newAddress())).AssertUnauthorized()
	rec.Record("changeDelivery", other.PutJSON(delivery, newAddress())).AssertNotFound()
	rec.Record("changeDelivery", app.PutJSON(delivery, map[string]any{"name": ""})).AssertUnprocessable()
	rec.Record("changeDelivery", app.PutJSON(delivery, newAddress())).AssertOK()
	setStage(t, client, pending.ID, models.StageShipping)
	rec.Record("changeDelivery", app.PutJSON(delivery, newAddress())).AssertConflict()

	rec.Record("getSupport", anon.GetJSON("/api/v1/support")).AssertOK()
	report := map[string]any{"order_id": pending.ID, "reason": "delivery", "message": "Where is it?"}
	rec.Record("reportProblem", anon.PostJSON("/api/v1/support/reports", report)).AssertUnauthorized()
	rec.Record("reportProblem", other.PostJSON("/api/v1/support/reports", report)).AssertNotFound()
	rec.Record("reportProblem", app.PostJSON("/api/v1/support/reports", map[string]any{"reason": "x"})).AssertUnprocessable()
	rec.Record("reportProblem", app.PostJSON("/api/v1/support/reports", report)).AssertCreated()
	_, chatty := signedIn(t, client)
	note := map[string]any{"reason": "other", "message": "Hello again"}
	for range 10 {
		chatty.PostJSON("/api/v1/support/reports", note).AssertCreated()
	}
	rec.Record("reportProblem", chatty.PostJSON("/api/v1/support/reports", note)).AssertTooManyRequests()

	unconfigured := tests.New(t)
	_, buyer := signedIn(t, unconfigured)
	rec.Record("placeOrder", buyer.PostJSON("/api/v1/orders", orderBody(uploadedDraft(t, unconfigured, buyer), "gift"))).AssertStatus(503)
}
