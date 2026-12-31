package sourceprobe

import (
	"strings"
	"testing"
)

func TestBuildReportMetadataOnlyConfirmation(t *testing.T) {
	outcome := DatasetProbeOutcome{
		DatasetID: "antt.test",
		Endpoints: []EndpointProbe{{
			Role:         "source",
			URL:          "https://dados.gov.br/api/publico/conjuntos-dados/antt-test",
			Status:       ProbeMetadataOnly,
			SampleSHA256: "abc123",
			LastModified: "2026-12-28T09:09:56.717",
		}},
	}
	report := buildReport([]DatasetProbeOutcome{outcome}, nil, nil, nil, "2026-12-31")
	if report.Summary.MetadataOnlyCount != 1 || len(report.MetadataOnly) != 1 || report.MetadataOnly[0] != "antt.test" {
		t.Fatalf("metadata-only summary mismatch: %+v / %v", report.Summary, report.MetadataOnly)
	}
	if report.Summary.OKCount != 1 || report.Summary.WarningCount != 0 || report.Summary.CriticalCount != 0 {
		t.Fatalf("unexpected summary counts: %+v", report.Summary)
	}
	if !strings.Contains(report.CommitMessage, "1 metadata-only confirmations") {
		t.Fatalf("commit message missing metadata-only note: %q", report.CommitMessage)
	}

	summary := renderJobSummary(report)
	for _, want := range []string{
		"Metadata-only confirmations: 1",
		"### Metadata-only confirmations (link verified; live sample unavailable)",
		"- `antt.test`",
		"No source failures.",
	} {
		if !strings.Contains(summary, want) {
			t.Fatalf("job summary missing %q:\n%s", want, summary)
		}
	}
	if strings.Contains(summary, "### Source health alerts") {
		t.Fatalf("metadata-only confirmation must not render an alert:\n%s", summary)
	}

	doc := renderSourceHealthDoc(report)
	for _, want := range []string{
		"| Metadata-only confirmations | 1 |",
		"## Metadata-only confirmations (link verified; live sample unavailable)",
		"- `antt.test`",
	} {
		if !strings.Contains(doc, want) {
			t.Fatalf("health doc missing %q:\n%s", want, doc)
		}
	}
	if critical := renderCriticalAlerts(report); !strings.Contains(critical, "No critical source failures.") {
		t.Fatalf("unexpected critical alerts doc:\n%s", critical)
	}
}

func TestDetectUpdateMetadataOnlyFingerprint(t *testing.T) {
	previous := &HealthState{DatasetID: "antt.test", LastSampleSHA256: "old-hash"}
	outcome := DatasetProbeOutcome{
		DatasetID: "antt.test",
		Endpoints: []EndpointProbe{{
			Role:         "source",
			URL:          "https://app.powerbi.com/view?r=test",
			Status:       ProbeMetadataOnly,
			SampleSHA256: "new-hash",
		}},
	}
	detectUpdate(previous, &outcome)
	if !outcome.HasUpdate || !outcome.Endpoints[0].Updated {
		t.Fatalf("expected metadata-only fingerprint change to mark update: %+v", outcome)
	}

	unchanged := DatasetProbeOutcome{
		DatasetID: "antt.test",
		Endpoints: []EndpointProbe{{
			Role:         "source",
			Status:       ProbeMetadataOnly,
			SampleSHA256: "old-hash",
		}},
	}
	detectUpdate(previous, &unchanged)
	if unchanged.HasUpdate {
		t.Fatalf("expected unchanged metadata-only fingerprint not to mark update")
	}
}

func TestRenderJobSummaryCleanAndAlert(t *testing.T) {
	clean := buildReport([]DatasetProbeOutcome{{
		DatasetID: "test.clean",
		Endpoints: []EndpointProbe{{Role: "source", URL: "https://example.test", Status: ProbeOK}},
	}}, nil, []string{"test.clean"}, nil, "2026-12-31")
	if summary := renderJobSummary(clean); !strings.Contains(summary, "All official source links responded to sample GET probes.") {
		t.Fatalf("unexpected clean summary:\n%s", summary)
	}

	alert := SourceAlert{
		DatasetID: "test.fail",
		Severity:  SeverityWarning,
		Message:   "source unavailable",
		Endpoints: []string{"https://example.test/fail"},
	}
	withAlert := buildReport([]DatasetProbeOutcome{{
		DatasetID: "test.fail",
		Endpoints: []EndpointProbe{{Role: "source", URL: "https://example.test/fail", Status: ProbeUnavailable}},
	}}, []SourceAlert{alert}, nil, nil, "2026-12-31")
	summary := renderJobSummary(withAlert)
	if !strings.Contains(summary, "### Source health alerts") || !strings.Contains(summary, "**test.fail** (warning, day 0)") {
		t.Fatalf("unexpected alert summary:\n%s", summary)
	}
}
