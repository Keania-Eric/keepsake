package seeders

import (
	"context"

	"go.laravel.com/config"
	"go.laravel.com/hash"

	"app/actions"
	"app/models"
)

// Development staff login for the local admin (`laravel db:seed staff`).
// Real accounts are made with `laravel staff:add`.
const (
	devStaffEmail    = "dev-staff@keepsake.test"
	devStaffPassword = "local-admin-only-1"
)

func staff(ctx context.Context) error {
	// Never outside local development, even when `db:seed` runs everything.
	if config.From(ctx).App.Env != config.Local {
		return nil
	}
	hashed, err := hash.Make(ctx, devStaffPassword)
	if err != nil {
		return err
	}
	_, err = actions.JoinStaff(ctx, devStaffEmail, "Dev Staff", hashed, models.RoleAdmin)

	return err
}
