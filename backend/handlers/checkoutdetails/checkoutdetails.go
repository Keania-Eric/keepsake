// Package checkoutdetails prefills checkout on a new device (openapi:
// checkoutDetails).
package checkoutdetails

import (
	"go.laravel.com/db"
	"go.laravel.com/model"
	"go.laravel.com/web"

	"app/models"
)

type detailsJSON struct {
	Me    *models.Delivery `json:"me"`
	Gift  *models.Delivery `json:"gift"`
	Email *string          `json:"email"`
}

// Show returns the buyer's newest paid delivery of each kind and the newest
// receipt email. A gift's note was for that gift, so it's left out.
func Show(r *web.Request) *web.Response {
	user := models.CurrentUser(r)
	paid := func() *model.Builder[models.Order] {
		return model.Query[models.Order]().
			WhereEq("user_id", user.ID).WhereEq("status", models.OrderPaid).
			OrderByDesc("paid_at").OrderByDesc("edition")
	}

	var details detailsJSON
	newest, err := paid().First(r)
	if db.IsNotFound(err) {
		return web.JSON(details)
	}
	if err != nil {
		return web.Fail(err)
	}
	details.Email = &newest.Email

	for _, kind := range []string{"me", "gift"} {
		order, err := paid().WhereEq("delivery->for", kind).First(r)
		if db.IsNotFound(err) {
			continue
		}
		if err != nil {
			return web.Fail(err)
		}
		d := order.Delivery.V
		if kind == "gift" {
			d.Note = ""
			details.Gift = &d
		} else {
			details.Me = &d
		}
	}

	return web.JSON(details)
}
