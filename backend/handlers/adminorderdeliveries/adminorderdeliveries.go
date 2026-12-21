// Package adminorderdeliveries lets staff change where an order goes, as
// the customer can from 15b, until it ships.
package adminorderdeliveries

import (
	"errors"

	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

func Update(r *web.Request) *web.Response {
	order, err := model.FromRoute[models.Order](r)
	if err != nil {
		return web.Fail(err)
	}
	to, err := r.Validate[actions.Address]()
	if err != nil {
		return web.Fail(err)
	}
	err = actions.ChangeAddress(r, &order, to, &models.CurrentUser(r).ID)
	switch {
	case errors.Is(err, actions.ErrDispatched), errors.Is(err, actions.ErrNotFound):
		return web.Invalid("address", "It has shipped, so the address can't change here. Call the rider.")
	case err != nil:
		return web.Fail(err)
	}
	inertia.Flash(r, "toast", "Address changed.")

	return web.Back()
}
