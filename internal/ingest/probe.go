package ingest

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"sync"
	"time"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
	"github.com/open-data-brazil/open-data-agro/internal/sourceprobe"
)

type fallbackProbeResult struct {
	probe sourceprobe.EndpointProbe
	err   error
}

// ProbeCatalogEntry resolves the operational URL and probes a sample request (ingest-compatible).
// When a dataset declares a dados.gov.br slug, the primary and national-portal fallback probes
// race so a geo-blocked agency host cannot stall the run; primary wins whenever it responds first.
func ProbeCatalogEntry(ctx context.Context, client *sourceprobe.Client, entry catalog.RegistryEntry) sourceprobe.EndpointProbe {
	if strings.TrimSpace(entry.DadosGovBrSlug) == "" {
		return probeCatalogPrimary(ctx, client, entry)
	}

	probeCtx, cancel := context.WithCancel(ctx)
	defer cancel()

	primaryCh := make(chan sourceprobe.EndpointProbe, 1)
	go func() {
		primaryCh <- probeCatalogPrimary(probeCtx, client, entry)
	}()
	fallbackCh := make(chan fallbackProbeResult, 1)
	go func() {
		probe, err := probeDadosGovBr(probeCtx, entry)
		fallbackCh <- fallbackProbeResult{probe: probe, err: err}
	}()

	var primary *sourceprobe.EndpointProbe
	var fallback *fallbackProbeResult
	for {
		select {
		case p := <-primaryCh:
			primary = &p
			if p.Status == sourceprobe.ProbeOK || p.Status == sourceprobe.ProbeSkipped {
				cancel()
				return p
			}
			if fallback != nil {
				return mergeFallbackFailure(*primary, fallback.err)
			}
		case f := <-fallbackCh:
			fallback = &f
			if f.err == nil {
				cancel()
				return f.probe
			}
			if primary != nil {
				return mergeFallbackFailure(*primary, f.err)
			}
		}
	}
}

func mergeFallbackFailure(primary sourceprobe.EndpointProbe, fallbackErr error) sourceprobe.EndpointProbe {
	if fallbackErr == nil {
		return primary
	}
	primary.Error += "; dados.gov.br fallback: " + fallbackErr.Error()
	return primary
}

func probeCatalogPrimary(ctx context.Context, client *sourceprobe.Client, entry catalog.RegistryEntry) sourceprobe.EndpointProbe {
	spec, err := BuildProbeSpec(entry)
	if err != nil {
		if errors.Is(err, ErrProbeSkipped) {
			return sourceprobe.EndpointProbe{
				Role:   "source",
				URL:    strings.TrimSpace(entry.SourceURL),
				Status: sourceprobe.ProbeSkipped,
				Error:  err.Error(),
			}
		}
		return sourceprobe.EndpointProbe{
			Role:   "source",
			URL:    strings.TrimSpace(entry.SourceURL),
			Status: sourceprobe.ProbeResolveError,
			Error:  err.Error(),
		}
	}

	var result *sourceprobe.SampleResult
	var probeErrs []error
	probedURL := spec.URL
	for _, target := range append([]string{spec.URL}, spec.FallbackURLs...) {
		var probeErr error
		if spec.Method == "POST" || spec.Body != "" {
			result, probeErr = client.ProbeHTTP(ctx, sourceprobe.HTTPRequest{
				Method:  spec.Method,
				URL:     target,
				Headers: spec.Headers,
				Body:    spec.Body,
			})
		} else {
			result, probeErr = client.ProbeURLWithHeaders(ctx, target, spec.Headers)
		}
		if probeErr == nil {
			probedURL = target
			probeErrs = nil
			break
		}
		probeErrs = append(probeErrs, fmt.Errorf("%s: %w", target, probeErr))
	}
	if len(probeErrs) > 0 {
		return sourceprobe.EndpointProbe{
			Role:   "source",
			URL:    spec.URL,
			Status: sourceprobe.ProbeUnavailable,
			Error:  joinErrorMessages(probeErrs),
		}
	}

	return sourceprobe.EndpointProbe{
		Role:         "source",
		URL:          probedURL,
		Status:       sourceprobe.ProbeOK,
		HTTPStatus:   result.HTTPStatus,
		SampleBytes:  result.SampleBytes,
		SampleSHA256: result.SampleSHA256,
		LastModified: result.LastModified,
		ContentType:  result.ContentType,
	}
}

func joinErrorMessages(errs []error) string {
	parts := make([]string, len(errs))
	for i, err := range errs {
		parts[i] = err.Error()
	}
	return strings.Join(parts, "; ")
}

func probeHeaders(entry catalog.RegistryEntry) map[string]string {
	agency, _, err := catalog.SplitDatasetID(entry.DatasetID.String())
	if err != nil {
		return map[string]string{"Accept": "*/*"}
	}

	switch agency {
	case "bcb", "eia", "fred", "nasa", "worldbank", "oecd-fao", "eurostat", "argentina", "jrc", "fao", "ons", "inpe", "ipea", "bndes", "aneel", "mdic", "ibge", "cftc", "copernicus", "sagis", "mexico":
		return map[string]string{"Accept": "application/json"}
	case "cepea", "japan":
		return map[string]string{"Accept": "text/html,application/xhtml+xml,*/*"}
	case "conab", "anp", "antt", "antaq", "mapa", "b3", "dnit", "suframa", "transportes", "inmet", "ana", "noaa", "igc", "usda", "un", "wto":
		return map[string]string{"Accept": "*/*"}
	default:
		return map[string]string{"Accept": "*/*"}
	}
}

// ProbePortalURL probes the catalog portal page when distinct from the source URL.
func ProbePortalURL(ctx context.Context, client *sourceprobe.Client, entry catalog.RegistryEntry, sourceURL string) (sourceprobe.EndpointProbe, bool) {
	portalURL := strings.TrimSpace(entry.PortalURL())
	if portalURL == "" || portalURL == sourceURL {
		return sourceprobe.EndpointProbe{}, false
	}

	result, err := client.ProbeURLWithHeaders(ctx, portalURL, map[string]string{"Accept": "text/html,application/xhtml+xml,*/*"})
	if err != nil {
		return sourceprobe.EndpointProbe{
			Role:   "portal",
			URL:    portalURL,
			Status: sourceprobe.ProbeUnavailable,
			Error:  err.Error(),
		}, true
	}

	return sourceprobe.EndpointProbe{
		Role:         "portal",
		URL:          portalURL,
		Status:       sourceprobe.ProbeOK,
		HTTPStatus:   result.HTTPStatus,
		SampleBytes:  result.SampleBytes,
		SampleSHA256: result.SampleSHA256,
		LastModified: result.LastModified,
		ContentType:  result.ContentType,
	}, true
}

// ProbeSourceURLForTest exposes BuildProbeSpec for unit tests.
func ProbeSourceURLForTest(entry catalog.RegistryEntry) (string, error) {
	spec, err := BuildProbeSpec(entry)
	if err != nil {
		return "", err
	}
	if strings.TrimSpace(spec.URL) == "" {
		return "", fmt.Errorf("empty probe url")
	}
	return spec.URL, nil
}

var probeRetryDelay = 2 * time.Second

const probeRetryBudget = 2 * time.Minute

// ProbeAll probes every catalog dataset with ingest-compatible URLs and headers.
// Failed datasets get one bounded second-pass retry to absorb transient network errors.
func ProbeAll(ctx context.Context, reg *catalog.Registry, concurrency int) []sourceprobe.DatasetProbeOutcome {
	entries := reg.Entries()
	results := make([]sourceprobe.DatasetProbeOutcome, len(entries))
	if concurrency <= 0 {
		concurrency = 6
	}

	client := sourceprobe.NewClient()
	sem := make(chan struct{}, concurrency)
	var wg sync.WaitGroup

	for i, entry := range entries {
		wg.Add(1)
		go func(idx int, entry catalog.RegistryEntry) {
			defer wg.Done()
			sem <- struct{}{}
			defer func() { <-sem }()
			results[idx] = probeDataset(ctx, client, entry)
		}(i, entry)
	}

	wg.Wait()
	retryFailedProbes(ctx, client, entries, results, concurrency)
	return results
}

func retryFailedProbes(
	ctx context.Context,
	client *sourceprobe.Client,
	entries []catalog.RegistryEntry,
	results []sourceprobe.DatasetProbeOutcome,
	concurrency int,
) {
	failed := make([]int, 0)
	for i := range results {
		if !results[i].OverallOK {
			failed = append(failed, i)
		}
	}
	if len(failed) == 0 || ctx.Err() != nil {
		return
	}
	if probeRetryDelay > 0 {
		select {
		case <-ctx.Done():
			return
		case <-time.After(probeRetryDelay):
		}
	}

	retryCtx, cancel := context.WithTimeout(ctx, probeRetryBudget)
	defer cancel()
	sem := make(chan struct{}, concurrency)
	var wg sync.WaitGroup
	for _, idx := range failed {
		wg.Add(1)
		go func(idx int) {
			defer wg.Done()
			select {
			case sem <- struct{}{}:
			case <-retryCtx.Done():
				return
			}
			defer func() { <-sem }()
			retry := probeDataset(retryCtx, client, entries[idx])
			if retry.OverallOK {
				results[idx] = retry
			}
		}(idx)
	}
	wg.Wait()
}

func probeDataset(ctx context.Context, client *sourceprobe.Client, entry catalog.RegistryEntry) sourceprobe.DatasetProbeOutcome {
	outcome := sourceprobe.DatasetProbeOutcome{
		DatasetID: entry.DatasetID.String(),
		ProbedAt:  time.Now().UTC(),
	}

	sourceProbe := ProbeCatalogEntry(ctx, client, entry)
	outcome.Endpoints = append(outcome.Endpoints, sourceProbe)

	// National-portal fallback already proved the dataset; do not wait on a geo-blocked agency portal.
	if !strings.HasPrefix(sourceProbe.URL, dadosGovBrDatasetURL) {
		if portalProbe, ok := ProbePortalURL(ctx, client, entry, sourceProbe.URL); ok {
			outcome.Endpoints = append(outcome.Endpoints, portalProbe)
		}
	}

	source := sourceEndpointOutcome(&outcome)
	outcome.OverallOK = source != nil && (source.Status == sourceprobe.ProbeOK || source.Status == sourceprobe.ProbeSkipped || source.Status == sourceprobe.ProbeMetadataOnly)
	return outcome
}

func sourceEndpointOutcome(outcome *sourceprobe.DatasetProbeOutcome) *sourceprobe.EndpointProbe {
	for i := range outcome.Endpoints {
		if outcome.Endpoints[i].Role == "source" {
			return &outcome.Endpoints[i]
		}
	}
	if len(outcome.Endpoints) > 0 {
		return &outcome.Endpoints[0]
	}
	return nil
}
