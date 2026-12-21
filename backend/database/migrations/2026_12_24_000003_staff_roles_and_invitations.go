package migrations

import (
	"context"

	"go.laravel.com/db"
	"go.laravel.com/schema"
)

// Staff get one of two roles: admin (everything, including the team) or
// staff. Accounts made so far came from `laravel staff:add`, the owner's
// command, so they become admins.
func staffRolesAndInvitations(ctx context.Context) error {
	if _, err := db.Exec(ctx, "update users set role = 'admin' where role = 'staff'"); err != nil {
		return err
	}

	return schema.Create(ctx, "staff_invitations", func(table *schema.Blueprint) {
		table.UUID("id").Primary()
		table.String("email").Index()
		table.String("role").Length(10)
		table.String("token").Length(64).Unique() // sha256 of the link's secret
		table.ForeignUUID("invited_by").Nullable().References("users").NullOnDelete()
		table.Timestamp("expires_at")
		table.Timestamp("accepted_at").Nullable()
		table.Timestamps()
	})
}
