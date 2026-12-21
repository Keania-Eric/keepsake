// Package paystack initializes and verifies Paystack transactions and checks
// webhook signatures (paystack.com/docs/api/transaction,
// /docs/payments/webhooks). Requests go through Laravel's HTTP client so
// tests can fake them (http-client.md, Testing).
package paystack

import (
	"context"
	"crypto/hmac"
	"crypto/sha512"
	"encoding/hex"
	"encoding/json"
	"errors"
	"strconv"
	"strings"
	"time"

	"go.laravel.com/httpclient"
)

const BaseURL = "https://api.paystack.co"

// ErrUnavailable: no secret key, or Paystack didn't answer as documented.
var ErrUnavailable = errors.New("paystack is unavailable")

// Rejected: Paystack refused the request itself (a 4xx), such as an email
// address it won't send a receipt to. Message is Paystack's own words.
type Rejected struct{ Message string }

func (e Rejected) Error() string { return "paystack rejected the request: " + e.Message }

// AboutEmail is true when Paystack refused the buyer's email address.
func (e Rejected) AboutEmail() bool { return strings.Contains(strings.ToLower(e.Message), "email") }

// Client calls Paystack with the secret key. The zero value is unconfigured.
type Client struct {
	SecretKey     string
	WebhookSecret string // whsec_…, for the Paystack-Signature header
	BaseURL       string // tests and mocks; empty means BaseURL
}

func (c Client) Configured() bool { return c.SecretKey != "" }

func (c Client) api() *httpclient.Client {
	base := c.BaseURL
	if base == "" {
		base = BaseURL
	}

	return httpclient.BaseURL(base).Token(c.SecretKey).AcceptJSON().Timeout(15 * time.Second)
}

type envelope[T any] struct {
	Status  bool   `json:"status"`
	Message string `json:"message"`
	Data    T      `json:"data"`
}

// Init is what the app's payment sheet needs.
type Init struct {
	AuthorizationURL string `json:"authorization_url"`
	AccessCode       string `json:"access_code"`
	Reference        string `json:"reference"`
}

type InitInput struct {
	Email     string
	Kobo      int64
	Reference string
	Channels  []string
	Metadata  map[string]string
	// CallbackURL is where Paystack's checkout page sends the buyer after
	// paying; it overrides the dashboard's callback URL.
	CallbackURL string
}

// Initialize starts a naira transaction (POST /transaction/initialize).
func (c Client) Initialize(ctx context.Context, in InitInput) (Init, error) {
	if !c.Configured() {
		return Init{}, ErrUnavailable
	}
	meta, err := json.Marshal(in.Metadata)
	if err != nil {
		return Init{}, err
	}
	res, err := c.api().JSON(map[string]any{
		"email":        in.Email,
		"amount":       strconv.FormatInt(in.Kobo, 10),
		"currency":     "NGN",
		"reference":    in.Reference,
		"channels":     in.Channels,
		"metadata":     string(meta),
		"callback_url": in.CallbackURL,
	}).Post(ctx, "/transaction/initialize")
	if err != nil {
		return Init{}, errors.Join(ErrUnavailable, err)
	}
	body, err := res.JSON[envelope[Init]]()
	if err == nil && res.ClientError() && body.Message != "" {
		return Init{}, Rejected{Message: body.Message}
	}
	if err != nil || !res.Successful() || !body.Status || body.Data.AccessCode == "" {
		return Init{}, errors.Join(ErrUnavailable, errors.New(res.Text()))
	}

	return body.Data, nil
}

// Transaction is the part of a verify response that decides delivery.
type Transaction struct {
	Status    string     `json:"status"` // "success" once paid
	Reference string     `json:"reference"`
	Amount    int64      `json:"amount"` // kobo
	Currency  string     `json:"currency"`
	PaidAt    *time.Time `json:"paid_at"`
}

// Verify asks Paystack about a transaction (GET /transaction/verify/:reference).
func (c Client) Verify(ctx context.Context, reference string) (Transaction, error) {
	if !c.Configured() {
		return Transaction{}, ErrUnavailable
	}
	res, err := c.api().URLParameters("reference", reference).Get(ctx, "/transaction/verify/{reference}")
	if err != nil {
		return Transaction{}, errors.Join(ErrUnavailable, err)
	}
	if res.ServerError() {
		return Transaction{}, errors.Join(ErrUnavailable, errors.New(res.Text()))
	}
	body, err := res.JSON[envelope[Transaction]]()
	if err != nil {
		return Transaction{}, errors.Join(ErrUnavailable, err)
	}
	if !res.Successful() || !body.Status {
		// e.g. 400 "Transaction reference not found": not paid.
		return Transaction{Status: "unknown", Reference: reference}, nil
	}

	return body.Data, nil
}

// SignatureTolerance is how far a webhook's signing time may be from now.
const SignatureTolerance = 300 * time.Second

// ValidSignature checks a webhook against Paystack-Signature
// ("t=<unix>,v1=<key id>:<hex>,…"): HMAC SHA512 of "<t>." + body with the
// whole whsec_ secret, any v1 matching, t within five minutes.
func ValidSignature(header string, body []byte, secret string, now time.Time) bool {
	if secret == "" || header == "" {
		return false
	}
	var t int64 = -1
	var sigs [][]byte
	for part := range strings.SplitSeq(header, ",") {
		key, value, ok := strings.Cut(strings.TrimSpace(part), "=")
		if !ok {
			continue
		}
		switch key {
		case "t":
			n, err := strconv.ParseInt(value, 10, 64)
			if err != nil || t != -1 {
				return false
			}
			t = n
		case "v1":
			if _, hexSig, ok := strings.Cut(value, ":"); ok {
				if raw, err := hex.DecodeString(hexSig); err == nil && len(raw) == sha512.Size {
					sigs = append(sigs, raw)
				}
			}
		}
	}
	if t < 0 || len(sigs) == 0 {
		return false
	}
	if d := now.Sub(time.Unix(t, 0)); d > SignatureTolerance || d < -SignatureTolerance {
		return false
	}
	mac := hmac.New(sha512.New, []byte(secret))
	mac.Write([]byte(strconv.FormatInt(t, 10) + "."))
	mac.Write(body)
	want := mac.Sum(nil)
	for _, sig := range sigs {
		if hmac.Equal(want, sig) {
			return true
		}
	}

	return false
}

// ValidLegacySignature checks x-paystack-signature (HMAC SHA512 of the body
// with the secret key), which Paystack sends until a whsec_ signing secret
// is set up on the dashboard.
func ValidLegacySignature(header string, body []byte, secretKey string) bool {
	if secretKey == "" || header == "" {
		return false
	}
	got, err := hex.DecodeString(header)
	if err != nil {
		return false
	}
	mac := hmac.New(sha512.New, []byte(secretKey))
	mac.Write(body)

	return hmac.Equal(mac.Sum(nil), got)
}
