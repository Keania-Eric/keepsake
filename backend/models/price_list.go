package models

import (
	"context"
	"strings"
	"time"
	"uuid"

	"go.laravel.com/auth"
	"go.laravel.com/numeric"
)

// IncludedPages are in every book's base price; staff don't edit it.
const IncludedPages = 32

// PriceList is one version of the prices, in whole naira. The newest is in
// force; older ones are the history.
type PriceList struct {
	ID                uuid.UUID
	Softcover         int64
	Hardcover         int64
	ExtraPair         int64
	LagosDelivery     int64
	LagosTime         string
	ElsewhereDelivery int64
	ElsewhereTime     string
	NairaPerUsd       numeric.Decimal
	UserID            *uuid.UUID
	CreatedAt         time.Time
}

// Book is a book's price before delivery: the format's price plus each
// started pair of pages beyond the included ones.
func (p PriceList) Book(format string, pages int64) int64 {
	total := p.Hardcover
	if format == "softcover" {
		total = p.Softcover
	}
	if extra := pages - IncludedPages; extra > 0 {
		total += (extra + 1) / 2 * p.ExtraPair
	}

	return total
}

// Delivery prices delivery to a "City, State": Lagos or elsewhere.
func (p PriceList) Delivery(city string) int64 {
	if IsLagos(city) {
		return p.LagosDelivery
	}

	return p.ElsewhereDelivery
}

func (p PriceList) Total(format string, pages int64, city string) int64 {
	return p.Book(format, pages) + p.Delivery(city)
}

func IsLagos(city string) bool {
	town, _, _ := strings.Cut(city, ",")
	return strings.EqualFold(strings.TrimSpace(town), "lagos")
}

// ManagePrices lets admins change the price list.
func ManagePrices() auth.Ability[User] {
	return func(_ context.Context, user *User) error {
		return auth.Allow(user.IsAdmin())
	}
}
