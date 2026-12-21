// Package adminorderjobs is an order's job sheet and packing slip, printed
// for the bindery.
package adminorderjobs

import (
	"errors"
	"net/http"

	"go.laravel.com/inertia"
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
	b, d := job.Book, order.Delivery.V
	gift := d.For == "gift"
	var total *int64
	if !(gift && d.HidePrice) {
		total = &order.Total
	}
	from := ""
	if gift {
		from = job.Customer.DisplayName()
	}

	return inertia.Render("Admin/Orders/Job", inertia.Props{
		"order": map[string]any{
			"id": order.ID, "reference": order.Reference, "edition": order.Edition, "job": order.Job,
			"paidAt": order.PaidAt, "arrival": order.Arrival, "stage": order.Stage,
		},
		"book": map[string]any{
			"title": b.Title, "subtitle": b.Subtitle, "spineText": b.SpineText,
			"format": b.Format, "pages": b.PageCount, "cover": b.Cover.V,
		},
		"cover":    job.Cover,
		"pages":    job.Pages,
		"warnings": job.Warnings,
		"slip": map[string]any{
			"isGift": gift, "name": d.Name, "phone": d.Phone, "address": d.Address,
			"city": d.City, "note": d.Note, "from": from, "total": total,
		},
	})
}
