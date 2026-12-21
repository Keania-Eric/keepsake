package migrations

import (
	"context"

	"go.laravel.com/schema"
)

func createSignInCodesTable(ctx context.Context) error {
	return schema.Create(ctx, "sign_in_codes", func(table *schema.Blueprint) {
		table.ID()
		table.String("contact").Index()
		table.String("code_hash")
		table.Integer("attempts").Default(0)
		table.Timestamp("expires_at")
		table.Timestamps()
	})
}

func createAPITokensTable(ctx context.Context) error {
	return schema.Create(ctx, "api_tokens", func(table *schema.Blueprint) {
		table.ID()
		table.ForeignUUID("user_id").Constrained().CascadeOnDelete()
		table.String("name").Length(100)
		table.String("token_hash").Length(64).Unique()
		table.Timestamp("last_used_at").Nullable()
		table.Timestamps()
	})
}

func createSocialAccountsTable(ctx context.Context) error {
	return schema.Create(ctx, "social_accounts", func(table *schema.Blueprint) {
		table.ID()
		table.ForeignUUID("user_id").Constrained().CascadeOnDelete()
		table.String("provider")
		table.String("subject")
		table.Unique("provider", "subject")
		table.Timestamps()
	})
}
