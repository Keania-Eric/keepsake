// Package currentdrafts serves the draft being made (openapi: currentDraft).
package currentdrafts

import (
	"errors"

	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

// Show returns the newest draft, or 204 when there is none (02's empty state).
func Show(r *web.Request) *web.Response {
	book, err := actions.CurrentDraft(r, *models.CurrentUser(r))
	if errors.Is(err, actions.ErrNotFound) {
		return web.NoContent()
	}
	if err != nil {
		return web.Fail(err)
	}
	out, err := actions.PresentBook(r, book)
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(out)
}
