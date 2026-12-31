package ingest

import (
	"errors"
	"strings"
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
)

func TestBuildProbeSpecBCB(t *testing.T) {
	t.Parallel()

	spec, err := BuildProbeSpec(catalog.RegistryEntry{
		DatasetID: catalog.MustParseDatasetID("bcb.sgs-ptax-usd-venda"),
		SourceURL: "https://api.bcb.gov.br/dados/serie/bcdata.sgs.1/dados",
		SGSCode:   1,
	})
	if err != nil {
		t.Fatalf("BuildProbeSpec: %v", err)
	}
	if !strings.Contains(spec.URL, "formato=json") {
		t.Fatalf("url missing formato=json: %q", spec.URL)
	}
	if !strings.Contains(spec.URL, "dataInicial=") {
		t.Fatalf("url missing date window: %q", spec.URL)
	}
}

func TestBuildProbeSpecIBGESIDRA(t *testing.T) {
	t.Parallel()

	spec, err := BuildProbeSpec(catalog.RegistryEntry{
		DatasetID:             catalog.MustParseDatasetID("ibge.pam-area-quantidade"),
		SourceURL:             "https://apisidra.ibge.gov.br/values/t/1612",
		SidraTable:            "1612",
		SidraVariables:        []int{109},
		SidraClassification:   "c81",
		SidraCrops:          map[string]int{"soja": 2713},
		PeriodEnd:             2024,
	})
	if err != nil {
		t.Fatalf("BuildProbeSpec: %v", err)
	}
	if spec.URL == "https://apisidra.ibge.gov.br/values/t/1612" {
		t.Fatalf("expected full SIDRA path, got bare table url")
	}
	if !strings.Contains(spec.URL, "/p/2024/") {
		t.Fatalf("url missing year: %q", spec.URL)
	}
}

func TestBuildProbeSpecMDICPOST(t *testing.T) {
	t.Parallel()

	spec, err := BuildProbeSpec(catalog.RegistryEntry{
		DatasetID: catalog.MustParseDatasetID("mdic.comex-exportacao-ncm-mes"),
		SourceURL: "https://api-comexstat.mdic.gov.br/general",
		ComexFlow: "export",
		ComexNCMs: []string{"12019000"},
	})
	if err != nil {
		t.Fatalf("BuildProbeSpec: %v", err)
	}
	if spec.Method != "POST" {
		t.Fatalf("method: got %q want POST", spec.Method)
	}
	if spec.Body == "" {
		t.Fatal("expected POST body")
	}
}

func TestBuildProbeSpecDirectDownload(t *testing.T) {
	t.Parallel()

	direct := "https://dados.agricultura.gov.br/dataset/x/resource/y/download/agrofit.csv"
	spec, err := BuildProbeSpec(catalog.RegistryEntry{
		DatasetID:     catalog.MustParseDatasetID("mapa.agrofit-produtos-tecnicos"),
		SourceURL:     direct,
		CKANPackageID: "ignored-for-probe",
	})
	if err != nil {
		t.Fatalf("BuildProbeSpec: %v", err)
	}
	if spec.URL != direct {
		t.Fatalf("url: got %q want direct download", spec.URL)
	}
}

func TestBuildProbeSpecINMETYear(t *testing.T) {
	t.Parallel()

	spec, err := BuildProbeSpec(catalog.RegistryEntry{
		DatasetID: catalog.MustParseDatasetID("inmet.bdmep-diario"),
		SourceURL: "https://portal.inmet.gov.br/uploads/dadoshistoricos/{year}.zip",
	})
	if err != nil {
		t.Fatalf("BuildProbeSpec: %v", err)
	}
	if strings.Contains(spec.URL, "{year}") {
		t.Fatalf("year placeholder not substituted: %q", spec.URL)
	}
	if !strings.HasSuffix(spec.URL, ".zip") {
		t.Fatalf("expected zip url: %q", spec.URL)
	}
}

func TestBuildProbeSpecEIARequiresAPIKey(t *testing.T) {
	t.Setenv("EIA_API_KEY", "")

	_, err := BuildProbeSpec(catalog.RegistryEntry{
		DatasetID: catalog.MustParseDatasetID("eia.petroleum-prices"),
		SourceURL: "https://api.eia.gov/v2/petroleum/pri/spt/data",
	})
	if !errors.Is(err, ErrProbeSkipped) {
		t.Fatalf("expected ErrProbeSkipped, got %v", err)
	}
}

func TestBuildProbeSpecEIAAppendsAPIKey(t *testing.T) {
	t.Setenv("EIA_API_KEY", "test-key")

	spec, err := BuildProbeSpec(catalog.RegistryEntry{
		DatasetID: catalog.MustParseDatasetID("eia.petroleum-prices"),
		SourceURL: "https://api.eia.gov/v2/petroleum/pri/spt/data",
	})
	if err != nil {
		t.Fatalf("BuildProbeSpec: %v", err)
	}
	if !strings.Contains(spec.URL, "api_key=test-key") {
		t.Fatalf("expected api_key in url, got %q", spec.URL)
	}
}

func TestBuildProbeSpecIBAMADirectResources(t *testing.T) {
	t.Parallel()

	cases := []struct {
		id  string
		url string
	}{
		{
			id:  "ibama.licencas-ambientais",
			url: "https://stibamadadosabertosprd.blob.core.windows.net/dados-abertos/dados/SISLIC/sislic-licencas.csv",
		},
		{
			id:  "ibama.autos-infracao",
			url: "https://stibamadadosabertosprd.blob.core.windows.net/dados-abertos/dados/SIFISC/auto_infracao/auto_infracao/auto_infracao_csv.zip",
		},
	}
	for _, tc := range cases {
		spec, err := BuildProbeSpec(catalog.RegistryEntry{
			DatasetID: catalog.MustParseDatasetID(tc.id),
			SourceURL: tc.url,
		})
		if err != nil {
			t.Fatalf("BuildProbeSpec(%s): %v", tc.id, err)
		}
		if spec.URL != tc.url {
			t.Fatalf("%s url: got %q want direct resource %q", tc.id, spec.URL, tc.url)
		}
		if got := spec.Headers["Accept"]; got != "*/*" {
			t.Fatalf("%s accept: got %q want */*", tc.id, got)
		}
	}
}

func TestBuildProbeSpecCEPEOfficialWithMirrorFallback(t *testing.T) {
	t.Parallel()

	const portal = "https://www.cepea.org.br/br/indicador/soja.aspx"
	spec, err := BuildProbeSpec(catalog.RegistryEntry{
		DatasetID:       catalog.MustParseDatasetID("cepea.soja-paranagua"),
		SourceURL:       portal,
		SourcePortalURL: portal,
	})
	if err != nil {
		t.Fatalf("BuildProbeSpec: %v", err)
	}
	if spec.URL != portal {
		t.Fatalf("url: got %q want official portal %q", spec.URL, portal)
	}
	wantMirror := "https://www.noticiasagricolas.com.br/cotacoes/soja/soja-indicador-cepea-esalq-porto-paranagua"
	if len(spec.FallbackURLs) != 1 || spec.FallbackURLs[0] != wantMirror {
		t.Fatalf("fallback urls: got %v want [%s]", spec.FallbackURLs, wantMirror)
	}
}

func TestBuildProbeSpecWTORequiresAPIKey(t *testing.T) {
	t.Setenv("WTO_API_KEY", "")

	_, err := BuildProbeSpec(catalog.RegistryEntry{
		DatasetID: catalog.MustParseDatasetID("wto.its-trade-statistics"),
		SourceURL: "https://api.wto.org/timeseries/v1/data",
	})
	if !errors.Is(err, ErrProbeSkipped) {
		t.Fatalf("expected ErrProbeSkipped, got %v", err)
	}
}
