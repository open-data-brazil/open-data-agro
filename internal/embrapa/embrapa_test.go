package embrapa

import (
	"context"
	"errors"
	"strings"
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
)

func embrapaEntry() catalog.RegistryEntry {
	return catalog.RegistryEntry{DatasetID: catalog.MustParseDatasetID("embrapa.agroapi-agrofit")}
}

func TestFetchAndFlattenAgrofitFixture(t *testing.T) {
	t.Setenv("EMBRAPA_AGROAPI_KEY", "")
	t.Setenv("EMBRAPA_AGROFIT_BULK_PATH", "")
	entry := embrapaEntry()
	payload, sourceURL, err := NewClient().FetchAgroAPIAgrofitSnapshot(context.Background(), entry)
	if err != nil {
		t.Fatalf("FetchAgroAPIAgrofitSnapshot: %v", err)
	}
	if !strings.Contains(sourceURL, "fixture") {
		t.Fatalf("unexpected source url: %q", sourceURL)
	}
	headers, rows, err := FlattenAgroAPIAgrofit(entry, payload)
	if err != nil {
		t.Fatalf("FlattenAgroAPIAgrofit: %v", err)
	}
	if len(headers) != 6 || len(rows) != 2 {
		t.Fatalf("unexpected shape: %d headers, %d rows", len(headers), len(rows))
	}
}

func TestNormalizeAgrofitEnvelope(t *testing.T) {
	t.Parallel()

	rows, err := normalizeAgrofitPayload([]byte(`{"data":[{"numero_registro":"1","marca_comercial":"X"}]}`))
	if err != nil || len(rows) != 1 || rows[0].MarcaComercial != "X" {
		t.Fatalf("normalizeAgrofitPayload: rows=%+v err=%v", rows, err)
	}
	if _, err := normalizeAgrofitPayload([]byte(`{"data":[]}`)); err == nil {
		t.Fatal("expected error for empty envelope")
	}
}

func TestEmbrapaProbeAndResolveURL(t *testing.T) {
	t.Parallel()

	entry := embrapaEntry()
	probe, err := BuildProbeURL(entry)
	if err != nil || !strings.Contains(probe, "agroapi.cnptia.embrapa.br/store/apis/info") {
		t.Fatalf("BuildProbeURL: got %q err=%v", probe, err)
	}
	if accept := ProbeHeaders(entry)["Accept"]; !strings.Contains(accept, "application/json") {
		t.Fatalf("unexpected Accept header: %q", accept)
	}
	if got, err := ResolveURL(entry); err != nil || got != defaultAgrofitAPIURL {
		t.Fatalf("ResolveURL default: got %q err=%v", got, err)
	}
	if _, err := ResolveURL(catalog.RegistryEntry{DatasetID: entry.DatasetID, SourceURL: "https://example.test/api"}); err == nil {
		t.Fatal("expected non-embrapa URL rejection")
	}
}

func TestEmbrapaIsRetryable(t *testing.T) {
	t.Parallel()

	if !isRetryable(errors.New("dial tcp: connection refused")) || !isRetryable(errors.New("unexpected status 503")) {
		t.Fatal("expected retryable errors")
	}
	if isRetryable(errors.New("unexpected status 400")) || isRetryable(nil) {
		t.Fatal("expected non-retryable errors")
	}
}
