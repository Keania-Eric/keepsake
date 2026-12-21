package tokens

import (
	"net/http"

	"go.laravel.com/model"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

type CodeSignIn struct {
	To         string `json:"to"`
	Code       string `json:"code"`
	DeviceName string `json:"device_name"`
}

func (f *CodeSignIn) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.To, rule.Required, rule.Min(3), rule.Max(254)),
		rule.Field(&f.Code, rule.Required, rule.Regex(`^\d{6}$`)),
		rule.Field(&f.DeviceName, rule.Required, rule.Max(100)),
	)
}

// Store checks a sign-in code and returns a new token (openapi: verifyCode)...
func Store(r *web.Request) *web.Response {
	form, err := r.Validate[CodeSignIn]()
	if err != nil {
		return web.Fail(err)
	}

	contact, ok := actions.ParseContact(form.To)
	if !ok {
		return web.Invalid("to", "Enter a phone number with its country code, or an email address.")
	}

	result, err := actions.CheckCode(r, contact, form.Code)
	if err != nil {
		return web.Fail(err)
	}
	switch result {
	case actions.CodeWrong:
		return web.Invalid("code", "That code didn't match.")
	case actions.CodeExpired:
		return web.Invalid("code", "That code has expired. Send a new one.")
	case actions.CodeLocked:
		return web.Abortf(http.StatusTooManyRequests, "Too many wrong codes. Send a new one.")
	}

	user, err := actions.UserForContact(r, contact)
	if err != nil {
		return web.Fail(err)
	}

	session, err := actions.SignIn(r, user, form.DeviceName)
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(session)
}

// Destroy revokes the token that signed this request (openapi: signOut)...
func Destroy(r *web.Request) *web.Response {
	_, err := model.Query[models.APIToken]().WhereEq("token_hash", actions.TokenHash(r.BearerToken())).Delete(r)
	if err != nil {
		return web.Fail(err)
	}

	return web.NoContent()
}
