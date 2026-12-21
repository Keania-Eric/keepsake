// Package adminsupportnotes adds the team's notes to a support report.
// Customers never see them.
package adminsupportnotes

import (
	"go.laravel.com/model"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

type Note struct {
	Body string `json:"body"`
}

func (f *Note) Rules() validation.Rules {
	return validation.For(f, rule.Field(&f.Body, rule.Required, rule.Max(2000)))
}

func Store(r *web.Request) *web.Response {
	report, err := model.FromRoute[models.SupportReport](r, "report")
	if err != nil {
		return web.Fail(err)
	}
	f, err := r.Validate[Note]()
	if err != nil {
		return web.Fail(err)
	}
	if err := actions.NoteReport(r, &report, models.CurrentUser(r).ID, models.NoteText, f.Body); err != nil {
		return web.Fail(err)
	}

	return web.Back()
}
