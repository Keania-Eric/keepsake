package tests

import (
	"testing"

	"go.laravel.com/laraveltest"

	"app/bootstrap"
)

func New(t testing.TB, with ...laraveltest.Option) *laraveltest.Client {
	with = append([]laraveltest.Option{
		laraveltest.Env(map[string]string{
			"APP_ENV":              "testing",
			"APP_DEBUG":            "true",
			"BCRYPT_ROUNDS":        "4",
			"BROADCAST_CONNECTION": "discard",
			"CACHE_STORE":          "memory",
			"FEATURE_STORE":        "memory",
			"INERTIA_SSR":          "false",
			"MAIL_MAILER":          "log",
			"OTEL_SDK_DISABLED":    "true",
			// Never the developer's real keys from .env: tests that pay set
			// fake ones (tests/feature paystackEnv) and fake Paystack's API.
			"PAYSTACK_SECRET_KEY":     "",
			"PAYSTACK_WEBHOOK_SECRET": "",
			"APP_WEB_ORIGINS":         "",
			"STORE_IOS_URL":           "",
			"STORE_ANDROID_URL":       "",
			"QUEUE_CONNECTION":        "sync",
			"SEARCH_ENGINE":           "database",
			"SESSION_DRIVER":          "memory",
			"SMS_SENDER":              "log",
			"WORKFLOW_STORE":          "memory",
		}),
		laraveltest.RefreshDatabase,
	}, with...)

	return laraveltest.New(t, bootstrap.Options(), with...)
}
