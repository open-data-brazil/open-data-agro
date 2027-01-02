package alerts

import (
	"context"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestNotifyDispatchesWebhook(t *testing.T) {
	var method, contentType, body string
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		method = r.Method
		contentType = r.Header.Get("Content-Type")
		raw, _ := io.ReadAll(r.Body)
		body = string(raw)
		w.WriteHeader(http.StatusNoContent)
	}))
	defer server.Close()

	New(server.URL).Notify(context.Background(), slog.LevelWarn, "dataset failed", "dataset", "conab.test")
	if method != http.MethodPost {
		t.Fatalf("method: got %q want POST", method)
	}
	if contentType != "text/plain" {
		t.Fatalf("content-type: got %q want text/plain", contentType)
	}
	if body != "dataset failed" {
		t.Fatalf("body: got %q want dataset failed", body)
	}
}

func TestNotifyEmptyWebhookAndServerErrorAreNonFatal(t *testing.T) {
	New("   ").Notify(context.Background(), slog.LevelInfo, "noop")

	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusInternalServerError)
	}))
	defer server.Close()
	New(server.URL).Notify(context.Background(), slog.LevelError, "delivery fails")
}
