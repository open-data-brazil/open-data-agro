package main

import "testing"

func TestValidateFlags(t *testing.T) {
	t.Parallel()

	if err := validateFlags("data/source-health-reports", 6, "2026-12-31"); err != nil {
		t.Fatalf("valid flags rejected: %v", err)
	}
	if err := validateFlags("data/source-health-reports", 6, ""); err != nil {
		t.Fatalf("empty run date should use today: %v", err)
	}
	for _, tc := range []struct {
		name        string
		reportDir   string
		concurrency int
		runDate     string
	}{
		{name: "empty report dir", reportDir: "  ", concurrency: 6},
		{name: "zero concurrency", reportDir: "reports", concurrency: 0},
		{name: "negative concurrency", reportDir: "reports", concurrency: -1},
		{name: "bad run date", reportDir: "reports", concurrency: 6, runDate: "31-12-2026"},
	} {
		if err := validateFlags(tc.reportDir, tc.concurrency, tc.runDate); err == nil {
			t.Fatalf("%s: expected validation error", tc.name)
		}
	}
}
