package ibama

import "github.com/open-data-brazil/open-data-agro/internal/catalog"

// BuildProbeURL returns the ingest resource URL for an IBAMA catalog entry.
func BuildProbeURL(entry catalog.RegistryEntry) (string, error) {
	return ResolveURL(entry)
}

// ProbeHeaders returns HTTP headers for IBAMA probes.
func ProbeHeaders(_ catalog.RegistryEntry) map[string]string {
	return map[string]string{"Accept": "*/*"}
}
