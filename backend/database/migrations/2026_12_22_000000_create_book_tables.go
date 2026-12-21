package migrations

import (
	"context"

	"go.laravel.com/schema"
)

// Photos picked on 03. Metadata arrives with the draft; bytes upload later.
func createPhotosTable(ctx context.Context) error {
	return schema.Create(ctx, "photos", func(table *schema.Blueprint) {
		table.UUID("id").Primary()
		table.ForeignUUID("user_id").Constrained().CascadeOnDelete()
		table.String("client_ref")
		table.Timestamp("taken_at").Nullable()
		table.String("taken_offset").Length(6).Nullable()
		table.Integer("width")
		table.Integer("height")
		table.Double("lat").Nullable()
		table.Double("lng").Nullable()
		table.String("status").Length(10).Default("pending")
		table.String("path").Nullable()
		table.String("content_type").Length(20).Nullable()
		table.BigInteger("bytes").Nullable()
		table.Timestamps()
	})
}

func createBooksTable(ctx context.Context) error {
	return schema.Create(ctx, "books", func(table *schema.Blueprint) {
		table.UUID("id").Primary()
		table.ForeignUUID("user_id").Constrained().CascadeOnDelete()
		table.String("status").Length(10).Default("draft").Index()
		table.String("title").Length(60)
		table.String("subtitle").Length(60).Nullable()
		table.String("spine_text").Length(40).Nullable()
		table.String("format").Length(10).Default("hardcover")
		table.JSONB("cover")
		table.UUID("cover_photo_id").Nullable()
		table.Integer("page_count")
		table.Integer("print_score").Default(0)
		table.Integer("edition").Nullable()
		table.Integer("revision").Default(1)
		table.JSONB("spreads")
		table.Timestamp("edited_at")
		table.Timestamps()
	})
}

// The photos in each book, in selection order. A copy shares its original's photos.
func createBookPhotosTable(ctx context.Context) error {
	return schema.Create(ctx, "book_photos", func(table *schema.Blueprint) {
		table.ID()
		table.ForeignUUID("book_id").Constrained().CascadeOnDelete()
		table.ForeignUUID("photo_id").Constrained().CascadeOnDelete()
		table.Integer("position")
		table.Unique("book_id", "photo_id")
	})
}
