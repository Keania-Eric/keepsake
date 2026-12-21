package feature_test

import (
	"net/url"
	"testing"

	"go.laravel.com/db"
	"go.laravel.com/laraveltest"

	"app/models"
	"app/tests"
)

// paidOrder is a buyer's paid gift order and the app client that placed it.
func paidOrder(t *testing.T, client *laraveltest.Client) (pendingJSON, *laraveltest.Client) {
	t.Helper()
	newFakePaystack(client)
	_, app := signedIn(t, client)
	order := app.PostJSON("/api/v1/orders", orderBody(uploadedDraft(t, client, app), "gift")).
		AssertCreated().JSON[pendingJSON]()
	app.PostJSON("/api/v1/orders/"+order.ID+"/confirmations", nil).AssertOK()

	return order, app
}

func newAddress() map[string]any {
	return map[string]any{
		"name": "Tolu Adeyemi", "phone": "+2348120001122",
		"address": "3 Glover Rd, Ikoyi", "city": "Lagos, Lagos State",
	}
}

func TestTheAppReadsHowToReachUs(t *testing.T) {
	client := tests.New(t)
	client.GetJSON("/api/v1/support").AssertOK().
		AssertJSONPath("whatsapp", ""). // hidden until an admin sets it
		AssertJSONPath("hours", "8am–8pm, every day").
		AssertJSONPath("reply_time", "Usually replies in 5 minutes")

	binder, admin := staff(t, client), owner(t, client)
	settings := url.Values{"whatsapp": {"+2348012345678"}, "phone": {""}, "hours": {"9am–6pm, Mon–Sat"}, "replyTime": {"Usually within the hour"}}
	client.ActingAs(&binder).Get("/admin/settings").AssertForbidden()
	client.ActingAs(&binder).Patch("/admin/settings", settings).AssertForbidden()

	as := client.ActingAs(&admin).From("/admin/settings")
	as.Get("/admin/settings").AssertOK().AssertInertia("Admin/Settings").AssertProp("contact.hours", "8am–8pm, every day")
	as.Patch("/admin/settings", url.Values{"whatsapp": {"0801 234 5678"}, "phone": {""}, "hours": {""}, "replyTime": {"x"}}).
		AssertInvalid("whatsapp", "hours")
	as.Patch("/admin/settings", settings).AssertRedirect("/admin/settings")

	client.GetJSON("/api/v1/support").AssertOK().
		AssertJSONPath("whatsapp", "+2348012345678").
		AssertJSONPath("phone", "").
		AssertJSONPath("hours", "9am–6pm, Mon–Sat").
		AssertJSONPath("reply_time", "Usually within the hour")
}

func TestCustomersChangeTheAddressUntilItShips(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	order, app := paidOrder(t, client)
	path := "/api/v1/orders/" + order.ID + "/delivery"

	app.PutJSON(path, map[string]any{"name": "", "phone": "1", "address": "x", "city": "y"}).AssertInvalid("name")
	app.PutJSON(path, newAddress()).AssertOK().
		AssertJSONPath("delivery.address", "3 Glover Rd, Ikoyi").
		AssertJSONPath("delivery.note", "Happy birthday!"). // the gift note stays
		AssertJSONPath("deliver_to", "Gift to Tolu Adeyemi, Ikoyi").
		AssertJSONPath("total", 48500) // free: the price stays
	client.AssertDatabaseHas("order_events", db.Values{
		"order_id": order.ID, "kind": "address", "user_id": nil,
		"value": "Tolu Adeyemi, 3 Glover Rd, Ikoyi, Lagos, Lagos State · +2348120001122",
	})
	app.PutJSON(path, newAddress()).AssertOK()    // the same again is no change
	client.AssertDatabaseCount("order_events", 2) // the change and the buyer's email

	_, stranger := signedIn(t, client)
	stranger.PutJSON(path, newAddress()).AssertNotFound()

	setStage(t, client, order.ID, models.StageShipping)
	app.PutJSON(path, newAddress()).AssertStatus(409).
		AssertJSONPath("message", "Your book is already on its way. Message us and we'll help.")
}

func TestStaffChangeAnAddressInTheAdmin(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	order, _ := paidOrder(t, client)
	binder := staff(t, client)
	page := "/admin/orders/" + order.ID
	admin := client.ActingAs(&binder).From(page)
	form := url.Values{"name": {"Tolu Adeyemi"}, "phone": {"+2348120001122"}, "address": {"3 Glover Rd, Ikoyi"}, "city": {"Lagos, Lagos State"}}

	admin.Patch(page+"/delivery", form).AssertRedirect(page)
	client.AssertDatabaseHas("order_events", db.Values{"order_id": order.ID, "kind": "address", "user_id": binder.ID})
	admin.Get(page).AssertProp("delivery.address", "3 Glover Rd, Ikoyi").AssertProp("history.0.by", "Bisi Binder")

	setStage(t, client, order.ID, models.StageShipping)
	form.Set("address", "9 Elsewhere St, Yaba")
	admin.Patch(page+"/delivery", form).AssertInvalid("address")
}

func TestProblemReportsReachTheSupportInbox(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	order, app := paidOrder(t, client)
	report := map[string]any{"order_id": order.ID, "reason": "delivery", "message": "The rider called while I was out."}

	app.PostJSON("/api/v1/support/reports", map[string]any{"reason": "refund", "message": ""}).AssertInvalid("reason", "message")
	_, stranger := signedIn(t, client)
	stranger.PostJSON("/api/v1/support/reports", report).AssertNotFound() // not their order
	client.PostJSON("/api/v1/support/reports", report).AssertUnauthorized()
	id := app.PostJSON("/api/v1/support/reports", report).AssertCreated().JSON[struct {
		ID string `json:"id"`
	}]().ID
	stranger.PostJSON("/api/v1/support/reports", map[string]any{"reason": "other", "message": "Love it"}).AssertCreated()

	binder := staff(t, client)
	admin := client.ActingAs(&binder).From("/admin/support/" + id)
	admin.Get("/admin/support").AssertOK().AssertInertia("Admin/Support/Index").
		AssertProp("counts.open", 2).
		AssertProp("reports.data.0.id", id). // oldest waiting first
		AssertProp("reports.data.0.edition", 1)
	admin.Get("/admin/support/"+id).AssertOK().AssertInertia("Admin/Support/Show").
		AssertProp("report.message", "The rider called while I was out.").
		AssertProp("order.id", order.ID)

	admin.Patch("/admin/support/"+id, url.Values{"status": {"closed"}}).AssertInvalid("status")
	admin.Patch("/admin/support/"+id, url.Values{"status": {"in_progress"}}).AssertRedirect("/admin/support/" + id)
	admin.Post("/admin/support/"+id+"/notes", url.Values{"body": {"Rider goes back tomorrow at 10."}}).AssertRedirect("/admin/support/" + id)
	admin.Post("/admin/support/"+id+"/notes", url.Values{"body": {""}}).AssertInvalid("body")
	admin.Patch("/admin/support/"+id, url.Values{"status": {"resolved"}})
	admin.Get("/admin/support/"+id).
		AssertProp("report.status", "resolved").
		AssertPropCount("notes", 3).
		AssertProp("notes.1.body", "Rider goes back tomorrow at 10.").
		AssertProp("notes.1.by", "Bisi Binder")
	admin.Get("/admin/support?status=resolved").AssertProp("counts.open", 1).AssertPropCount("reports.data", 1)

	customer, _ := signedIn(t, client)
	client.ActingAs(&customer).Get("/admin/support").AssertForbidden()
	client.ActingAs(&customer).Get("/admin/support/" + id).AssertForbidden()
}
