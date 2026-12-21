// Package staffonly keeps the admin to staff (models.UseAdmin). It runs
// behind auth.Authenticate, which sends guests to the sign-in page.
package staffonly

import (
	"go.laravel.com/auth"
	"go.laravel.com/web"

	"app/models"
)

type Middleware struct{}

func (Middleware) Handle(r *web.Request, next web.Next) *web.Response {
	if err := auth.Authorize(r, models.UseAdmin()); err != nil {
		return web.Fail(err)
	}

	return next(r)
}
