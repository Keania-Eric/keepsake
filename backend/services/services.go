package services

import (
	"context"

	laravel "go.laravel.com"
	"go.laravel.com/config"

	"app/support/paystack"
)

type Services struct {
	SignIn   SignIn
	Paystack paystack.Client
	// WebOrigins are the web app's origins (APP_WEB_ORIGINS), the only places
	// Paystack's checkout may return a buyer to.
	WebOrigins []string
	// Stores are the app's store pages for the landing page's badges; until
	// they're set the badges say the app is almost ready.
	Stores Stores
}

type Stores struct {
	IOS     string
	Android string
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
		Paystack: paystack.Client{
			SecretKey:     env.String("PAYSTACK_SECRET_KEY"),
			WebhookSecret: env.String("PAYSTACK_WEBHOOK_SECRET"),
		},
		WebOrigins: env.List("APP_WEB_ORIGINS"),
		Stores:     Stores{IOS: env.String("STORE_IOS_URL"), Android: env.String("STORE_ANDROID_URL")},
	}
}

func From(ctx context.Context) *Services {
	return laravel.ServicesOf[*Services](ctx)
}
