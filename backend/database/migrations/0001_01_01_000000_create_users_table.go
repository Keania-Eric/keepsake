package migrations

import (
	"context"

	"go.laravel.com/schema"
)

// App users sign in without a password: by phone or email code, or Apple/Google...
func createUsersTable(ctx context.Context) error {
	return schema.Create(ctx, "users", func(table *schema.Blueprint) {
		table.UUID("id").Primary()
		table.String("name").Nullable()
		table.String("contact").Unique()
		table.String("contact_type")
		table.RememberToken()
		table.Timestamps()
	})
}
