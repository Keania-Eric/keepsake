// Package photouploads signs where to upload a photo's bytes (openapi: photoUploadTarget).
package photouploads

import (
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
)

type Upload struct {
	ContentType string `json:"content_type"`
	Bytes       int64  `json:"bytes"`
}

func (f *Upload) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.ContentType, rule.Required, rule.In("image/jpeg", "image/heic", "image/png")),
		rule.Field(&f.Bytes, rule.Required, rule.Between(1, actions.MaxPhotoBytes)),
	)
}

// Store signs where to upload a photo's bytes (openapi: photoUploadTarget).
func Store(r *web.Request) *web.Response {
	photo, err := actions.OwnPhoto(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	form, err := r.Validate[Upload]()
	if err != nil {
		return web.Fail(err)
	}
	target, err := actions.UploadTarget(r, &photo, form.ContentType, form.Bytes)
	if err != nil {
		return apierrors.Fail(err)
	}
	headers := map[string]string{}
	for name := range target.Header {
		headers[name] = target.Header.Get(name)
	}

	return web.JSON(map[string]any{
		"url": target.URL, "method": target.Method, "headers": headers,
		"expires_in": int(actions.UploadLifetime.Seconds()),
	})
}
