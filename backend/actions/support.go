package actions

import (
	"context"
	"errors"
	"uuid"

	"go.laravel.com/date"
	"go.laravel.com/db"
	"go.laravel.com/model"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"

	"app/models"
)

// ErrDispatched: the order has shipped, so its address can't change.
var ErrDispatched = errors.New("the order has been dispatched")

// Address is where a paid order goes, as 15b's "Change delivery address"
// or staff edit it.
type Address struct {
	Name    string `json:"name"`
	Phone   string `json:"phone"`
	Address string `json:"address"`
	City    string `json:"city"`
}

// Rules are openapi AddressChange's.
func (f *Address) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Name, rule.Required, rule.Max(100)),
		rule.Field(&f.Phone, rule.Required, rule.Max(30)),
		rule.Field(&f.Address, rule.Required, rule.Max(200)),
		rule.Field(&f.City, rule.Required, rule.Max(100)),
	)
}

// SupportContact is the one row of how customers reach Keepsake.
func SupportContact(ctx context.Context) (models.SupportContact, error) {
	return model.Find[models.SupportContact](ctx, 1)
}

// ChangeAddress points a paid order somewhere else until it ships. It's
// free: the total and arrival day stay. by is the staff member, or nil
// for the customer; either way the order's history shows it.
func ChangeAddress(ctx context.Context, order *models.Order, to Address, by *uuid.UUID) error {
	if order.Status != models.OrderPaid || order.Stage == nil {
		return ErrNotFound
	}
	if *order.Stage != models.StagePrinting && *order.Stage != models.StageBinding {
		return ErrDispatched
	}
	d := order.Delivery.V
	if d.Name == to.Name && d.Phone == to.Phone && d.Address == to.Address && d.City == to.City {
		return nil
	}
	d.Name, d.Phone, d.Address, d.City = to.Name, to.Phone, to.Address, to.City

	return db.Transaction(ctx, func(ctx context.Context) error {
		if err := model.Update(ctx, order, db.Values{"delivery": db.JSON[models.Delivery]{V: d}}); err != nil {
			return err
		}

		if err := model.Create(ctx, &models.OrderEvent{
			ID: uuid.NewV7(), OrderID: order.ID, UserID: by, Kind: models.EventAddress,
			Value: to.Name + ", " + to.Address + ", " + to.City + " · " + to.Phone, CreatedAt: date.Now(ctx),
		}); err != nil {
			return err
		}

		return TellBuyer(ctx, *order, UpdateAddress)
	})
}

// ReportProblem files a report in the support inbox. orderID, when given,
// must be one of user's orders.
func ReportProblem(ctx context.Context, user models.User, orderID *uuid.UUID, reason, message string) (models.SupportReport, error) {
	if orderID != nil {
		mine, err := model.Query[models.Order]().WhereEq("id", *orderID).WhereEq("user_id", user.ID).Exists(ctx)
		if err != nil {
			return models.SupportReport{}, err
		}
		if !mine {
			return models.SupportReport{}, ErrNotFound
		}
	}
	report := models.SupportReport{
		ID: uuid.NewV7(), UserID: user.ID, OrderID: orderID, Reason: reason, Message: message,
		Status: models.ReportOpen,
	}

	return report, model.Create(ctx, &report)
}

// NoteReport adds to a report's history; a status note also moves it.
func NoteReport(ctx context.Context, report *models.SupportReport, by uuid.UUID, kind models.NoteKind, body string) error {
	return db.Transaction(ctx, func(ctx context.Context) error {
		if kind == models.NoteStatus {
			if err := model.Update(ctx, report, db.Values{"status": body}); err != nil {
				return err
			}
		}

		return model.Create(ctx, &models.SupportNote{
			ID: uuid.NewV7(), SupportReportID: report.ID, UserID: &by, Kind: kind, Body: body,
		})
	})
}
