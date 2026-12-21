// Package adminorderprints downloads an order's print files for the
// bindery: the pages and the front cover as PDFs, laid out as the customer
// left them.
package adminorderprints

import (
	"errors"
	"fmt"
	"io"
	"net/http"

	"go.laravel.com/model"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

func Show(r *web.Request) *web.Response {
	file := r.PathValue("file")
	if file != actions.PrintPages && file != actions.PrintCover {
		return web.Abort(http.StatusNotFound)
	}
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
	name := order.Reference + "-" + file + ".pdf"
	if order.Job != nil {
		name = fmt.Sprintf("job-%04d-%s.pdf", *order.Job, file)
	}
	ctx := r.Context()

	return web.StreamDownload(name, func(w io.Writer) error {
		return actions.WritePrintFile(ctx, w, job, file)
	})
}
