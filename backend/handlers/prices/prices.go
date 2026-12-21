// Package prices is the public price list the app reads (openapi: getPrices).
package prices

import (
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

// JSON is openapi PriceList.
type JSON struct {
	Softcover         int64   `json:"softcover"`
	Hardcover         int64   `json:"hardcover"`
	IncludedPages     int64   `json:"included_pages"`
	ExtraPair         int64   `json:"extra_pair"`
	LagosDelivery     int64   `json:"lagos_delivery"`
	LagosTime         string  `json:"lagos_time"`
	ElsewhereDelivery int64   `json:"elsewhere_delivery"`
	ElsewhereTime     string  `json:"elsewhere_time"`
	NairaPerUsd       float64 `json:"naira_per_usd"`
}

func Present(p models.PriceList) JSON {
	return JSON{
		Softcover: p.Softcover, Hardcover: p.Hardcover, IncludedPages: models.IncludedPages,
		ExtraPair: p.ExtraPair, LagosDelivery: p.LagosDelivery, LagosTime: p.LagosTime,
		ElsewhereDelivery: p.ElsewhereDelivery, ElsewhereTime: p.ElsewhereTime,
		NairaPerUsd: p.NairaPerUsd.Float64(),
	}
}

// Show is the price list in force.
func Show(r *web.Request) *web.Response {
	list, err := actions.CurrentPrices(r)
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(Present(list))
}
