package signincodes

import (
	"errors"
	"fmt"
	"math"
	"net/http"

	"go.laravel.com/rate"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

type NewCode struct {
	To string `json:"to"`
}

func (f *NewCode) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.To, rule.Required, rule.Min(3), rule.Max(254)),
	)
}

type sent struct {
	Channel     string `json:"channel"`
	ResendAfter int    `json:"resend_after"`
	ExpiresIn   int    `json:"expires_in"`
}

// Store texts or emails a sign-in code (openapi: sendCode)...
func Store(r *web.Request) *web.Response {
	form, err := r.Validate[NewCode]()
	if err != nil {
		return web.Fail(err)
	}

	contact, ok := actions.ParseContact(form.To)
	if !ok {
		return web.Invalid("to", "Enter a phone number with its country code, or an email address.")
	}

	wait, err := actions.ResendWait(r, contact)
	if err != nil {
		return web.Fail(err)
	}
	if wait > 0 {
		seconds := int(math.Ceil(wait.Seconds()))

		return web.Abortf(http.StatusTooManyRequests, "Too many attempts. Try again in %d seconds.", seconds).
			WithHeader("Retry-After", fmt.Sprint(seconds))
	}

	// A new code also resets the 5 guesses, so cap codes per contact: at
	// most 50 guesses a day at any one account.
	if _, err := rate.Attempt(r, "signin-code:"+contact.Value, rate.PerHour(5), rate.PerDay(10)); err != nil {
		tooMany, ok := errors.AsType[*rate.TooManyAttemptsError](err)
		if !ok {
			return web.Fail(err)
		}
		minutes := int(math.Ceil(tooMany.RetryAfter.Minutes()))
		return web.Abortf(http.StatusTooManyRequests, "That's a lot of codes. Try again in %d minutes, or use the last code we sent.", minutes).
			WithHeader("Retry-After", fmt.Sprint(int(math.Ceil(tooMany.RetryAfter.Seconds()))))
	}
	if err := actions.SendCode(r, contact); err != nil {
		return web.Fail(err)
	}

	channel := "email"
	if contact.Type == models.ContactPhone {
		channel = "sms"
	}

	return web.JSON(sent{
		Channel:     channel,
		ResendAfter: int(actions.CodeResendAfter.Seconds()),
		ExpiresIn:   int(actions.CodeLifetime.Seconds()),
	}).WithStatus(http.StatusAccepted)
}
