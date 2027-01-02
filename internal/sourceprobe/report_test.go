package sourceprobe

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"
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
		"`dados_gov_br_slug`",
		"`make ci-source-health-bot`",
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

func TestRunCustomReportDirDoesNotWriteDocs(t *testing.T) {
	t.Chdir(t.TempDir())
	outcome := DatasetProbeOutcome{
		DatasetID: "conab.test",
		Endpoints: []EndpointProbe{{Role: "source", URL: "https://example.test", Status: ProbeOK, SampleSHA256: "abc"}},
	}
	reportDir := filepath.Join("tmp-reports")
	if _, err := Run(context.Background(), []DatasetProbeOutcome{outcome}, RunOptions{
		ReportDir: reportDir,
		RunDate:   "2026-12-31",
	}); err != nil {
		t.Fatalf("Run: %v", err)
	}
	if _, err := os.Stat(filepath.Join(reportDir, "latest.json")); err != nil {
		t.Fatalf("expected latest.json in custom report dir: %v", err)
	}
	if _, err := os.Stat(filepath.Join("docs", "SOURCE-HEALTH.md")); !os.IsNotExist(err) {
		t.Fatalf("custom report dir must not write docs/SOURCE-HEALTH.md (err=%v)", err)
	}

	customDocs := filepath.Join("custom-docs", "HEALTH.md")
	if _, err := Run(context.Background(), []DatasetProbeOutcome{outcome}, RunOptions{
		ReportDir: reportDir,
		DocsPath:  customDocs,
		RunDate:   "2026-12-31",
	}); err != nil {
		t.Fatalf("Run with custom docs path: %v", err)
	}
	if _, err := os.Stat(customDocs); err != nil {
		t.Fatalf("expected custom docs path to be written: %v", err)
	}
}

func TestWriteFileAtomic(t *testing.T) {
	dir := t.TempDir()
	path := filepath.Join(dir, "nested", "report.json")
	if err := writeFileAtomic(path, []byte("first"), 0o644); err != nil {
		t.Fatalf("writeFileAtomic first: %v", err)
	}
	if err := writeFileAtomic(path, []byte("second"), 0o644); err != nil {
		t.Fatalf("writeFileAtomic second: %v", err)
	}
	data, err := os.ReadFile(path)
	if err != nil {
		t.Fatalf("read atomic file: %v", err)
	}
	if string(data) != "second" {
		t.Fatalf("atomic file content: got %q want %q", data, "second")
	}
	entries, err := os.ReadDir(filepath.Dir(path))
	if err != nil {
		t.Fatalf("read nested dir: %v", err)
	}
	if len(entries) != 1 || entries[0].Name() != "report.json" {
		t.Fatalf("expected only report.json without temp leftovers, got %v", entries)
	}
}

func TestRunRejectsInvalidRunDate(t *testing.T) {
	t.Chdir(t.TempDir())
	if _, err := Run(context.Background(), nil, RunOptions{RunDate: "01-01-2027"}); err == nil {
		t.Fatal("expected invalid run date error")
	}
}

func TestRunDefaultReportDirWritesDocs(t *testing.T) {
	t.Chdir(t.TempDir())
	outcome := DatasetProbeOutcome{
		DatasetID: "conab.test",
		Endpoints: []EndpointProbe{{Role: "source", URL: "https://example.test", Status: ProbeOK, SampleSHA256: "abc"}},
	}
	if _, err := Run(context.Background(), []DatasetProbeOutcome{outcome}, RunOptions{RunDate: "2026-12-31"}); err != nil {
		t.Fatalf("Run: %v", err)
	}
	if _, err := os.Stat(filepath.Join("data", "source-health-reports", "latest.json")); err != nil {
		t.Fatalf("expected default report dir output: %v", err)
	}
	if _, err := os.Stat(filepath.Join("docs", "SOURCE-HEALTH.md")); err != nil {
		t.Fatalf("expected default run to write docs/SOURCE-HEALTH.md: %v", err)
	}
}

func TestPruneDailyArchives(t *testing.T) {
	dir := t.TempDir()
	oldName := time.Now().UTC().AddDate(0, 0, -(dailyRetentionDays+1)).Format("2006-01-02") + ".json"
	recentName := time.Now().UTC().AddDate(0, 0, -1).Format("2006-01-02") + ".json"
	for _, name := range []string{oldName, recentName, "notes.txt", "invalid.json"} {
		if err := os.WriteFile(filepath.Join(dir, name), []byte("{}"), 0o644); err != nil {
			t.Fatalf("write %s: %v", name, err)
		}
	}
	if err := pruneDailyArchives(dir); err != nil {
		t.Fatalf("pruneDailyArchives: %v", err)
	}
	if _, err := os.Stat(filepath.Join(dir, oldName)); !os.IsNotExist(err) {
		t.Fatalf("expected old archive %s to be pruned", oldName)
	}
	for _, name := range []string{recentName, "notes.txt", "invalid.json"} {
		if _, err := os.Stat(filepath.Join(dir, name)); err != nil {
			t.Fatalf("expected %s to remain: %v", name, err)
		}
	}
}

func TestRenderCriticalAlertsEscapesMarkdownTable(t *testing.T) {
	alert := SourceAlert{
		DatasetID:              "test|id",
		Severity:               SeverityCritical,
		Message:                "line1\nline2 | pipe",
		Endpoints:              []string{"https://example.test/a|b", "https://example.test/c"},
		ConsecutiveFailureDays: 2,
	}
	report := buildReport(
		[]DatasetProbeOutcome{{DatasetID: "test|id"}},
		[]SourceAlert{alert},
		nil,
		[]string{"test|id"},
		"2026-12-31",
	)
	out := renderCriticalAlerts(report)
	for _, want := range []string{`test\|id`, `line1 line2 \| pipe`, `a\|b<br>https://example.test/c`} {
		if !strings.Contains(out, want) {
			t.Fatalf("critical alerts missing escaped %q:\n%s", want, out)
		}
	}
	if strings.Contains(out, "line1\nline2") {
		t.Fatalf("raw newline leaked into markdown table:\n%s", out)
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
	if strings.Contains(withAlert.CommitMessage, "all ") || !strings.Contains(withAlert.CommitMessage, "1 unreachable (day 1 warning)") {
		t.Fatalf("day-1 warning commit message must not claim all links OK: %q", withAlert.CommitMessage)
	}
}
