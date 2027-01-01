package ingest

import (
	"context"
	"net/http"
	"net/http/httptest"
	"sync/atomic"
	"testing"

	"github.com/open-data-brazil/open-data-agro/internal/catalog"
)

func TestProbeAllRetriesTransientFailure(t *testing.T) {
	var requests atomic.Int32
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		if requests.Add(1) == 1 {
			w.WriteHeader(http.StatusNotFound)
			return
		}
		_, _ = w.Write([]byte("ok sample"))
	}))
	defer server.Close()

	origDelay := probeRetryDelay
	probeRetryDelay = 0
	t.Cleanup(func() { probeRetryDelay = origDelay })

	url := server.URL + "/download/test.csv"
	entry := catalog.RegistryEntry{
		DatasetID:       catalog.MustParseDatasetID("mapa.agrofit-produtos-tecnicos"),
		SourceURL:       url,
		SourcePortalURL: url,
		Format:          catalog.FormatCSV,
	}
	reg := catalog.NewRegistry([]catalog.RegistryEntry{entry})
	outcomes := ProbeAll(context.Background(), reg, 1)
	if len(outcomes) != 1 || !outcomes[0].OverallOK {
		t.Fatalf("expected retry to recover transient failure, got %+v", outcomes)
	}
	if requests.Load() != 2 {
		t.Fatalf("expected 2 requests (first pass + retry), got %d", requests.Load())
	}
}
