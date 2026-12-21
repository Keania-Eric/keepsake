package actions

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"fmt"
	"log/slog"
	"math/big"
	netmail "net/mail"
	"strings"
	"time"

	"go.laravel.com/config"
	"go.laravel.com/date"
	"go.laravel.com/db"
	"go.laravel.com/hash"
	"go.laravel.com/mail"
	"go.laravel.com/model"
	"go.laravel.com/sms"

	"app/mails"
	"app/models"
)

const (
	CodeLifetime    = 10 * time.Minute
	CodeResendAfter = 30 * time.Second
	CodeMaxAttempts = 5
)

// Contact is a normalized phone (E.164) or lower-cased email...
type Contact struct {
	Value string
	Type  models.ContactType
}

func ParseContact(raw string) (Contact, bool) {
	raw = strings.TrimSpace(raw)
	if strings.Contains(raw, "@") {
		addr, err := netmail.ParseAddress(raw)
		if err != nil || addr.Address != raw {
			return Contact{}, false
		}

		return Contact{Value: strings.ToLower(raw), Type: models.ContactEmail}, true
	}

	phone, err := sms.Normalize(raw)
	if err != nil {
		return Contact{}, false
	}

	return Contact{Value: phone, Type: models.ContactPhone}, true
}

// ResendWait is how long the contact must wait before another code, or zero...
func ResendWait(ctx context.Context, contact Contact) (time.Duration, error) {
	last, err := model.Query[models.SignInCode]().WhereEq("contact", contact.Value).Latest().First(ctx)
	if db.IsNotFound(err) {
		return 0, nil
	}
	if err != nil {
		return 0, err
	}

	return max(last.CreatedAt.Add(CodeResendAfter).Sub(date.Now(ctx)), 0), nil
}

// SendCode replaces any earlier code for the contact, then texts or emails the new one...
func SendCode(ctx context.Context, contact Contact) error {
	code, err := randomCode()
	if err != nil {
		return err
	}

	hashed, err := hash.Make(ctx, code)
	if err != nil {
		return err
	}

	err = db.Transaction(ctx, func(ctx context.Context) error {
		if _, err := model.Query[models.SignInCode]().WhereEq("contact", contact.Value).Delete(ctx); err != nil {
			return err
		}

		return model.Create(ctx, &models.SignInCode{
			Contact:   contact.Value,
			CodeHash:  hashed,
			ExpiresAt: date.Now(ctx).Add(CodeLifetime),
		})
	})
	if err != nil {
		return err
	}

	// The log SMS sender and mailer leave the code out, so local sign-ins would be impossible without it.
	if config.From(ctx).App.Env == config.Local {
		slog.InfoContext(ctx, "Sign-in code (local only)", "to", contact.Value, "code", code)
	}

	if contact.Type == models.ContactPhone {
		return sms.To(contact.Value).Queue(ctx, fmt.Sprintf("%s is your Keepsake code. It expires in 10 minutes.", code))
	}

	return mail.To(mail.Addr(contact.Value)).Queue(ctx, mails.SignInCode{Code: code})
}

type CodeResult int

const (
	CodeAccepted CodeResult = iota
	CodeWrong
	CodeExpired
	CodeLocked
)

// CheckCode consumes the code when it matches; a wrong guess counts towards the limit...
func CheckCode(ctx context.Context, contact Contact, code string) (CodeResult, error) {
	stored, err := model.Query[models.SignInCode]().WhereEq("contact", contact.Value).Latest().First(ctx)
	if db.IsNotFound(err) {
		return CodeExpired, nil
	}
	if err != nil {
		return 0, err
	}

	switch {
	case stored.Attempts >= CodeMaxAttempts:
		return CodeLocked, nil
	case !date.Now(ctx).Before(stored.ExpiresAt):
		return CodeExpired, nil
	}
	// Count the guess before checking it, in one statement: guesses sent all
	// at once would otherwise each pass a limit read before any was counted.
	counted, err := model.Query[models.SignInCode]().WhereEq("id", stored.ID).
		Where("attempts", "<", CodeMaxAttempts).Increment(ctx, "attempts", 1)
	if err != nil {
		return 0, err
	}
	if counted == 0 {
		return CodeLocked, nil
	}
	if !hash.Check(code, stored.CodeHash) {
		return CodeWrong, nil
	}

	return CodeAccepted, model.Delete(ctx, &stored)
}

// UserForContact signs in an existing user, or creates one; the name comes later from checkout...
func UserForContact(ctx context.Context, contact Contact) (models.User, error) {
	user, _, err := model.FirstOrCreate[models.User](ctx,
		db.Values{"contact": contact.Value},
		db.Values{"contact_type": contact.Type},
	)

	return user, err
}

// IssueToken returns a new plain-text bearer token; only its hash is stored...
func IssueToken(ctx context.Context, user models.User, device string) (string, error) {
	raw := make([]byte, 32)
	if _, err := rand.Read(raw); err != nil {
		return "", err
	}
	token := "kp_" + base64.RawURLEncoding.EncodeToString(raw)

	err := model.Create(ctx, &models.APIToken{UserID: user.ID, Name: device, TokenHash: TokenHash(token)})

	return token, err
}

func TokenHash(token string) string {
	sum := sha256.Sum256([]byte(token))

	return hex.EncodeToString(sum[:])
}

func randomCode() (string, error) {
	n, err := rand.Int(rand.Reader, big.NewInt(1_000_000))
	if err != nil {
		return "", err
	}

	return fmt.Sprintf("%06d", n.Int64()), nil
}

// Account is the user as the API returns it (openapi: User)...
type Account struct {
	ID          string             `json:"id"`
	Name        *string            `json:"name"`
	Contact     string             `json:"contact"`
	ContactType models.ContactType `json:"contact_type"`
	Providers   []models.Provider  `json:"providers"`
}

func AccountOf(ctx context.Context, user models.User) (Account, error) {
	providers, err := model.Query[models.SocialAccount]().WhereEq("user_id", user.ID).OrderBy("provider").Pluck[models.Provider](ctx, "provider")
	if err != nil {
		return Account{}, err
	}
	if providers == nil {
		providers = []models.Provider{}
	}

	return Account{
		ID:          user.ID.String(),
		Name:        user.Name,
		Contact:     user.Contact,
		ContactType: user.ContactType,
		Providers:   providers,
	}, nil
}

// Session is what a successful sign-in returns (openapi: Session)...
type Session struct {
	Token string  `json:"token"`
	User  Account `json:"user"`
}

func SignIn(ctx context.Context, user models.User, device string) (Session, error) {
	token, err := IssueToken(ctx, user, device)
	if err != nil {
		return Session{}, err
	}

	account, err := AccountOf(ctx, user)

	return Session{Token: token, User: account}, err
}
