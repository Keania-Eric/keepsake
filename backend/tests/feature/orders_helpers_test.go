package feature_test

import (
	"crypto/hmac"
	"crypto/sha512"
	"encoding/hex"
	"strconv"
	"strings"
	"testing"

	"go.laravel.com/db"
	"go.laravel.com/httpclienttest"
	"go.laravel.com/laraveltest"
	"go.laravel.com/model"

	"app/models"
)

const (
	testSecretKey     = "sk_test_keepsake"
	testWebhookSecret = "whsec_keepsake"
)

// paystackEnv configures payments for one test.
func paystackEnv(webhookSecret string) laraveltest.Option {
	return laraveltest.Env(map[string]string{
		"PAYSTACK_SECRET_KEY":     testSecretKey,
		"PAYSTACK_WEBHOOK_SECRET": webhookSecret,
	})
}

// fakePaystack answers initialize, and verify with the given transaction
// status (or "down" for a 502), amount (kobo) and currency.
type fakePaystack struct {
	*httpclienttest.Fake
	Status   string
	Kobo     int64
	Currency string
	Refuse   string // Paystack's message when it refuses to start a payment
}

func newFakePaystack(client *laraveltest.Client) *fakePaystack {
	f := &fakePaystack{Status: "success", Kobo: 4850000, Currency: "NGN"}
	f.Fake = httpclienttest.New(client).
		Respond("api.paystack.co/transaction/initialize", httpclienttest.AnswerFunc(func(req *httpclienttest.Request) httpclienttest.Answer {
			ref, _ := req.Data()["reference"].(string)
			if f.Refuse != "" {
				return httpclienttest.JSON(map[string]any{"status": false, "message": f.Refuse}).WithStatus(400)
			}
			return httpclienttest.JSON(map[string]any{
				"status": true, "message": "Authorization URL created",
				"data": map[string]any{
					"authorization_url": "https://checkout.paystack.com/acc_" + ref[3:11],
					"access_code":       "acc_" + ref[3:11],
					"reference":         ref,
				},
			})
		})).
		Respond("api.paystack.co/transaction/verify/*", httpclienttest.AnswerFunc(func(req *httpclienttest.Request) httpclienttest.Answer {
			if f.Status == "down" {
				return httpclienttest.Status(502)
			}
			ref := req.URL[strings.LastIndex(req.URL, "/")+1:]
			return httpclienttest.JSON(map[string]any{
				"status": true, "message": "Verification successful",
				"data": map[string]any{
					"status": f.Status, "reference": ref, "amount": f.Kobo, "currency": f.Currency,
					"paid_at": "2026-12-21T10:24:00.000Z",
				},
			})
		})).
		PreventStrayRequests()

	return f
}

type pendingJSON struct {
	ID      string `json:"id"`
	Total   int64  `json:"total"`
	Payment struct {
		AccessCode       string `json:"access_code"`
		AuthorizationURL string `json:"authorization_url"`
		Reference        string `json:"reference"`
	} `json:"payment"`
}

type orderJSON struct {
	ID        string `json:"id"`
	BookID    string `json:"book_id"`
	Edition   int    `json:"edition"`
	Stage     string `json:"stage"`
	Arrival   string `json:"arrival"`
	PlacedAt  string `json:"placed_at"`
	DeliverTo string `json:"deliver_to"`
	Recipient string `json:"recipient"`
	IsGift    bool   `json:"is_gift"`
	Total     int64  `json:"total"`
}

// uploadedDraft is a 32-page hardcover draft whose 34 photos have all arrived.
func uploadedDraft(t *testing.T, client *laraveltest.Client, app *laraveltest.Client) string {
	t.Helper()
	draft := startDraft(t, app)
	ids := make([]string, len(draft.Photos))
	for i, p := range draft.Photos {
		ids[i] = p.ID
	}
	if _, err := model.Query[models.Photo]().WhereIn("id", ids).
		Update(client.Context(), db.Values{"status": models.PhotoUploaded}); err != nil {
		t.Fatal(err)
	}

	return draft.Book.ID
}

func orderBody(bookID, forWhom string) map[string]any {
	return map[string]any{
		"book_id": bookID,
		"delivery": map[string]any{
			"for": forWhom, "name": "Tolu Adeyemi", "phone": "+2348120001122",
			"address": "14 Bourdillon Rd, Ikoyi", "city": "Lagos, Lagos State",
			"note": "Happy birthday!", "hide_price": true,
		},
		"email":  "dami@example.com",
		"method": "card",
		// A 24-page Linen Hardcover to Lagos at the launch prices.
		"expected_total": 48500,
	}
}

// signature is Paystack-Signature for body signed at t.
func signature(t int64, body []byte, secret string) string {
	mac := hmac.New(sha512.New, []byte(secret))
	mac.Write([]byte(strconv.FormatInt(t, 10) + "."))
	mac.Write(body)

	return "t=" + strconv.FormatInt(t, 10) + ",v1=whk_test:" + hex.EncodeToString(mac.Sum(nil))
}

func legacySignature(body []byte, secretKey string) string {
	mac := hmac.New(sha512.New, []byte(secretKey))
	mac.Write(body)

	return hex.EncodeToString(mac.Sum(nil))
}

func chargeSuccess(reference string) []byte {
	return []byte(`{"event":"charge.success","data":{"reference":"` + reference + `","status":"success"}}`)
}
