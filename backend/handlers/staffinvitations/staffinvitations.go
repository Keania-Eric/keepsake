// Package staffinvitations lets admins invite people to the team by email,
// and take an invitation back.
package staffinvitations

import (
	"crypto/sha256"
	"encoding/hex"

	"go.laravel.com/auth"
	"go.laravel.com/date"
	"go.laravel.com/inertia"
	"go.laravel.com/mail"
	"go.laravel.com/model"
	"go.laravel.com/str"
	"go.laravel.com/urls"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"
	"uuid"

	"app/mails"
	"app/models"
)

type Invite struct {
	Email string      `json:"email" transform:"lowercase"`
	Role  models.Role `json:"role"`
}

func (f *Invite) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Email, rule.Required, rule.Email, rule.Max(255)),
		rule.Field(&f.Role, rule.Required, rule.In(models.RoleAdmin, models.RoleStaff)),
	)
}

// Store invites someone, replacing any invitation they already had. The
// link is emailed, and shown once to the admin to pass on another way.
func Store(r *web.Request) *web.Response {
	if err := auth.Authorize(r, models.ManageStaff()); err != nil {
		return web.Fail(err)
	}
	form, err := r.Validate[Invite]()
	if err != nil {
		return web.Fail(err)
	}
	onTeam, err := model.Query[models.User]().WhereEq("contact", form.Email).WhereIn("role", models.Roles).Exists(r)
	if err != nil {
		return web.Fail(err)
	}
	if onTeam {
		return web.Invalid("email", "They're already on the team.")
	}
	if _, err := model.Query[models.StaffInvitation]().WhereEq("email", form.Email).
		WhereNull("accepted_at").Delete(r); err != nil {
		return web.Fail(err)
	}
	secret := str.Random(40)
	admin := models.CurrentUser(r)
	invitation := models.StaffInvitation{
		ID: uuid.NewV7(), Email: form.Email, Role: form.Role, Token: Hash(secret),
		InvitedBy: &admin.ID, ExpiresAt: date.Now(r).Add(models.InvitationLifetime),
	}
	if err := model.Create(r, &invitation); err != nil {
		return web.Fail(err)
	}
	link, err := urls.Route(r, "invitation", secret)
	if err != nil {
		return web.Fail(err)
	}
	if err := mail.To(mail.Addr(form.Email)).Queue(r, mails.StaffInvitation{
		InvitedBy: admin.DisplayName(), Role: string(form.Role), URL: link,
		Days: int(models.InvitationLifetime.Hours() / 24),
	}); err != nil {
		return web.Fail(err)
	}
	inertia.Flash(r, "invitation", map[string]string{"email": form.Email, "url": link})

	return web.Back()
}

// Destroy takes an invitation back; its link stops working.
func Destroy(r *web.Request) *web.Response {
	if err := auth.Authorize(r, models.ManageStaff()); err != nil {
		return web.Fail(err)
	}
	invitation, err := model.FromRoute[models.StaffInvitation](r, "invitation")
	if err != nil {
		return web.Fail(err)
	}
	if err := model.Delete(r, &invitation); err != nil {
		return web.Fail(err)
	}
	inertia.Flash(r, "toast", "Invitation to "+invitation.Email+" cancelled.")

	return web.Back()
}

// Hash is what's stored for a link's secret, so a database leak can't be
// turned into working links.
func Hash(secret string) string {
	sum := sha256.Sum256([]byte(secret))
	return hex.EncodeToString(sum[:])
}
