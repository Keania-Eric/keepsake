package mails

import "go.laravel.com/mail"

// OrderUpdate tells the buyer something changed about their order. One
// mailable for every moment, so the emails read as one voice.
type OrderUpdate struct {
	About     string // shipping, delivered, arrival, address
	FirstName string
	Edition   string // "No. 005"
	Title     string
	Arrival   string // "Thursday, 17 December"
	Gift      bool
	Recipient string
	Address   string // "14 Bourdillon Road, Ikoyi, Lagos, Lagos State"
	Phone     string
}

// Subjects, by what the email is about.
var subjects = map[string]string{
	"shipping":  "Your Keepsake is on its way",
	"delivered": "Your Keepsake has arrived",
	"arrival":   "A new arrival day for your Keepsake",
	"address":   "We'll deliver your Keepsake to a new address",
}

func (m OrderUpdate) Build() mail.Message {
	return mail.Message{
		Subject: subjects[m.About],
		View:    "mails.order-update",
		Data:    m,
	}
}
