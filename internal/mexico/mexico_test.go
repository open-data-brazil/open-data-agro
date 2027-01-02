package mexico

import (
	"context"
	"strings"
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
)

func mexicoEntry() catalog.RegistryEntry {
	return catalog.RegistryEntry{DatasetID: catalog.MustParseDatasetID("mexico.siap-produccion-agricola")}
}

func TestFetchAndFlattenSIAPFixture(t *testing.T) {
	t.Setenv("SIAP_BULK_PATH", "")
	entry := mexicoEntry()
	payload, sourceURL, err := NewClient().FetchSIAPProduccionSnapshot(context.Background(), entry)
	if err != nil {
		t.Fatalf("FetchSIAPProduccionSnapshot: %v", err)
	}
	if !strings.Contains(sourceURL, "fixture") {
		t.Fatalf("unexpected source url: %q", sourceURL)
	}
	headers, rows, err := FlattenSIAPProduccion(entry, payload)
	if err != nil {
		t.Fatalf("FlattenSIAPProduccion: %v", err)
	}
	if len(headers) != 5 || len(rows) != 2 {
		t.Fatalf("unexpected shape: %d headers, %d rows", len(headers), len(rows))
	}
}

func TestFlattenSIAPRejectsEmptyRows(t *testing.T) {
	if _, _, err := FlattenSIAPProduccion(mexicoEntry(), []byte(`[]`)); err == nil {
		t.Fatal("expected error for empty rows")
	}
}

func TestResolveURLMexico(t *testing.T) {
	t.Parallel()

	if got, err := ResolveURL(mexicoEntry()); err != nil || !strings.Contains(got, "gob.mx/siap") {
		t.Fatalf("ResolveURL default: got %q err=%v", got, err)
	}
	if _, err := ResolveURL(catalog.RegistryEntry{DatasetID: catalog.MustParseDatasetID("mexico.other")}); err == nil {
		t.Fatal("expected unsupported dataset error")
	}
}
