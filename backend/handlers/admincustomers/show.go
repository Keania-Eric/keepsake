package admincustomers

import (
	"time"
	"uuid"

	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/web"

	"app/handlers/adminorders"
	"app/models"
)

// Report is one of the customer's "Report a problem" messages.
type Report struct {
	ID      uuid.UUID           `json:"id"`
	Reason  string              `json:"reason"`
	Message string              `json:"message"`
	Status  models.ReportStatus `json:"status"`
	At      time.Time           `json:"at"`
}

// Show is one customer: how to reach them, their orders and their reports.
func Show(r *web.Request) *web.Response {
	user, err := model.FromRoute[models.User](r, "customer")
	if err != nil {
		return web.Fail(err)
	}
	if user.IsStaff() {
		return web.Abort(404)
	}
	orders, err := model.Query[models.Order]().WhereEq("user_id", user.ID).Latest().Get(r)
	if err != nil {
		return web.Fail(err)
	}
	rows, err := adminorders.Rows(r, orders)
	if err != nil {
		return web.Fail(err)
	}
	books, err := model.Query[models.Book]().WhereEq("user_id", user.ID).Count(r)
	if err != nil {
		return web.Fail(err)
	}
	reports, err := model.Query[models.SupportReport]().WhereEq("user_id", user.ID).Latest().Get(r)
	if err != nil {
		return web.Fail(err)
	}
	list := make([]Report, len(reports))
	for i, s := range reports {
		list[i] = Report{ID: s.ID, Reason: s.Reason, Message: s.Message, Status: s.Status, At: s.CreatedAt}
	}
	var spent int64
	paid := 0
	for _, o := range orders {
		if o.Status == models.OrderPaid {
			paid++
			spent += o.Total
		}
	}

	return inertia.Render("Admin/Customers/Show", inertia.Props{
		"customer": map[string]any{
			"id": user.ID, "name": user.DisplayName(), "contact": user.Contact,
			"contactType": user.ContactType, "joinedAt": user.CreatedAt,
		},
		"stats":   map[string]any{"paidOrders": paid, "spent": spent, "books": books},
		"orders":  rows,
		"reports": list,
	})
}
