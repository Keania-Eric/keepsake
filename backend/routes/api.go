package routes

import (
	laravel "go.laravel.com"
	"go.laravel.com/auth"
	"go.laravel.com/config"
	"go.laravel.com/middleware"
	"go.laravel.com/rate"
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
	"app/handlers/checkoutdetails"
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

	// Each code costs a text or an email: limit each network, and all of
	// them together, so no one can run up the bill (rate-limiting.md).
	route.Post("/auth/codes", signincodes.Store).Middleware(
		middleware.ThrottlePerHour(30).WithLimits(rate.PerDay(100)).WithBucket("signin-codes"),
		middleware.ThrottlePerHour(2000).WithBucket("signin-codes-all").Globally(),
	)
	route.Post("/auth/verify", tokens.Store).Middleware(middleware.ThrottlePerHour(60).WithBucket("signin-verify"))
	route.Post("/auth/social/{provider}", socialtokens.Store).Middleware(middleware.ThrottlePerHour(60).WithBucket("signin-social"))
	route.Get("/prices", prices.Show)
	route.Get("/support", support.Show)

	// Paystack's events; authenticated by their signature, not a token.
	route.Post("/webhooks/paystack", paystackwebhooks.Store)

	signedIn := route.Middleware(auth.Via(apitokens.User))
	signedIn.Get("/me", me.Show)
	signedIn.Patch("/me", me.Update)
	signedIn.Post("/auth/logout", tokens.Destroy)

	signedIn.Get("/books", books.Index)
	// Every book stores up to 60 full-size photos.
	newBooks := middleware.ThrottlePerDay(20).WithBucket("new-books")
	signedIn.Post("/books", books.Store).Middleware(newBooks)
	signedIn.Get("/books/current-draft", currentdrafts.Show)
	signedIn.Patch("/books/{id}", books.Update)
	signedIn.Delete("/books/{id}", books.Destroy)
	signedIn.Post("/books/{id}/copies", bookcopies.Store).Middleware(newBooks)
	signedIn.Get("/books/{id}/photos", bookphotos.Index)
	signedIn.Get("/books/{id}/chapters", bookchapters.Index)
	signedIn.Get("/books/{id}/name-ideas", booknameideas.Show)
	signedIn.Get("/books/{id}/print-check", bookprintchecks.Show)
	signedIn.Get("/books/{id}/spreads", bookspreads.Show)
	signedIn.Put("/books/{id}/spreads", bookspreads.Update)

	signedIn.Post("/photos/{id}/upload", photouploads.Store)
	signedIn.Post("/photos/{id}/uploaded", uploadedphotos.Store)

	// Each attempt opens a Paystack transaction.
	signedIn.Post("/orders", orders.Store).Middleware(middleware.ThrottlePerHour(20).WithBucket("orders"))
	signedIn.Get("/orders/active", activeorders.Show)
	signedIn.Post("/orders/{id}/confirmations", orderconfirmations.Store)
	signedIn.Put("/orders/{id}/delivery", orderdeliveries.Update)
	signedIn.Get("/checkout-details", checkoutdetails.Show)

	signedIn.Post("/support/reports", supportreports.Store).
		Middleware(middleware.ThrottlePerHour(10).WithBucket("support-reports"))
}

func version(*web.Request) *web.Response {
	return web.JSON(map[string]string{"laravel": laravel.Version})
}
