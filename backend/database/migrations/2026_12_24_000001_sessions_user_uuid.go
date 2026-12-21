package migrations

import (
	"context"

	"go.laravel.com/schema"
)

// Users have UUID ids, so a session's user_id is a UUID (session.md: "If
// your users use UUIDs as primary keys"). No session held a signed-in user
// before staff sign-in existed, so nothing is carried over.
func sessionsUserUUID(ctx context.Context) error {
	return schema.Alter(ctx, "sessions", func(table *schema.Blueprint) {
		table.UUID("user_id").Nullable().Change().Using("null::uuid")
	})
}
