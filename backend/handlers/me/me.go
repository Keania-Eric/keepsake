package me

import (
	"go.laravel.com/db"
	"go.laravel.com/model"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

// Show returns the signed-in account (openapi: currentUser)...
func Show(r *web.Request) *web.Response {
	account, err := actions.AccountOf(r, *r.User[models.User]())
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(account)
}

// Profile is the body of PATCH /me. TrimStrings and ConvertEmptyStrings
// (middleware.md) make a blank name missing, so Required rejects it.
type Profile struct {
	Name string `json:"name"`
}

func (f *Profile) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Name, rule.Required, rule.Max(100)),
	)
}

// Update names the signed-in account (openapi: updateName).
func Update(r *web.Request) *web.Response {
	form, err := r.Validate[Profile]()
	if err != nil {
		return web.Fail(err)
	}
	user := models.CurrentUser(r)
	if err := model.Update(r, user, db.Values{"name": form.Name}); err != nil {
		return web.Fail(err)
	}
	// model.Update reloads the saved fields onto user (models.md).
	account, err := actions.AccountOf(r, *user)
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(account)
}
