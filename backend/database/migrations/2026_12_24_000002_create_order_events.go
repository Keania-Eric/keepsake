package migrations

import (
	"context"

	"go.laravel.com/schema"
)

// order_events is an order's history in the admin: each stage move or new
// arrival date, when, and by which staff member.
func createOrderEvents(ctx context.Context) error {
	return schema.Create(ctx, "order_events", func(table *schema.Blueprint) {
		table.UUID("id").Primary()
		table.ForeignUUID("order_id").Constrained().CascadeOnDelete()
		table.ForeignUUID("user_id").Nullable().Constrained().NullOnDelete()
		table.String("kind").Length(10)
		table.String("value").Length(20)
		table.Timestamp("created_at")
		table.Index("order_id", "created_at")
	})
}
