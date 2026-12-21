// Package orderconfirmations checks an order's payment with Paystack (openapi: confirmOrderPayment).
package orderconfirmations

import (
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
)

// Store marks the order paid once Paystack confirms it; 409 until then.
func Store(r *web.Request) *web.Response {
	order, err := actions.OwnOrder(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	if order, err = actions.ConfirmPayment(r, order); err != nil {
		return apierrors.Fail(err)
	}

	return web.JSON(actions.PresentOrder(order))
}
