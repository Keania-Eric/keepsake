package models

import (
	"context"
	"time"
	"uuid"

	"go.laravel.com/auth"
)

// SupportContact is how customers reach Keepsake (15b). An empty number
// hides its row in the app.
type SupportContact struct {
	ID        int64
	Whatsapp  string
	Phone     string
	Hours     string
	ReplyTime string
	UserID    *uuid.UUID
	UpdatedAt time.Time
}

type ReportStatus string

const (
	ReportOpen       ReportStatus = "open"
	ReportInProgress ReportStatus = "in_progress"
	ReportResolved   ReportStatus = "resolved"
)

// ReportStatuses, in the order the inbox shows them.
var ReportStatuses = []ReportStatus{ReportOpen, ReportInProgress, ReportResolved}

// ReportReasons are the choices on the app's report sheet.
var ReportReasons = []string{"book", "delivery", "payment", "other"}

// SupportReport is one "Report a problem" from the app.
type SupportReport struct {
	ID        uuid.UUID
	UserID    uuid.UUID
	OrderID   *uuid.UUID
	Reason    string
	Message   string
	Status    ReportStatus
	CreatedAt time.Time
	UpdatedAt time.Time
}

type NoteKind string

const (
	NoteText   NoteKind = "note"   // Body: what staff wrote
	NoteStatus NoteKind = "status" // Body: the new status
)

// SupportNote is a line of a report's history, seen only by staff.
type SupportNote struct {
	ID              uuid.UUID
	SupportReportID uuid.UUID
	UserID          *uuid.UUID
	Kind            NoteKind
	Body            string
	CreatedAt       time.Time
}

// ManageSettings lets admins change how customers reach Keepsake.
func ManageSettings() auth.Ability[User] {
	return func(_ context.Context, user *User) error {
		return auth.Allow(user.IsAdmin())
	}
}
