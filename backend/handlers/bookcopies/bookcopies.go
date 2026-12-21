// Package bookcopies starts a new draft from a book (openapi: duplicateBook).
package bookcopies

import (
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
)

func Store(r *web.Request) *web.Response {
	book, err := actions.OwnBook(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	copied, err := actions.Duplicate(r, book)
	if err != nil {
		return web.Fail(err)
	}
	out, err := actions.PresentBook(r, copied)
	if err != nil {
		return web.Fail(err)
	}

	return web.Created(out)
}
