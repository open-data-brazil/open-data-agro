package antaq

import (
	"context"
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
)

func TestResolveURL(t *testing.T) {
	t.Parallel()

	entry := catalog.RegistryEntry{
		DatasetID: catalog.MustParseDatasetID("antaq.movimentacao-carga-portuaria"),
		SourceURL: "https://web3.antaq.gov.br/ea/tbmercantearquivos.zip",
	}
	got, err := ResolveURL(entry)
	if err != nil {
		t.Fatalf("ResolveURL: %v", err)
	}
	if got != entry.SourceURL {
		t.Fatalf("ResolveURL: got %q want %q", got, entry.SourceURL)
	}
	if _, err := ResolveURL(catalog.RegistryEntry{DatasetID: entry.DatasetID}); err == nil {
		t.Fatal("expected error for empty source_url")
	}
	if _, err := ResolveURL(catalog.RegistryEntry{DatasetID: entry.DatasetID, SourceURL: "https://example.test/file.zip"}); err == nil {
		t.Fatal("expected error for non-gov.br source_url")
	}
}

func TestIsRetryable(t *testing.T) {
	t.Parallel()

	for _, err := range []error{
		errors.New("dial tcp: i/o timeout"),
		errors.New("connection reset by peer"),
		errors.New("connect: connection refused"),
		errors.New("unexpected status 503"),
	} {
		if !isRetryable(err) {
			t.Errorf("expected retryable: %v", err)
		}
	}
	for _, err := range []error{nil, errors.New("unexpected status 404")} {
		if isRetryable(err) {
			t.Errorf("expected non-retryable: %v", err)
		}
	}
}

func TestDownload(t *testing.T) {
	t.Parallel()

	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Header.Get("User-Agent") != userAgent {
			t.Errorf("unexpected user agent %q", r.Header.Get("User-Agent"))
		}
		w.Header().Set("Content-Type", "application/zip")
		w.Header().Set("Last-Modified", "Mon, 01 Jan 2024 00:00:00 GMT")
		_, _ = w.Write([]byte("zip-bytes"))
	}))
	defer server.Close()

	result, err := NewClient().Download(context.Background(), server.URL)
	if err != nil {
		t.Fatalf("Download: %v", err)
	}
	if string(result.Body) != "zip-bytes" || result.ContentLength != int64(len("zip-bytes")) {
		t.Fatalf("unexpected download result: %+v", result)
	}
	if result.ContentType != "application/zip" || result.LastModified == "" {
		t.Fatalf("missing metadata: %+v", result)
	}
}
