package apitokens

import (
	"go.laravel.com/auth"
	"go.laravel.com/db"
	"go.laravel.com/model"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

// User is the bearer-token guard for the mobile API...
func User(r *web.Request) (*models.User, error) {
	token := r.BearerToken()
	if token == "" {
		return nil, nil
	}

	stored, err := model.Query[models.APIToken]().WhereEq("token_hash", actions.TokenHash(token)).First(r)
	if db.IsNotFound(err) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}

	user, err := model.Find[models.User](r, stored.UserID)

	return auth.Found(&user, err)
}
