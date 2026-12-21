package routes

import (
	laravel "go.laravel.com"
	"go.laravel.com/auth"
	"go.laravel.com/config"
	"go.laravel.com/middleware"
	"go.laravel.com/routing"
	"go.laravel.com/web"

	"app/handlers/activeorders"
	"app/handlers/apitokens"
	"app/handlers/bookchapters"
	"app/handlers/bookcopies"
	"app/handlers/booknameideas"
	"app/handlers/bookphotos"
	"app/handlers/bookprintchecks"
	"app/handlers/books"
	"app/handlers/bookspreads"
	"app/handlers/currentdrafts"
	"app/handlers/me"
	"app/handlers/orderconfirmations"
	"app/handlers/orderdeliveries"
	"app/handlers/orders"
	"app/handlers/paystackwebhooks"
	"app/handlers/photouploads"
	"app/handlers/prices"
	"app/handlers/signincodes"
	"app/handlers/socialtokens"
	"app/handlers/support"
	"app/handlers/supportreports"
	"app/handlers/tokens"
	"app/handlers/uploadedphotos"
)

// API serves the mobile app; openapi/openapi.yaml at the repo root is its contract...
func API(route *routing.Router, cfg *config.Config) {
	route.Get("/version", version)

	route.Post("/auth/codes", signincodes.Store)
	route.Post("/auth/verify", tokens.Store)
	route.Post("/auth/social/{provider}", socialtokens.Store)
	route.Get("/prices", prices.Show)
	route.Get("/support", support.Show)

	// Paystack's events; authenticated by their signature, not a token.
	route.Post("/webhooks/paystack", paystackwebhooks.Store)

	signedIn := route.Middleware(auth.Via(apitokens.User))
	signedIn.Get("/me", me.Show)
	signedIn.Patch("/me", me.Update)
	signedIn.Post("/auth/logout", tokens.Destroy)

	signedIn.Get("/books", books.Index)
	signedIn.Post("/books", books.Store)
	signedIn.Get("/books/current-draft", currentdrafts.Show)
	signedIn.Patch("/books/{id}", books.Update)
	signedIn.Delete("/books/{id}", books.Destroy)
	signedIn.Post("/books/{id}/copies", bookcopies.Store)
	signedIn.Get("/books/{id}/photos", bookphotos.Index)
	signedIn.Get("/books/{id}/chapters", bookchapters.Index)
	signedIn.Get("/books/{id}/name-ideas", booknameideas.Show)
	signedIn.Get("/books/{id}/print-check", bookprintchecks.Show)
	signedIn.Get("/books/{id}/spreads", bookspreads.Show)
	signedIn.Put("/books/{id}/spreads", bookspreads.Update)

	signedIn.Post("/photos/{id}/upload", photouploads.Store)
	signedIn.Post("/photos/{id}/uploaded", uploadedphotos.Store)

	signedIn.Post("/orders", orders.Store)
	signedIn.Get("/orders/active", activeorders.Show)
	signedIn.Post("/orders/{id}/confirmations", orderconfirmations.Store)
	signedIn.Put("/orders/{id}/delivery", orderdeliveries.Update)

	signedIn.Post("/support/reports", supportreports.Store).
		Middleware(middleware.ThrottlePerHour(10).WithBucket("support-reports"))
}

func version(*web.Request) *web.Response {
	return web.JSON(map[string]string{"laravel": laravel.Version})
}
