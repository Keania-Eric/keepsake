package feature_test

import (
	"regexp"
	"strings"
	"testing"
	"time"

	"go.laravel.com/db"
	"go.laravel.com/laraveltest"
	"go.laravel.com/mailtest"
	"go.laravel.com/sms"
	"go.laravel.com/smstest"
	"go.laravel.com/webtest"

	"app/mails"
	"app/tests"
)

const phone = "+2348120001122"

var sixDigits = regexp.MustCompile(`\d{6}`)

type session struct {
	Token string `json:"token"`
	User  struct {
		ID          string   `json:"id"`
		Name        *string  `json:"name"`
		Contact     string   `json:"contact"`
		ContactType string   `json:"contact_type"`
		Providers   []string `json:"providers"`
	} `json:"user"`
}

func sendCode(t *testing.T, client *laraveltest.Client, texts *smstest.Fake, to string) string {
	t.Helper()
	client.PostJSON("/api/v1/auth/codes", map[string]string{"to": to}).
		AssertStatus(202).
		AssertJSON(map[string]any{"channel": "sms", "resend_after": 30, "expires_in": 600})

	queued := texts.Queued()
	if len(queued) == 0 {
		t.Fatal("no code was texted")
	}

	return sixDigits.FindString(queued[len(queued)-1].Text)
}

func verify(client *laraveltest.Client, to, code string) *webtest.Response {
	return client.PostJSON("/api/v1/auth/verify", map[string]string{"to": to, "code": code, "device_name": "iPhone 16"})
}

func TestAPhoneCodeSignsInAndCreatesTheAccount(t *testing.T) {
	client := tests.New(t)
	texts := smstest.New(client)

	code := sendCode(t, client, texts, "+234 812 000 1122")
	texts.AssertQueued(func(m sms.QueuedMessage) bool { return m.To == phone })

	got := verify(client, phone, code).AssertOK().JSON[session]()
	if got.Token == "" || got.User.Contact != phone || got.User.ContactType != "phone" || got.User.Name != nil {
		t.Fatalf("unexpected session: %+v", got)
	}

	client.WithToken(got.Token).GetJSON("/api/v1/me").AssertOK().
		AssertJSON(map[string]any{"id": got.User.ID, "contact": phone, "name": nil, "providers": []any{}})
}

func TestTheSameContactSignsBackIntoTheSameAccount(t *testing.T) {
	client := tests.New(t)
	texts := smstest.New(client)

	first := verify(client, phone, sendCode(t, client, texts, phone)).AssertOK().JSON[session]()
	client.Travel(31 * time.Second)
	second := verify(client, phone, sendCode(t, client, texts, phone)).AssertOK().JSON[session]()

	if first.User.ID != second.User.ID || first.Token == second.Token {
		t.Fatalf("want one account and two tokens, got %+v and %+v", first, second)
	}
}

func TestAWrongCodeIsRejected(t *testing.T) {
	client := tests.New(t)
	texts := smstest.New(client)
	code := sendCode(t, client, texts, phone)

	wrong := "000000"
	if code == wrong {
		wrong = "111111"
	}
	verify(client, phone, wrong).AssertUnprocessable().AssertInvalid("code")
	verify(client, phone, code).AssertOK()
}

func TestFiveWrongCodesLockTheCode(t *testing.T) {
	client := tests.New(t)
	texts := smstest.New(client)
	code := sendCode(t, client, texts, phone)

	wrong := "000000"
	if code == wrong {
		wrong = "111111"
	}
	for range 5 {
		verify(client, phone, wrong).AssertUnprocessable()
	}
	verify(client, phone, code).AssertTooManyRequests()
}

func TestCodesExpireAfterTenMinutes(t *testing.T) {
	client := tests.New(t)
	texts := smstest.New(client)
	code := sendCode(t, client, texts, phone)

	client.Travel(10 * time.Minute)

	verify(client, phone, code).AssertUnprocessable().AssertInvalid("code")
}

func TestANewCodeWaitsThirtySeconds(t *testing.T) {
	client := tests.New(t)
	texts := smstest.New(client)
	sendCode(t, client, texts, phone)

	client.PostJSON("/api/v1/auth/codes", map[string]string{"to": phone}).
		AssertTooManyRequests().AssertHeader("Retry-After", "30")

	client.Travel(30 * time.Second)
	sendCode(t, client, texts, phone)
}

func TestAnEmailCodeIsEmailed(t *testing.T) {
	client := tests.New(t)
	emails := mailtest.New(client)

	client.PostJSON("/api/v1/auth/codes", map[string]string{"to": "Tolu@Example.com"}).
		AssertStatus(202).AssertJSON(map[string]any{"channel": "email"})

	queued := emails.Queued[mails.SignInCode]()
	if len(queued) != 1 || !queued[0].HasTo("tolu@example.com") {
		t.Fatalf("want one code emailed to tolu@example.com, got %d", len(queued))
	}

	got := verify(client, "tolu@example.com", queued[0].Mailable.Code).AssertOK().JSON[session]()
	if got.User.ContactType != "email" {
		t.Fatalf("contact_type = %q", got.User.ContactType)
	}
}

func TestAContactMustBeAPhoneWithCountryCodeOrAnEmail(t *testing.T) {
	client := tests.New(t)

	for _, to := range []string{"0812 000 1122", "not an email@", ""} {
		client.PostJSON("/api/v1/auth/codes", map[string]string{"to": to}).AssertUnprocessable().AssertInvalid("to")
	}
}

func TestSigningOutRevokesOnlyThisDevicesToken(t *testing.T) {
	client := tests.New(t)
	texts := smstest.New(client)

	phoneA := verify(client, phone, sendCode(t, client, texts, phone)).AssertOK().JSON[session]()
	client.Travel(31 * time.Second)
	phoneB := verify(client, phone, sendCode(t, client, texts, phone)).AssertOK().JSON[session]()

	client.WithToken(phoneA.Token).PostJSON("/api/v1/auth/logout", nil).AssertNoContent()

	client.WithToken(phoneA.Token).GetJSON("/api/v1/me").AssertUnauthorized()
	client.WithToken(phoneB.Token).GetJSON("/api/v1/me").AssertOK()
}

func TestMeNeedsAValidToken(t *testing.T) {
	client := tests.New(t)

	client.GetJSON("/api/v1/me").AssertUnauthorized()
	client.WithToken("kp_nope").GetJSON("/api/v1/me").AssertUnauthorized()
}

func TestTheAccountCanBeNamed(t *testing.T) {
	client := tests.New(t)
	user, mine := signedIn(t, client)

	mine.PatchJSON("/api/v1/me", map[string]any{"name": "  Tolu Adeyemi  "}).
		AssertOK().
		AssertJSON(map[string]any{"id": user.ID, "name": "Tolu Adeyemi"})
	mine.GetJSON("/api/v1/me").AssertJSON(map[string]any{"name": "Tolu Adeyemi"})
	client.AssertDatabaseHas("users", db.Values{"id": user.ID, "name": "Tolu Adeyemi"})
}

func TestANameMustBeGivenAndShort(t *testing.T) {
	client := tests.New(t)
	user, mine := signedIn(t, client)

	mine.PatchJSON("/api/v1/me", map[string]any{"name": "   "}).AssertInvalid("name")
	mine.PatchJSON("/api/v1/me", map[string]any{}).AssertInvalid("name")
	mine.PatchJSON("/api/v1/me", map[string]any{"name": strings.Repeat("a", 101)}).AssertInvalid("name")
	client.WithToken("").PatchJSON("/api/v1/me", map[string]any{"name": "Tolu"}).AssertUnauthorized()
	client.AssertDatabaseHas("users", db.Values{"id": user.ID, "name": *user.Name}) // unchanged
}
