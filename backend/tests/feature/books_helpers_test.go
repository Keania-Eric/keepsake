package feature_test

import (
	"fmt"
	"testing"
	"time"

	"go.laravel.com/laraveltest"

	"app/actions"
	"app/database/factories"
	"app/models"
)

type bookJSON struct {
	ID         string  `json:"id"`
	Status     string  `json:"status"`
	Title      string  `json:"title"`
	Subtitle   *string `json:"subtitle"`
	SpineText  *string `json:"spine_text"`
	PhotoCount int     `json:"photo_count"`
	PageCount  int     `json:"page_count"`
	PrintReady float64 `json:"print_ready"`
	Revision   int     `json:"revision"`
}

type photoJSON struct {
	ID        string  `json:"id"`
	ClientRef string  `json:"client_ref"`
	TakenAt   *string `json:"taken_at"`
	Status    string  `json:"status"`
	URL       *string `json:"url"`
}

type newDraft struct {
	Book   bookJSON    `json:"book"`
	Photos []photoJSON `json:"photos"`
}

type spreadsJSON struct {
	Revision int              `json:"revision"`
	Spreads  []map[string]any `json:"spreads"`
}

// signedIn makes a user and a client that sends their bearer token.
func signedIn(t *testing.T, client *laraveltest.Client) (models.User, *laraveltest.Client) {
	t.Helper()
	user := client.Create(factories.User)
	token, err := actions.IssueToken(client.Context(), user, "test")
	if err != nil {
		t.Fatal(err)
	}

	return user, client.WithToken(token)
}

// picks is Figma 04's 34 photos: 8, 11, 6 and 9 over four December days in Lagos.
func picks(width, height int) []map[string]any {
	var out []map[string]any
	for d, n := range [][2]int{{20, 8}, {24, 11}, {27, 6}, {31, 9}} {
		for i := range n[1] {
			out = append(out, map[string]any{
				"client_ref": fmt.Sprintf("ph_%d_%d", d, i),
				"taken_at":   time.Date(2025, 12, n[0], 10+i, 0, 0, 0, time.FixedZone("", 3600)).Format(time.RFC3339),
				"width":      width,
				"height":     height,
				"location":   map[string]any{"lat": 6.4541, "lng": 3.4347},
			})
		}
	}

	return out
}

func startDraft(t *testing.T, client *laraveltest.Client) newDraft {
	t.Helper()

	return client.PostJSON("/api/v1/books", map[string]any{"photos": picks(4032, 3024)}).
		AssertCreated().JSON[newDraft]()
}
