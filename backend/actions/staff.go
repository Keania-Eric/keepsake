package actions

import (
	"context"

	"go.laravel.com/db"
	"go.laravel.com/model"
	"uuid"

	"app/models"
)

// JoinStaff gives the person with this email a staff role and password,
// making the account if there is none. An app account with the same email
// keeps its books and orders and gains admin sign-in.
func JoinStaff(ctx context.Context, email, name, hashedPassword string, role models.Role) (models.User, error) {
	user, err := model.Query[models.User]().WhereEq("contact", email).First(ctx)
	switch {
	case err == nil:
		user.Name, user.Password, user.Role = &name, &hashedPassword, &role
		return user, model.Save(ctx, &user)
	case db.IsNotFound(err):
		user = models.User{
			ID: uuid.NewV7(), Name: &name, Contact: email, ContactType: models.ContactEmail,
			Password: &hashedPassword, Role: &role,
		}
		return user, model.Create(ctx, &user)
	default:
		return user, err
	}
}

// LeaveStaff takes away admin access and ends the person's admin sessions.
// Their app account, books and orders stay.
func LeaveStaff(ctx context.Context, user models.User) error {
	user.Role, user.Password, user.RememberToken = nil, nil, nil
	if err := model.Save(ctx, &user); err != nil {
		return err
	}
	_, err := db.Table("sessions").WhereEq("user_id", user.ID).Delete(ctx)

	return err
}
