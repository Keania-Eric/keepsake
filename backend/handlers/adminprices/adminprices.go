// Package adminprices is where admins change the price list. Each save is a
// new version; orders are priced from the newest, and the app reads it.
package adminprices

import (
	"time"

	"go.laravel.com/auth"
	"go.laravel.com/date"
	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/numeric"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"
	"uuid"

	"app/actions"
	"app/handlers/prices"
	"app/models"
)

// Version is one saved price list in the history.
type Version struct {
	prices.JSON
	SavedAt time.Time `json:"savedAt"`
	By      string    `json:"by"`
}

// Index shows the prices in force and the last versions, newest first.
func Index(r *web.Request) *web.Response {
	if err := auth.Authorize(r, models.ManagePrices()); err != nil {
		return web.Fail(err)
	}
	list, err := model.Query[models.PriceList]().OrderByDesc("created_at").OrderByDesc("id").Limit(20).Get(r)
	if err != nil {
		return web.Fail(err)
	}
	var ids []uuid.UUID
	for _, v := range list {
		if v.UserID != nil {
			ids = append(ids, *v.UserID)
		}
	}
	names := map[uuid.UUID]string{}
	if len(ids) > 0 {
		users, err := model.Query[models.User]().WhereIn("id", ids).Get(r)
		if err != nil {
			return web.Fail(err)
		}
		for _, u := range users {
			names[u.ID] = u.DisplayName()
		}
	}
	versions := make([]Version, len(list))
	for i, v := range list {
		by := "Keepsake (launch prices)"
		if v.UserID != nil {
			by = names[*v.UserID]
			if by == "" {
				by = "Someone no longer on the team"
			}
		}
		versions[i] = Version{JSON: prices.Present(v), SavedAt: v.CreatedAt, By: by}
	}

	return inertia.Render("Admin/Prices/Index", inertia.Props{"versions": versions})
}

type Form struct {
	Softcover         int64           `json:"softcover"`
	Hardcover         int64           `json:"hardcover"`
	ExtraPair         int64           `json:"extra_pair"`
	LagosDelivery     int64           `json:"lagos_delivery"`
	LagosTime         string          `json:"lagos_time"`
	ElsewhereDelivery int64           `json:"elsewhere_delivery"`
	ElsewhereTime     string          `json:"elsewhere_time"`
	NairaPerUsd       numeric.Decimal `json:"naira_per_usd"`
}

func (f *Form) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Softcover, rule.Required, rule.Min(1000), rule.Max(10_000_000)),
		rule.Field(&f.Hardcover, rule.Required, rule.Min(1000), rule.Max(10_000_000)),
		rule.Field(&f.ExtraPair, rule.Required, rule.Min(0), rule.Max(1_000_000)),
		rule.Field(&f.LagosDelivery, rule.Required, rule.Min(0), rule.Max(1_000_000)),
		rule.Field(&f.LagosTime, rule.Required, rule.Max(40)),
		rule.Field(&f.ElsewhereDelivery, rule.Required, rule.Min(0), rule.Max(1_000_000)),
		rule.Field(&f.ElsewhereTime, rule.Required, rule.Max(40)),
		rule.Field(&f.NairaPerUsd, rule.Required, rule.MultipleOf(0.01), rule.Min(1), rule.Max(100_000)),
	)
}

// Store saves a new version of the prices. Orders placed from now on, and
// checkouts that reload the prices, use it.
func Store(r *web.Request) *web.Response {
	if err := auth.Authorize(r, models.ManagePrices()); err != nil {
		return web.Fail(err)
	}
	form, err := r.Validate[Form]()
	if err != nil {
		return web.Fail(err)
	}
	current, err := actions.CurrentPrices(r)
	if err != nil {
		return web.Fail(err)
	}
	next := models.PriceList{
		Softcover: form.Softcover, Hardcover: form.Hardcover, ExtraPair: form.ExtraPair,
		LagosDelivery: form.LagosDelivery, LagosTime: form.LagosTime,
		ElsewhereDelivery: form.ElsewhereDelivery, ElsewhereTime: form.ElsewhereTime,
		NairaPerUsd: form.NairaPerUsd,
	}
	if same(current, next) {
		inertia.Flash(r, "toast", "Nothing changed.")
		return web.Back()
	}
	admin := models.CurrentUser(r).ID
	next.ID, next.UserID, next.CreatedAt = uuid.NewV7(), &admin, date.Now(r)
	if err := model.Create(r, &next); err != nil {
		return web.Fail(err)
	}
	inertia.Flash(r, "toast", "New prices saved. The app shows them from now on.")

	return web.Back()
}

func same(a, b models.PriceList) bool {
	return a.Softcover == b.Softcover && a.Hardcover == b.Hardcover && a.ExtraPair == b.ExtraPair &&
		a.LagosDelivery == b.LagosDelivery && a.LagosTime == b.LagosTime &&
		a.ElsewhereDelivery == b.ElsewhereDelivery && a.ElsewhereTime == b.ElsewhereTime &&
		a.NairaPerUsd.Equal(b.NairaPerUsd)
}
