package migrations

import (
	"context"

	"go.laravel.com/schema"
)

// Orders from 13's Pay. An order waits for its Paystack payment, then moves
// through production (stage) until delivered.
func createOrdersTable(ctx context.Context) error {
	return schema.Create(ctx, "orders", func(table *schema.Blueprint) {
		table.UUID("id").Primary()
		table.ForeignUUID("user_id").Constrained().CascadeOnDelete()
		table.ForeignUUID("book_id").Constrained().CascadeOnDelete()
		table.String("status").Length(20).Default("awaiting_payment").Index()
		table.String("method").Length(15)
		table.String("email")
		table.JSONB("delivery")
		table.Integer("total")
		table.String("reference").Unique()
		table.String("access_code").Nullable()
		table.Text("authorization_url").Nullable()
		table.Integer("edition").Nullable()
		table.String("stage").Length(10).Nullable()
		table.Date("arrival").Nullable()
		table.Timestamp("paid_at").Nullable()
		table.Timestamps()
	})
}
