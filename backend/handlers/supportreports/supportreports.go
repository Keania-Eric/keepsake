// Package supportreports takes "Report a problem" from the app (15b).
package supportreports

import (
	"uuid"

	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
)

// Report is openapi ProblemReport.
type Report struct {
	OrderID *uuid.UUID `json:"order_id"`
	Reason  string     `json:"reason"`
	Message string     `json:"message"`
}

func (f *Report) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Reason, rule.Required, rule.In(models.ReportReasons...)),
		rule.Field(&f.Message, rule.Required, rule.Max(2000)),
	)
}

// Store is openapi reportProblem.
func Store(r *web.Request) *web.Response {
	form, err := r.Validate[Report]()
	if err != nil {
		return web.Fail(err)
	}
	report, err := actions.ReportProblem(r, *models.CurrentUser(r), form.OrderID, form.Reason, form.Message)
	if err != nil {
		return apierrors.Fail(err)
	}

	return web.JSON(map[string]uuid.UUID{"id": report.ID}).WithStatus(201)
}
