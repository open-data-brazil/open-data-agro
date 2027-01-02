package wto

import (
	"context"
	"strings"
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
)

func wtoEntry() catalog.RegistryEntry {
	return catalog.RegistryEntry{DatasetID: catalog.MustParseDatasetID("wto.its-trade-statistics")}
}

func TestFetchAndFlattenITSFallbackFixture(t *testing.T) {
	t.Setenv("WTO_API_KEY", "")
	entry := wtoEntry()
	payload, sourceURL, err := NewClient().FetchITSTradeSnapshot(context.Background(), entry)
	if err != nil {
		t.Fatalf("FetchITSTradeSnapshot: %v", err)
	}
	if !strings.Contains(sourceURL, "fixture:wto.its-trade-statistics") {
		t.Fatalf("unexpected source url: %q", sourceURL)
	}
	headers, rows, err := FlattenITSTrade(entry, payload)
	if err != nil {
		t.Fatalf("FlattenITSTrade: %v", err)
	}
	if len(headers) != 8 || len(rows) != 2 {
		t.Fatalf("unexpected shape: %d headers, %d rows", len(headers), len(rows))
	}
}

func TestBuildProbeRequestRequiresKey(t *testing.T) {
	t.Setenv("WTO_API_KEY", "")
	if _, _, err := BuildProbeRequest(wtoEntry()); err == nil {
		t.Fatal("expected missing key error")
	}
	t.Setenv("WTO_API_KEY", "test-key")
	url, headers, err := BuildProbeRequest(wtoEntry())
	if err != nil {
		t.Fatalf("BuildProbeRequest: %v", err)
	}
	if !strings.Contains(url, "i=HS_P_0070") {
		t.Fatalf("unexpected probe url: %q", url)
	}
	if headers["Ocp-Apim-Subscription-Key"] != "test-key" {
		t.Fatalf("unexpected subscription header: %v", headers)
	}
}

func TestResolveURLWTO(t *testing.T) {
	t.Parallel()

	if got, err := ResolveURL(wtoEntry()); err != nil || got != defaultWTOAPIURL {
		t.Fatalf("ResolveURL default: got %q err=%v", got, err)
	}
	if _, err := ResolveURL(catalog.RegistryEntry{DatasetID: catalog.MustParseDatasetID("wto.other")}); err == nil {
		t.Fatal("expected unsupported dataset error")
	}
}

func TestParseWTOJSONEnvelopeAndArray(t *testing.T) {
	t.Parallel()

	rows, err := parseWTOJSON([]byte(`{"data":[{"reporter_code":"840","period":"2023"}]}`))
	if err != nil || len(rows) != 1 || rows[0].ReporterCode != "840" {
		t.Fatalf("parseWTOJSON envelope: rows=%+v err=%v", rows, err)
	}
	rows, err = parseWTOJSON([]byte(`[{"reporter_code":"76","period":"2023"}]`))
	if err != nil || len(rows) != 1 || rows[0].ReporterCode != "76" {
		t.Fatalf("parseWTOJSON array: rows=%+v err=%v", rows, err)
	}
	if _, err := parseWTOJSON([]byte(`not-json`)); err == nil {
		t.Fatal("expected parse error")
	}
}
