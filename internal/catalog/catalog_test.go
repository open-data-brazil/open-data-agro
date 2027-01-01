package catalog

import (
	"path/filepath"
	"strings"
	"testing"
	"time"
)

func TestParseDatasetID(t *testing.T) {
	t.Parallel()

	valid := []string{
		"conab.estimativa-graos",
		"conab.precos-agropecuarios-mensal-municipio",
		"oecd-fao.ag-outlook",
	}
	for _, id := range valid {
		if _, err := ParseDatasetID(id); err != nil {
			t.Fatalf("expected valid ID %q: %v", id, err)
		}
	}

	invalid := []string{"", "CONAB.foo", "conab", "conab.", ".foo.bar"}
	for _, id := range invalid {
		if _, err := ParseDatasetID(id); err == nil {
			t.Fatalf("expected invalid ID %q", id)
		}
	}
}

func TestLoadRegistryFromConabYAML(t *testing.T) {
	t.Parallel()

	root, err := repoRoot()
	if err != nil {
		t.Fatalf("repo root: %v", err)
	}

	reg, err := LoadRegistryFrom(root + "/configs/catalog")
	if err != nil {
		t.Fatalf("load registry: %v", err)
	}

	entry, ok := reg.Get("conab.estimativa-graos")
	if !ok {
		t.Fatal("expected conab.estimativa-graos in registry")
	}
	if entry.Format != FormatTXT {
		t.Fatalf("format: got %q want %q", entry.Format, FormatTXT)
	}
	if entry.Delimiter != ";" {
		t.Fatalf("delimiter: got %q want %q", entry.Delimiter, ";")
	}
	if entry.DiscoveredAt.IsZero() {
		t.Fatal("expected discovered_at to be set")
	}
	if entry.DiscoveredAt.UTC() != time.Date(2026, 6, 25, 0, 0, 0, 0, time.UTC) {
		t.Fatalf("discovered_at: got %v", entry.DiscoveredAt.UTC())
	}

	ids := reg.ListIDs()
	if len(ids) < 20 {
		t.Fatalf("expected at least 20 CONAB datasets, got %d", len(ids))
	}
}

func TestCatalogDadosGovBrSlugs(t *testing.T) {
	t.Parallel()

	root, err := repoRoot()
	if err != nil {
		t.Fatalf("repo root: %v", err)
	}
	reg, err := LoadRegistryFrom(filepath.Join(root, "configs", "catalog"))
	if err != nil {
		t.Fatalf("load registry: %v", err)
	}

	expected := map[string]string{
		"aneel.tarifas-energia":                "bandeiras-tarifarias",
		"antt.pracas-pedagio":                  "praca-de-pedagio",
		"antt.receita-por-praca":               "receita-por-praca",
		"antt.volume-trafego-pedagio":          "volume-trafego-praca-pedagio",
		"bndes.desembolsos-linhas-agro":        "desembolsos1",
		"bndes.financiamento-agro":             "desembolsos1",
		"dnit.condicoes-conservacao-rodovias":  "condicoes-do-pavimento1",
		"dnit.snv-rodovias-federais":           "jurisdicao-de-vias1",
		"transportes.mtr-bit-malha-rodoviaria": "jurisdicao-de-vias1",
	}
	got := make(map[string]string)
	for _, entry := range reg.Entries() {
		slug := entry.DadosGovBrSlug
		if slug == "" {
			continue
		}
		if entry.CKANPackageID == "" {
			t.Errorf("%s: dados_gov_br_slug requires ckan_package_id", entry.DatasetID)
		}
		if strings.TrimSpace(slug) != slug || strings.ContainsAny(slug, " /?#") {
			t.Errorf("%s: invalid dados_gov_br_slug %q", entry.DatasetID, slug)
		}
		got[entry.DatasetID.String()] = slug
	}
	if len(got) != len(expected) {
		t.Fatalf("dados_gov_br_slug entries: got %d (%v) want %d", len(got), got, len(expected))
	}
	for id, want := range expected {
		if got[id] != want {
			t.Errorf("%s: dados_gov_br_slug got %q want %q", id, got[id], want)
		}
	}
}

func TestRegistryRequireUnknown(t *testing.T) {
	t.Parallel()

	reg := NewRegistry(nil)
	if _, err := reg.Require("conab.missing"); err == nil {
		t.Fatal("expected error for unknown dataset")
	}
}
