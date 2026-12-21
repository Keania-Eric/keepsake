// Package booknameideas suggests titles for a book (openapi: nameIdeas).
package booknameideas

import (
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
	"app/support/bookmaker"
)

func Show(r *web.Request) *web.Response {
	_, pics, err := actions.BookPics(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}

	return web.JSON(bookmaker.Ideas(pics))
}
