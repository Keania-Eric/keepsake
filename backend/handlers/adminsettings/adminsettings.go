// Package adminsettings is how customers reach Keepsake from the app's Help
// sheet (15b), set by admins.
package adminsettings

import (
	"go.laravel.com/auth"
	"go.laravel.com/db"
	"go.laravel.com/inertia"
	"go.laravel.com/model"
	"go.laravel.com/validation"
	"go.laravel.com/validation/rule"
	"go.laravel.com/web"

	"app/actions"
	"app/models"
)

// Contact is the settings form. Numbers are international ("+234…") or
// empty, which hides that row in the app.
type Contact struct {
	Whatsapp  string `json:"whatsapp"`
	Phone     string `json:"phone"`
	Hours     string `json:"hours"`
	ReplyTime string `json:"replyTime"`
}

const number = `^\+[1-9][0-9]{7,14}$`

func (f *Contact) Rules() validation.Rules {
	return validation.For(f,
		rule.Field(&f.Whatsapp, rule.When(f.Whatsapp != "", rule.Regex(number))),
		rule.Field(&f.Phone, rule.When(f.Phone != "", rule.Regex(number))),
		rule.Field(&f.Hours, rule.Required, rule.Max(60)),
		rule.Field(&f.ReplyTime, rule.Required, rule.Max(60)),
	)
}

func Show(r *web.Request) *web.Response {
	if err := auth.Authorize(r, models.ManageSettings()); err != nil {
		return web.Fail(err)
	}
	c, err := actions.SupportContact(r)
	if err != nil {
		return web.Fail(err)
	}

	return inertia.Render("Admin/Settings", inertia.Props{
		"contact": Contact{Whatsapp: c.Whatsapp, Phone: c.Phone, Hours: c.Hours, ReplyTime: c.ReplyTime},
	})
}

func Update(r *web.Request) *web.Response {
	if err := auth.Authorize(r, models.ManageSettings()); err != nil {
		return web.Fail(err)
	}
	f, err := r.Validate[Contact]()
	if err != nil {
		return web.Fail(err)
	}
	c, err := actions.SupportContact(r)
	if err != nil {
		return web.Fail(err)
	}
	if err := model.Update(r, &c, db.Values{
		"whatsapp": f.Whatsapp, "phone": f.Phone, "hours": f.Hours, "reply_time": f.ReplyTime,
		"user_id": models.CurrentUser(r).ID,
	}); err != nil {
		return web.Fail(err)
	}
	inertia.Flash(r, "toast", "Saved. The app's Help sheet shows these now.")

	return web.Back()
}
