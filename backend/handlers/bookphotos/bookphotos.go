// Package bookphotos lists a book's photos (openapi: listBookPhotos).
package bookphotos

import (
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
)

func Index(r *web.Request) *web.Response {
	book, err := actions.OwnBook(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	photos, err := actions.PhotosOf(r, book)
	if err != nil {
		return web.Fail(err)
	}
	out := make([]actions.PhotoJSON, len(photos))
	for i, p := range photos {
		if out[i], err = actions.PresentPhoto(r, p); err != nil {
			return web.Fail(err)
		}
	}

	return web.JSON(map[string]any{"photos": out})
}
