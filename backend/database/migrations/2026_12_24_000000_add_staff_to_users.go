package migrations

import (
	"context"

	"go.laravel.com/schema"
)

// Staff are users with a role and a password: they sign in to the admin on
// the web. App users keep signing in without a password.
func addStaffToUsers(ctx context.Context) error {
	return schema.Alter(ctx, "users", func(table *schema.Blueprint) {
		table.String("password").Nullable()
		table.String("role").Nullable()
	})
}
