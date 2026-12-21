package feature_test

import (
	"testing"

	"go.laravel.com/laraveltest"

	"app/tests"
)

func TestTheLandingPageWaitsForTheStoreLinks(t *testing.T) {
	client := tests.New(t)

	client.Get("/").AssertOK().AssertInertia("Landing").
		AssertProp("stores.ios", "").
		AssertProp("stores.android", "").
		AssertSee("Keepsake · Printed photo books from your phone")
}

func TestTheLandingPageLinksTheStoresOnceTheyreSet(t *testing.T) {
	client := tests.New(t, laraveltest.Env(map[string]string{
		"STORE_IOS_URL":     "https://apps.apple.com/app/id0",
		"STORE_ANDROID_URL": "https://play.google.com/store/apps/details?id=com.keepsake.app",
	}))

	client.Get("/").AssertOK().
		AssertProp("stores.ios", "https://apps.apple.com/app/id0").
		AssertProp("stores.android", "https://play.google.com/store/apps/details?id=com.keepsake.app")
}
