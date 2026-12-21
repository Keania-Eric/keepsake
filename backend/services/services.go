package services

import (
	"context"

	laravel "go.laravel.com"
	"go.laravel.com/config"
)

type Services struct {
	SignIn SignIn
}

// SignIn holds the app's client IDs, the audiences an Apple or Google ID token must name...
type SignIn struct {
	AppleClientIDs  []string
	GoogleClientIDs []string
}

func New(env *config.Env, app *laravel.App) Services {
	return Services{
		SignIn: SignIn{
			AppleClientIDs:  env.List("APPLE_CLIENT_IDS"),
			GoogleClientIDs: env.List("GOOGLE_CLIENT_IDS"),
		},
	}
}

func From(ctx context.Context) *Services {
	return laravel.ServicesOf[*Services](ctx)
}
