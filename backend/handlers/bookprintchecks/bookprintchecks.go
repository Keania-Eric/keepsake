// Package bookprintchecks scores a book for print (openapi: printCheck).
package bookprintchecks

import (
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
	"app/support/bookmaker"
)

func Show(r *web.Request) *web.Response {
	book, err := actions.OwnBook(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	spreads, pics, err := actions.Spreads(r, book)
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(bookmaker.Check(pics, spreads, book.SpineText))
}
