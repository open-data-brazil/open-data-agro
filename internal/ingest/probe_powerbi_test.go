package ingest

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"net/url"
	"strings"
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/sourceprobe"
)

type powerBITestTransport struct {
	target *url.URL
}

func (t powerBITestTransport) RoundTrip(req *http.Request) (*http.Response, error) {
	clone := req.Clone(req.Context())
	clone.URL.Scheme = t.target.Scheme
	clone.URL.Host = t.target.Host
	clone.Host = t.target.Host
	return http.DefaultTransport.RoundTrip(clone)
}

func TestProbePowerBIDashboardOK(t *testing.T) {
	const reportID = "875d1c05-ea1b-4214-a116-0cf312b2b76b"
	token := base64.RawURLEncoding.EncodeToString([]byte(`{"k":"` + reportID + `","t":"tenant"}`))
	mux := http.NewServeMux()
	mux.HandleFunc("/view", func(w http.ResponseWriter, _ *http.Request) {
		_, _ = fmt.Fprint(w, `<script>var clusterAssignmentRecord = {"FixedClusterUri":"https://wabi-brazil-south-d-primary-redirect.analysis.windows.net/","DynamicClusterUri":""};</script>`)
	})
	mux.HandleFunc("/public/reports/"+reportID+"/modelsAndExploration", func(w http.ResponseWriter, r *http.Request) {
		if got := r.Header.Get("x-powerbi-resourcekey"); got != reportID {
			t.Errorf("x-powerbi-resourcekey: got %q", got)
		}
		if got := r.Header.Get("Referer"); got != "https://app.powerbi.com/" {
			t.Errorf("referer: got %q", got)
		}
		if r.URL.Query().Get("preferReadOnlySession") != "true" {
			t.Errorf("missing preferReadOnlySession query")
		}
		_ = json.NewEncoder(w).Encode(map[string]any{
			"models": []map[string]any{{
				"id":              1993411,
				"dbName":          "db-1",
				"displayName":     "Dados Abertos Rodovias",
				"LastRefreshTime": "2026-12-28T09:09:56.717",
				"lastRefreshTime": "/Date(1798448996717)/",
				"sizeInMBs":       828,
			}},
		})
	})
	server := httptest.NewServer(mux)
	defer server.Close()
	target, err := url.Parse(server.URL)
	if err != nil {
		t.Fatalf("parse server url: %v", err)
	}
	origClient := dadosGovBrHTTPClient
	dadosGovBrHTTPClient = &http.Client{Transport: powerBITestTransport{target: target}}
	t.Cleanup(func() { dadosGovBrHTTPClient = origClient })

	embedURL := "https://app.powerbi.com/view?r=" + token
	resources := []json.RawMessage{json.RawMessage(`{"format":"HTML","url":"` + embedURL + `"}`)}

	probe, ok := probePowerBIDashboard(context.Background(), resources)
	if !ok {
		t.Fatal("expected Power BI dashboard verification")
	}
	if probe.Status != sourceprobe.ProbeOK {
		t.Fatalf("status: got %s", probe.Status)
	}
	if probe.URL != embedURL {
		t.Fatalf("url: got %q want %q", probe.URL, embedURL)
	}
	if probe.LastModified != "2026-12-28T09:09:56.717" {
		t.Fatalf("last modified: got %q", probe.LastModified)
	}
	if len(probe.SampleSHA256) != 64 {
		t.Fatalf("expected 64-char fingerprint, got %q", probe.SampleSHA256)
	}
}

func TestProbePowerBIDashboardRejectsUnavailableReport(t *testing.T) {
	const reportID = "875d1c05-ea1b-4214-a116-0cf312b2b76b"
	token := base64.RawURLEncoding.EncodeToString([]byte(`{"k":"` + reportID + `"}`))
	mux := http.NewServeMux()
	mux.HandleFunc("/view", func(w http.ResponseWriter, _ *http.Request) {
		_, _ = fmt.Fprint(w, `<script>var clusterAssignmentRecord = {"FixedClusterUri":"https://wabi-brazil-south-d-primary-redirect.analysis.windows.net/"};</script>`)
	})
	mux.HandleFunc("/public/reports/"+reportID+"/modelsAndExploration", func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusUnauthorized)
		_, _ = w.Write([]byte(`{"error":{"code":"UnableToFindKeyInDBorCacheException"}}`))
	})
	server := httptest.NewServer(mux)
	defer server.Close()
	target, _ := url.Parse(server.URL)
	origClient := dadosGovBrHTTPClient
	dadosGovBrHTTPClient = &http.Client{Transport: powerBITestTransport{target: target}}
	t.Cleanup(func() { dadosGovBrHTTPClient = origClient })

	embedURL := "https://app.powerbi.com/view?r=" + token
	resources := []json.RawMessage{json.RawMessage(`{"format":"HTML","url":"` + embedURL + `"}`)}
	if _, ok := probePowerBIDashboard(context.Background(), resources); ok {
		t.Fatal("expected unavailable Power BI report to be rejected")
	}
}

func TestPowerBIReportIDRejectsInvalidToken(t *testing.T) {
	for _, embedURL := range []string{
		"https://app.powerbi.com/view",
		"https://app.powerbi.com/view?r=not-a-valid-token",
	} {
		if _, err := powerBIReportID(embedURL); err == nil {
			t.Fatalf("expected invalid embed token error for %q", embedURL)
		}
	}
}

func TestFindPowerBIEmbedURLOnlyOfficialHost(t *testing.T) {
	resources := []json.RawMessage{
		json.RawMessage(`{"format":"HTML","url":"https://example.test/view?r=abc"}`),
		json.RawMessage(`{"format":"CSV","url":"https://app.powerbi.com/view"}`),
	}
	if got := findPowerBIEmbedURL(resources); got != "" {
		t.Fatalf("expected no embed URL, got %q", got)
	}
	const valid = "https://app.powerbi.com/view?r=abc"
	resources = append(resources, json.RawMessage(`{"format":"HTML","url":"`+valid+`"}`))
	if got := findPowerBIEmbedURL(resources); got != valid {
		t.Fatalf("findPowerBIEmbedURL: got %q want %q", got, valid)
	}
}

func TestExtractPowerBIClusterURIResolvedMarker(t *testing.T) {
	html := []byte(`<script>var resolvedClusterUri = 'https://wabi-brazil-south-d-primary-redirect.analysis.windows.net/';</script>`)
	got, err := extractPowerBIClusterURI(html)
	if err != nil {
		t.Fatalf("extractPowerBIClusterURI: %v", err)
	}
	if got != "https://wabi-brazil-south-d-primary-redirect.analysis.windows.net/" {
		t.Fatalf("unexpected cluster URI: %q", got)
	}
	if _, err := extractPowerBIClusterURI([]byte("no cluster here")); err == nil {
		t.Fatal("expected error for missing cluster URI")
	}
}

func TestBuildPowerBIModelsURL(t *testing.T) {
	got, err := buildPowerBIModelsURL("https://wabi-brazil-south-d-primary-redirect.analysis.windows.net/", "report-1")
	if err != nil {
		t.Fatalf("buildPowerBIModelsURL: %v", err)
	}
	if !strings.HasPrefix(got, "https://wabi-brazil-south-d-primary-api.analysis.windows.net/public/reports/report-1/modelsAndExploration?") {
		t.Fatalf("unexpected models URL: %q", got)
	}
}
