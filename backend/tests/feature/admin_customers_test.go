package feature_test

import (
	"testing"

	"go.laravel.com/model"

	"app/models"
	"app/tests"
)

func TestStaffSeeCustomersAndWhatTheyOrdered(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	printing, _, _ := adminOrders(t, client) // two paid, one awaiting payment
	order, err := model.Query[models.Order]().Find(client.Context(), printing.ID)
	if err != nil {
		t.Fatal(err)
	}
	buyer, err := model.Find[models.User](client.Context(), order.UserID)
	if err != nil {
		t.Fatal(err)
	}
	quiet, app := signedIn(t, client) // signed in, never ordered
	app.PostJSON("/api/v1/support/reports", map[string]any{"reason": "other", "message": "How do I start?"}).AssertCreated()
	binder := staff(t, client)
	admin := client.ActingAs(&binder)

	admin.Get("/admin/customers").AssertOK().AssertInertia("Admin/Customers/Index").
		AssertPropCount("customers.data", 2). // staff aren't customers
		AssertProp("customers.data.0.id", quiet.ID.String()).
		AssertProp("customers.data.0.paidOrders", 0).
		AssertProp("customers.data.1.id", buyer.ID.String()).
		AssertProp("customers.data.1.paidOrders", 2).
		AssertProp("customers.data.1.spent", 97000)

	admin.Get("/admin/customers?q="+buyer.Contact[:6]).AssertOK().
		AssertPropCount("customers.data", 1).
		AssertProp("customers.data.0.id", buyer.ID.String())

	admin.Get("/admin/customers/"+buyer.ID.String()).AssertOK().AssertInertia("Admin/Customers/Show").
		AssertProp("customer.contact", buyer.Contact).
		AssertPropCount("orders", 3). // the unpaid one too, so staff can see a stuck checkout
		AssertProp("stats.paidOrders", 2).
		AssertProp("stats.spent", 97000).
		AssertProp("stats.books", 3).
		AssertPropCount("reports", 0)

	admin.Get("/admin/customers/"+quiet.ID.String()).AssertOK().
		AssertPropCount("orders", 0).
		AssertPropCount("reports", 1).
		AssertProp("reports.0.message", "How do I start?")

	admin.Get("/admin/customers/" + binder.ID.String()).AssertNotFound() // a teammate isn't a customer
	client.Get("/admin/customers").AssertRedirect("/admin/login")
}

func TestTheOrderPageLinksToItsCustomer(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	printing, _, _ := adminOrders(t, client)
	order, err := model.Query[models.Order]().Find(client.Context(), printing.ID)
	if err != nil {
		t.Fatal(err)
	}
	binder := staff(t, client)
	client.ActingAs(&binder).Get("/admin/orders/"+printing.ID).AssertOK().
		AssertProp("customer.id", order.UserID.String())
}
