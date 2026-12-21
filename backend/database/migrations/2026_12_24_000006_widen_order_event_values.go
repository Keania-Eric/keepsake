package migrations

import (
	"context"

	"go.laravel.com/schema"
)

// An address change (15b) logs the whole new address, which is longer than
// the stage names and dates order_events held before.
func widenOrderEventValues(ctx context.Context) error {
	return schema.Alter(ctx, "order_events", func(table *schema.Blueprint) {
		table.String("value").Length(400).Change()
	})
}
