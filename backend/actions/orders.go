package actions

import (
	"context"
	"errors"
	"fmt"
	laravel "go.laravel.com"
	"strings"
	"time"
	"uuid"

	"go.laravel.com/date"
	"go.laravel.com/db"
	"go.laravel.com/model"

	"app/models"
	"app/services"
	"app/support/bookmaker"
	"app/support/paystack"
)

var (
	ErrUploading = errors.New("some photos are still uploading")
	ErrNotPaid   = errors.New("the payment hasn't been received")
)

// EmptyFrames refuses an order whose book would print a blank photo frame.
type EmptyFrames struct{ Page int }

func (e EmptyFrames) Error() string { return fmt.Sprintf("page %d has an empty photo frame", e.Page) }

// ArrivalDays from payment to the door (Figma 14's tracker).
const ArrivalDays = 5

// PriceChanged is placeOrder's answer when the buyer saw another total.
type PriceChanged struct{ Total int64 }

func (e PriceChanged) Error() string { return "the prices changed" }

// CurrentPrices is the newest price list.
func CurrentPrices(ctx context.Context) (models.PriceList, error) {
	return model.Query[models.PriceList]().OrderByDesc("created_at").OrderByDesc("id").First(ctx)
}

// Channels limits Paystack's sheet to the method picked on 13.
var Channels = map[string][]string{
	"card":          {"card"},
	"bank_transfer": {"bank_transfer"},
	"ussd":          {"ussd"},
}

// PlaceOrder prices user's draft at today's prices, which must match the
// total the buyer saw, saves the order and starts its Paystack transaction.
// Nothing is paid yet.
func PlaceOrder(ctx context.Context, user models.User, bookID string, d models.Delivery, email, method, callbackURL string, expected int64) (models.Order, error) {
	book, err := OwnBook(ctx, user, bookID)
	if err != nil {
		return models.Order{}, err
	}
	if book.Status != models.BookDraft {
		return models.Order{}, ErrNotDraft
	}
	pending, err := model.Query[models.Photo]().
		WhereIn("id", model.Query[models.BookPhoto]().WhereEq("book_id", book.ID).Select("photo_id")).
		WhereEq("status", models.PhotoPending).Count(ctx)
	if err != nil {
		return models.Order{}, err
	}
	if pending > 0 {
		return models.Order{}, ErrUploading
	}
	spreads, _, err := Spreads(ctx, book)
	if err != nil {
		return models.Order{}, err
	}
	if page := bookmaker.FirstEmptyPage(spreads); page > 0 {
		return models.Order{}, EmptyFrames{Page: page}
	}
	prices, err := CurrentPrices(ctx)
	if err != nil {
		return models.Order{}, err
	}
	total := prices.Total(book.Format, book.PageCount, d.City)
	if total != expected {
		return models.Order{}, PriceChanged{Total: total}
	}

	id := uuid.NewV7()
	order := models.Order{
		ID: id, UserID: user.ID, BookID: book.ID, Status: models.OrderAwaitingPayment,
		Method: method, Email: email, Delivery: db.NewJSON(d), Total: total,
		Reference: "ks-" + id.String(),
	}
	init, err := services.From(ctx).Paystack.Initialize(ctx, paystack.InitInput{
		Email: email, Kobo: order.Total * 100, Reference: order.Reference,
		Channels: Channels[method], Metadata: map[string]string{"order_id": id.String()},
		CallbackURL: callbackURL,
	})
	if err != nil {
		laravel.Report(ctx, fmt.Errorf("starting payment for order %s: %w", id, err))
		return models.Order{}, err
	}
	order.AccessCode, order.AuthorizationURL = &init.AccessCode, &init.AuthorizationURL
	err = model.Create(ctx, &order)

	return order, err
}

// OwnOrder loads one of user's orders by its route id; anyone else's is ErrNotFound.
func OwnOrder(ctx context.Context, user models.User, id string) (models.Order, error) {
	key, err := uuid.Parse(id)
	if err != nil {
		return models.Order{}, ErrNotFound
	}
	order, err := model.Query[models.Order]().WhereEq("id", key).WhereEq("user_id", user.ID).First(ctx)
	if db.IsNotFound(err) {
		return order, ErrNotFound
	}

	return order, err
}

// OrderByReference finds an order from a Paystack event.
func OrderByReference(ctx context.Context, reference string) (models.Order, error) {
	order, err := model.Query[models.Order]().WhereEq("reference", reference).First(ctx)
	if db.IsNotFound(err) {
		return order, ErrNotFound
	}

	return order, err
}

// ConfirmPayment asks Paystack about order's transaction and, when it
// succeeded for the full amount in naira, marks the order paid and its
// book ordered. Safe to call again: a paid order is returned as it is.
func ConfirmPayment(ctx context.Context, order models.Order) (models.Order, error) {
	if order.Status == models.OrderPaid {
		return order, nil
	}
	txn, err := services.From(ctx).Paystack.Verify(ctx, order.Reference)
	if err != nil {
		return order, err
	}
	if txn.Status != "success" || txn.Amount != order.Total*100 || txn.Currency != "NGN" {
		return order, ErrNotPaid
	}

	err = db.Transaction(ctx, func(ctx context.Context) error {
		locked, err := model.Query[models.Order]().WhereEq("id", order.ID).LockForUpdate().First(ctx)
		if err != nil {
			return err
		}
		if order = locked; order.Status == models.OrderPaid {
			return nil
		}
		// The user's row serializes their editions.
		if _, err := model.Query[models.User]().WhereEq("id", order.UserID).LockForUpdate().First(ctx); err != nil {
			return err
		}
		paid, err := model.Query[models.Order]().WhereEq("user_id", order.UserID).WhereEq("status", models.OrderPaid).Count(ctx)
		if err != nil {
			return err
		}
		paidAt := date.Now(ctx)
		if txn.PaidAt != nil {
			paidAt = txn.PaidAt.UTC()
		}
		edition := paid + 1
		// The unique index settles a race: the loser's confirmation fails
		// and is retried (the app polls, Paystack resends its webhook).
		last, err := db.SelectOne[struct{ Job *int64 }](ctx, "select max(job) as job from orders")
		if err != nil {
			return err
		}
		job := int64(1)
		if last.Job != nil {
			job = *last.Job + 1
		}
		arrival := date.Today(ctx).AddDays(ArrivalDays)
		if err := model.Update(ctx, &order, db.Values{
			"status": models.OrderPaid, "stage": models.StagePrinting, "edition": edition, "job": job,
			"arrival": arrival, "paid_at": paidAt,
		}); err != nil {
			return err
		}
		_, err = model.Query[models.Book]().WhereEq("id", order.BookID).
			Update(ctx, db.Values{"status": models.BookOrdered, "edition": edition})

		return err
	})

	return order, err
}

// ActiveOrder is user's newest paid order not yet delivered, or ErrNotFound.
func ActiveOrder(ctx context.Context, user models.User) (models.Order, error) {
	order, err := model.Query[models.Order]().
		WhereEq("user_id", user.ID).WhereEq("status", models.OrderPaid).
		WhereNe("stage", models.StageDelivered).
		OrderByDesc("paid_at").First(ctx)
	if db.IsNotFound(err) {
		return order, ErrNotFound
	}

	return order, err
}

// OrderJSON is openapi Order.
type OrderJSON struct {
	ID        uuid.UUID         `json:"id"`
	BookID    uuid.UUID         `json:"book_id"`
	Edition   int64             `json:"edition"`
	Stage     models.OrderStage `json:"stage"`
	Arrival   string            `json:"arrival"`
	PlacedAt  time.Time         `json:"placed_at"`
	DeliverTo string            `json:"deliver_to"`
	Recipient string            `json:"recipient"`
	IsGift    bool              `json:"is_gift"`
	Total     int64             `json:"total"`
	Delivery  models.Delivery   `json:"delivery"`
}

// PresentOrder shapes a paid order for the app.
func PresentOrder(o models.Order) OrderJSON {
	d := o.Delivery.V
	area := d.Address
	if i := strings.LastIndex(area, ","); i >= 0 {
		area = area[i+1:]
	}
	area = strings.TrimSpace(area)
	gift := d.For == "gift"
	to := "To you, " + area
	if gift {
		to = "Gift to " + d.Name + ", " + area
	}
	out := OrderJSON{
		ID: o.ID, BookID: o.BookID, DeliverTo: to, Recipient: d.Name, IsGift: gift, Total: o.Total,
		Delivery: d,
	}
	if o.Edition != nil {
		out.Edition = *o.Edition
	}
	if o.Stage != nil {
		out.Stage = *o.Stage
	}
	if o.Arrival != nil {
		out.Arrival = o.Arrival.String()
	}
	if o.PaidAt != nil {
		out.PlacedAt = o.PaidAt.UTC()
	}

	return out
}
