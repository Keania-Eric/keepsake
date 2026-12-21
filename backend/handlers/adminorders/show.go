package adminorders

import (
	"context"
	"slices"
	"time"

	"go.laravel.com/date"
	"go.laravel.com/db"
	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"
	"uuid"

	"app/actions"
	"app/models"
)

// Event is one line of the order's history.
type Event struct {
	Kind  string    `json:"kind"`
	Value string    `json:"value"`
	At    time.Time `json:"at"`
	By    string    `json:"by"`
}

// Show is one order: what to make, where it goes, its payment and history.
func Show(r *web.Request) *web.Response {
	order, err := model.FromRoute[models.Order](r)
	if err != nil {
		return web.Fail(err)
	}
	book, err := model.Find[models.Book](r, order.BookID)
	if err != nil {
		return web.Fail(err)
	}
	customer, err := model.Find[models.User](r, order.UserID)
	if err != nil {
		return web.Fail(err)
	}
	orders, err := model.Query[models.Order]().WhereEq("user_id", order.UserID).
		WhereEq("status", models.OrderPaid).Count(r)
	if err != nil {
		return web.Fail(err)
	}
	history, err := events(r, order.ID)
	if err != nil {
		return web.Fail(err)
	}
	d := order.Delivery.V

	return inertia.Render("Admin/Orders/Show", inertia.Props{
		"order": map[string]any{
			"id": order.ID, "reference": order.Reference, "edition": order.Edition, "job": order.Job,
			"status": order.Status, "stage": order.Stage, "total": order.Total,
			"method": order.Method, "email": order.Email,
			"placedAt": order.CreatedAt, "paidAt": order.PaidAt, "arrival": order.Arrival,
		},
		"delivery": map[string]any{
			"isGift": d.For == "gift", "name": d.Name, "phone": d.Phone,
			"address": d.Address, "city": d.City, "note": d.Note, "hidePrice": d.HidePrice,
		},
		"book": map[string]any{
			"title": book.Title, "subtitle": book.Subtitle, "format": book.Format,
			"pages": book.PageCount, "printScore": book.PrintScore,
		},
		"customer": map[string]any{
			"id": customer.ID, "name": customer.DisplayName(), "contact": customer.Contact,
			"contactType": customer.ContactType, "paidOrders": orders,
		},
		"history": history,
		"stages":  models.Stages,
	})
}

func events(r *web.Request, orderID uuid.UUID) ([]Event, error) {
	list, err := model.Query[models.OrderEvent]().WhereEq("order_id", orderID).
		OrderBy("created_at").Get(r)
	if err != nil {
		return nil, err
	}
	var staffIDs []uuid.UUID
	for _, e := range list {
		if e.UserID != nil {
			staffIDs = append(staffIDs, *e.UserID)
		}
	}
	names := map[uuid.UUID]string{}
	if len(staffIDs) > 0 {
		staff, err := model.Query[models.User]().WhereIn("id", staffIDs).Get(r)
		if err != nil {
			return nil, err
		}
		for _, u := range staff {
			names[u.ID] = u.DisplayName()
		}
	}
	out := make([]Event, len(list))
	for i, e := range list {
		by := "Someone no longer on the team"
		if e.UserID == nil && e.Kind == models.EventAddress {
			by = "The customer, in the app"
		}
		if e.Kind == models.EventEmail {
			by = "Keepsake, by email"
		}
		if e.UserID != nil {
			if n, ok := names[*e.UserID]; ok {
				by = n
			}
		}
		out[i] = Event{Kind: string(e.Kind), Value: e.Value, At: e.CreatedAt, By: by}
	}

	return out, nil
}

// Arrival is the delivery date staff promise the customer.
type Arrival struct {
	Arrival date.Date `json:"arrival"`
}

func (f *Arrival) Rules() validation.Rules {
	return validation.For(f, rule.Field(&f.Arrival, rule.Required, rule.Date))
}

// Update changes a paid order's arrival date, and notes it in the history.
func Update(r *web.Request) *web.Response {
	order, err := model.FromRoute[models.Order](r)
	if err != nil {
		return web.Fail(err)
	}
	form, err := r.Validate[Arrival]()
	if err != nil {
		return web.Fail(err)
	}
	if order.Status != models.OrderPaid || order.Stage == nil || *order.Stage == models.StageDelivered {
		return web.Invalid("arrival", "Only a paid order on its way can get a new date.")
	}
	if order.Arrival != nil && *order.Arrival == form.Arrival {
		return web.Back()
	}
	order.Arrival = &form.Arrival
	if err := Record(r, &order, models.EventArrival, form.Arrival.String()); err != nil {
		return web.Fail(err)
	}
	if err := actions.TellBuyer(r, order, actions.UpdateArrival); err != nil {
		return web.Fail(err)
	}
	inertia.Flash(r, "toast", "Arrival date changed.")

	return web.Back()
}

// Record saves the order and adds the change to its history, together.
func Record(r *web.Request, order *models.Order, kind models.OrderEventKind, value string) error {
	staff := models.CurrentUser(r).ID

	return db.Transaction(r, func(ctx context.Context) error {
		if err := model.Save(ctx, order); err != nil {
			return err
		}

		return model.Create(ctx, &models.OrderEvent{
			ID: uuid.NewV7(), OrderID: order.ID, UserID: &staff,
			Kind: kind, Value: value, CreatedAt: date.Now(r),
		})
	})
}

// Adjacent reports whether an order may move from one stage to another:
// on to the next, or back one to undo a mistake.
func Adjacent(from, to models.OrderStage) bool {
	i, j := slices.Index(models.Stages, from), slices.Index(models.Stages, to)
	return i >= 0 && j >= 0 && (j == i+1 || j == i-1)
}
