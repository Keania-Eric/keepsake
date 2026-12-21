package me

import (
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

// Show returns the signed-in account (openapi: currentUser)...
func Show(r *web.Request) *web.Response {
	account, err := actions.AccountOf(r, *r.User[models.User]())
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(account)
}
