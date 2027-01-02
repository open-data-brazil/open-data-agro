package copernicus

import (
	"context"
	"strings"
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
)

func era5Entry() catalog.RegistryEntry {
	return catalog.RegistryEntry{
		DatasetID: catalog.MustParseDatasetID("copernicus.era5-agroclimate"),
		SourceURL: "https://cds.climate.copernicus.eu/datasets/reanalysis-era5-single-levels",
	}
}

func TestFetchAndFlattenERA5Fixture(t *testing.T) {
	t.Setenv("COPERNICUS_CDS_API_KEY", "")
	entry := era5Entry()
	payload, sourceURL, err := NewClient().FetchERA5AgroclimateSnapshot(context.Background(), entry)
	if err != nil {
		t.Fatalf("FetchERA5AgroclimateSnapshot: %v", err)
	}
	if !strings.Contains(sourceURL, "fixture") || !strings.HasPrefix(sourceURL, entry.SourceURL) {
		t.Fatalf("unexpected source url: %q", sourceURL)
	}
	headers, rows, err := FlattenERA5Agroclimate(entry, payload)
	if err != nil {
		t.Fatalf("FlattenERA5Agroclimate: %v", err)
	}
	if len(headers) != 6 || len(rows) != 2 {
		t.Fatalf("unexpected shape: %d headers, %d rows", len(headers), len(rows))
	}
}

func TestFetchERA5WithKeyFailsLiveStub(t *testing.T) {
	t.Setenv("COPERNICUS_CDS_API_KEY", "test-key")
	if _, _, err := NewClient().FetchERA5AgroclimateSnapshot(context.Background(), era5Entry()); err == nil {
		t.Fatal("expected live CDS stub error when key is configured")
	}
}

func TestFlattenERA5RejectsEmptyRows(t *testing.T) {
	if _, _, err := FlattenERA5Agroclimate(era5Entry(), []byte(`[]`)); err == nil {
		t.Fatal("expected error for empty rows")
	}
}

func TestResolveURL(t *testing.T) {
	t.Parallel()

	if got, err := ResolveURL(era5Entry()); err != nil || got != era5Entry().SourceURL {
		t.Fatalf("ResolveURL: got %q err=%v", got, err)
	}
	if _, err := ResolveURL(catalog.RegistryEntry{DatasetID: catalog.MustParseDatasetID("copernicus.other")}); err == nil {
		t.Fatal("expected unsupported dataset error")
	}
}
