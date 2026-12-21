package feature_test

import (
	"net/url"
	"strings"
	"testing"

	"go.laravel.com/db"
	"go.laravel.com/mail"
	"go.laravel.com/mailtest"
	"go.laravel.com/model"

	"app/mails"
	"app/models"
	"app/tests"
)

const evil = `<img src=x onerror="alert(1)"><script>alert(2)</script>`

// Customers type book titles, names and addresses: in an email or the admin
// they must show as text, never run.
func TestTextCustomersTypeIsNeverMarkup(t *testing.T) {
	client := tests.New(t, paystackEnv(testWebhookSecret))
	created, _ := paidOrder(t, client)
	order, err := model.Query[models.Order]().Find(client.Context(), created.ID)
	if err != nil {
		t.Fatal(err)
	}
	book, err := model.Find[models.Book](client.Context(), order.BookID)
	if err != nil {
		t.Fatal(err)
	}
	if err := model.Update(client.Context(), &book, db.Values{"title": evil}); err != nil {
		t.Fatal(err)
	}
	emails := mailtest.New(client)

	admin := client.ActingAs(new(staff(t, client))).From("/admin/orders/" + created.ID)
	admin.Get("/admin/orders/" + created.ID).AssertOK().AssertDontSee("<script>alert(2)")
	for _, stage := range []string{"binding", "shipping"} {
		admin.Post("/admin/orders/"+created.ID+"/stages", url.Values{"stage": {stage}}).AssertRedirect("/admin/orders/" + created.ID)
	}

	emails.AssertQueued(func(m mails.OrderUpdate, email mail.QueuedEmail) bool {
		if m.Title != evil {
			return false
		}
		if strings.Contains(email.HTML, "<script>") || strings.Contains(email.HTML, "<img src=x") {
			t.Errorf("the title went into the email as markup")
		}
		return strings.Contains(email.HTML, "&lt;script&gt;")
	})
}
