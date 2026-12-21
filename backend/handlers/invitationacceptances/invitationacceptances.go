// Package invitationacceptances is where an invited person joins the team:
// they choose their name and password, then they're signed in.
package invitationacceptances

import (
	"context"

	"go.laravel.com/auth"
	"go.laravel.com/date"
	"go.laravel.com/db"
	"go.laravel.com/hash"
	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/handlers/staffinvitations"
	"app/models"
)

// Create shows the form, or that the link no longer works.
func Create(r *web.Request) *web.Response {
	invitation, ok, err := find(r)
	if err != nil {
		return web.Fail(err)
	}
	if !ok {
		return inertia.Render("Admin/Invitation", inertia.Props{"valid": false})
	}

	return inertia.Render("Admin/Invitation", inertia.Props{
		"valid": true, "email": invitation.Email, "role": invitation.Role,
		"token": r.PathValue("token"),
	})
}

type Join struct {
	Name     string `json:"name"`
	Password string `json:"password"`
}

func (f *Join) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Name, rule.Required, rule.Max(100)),
		rule.Field(&f.Password, rule.Required, rule.Password.Min(12), hash.Password, rule.Confirmed),
	)
}

// Store accepts the invitation and signs the new teammate in.
func Store(r *web.Request) *web.Response {
	invitation, ok, err := find(r)
	if err != nil {
		return web.Fail(err)
	}
	if !ok {
		return web.Back()
	}
	form, err := r.Validate[Join]()
	if err != nil {
		return web.Fail(err)
	}
	hashed, err := hash.Make(r, form.Password)
	if err != nil {
		return web.Fail(err)
	}
	var user models.User
	err = db.Transaction(r, func(ctx context.Context) error {
		now := date.Now(ctx)
		invitation.AcceptedAt = &now
		if err := model.Save(ctx, &invitation); err != nil {
			return err
		}
		user, err = actions.JoinStaff(ctx, invitation.Email, form.Name, hashed, invitation.Role)
		return err
	})
	if err != nil {
		return web.Fail(err)
	}
	if err := auth.Login(r, &user, false); err != nil {
		return web.Fail(err)
	}
	inertia.Flash(r, "toast", "Welcome to the team, "+form.Name+".")

	return web.RedirectRoute("dashboard")
}

// find looks the link's secret up; ok is false once it's used, expired or
// cancelled.
func find(r *web.Request) (models.StaffInvitation, bool, error) {
	invitation, err := model.Query[models.StaffInvitation]().
		WhereEq("token", staffinvitations.Hash(r.PathValue("token"))).First(r)
	if db.IsNotFound(err) {
		return invitation, false, nil
	}
	if err != nil {
		return invitation, false, err
	}

	return invitation, invitation.Usable(date.Now(r)), nil
}
