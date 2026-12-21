// Package idtokens verifies the ID tokens that Sign in with Apple and Google
// Sign-In hand to the mobile app, using each provider's published keys.
package idtokens

import (
	"context"
	"crypto"
	"crypto/rsa"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"math/big"
	"slices"
	"strings"
	"time"

	"go.laravel.com/date"
	"go.laravel.com/httpclient"
)

var ErrInvalid = errors.New("idtokens: the token failed verification")

type Provider struct {
	Name     string
	KeysURL  string
	Issuers  []string
	Audience []string
	// HashedNonce is true for Apple: its token carries SHA-256(raw nonce) in hex...
	HashedNonce bool
}

func Apple(audience []string) Provider {
	return Provider{
		Name:        "apple",
		KeysURL:     "https://appleid.apple.com/auth/keys",
		Issuers:     []string{"https://appleid.apple.com"},
		Audience:    audience,
		HashedNonce: true,
	}
}

func Google(audience []string) Provider {
	return Provider{
		Name:     "google",
		KeysURL:  "https://www.googleapis.com/oauth2/v3/certs",
		Issuers:  []string{"https://accounts.google.com", "accounts.google.com"},
		Audience: audience,
	}
}

type Claims struct {
	Issuer        string   `json:"iss"`
	Subject       string   `json:"sub"`
	Audience      audience `json:"aud"`
	Expiry        int64    `json:"exp"`
	Nonce         string   `json:"nonce"`
	Email         string   `json:"email"`
	EmailVerified flexBool `json:"email_verified"`
	Name          string   `json:"name"`
}

// Verify checks the signature, issuer, audience, expiry and nonce, then returns the claims...
func Verify(ctx context.Context, p Provider, token, nonce string) (Claims, error) {
	parts := strings.Split(token, ".")
	if len(parts) != 3 {
		return Claims{}, ErrInvalid
	}

	var header struct {
		Alg string `json:"alg"`
		Kid string `json:"kid"`
	}
	if err := decodeSegment(parts[0], &header); err != nil || header.Alg != "RS256" {
		return Claims{}, ErrInvalid
	}

	key, err := publicKey(ctx, p, header.Kid)
	if err != nil {
		return Claims{}, err
	}

	signature, err := base64.RawURLEncoding.DecodeString(parts[2])
	if err != nil {
		return Claims{}, ErrInvalid
	}
	digest := sha256.Sum256([]byte(parts[0] + "." + parts[1]))
	if rsa.VerifyPKCS1v15(key, crypto.SHA256, digest[:], signature) != nil {
		return Claims{}, ErrInvalid
	}

	var claims Claims
	if err := decodeSegment(parts[1], &claims); err != nil {
		return Claims{}, ErrInvalid
	}

	switch {
	case claims.Subject == "",
		!slices.Contains(p.Issuers, claims.Issuer),
		!claims.Audience.anyOf(p.Audience),
		!date.Now(ctx).Before(time.Unix(claims.Expiry, 0)),
		!nonceMatches(p, claims.Nonce, nonce):
		return Claims{}, ErrInvalid
	}

	return claims, nil
}

func nonceMatches(p Provider, claimed, raw string) bool {
	if p.HashedNonce {
		sum := sha256.Sum256([]byte(raw))

		return raw != "" && claimed == hex.EncodeToString(sum[:])
	}

	return claimed == raw
}

func publicKey(ctx context.Context, p Provider, kid string) (*rsa.PublicKey, error) {
	type jwk struct {
		Kid string `json:"kid"`
		Kty string `json:"kty"`
		N   string `json:"n"`
		E   string `json:"e"`
	}
	set, err := httpclient.GetJSON[struct {
		Keys []jwk `json:"keys"`
	}](ctx, p.KeysURL)
	if err != nil {
		return nil, fmt.Errorf("idtokens: fetching %s keys: %w", p.Name, err)
	}

	for _, k := range set.Keys {
		if k.Kid != kid || k.Kty != "RSA" {
			continue
		}
		n, errN := base64.RawURLEncoding.DecodeString(k.N)
		e, errE := base64.RawURLEncoding.DecodeString(k.E)
		if errN != nil || errE != nil {
			return nil, ErrInvalid
		}

		return &rsa.PublicKey{N: new(big.Int).SetBytes(n), E: int(new(big.Int).SetBytes(e).Int64())}, nil
	}

	return nil, ErrInvalid
}

func decodeSegment(segment string, into any) error {
	raw, err := base64.RawURLEncoding.DecodeString(segment)
	if err != nil {
		return err
	}

	return json.Unmarshal(raw, into)
}

// audience is "aud", which may be one string or a list...
type audience []string

func (a *audience) UnmarshalJSON(b []byte) error {
	var one string
	if json.Unmarshal(b, &one) == nil {
		*a = audience{one}

		return nil
	}

	return json.Unmarshal(b, (*[]string)(a))
}

func (a audience) anyOf(allowed []string) bool {
	return slices.ContainsFunc(a, func(v string) bool { return slices.Contains(allowed, v) })
}

// flexBool is "email_verified": Apple sends "true" as a string, Google a bool...
type flexBool bool

func (f *flexBool) UnmarshalJSON(b []byte) error {
	s := strings.Trim(string(b), `"`)
	*f = flexBool(s == "true")

	return nil
}
