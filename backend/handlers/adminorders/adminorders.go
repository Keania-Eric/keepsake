// Package adminorders lists orders for staff (admin: Orders).
package adminorders

import (
	"slices"
	"strings"
	"time"

	"go.laravel.com/date"
	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/web"
	"uuid"

	"app/models"
)

// Tabs, in the order the page shows them. "paid" is every paid order.
var Tabs = []string{"paid", "printing", "binding", "shipping", "delivered", "awaiting_payment"}

// Row is one order in the list.
type Row struct {
	ID        string     `json:"id"`
	Reference string     `json:"reference"`
	Edition   *int64     `json:"edition"`
	Job       *int64     `json:"job"`
	Title     string     `json:"title"`
	Format    string     `json:"format"`
	Pages     int64      `json:"pages"`
	Customer  string     `json:"customer"`
	Recipient string     `json:"recipient"`
	City      string     `json:"city"`
	IsGift    bool       `json:"isGift"`
	Status    string     `json:"status"`
	Stage     *string    `json:"stage"`
	Total     int64      `json:"total"`
	PlacedAt  time.Time  `json:"placedAt"`
	PaidAt    *time.Time `json:"paidAt"`
	Arrival   *date.Date `json:"arrival"`
}

// Index lists orders, newest first, by tab (?tab=) and search (?q=: the
// reference, receipt email, recipient's name or phone).
func Index(r *web.Request) *web.Response {
	tab := r.URL.Query().Get("tab")
	if !slices.Contains(Tabs, tab) {
		tab = "paid"
	}
	search := strings.TrimSpace(r.URL.Query().Get("q"))

	counts := map[string]int{}
	for _, t := range Tabs {
		n, err := filtered(t, search).Count(r)
		if err != nil {
			return web.Fail(err)
		}
		counts[t] = n
	}

	page, err := filtered(tab, search).Latest().Paginate(r, r.Page(25))
	if err != nil {
		return web.Fail(err)
	}
	books, users, err := related(r, page.Items())
	if err != nil {
		return web.Fail(err)
	}

	return inertia.Render("Admin/Orders/Index", inertia.Props{
		"orders": page.WithQueryString().Map(func(o models.Order) Row { return row(o, books, users) }),
		"tab":    tab,
		"tabs":   Tabs,
		"counts": counts,
		"q":      search,
	})
}

func filtered(tab, search string) *model.Builder[models.Order] {
	q := model.Query[models.Order]()
	switch tab {
	case "awaiting_payment":
		q = q.WhereEq("status", models.OrderAwaitingPayment)
	case "paid":
		q = q.WhereEq("status", models.OrderPaid)
	default:
		q = q.WhereEq("status", models.OrderPaid).WhereEq("stage", tab)
	}
	if search != "" {
		like := "%" + search + "%"
		q = q.WhereGroup(func(g *model.Builder[models.Order]) *model.Builder[models.Order] {
			return g.WhereLike("reference", like, false).
				OrWhereLike("email", like, false).
				OrWhereRaw("delivery->>'name' ilike ?", like).
				OrWhereRaw("delivery->>'phone' ilike ?", like)
		})
	}

	return q
}

// Rows presents orders for the admin's tables.
func Rows(r *web.Request, orders []models.Order) ([]Row, error) {
	books, users, err := related(r, orders)
	if err != nil {
		return nil, err
	}
	rows := make([]Row, len(orders))
	for i, o := range orders {
		rows[i] = row(o, books, users)
	}

	return rows, nil
}

func related(r *web.Request, orders []models.Order) (map[uuid.UUID]models.Book, map[uuid.UUID]models.User, error) {
	var bookIDs, userIDs []uuid.UUID
	for _, o := range orders {
		bookIDs = append(bookIDs, o.BookID)
		userIDs = append(userIDs, o.UserID)
	}
	books := map[uuid.UUID]models.Book{}
	users := map[uuid.UUID]models.User{}
	if len(orders) == 0 {
		return books, users, nil
	}
	bs, err := model.Query[models.Book]().WhereIn("id", bookIDs).Get(r)
	if err != nil {
		return nil, nil, err
	}
	for _, b := range bs {
		books[b.ID] = b
	}
	us, err := model.Query[models.User]().WhereIn("id", userIDs).Get(r)
	if err != nil {
		return nil, nil, err
	}
	for _, u := range us {
		users[u.ID] = u
	}

	return books, users, nil
}

func row(o models.Order, books map[uuid.UUID]models.Book, users map[uuid.UUID]models.User) Row {
	b := books[o.BookID]
	u := users[o.UserID]
	customer := u.Contact
	if u.Name != nil && *u.Name != "" {
		customer = *u.Name
	}
	d := o.Delivery.V
	var stage *string
	if o.Stage != nil {
		s := string(*o.Stage)
		stage = &s
	}

	return Row{
		ID: o.ID.String(), Reference: o.Reference, Edition: o.Edition, Job: o.Job,
		Title: b.Title, Format: b.Format, Pages: b.PageCount,
		Customer: customer, Recipient: d.Name, City: d.City, IsGift: d.For == "gift",
		Status: string(o.Status), Stage: stage, Total: o.Total,
		PlacedAt: o.CreatedAt, PaidAt: o.PaidAt, Arrival: o.Arrival,
	}
}
