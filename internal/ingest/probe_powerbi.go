package ingest

import (
	"context"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strings"

	"github.com/google/uuid"
	"github.com/open-data-brazil/open-data-agro/internal/sourceprobe"
)

const powerBIEmbedHostSuffix = "powerbi.com"

type powerBIModelsResponse struct {
	Models []struct {
		ID                int64   `json:"id"`
		DbName            string  `json:"dbName"`
		DisplayName       string  `json:"displayName"`
		LastRefreshTime   string  `json:"LastRefreshTime"`
		LastRefreshTimeMs string  `json:"lastRefreshTime"`
		SizeInMBs         float64 `json:"sizeInMBs"`
	} `json:"models"`
}

// probePowerBIDashboard verifies an official Power BI dashboard listed in the
// dataset metadata. It validates the report through Power BI's public model
// endpoint and fingerprints the report model refresh metadata.
func probePowerBIDashboard(ctx context.Context, resources []json.RawMessage) (sourceprobe.EndpointProbe, bool) {
	embedURL := findPowerBIEmbedURL(resources)
	if embedURL == "" {
		return sourceprobe.EndpointProbe{}, false
	}
	reportID, err := powerBIReportID(embedURL)
	if err != nil {
		return sourceprobe.EndpointProbe{}, false
	}
	html, err := powerBIGet(ctx, embedURL, nil)
	if err != nil {
		return sourceprobe.EndpointProbe{}, false
	}
	clusterURI, err := extractPowerBIClusterURI(html)
	if err != nil {
		return sourceprobe.EndpointProbe{}, false
	}
	modelsURL, err := buildPowerBIModelsURL(clusterURI, reportID)
	if err != nil {
		return sourceprobe.EndpointProbe{}, false
	}
	headers := map[string]string{
		"Accept":                "application/json, text/plain, */*",
		"Referer":               "https://app.powerbi.com/",
		"x-powerbi-resourcekey": reportID,
		"requestid":             uuid.NewString(),
		"activityid":            uuid.NewString(),
	}
	body, err := powerBIGet(ctx, modelsURL, headers)
	if err != nil {
		return sourceprobe.EndpointProbe{}, false
	}
	var payload powerBIModelsResponse
	if err := json.Unmarshal(body, &payload); err != nil || len(payload.Models) == 0 {
		return sourceprobe.EndpointProbe{}, false
	}
	model := payload.Models[0]
	fingerprint := sha256.Sum256([]byte(strings.Join([]string{
		reportID,
		fmt.Sprintf("%d", model.ID),
		model.DbName,
		model.DisplayName,
		model.LastRefreshTime,
		model.LastRefreshTimeMs,
		fmt.Sprintf("%g", model.SizeInMBs),
	}, "|")))
	lastModified := strings.TrimSpace(model.LastRefreshTime)
	if lastModified == "" {
		lastModified = strings.TrimSpace(model.LastRefreshTimeMs)
	}
	return sourceprobe.EndpointProbe{
		Role:         "source",
		URL:          embedURL,
		Status:       sourceprobe.ProbeOK,
		HTTPStatus:   http.StatusOK,
		SampleSHA256: hex.EncodeToString(fingerprint[:]),
		LastModified: lastModified,
		ContentType:  "application/vnd.powerbi.report",
	}, true
}

func findPowerBIEmbedURL(resources []json.RawMessage) string {
	for _, raw := range resources {
		var meta dadosGovBrResource
		if err := json.Unmarshal(raw, &meta); err != nil {
			continue
		}
		parsed, err := url.Parse(strings.TrimSpace(meta.URL))
		if err != nil || parsed.Host == "" {
			continue
		}
		host := strings.ToLower(parsed.Hostname())
		if host != powerBIEmbedHostSuffix && !strings.HasSuffix(host, "."+powerBIEmbedHostSuffix) {
			continue
		}
		if parsed.Query().Get("r") != "" {
			return meta.URL
		}
	}
	return ""
}

func powerBIReportID(embedURL string) (string, error) {
	parsed, err := url.Parse(embedURL)
	if err != nil {
		return "", err
	}
	token := strings.TrimRight(strings.TrimSpace(parsed.Query().Get("r")), "=")
	if token == "" {
		return "", fmt.Errorf("missing Power BI embed token")
	}
	for _, encoding := range []*base64.Encoding{base64.RawURLEncoding, base64.RawStdEncoding} {
		decoded, err := encoding.DecodeString(token)
		if err != nil {
			continue
		}
		var payload struct {
			ReportID string `json:"k"`
		}
		if json.Unmarshal(decoded, &payload) == nil && strings.TrimSpace(payload.ReportID) != "" {
			return strings.TrimSpace(payload.ReportID), nil
		}
	}
	return "", fmt.Errorf("invalid Power BI embed token")
}

func extractPowerBIClusterURI(html []byte) (string, error) {
	text := string(html)
	for _, marker := range []string{`"FixedClusterUri":"`, `resolvedClusterUri = '`} {
		start := strings.Index(text, marker)
		if start < 0 {
			continue
		}
		rest := text[start+len(marker):]
		quote := byte('"')
		if marker[len(marker)-1] == '\'' {
			quote = '\''
		}
		end := strings.IndexByte(rest, quote)
		if end > 0 {
			return rest[:end], nil
		}
	}
	return "", fmt.Errorf("power BI cluster URI not found")
}

func buildPowerBIModelsURL(clusterURI, reportID string) (string, error) {
	parsed, err := url.Parse(strings.TrimSpace(clusterURI))
	if err != nil || parsed.Scheme == "" || parsed.Host == "" {
		return "", fmt.Errorf("invalid Power BI cluster URI %q", clusterURI)
	}
	parsed.Host = strings.Replace(parsed.Host, "-redirect.", "-api.", 1)
	parsed.Path = "/public/reports/" + reportID + "/modelsAndExploration"
	parsed.RawQuery = "preferReadOnlySession=true"
	parsed.Fragment = ""
	return parsed.String(), nil
}

func powerBIGet(ctx context.Context, rawURL string, headers map[string]string) ([]byte, error) {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, rawURL, nil)
	if err != nil {
		return nil, err
	}
	req.Header.Set("User-Agent", sourceprobe.UserAgent)
	for key, value := range headers {
		req.Header.Set(key, value)
	}
	if req.Header.Get("Accept") == "" {
		req.Header.Set("Accept", "text/html,application/xhtml+xml,*/*")
	}
	resp, err := dadosGovBrHTTPClient.Do(req)
	if err != nil {
		return nil, err
	}
	defer func() { _ = resp.Body.Close() }()
	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("power BI returned status %d", resp.StatusCode)
	}
	return io.ReadAll(io.LimitReader(resp.Body, dadosGovBrMaxBodyBytes))
}
