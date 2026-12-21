package paystack

import (
	"crypto/hmac"
	"crypto/sha512"
	"encoding/hex"
	"strconv"
	"testing"
	"time"
)

func sign(t int64, body, secret string) string {
	mac := hmac.New(sha512.New, []byte(secret))
	mac.Write([]byte(strconv.FormatInt(t, 10) + "." + body))
	return hex.EncodeToString(mac.Sum(nil))
}

func TestValidSignature(t *testing.T) {
	now := time.Unix(1_800_000_000, 0)
	at := now.Unix()
	good := sign(at, "{}", "whsec_a")
	for _, c := range []struct {
		name, header string
		want         bool
	}{
		{"one v1", "t=" + strconv.FormatInt(at, 10) + ",v1=whk_1:" + good, true},
		{"any of several v1", "t=" + strconv.FormatInt(at, 10) + ",v1=whk_0:" + sign(at, "{}", "whsec_old") + ", v1=whk_1:" + good, true},
		{"from the future", "t=" + strconv.FormatInt(at+301, 10) + ",v1=whk_1:" + sign(at+301, "{}", "whsec_a"), false},
		{"within tolerance", "t=" + strconv.FormatInt(at-299, 10) + ",v1=whk_1:" + sign(at-299, "{}", "whsec_a"), true},
		{"two t", "t=" + strconv.FormatInt(at, 10) + ",t=1,v1=whk_1:" + good, false},
		{"no key id", "t=" + strconv.FormatInt(at, 10) + ",v1=" + good, false},
		{"empty", "", false},
	} {
		if got := ValidSignature(c.header, []byte("{}"), "whsec_a", now); got != c.want {
			t.Errorf("%s: got %v, want %v", c.name, got, c.want)
		}
	}
	if ValidSignature("t=1,v1=whk_1:"+good, []byte("{}"), "", now) {
		t.Error("an empty secret must never validate")
	}
}
