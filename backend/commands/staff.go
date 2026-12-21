package commands

import (
	"context"
	"strings"

	"go.laravel.com/console"
	"go.laravel.com/db"
	"go.laravel.com/hash"
	"go.laravel.com/model"

	"app/actions"
	"app/models"
)

// AddStaff makes an admin: the first account, or a way back in when no
// admin can sign in (console.md: asking for input). Admins invite the rest
// of the team from the admin.
type AddStaff struct{}

func (*AddStaff) Name() string        { return "staff:add" }
func (*AddStaff) Description() string { return "Create an admin account (or reset its password)" }

func (*AddStaff) Run(ctx context.Context, c *console.Console) error {
	name, err := c.Ask(ctx, "Their name?", console.Required())
	if err != nil {
		return err
	}
	email, err := c.Ask(ctx, "Their email address (they sign in with it)?", console.Required())
	if err != nil {
		return err
	}
	email = strings.ToLower(strings.TrimSpace(email))
	password, err := c.Secret(ctx, "Choose a password (at least 12 characters)", console.Required())
	if err != nil {
		return err
	}
	if len(password) < 12 {
		c.Error("The password needs at least 12 characters.")
		return nil
	}
	hashed, err := hash.Make(ctx, password)
	if err != nil {
		return err
	}
	existing, err := model.Query[models.User]().WhereEq("contact", email).First(ctx)
	if err == nil && !existing.IsStaff() {
		ok, err := c.Confirm(ctx, email+" is an app account. Make it an admin too?", false)
		if err != nil || !ok {
			return err
		}
	} else if err != nil && !db.IsNotFound(err) {
		return err
	}
	if _, err := actions.JoinStaff(ctx, email, name, hashed, models.RoleAdmin); err != nil {
		return err
	}

	c.Success(email + " can now sign in at /admin.")

	return nil
}
