package main

import (
	"context"
	"flag"
	"fmt"
	"os"
	"os/signal"
	"strings"
	"syscall"
	"time"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
	"github.com/open-data-brazil/open-data-agro/internal/ingest"
	"github.com/open-data-brazil/open-data-agro/internal/sourceprobe"
)

func validateFlags(reportDir string, concurrency int, runDate string) error {
	if strings.TrimSpace(reportDir) == "" {
		return fmt.Errorf("report-dir must not be empty")
	}
	if concurrency <= 0 {
		return fmt.Errorf("concurrency must be greater than zero")
	}
	if runDate != "" {
		if _, err := time.Parse("2006-01-02", runDate); err != nil {
			return fmt.Errorf("invalid run-date %q: expected YYYY-MM-DD", runDate)
		}
	}
	return nil
}

func main() {
	reportDir := flag.String("report-dir", "data/source-health-reports", "directory for probe reports")
	concurrency := flag.Int("concurrency", 6, "parallel probe workers")
	runDate := flag.String("run-date", "", "run date YYYY-MM-DD (default: today UTC)")
	flag.Parse()

	if err := validateFlags(*reportDir, *concurrency, *runDate); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(2)
	}

	reg, err := catalog.LoadDefaultRegistry()
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}

	ctx, cancel := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer cancel()

	outcomes := ingest.ProbeAll(ctx, reg, *concurrency)
	report, err := sourceprobe.Run(ctx, outcomes, sourceprobe.RunOptions{
		ReportDir:   *reportDir,
		Concurrency: *concurrency,
		RunDate:     *runDate,
	})
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}

	fmt.Printf("source-health-bot: probed %d datasets — ok=%d warning=%d critical=%d updated=%d\n",
		report.Summary.TotalDatasets,
		report.Summary.OKCount,
		report.Summary.WarningCount,
		report.Summary.CriticalCount,
		report.Summary.UpdatedCount,
	)
	if report.Summary.MetadataOnlyCount > 0 {
		fmt.Printf("metadata-only confirmations: %d\n", report.Summary.MetadataOnlyCount)
	}
	for _, alert := range report.Alerts {
		fmt.Printf("alert: %s (%s, day %d): %s\n", alert.DatasetID, alert.Severity, alert.ConsecutiveFailureDays, alert.Message)
	}
	fmt.Printf("reports: %s/latest.json\n", *reportDir)
	fmt.Printf("suggested commit: %s\n", report.CommitMessage)
}
