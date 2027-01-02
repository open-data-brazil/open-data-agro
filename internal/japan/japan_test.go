package japan

import (
	"context"
	"strings"
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
)

func japanEntry() catalog.RegistryEntry {
	return catalog.RegistryEntry{DatasetID: catalog.MustParseDatasetID("japan.maff-ag-trade")}
}

func TestFetchAndFlattenMAFFFixture(t *testing.T) {
	t.Setenv("MAFF_BULK_PATH", "")
	entry := japanEntry()
	payload, sourceURL, err := NewClient().FetchMAFFAgTradeSnapshot(context.Background(), entry)
	if err != nil {
		t.Fatalf("FetchMAFFAgTradeSnapshot: %v", err)
	}
	if !strings.Contains(sourceURL, "fixture") {
		t.Fatalf("unexpected source url: %q", sourceURL)
	}
	headers, rows, err := FlattenMAFFAgTrade(entry, payload)
	if err != nil {
		t.Fatalf("FlattenMAFFAgTrade: %v", err)
	}
	if len(headers) != 5 || len(rows) != 2 {
		t.Fatalf("unexpected shape: %d headers, %d rows", len(headers), len(rows))
	}
}

func TestFlattenMAFFRejectsEmptyRows(t *testing.T) {
	if _, _, err := FlattenMAFFAgTrade(japanEntry(), []byte(`[]`)); err == nil {
		t.Fatal("expected error for empty rows")
	}
}

func TestResolveURLJapan(t *testing.T) {
	t.Parallel()

	if got, err := ResolveURL(japanEntry()); err != nil || !strings.Contains(got, "maff.go.jp") {
		t.Fatalf("ResolveURL default: got %q err=%v", got, err)
	}
	if _, err := ResolveURL(catalog.RegistryEntry{DatasetID: catalog.MustParseDatasetID("japan.other")}); err == nil {
		t.Fatal("expected unsupported dataset error")
	}
}
