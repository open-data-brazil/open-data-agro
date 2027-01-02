package ingest

import (
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"sort"
	"strings"
	"time"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
	"github.com/open-data-brazil/open-data-agro/internal/sourceprobe"
)

const (
	dadosGovBrMaxBodyBytes    = 8 << 20
	dadosGovBrTimestampLayout = "02/01/2006 15:04:05"
)

var (
	dadosGovBrDatasetURL = "https://dados.gov.br/api/publico/conjuntos-dados/"
	dadosGovBrPreviewURL = "https://dados.gov.br/api/publico/recurso/preview"
	dadosGovBrPortalURL  = "https://dados.gov.br/dados/conjuntos-dados/"
	dadosGovBrHTTPClient = &http.Client{Timeout: 45 * time.Second}
)

type dadosGovBrDataset struct {
	Name         string            `json:"name"`
	Title        string            `json:"title"`
	DadosAbertos bool              `json:"dadosAbertos"`
	Resources    []json.RawMessage `json:"resources"`
}

type dadosGovBrResource struct {
	ID               string `json:"id"`
	Name             string `json:"name"`
	Format           string `json:"format"`
	URL              string `json:"url"`
	LastModified     string `json:"last_modified"`
	MetadataModified string `json:"metadata_modified"`
}

func dadosGovBrHeaders(slug string, post bool) map[string]string {
	headers := map[string]string{
		"User-Agent":      sourceprobe.UserAgent,
		"Accept":          "application/json, text/plain, */*",
		"Accept-Language": "pt-BR,pt;q=0.9,en-US;q=0.8",
		"Referer":         dadosGovBrPortalURL + slug,
		"Origin":          dadosGovBrOrigin(),
		"sec-fetch-site":  "same-origin",
		"sec-fetch-mode":  "cors",
		"sec-fetch-dest":  "empty",
	}
	if post {
		headers["Content-Type"] = "application/json"
	}
	return headers
}

func dadosGovBrOrigin() string {
	parsed, err := url.Parse(dadosGovBrPortalURL)
	if err != nil || parsed.Scheme == "" || parsed.Host == "" {
		return "https://dados.gov.br"
	}
	return parsed.Scheme + "://" + parsed.Host
}

// probeDadosGovBr falls back to the official Brazilian open data portal when
// the agency CKAN host is unreachable from the probe network. It validates the
// dataset metadata and tries the portal's server-side resource preview, which
// returns a real CSV sample from the agency resource.
func probeDadosGovBr(ctx context.Context, entry catalog.RegistryEntry) (sourceprobe.EndpointProbe, error) {
	slug := strings.TrimSpace(entry.DadosGovBrSlug)
	if slug == "" {
		return sourceprobe.EndpointProbe{}, fmt.Errorf("missing dados_gov_br_slug")
	}

	apiURL := dadosGovBrDatasetURL + url.PathEscape(slug)
	dataset, err := fetchDadosGovBrDataset(ctx, apiURL, slug)
	if err != nil {
		return sourceprobe.EndpointProbe{}, err
	}

	rawResource, resource, ok := selectDadosGovBrResource(dataset, entry)
	if !ok {
		return sourceprobe.EndpointProbe{}, fmt.Errorf("dados.gov.br dataset %s has no matching %s resource", slug, expectedResourceFormat(entry))
	}
	lastModified := strings.TrimSpace(resource.LastModified)

	payload, err := dadosGovBrPreviewPayload(rawResource)
	if err != nil {
		return sourceprobe.EndpointProbe{}, err
	}
	sample, contentType, previewErr := fetchDadosGovBrPreview(ctx, payload, slug)
	if previewErr != nil {
		if dashboardProbe, ok := probePowerBIDashboard(ctx, dataset.Resources); ok {
			return dashboardProbe, nil
		}
		fingerprint := sha256.Sum256([]byte(strings.Join([]string{
			dataset.Name, dataset.Title, resource.ID, resource.Format, resource.Name, resource.URL, resource.LastModified,
		}, "|")))
		return sourceprobe.EndpointProbe{
			Role:         "source",
			URL:          apiURL,
			Status:       sourceprobe.ProbeMetadataOnly,
			Error:        previewErr.Error(),
			SampleSHA256: hex.EncodeToString(fingerprint[:]),
			LastModified: lastModified,
			ContentType:  "application/json",
		}, nil
	}

	sum := sha256.Sum256(sample)
	return sourceprobe.EndpointProbe{
		Role:         "source",
		URL:          apiURL,
		Status:       sourceprobe.ProbeOK,
		HTTPStatus:   http.StatusOK,
		SampleBytes:  len(sample),
		SampleSHA256: hex.EncodeToString(sum[:]),
		LastModified: lastModified,
		ContentType:  contentType,
	}, nil
}

func fetchDadosGovBrDataset(ctx context.Context, apiURL, slug string) (*dadosGovBrDataset, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, apiURL, nil)
	if err != nil {
		return nil, err
	}
	for key, value := range dadosGovBrHeaders(slug, false) {
		req.Header.Set(key, value)
	}

	resp, err := dadosGovBrHTTPClient.Do(req)
	if err != nil {
		return nil, fmt.Errorf("dados.gov.br %s: %w", slug, err)
	}
	defer func() { _ = resp.Body.Close() }()

	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("dados.gov.br %s: unexpected status %d", slug, resp.StatusCode)
	}
	body, err := io.ReadAll(io.LimitReader(resp.Body, dadosGovBrMaxBodyBytes))
	if err != nil {
		return nil, fmt.Errorf("dados.gov.br %s: %w", slug, err)
	}

	var dataset dadosGovBrDataset
	if err := json.Unmarshal(body, &dataset); err != nil {
		return nil, fmt.Errorf("dados.gov.br %s: parse response: %w", slug, err)
	}
	if len(dataset.Resources) == 0 {
		return nil, fmt.Errorf("dados.gov.br %s: no resources", slug)
	}
	return &dataset, nil
}

func expectedResourceFormat(entry catalog.RegistryEntry) string {
	format := strings.ToUpper(strings.TrimSpace(entry.CKANResourceFormat))
	if format == "" {
		format = strings.ToUpper(strings.TrimSpace(string(entry.Format)))
	}
	if format == "" {
		format = "CSV"
	}
	return format
}

func selectDadosGovBrResource(dataset *dadosGovBrDataset, entry catalog.RegistryEntry) (json.RawMessage, dadosGovBrResource, bool) {
	wantFormat := expectedResourceFormat(entry)
	needle := strings.ToLower(strings.TrimSpace(entry.CKANResourceNameContains))

	type candidate struct {
		raw  json.RawMessage
		meta dadosGovBrResource
	}
	candidates := make([]candidate, 0)
	for _, raw := range dataset.Resources {
		var meta dadosGovBrResource
		if err := json.Unmarshal(raw, &meta); err != nil {
			continue
		}
		if strings.ToUpper(strings.TrimSpace(meta.Format)) != wantFormat {
			continue
		}
		if strings.TrimSpace(meta.URL) == "" {
			continue
		}
		if needle != "" && !strings.Contains(strings.ToLower(meta.Name), needle) {
			continue
		}
		candidates = append(candidates, candidate{raw: raw, meta: meta})
	}
	if len(candidates) == 0 {
		return nil, dadosGovBrResource{}, false
	}

	sort.SliceStable(candidates, func(i, j int) bool {
		ti := parseDadosGovBrTime(candidates[i].meta.LastModified)
		tj := parseDadosGovBrTime(candidates[j].meta.LastModified)
		return ti.After(tj)
	})
	return candidates[0].raw, candidates[0].meta, true
}

func parseDadosGovBrTime(value string) time.Time {
	value = strings.TrimSpace(value)
	if value == "" {
		return time.Time{}
	}
	for _, layout := range []string{time.RFC3339Nano, time.RFC3339, "2006-01-02T15:04:05", dadosGovBrTimestampLayout} {
		if parsed, err := time.Parse(layout, value); err == nil {
			return parsed
		}
	}
	return time.Time{}
}

func dadosGovBrPreviewPayload(raw json.RawMessage) ([]byte, error) {
	var payload map[string]any
	if err := json.Unmarshal(raw, &payload); err != nil {
		return nil, fmt.Errorf("parse dados.gov.br resource: %w", err)
	}
	if value, ok := payload["metadata_modified"].(string); ok && value != "" {
		if parsed, err := time.Parse(dadosGovBrTimestampLayout, value); err == nil {
			payload["metadata_modified"] = parsed.UTC().Format("2006-01-02T15:04:05.000Z")
		}
	}
	encoded, err := json.Marshal(payload)
	if err != nil {
		return nil, fmt.Errorf("encode dados.gov.br preview payload: %w", err)
	}
	return encoded, nil
}

func fetchDadosGovBrPreview(ctx context.Context, payload []byte, slug string) ([]byte, string, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, dadosGovBrPreviewURL, bytes.NewReader(payload))
	if err != nil {
		return nil, "", err
	}
	for key, value := range dadosGovBrHeaders(slug, true) {
		req.Header.Set(key, value)
	}

	resp, err := dadosGovBrHTTPClient.Do(req)
	if err != nil {
		return nil, "", fmt.Errorf("national portal preview: %w", err)
	}
	defer func() { _ = resp.Body.Close() }()

	if resp.StatusCode != http.StatusOK {
		return nil, "", fmt.Errorf("national portal preview returned status %d", resp.StatusCode)
	}
	sample, err := io.ReadAll(io.LimitReader(resp.Body, int64(sourceprobe.DefaultSampleSz)))
	if err != nil {
		return nil, "", fmt.Errorf("national portal preview: %w", err)
	}
	if len(sample) == 0 {
		return nil, "", fmt.Errorf("national portal preview returned an empty sample")
	}
	return sample, strings.TrimSpace(resp.Header.Get("Content-Type")), nil
}
