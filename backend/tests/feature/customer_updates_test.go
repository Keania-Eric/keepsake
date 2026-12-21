package feature_test

import (
	"net/url"
	"strings"
	"testing"

	"go.laravel.com/mail"
	"go.laravel.com/mailtest"
	"go.laravel.com/model"

	"app/mails"
	"app/models"
	"app/tests"
)

// told is the "about" of each order update emailed to the buyer, in order.
func told(emails *mailtest.Fake) []string {
	var about []string
	for _, q := range emails.Queued[mails.OrderUpdate]() {
		about = append(about, q.Mailable.About)
	}

	return about
}

func TestTheBuyerHearsWhenTheBookShipsAndArrives(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	order, _ := paidOrder(t, client)
	emails := mailtest.New(client)
	admin := client.ActingAs(new(staff(t, client))).From("/admin/orders/" + order.ID)
	move := func(stage string) {
		admin.Post("/admin/orders/"+order.ID+"/stages", url.Values{"stage": {stage}}).AssertRedirect("/admin/orders/" + order.ID)
	}

	move("binding")
	emails.AssertNothingSent()

	move("shipping")
	emails.AssertQueued(func(m mails.OrderUpdate, email mail.QueuedEmail) bool {
		return email.HasTo("dami@example.com") && email.Subject == "Your Keepsake is on its way" &&
			m.Gift && m.Recipient == "Tolu Adeyemi" && m.Title == "Untitled book" &&
			strings.Contains(email.HTML, "We'll call Tolu Adeyemi") && strings.Contains(email.HTML, "Arriving ")
	})

	move("binding") // a slip of the finger, undone
	move("shipping")
	move("delivered")
	if got := strings.Join(told(emails), ","); got != "shipping,delivered" {
		t.Fatalf("buyer was told %q, want shipping once then delivered", got)
	}
	admin.Get("/admin/orders/"+order.ID).AssertOK().
		AssertPropCount("history", 7). // 5 moves and 2 emails, oldest first
		AssertProp("history.2.kind", "email").
		AssertProp("history.2.value", "shipping").
		AssertProp("history.6.value", "delivered").
		AssertProp("history.6.by", "Keepsake, by email")
}

func TestTheBuyerHearsAboutANewDayOrAddress(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	order, app := paidOrder(t, client)
	emails := mailtest.New(client)
	admin := client.ActingAs(new(staff(t, client))).From("/admin/orders/" + order.ID)

	admin.Patch("/admin/orders/"+order.ID, url.Values{"arrival": {"2027-01-05"}}).AssertRedirect("/admin/orders/" + order.ID)
	emails.AssertQueued(func(m mails.OrderUpdate, email mail.QueuedEmail) bool {
		return m.About == "arrival" && m.Arrival == "Tuesday, 5 January" && email.HasTo("dami@example.com")
	})

	app.PutJSON("/api/v1/orders/"+order.ID+"/delivery", newAddress()).AssertOK()
	emails.AssertQueued(func(m mails.OrderUpdate, email mail.QueuedEmail) bool {
		return m.About == "address" && m.Address == "3 Glover Rd, Ikoyi, Lagos, Lagos State" &&
			strings.Contains(email.HTML, "3 Glover Rd, Ikoyi")
	})

	app.PutJSON("/api/v1/orders/"+order.ID+"/delivery", newAddress()).AssertOK() // the same address
	if got := strings.Join(told(emails), ","); got != "arrival,address" {
		t.Fatalf("buyer was told %q, want arrival then address", got)
	}
	events, err := model.Query[models.OrderEvent]().WhereEq("order_id", order.ID).Count(client.Context())
	if err != nil || events != 4 { // arrival, its email, address, its email
		t.Fatalf("order history has %d lines, want 4 (%v)", events, err)
	}
}

func TestAnAddressRejectedAfterShippingEmailsNobody(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	order, app := paidOrder(t, client)
	setStage(t, client, order.ID, models.StageShipping)
	emails := mailtest.New(client)

	app.PutJSON("/api/v1/orders/"+order.ID+"/delivery", newAddress()).AssertConflict()
	emails.AssertNothingSent()
}
