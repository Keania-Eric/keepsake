package feature_test

import (
	"net/url"
	"strings"
	"testing"

	"go.laravel.com/hash"
	"go.laravel.com/laraveltest"
	"go.laravel.com/model"

	"app/database/factories"
	"app/models"
	"app/tests"
)

const staffPassword = "linen-and-thread-42"

// staff is a team member with the staff role.
func staff(t *testing.T, client *laraveltest.Client) models.User {
	t.Helper()
	return teammate(t, client, "Bisi Binder", "binder@keepsake.test", models.RoleStaff)
}

// owner is an admin, like `laravel staff:add` makes.
func owner(t *testing.T, client *laraveltest.Client) models.User {
	t.Helper()
	return teammate(t, client, "Ola Owner", "owner@keepsake.test", models.RoleAdmin)
}

func teammate(t *testing.T, client *laraveltest.Client, name, email string, role models.Role) models.User {
	t.Helper()
	hashed, err := hash.Make(client.Context(), staffPassword)
	if err != nil {
		t.Fatal(err)
	}
	return client.Create(factories.User, func(u *models.User) {
		u.Name = &name
		u.Contact = email
		u.Password = &hashed
		u.Role = &role
	})
}

func signIn(email, password string) url.Values {
	return url.Values{"contact": {email}, "password": {password}}
}

func TestStaffSignInToTheAdmin(t *testing.T) {
	// The database store, as in production: sessions keep a UUID user id.
	client := tests.New(t, laraveltest.Env(map[string]string{"SESSION_DRIVER": "database"}))
	binder := staff(t, client)

	client.Get("/admin/orders").AssertRedirect("/admin/login")
	client.Get("/admin/login").AssertOK().AssertInertia("Admin/Login")

	client.Post("/admin/login", signIn("Binder@Keepsake.test", staffPassword)).
		AssertRedirect("/admin/orders"). // the page they asked for
		AssertAuthenticatedAs(&binder)
	client.Get("/admin").AssertOK().AssertInertia("Admin/Dashboard")
	client.Get("/admin/orders").AssertOK().AssertInertia("Admin/Orders/Index").
		AssertProp("auth.staff.email", "binder@keepsake.test")
	client.Get("/admin/login").AssertRedirect("/admin")

	client.Post("/admin/logout", nil).AssertRedirect("/admin/login").AssertGuest()
	client.Get("/admin/orders").AssertRedirect("/admin/login")
}

func TestOnlyStaffGetIn(t *testing.T) {
	client := tests.New(t)
	staff(t, client)

	client.Post("/admin/login", signIn("binder@keepsake.test", "wrong-password")).
		AssertInvalid("contact").AssertGuest()

	// An app account has no password; one given a password still has no role.
	customer := client.Create(factories.User, func(u *models.User) { u.Contact = "dami@example.com" })
	client.Post("/admin/login", signIn("dami@example.com", "")).AssertInvalid("password").AssertGuest()
	hashed, _ := hash.Make(client.Context(), staffPassword)
	customer.Password = &hashed
	if err := model.Save(client.Context(), &customer); err != nil {
		t.Fatal(err)
	}
	client.Post("/admin/login", signIn("dami@example.com", staffPassword)).AssertInvalid("contact").AssertGuest()

	// Signed in some other way, an app account still can't use the admin.
	client.ActingAs(&customer).Get("/admin/orders").AssertForbidden()
}

func TestSignInIsThrottled(t *testing.T) {
	client := tests.New(t)
	staff(t, client)
	for range 5 {
		client.Post("/admin/login", signIn("binder@keepsake.test", "wrong-password")).AssertInvalid("contact")
	}
	client.Post("/admin/login", signIn("binder@keepsake.test", staffPassword)).
		AssertInvalid("contact").AssertGuest()
}

// adminOrders places three orders: Tolu's printing, Kemi's shipping (both
// paid, ₦48,500 each) and Ada's awaiting payment.
func adminOrders(t *testing.T, client *laraveltest.Client) (printing, shipping, awaiting pendingJSON) {
	t.Helper()
	newFakePaystack(client)
	_, app := signedIn(t, client)
	place := func(name string) pendingJSON {
		body := orderBody(uploadedDraft(t, client, app), "gift")
		body["delivery"].(map[string]any)["name"] = name
		return app.PostJSON("/api/v1/orders", body).AssertCreated().JSON[pendingJSON]()
	}
	printing, shipping, awaiting = place("Tolu Adeyemi"), place("Kemi Bello"), place("Ada Obi")
	for _, p := range []pendingJSON{printing, shipping} {
		app.PostJSON("/api/v1/orders/"+p.ID+"/confirmations", nil).AssertOK()
	}
	setStage(t, client, shipping.ID, models.StageShipping)

	return printing, shipping, awaiting
}

func setStage(t *testing.T, client *laraveltest.Client, id string, stage models.OrderStage) {
	t.Helper()
	order, err := model.Query[models.Order]().Find(client.Context(), id)
	if err != nil {
		t.Fatal(err)
	}
	order.Stage = &stage
	if err := model.Save(client.Context(), &order); err != nil {
		t.Fatal(err)
	}
}

func TestTheDashboardAddsUpTheBusiness(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	printing, _, _ := adminOrders(t, client)
	binder := staff(t, client)
	admin := client.ActingAs(&binder)

	admin.Get("/admin").AssertOK().AssertInertia("Admin/Dashboard").
		AssertProp("stats.customers", 1). // the buyer; staff aren't customers
		AssertProp("stats.books", 3).
		AssertProp("stats.booksOrdered", 2).
		AssertProp("stats.orders", 2).
		AssertProp("stats.awaitingPayment", 1).
		AssertProp("stats.revenue", 97000).
		AssertProp("stats.toFulfil", 2).
		AssertProp("stats.byStage", map[string]int{"printing": 1, "binding": 0, "shipping": 1}).
		AssertPropCount("toFulfil", 2).
		AssertProp("toFulfil.0.id", printing.ID) // paid first, waiting longest

	setStage(t, client, printing.ID, models.StageDelivered)
	admin.Get("/admin").AssertProp("stats.toFulfil", 1).AssertProp("stats.revenue", 97000)
}

func TestTheOrdersListByStageAndSearch(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	printing, shipping, awaiting := adminOrders(t, client)

	binder := staff(t, client)
	admin := client.ActingAs(&binder)
	admin.Get("/admin/orders").AssertOK().
		AssertPropCount("orders.data", 2).
		AssertProp("counts.paid", 2).
		AssertProp("counts.printing", 1).
		AssertProp("counts.shipping", 1).
		AssertProp("counts.awaiting_payment", 1).
		AssertProp("orders.data.0.recipient", "Kemi Bello").
		AssertProp("orders.data.0.edition", 2).
		AssertProp("orders.data.1.total", 48500).
		AssertProp("orders.data.1.isGift", true)

	admin.Get("/admin/orders?tab=shipping").AssertPropCount("orders.data", 1).
		AssertProp("orders.data.0.id", shipping.ID)
	admin.Get("/admin/orders?tab=awaiting_payment").AssertPropCount("orders.data", 1).
		AssertProp("orders.data.0.id", awaiting.ID)
	admin.Get("/admin/orders?q=tolu").AssertPropCount("orders.data", 1).
		AssertProp("orders.data.0.id", printing.ID).AssertProp("q", "tolu")
	// The reference's random tail, in capitals (search ignores case).
	ref := printing.Payment.Reference
	admin.Get("/admin/orders?q="+strings.ToUpper(ref[len(ref)-10:])).
		AssertPropCount("orders.data", 1)
	admin.Get("/admin/orders?tab=nonsense").AssertProp("tab", "paid")
	// Customers' private details stay out of the page.
	admin.Get("/admin/orders").AssertPropMissing("orders.data.0.password").
		AssertPropMissing("orders.data.0.accessCode")
}
