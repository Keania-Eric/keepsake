package models

import (
	"time"
	"uuid"

	"go.laravel.com/db"
)

type BookStatus string

const (
	BookDraft     BookStatus = "draft"
	BookOrdered   BookStatus = "ordered"
	BookDelivered BookStatus = "delivered"
)

type PhotoStatus string

const (
	PhotoPending  PhotoStatus = "pending"
	PhotoUploaded PhotoStatus = "uploaded"
)

// Photo is one picked photo. Its bytes live on the default storage disk at Path once uploaded.
type Photo struct {
	ID          uuid.UUID
	UserID      uuid.UUID
	ClientRef   string
	TakenAt     *time.Time
	TakenOffset *string // "+01:00": the camera's UTC offset, for local dates
	Width       int64
	Height      int64
	Lat         *float64
	Lng         *float64
	Status      PhotoStatus
	Path        *string
	ContentType *string
	Bytes       *int64
	CreatedAt   time.Time
	UpdatedAt   time.Time
}

// LocalTakenAt is when the photo was taken in the camera's own time zone.
func (p Photo) LocalTakenAt() *time.Time {
	if p.TakenAt == nil {
		return nil
	}
	t := *p.TakenAt
	if p.TakenOffset != nil {
		if at, err := time.Parse("-07:00", *p.TakenOffset); err == nil {
			_, secs := at.Zone()
			t = t.In(time.FixedZone("", secs))
		}
	}

	return &t
}

type Book struct {
	ID           uuid.UUID
	UserID       uuid.UUID
	Status       BookStatus
	Title        string
	Subtitle     *string
	SpineText    *string
	Format       string
	Cover        db.JSON[Cover]
	CoverPhotoID *uuid.UUID
	PageCount    int64
	PrintScore   int64
	Edition      *int64
	Revision     int64
	Spreads      db.JSON[[]Spread]
	EditedAt     time.Time
	CreatedAt    time.Time
	UpdatedAt    time.Time
}

type BookPhoto struct {
	ID       int64
	BookID   uuid.UUID
	PhotoID  uuid.UUID
	Position int64
}

func (BookPhoto) TableName() string { return "book_photos" }

// Cover is the design chosen on 07–08 (openapi CoverDesign).
type Cover struct {
	Template    string     `json:"template"`
	WrapMode    string     `json:"wrap_mode"`
	Shade       string     `json:"shade"`
	Type        string     `json:"type"`
	WrapPhotoID *uuid.UUID `json:"wrap_photo_id"`
}

// Spread, Page, Placed and Adjust are stored as the books.spreads JSON and
// match the openapi shapes. Soft is never stored: it's worked out on the way out.
type Spread struct {
	Number  int    `json:"number"`
	Chapter string `json:"chapter"`
	Left    Page   `json:"left"`
	Right   Page   `json:"right"`
}

type Page struct {
	Layout       string    `json:"layout"`
	Slots        []*Placed `json:"slots"`
	Caption      string    `json:"caption"`
	Place        string    `json:"place"`
	Style        string    `json:"style"`
	Heading      string    `json:"heading"`
	SoftAccepted bool      `json:"soft_accepted"`
}

type Placed struct {
	PhotoID uuid.UUID `json:"photo_id"`
	Soft    bool      `json:"soft"`
	Adjust  Adjust    `json:"adjust"`
}

type Adjust struct {
	Zoom         float64 `json:"zoom"`
	OffsetX      float64 `json:"offset_x"`
	OffsetY      float64 `json:"offset_y"`
	QuarterTurns int     `json:"quarter_turns"`
	Flipped      bool    `json:"flipped"`
	Fit          bool    `json:"fit"`
}
