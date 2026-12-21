package tests

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"go.laravel.com/webtest"
)

// Recorder saves responses for openapi/check.py --responses when CONTRACT_OUT names a directory...
type Recorder struct {
	t       *testing.T
	records []map[string]any
}

func Contract(t *testing.T) *Recorder {
	rec := &Recorder{t: t}
	t.Cleanup(rec.flush)

	return rec
}

// Record notes res as an answer to the spec operation op and returns it for chaining...
func (rec *Recorder) Record(op string, res *webtest.Response) *webtest.Response {
	var body any
	if strings.TrimSpace(res.Body) != "" {
		if err := json.Unmarshal([]byte(res.Body), &body); err != nil {
			rec.t.Errorf("%s %d: body is not JSON: %v", op, res.Status, err)
		}
	}
	rec.records = append(rec.records, map[string]any{
		"operation":    op,
		"status":       res.Status,
		"content_type": res.Header.Get("Content-Type"),
		"retry_after":  res.Header.Get("Retry-After"),
		"body":         body,
	})

	return res
}

func (rec *Recorder) flush() {
	dir := os.Getenv("CONTRACT_OUT")
	if dir == "" || rec.t.Failed() {
		return
	}

	var lines []byte
	for _, r := range rec.records {
		line, err := json.Marshal(r)
		if err != nil {
			rec.t.Error(err)
			return
		}
		lines = append(append(lines, line...), '\n')
	}
	if err := os.MkdirAll(dir, 0o755); err != nil {
		rec.t.Error(err)
		return
	}
	name := strings.NewReplacer("/", "_", " ", "_").Replace(rec.t.Name()) + ".jsonl"
	if err := os.WriteFile(filepath.Join(dir, name), lines, 0o644); err != nil {
		rec.t.Error(err)
	}
}
