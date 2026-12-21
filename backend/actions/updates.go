package actions

import (
	"context"
	"fmt"
	"strings"
	"uuid"

	"go.laravel.com/date"
	"go.laravel.com/mail"
	"go.laravel.com/model"

	"app/mails"
	"app/models"
)

// Update is a moment the buyer hears about by email.
type Update string

const (
	UpdateShipping  Update = "shipping"
	UpdateDelivered Update = "delivered"
	UpdateArrival   Update = "arrival"
	UpdateAddress   Update = "address"
)

// once: a stage moved back and on again doesn't email the buyer twice.
var once = map[Update]bool{UpdateShipping: true, UpdateDelivered: true}

// TellBuyer emails the buyer about order and notes it in the order's
// history. A gift's recipient hears nothing, so the surprise is kept.
func TellBuyer(ctx context.Context, order models.Order, about Update) error {
	if once[about] {
		sent, err := model.Query[models.OrderEvent]().
			WhereEq("order_id", order.ID).WhereEq("kind", models.EventEmail).WhereEq("value", string(about)).
			Exists(ctx)
		if err != nil || sent {
			return err
		}
	}
	buyer, err := model.Find[models.User](ctx, order.UserID)
	if err != nil {
		return err
	}
	book, err := model.Find[models.Book](ctx, order.BookID)
	if err != nil {
		return err
	}
	d := order.Delivery.V
	m := mails.OrderUpdate{
		About:     string(about),
		FirstName: firstName(buyer),
		Title:     book.Title,
		Gift:      d.For == "gift",
		Recipient: d.Name,
		Address:   d.Address + ", " + d.City,
		Phone:     d.Phone,
	}
	if order.Edition != nil {
		m.Edition = fmt.Sprintf("No. %03d", *order.Edition)
	}
	if order.Arrival != nil {
		m.Arrival = order.Arrival.Format("Monday, 2 January")
	}
	if err := mail.To(mail.Addr(order.Email)).Queue(ctx, m); err != nil {
		return err
	}

	return model.Create(ctx, &models.OrderEvent{
		ID: uuid.NewV7(), OrderID: order.ID, Kind: models.EventEmail, Value: string(about), CreatedAt: date.Now(ctx),
	})
}

func firstName(u models.User) string {
	if u.Name == nil || strings.TrimSpace(*u.Name) == "" {
		return "there"
	}

	return strings.Fields(*u.Name)[0]
}
