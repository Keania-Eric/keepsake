// Package admincustomers lists the app's customers for staff, read-only
// (admin: Customers). A customer is any user without a staff role.
package admincustomers

import (
	"strings"
	"time"
	"uuid"

	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/web"

	"app/models"
)

// Row is one customer in the list.
type Row struct {
	ID          uuid.UUID  `json:"id"`
	Name        string     `json:"name"`
	Contact     string     `json:"contact"`
	ContactType string     `json:"contactType"`
	PaidOrders  int        `json:"paidOrders"`
	Spent       int64      `json:"spent"`
	LastOrder   *time.Time `json:"lastOrder"`
	JoinedAt    time.Time  `json:"joinedAt"`
}

// Index lists customers, newest first, searchable (?q=: name, email or phone).
func Index(r *web.Request) *web.Response {
	search := strings.TrimSpace(r.URL.Query().Get("q"))
	q := model.Query[models.User]().WhereNull("role")
	if search != "" {
		like := "%" + search + "%"
		q = q.WhereGroup(func(g *model.Builder[models.User]) *model.Builder[models.User] {
			return g.WhereLike("name", like, false).OrWhereLike("contact", like, false)
		})
	}
	page, err := q.Latest().Paginate(r, r.Page(25))
	if err != nil {
		return web.Fail(err)
	}
	var ids []uuid.UUID
	for _, u := range page.Items() {
		ids = append(ids, u.ID)
	}
	paid, err := paidOrders(r, ids)
	if err != nil {
		return web.Fail(err)
	}

	return inertia.Render("Admin/Customers/Index", inertia.Props{
		"customers": page.WithQueryString().Map(func(u models.User) Row {
			row := Row{ID: u.ID, Name: u.DisplayName(), Contact: u.Contact, ContactType: string(u.ContactType), JoinedAt: u.CreatedAt}
			for _, o := range paid[u.ID] {
				row.PaidOrders++
				row.Spent += o.Total
				if row.LastOrder == nil || o.PaidAt != nil && o.PaidAt.After(*row.LastOrder) {
					row.LastOrder = o.PaidAt
				}
			}

			return row
		}),
		"q": search,
	})
}

// paidOrders groups the paid orders of users by user.
func paidOrders(r *web.Request, users []uuid.UUID) (map[uuid.UUID][]models.Order, error) {
	out := map[uuid.UUID][]models.Order{}
	if len(users) == 0 {
		return out, nil
	}
	orders, err := model.Query[models.Order]().WhereIn("user_id", users).WhereEq("status", models.OrderPaid).Get(r)
	for _, o := range orders {
		out[o.UserID] = append(out[o.UserID], o)
	}

	return out, err
}
