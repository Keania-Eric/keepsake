// Package adminstaff is the team page: who can sign in to the admin, their
// roles, and open invitations. Admins only (models.ManageStaff).
package adminstaff

import (
	"net/http"
	"time"

	"go.laravel.com/auth"
	"go.laravel.com/date"
	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

type Member struct {
	ID    string      `json:"id"`
	Name  string      `json:"name"`
	Email string      `json:"email"`
	Role  models.Role `json:"role"`
	Since time.Time   `json:"since"`
	IsYou bool        `json:"isYou"`
}

type Invitation struct {
	ID        string      `json:"id"`
	Email     string      `json:"email"`
	Role      models.Role `json:"role"`
	ExpiresAt time.Time   `json:"expiresAt"`
	Expired   bool        `json:"expired"`
}

// Index lists the team, admins first, and invitations not yet accepted.
func Index(r *web.Request) *web.Response {
	if err := auth.Authorize(r, models.ManageStaff()); err != nil {
		return web.Fail(err)
	}
	staff, err := model.Query[models.User]().WhereIn("role", models.Roles).
		OrderBy("role").OrderBy("name").Get(r)
	if err != nil {
		return web.Fail(err)
	}
	me := models.CurrentUser(r).ID
	members := make([]Member, len(staff))
	for i, u := range staff {
		members[i] = Member{
			ID: u.ID.String(), Name: u.DisplayName(), Email: u.Contact, Role: *u.Role,
			Since: u.CreatedAt, IsYou: u.ID == me,
		}
	}
	open, err := model.Query[models.StaffInvitation]().WhereNull("accepted_at").Latest().Get(r)
	if err != nil {
		return web.Fail(err)
	}
	now := date.Now(r)
	invitations := make([]Invitation, len(open))
	for i, inv := range open {
		invitations[i] = Invitation{
			ID: inv.ID.String(), Email: inv.Email, Role: inv.Role,
			ExpiresAt: inv.ExpiresAt, Expired: !inv.Usable(now),
		}
	}

	return inertia.Render("Admin/Staff/Index", inertia.Props{
		"members":     members,
		"invitations": invitations,
		"roles":       models.Roles,
	})
}

type ChangeRole struct {
	Role models.Role `json:"role"`
}

func (f *ChangeRole) Rules() validation.Rules {
	return validation.For(f, rule.Field(&f.Role, rule.Required, rule.In(models.RoleAdmin, models.RoleStaff)))
}

// Update changes someone's role. Nobody changes their own, so the team always
// keeps the admin doing the changing.
func Update(r *web.Request) *web.Response {
	member, fail := teammate(r)
	if fail != nil {
		return fail
	}
	form, err := r.Validate[ChangeRole]()
	if err != nil {
		return web.Fail(err)
	}
	if member.ID == models.CurrentUser(r).ID {
		return web.Invalid("role", "You can't change your own role. Ask another admin.")
	}
	member.Role = &form.Role
	if err := model.Save(r, &member); err != nil {
		return web.Fail(err)
	}
	inertia.Flash(r, "toast", member.DisplayName()+" is now "+string(form.Role)+".")

	return web.Back()
}

// Destroy removes someone's admin access and signs them out everywhere.
// Their app account stays.
func Destroy(r *web.Request) *web.Response {
	member, fail := teammate(r)
	if fail != nil {
		return fail
	}
	if member.ID == models.CurrentUser(r).ID {
		return web.Invalid("member", "You can't remove yourself. Ask another admin.")
	}
	if err := actions.LeaveStaff(r, member); err != nil {
		return web.Fail(err)
	}
	inertia.Flash(r, "toast", member.DisplayName()+" no longer has access.")

	return web.Back()
}

// teammate finds the staff member in the route, for an admin. Anyone else
// gets a 403; someone not on the team, a 404.
func teammate(r *web.Request) (models.User, *web.Response) {
	if err := auth.Authorize(r, models.ManageStaff()); err != nil {
		return models.User{}, web.Fail(err)
	}
	member, err := model.FromRoute[models.User](r)
	if err != nil {
		return member, web.Fail(err)
	}
	if !member.IsStaff() {
		return member, web.Abort(http.StatusNotFound)
	}

	return member, nil
}
