package feature_test

import (
	"fmt"
	"sync"
	"testing"
	"time"

	"go.laravel.com/model"
	"go.laravel.com/smstest"

	"app/models"
	"app/tests"
)

func TestGuessesSentAllAtOnceStillStopAtFive(t *testing.T) {
	client := tests.New(t)
	texts := smstest.New(client)
	code := sendCode(t, client, texts, phone)
	wrong := "000000"
	if code == wrong {
		wrong = "111111"
	}

	var wg sync.WaitGroup
	statuses := make(chan int, 20)
	for range 20 {
		wg.Go(func() { statuses <- verify(client, phone, wrong).Status })
	}
	wg.Wait()
	close(statuses)
	counted := map[int]int{}
	for s := range statuses {
		counted[s]++
	}
	if counted[422] != 5 || counted[429] != 15 {
		t.Fatalf("20 guesses at once: %v, want 5 checked (422) and 15 refused (429)", counted)
	}
	stored, err := model.Query[models.SignInCode]().WhereEq("contact", phone).First(client.Context())
	if err != nil || stored.Attempts != 5 {
		t.Fatalf("attempts %d (%v), want 5", stored.Attempts, err)
	}
	verify(client, phone, code).AssertTooManyRequests()
}

// A new code resets the guesses, so codes per contact are capped too.
func TestOneContactGetsFiveCodesAnHourAndTenADay(t *testing.T) {
	client := tests.New(t)
	texts := smstest.New(client)
	next := func() { client.Travel(31 * time.Second) }

	for range 5 {
		sendCode(t, client, texts, phone)
		next()
	}
	client.PostJSON("/api/v1/auth/codes", map[string]string{"to": phone}).
		AssertTooManyRequests().AssertSee("a lot of codes")
	client.PostJSON("/api/v1/auth/codes", map[string]string{"to": "+2348120001133"}).AssertStatus(202) // others aren't held up

	client.Travel(time.Hour)
	for range 5 {
		sendCode(t, client, texts, phone)
		next()
	}
	client.Travel(time.Hour)
	client.PostJSON("/api/v1/auth/codes", map[string]string{"to": phone}).AssertTooManyRequests()
	if n := len(texts.Queued()); n != 11 {
		t.Fatalf("%d texts sent, want 11", n)
	}
}

// Every code is a paid text: one network can't spray numbers.
func TestOneNetworkCantTextEveryNumber(t *testing.T) {
	client := tests.New(t)
	smstest.New(client)

	for i := range 30 {
		client.PostJSON("/api/v1/auth/codes", map[string]string{"to": fmt.Sprintf("+23481200020%02d", i)}).AssertStatus(202)
	}
	client.PostJSON("/api/v1/auth/codes", map[string]string{"to": "+2348120002099"}).AssertTooManyRequests()
	client.WithIP("203.0.113.7").PostJSON("/api/v1/auth/codes", map[string]string{"to": "+2348120002099"}).AssertStatus(202)

	for range 60 {
		client.PostJSON("/api/v1/auth/verify", map[string]string{"to": phone, "code": "123456", "device_name": "x"})
	}
	client.PostJSON("/api/v1/auth/verify", map[string]string{"to": phone, "code": "123456", "device_name": "x"}).AssertTooManyRequests()
}

func TestBooksAndOrderAttemptsAreLimited(t *testing.T) {
	client := tests.New(t)
	_, app := signedIn(t, client)

	first := startDraft(t, app)
	for range 18 {
		startDraft(t, app)
	}
	app.PostJSON("/api/v1/books/"+first.Book.ID+"/copies", nil).AssertSuccessful() // copies count too: 20
	app.PostJSON("/api/v1/books", map[string]any{"photos": []any{}}).AssertTooManyRequests()
	app.PostJSON("/api/v1/books/"+first.Book.ID+"/copies", nil).AssertTooManyRequests()
	client.Travel(24 * time.Hour)
	startDraft(t, app)

	for range 20 {
		app.PostJSON("/api/v1/orders", map[string]any{}).AssertUnprocessable()
	}
	app.PostJSON("/api/v1/orders", map[string]any{}).AssertTooManyRequests()
}
