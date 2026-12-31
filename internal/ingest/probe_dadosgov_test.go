package ingest

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
	"github.com/open-data-brazil/open-data-agro/internal/sourceprobe"
)

func stubDadosGovBrEndpoints(t *testing.T, serverURL string) {
	t.Helper()
	origDataset := dadosGovBrDatasetURL
	origPreview := dadosGovBrPreviewURL
	origPortal := dadosGovBrPortalURL
	dadosGovBrDatasetURL = serverURL + "/api/publico/conjuntos-dados/"
	dadosGovBrPreviewURL = serverURL + "/api/publico/recurso/preview"
	dadosGovBrPortalURL = serverURL + "/dados/conjuntos-dados/"
	t.Cleanup(func() {
		dadosGovBrDatasetURL = origDataset
		dadosGovBrPreviewURL = origPreview
		dadosGovBrPortalURL = origPortal
	})
}

func dadosGovBrDatasetFixture() map[string]any {
	return map[string]any{
		"name":         "condicoes-do-pavimento1",
		"dadosAbertos": true,
		"resources": []map[string]any{
			{
				"id":                "old",
				"format":            "CSV",
				"name":              "Condições Do Pavimento Levantamentos Outubro/2026",
				"url":               "https://servicos.dnit.gov.br/old.csv",
				"last_modified":     "2026-11-13T13:47:03",
				"metadata_modified": "01/12/2026 10:00:00",
			},
			{
				"id":                "new",
				"format":            "CSV",
				"name":              "Condições Do Pavimento Levantamentos Novembro/2026",
				"url":               "https://servicos.dnit.gov.br/new.csv",
				"last_modified":     "2026-12-09T18:33:48",
				"metadata_modified": "30/12/2026 02:56:25",
			},
			{
				"id":                "doc",
				"format":            "PDF",
				"name":              "Dicionário de Dados",
				"url":               "https://servicos.dnit.gov.br/dicionario.pdf",
				"last_modified":     "2026-12-10T00:00:00",
				"metadata_modified": "10/12/2026 00:00:00",
			},
		},
	}
}

func TestProbeDadosGovBrPreviewOK(t *testing.T) {
	const slug = "condicoes-do-pavimento1"
	const preview = "\"id_malha\";\"UF\"\n\"19110\";\"RR\"\n"
	mux := http.NewServeMux()
	mux.HandleFunc("/api/publico/conjuntos-dados/"+slug, func(w http.ResponseWriter, r *http.Request) {
		if got := r.Header.Get("sec-fetch-site"); got != "same-origin" {
			t.Errorf("sec-fetch-site: got %q", got)
		}
		if !strings.Contains(r.Header.Get("Referer"), slug) {
			t.Errorf("referer missing slug: %q", r.Header.Get("Referer"))
		}
		_ = json.NewEncoder(w).Encode(dadosGovBrDatasetFixture())
	})
	mux.HandleFunc("/api/publico/recurso/preview", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			t.Errorf("preview method: got %s", r.Method)
		}
		var payload map[string]any
		if err := json.NewDecoder(r.Body).Decode(&payload); err != nil {
			t.Errorf("decode preview payload: %v", err)
			return
		}
		if payload["id"] != "new" {
			t.Errorf("preview resource: got %v want newest matching CSV", payload["id"])
		}
		if payload["metadata_modified"] != "2026-12-30T02:56:25.000Z" {
			t.Errorf("metadata_modified: got %v", payload["metadata_modified"])
		}
		w.Header().Set("Content-Type", "text/plain; charset=UTF-8")
		_, _ = w.Write([]byte(preview))
	})
	server := httptest.NewServer(mux)
	defer server.Close()
	stubDadosGovBrEndpoints(t, server.URL)

	entry := catalog.RegistryEntry{
		DatasetID:                catalog.MustParseDatasetID("dnit.condicoes-conservacao-rodovias"),
		CKANResourceFormat:       "CSV",
		CKANResourceNameContains: "Pavimento Levantamentos",
		DadosGovBrSlug:           slug,
	}
	probe, err := probeDadosGovBr(context.Background(), entry)
	if err != nil {
		t.Fatalf("probeDadosGovBr: %v", err)
	}
	if probe.Status != sourceprobe.ProbeOK {
		t.Fatalf("status: got %s want %s (error=%s)", probe.Status, sourceprobe.ProbeOK, probe.Error)
	}
	if wantURL := server.URL + "/api/publico/conjuntos-dados/" + slug; probe.URL != wantURL {
		t.Fatalf("url: got %q want %q", probe.URL, wantURL)
	}
	sum := sha256.Sum256([]byte(preview))
	if probe.SampleSHA256 != hex.EncodeToString(sum[:]) {
		t.Fatalf("sample hash mismatch")
	}
	if probe.SampleBytes != len(preview) {
		t.Fatalf("sample bytes: got %d want %d", probe.SampleBytes, len(preview))
	}
	if probe.LastModified != "2026-12-09T18:33:48" {
		t.Fatalf("last modified: got %q", probe.LastModified)
	}
}

func TestProbeDadosGovBrPreviewUnavailableIsMetadataOnly(t *testing.T) {
	const slug = "praca-de-pedagio"
	mux := http.NewServeMux()
	mux.HandleFunc("/api/publico/conjuntos-dados/"+slug, func(w http.ResponseWriter, _ *http.Request) {
		_ = json.NewEncoder(w).Encode(map[string]any{
			"name": slug,
			"resources": []map[string]any{{
				"id":                "csv-1",
				"format":            "CSV",
				"name":              "Dados dos Praças de Pedágio",
				"url":               "https://dados.antt.gov.br/dataset/x/resource/y/download/pracas.csv",
				"last_modified":     "2026-11-03T18:07:51",
				"metadata_modified": "25/12/2026 02:31:12",
			}},
		})
	})
	mux.HandleFunc("/api/publico/recurso/preview", func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusUnprocessableEntity)
		_, _ = w.Write([]byte(`{"erro":"Recurso indisponível"}`))
	})
	server := httptest.NewServer(mux)
	defer server.Close()
	stubDadosGovBrEndpoints(t, server.URL)

	entry := catalog.RegistryEntry{
		DatasetID:          catalog.MustParseDatasetID("antt.pracas-pedagio"),
		CKANResourceFormat: "CSV",
		DadosGovBrSlug:     slug,
	}
	probe, err := probeDadosGovBr(context.Background(), entry)
	if err != nil {
		t.Fatalf("probeDadosGovBr: %v", err)
	}
	if probe.Status != sourceprobe.ProbeMetadataOnly {
		t.Fatalf("status: got %s want %s", probe.Status, sourceprobe.ProbeMetadataOnly)
	}
	if !strings.Contains(probe.Error, "422") {
		t.Fatalf("error: got %q want status 422 detail", probe.Error)
	}
	if probe.LastModified != "2026-11-03T18:07:51" {
		t.Fatalf("last modified: got %q", probe.LastModified)
	}
	if probe.SampleSHA256 == "" {
		t.Fatal("expected metadata fingerprint hash")
	}
}

func TestProbeDatasetMetadataOnlyIsOverallOK(t *testing.T) {
	slug := "praca-de-pedagio"
	mux := http.NewServeMux()
	mux.HandleFunc("/api/publico/conjuntos-dados/"+slug, func(w http.ResponseWriter, _ *http.Request) {
		_ = json.NewEncoder(w).Encode(map[string]any{
			"name": slug,
			"resources": []map[string]any{{
				"id":                "csv-1",
				"format":            "CSV",
				"name":              "Dados dos Praças de Pedágio",
				"url":               "https://dados.antt.gov.br/dataset/x/resource/y/download/pracas.csv",
				"last_modified":     "2026-11-03T18:07:51",
				"metadata_modified": "25/12/2026 02:31:12",
			}},
		})
	})
	mux.HandleFunc("/api/publico/recurso/preview", func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusUnprocessableEntity)
	})
	server := httptest.NewServer(mux)
	defer server.Close()
	stubDadosGovBrEndpoints(t, server.URL)

	entry := catalog.RegistryEntry{
		DatasetID:          catalog.MustParseDatasetID("antt.pracas-pedagio"),
		CKANResourceFormat: "CSV",
		DadosGovBrSlug:     slug,
	}
	outcome := probeDataset(context.Background(), sourceprobe.NewClient(), entry)
	if !outcome.OverallOK {
		t.Fatalf("expected metadata-only fallback outcome to be overall OK: %+v", outcome)
	}
	if len(outcome.Endpoints) != 1 || outcome.Endpoints[0].Status != sourceprobe.ProbeMetadataOnly {
		t.Fatalf("unexpected endpoints: %+v", outcome.Endpoints)
	}
}

func TestProbeCatalogEntryUsesDadosGovBrFallback(t *testing.T) {
	const slug = "praca-de-pedagio"
	const preview = "\"praca\";\"rodovia\"\n\"1\";\"BR-101\"\n"
	mux := http.NewServeMux()
	mux.HandleFunc("/api/publico/conjuntos-dados/"+slug, func(w http.ResponseWriter, _ *http.Request) {
		_ = json.NewEncoder(w).Encode(map[string]any{
			"name": slug,
			"resources": []map[string]any{{
				"id":                "csv-1",
				"format":            "CSV",
				"name":              "Dados dos Praças de Pedágio",
				"url":               "https://dados.antt.gov.br/dataset/x/resource/y/download/pracas.csv",
				"last_modified":     "2026-11-03T18:07:51",
				"metadata_modified": "25/12/2026 02:31:12",
			}},
		})
	})
	mux.HandleFunc("/api/publico/recurso/preview", func(w http.ResponseWriter, _ *http.Request) {
		_, _ = w.Write([]byte(preview))
	})
	server := httptest.NewServer(mux)
	defer server.Close()
	stubDadosGovBrEndpoints(t, server.URL)

	entry := catalog.RegistryEntry{
		DatasetID:          catalog.MustParseDatasetID("antt.pracas-pedagio"),
		CKANResourceFormat: "CSV",
		DadosGovBrSlug:     slug,
	}
	probe := ProbeCatalogEntry(context.Background(), sourceprobe.NewClient(), entry)
	if probe.Status != sourceprobe.ProbeOK {
		t.Fatalf("status: got %s want %s (error=%s)", probe.Status, sourceprobe.ProbeOK, probe.Error)
	}
	if probe.SampleBytes != len(preview) {
		t.Fatalf("sample bytes: got %d want %d", probe.SampleBytes, len(preview))
	}
}

func TestSelectDadosGovBrResourceNoMatch(t *testing.T) {
	dataset := &dadosGovBrDataset{
		Resources: []json.RawMessage{
			json.RawMessage(`{"format":"PDF","name":"Dicionário","url":"https://example.test/doc.pdf"}`),
		},
	}
	entry := catalog.RegistryEntry{CKANResourceFormat: "CSV"}
	if _, _, ok := selectDadosGovBrResource(dataset, entry); ok {
		t.Fatal("expected no matching resource")
	}
}
