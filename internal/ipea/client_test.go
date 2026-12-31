package ipea

import (
	"strings"
	"testing"
)

func TestBuildSeriesURLUsesHTTPS(t *testing.T) {
	got := buildSeriesURL("ADH_P_AGRO_RUR")
	want := "https://www.ipeadata.gov.br/api/odata4/ValoresSerie(SERCODIGO='ADH_P_AGRO_RUR')"
	if got != want {
		t.Fatalf("buildSeriesURL: got %q want %q", got, want)
	}
	if !strings.HasPrefix(got, "https://") {
		t.Fatalf("expected HTTPS OData URL, got %q", got)
	}
}
