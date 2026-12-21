// Package orders starts checkouts (openapi paths/orders.yaml).
package orders

import (
	"context"
	"net/url"
	"slices"
	"strings"

	"go.laravel.com/urls"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/services"
	"app/support/apierrors"
)

type NewOrder struct {
	BookID   string   `json:"book_id"`
	Delivery Delivery `json:"delivery"`
	Email    string   `json:"email"`
	Method   string   `json:"method"`
	// ExpectedTotal is the total 13 showed the buyer.
	ExpectedTotal int64 `json:"expected_total"`
	// ReturnURL is where Paystack's page sends a web buyer back to.
	ReturnURL string `json:"return_url"`
}

func (f *NewOrder) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.BookID, rule.Required, rule.UUID),
		rule.Field(&f.Email, rule.Required, rule.Email, rule.Max(255)),
		rule.Field(&f.Method, rule.Required, rule.In("card", "bank_transfer", "ussd")),
		rule.Field(&f.ExpectedTotal, rule.Required, rule.Min(0)),
		rule.Field(&f.ReturnURL, rule.Max(2000), rule.URLSchemes("http", "https"), rule.Func(webApp)),
	)
}

// webApp keeps Paystack from sending buyers anywhere but the web app.
func webApp(ctx context.Context, field validation.Field) error {
	u, err := url.Parse(field.String())
	if err != nil || !slices.ContainsFunc(services.From(ctx).WebOrigins, func(o string) bool {
		return strings.TrimSuffix(o, "/") == u.Scheme+"://"+u.Host
	}) {
		return field.Fail("Payments can't return to this address.")
	}
	return nil
}

type Delivery struct {
	For       string `json:"for"`
	Name      string `json:"name"`
	Phone     string `json:"phone"`
	Address   string `json:"address"`
	City      string `json:"city"`
	Note      string `json:"note"`
	HidePrice bool   `json:"hide_price"`
}

func (f *Delivery) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.For, rule.Required, rule.In("me", "gift")),
		rule.Field(&f.Name, rule.Required, rule.Max(100)),
		rule.Field(&f.Phone, rule.Required, rule.Max(30)),
		rule.Field(&f.Address, rule.Required, rule.Max(200)),
		rule.Field(&f.City, rule.Required, rule.Max(100)),
		rule.Field(&f.Note, rule.Max(300)),
	)
}

// ReturnPath is the page Paystack's checkout returns the buyer to
// (handlers/paymentreturns).
const ReturnPath = "/payments/return"

// PaymentJSON and PendingJSON are openapi PendingOrder.
type PaymentJSON struct {
	AccessCode       string `json:"access_code"`
	AuthorizationURL string `json:"authorization_url"`
	Reference        string `json:"reference"`
}

type PendingJSON struct {
	ID      string      `json:"id"`
	Total   int64       `json:"total"`
	Payment PaymentJSON `json:"payment"`
}

// Store prices a draft and starts its Paystack payment (openapi: placeOrder).
func Store(r *web.Request) *web.Response {
	form, err := r.Validate[NewOrder]()
	if err != nil {
		return web.Fail(err)
	}
	d := form.Delivery
	delivery := models.Delivery{
		For: d.For, Name: d.Name, Phone: d.Phone, Address: d.Address, City: d.City,
		Note: d.Note, HidePrice: d.HidePrice && d.For == "gift",
	}
	back := form.ReturnURL
	if back == "" {
		back = urls.To(r, ReturnPath)
	}
	order, err := actions.PlaceOrder(r, *models.CurrentUser(r), form.BookID, delivery, form.Email, form.Method, back, form.ExpectedTotal)
	if err != nil {
		return apierrors.Fail(err)
	}

	return web.Created(PendingJSON{
		ID: order.ID.String(), Total: order.Total,
		Payment: PaymentJSON{AccessCode: *order.AccessCode, AuthorizationURL: *order.AuthorizationURL, Reference: order.Reference},
	})
}
