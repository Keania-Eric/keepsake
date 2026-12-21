// Package paystackwebhooks receives Paystack's events. Not part of the app
// contract: Paystack calls it (paystack.com/docs/payments/webhooks).
package paystackwebhooks

import (
	"encoding/json"
	"errors"
	"io"
	"net/http"

	"go.laravel.com/date"
	"go.laravel.com/web"

	"app/actions"
	"app/services"
	"app/support/paystack"
)

type event struct {
	Event string `json:"event"`
	Data  struct {
		Reference string `json:"reference"`
	} `json:"data"`
}

// Store checks the signature on the raw body (requests.md, "The raw body and
// JSON"), then confirms the order a charge.success names by asking Paystack
// itself. A failure answers 500 so Paystack retries.
func Store(r *web.Request) *web.Response {
	body, err := io.ReadAll(r.Body)
	if err != nil {
		return web.Fail(err)
	}
	ps := services.From(r).Paystack
	valid := false
	if ps.WebhookSecret != "" {
		valid = paystack.ValidSignature(r.Header.Get("Paystack-Signature"), body, ps.WebhookSecret, date.Now(r))
	} else {
		valid = paystack.ValidLegacySignature(r.Header.Get("X-Paystack-Signature"), body, ps.SecretKey)
	}
	if !valid {
		return web.Abortf(http.StatusUnauthorized, "Invalid signature.")
	}

	var e event
	if err := json.Unmarshal(body, &e); err != nil || e.Event != "charge.success" {
		return web.NoContent()
	}
	order, err := actions.OrderByReference(r, e.Data.Reference)
	if errors.Is(err, actions.ErrNotFound) {
		return web.NoContent() // not ours
	}
	if err != nil {
		return web.Fail(err)
	}
	if _, err := actions.ConfirmPayment(r, order); err != nil && !errors.Is(err, actions.ErrNotPaid) {
		return web.Fail(err)
	}

	return web.NoContent()
}
