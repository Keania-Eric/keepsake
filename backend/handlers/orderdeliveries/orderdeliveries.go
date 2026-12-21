// Package orderdeliveries changes where a paid order goes (15b).
package orderdeliveries

import (
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
)

// Update is openapi changeDelivery.
func Update(r *web.Request) *web.Response {
	order, err := actions.OwnOrder(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	to, err := r.Validate[actions.Address]()
	if err != nil {
		return web.Fail(err)
	}
	if err := actions.ChangeAddress(r, &order, to, nil); err != nil {
		return apierrors.Fail(err)
	}

	return web.JSON(actions.PresentOrder(order))
}
