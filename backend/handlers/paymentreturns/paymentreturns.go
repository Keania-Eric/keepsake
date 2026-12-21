// Package paymentreturns is the page Paystack's checkout sends the buyer back
// to (the transaction's callback_url). Not part of the app contract.
package paymentreturns

import (
	"errors"

	"go.laravel.com/web"

	"app/actions"
)

// Show confirms the order named by ?reference= with Paystack, as the app and
// the webhook do, then tells the buyer to go back to the app. Its pages are
// fixed text: nothing from the request is echoed (web.HTML doesn't escape).
func Show(r *web.Request) *web.Response {
	order, err := actions.OrderByReference(r, r.URL.Query().Get("reference"))
	if errors.Is(err, actions.ErrNotFound) {
		return page(notFound).WithStatus(404)
	}
	if err != nil {
		return web.Fail(err)
	}
	switch _, err := actions.ConfirmPayment(r, order); {
	case err == nil:
		return page(paid)
	case errors.Is(err, actions.ErrNotPaid):
		return page(waiting)
	default:
		return page(unavailable).WithStatus(503)
	}
}

const (
	paid        = "<h1>Payment received</h1><p>Thank you. Go back to Keepsake: your book is on its way to the printer.</p>"
	waiting     = "<h1>We’re waiting for your payment</h1><p>Bank transfers can take a minute. Go back to Keepsake; it will update once the payment arrives.</p>"
	notFound    = "<h1>We couldn’t find this payment</h1><p>Go back to Keepsake and try again.</p>"
	unavailable = "<h1>We couldn’t check your payment just now</h1><p>Go back to Keepsake; it keeps checking.</p>"
)

func page(body string) *web.Response {
	return web.HTML(`<!doctype html><html lang="en"><head><meta charset="utf-8">` +
		`<meta name="viewport" content="width=device-width, initial-scale=1"><title>Keepsake</title>` +
		`<style>body{font-family:system-ui,sans-serif;max-width:32rem;margin:15vh auto;padding:0 1.5rem;` +
		`color:#1c1b19;background:#f4f1ea;line-height:1.5}h1{font-weight:500;font-size:1.6rem}</style>` +
		`</head><body>` + body + `</body></html>`)
}
