package adminsupport

import (
	"time"
	"uuid"

	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

// Note is one line of a report's history.
type Note struct {
	Kind string    `json:"kind"`
	Body string    `json:"body"`
	By   string    `json:"by"`
	At   time.Time `json:"at"`
}

// Show is one report: what they wrote, who they are, their order and the
// team's notes.
func Show(r *web.Request) *web.Response {
	report, err := model.FromRoute[models.SupportReport](r, "report")
	if err != nil {
		return web.Fail(err)
	}
	customer, err := model.Find[models.User](r, report.UserID)
	if err != nil {
		return web.Fail(err)
	}
	var order map[string]any
	if report.OrderID != nil {
		o, err := model.Find[models.Order](r, *report.OrderID)
		if err != nil {
			return web.Fail(err)
		}
		book, err := model.Find[models.Book](r, o.BookID)
		if err != nil {
			return web.Fail(err)
		}
		order = map[string]any{"id": o.ID, "edition": o.Edition, "title": book.Title, "stage": o.Stage, "status": o.Status}
	}
	notes, err := notes(r, report.ID)
	if err != nil {
		return web.Fail(err)
	}

	return inertia.Render("Admin/Support/Show", inertia.Props{
		"report": map[string]any{
			"id": report.ID, "reason": report.Reason, "message": report.Message,
			"status": report.Status, "at": report.CreatedAt,
		},
		"customer": map[string]any{
			"id": customer.ID, "name": customer.DisplayName(), "contact": customer.Contact, "contactType": customer.ContactType,
		},
		"order":    order,
		"notes":    notes,
		"statuses": models.ReportStatuses,
	})
}

func notes(r *web.Request, reportID uuid.UUID) ([]Note, error) {
	list, err := model.Query[models.SupportNote]().WhereEq("support_report_id", reportID).OrderBy("created_at").Get(r)
	if err != nil {
		return nil, err
	}
	var ids []uuid.UUID
	for _, n := range list {
		if n.UserID != nil {
			ids = append(ids, *n.UserID)
		}
	}
	names, _, err := lookups(r, ids, nil)
	if err != nil {
		return nil, err
	}
	out := make([]Note, len(list))
	for i, n := range list {
		by := "Someone no longer on the team"
		if n.UserID != nil {
			if name, ok := names[*n.UserID]; ok {
				by = name
			}
		}
		out[i] = Note{Kind: string(n.Kind), Body: n.Body, By: by, At: n.CreatedAt}
	}

	return out, nil
}

// Status moves a report along the inbox.
type Status struct {
	Status models.ReportStatus `json:"status"`
}

func (f *Status) Rules() validation.Rules {
	return validation.For(f, rule.Field(&f.Status, rule.Required,
		rule.In(models.ReportOpen, models.ReportInProgress, models.ReportResolved)))
}

func Update(r *web.Request) *web.Response {
	report, err := model.FromRoute[models.SupportReport](r, "report")
	if err != nil {
		return web.Fail(err)
	}
	f, err := r.Validate[Status]()
	if err != nil {
		return web.Fail(err)
	}
	if f.Status != report.Status {
		if err := actions.NoteReport(r, &report, models.CurrentUser(r).ID, models.NoteStatus, string(f.Status)); err != nil {
			return web.Fail(err)
		}
	}

	return web.Back()
}
