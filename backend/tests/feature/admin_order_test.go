package feature_test

import (
	"net/url"
	"testing"

	"go.laravel.com/db"
	"go.laravel.com/webtest"

	"app/database/factories"
	"app/tests"
)

func TestAnOrderPageShowsWhatToMakeAndWhereItGoes(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	printing, _, awaiting := adminOrders(t, client)
	binder := staff(t, client)
	admin := client.ActingAs(&binder)

	admin.Get("/admin/orders/"+printing.ID).AssertOK().AssertInertia("Admin/Orders/Show").
		AssertProp("order.stage", "printing").
		AssertProp("delivery.name", "Tolu Adeyemi").
		AssertProp("delivery.isGift", true).
		AssertProp("customer.paidOrders", 2).
		AssertPropCount("history", 0).
		AssertProp("stages", []string{"printing", "binding", "shipping", "delivered"})
	admin.Get("/admin/orders/"+awaiting.ID).AssertOK().AssertProp("order.status", "awaiting_payment")
	admin.Get("/admin/orders/01a29a00-0000-7000-8000-000000000000").AssertNotFound()
	admin.Get("/admin/orders/not-an-id").AssertNotFound()

	customer := client.Create(factories.User)
	client.ActingAs(&customer).Get("/admin/orders/" + printing.ID).AssertForbidden()
	client.NewBrowser().Get("/admin/orders/" + printing.ID).AssertRedirect("/admin/login")
}

func TestStaffMoveAnOrderThroughTheBindery(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	printing, _, awaiting := adminOrders(t, client)
	binder := staff(t, client)
	admin := client.ActingAs(&binder).From("/admin/orders/" + printing.ID)
	move := func(id, stage string) *webtest.Response {
		return admin.Post("/admin/orders/"+id+"/stages", url.Values{"stage": {stage}})
	}

	move(printing.ID, "shipping").AssertInvalid("stage") // one at a time
	move(printing.ID, "lost").AssertInvalid("stage")
	move(awaiting.ID, "binding").AssertInvalid("stage") // not paid
	client.AssertDatabaseCount("order_events", 0)

	move(printing.ID, "binding").AssertRedirect("/admin/orders/" + printing.ID)
	client.AssertDatabaseHas("orders", db.Values{"id": printing.ID, "stage": "binding"})
	move(printing.ID, "printing").AssertRedirect("/admin/orders/" + printing.ID) // undo
	move(printing.ID, "binding")
	move(printing.ID, "shipping")
	move(printing.ID, "delivered")
	client.AssertDatabaseHas("orders", db.Values{"id": printing.ID, "stage": "delivered"})

	admin.Get("/admin/orders/"+printing.ID).
		AssertPropCount("history", 7). // 5 moves, and the buyer emailed on shipping and delivery
		AssertProp("history.0.value", "binding").
		AssertProp("history.1.value", "printing").
		AssertProp("history.5.value", "delivered").
		AssertProp("history.5.by", "Bisi Binder")

	client.AssertDatabaseHas("order_events", db.Values{"order_id": printing.ID, "user_id": binder.ID, "kind": "stage"})
}

func TestStaffChangeTheArrivalDate(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	printing, _, awaiting := adminOrders(t, client)
	binder := staff(t, client)
	admin := client.ActingAs(&binder).From("/admin/orders/" + printing.ID)

	admin.Patch("/admin/orders/"+printing.ID, url.Values{"arrival": {"5 January"}}).AssertInvalid("arrival")
	admin.Patch("/admin/orders/"+awaiting.ID, url.Values{"arrival": {"2027-01-05"}}).AssertInvalid("arrival")
	admin.Patch("/admin/orders/"+printing.ID, url.Values{"arrival": {"2027-01-05"}}).
		AssertRedirect("/admin/orders/" + printing.ID)

	admin.Get("/admin/orders/"+printing.ID).
		AssertProp("order.arrival", "2027-01-05").
		AssertProp("history.0.kind", "arrival").
		AssertProp("history.0.value", "2027-01-05")
}
