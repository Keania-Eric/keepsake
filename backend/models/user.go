package models

import (
	"context"
	"slices"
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
	ID          uuid.UUID   `json:"id"`
	Name        *string     `json:"name"`
	Contact     string      `json:"contact"`
	ContactType ContactType `json:"contact_type"`
	// Password and Role are set for staff only (admin sign-in).
	Password      *string   `json:"-"`
	Role          *Role     `json:"-"`
	RememberToken *string   `json:"-"`
	CreatedAt     time.Time `json:"-"`
	UpdatedAt     time.Time `json:"-"`
}

var _ auth.Authenticatable = User{}

func (u User) AuthIdentifier() string {
	return u.ID.String()
}

func (u User) AuthPassword() string {
	if u.Password == nil {
		return ""
	}

	return *u.Password
}

// Role is what a staff member may do in the admin. Admins also manage the
// team (and, later, prices and settings); staff run orders and support.
type Role string

const (
	RoleAdmin Role = "admin"
	RoleStaff Role = "staff"
)

// Roles, as the admin offers them.
var Roles = []Role{RoleAdmin, RoleStaff}

// IsStaff is true for anyone on the team, admins included.
func (u User) IsStaff() bool {
	return u.Role != nil && slices.Contains(Roles, *u.Role)
}

func (u User) IsAdmin() bool {
	return u.Role != nil && *u.Role == RoleAdmin
}

// DisplayName is the name, or the contact when there is none.
func (u User) DisplayName() string {
	if u.Name != nil && *u.Name != "" {
		return *u.Name
	}

	return u.Contact
}

// UseAdmin lets the team into the admin.
func UseAdmin() auth.Ability[User] {
	return func(_ context.Context, user *User) error {
		return auth.Allow(user.IsStaff())
	}
}

// ManageStaff lets admins invite people, change roles and remove access.
func ManageStaff() auth.Ability[User] {
	return func(_ context.Context, user *User) error {
		return auth.Allow(user.IsAdmin())
	}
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
