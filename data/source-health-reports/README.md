# Source health reports

Daily output from `source-health-bot` (GitHub Action or `make source-health-bot`).

| File | Purpose |
|------|---------|
| `latest.json` | Most recent probe run (all outcomes + alerts) |
| `daily/YYYY-MM-DD.json` | Archived daily runs (90-day retention) |
| `job-summary.md` | CI / human summary |
| `CRITICAL-ALERTS.md` | Links unreachable 2+ consecutive days |
| `source-health/` | Per-dataset streak state |
| `probe-outcomes/` | Per-dataset last probe detail |

See [docs/SOURCE-HEALTH.md](../docs/SOURCE-HEALTH.md) for the latest status table.

## Probe fallbacks

- **`dados_gov_br_slug` (catalog field):** CKAN-backed datasets (ANTT, DNIT, BNDES, ANEEL, `transportes.mtr-bit-malha-rodoviaria`) also exist in the official national portal. The bot runs the agency probe and the fallback probe in parallel against `https://dados.gov.br/api/publico/conjuntos-dados/<slug>`, and tries the portal's server-side resource preview (`/api/publico/recurso/preview`) on the newest matching CSV resource. The agency probe wins when it responds first.
  - Preview returned a CSV sample → dataset is **OK** and its sample hash tracks data changes.
  - Preview sample unavailable (e.g. ANTT CKAN outage) → verifies the official Power BI dashboard resource listed in the dataset metadata through Power BI's public report model endpoint (`modelsAndExploration`), fingerprinting the report model refresh metadata → **OK**.
  - Neither live sample nor official dashboard could be verified, but metadata matches → **OK for link health** with `metadata_only` status; the metadata fingerprint tracks resource updates and the dataset is listed separately under "Metadata-only confirmations" in the job summary/report, never as an alert or "deprecated".
  - Metadata missing or mismatched → normal failure escalation (warning → critical).
- **Second-pass retry:** datasets still failing after the first pass are retried once in a bounded 2-minute pass (after a short delay) to absorb transient runner/network errors before reporting day-1 warnings.

## Automation

| Item | Value |
|------|-------|
| Schedule | Daily 03:00 UTC (00:00 America/Sao_Paulo) |
| Workflow | `.github/workflows/source-health-bot.yml` |
| Local run | `make source-health-bot` |
| Offline report check | `make ci-source-health-bot` |
| Publish | `make source-health-publish` (or auto in CI) |
| Direct push | Set `SOURCE_HEALTH_GITHUB_TOKEN` repo secret (PAT with `main` bypass) |
| EIA probe | Optional `EIA_API_KEY` secret for `eia.petroleum-prices` sample probe |
