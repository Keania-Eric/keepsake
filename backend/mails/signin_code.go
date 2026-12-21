package mails

import (
	"fmt"

	"go.laravel.com/mail"
)

type SignInCode struct {
	Code string
}

func (m SignInCode) Build() mail.Message {
	return mail.Message{
		Subject: fmt.Sprintf("%s is your Keepsake code", m.Code),
		Text:    fmt.Sprintf("Your Keepsake sign-in code is %s.\n\nIt expires in 10 minutes. If you didn't ask for it, you can ignore this email.", m.Code),
	}
}
