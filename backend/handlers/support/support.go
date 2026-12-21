// Package support is how customers reach Keepsake (15b).
package support

import (
	"go.laravel.com/web"

	"app/actions"
)

// ContactJSON is openapi SupportContact.
type ContactJSON struct {
	Whatsapp  string `json:"whatsapp"`
	Phone     string `json:"phone"`
	Hours     string `json:"hours"`
	ReplyTime string `json:"reply_time"`
}

// Show is openapi getSupport.
func Show(r *web.Request) *web.Response {
	c, err := actions.SupportContact(r)
	if err != nil {
		return web.Fail(err)
	}

	return web.JSON(ContactJSON{Whatsapp: c.Whatsapp, Phone: c.Phone, Hours: c.Hours, ReplyTime: c.ReplyTime})
}
