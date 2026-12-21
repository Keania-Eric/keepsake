// Package adminorderstages moves a paid order through the bindery:
// Printing → Binding → Shipping → Delivered.
package adminorderstages

import (
	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/handlers/adminorders"
	"app/models"
)

type Move struct {
	Stage models.OrderStage `json:"stage"`
}

func (f *Move) Rules() validation.Rules {
	return validation.For(f, rule.Field(&f.Stage, rule.Required,
		rule.In(models.StagePrinting, models.StageBinding, models.StageShipping, models.StageDelivered)))
}

// Store moves the order on a stage, or back one to undo a mistake.
func Store(r *web.Request) *web.Response {
	order, err := model.FromRoute[models.Order](r)
	if err != nil {
		return web.Fail(err)
	}
	form, err := r.Validate[Move]()
	if err != nil {
		return web.Fail(err)
	}
	if order.Status != models.OrderPaid || order.Stage == nil {
		return web.Invalid("stage", "This order isn't paid yet.")
	}
	if !adminorders.Adjacent(*order.Stage, form.Stage) {
		return web.Invalid("stage", "Move an order one stage at a time.")
	}
	order.Stage = &form.Stage
	if err := adminorders.Record(r, &order, models.EventStage, string(form.Stage)); err != nil {
		return web.Fail(err)
	}
	if about, ok := tells[form.Stage]; ok {
		if err := actions.TellBuyer(r, order, about); err != nil {
			return web.Fail(err)
		}
	}
	inertia.Flash(r, "toast", "Moved to "+label(form.Stage)+".")

	return web.Back()
}

// tells: the stages the buyer hears about by email.
var tells = map[models.OrderStage]actions.Update{
	models.StageShipping:  actions.UpdateShipping,
	models.StageDelivered: actions.UpdateDelivered,
}

func label(s models.OrderStage) string {
	return map[models.OrderStage]string{
		models.StagePrinting: "Printing", models.StageBinding: "Binding",
		models.StageShipping: "Shipping", models.StageDelivered: "Delivered",
	}[s]
}
