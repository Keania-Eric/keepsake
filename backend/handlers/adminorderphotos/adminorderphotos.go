// Package adminorderphotos downloads an order's photos for the bindery,
// cropped for print.
package adminorderphotos

import (
	"errors"
	"io"
	"net/http"

	"go.laravel.com/model"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

func Show(r *web.Request) *web.Response {
	order, err := model.FromRoute[models.Order](r)
	if err != nil {
		return web.Fail(err)
	}
	job, err := actions.LoadJob(r, order)
	if errors.Is(err, actions.ErrNotFound) {
		return web.Abort(http.StatusNotFound)
	}
	if err != nil {
		return web.Fail(err)
	}
	name := order.Reference + "-photos.zip"
	ctx := r.Context()

	return web.StreamDownload(name, func(w io.Writer) error {
		return actions.WritePhotos(ctx, w, job)
	})
}
