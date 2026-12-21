package models

import (
	"context"

	"go.laravel.com/auth"
	"go.laravel.com/model"
)

// Users finds users for Laravel's auth. Only staff can sign in with a
// password (the admin); app users sign in with codes or Apple/Google.
type Users struct {
	auth.ModelUsers[User]
}

func (Users) FindForLogin(ctx context.Context, email string) (*User, error) {
	user, err := model.Query[User]().
		WhereIn("role", Roles).
		WhereNotNull("password").
		WhereEq("contact", email).
		First(ctx)

	return auth.Found(&user, err)
}

func (u Users) FindByEmail(ctx context.Context, email string) (*User, error) {
	return u.FindForLogin(ctx, email)
}
