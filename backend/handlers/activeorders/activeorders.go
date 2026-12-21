// Package activeorders serves Home's tracker (openapi: activeOrder).
package activeorders

import (
	"errors"

	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

// Show returns the newest paid order not yet delivered, or 204.
func Show(r *web.Request) *web.Response {
	order, err := actions.ActiveOrder(r, *models.CurrentUser(r))
	if errors.Is(err, actions.ErrNotFound) {
		return web.NoContent()
	}
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(actions.PresentOrder(order))
}
