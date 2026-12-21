package models

import (
	"time"
	"uuid"

	"go.laravel.com/date"
	"go.laravel.com/db"
)

type OrderStatus string

const (
	OrderAwaitingPayment OrderStatus = "awaiting_payment"
	OrderPaid            OrderStatus = "paid"
)

type OrderStage string

const (
	StagePrinting  OrderStage = "printing"
	StageBinding   OrderStage = "binding"
	StageShipping  OrderStage = "shipping"
	StageDelivered OrderStage = "delivered"
)

// Order is one checkout. Total is whole naira; Paystack is charged in kobo.
type Order struct {
	ID               uuid.UUID
	UserID           uuid.UUID
	BookID           uuid.UUID
	Status           OrderStatus
	Method           string
	Email            string
	Delivery         db.JSON[Delivery]
	Total            int64
	Reference        string
	AccessCode       *string
	AuthorizationURL *string
	Edition          *int64
	Stage            *OrderStage
	Arrival          *date.Date
	PaidAt           *time.Time
	CreatedAt        time.Time
	UpdatedAt        time.Time
}

// Delivery is the form from 12 / 12a (openapi DeliveryInput).
type Delivery struct {
	For       string `json:"for"`
	Name      string `json:"name"`
	Phone     string `json:"phone"`
	Address   string `json:"address"`
	City      string `json:"city"`
	Note      string `json:"note"`
	HidePrice bool   `json:"hide_price"`
}
