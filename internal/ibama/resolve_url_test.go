package ibama

import (
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
)

func TestResolveURLSISFOGO(t *testing.T) {
	t.Parallel()

	want := "https://stibamadadosabertosprd.blob.core.windows.net/dados-abertos/dados/SISFOGO_ROI/sisfogo_roi.csv"
	got, err := ResolveURL(catalog.RegistryEntry{
		DatasetID: catalog.MustParseDatasetID("ibama.sisfogo-incendios"),
	})
	if err != nil {
		t.Fatalf("ResolveURL: %v", err)
	}
	if got != want {
		t.Fatalf("ResolveURL: got %q want %q", got, want)
	}
}

func TestBuildProbeURLUsesDirectResource(t *testing.T) {
	t.Parallel()

	const direct = "https://stibamadadosabertosprd.blob.core.windows.net/dados-abertos/dados/SISLIC/sislic-licencas.csv"
	entry := catalog.RegistryEntry{
		DatasetID: catalog.MustParseDatasetID("ibama.licencas-ambientais"),
		SourceURL: direct,
	}
	got, err := BuildProbeURL(entry)
	if err != nil {
		t.Fatalf("BuildProbeURL: %v", err)
	}
	if got != direct {
		t.Fatalf("BuildProbeURL: got %q want %q", got, direct)
	}
	if accept := ProbeHeaders(entry)["Accept"]; accept != "*/*" {
		t.Fatalf("ProbeHeaders Accept: got %q want */*", accept)
	}
}
