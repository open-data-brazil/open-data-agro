# Troubleshooting

## `make lint` fails with a Go version mismatch

Run `make lint` (which uses the pinned `golangci-lint@v2.12.2` through `go run`) instead of a system `golangci-lint` binary. The local binary may have been built with an older Go version than `go.mod` targets.

## Source-health day-1 warnings

Day-1 warnings are transient by design. The bot retries failed probes once in a bounded second pass. CKAN sources can use `dados_gov_br_slug` to fall back to the official national portal metadata/preview and, when preview is unavailable, the official Power BI dashboard. Run `make ci-source-health-bot` for an isolated local probe that leaves `docs/SOURCE-HEALTH.md` untouched.

## CONAB legacy portal (`portaldeinformacoes.conab.gov.br`)

The legacy CONAB download host is periodically unstable or returns TLS/404 errors during maintenance. Keep the canonical URLs in the catalog, watch the source-health report, and avoid replacing them with unofficial mirrors. Prohort fallback files are published on the official `gov.br/conab` pages when the portal is down.

## Embrapa AgroAPI requires IPv6

`www.agroapi.cnptia.embrapa.br` currently answers on IPv6 while its IPv4 endpoint can time out. GitHub-hosted runners are IPv4-only; the probe reports a day-1 warning when IPv4 is unavailable. This is an upstream network limitation.

## `dbt-core` 1.12.x fails to install in CI

`dbt-core >=1.12.0` pulls `dbt-core-experimental-parser`, whose sdist downloads a wheel from GitHub releases and can fail with HTTP 403. The repo pins `1.11.11`, and Dependabot ignores `>=1.12.0` until upstream packaging is fixed.

## MinIO integration flakes

`scripts/ci/run_minio_integration.sh` retries transient connection resets after container startup up to three times. If MinIO never becomes healthy, inspect `docker compose logs minio`.

## Missing `agent-harness/` or `agent-rules/`

Those optional local agent directories are gitignored and not shipped in a fresh clone. Follow `AGENTS.md`, `CONTRIBUTING.md`, and `docs/` directly; only use the harness scripts if you installed them locally.
