// Package bookchapters groups a book's photos by date (openapi: listChapters).
package bookchapters

import (
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/support/apierrors"
	"app/support/bookmaker"
)

func Index(r *web.Request) *web.Response {
	_, pics, err := actions.BookPics(r, *models.CurrentUser(r), r.PathValue("id"))
	if err != nil {
		return apierrors.Fail(err)
	}
	out := []map[string]any{}
	for _, c := range bookmaker.Chapters(pics) {
		out = append(out, map[string]any{"title": c.Title, "photo_count": len(c.Photos)})
	}

	return web.JSON(map[string]any{"chapters": out})
}
