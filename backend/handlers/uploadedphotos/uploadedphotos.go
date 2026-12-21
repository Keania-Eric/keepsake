// Package uploadedphotos confirms a photo's upload (openapi: confirmPhotoUpload).
package uploadedphotos

import (
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
)

// Store checks the stored file and marks the photo uploaded (openapi: confirmPhotoUpload).
func Store(r *web.Request) *web.Response {
	photo, err := actions.OwnPhoto(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	if err := actions.ConfirmUpload(r, &photo); err != nil {
		return apierrors.Fail(err)
	}
	out, err := actions.PresentPhoto(r, photo)
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(out)
}
