# CI and local verification

## GitHub Actions

| Workflow | Triggers | Jobs |
|----------|----------|------|
| `.github/workflows/ci.yml` | push to `main`, pull request, manual dispatch | `security` (govulncheck), `go` (tests, race, DuckDB/GE/MinIO integrations, lint), `dbt` (offline pipeline), `quality` (docs status + GE bronze checkpoint) |
| `.github/workflows/source-health-bot.yml` | daily schedule (03:00 UTC) + manual dispatch | probes all catalog sources, tests, publishes reports to `main` |

CI runs with read-only permissions and non-persisted checkout credentials. The source-health workflow has write permissions only because it commits its reports.

## Local mirrors

| Command | Mirrors / purpose |
|---------|-------------------|
| `make verify` | fast gate: `test` + `lint` + `vulncheck` + `ci-docs-status` |
| `make ci-go` | Go tests, race tests for ingest/sourceprobe, DuckDB and GE integration |
| `make ci-minio` | Docker MinIO Put/List and DuckDB S3 smoke tests (with retries) |
| `make ci-dbt` | offline dbt seed/build/docs and collection sprint mirror |
| `make ci-docs-status` | README/OFFICIAL-SOURCES/checklists/docs links and local-artifact checks |
| `make ci-source-health-bot` | isolated `/tmp` source-health probe smoke (does not touch `docs/SOURCE-HEALTH.md`) |

`make lint` pins `golangci-lint` v2.12.2 through `go run`, matching the version used by CI. Dependabot groups updates for Go modules, GitHub Actions, and the Python toolchain; `dbt-core >=1.12.0` is intentionally ignored until its experimental-parser packaging issue is fixed upstream.
