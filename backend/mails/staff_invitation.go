// Package mails holds the app's emails (mail.md: writing mailables).
package mails

import "go.laravel.com/mail"

// StaffInvitation asks someone to join the Keepsake admin.
type StaffInvitation struct {
	InvitedBy string
	Role      string
	URL       string
	Days      int
}

func (m StaffInvitation) Build() mail.Message {
	return mail.Message{
		Subject: "You're invited to the Keepsake admin",
		View:    "mails.staff-invitation",
		Data:    m,
	}
}
