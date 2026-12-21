package models

import (
	"context"
	"time"
	"uuid"

	"go.laravel.com/auth"
)

type ContactType string

const (
	ContactPhone ContactType = "phone"
	ContactEmail ContactType = "email"
)

// User is an app user. They sign in without a password, so AuthPassword is empty...
type User struct {
	ID            uuid.UUID   `json:"id"`
	Name          *string     `json:"name"`
	Contact       string      `json:"contact"`
	ContactType   ContactType `json:"contact_type"`
	RememberToken *string     `json:"-"`
	CreatedAt     time.Time   `json:"-"`
	UpdatedAt     time.Time   `json:"-"`
}

var _ auth.Authenticatable = User{}

func (u User) AuthIdentifier() string {
	return u.ID.String()
}

func (u User) AuthPassword() string {
	return ""
}

func (u User) AuthRememberToken() string {
	if u.RememberToken == nil {
		return ""
	}

	return *u.RememberToken
}

func CurrentUser(ctx context.Context) *User {
	return auth.User[User](ctx)
}
