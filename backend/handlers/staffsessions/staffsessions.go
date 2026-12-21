// Package staffsessions signs staff in and out of the admin
// (authentication.md: attempting a login, throttling, logging out).
package staffsessions

import (
	"go.laravel.com/auth"
	"go.laravel.com/inertia"
	"go.laravel.com/rate"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"
)

// Login names the email field contact, as auth.Session's Username does,
// so a failed sign-in's error lands on it.
type Login struct {
	Contact  string `json:"contact" transform:"lowercase"`
	Password string `json:"password"`
	Remember bool   `json:"remember"`
}

func (f *Login) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Contact, rule.Required, rule.Email),
		rule.Field(&f.Password, rule.Required),
	)
}

// Create shows the sign-in page.
func Create(r *web.Request) *web.Response {
	return inertia.Render("Admin/Login")
}

// Store signs a staff member in: five tries a minute per email and IP.
func Store(r *web.Request) *web.Response {
	form, err := r.Validate[Login]()
	if err != nil {
		return web.Fail(err)
	}
	if err := auth.AttemptThrottled(r, form.Contact, form.Password, form.Remember, rate.PerMinute(5)); err != nil {
		return web.Fail(err)
	}

	return auth.RedirectIntendedRoute("dashboard")
}

// Destroy signs out; the back button can't show admin pages afterwards.
func Destroy(r *web.Request) *web.Response {
	if err := auth.Logout(r); err != nil {
		return web.Fail(err)
	}
	inertia.ClearHistory(r)

	return web.RedirectRoute("login")
}
