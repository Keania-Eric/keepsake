// Package adminsupport is the inbox for the app's "Report a problem" (15b).
package adminsupport

import (
	"slices"
	"time"
	"uuid"

	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/web"

	"app/models"
)

// Row is one report in the inbox.
type Row struct {
	ID       uuid.UUID           `json:"id"`
	Reason   string              `json:"reason"`
	Message  string              `json:"message"`
	Status   models.ReportStatus `json:"status"`
	Customer string              `json:"customer"`
	Edition  *int64              `json:"edition"`
	At       time.Time           `json:"at"`
}

func Index(r *web.Request) *web.Response {
	status := models.ReportStatus(r.URL.Query().Get("status"))
	if !slices.Contains(models.ReportStatuses, status) {
		status = models.ReportOpen
	}
	counts := map[models.ReportStatus]int{}
	for _, s := range models.ReportStatuses {
		n, err := model.Query[models.SupportReport]().WhereEq("status", s).Count(r)
		if err != nil {
			return web.Fail(err)
		}
		counts[s] = n
	}
	q := model.Query[models.SupportReport]().WhereEq("status", status)
	if status == models.ReportResolved {
		q = q.OrderByDesc("updated_at")
	} else {
		q = q.OrderBy("created_at") // oldest waiting first
	}
	page, err := q.Paginate(r, r.Page(25))
	if err != nil {
		return web.Fail(err)
	}
	var userIDs, orderIDs []uuid.UUID
	for _, s := range page.Items() {
		userIDs = append(userIDs, s.UserID)
		if s.OrderID != nil {
			orderIDs = append(orderIDs, *s.OrderID)
		}
	}
	names, editions, err := lookups(r, userIDs, orderIDs)
	if err != nil {
		return web.Fail(err)
	}

	return inertia.Render("Admin/Support/Index", inertia.Props{
		"status":   status,
		"statuses": models.ReportStatuses,
		"counts":   counts,
		"reports": page.WithQueryString().Map(func(s models.SupportReport) Row {
			row := Row{ID: s.ID, Reason: s.Reason, Message: s.Message, Status: s.Status, Customer: names[s.UserID], At: s.CreatedAt}
			if s.OrderID != nil {
				row.Edition = editions[*s.OrderID]
			}
			return row
		}),
	})
}

func lookups(r *web.Request, userIDs, orderIDs []uuid.UUID) (map[uuid.UUID]string, map[uuid.UUID]*int64, error) {
	names := map[uuid.UUID]string{}
	editions := map[uuid.UUID]*int64{}
	if len(userIDs) > 0 {
		users, err := model.Query[models.User]().WhereIn("id", userIDs).Get(r)
		if err != nil {
			return nil, nil, err
		}
		for _, u := range users {
			names[u.ID] = u.DisplayName()
		}
	}
	if len(orderIDs) > 0 {
		orders, err := model.Query[models.Order]().WhereIn("id", orderIDs).Get(r)
		if err != nil {
			return nil, nil, err
		}
		for _, o := range orders {
			editions[o.ID] = o.Edition
		}
	}

	return names, editions, nil
}
