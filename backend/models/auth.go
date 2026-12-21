package models

import (
	"time"
	"uuid"
)

// SignInCode is a 6-digit code texted or emailed to a contact. Only its bcrypt hash is stored...
type SignInCode struct {
	ID        int64     `json:"-"`
	Contact   string    `json:"-"`
	CodeHash  string    `json:"-"`
	Attempts  int64     `json:"-"`
	ExpiresAt time.Time `json:"-"`
	CreatedAt time.Time `json:"-"`
	UpdatedAt time.Time `json:"-"`
}

// APIToken is one device's bearer token, stored as its SHA-256 hash...
type APIToken struct {
	ID         int64      `json:"-"`
	UserID     uuid.UUID  `json:"-"`
	Name       string     `json:"-"`
	TokenHash  string     `json:"-"`
	LastUsedAt *time.Time `json:"-"`
	CreatedAt  time.Time  `json:"-"`
	UpdatedAt  time.Time  `json:"-"`
}

func (APIToken) TableName() string { return "api_tokens" }

type Provider string

const (
	ProviderApple  Provider = "apple"
	ProviderGoogle Provider = "google"
)

// SocialAccount links a user to an Apple or Google account by its stable subject ID...
type SocialAccount struct {
	ID        int64     `json:"-"`
	UserID    uuid.UUID `json:"-"`
	Provider  Provider  `json:"-"`
	Subject   string    `json:"-"`
	CreatedAt time.Time `json:"-"`
	UpdatedAt time.Time `json:"-"`
}
