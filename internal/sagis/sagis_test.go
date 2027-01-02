package sagis

import (
	"context"
	"strings"
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
)

func sagisEntry() catalog.RegistryEntry {
	return catalog.RegistryEntry{DatasetID: catalog.MustParseDatasetID("sagis.grain-supply-statistics")}
}

func TestFetchAndFlattenGrainSupplyFixture(t *testing.T) {
	t.Setenv("SAGIS_BULK_PATH", "")
	entry := sagisEntry()
	payload, sourceURL, err := NewClient().FetchGrainSupplySnapshot(context.Background(), entry)
	if err != nil {
		t.Fatalf("FetchGrainSupplySnapshot: %v", err)
	}
	if !strings.Contains(sourceURL, "fixture") {
		t.Fatalf("unexpected source url: %q", sourceURL)
	}
	headers, rows, err := FlattenGrainSupply(entry, payload)
	if err != nil {
		t.Fatalf("FlattenGrainSupply: %v", err)
	}
	if len(headers) != 6 || len(rows) != 2 {
		t.Fatalf("unexpected shape: %d headers, %d rows", len(headers), len(rows))
	}
}

func TestFlattenGrainSupplyRejectsInvalidJSON(t *testing.T) {
	if _, _, err := FlattenGrainSupply(sagisEntry(), []byte(`not-json`)); err == nil {
		t.Fatal("expected parse error")
	}
}

func TestResolveURLSAGIS(t *testing.T) {
	t.Parallel()

	if got, err := ResolveURL(sagisEntry()); err != nil || !strings.Contains(got, "sagis.org.za") {
		t.Fatalf("ResolveURL default: got %q err=%v", got, err)
	}
	if _, err := ResolveURL(catalog.RegistryEntry{DatasetID: catalog.MustParseDatasetID("sagis.other")}); err == nil {
		t.Fatal("expected unsupported dataset error")
	}
}
