package sourceprobe

import (
	"context"
	"errors"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

func TestProbeURLReadsSampleOnly(t *testing.T) {
	var receivedRange string
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		receivedRange = r.Header.Get("Range")
		w.Header().Set("Content-Type", "text/plain")
		w.Header().Set("Last-Modified", "Mon, 01 Jan 2024 00:00:00 GMT")
		_, _ = w.Write([]byte("hello-world-sample-data-for-probe"))
	}))
	defer server.Close()

	client := NewClient()
	result, err := client.ProbeURL(context.Background(), server.URL)
	if err != nil {
		t.Fatalf("ProbeURL: %v", err)
	}
	if receivedRange != "" {
		t.Fatalf("expected GET without Range header, got %q", receivedRange)
	}
	if result.SampleBytes == 0 {
		t.Fatal("expected non-zero sample bytes")
	}
	if result.SampleSHA256 == "" {
		t.Fatal("expected sample hash")
	}
	if result.LastModified == "" {
		t.Fatal("expected Last-Modified header")
	}
}

func TestApplyOutcomeEscalatesOnConsecutiveDays(t *testing.T) {
	previous := &HealthState{
		DatasetID:              "conab.test",
		ConsecutiveFailureDays: 1,
		FirstFailureDate:       "2026-06-25",
		LastFailureDate:        "2026-06-25",
		Severity:               SeverityWarning,
	}
	outcome := DatasetProbeOutcome{
		DatasetID: "conab.test",
		Endpoints: []EndpointProbe{{
			Role:   "source",
			URL:    "https://example.test/missing.txt",
			Status: ProbeUnavailable,
			Error:  "unexpected status 404",
		}},
	}

	state := ApplyOutcome(previous, outcome, "2026-06-26")
	if state.Severity != SeverityCritical {
		t.Fatalf("expected critical, got %s", state.Severity)
	}
	if state.ConsecutiveFailureDays != 2 {
		t.Fatalf("expected 2 consecutive days, got %d", state.ConsecutiveFailureDays)
	}
}

func TestApplyOutcomeSkippedClearsFailureStreak(t *testing.T) {
	previous := &HealthState{
		DatasetID:              "eia.petroleum-prices",
		ConsecutiveFailureDays: 2,
		FirstFailureDate:       "2026-07-10",
		LastFailureDate:        "2026-07-11",
		Severity:               SeverityCritical,
	}
	outcome := DatasetProbeOutcome{
		DatasetID: "eia.petroleum-prices",
		Endpoints: []EndpointProbe{{
			Role:   "source",
			URL:    "https://api.eia.gov/v2/petroleum/pri/spt/data",
			Status: ProbeSkipped,
			Error:  "probe skipped: EIA_API_KEY not set",
		}},
	}

	state := ApplyOutcome(previous, outcome, "2026-07-12")
	if state.Severity != SeverityOK {
		t.Fatalf("expected ok for skipped probe, got %s", state.Severity)
	}
	if state.ConsecutiveFailureDays != 0 {
		t.Fatalf("expected failure streak cleared, got %d", state.ConsecutiveFailureDays)
	}
}

func TestIsRetryable(t *testing.T) {
	t.Parallel()

	retryable := []error{
		errors.New("dial tcp 200.225.101.94:443: connect: connection refused"),
		errors.New("read tcp: i/o timeout"),
		errors.New("connection reset by peer"),
		errors.New("unexpected status 503"),
		errors.New("unexpected status 429"),
	}
	for _, err := range retryable {
		if !isRetryable(err) {
			t.Errorf("expected retryable error: %v", err)
		}
	}
	for _, err := range []error{nil, errors.New("unexpected status 404"), errors.New("parse failed")} {
		if isRetryable(err) {
			t.Errorf("expected non-retryable error: %v", err)
		}
	}
}

func TestApplyOutcomeMetadataOnlyIsOKWithMessage(t *testing.T) {
	previous := &HealthState{
		DatasetID:              "antt.test",
		ConsecutiveFailureDays: 9,
		FirstFailureDate:       "2026-12-20",
		LastFailureDate:        "2026-12-30",
		LastSuccessDate:        "2026-12-19",
		Severity:               SeverityCritical,
	}
	outcome := DatasetProbeOutcome{
		DatasetID: "antt.test",
		Endpoints: []EndpointProbe{{
			Role:         "source",
			URL:          "https://dados.gov.br/api/publico/conjuntos-dados/antt-test",
			Status:       ProbeMetadataOnly,
			SampleSHA256: "abc123",
			Error:        "national portal preview returned status 422",
		}},
	}

	state := ApplyOutcome(previous, outcome, "2026-12-31")
	if state.Severity != SeverityOK {
		t.Fatalf("expected ok, got %s", state.Severity)
	}
	if state.ConsecutiveFailureDays != 0 {
		t.Fatalf("expected failure streak reset, got %d", state.ConsecutiveFailureDays)
	}
	if !strings.Contains(state.Message, "national portal metadata confirms") {
		t.Fatalf("unexpected message: %q", state.Message)
	}
	if state.LastSampleSHA256 != "abc123" {
		t.Fatalf("expected metadata fingerprint persisted, got %q", state.LastSampleSHA256)
	}
	if _, ok := HealthAlert(state); ok {
		t.Fatal("metadata-only confirmation must not raise a health alert")
	}
}

func TestBuildCommitMessageAllOK(t *testing.T) {
	msg := buildCommitMessage(
		mustParseTime("2026-06-26T10:00:00Z"),
		nil,
		nil,
		ReportSummary{TotalDatasets: 97},
	)
	if msg == "" {
		t.Fatal("expected commit message")
	}
}

func mustParseTime(value string) (t time.Time) {
	t, _ = time.Parse(time.RFC3339, value)
	return t
}
