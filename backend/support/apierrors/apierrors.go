// Package apierrors answers the actions' errors with the API contract's statuses.
package apierrors

import (
	"errors"
	"net/http"

	"go.laravel.com/number"
	"go.laravel.com/web"

	"app/actions"
	"app/support/paystack"
)

func Fail(err error) *web.Response {
	if rejected, ok := errors.AsType[paystack.Rejected](err); ok && rejected.AboutEmail() {
		return web.Invalid("email", "Paystack won't send a receipt to this email. Check it, or use another.")
	}
	if changed, ok := errors.AsType[actions.PriceChanged](err); ok {
		return web.JSON(map[string]any{
			"message": "Our prices changed while you were checking out. Your total is now ₦" + number.Format(changed.Total) + ".",
			"code":    "price_changed",
			"total":   changed.Total,
		}).WithStatus(http.StatusConflict)
	}
	if empty, ok := errors.AsType[actions.EmptyFrames](err); ok {
		return web.Abortf(http.StatusConflict, "Page %d has an empty photo frame. Add a photo or remove the page, then order.", empty.Page)
	}
	switch {
	case errors.Is(err, actions.ErrNotFound):
		return web.Abortf(http.StatusNotFound, "Not found.")
	case errors.Is(err, actions.ErrNotDraft):
		return web.Abortf(http.StatusConflict, "This book has been ordered and can't be changed.")
	case errors.Is(err, actions.ErrStale):
		return web.Abortf(http.StatusConflict, "This book changed on another device. Reload to see the latest.")
	case errors.Is(err, actions.ErrUploaded):
		return web.Abortf(http.StatusConflict, "This photo is already uploaded.")
	case errors.Is(err, actions.ErrNoUpload):
		return web.Invalid("photo", "The upload didn't arrive. Upload the photo again.")
	case errors.Is(err, actions.ErrUploading):
		return web.Abortf(http.StatusConflict, "Some photos are still uploading. Keep the app open for a moment and try again.")
	case errors.Is(err, actions.ErrDispatched):
		return web.Abortf(http.StatusConflict, "Your book is already on its way. Message us and we'll help.")
	case errors.Is(err, actions.ErrNotPaid):
		return web.Abortf(http.StatusConflict, "We haven't received this payment yet.")
	case errors.Is(err, paystack.ErrUnavailable), errors.As(err, new(paystack.Rejected)):
		return web.Abortf(http.StatusServiceUnavailable, "Payments aren't available right now. Try again in a few minutes.")
	case errors.Is(err, actions.ErrNotAnImage):
		return web.Invalid("photo", "That file isn't a JPEG, HEIC or PNG photo. Upload it again.")
	case errors.Is(err, actions.ErrTooLarge):
		return web.Invalid("photo", "That photo is too large for us to print. Choose a smaller copy of it.")
	}

	return web.Fail(err)
}
