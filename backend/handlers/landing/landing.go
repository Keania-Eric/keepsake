// Package landing is the public home page: what Keepsake is and where to get
// the app (Figma "Landing Page", 111:203).
package landing

import (
	"go.laravel.com/head"
	"go.laravel.com/inertia"
	"go.laravel.com/web"

	"app/services"
)

func Show(r *web.Request) *web.Response {
	head.Merge(r, head.Head{
		Title:       "Keepsake · Printed photo books from your phone",
		Description: "Keepsake turns the best of your camera roll into a printed photo book, delivered to your door.",
	})
	stores := services.From(r).Stores

	return inertia.Render("Landing", inertia.Props{
		"stores": map[string]string{"ios": stores.IOS, "android": stores.Android},
	})
}
