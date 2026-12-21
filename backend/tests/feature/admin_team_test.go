package feature_test

import (
	"net/url"
	"testing"
	"time"

	"go.laravel.com/db"
	"go.laravel.com/mailtest"
	"go.laravel.com/model"

	"app/database/factories"
	"app/mails"
	"app/models"
	"app/tests"
)

func TestOnlyAdminsManageTheTeam(t *testing.T) {
	client := tests.New(t)
	ola, bisi := owner(t, client), staff(t, client)
	asStaff := client.ActingAs(&bisi)

	asStaff.Get("/admin").AssertOK().AssertProp("auth.staff.role", "staff")
	asStaff.Get("/admin/staff").AssertForbidden()
	asStaff.Post("/admin/staff/invitations", url.Values{"email": {"x@example.com"}, "role": {"admin"}}).AssertForbidden()
	asStaff.Patch("/admin/staff/"+ola.ID.String(), url.Values{"role": {"staff"}}).AssertForbidden()
	asStaff.Delete("/admin/staff/" + ola.ID.String()).AssertForbidden()
	client.AssertDatabaseHas("users", db.Values{"id": ola.ID, "role": "admin"})

	client.ActingAs(&ola).Get("/admin/staff").AssertOK().AssertInertia("Admin/Staff/Index").
		AssertProp("auth.staff.role", "admin").
		AssertPropCount("members", 2).
		AssertProp("roles", []string{"admin", "staff"})
}

func TestAdminsChangeRolesAndRemoveAccess(t *testing.T) {
	client := tests.New(t)
	ola, bisi := owner(t, client), staff(t, client)
	customer := client.Create(factories.User)
	admin := client.ActingAs(&ola).From("/admin/staff")

	admin.Patch("/admin/staff/"+bisi.ID.String(), url.Values{"role": {"boss"}}).AssertInvalid("role")
	admin.Patch("/admin/staff/"+ola.ID.String(), url.Values{"role": {"staff"}}).AssertInvalid("role")
	admin.Patch("/admin/staff/"+bisi.ID.String(), url.Values{"role": {"admin"}}).AssertRedirect("/admin/staff")
	client.AssertDatabaseHas("users", db.Values{"id": bisi.ID, "role": "admin"})

	admin.Delete("/admin/staff/" + customer.ID.String()).AssertNotFound()
	admin.Delete("/admin/staff/" + ola.ID.String()).AssertInvalid("member")

	// Bisi is signed in elsewhere; removing them locks that browser out too.
	theirs := client.NewBrowser()
	theirs.Post("/admin/login", signIn("binder@keepsake.test", staffPassword)).AssertAuthenticatedAs(&bisi)
	admin.Delete("/admin/staff/" + bisi.ID.String()).AssertRedirect("/admin/staff")
	client.AssertDatabaseHas("users", db.Values{"id": bisi.ID, "role": nil, "password": nil})
	theirs.Get("/admin/orders").AssertInertia("Admin/Login").AssertGuest() // signed out
	client.NewBrowser().Post("/admin/login", signIn("binder@keepsake.test", staffPassword)).AssertInvalid("contact")
}

func TestAnInvitationJoinsSomeoneToTheTeam(t *testing.T) {
	client := tests.New(t)
	emails := mailtest.New(client)
	ola, _ := owner(t, client), staff(t, client)
	admin := client.ActingAs(&ola).From("/admin/staff")

	admin.Post("/admin/staff/invitations", url.Values{"email": {"binder@keepsake.test"}, "role": {"staff"}}).
		AssertInvalid("email") // already on the team
	admin.Post("/admin/staff/invitations", url.Values{"email": {"ngozi@example.com"}, "role": {"owner"}}).
		AssertInvalid("role")
	admin.Post("/admin/staff/invitations", url.Values{"email": {"Ngozi@Example.com"}, "role": {"admin"}})
	admin.Post("/admin/staff/invitations", url.Values{"email": {"ngozi@example.com"}, "role": {"staff"}}).
		AssertRedirect("/admin/staff")
	client.AssertDatabaseCount("staff_invitations", 1) // the second replaced the first
	admin.Get("/admin/staff").AssertPropCount("invitations", 1).AssertProp("invitations.0.role", "staff")

	link := invitationLink(t, emails, "ngozi@example.com", 2)
	client.AssertDatabaseMissing("staff_invitations", db.Values{"token": link[len(link)-40:]})

	guest := client.NewBrowser().From(link)
	guest.Get(link).AssertOK().AssertInertia("Admin/Invitation").
		AssertProp("valid", true).AssertProp("email", "ngozi@example.com").AssertProp("role", "staff")
	guest.Post(link, url.Values{"name": {"Ngozi"}, "password": {"too-short"}, "password_confirmation": {"too-short"}}).
		AssertInvalid("password")
	guest.Post(link, url.Values{"name": {"Ngozi"}, "password": {staffPassword}, "password_confirmation": {"different-one-123"}}).
		AssertInvalid("password")
	guest.Post(link, url.Values{"name": {""}, "password": {staffPassword}, "password_confirmation": {staffPassword}}).
		AssertInvalid("name")
	guest.Post(link, url.Values{"name": {"Ngozi Eze"}, "password": {staffPassword}, "password_confirmation": {staffPassword}}).
		AssertRedirect("/admin")
	guest.Get("/admin").AssertOK().AssertProp("auth.staff.name", "Ngozi Eze").AssertProp("auth.staff.role", "staff")

	ngozi := client.NewBrowser()
	ngozi.Get(link).AssertProp("valid", false) // used
	ngozi.Post("/admin/login", signIn("ngozi@example.com", staffPassword)).AssertRedirect("/admin")
}

func TestInvitationLinksExpireOrCanBeCancelled(t *testing.T) {
	client := tests.New(t)
	emails := mailtest.New(client)
	ola := owner(t, client)
	app := client.Create(factories.User, func(u *models.User) { u.Contact = "kemi@example.com" })
	admin := client.ActingAs(&ola).From("/admin/staff")

	admin.Post("/admin/staff/invitations", url.Values{"email": {"late@example.com"}, "role": {"staff"}})
	late := invitationLink(t, emails, "late@example.com", 1)
	client.Travel(8 * 24 * time.Hour)
	client.NewBrowser().Get(late).AssertProp("valid", false)
	client.TravelBack()

	admin.Post("/admin/staff/invitations", url.Values{"email": {"gone@example.com"}, "role": {"staff"}})
	gone := invitationLink(t, emails, "gone@example.com", 2)
	invitation, err := model.Query[models.StaffInvitation]().WhereEq("email", "gone@example.com").First(client.Context())
	if err != nil {
		t.Fatal(err)
	}
	admin.Delete("/admin/staff/invitations/" + invitation.ID.String()).AssertRedirect("/admin/staff")
	client.NewBrowser().Get(gone).AssertProp("valid", false)

	// An app account with the invited email joins the team as itself.
	admin.Post("/admin/staff/invitations", url.Values{"email": {"kemi@example.com"}, "role": {"staff"}})
	kemi := client.NewBrowser()
	kemi.Post(invitationLink(t, emails, "kemi@example.com", 3),
		url.Values{"name": {"Kemi Bello"}, "password": {staffPassword}, "password_confirmation": {staffPassword}}).
		AssertAuthenticatedAs(&app)
	client.AssertDatabaseHas("users", db.Values{"id": app.ID, "role": "staff"})
}

// invitationLink is the path in the latest invitation emailed to email,
// after checking how many invitation emails have gone out in all.
func invitationLink(t *testing.T, emails *mailtest.Fake, email string, sent int) string {
	t.Helper()
	emails.AssertQueuedTimes[mails.StaffInvitation](sent)
	var link string
	for _, q := range emails.Queued[mails.StaffInvitation]() {
		if q.HasTo(email) {
			link = q.Mailable.URL
		}
	}
	if link == "" {
		t.Fatalf("no invitation emailed to %s", email)
	}
	u, err := url.Parse(link)
	if err != nil {
		t.Fatal(err)
	}
	return u.Path
}
