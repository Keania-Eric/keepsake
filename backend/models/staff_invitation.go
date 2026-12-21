package models

import (
	"time"
	"uuid"
)

// StaffInvitation lets someone join the team through a link. Only the
// sha256 of the link's secret is stored.
type StaffInvitation struct {
	ID         uuid.UUID
	Email      string
	Role       Role
	Token      string
	InvitedBy  *uuid.UUID
	ExpiresAt  time.Time
	AcceptedAt *time.Time
	CreatedAt  time.Time
	UpdatedAt  time.Time
}

// InvitationLifetime is how long an invitation link works.
const InvitationLifetime = 7 * 24 * time.Hour

func (i StaffInvitation) Usable(now time.Time) bool {
	return i.AcceptedAt == nil && now.Before(i.ExpiresAt)
}
