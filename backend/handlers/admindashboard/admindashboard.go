// Package admindashboard is the admin's home: the business at a glance.
package admindashboard

import (
	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/web"

	"app/handlers/adminorders"
	"app/models"
)

// Stats are the dashboard's figures. Revenue is what customers paid, in
// naira, before Paystack's fees.
type Stats struct {
	Customers    int            `json:"customers"`
	Books        int            `json:"books"`
	BooksOrdered int            `json:"booksOrdered"`
	Orders       int            `json:"orders"`
	Awaiting     int            `json:"awaitingPayment"`
	Revenue      int64          `json:"revenue"`
	ToFulfil     int            `json:"toFulfil"`
	ByStage      map[string]int `json:"byStage"`
}

// Show renders the dashboard, with the oldest unfulfilled orders first.
func Show(r *web.Request) *web.Response {
	stats, err := figures(r)
	if err != nil {
		return web.Fail(err)
	}
	next, err := unfulfilled().OrderBy("paid_at").OrderBy("job").Limit(5).Get(r)
	if err != nil {
		return web.Fail(err)
	}
	rows, err := adminorders.Rows(r, next)
	if err != nil {
		return web.Fail(err)
	}

	return inertia.Render("Admin/Dashboard", inertia.Props{"stats": stats, "toFulfil": rows})
}

func figures(r *web.Request) (Stats, error) {
	var s Stats
	var err error
	if s.Customers, err = model.Query[models.User]().WhereNull("role").Count(r); err != nil {
		return s, err
	}
	if s.Books, err = model.Query[models.Book]().Count(r); err != nil {
		return s, err
	}
	if s.BooksOrdered, err = model.Query[models.Book]().WhereEq("status", models.BookOrdered).Count(r); err != nil {
		return s, err
	}
	paid := func() *model.Builder[models.Order] {
		return model.Query[models.Order]().WhereEq("status", models.OrderPaid)
	}
	if s.Orders, err = paid().Count(r); err != nil {
		return s, err
	}
	if s.Awaiting, err = model.Query[models.Order]().WhereEq("status", models.OrderAwaitingPayment).Count(r); err != nil {
		return s, err
	}
	if s.Revenue, err = paid().Sum[int64](r, "total"); err != nil {
		return s, err
	}
	if s.ToFulfil, err = unfulfilled().Count(r); err != nil {
		return s, err
	}
	s.ByStage = map[string]int{}
	for _, st := range []models.OrderStage{models.StagePrinting, models.StageBinding, models.StageShipping} {
		if s.ByStage[string(st)], err = paid().WhereEq("stage", st).Count(r); err != nil {
			return s, err
		}
	}

	return s, nil
}

// unfulfilled is every paid order not yet delivered.
func unfulfilled() *model.Builder[models.Order] {
	return model.Query[models.Order]().WhereEq("status", models.OrderPaid).WhereNe("stage", models.StageDelivered)
}
