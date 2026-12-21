package migrations

import (
	"context"

	"go.laravel.com/db"
	"go.laravel.com/schema"
	"uuid"
)

// price_lists keeps every version staff save in the admin; the newest is in
// force. The first version is the prices the app and server shipped with.
func createPriceLists(ctx context.Context) error {
	err := schema.Create(ctx, "price_lists", func(table *schema.Blueprint) {
		table.UUID("id").Primary()
		table.Integer("softcover")
		table.Integer("hardcover")
		table.Integer("extra_pair")
		table.Integer("lagos_delivery")
		table.String("lagos_time").Length(40)
		table.Integer("elsewhere_delivery")
		table.String("elsewhere_time").Length(40)
		table.Decimal("naira_per_usd", 10, 2)
		table.ForeignUUID("user_id").Nullable().Constrained().NullOnDelete()
		table.Timestamp("created_at").Index()
	})
	if err != nil {
		return err
	}
	_, err = db.Exec(ctx, `insert into price_lists
		(id, softcover, hardcover, extra_pair, lagos_delivery, lagos_time, elsewhere_delivery, elsewhere_time, naira_per_usd, created_at)
		values (?, 28500, 45000, 1500, 3500, '2–3 days', 5000, '3–5 days', 1544.59, now())`, uuid.NewV7())

	return err
}
