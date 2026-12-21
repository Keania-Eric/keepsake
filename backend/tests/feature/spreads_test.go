package feature_test

import (
	"testing"

	"app/tests"
)

func page(s spreadsJSON, i int, side string) map[string]any {
	return s.Spreads[i][side].(map[string]any)
}

func TestSavingSpreads(t *testing.T) {
	_, client := signedIn(t, tests.New(t))
	draft := startDraft(t, client)
	url := "/api/v1/books/" + draft.Book.ID

	// The app sends back what it loaded (soft flags included) with its edits.
	loaded := client.GetJSON(url + "/spreads").AssertOK().JSON[spreadsJSON]()
	edited := client.GetJSON(url + "/spreads").AssertOK().JSON[spreadsJSON]()
	page(edited, 1, "left")["caption"] = "When Rema came on."
	slot := page(edited, 1, "left")["slots"].([]any)[0].(map[string]any)
	slot["adjust"].(map[string]any)["zoom"] = 3
	edited.Spreads = edited.Spreads[:15]

	saved := client.PutJSON(url+"/spreads", edited).AssertOK().JSON[spreadsJSON]()
	if saved.Revision != 2 || len(saved.Spreads) != 15 || page(saved, 1, "left")["caption"] != "When Rema came on." {
		t.Fatalf("saved: revision %d, %d spreads", saved.Revision, len(saved.Spreads))
	}
	if got := page(saved, 1, "left")["slots"].([]any)[0].(map[string]any); got["soft"] != true {
		t.Fatalf("zoomed photo not soft: %v", got)
	}
	client.GetJSON(url+"/print-check").AssertOK().AssertJSONPath("blurry_count", 1).AssertJSONPath("page_count", 30)
	client.GetJSON("/api/v1/books/current-draft").AssertOK().AssertJSONPath("page_count", 30).AssertJSONPath("revision", 2)

	// Another device saving from revision 1 is refused and changes nothing.
	client.PutJSON(url+"/spreads", loaded).AssertConflict()
	client.GetJSON(url+"/spreads").AssertOK().AssertJSONPath("revision", 2).AssertJSONCount("spreads", 15)
}

func TestSpreadsMustFitTheBook(t *testing.T) {
	client := tests.New(t)
	_, mine := signedIn(t, client)
	_, theirs := signedIn(t, client)
	url := "/api/v1/books/" + startDraft(t, mine).Book.ID
	foreign := startDraft(t, theirs).Photos[0].ID

	bad := mine.GetJSON(url + "/spreads").AssertOK().JSON[spreadsJSON]()
	page(bad, 2, "left")["slots"].([]any)[0].(map[string]any)["photo_id"] = foreign
	mine.PutJSON(url+"/spreads", bad).AssertUnprocessable().AssertInvalid("spreads.2.left.slots.0.photo_id")

	bad = mine.GetJSON(url + "/spreads").AssertOK().JSON[spreadsJSON]()
	page(bad, 3, "right")["layout"] = "grid"
	mine.PutJSON(url+"/spreads", bad).AssertUnprocessable().AssertInvalid("spreads.3.right.slots")

	bad = mine.GetJSON(url + "/spreads").AssertOK().JSON[spreadsJSON]()
	page(bad, 4, "left")["style"] = "comic_sans"
	page(bad, 4, "right")["caption"] = string(make([]byte, 281))
	mine.PutJSON(url+"/spreads", bad).AssertUnprocessable().AssertInvalid("spreads.4.left.style", "spreads.4.right.caption")

	bad = mine.GetJSON(url + "/spreads").AssertOK().JSON[spreadsJSON]()
	bad.Spreads = bad.Spreads[:11]
	mine.PutJSON(url+"/spreads", bad).AssertUnprocessable().AssertInvalid("spreads")

	// An empty "+" slot is allowed.
	ok := mine.GetJSON(url + "/spreads").AssertOK().JSON[spreadsJSON]()
	page(ok, 5, "left")["slots"].([]any)[0] = nil
	mine.PutJSON(url+"/spreads", ok).AssertOK().AssertJSONPath("spreads.5.left.slots.0", nil)
}
