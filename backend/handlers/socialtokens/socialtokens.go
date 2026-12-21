package socialtokens

import (
	"errors"
	"net/http"

	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
	"app/services"
	"app/support/idtokens"
)

type SocialSignIn struct {
	IDToken    string `json:"id_token"`
	Nonce      string `json:"nonce"`
	Name       string `json:"name"`
	DeviceName string `json:"device_name"`
}

func (f *SocialSignIn) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.IDToken, rule.Required, rule.Max(8192)),
		rule.Field(&f.Nonce, rule.Max(255)),
		rule.Field(&f.Name, rule.Max(100)),
		rule.Field(&f.DeviceName, rule.Required, rule.Max(100)),
	)
}

// Store signs in with an Apple or Google ID token (openapi: connectProvider)...
func Store(r *web.Request) *web.Response {
	provider, ok := providerFor(r)
	if !ok {
		return web.Abort(http.StatusNotFound)
	}

	form, err := r.Validate[SocialSignIn]()
	if err != nil {
		return web.Fail(err)
	}

	claims, err := idtokens.Verify(r, provider, form.IDToken, form.Nonce)
	if errors.Is(err, idtokens.ErrInvalid) {
		return web.Abortf(http.StatusUnauthorized, "We couldn't confirm that sign-in.")
	}
	if err != nil {
		return web.Fail(err)
	}

	user, err := actions.UserForSocial(r, models.Provider(provider.Name), claims, form.Name)
	if errors.Is(err, idtokens.ErrInvalid) {
		return web.Abortf(http.StatusUnauthorized, "We couldn't confirm that sign-in.")
	}
	if err != nil {
		return web.Fail(err)
	}

	session, err := actions.SignIn(r, user, form.DeviceName)
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(session)
}

func providerFor(r *web.Request) (idtokens.Provider, bool) {
	ids := services.From(r).SignIn
	switch models.Provider(r.PathValue("provider")) {
	case models.ProviderApple:
		return idtokens.Apple(ids.AppleClientIDs), true
	case models.ProviderGoogle:
		return idtokens.Google(ids.GoogleClientIDs), true
	}

	return idtokens.Provider{}, false
}
