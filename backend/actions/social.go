package actions

import (
	"context"
	"strings"

	"go.laravel.com/db"
	"go.laravel.com/model"

	"app/models"
	"app/support/idtokens"
)

// UserForSocial finds the user linked to this Apple/Google account. If none, it links the
// user who already signed in with the same verified email, or creates one...
func UserForSocial(ctx context.Context, provider models.Provider, claims idtokens.Claims, name string) (models.User, error) {
	var user models.User
	err := db.Transaction(ctx, func(ctx context.Context) error {
		linked, err := model.Query[models.SocialAccount]().
			WhereEq("provider", provider).WhereEq("subject", claims.Subject).First(ctx)
		switch {
		case err == nil:
			user, err = model.Find[models.User](ctx, linked.UserID)
		case db.IsNotFound(err):
			user, err = linkOrCreate(ctx, provider, claims)
		}
		if err != nil {
			return err
		}

		name = strings.TrimSpace(name)
		if name == "" {
			name = strings.TrimSpace(claims.Name)
		}
		if user.Name == nil && name != "" {
			return model.Update(ctx, &user, db.Values{"name": name})
		}

		return nil
	})

	return user, err
}

func linkOrCreate(ctx context.Context, provider models.Provider, claims idtokens.Claims) (models.User, error) {
	email := strings.ToLower(claims.Email)
	if email == "" || !bool(claims.EmailVerified) {
		return models.User{}, idtokens.ErrInvalid
	}

	user, err := UserForContact(ctx, Contact{Value: email, Type: models.ContactEmail})
	if err != nil {
		return models.User{}, err
	}

	err = model.Create(ctx, &models.SocialAccount{UserID: user.ID, Provider: provider, Subject: claims.Subject})

	return user, err
}
