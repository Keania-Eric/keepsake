package migrations

import (
	"context"

	"go.laravel.com/db"
	"go.laravel.com/schema"
)

// support_contacts is one row: how customers reach Keepsake from the Help
// sheet (15b). Numbers start empty, which hides their rows in the app,
// until an admin sets them. support_reports is the inbox for "Report a
// problem", with staff notes and status changes in support_notes.
func createSupport(ctx context.Context) error {
	err := schema.Create(ctx, "support_contacts", func(table *schema.Blueprint) {
		table.Integer("id").Primary()
		table.String("whatsapp").Length(30).Default("")
		table.String("phone").Length(30).Default("")
		table.String("hours").Length(60)
		table.String("reply_time").Length(60)
		table.ForeignUUID("user_id").Nullable().Constrained().NullOnDelete()
		table.Timestamp("updated_at")
	})
	if err != nil {
		return err
	}
	if _, err := db.Exec(ctx, `insert into support_contacts (id, hours, reply_time, updated_at)
		values (1, '8am–8pm, every day', 'Usually replies in 5 minutes', now())`); err != nil {
		return err
	}
	err = schema.Create(ctx, "support_reports", func(table *schema.Blueprint) {
		table.UUID("id").Primary()
		table.ForeignUUID("user_id").Constrained().CascadeOnDelete()
		table.ForeignUUID("order_id").Nullable().Constrained().NullOnDelete()
		table.String("reason").Length(20)
		table.Text("message")
		table.String("status").Length(20).Default("open").Index()
		table.Timestamps()
	})
	if err != nil {
		return err
	}

	return schema.Create(ctx, "support_notes", func(table *schema.Blueprint) {
		table.UUID("id").Primary()
		table.ForeignUUID("support_report_id").Constrained().CascadeOnDelete()
		table.ForeignUUID("user_id").Nullable().Constrained().NullOnDelete()
		table.String("kind").Length(20)
		table.Text("body")
		table.Timestamp("created_at")
	})
}
