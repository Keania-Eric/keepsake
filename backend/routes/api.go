package routes

import (
	laravel "go.laravel.com"
	"go.laravel.com/auth"
	"go.laravel.com/config"
	"go.laravel.com/routing"
	"go.laravel.com/web"

	"app/handlers/apitokens"
	"app/handlers/me"
	"app/handlers/signincodes"
	"app/handlers/socialtokens"
	"app/handlers/tokens"
)

// API serves the mobile app; openapi/openapi.yaml at the repo root is its contract...
func API(route *routing.Router, cfg *config.Config) {
	route.Get("/version", version)

	route.Post("/auth/codes", signincodes.Store)
	route.Post("/auth/verify", tokens.Store)
	route.Post("/auth/social/{provider}", socialtokens.Store)

	signedIn := route.Middleware(auth.Via(apitokens.User))
	signedIn.Get("/me", me.Show)
	signedIn.Post("/auth/logout", tokens.Destroy)
}

func version(*web.Request) *web.Response {
	return web.JSON(map[string]string{"laravel": laravel.Version})
}
