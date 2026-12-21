package feature_test

import (
	"crypto/sha256"
	"encoding/hex"
	"testing"
	"time"

	"go.laravel.com/smstest"

	"app/tests"
)

// TestAuthContract produces every documented auth response. Run with CONTRACT_OUT set,
// then validate with: python3 -I openapi/check.py --responses <dir>
func TestAuthContract(t *testing.T) {
	s := newSigner(t)
	client := socialClient(t, s)
	texts := smstest.New(client)
	rec := tests.Contract(t)

	rec.Record("sendCode", client.PostJSON("/api/v1/auth/codes", map[string]string{"to": "nope"})).AssertUnprocessable()
	rec.Record("sendCode", client.PostJSON("/api/v1/auth/codes", map[string]string{"to": phone})).AssertStatus(202)
	rec.Record("sendCode", client.PostJSON("/api/v1/auth/codes", map[string]string{"to": phone})).AssertTooManyRequests()
	code := sixDigits.FindString(texts.Queued()[0].Text)

	rec.Record("verifyCode", verify(client, phone, "12")).AssertUnprocessable()
	wrong := "000000"
	if code == wrong {
		wrong = "111111"
	}
	for range 5 {
		verify(client, phone, wrong)
	}
	rec.Record("verifyCode", verify(client, phone, code)).AssertTooManyRequests()

	client.Travel(31 * time.Second)
	client.PostJSON("/api/v1/auth/codes", map[string]string{"to": phone}).AssertStatus(202)
	code = sixDigits.FindString(texts.Queued()[1].Text)
	signedIn := rec.Record("verifyCode", verify(client, phone, code)).AssertOK().JSON[session]()

	sum := sha256.Sum256([]byte(rawNonce))
	claims := appleClaims(client)
	claims["nonce"] = hex.EncodeToString(sum[:])
	social := func(nonce string) map[string]string {
		return map[string]string{"id_token": s.token(t, claims), "nonce": nonce, "name": "Tolu Adeyemi", "device_name": "iPhone 16"}
	}
	rec.Record("connectProvider", client.PostJSON("/api/v1/auth/social/apple", map[string]string{"nonce": rawNonce})).AssertUnprocessable()
	rec.Record("connectProvider", client.PostJSON("/api/v1/auth/social/apple", social("wrong"))).AssertUnauthorized()
	rec.Record("connectProvider", client.PostJSON("/api/v1/auth/social/apple", social(rawNonce))).AssertOK()

	rec.Record("currentUser", client.GetJSON("/api/v1/me")).AssertUnauthorized()
	rec.Record("currentUser", client.WithToken(signedIn.Token).GetJSON("/api/v1/me")).AssertOK()

	rec.Record("updateName", client.WithToken(signedIn.Token).PatchJSON("/api/v1/me", map[string]string{"name": ""})).AssertUnprocessable()
	rec.Record("updateName", client.PatchJSON("/api/v1/me", map[string]string{"name": "Tolu Adeyemi"})).AssertUnauthorized()
	rec.Record("updateName", client.WithToken(signedIn.Token).PatchJSON("/api/v1/me", map[string]string{"name": "Tolu Adeyemi"})).AssertOK()

	rec.Record("signOut", client.WithToken(signedIn.Token).PostJSON("/api/v1/auth/logout", nil)).AssertNoContent()
	rec.Record("signOut", client.WithToken(signedIn.Token).PostJSON("/api/v1/auth/logout", nil)).AssertUnauthorized()
}
