package feature_test

import (
	"net/url"
	"testing"

	"app/tests"
)

// newPrices is the launch list with a dearer hardcover and Lagos delivery.
func newPrices() url.Values {
	return url.Values{
		"softcover": {"28500"}, "hardcover": {"50000"}, "extra_pair": {"1500"},
		"lagos_delivery": {"4000"}, "lagos_time": {"Next day"},
		"elsewhere_delivery": {"5000"}, "elsewhere_time": {"3–5 days"}, "naira_per_usd": {"1600.50"},
	}
}

func TestTheAppReadsThePriceListWithoutSigningIn(t *testing.T) {
	client := tests.New(t)

	client.WithToken("").GetJSON("/api/v1/prices").AssertOK().
		AssertJSONPath("softcover", 28500).AssertJSONPath("hardcover", 45000).
		AssertJSONPath("included_pages", 32).AssertJSONPath("extra_pair", 1500).
		AssertJSONPath("lagos_delivery", 3500).AssertJSONPath("lagos_time", "2–3 days").
		AssertJSONPath("elsewhere_delivery", 5000).AssertJSONPath("elsewhere_time", "3–5 days").
		AssertJSONPath("naira_per_usd", 1544.59)
}

func TestOnlyAdminsChangePrices(t *testing.T) {
	client := tests.New(t)
	bisi := staff(t, client)
	asStaff := client.ActingAs(&bisi)

	asStaff.Get("/admin/prices").AssertForbidden()
	asStaff.Post("/admin/prices", newPrices()).AssertForbidden()
	client.AssertDatabaseCount("price_lists", 1)
}

func TestAdminsSaveANewPriceList(t *testing.T) {
	client := tests.New(t)
	ola := owner(t, client)
	admin := client.ActingAs(&ola).From("/admin/prices")

	admin.Get("/admin/prices").AssertOK().AssertInertia("Admin/Prices/Index").
		AssertPropCount("versions", 1).AssertProp("versions.0.by", "Keepsake (launch prices)")

	bad := newPrices()
	bad.Set("hardcover", "500")
	bad.Set("naira_per_usd", "1600.555")
	bad.Set("lagos_time", "")
	admin.Post("/admin/prices", bad).AssertInvalid("hardcover", "naira_per_usd", "lagos_time")

	same := newPrices()
	same.Set("hardcover", "45000")
	same.Set("lagos_delivery", "3500")
	same.Set("lagos_time", "2–3 days")
	same.Set("naira_per_usd", "1544.59")
	admin.Post("/admin/prices", same).AssertRedirect("/admin/prices")
	client.AssertDatabaseCount("price_lists", 1) // nothing changed

	admin.Post("/admin/prices", newPrices()).AssertRedirect("/admin/prices")
	admin.Get("/admin/prices").AssertPropCount("versions", 2).
		AssertProp("versions.0.hardcover", 50000).
		AssertProp("versions.0.by", "Ola Owner").
		AssertProp("versions.1.hardcover", 45000)
	client.GetJSON("/api/v1/prices").
		AssertJSONPath("hardcover", 50000).AssertJSONPath("lagos_time", "Next day").AssertJSONPath("naira_per_usd", 1600.5)
}

func TestAnOrderAtOldPricesGetsTheNewTotal(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	newFakePaystack(client)
	_, app := signedIn(t, client)
	book := uploadedDraft(t, client, app)
	ola := owner(t, client)
	client.ActingAs(&ola).From("/admin/prices").Post("/admin/prices", newPrices())

	// The buyer saw ₦48,500; today a 24-page hardcover to Lagos is ₦54,000.
	app.PostJSON("/api/v1/orders", orderBody(book, "gift")).AssertConflict().
		AssertJSONPath("code", "price_changed").AssertJSONPath("total", 54000)
	client.AssertDatabaseCount("orders", 0)

	body := orderBody(book, "gift")
	body["expected_total"] = 54000
	got := app.PostJSON("/api/v1/orders", body).AssertCreated().JSON[pendingJSON]()
	if got.Total != 54000 {
		t.Fatalf("total = %d, want 54000", got.Total)
	}
}
