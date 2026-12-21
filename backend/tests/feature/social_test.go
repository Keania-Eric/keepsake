package feature_test

import (
	"crypto"
	"crypto/rand"
	"crypto/rsa"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"math/big"
	"testing"
	"time"

	"go.laravel.com/httpclienttest"
	"go.laravel.com/laraveltest"

	"app/tests"
)

const (
	appleAudience  = "com.keepsake.app"
	googleAudience = "123-ios.apps.googleusercontent.com"
	rawNonce       = "n0nce-raw"
)

type signer struct {
	key *rsa.PrivateKey
	kid string
}

func newSigner(t *testing.T) signer {
	t.Helper()
	key, err := rsa.GenerateKey(rand.Reader, 2048)
	if err != nil {
		t.Fatal(err)
	}

	return signer{key: key, kid: "test-key"}
}

func (s signer) keys() map[string]any {
	b64 := base64.RawURLEncoding.EncodeToString

	return map[string]any{"keys": []map[string]string{{
		"kid": s.kid, "kty": "RSA", "alg": "RS256", "use": "sig",
		"n": b64(s.key.N.Bytes()),
		"e": b64(big.NewInt(int64(s.key.E)).Bytes()),
	}}}
}

func (s signer) token(t *testing.T, claims map[string]any) string {
	t.Helper()
	b64 := base64.RawURLEncoding.EncodeToString
	header, _ := json.Marshal(map[string]string{"alg": "RS256", "kid": s.kid, "typ": "JWT"})
	body, _ := json.Marshal(claims)
	signed := b64(header) + "." + b64(body)

	digest := sha256.Sum256([]byte(signed))
	sig, err := rsa.SignPKCS1v15(rand.Reader, s.key, crypto.SHA256, digest[:])
	if err != nil {
		t.Fatal(err)
	}

	return signed + "." + b64(sig)
}

func socialClient(t *testing.T, s signer) *laraveltest.Client {
	client := tests.New(t, laraveltest.Env(map[string]string{
		"APPLE_CLIENT_IDS":  appleAudience,
		"GOOGLE_CLIENT_IDS": googleAudience,
	}))
	httpclienttest.New(client).
		Respond("appleid.apple.com/auth/keys", httpclienttest.JSON(s.keys())).
		Respond("www.googleapis.com/oauth2/v3/certs", httpclienttest.JSON(s.keys()))

	return client
}

func appleClaims(client *laraveltest.Client) map[string]any {
	sum := sha256.Sum256([]byte(rawNonce))

	return map[string]any{
		"iss": "https://appleid.apple.com", "aud": appleAudience, "sub": "001234.apple",
		"exp": client.Now().Add(5 * time.Minute).Unix(), "nonce": hex.EncodeToString(sum[:]),
		"email": "tolu@privaterelay.appleid.com", "email_verified": "true",
	}
}

func TestAppleSignInCreatesTheAccountWithTheFirstSignInName(t *testing.T) {
	s := newSigner(t)
	client := socialClient(t, s)

	got := client.PostJSON("/api/v1/auth/social/apple", map[string]string{
		"id_token": s.token(t, appleClaims(client)), "nonce": rawNonce,
		"name": "Tolu Adeyemi", "device_name": "iPhone 16",
	}).AssertOK().JSON[session]()

	if got.User.Name == nil || *got.User.Name != "Tolu Adeyemi" || got.User.Contact != "tolu@privaterelay.appleid.com" ||
		len(got.User.Providers) != 1 || got.User.Providers[0] != "apple" {
		t.Fatalf("unexpected session: %+v", got.User)
	}

	again := client.PostJSON("/api/v1/auth/social/apple", map[string]string{
		"id_token": s.token(t, appleClaims(client)), "nonce": rawNonce, "device_name": "iPad",
	}).AssertOK().JSON[session]()
	if again.User.ID != got.User.ID || again.User.Name == nil {
		t.Fatalf("second sign-in should reach the same named account: %+v", again.User)
	}
}

func TestGoogleSignInLinksTheEmailAccountThatSignedInByCode(t *testing.T) {
	s := newSigner(t)
	client := socialClient(t, s)
	byCode := client.PostJSON("/api/v1/auth/codes", map[string]string{"to": "tolu@example.com"})
	byCode.AssertStatus(202)

	got := client.PostJSON("/api/v1/auth/social/google", map[string]string{
		"id_token": s.token(t, map[string]any{
			"iss": "https://accounts.google.com", "aud": googleAudience, "sub": "10987",
			"exp": client.Now().Add(time.Hour).Unix(), "email": "Tolu@example.com",
			"email_verified": true, "name": "Tolu A.",
		}),
		"device_name": "Pixel 9",
	}).AssertOK().JSON[session]()

	if got.User.Contact != "tolu@example.com" || got.User.Name == nil || *got.User.Name != "Tolu A." ||
		len(got.User.Providers) != 1 || got.User.Providers[0] != "google" {
		t.Fatalf("unexpected account: %+v", got.User)
	}
}

func TestSocialSignInRejectsBadTokens(t *testing.T) {
	s := newSigner(t)
	other := newSigner(t)
	client := socialClient(t, s)

	cases := map[string]func(map[string]any) (map[string]any, signer, string){
		"wrong audience": func(c map[string]any) (map[string]any, signer, string) { c["aud"] = "com.other"; return c, s, rawNonce },
		"wrong issuer": func(c map[string]any) (map[string]any, signer, string) {
			c["iss"] = "https://evil.test"
			return c, s, rawNonce
		},
		"expired": func(c map[string]any) (map[string]any, signer, string) {
			c["exp"] = client.Now().Add(-time.Minute).Unix()
			return c, s, rawNonce
		},
		"wrong nonce":   func(c map[string]any) (map[string]any, signer, string) { return c, s, "other-nonce" },
		"missing nonce": func(c map[string]any) (map[string]any, signer, string) { return c, s, "" },
		"unknown key": func(c map[string]any) (map[string]any, signer, string) {
			return c, signer{key: other.key, kid: "nope"}, rawNonce
		},
		"forged": func(c map[string]any) (map[string]any, signer, string) {
			return c, signer{key: other.key, kid: s.kid}, rawNonce
		},
		"unverified email": func(c map[string]any) (map[string]any, signer, string) {
			c["email_verified"] = "false"
			return c, s, rawNonce
		},
	}
	for name, tamper := range cases {
		t.Run(name, func(t *testing.T) {
			claims, by, nonce := tamper(appleClaims(client))
			client.PostJSON("/api/v1/auth/social/apple", map[string]string{
				"id_token": by.token(t, claims), "nonce": nonce, "device_name": "iPhone",
			}).AssertUnauthorized()
		})
	}

	client.PostJSON("/api/v1/auth/social/facebook", map[string]string{"id_token": "x", "device_name": "x"}).AssertNotFound()
}
