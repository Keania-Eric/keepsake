package migrations

import (
	"context"
	"uuid"

	"go.laravel.com/db"
	"go.laravel.com/schema"
)

// Every customer's first book is "No. 001", so the bindery tells jobs apart
// by a number that counts across all orders, given at payment. Orders paid
// before it get theirs in payment order.
func addJobNumbers(ctx context.Context) error {
	if err := schema.Alter(ctx, "orders", func(table *schema.Blueprint) {
		table.BigInteger("job").Nullable().Unique()
	}); err != nil {
		return err
	}
	type paid struct{ ID uuid.UUID }
	rows, err := db.Select[paid](ctx, "select id from orders where paid_at is not null order by paid_at, id")
	if err != nil {
		return err
	}
	for i, r := range rows {
		if _, err := db.Exec(ctx, "update orders set job = ? where id = ?", i+1, r.ID); err != nil {
			return err
		}
	}

	return nil
}
