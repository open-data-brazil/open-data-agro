# Changelog

All notable changes to **Open Data Agro** are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

**License:** MIT — 100% open source. See [LICENSE](LICENSE) and [docs/OPEN-SOURCE.md](docs/OPEN-SOURCE.md).

---

## [Unreleased]

### Fixed

- **Source-health commit message** — runs with day-1 warnings but no updated samples no longer produce an "all links OK" suggested commit message.
- **CI security scan** — CI Go toolchain pinned to `1.26.12` and vulnerable modules updated (`golang.org/x/net`, `golang.org/x/text`, `excelize/v2`, `klauspost/compress`, `andybalholm/brotli`); `govulncheck ./...` now reports no vulnerabilities.
- **Source health bot workflow** — critical upstream-source alerts are published in the job summary and `CRITICAL-ALERTS.md` without failing the scheduled workflow; `source-health-bot` exits 0 after writing reports.
- **Source probe alignment** — IBAMA probes now check the direct resource URLs used by ingest (`licencas-ambientais`, `autos-infracao`); CEPEA probes check the official portal first and fall back to the Notícias Agrícolas mirror.
- **SISFOGO source migration** — `ibama.sisfogo-incendios` now uses the official IBAMA Azure Blob CSV (`SISFOGO_ROI/sisfogo_roi.csv`, 418,525 rows × 38 columns verified) and the `dados.gov.br/dados/conjuntos-dados/sisfogo-roi` catalog page; the old `dadosabertos.ibama.gov.br/dados/SISFOGO/ROI.csv` URL returns 403.
- **National open data portal fallback** — CKAN catalog entries can declare `dados_gov_br_slug` (ANTT, DNIT, BNDES, `transportes.mtr-bit-malha-rodoviaria`); the agency probe and `dados.gov.br` metadata/resource-preview fallback race, so geo-blocked or unreachable agency hosts cannot stall the bot. DNIT and BNDES are verified against live CSV previews; when the preview sample is unavailable (e.g. ANTT December 2026 outage), the bot verifies the official Power BI dashboard listed in the dataset metadata (public report model endpoint, model refresh fingerprint) → OK. Metadata-only confirmation remains the last-resort link-health fallback (counted as OK, listed transparently, metadata fingerprint tracks updates, never an alert).
- **CI artifact upload** — `actions/upload-artifact` updated from v5 to v7, removing the Node.js 20 deprecation annotation.
- **dbt-core pin** — kept `dbt-core==1.11.11` (and ignored `>=1.12.0` in Dependabot) because 1.12.x pulls `dbt-core-experimental-parser`, whose sdist downloads a GitHub release wheel and fails pip install with HTTP 403 in CI; `dbt-duckdb>=1.12.0` remains compatible.
- **MinIO CI flake guard** — `scripts/ci/run_minio_integration.sh` retries the Put/List and DuckDB S3 smoke tests up to three times to absorb transient connection resets right after MinIO startup.
- **CI cache and local parity** — GitHub Actions Python jobs now cache pip downloads keyed by `toolchain/python-requirements.txt`; `make ci-go` runs the same ingest/sourceprobe race tests as CI.
- **Source probe retries** — `connection refused` is now treated as retryable in source probes and ANP downloads, preventing transient CDN/TLS refusals from raising false day-1 warnings.
- **CI DuckDB CLI path** — `make duckdb-install` now symlinks `.local/bin/duckdb` to the pinned `~/.duckdb/cli/$(DUCKDB_VERSION)/duckdb` (with `latest` fallback) and verifies the binary; fixes broken `latest` symlink that failed go DuckDB integration and `analytics-init` on main.

### Added

- **Docs integrity and contributor workflow** — fixed five broken relative links, added `check_docs_links.py` (211 links) and `check_workflow_permissions.py` to `ci-docs-status`; added ADR template/index, `docs/CI.md`, `docs/TROUBLESHOOTING.md`, bug/feature issue templates, `.gitattributes`, and refreshed stale NEW-PROJECT-CHECKLIST dataset/toolchain counts.
- **Test coverage for untested packages** — added unit tests for `alerts`, `antaq`, `copernicus`, `db`, `embrapa`, `japan`, `mexico`, `sagis`, `wto`, `cmd/processor`, and `cmd/seed`, plus markdown escaping, Origin derivation, healthy no-retry, and retry-classification tests.
- **CI and local gate hardening** — `GOVULNCHECK_VERSION` Make variable; CI security job calls `make vulncheck`; added `ci-shellcheck` and Python `compileall` gates to `make verify` and CI; publish script runs `git diff --cached --check`; MinIO health failures dump container logs; benchmark profile schema validation added.
- **Small runtime fixes** — Markdown table escaping for `CRITICAL-ALERTS.md`, dynamic `Origin` header for `dados.gov.br` fallback, non-2xx webhook delivery logging, and `connection refused` retry classification for ANTAQ and Embrapa clients.
- **Source-health second-pass retry** — datasets that fail the first probe pass are retried once in a bounded 2-minute pass to absorb transient network errors; workflow timeout raised to 20 minutes.
- **Atomic report/state writes** — source-health reports, docs, health states, and probe outcomes now use temp-file + rename writes so interruptions cannot leave partial JSON/Markdown.
- **Source-health robustness** — `dados_gov_br_slug` fallback format now falls back to the catalog `format` (XLSX/CSV/etc.), `Run` validates `run_date`, generated maintenance guidance documents fallback fields/commands, and retry classification has table-driven tests.
- **Makefile gates and legacy checks** — added `make vulncheck`, `make verify` (tests + lint + govulncheck + docs status); `make lint` now pins `golangci-lint` v2.12.2 via `go run` to match CI; `ci-docs-status` now also runs data-history, benchmark, Prohort and Phase 6 checks; local-only check scripts skip gracefully when untracked `.local/` artifacts are absent.
- **Dependency hygiene** — merged Dependabot PRs #12 (`numpy>=2.6.0`) and #13 (`pyarrow>=27.0.0`); grouped future pip toolchain updates; removed the obsolete `rogpeppe/go-internal` replace directive.
- **Source-health report isolation and CLI validation** — `--report-dir` runs no longer overwrite `docs/SOURCE-HEALTH.md` unless `--docs-path` is set or the default report directory is used; `source-health-bot` validates `--report-dir`, `--concurrency`, and `--run-date`; archive pruning and custom-docs behavior are covered by tests.
- **Repository quality gates** — fixed `check_readme_status.py` (dynamic active-catalog count), `check_official_sources_status.py` (skips `_deferred/` and treats untracked `.local` vision doc as optional) and `check_implementation_plan.py` (SKIP when local plan absent); added `make ci-docs-status` and wired it into the CI `quality` job.
- **Docs and contributor hygiene** — refreshed docs index/agent notes, `.env.example` stack pins, `SECURITY.md`, and `CONTRIBUTING.md`; added PR template, `.editorconfig`, and catalog validation for all `dados_gov_br_slug` entries.
- **CI hardening and status badges** — CI now uses least-privilege `contents: read` permissions, non-persisted checkout credentials, per-job timeouts, and manual `workflow_dispatch`; README shows CI and Source health badges; Dependabot is configured for Go modules, GitHub Actions, and Python toolchain requirements.
- **Metadata-only outcome consistency** — `probeDataset` marks metadata-only fallback outcomes as `OverallOK` (matching the health summary metric) and retry/update behavior is covered by additional unit tests.
- **Docs and fallback tests** — README and AGENTS.md now clarify that the optional agent harness directories are local/gitignored; README documents `make source-health-bot`; added tests for Power BI embed token/cluster URI parsing and official host checks.
- **ANEEL fallback and race coverage** — `aneel.tarifas-energia` now falls back to the `dados.gov.br` `bandeiras-tarifarias` metadata/preview (fixes transient ANEEL host timeouts from CI); added an end-to-end preview→Power BI fallback test and a `go test -race` step for `internal/ingest` and `internal/sourceprobe` in CI.
- **IPEA over HTTPS** — IPEA Data OData4 base URL, portal URL and catalog entry switched from HTTP to HTTPS, avoiding transient port-80 timeouts from CI networks.
- **Source health observability** — `source-health-bot` prints metadata-only confirmations and individual alerts to stdout, and report rendering plus metadata-only update detection are covered by unit tests.
- **Real hardware ML (Phase 32 Track R):** CEPEA soja Paranaguá history rebuild + local soy feature mart + `make ml-train-soy-real-full` (B3 gate PASS on hardware; CEPEA DB export still Cloudflare-blocked — live mirror + anchors + research bridges)
- **Real frete forecast (Phase 32 Track F):** CONAB frete walk-forward LightGBM (`scripts/ml/*frete*`), hardware run on local gold, `make ml-train-frete` / `make ci-ml-frete`
- **Price early-warning models (Phase 31 / Epic C):** LightGBM point + quantile walk-forward (`scripts/ml/train_soy.py`), B3 gate vs seasonal-naive, SHAP/ablation + early-warning eval reports, registry under `.local/ml/`; `make ml-train-soy` / `make ci-ml-train-soy` (`toolchain/python-requirements-ml.txt`)
- **ML training dataset (Phase 30 / Epic B):** walk-forward soy daily export (`scripts/ml/`), frozen targets/features/success gate in UC-ML-001, baselines + lagged correlations, `make ml-dataset-export` / `make ci-ml-dataset-export`; REFRESH-POLICY notes data refresh ≠ ML retrain
- **Analytics crossing (Phase 20 / Epic A):** cross-source dbt layer (`int_cross__*`, `dim_municipio`, `mart_ml__soy_daily_features`, `mart_cross__soja_features_monthly`); UC-ML-001 + ADR 005; CEPEA CC BY-NC commercial note; leakage + grain tests; `make analytics-crossing-mvp` / `make ci-analytics-crossing-mvp` — analytics marts only (not new official sources)
- **Unified DB wave 5 signoff (Phase 58):** `scripts/ci/verify_wave5_gold_manifest.py`, `WAVE5_TABLES` + `--wave5` spot-check, `make br-sources-wave-5-mvp`, `make ingestor-signoff-wave-5-mvp` + `make ci-ingestor-signoff-wave-5-mvp` (29 gold marts); wave 5 tables in [docs/POSTGRES-UNIFIED-SYNC.md](docs/POSTGRES-UNIFIED-SYNC.md)
- **BR sources wave 5 env/logistics (Phase 54):** `ibama.sisfogo-incendios`, `ibama.licencas-ambientais`, `ibama.autos-infracao`, `ana.pluviometria-redes`, `embrapa.agroapi-agrofit`, `transportes.mtr-bit-malha-shapefile` — IBAMA/Embrapa/ANA/transportes clients, GE suites, dbt marts, DuckDB views, `make br-sources-wave-5-env-logistics-mvp` + `make ci-br-sources-wave-5-env-logistics-mvp`; Embrapa AgroAPI via `EMBRAPA_AGROAPI_KEY`; autos ZIP year chunk via `--from-year` / `IBAMA_AUTOS_BULK_PATH`
- **BR sources wave 5 MAPA (Phase 52):** `mapa.sipeagro-estabelecimentos`, `mapa.sipeagro-produtos`, `mapa.sigef-producao-sementes`, `mapa.sigef-areas`, `mapa.sisser-seguro-rural` — CKAN merge clients, GE suites, dbt marts, DuckDB views, `make br-sources-wave-5-mapa-mvp` + `make ci-br-sources-wave-5-mapa-mvp`
- **BR sources wave 5 IBGE (Phase 53):** `ibge.ppm-efetivo-rebanhos`, `ibge.ppm-vacas-ordenhadas`, `ibge.ppm-ovinos-tosquiados`, `ibge.ppm-aquicultura`, `ibge.pam-precos-produtor`, `ibge.pam-culturas-estendidas`, `ibge.lspa-rendimento-medio`, `ibge.censo-agro-area-uso-solo`, `ibge.censo-agro-maquinario`, `ibge.pnad-rural-renda-ocupacao` — full E2E pipelines, GE suites, dbt marts, DuckDB views, `make br-sources-wave-5-ibge-mvp` + `make ci-br-sources-wave-5-ibge-mvp`
- **Source discovery wave 5 (Phase 51):** `.local/SOURCE-DISCOVERY-CATALOG.md` wave 5 section (40 fichas, 32 approved); `DISCOVERY-REPORT-WAVE5.md` + updated `SOURCE-GAP-MATRIX-WAVE5.md`; live probe gate `scripts/ci/verify_wave5_discovery_probe.py`; routes to Phases 52–58 (ingestor only — no IA)
- **Source health bot:** daily probe of all catalog `source_url` / portal links via GET sample (4 KiB, same User-Agent as ingest); reports in `data/source-health-reports/`, auto-generated [docs/SOURCE-HEALTH.md](docs/SOURCE-HEALTH.md); `make source-health-bot` + GitHub Action `.github/workflows/source-health-bot.yml` (03:00 UTC) commits to `main` with deprecated/updated summary or all-OK timestamp
- **Ingestor signoff wave 4 (Phase 50):** `make ingestor-signoff-wave-4-mvp` + `make ci-ingestor-signoff-wave-4-mvp` — chains wave 4 BR + international MVPs, `verify_wave4_gold_manifest.py`, DuckDB spot-check for 20 marts; wave 4 tables documented in [docs/POSTGRES-UNIFIED-SYNC.md](docs/POSTGRES-UNIFIED-SYNC.md)
- **International sources wave 4 (Phase 49):** `cftc.cot-agricultural-futures`, `jrc.mars-crop-yield`, `wto.its-trade-statistics`, `fao.giews-crop-prospects`, `fao.amis-market-monitor`, `sagis.grain-supply-statistics`, `japan.maff-ag-trade`, `mexico.siap-produccion-agricola`, `fred.commodity-indexes`, `nasa.power-agroclimatology`, `copernicus.era5-agroclimate`, `noaa.gpcc-precipitation` — full E2E pipelines, GE suites, dbt marts, DuckDB views, `make international-sources-wave-4-mvp` + `make ci-international-sources-wave-4-mvp`
- **BR sources wave 4 (Phase 48):** `ibge.censo-agro-estabelecimentos`, `ibge.pnad-continua-rural`, `suframa.comercio-mercadorias-zfm`, `transportes.mtr-bit-malha-rodoviaria`, `mapa.sif-abate-estatisticas`, `ons.carga-energetica`, `inpe.deter-alertas-desmatamento`, `dnit.condicoes-conservacao-rodovias` — full E2E pipelines, GE suites, dbt marts, DuckDB views, `make br-sources-wave-4-mvp` + `make ci-br-sources-wave-4-mvp`
- **Source discovery wave 4 (Phase 47):** `.local/SOURCE-DISCOVERY-CATALOG.md` wave 4 section (18 new candidates, 104+ total); `DISCOVERY-REPORT-WAVE4.md` + `GAP-MATRIX-WAVE4.md`; routes to Phases 48–50 (ingestor only — no IA)
- **Ingestor signoff wave 3 (Phase 46):** `make ingestor-signoff-wave-3-mvp` + `make ci-ingestor-signoff-wave-3-mvp` — chains wave 3 BR + international MVPs, `verify_wave3_gold_manifest.py`, DuckDB spot-check for 10 marts; wave 3 tables documented in [docs/POSTGRES-UNIFIED-SYNC.md](docs/POSTGRES-UNIFIED-SYNC.md)
- **International sources wave 3 (Phase 45):** `oecd-fao.ag-outlook`, `fao.food-price-index`, `argentina.magyp-producion-granos` — full E2E pipelines, GE suites, dbt marts, DuckDB views, `make international-sources-wave-3-mvp` + `make ci-international-sources-wave-3-mvp`; IMF PCPS, Paraguay BCP, Uruguay INE, NOAA GPCC, China NBS, USDA AMS, Baltic BDI deferred (verified blockers)
- **BR sources wave 3 (Phase 44):** `dnit.snv-rodovias-federais`, `ipea.series-macro-regionais`, `ibge.pevs-producao-vegetal`, `ibge.ppm-producao-municipal`, `aneel.tarifas-energia`, `bndes.financiamento-agro`, `inmet.sequia-monitor` — full E2E pipelines, GE suites, dbt marts, DuckDB views, `make br-sources-wave-3-mvp` + `make ci-br-sources-wave-3-mvp`; `inpe.cptec-indices-climaticos`, `mapa.sigef-areas`, `embrapa.solos-brasil` remain deferred (no stable bulk URL)
- **Source discovery wave 3 (Phase 43):** `.local/SOURCE-DISCOVERY-CATALOG.md` wave 3 section (18 new candidates, 86 total); status sync for 28 implemented fichas; `DISCOVERY-REPORT-WAVE3.md` + `GAP-MATRIX-WAVE3.md`; routes to Phases 44–46 (ingestor only — no IA)
- **Ingestor signoff (Phase 42):** `make ingestor-signoff-mvp` + `make ci-ingestor-signoff-mvp`; `scripts/ci/spot_check_analytics.py` for PostgreSQL `analytics.*` row/date spot-checks
- **International sources wave 2 (Phase 41):** `igc.goi-index`, `usda.gats-trade`, `eurostat.ag-prices`, `argentina.bcra-cambio` — full E2E pipelines, GE suites, dbt marts, DuckDB views, `make international-sources-wave-2-mvp` + `make ci-international-sources-wave-2-mvp`
- **BR sources wave 2 (Phase 40):** `mapa.agrofit-produtos-formulados`, `mapa.agrofit-produtos-tecnicos`, `ana.hidrologia-series`, `antaq.movimentacao-carga-portuaria` — full E2E pipelines, GE suites, dbt marts, DuckDB views, `make br-sources-wave-2-mvp` + `make ci-br-sources-wave-2-mvp`; CONAB re-audit confirms no separate private-stocks bulk file on portal
- **Source discovery wave 2 (Phase 39):** `.local/SOURCE-DISCOVERY-CATALOG.md` wave 2 section (≥20 new candidates); `DISCOVERY-REPORT-WAVE2.md`; phases 40–42 planned

### Added (prior wave)

- **International new sources (Phase 38):** `eia.petroleum-prices` (P0), `usda.wasde`, `igc.goi-index`, `un.comtrade-bulk` (P1) — full ingest + GE + dbt + DuckDB; `make international-new-sources-mvp` + `make ci-international-new-sources-mvp`
- **BR new sources (Phase 37):** `ibge.lspa-area-producao`, `bcb.sgs-selic` — IBGE LSPA SIDRA 6588 monthly UF production + BCB Selic SGS 11, GE suites, dbt marts, DuckDB views, `make br-new-sources-mvp` + `make ci-br-new-sources-mvp`
- **International extended (Phase 36):** `fao.producao-agro`, `fao.comercio-agro`, `worldbank.ag-indices` — FAOSTAT annual bulk + Pink Sheet agriculture indices, GE suites, dbt marts, DuckDB views, `make international-extended-mvp` + `make ci-international-extended-mvp`
- **BR comex extended (Phase 35):** `mdic.comex-importacao-ncm-mes`, `mdic.comex-exportacao-uf-ncm`, `mdic.comex-importacao-diesel-ncm` — Comex Stat import/UF export API client, GE suites, dbt marts, DuckDB views, `make mdic-comex-extended-mvp` + `make ci-mdic-comex-extended-mvp`
- **BR logistics extended (Phase 34):** `antt.volume-trafego-pedagio` (P0) and `antt.receita-por-praca` (P1) — CKAN name/year resolver, GE suites, dbt marts, DuckDB views `analytics.antt_volume_trafego_pedagio` / `analytics.antt_receita_por_praca`, `make br-logistica-extended-mvp` + `make ci-br-logistica-extended-mvp`; `antt.tarifas-pedagio` deferred (CKAN package 404)
- **Collection hardening (Phase 33):** [docs/DATA-HISTORY-RANGES.md](docs/DATA-HISTORY-RANGES.md) — per-dataset source min years and `--from` backfill reference; CONAB portal audit; `make collection-hardening-mvp` + `make ci-collection-hardening-mvp`; `scripts/ci/check_data_history_ranges.py` wired into `ci-dbt`
- **BCB PTAX history:** catalog `start_date` / `period_start` aligned to **1984** per official SGS series limits

### Added (prior)

- Agent harness (`agent-rules/`, `agent-harness/`, `.cursor/rules/`)
- Project governance docs (MIT license, SECURITY, CONTRIBUTING, CODE_OF_CONDUCT)
- Basic documentation scaffold (`docs/`, `AGENTS.md`, `README.md`)
- **CONAB Produção Agrícola (Phase 10 MVP):** `producao-agricola.yaml` catalog, official column mapping, golden test vectors, GE suites for grãos, `mart_conab__serie_historica_graos`, `make conab-mvp` offline pipeline
- **CONAB Mercado (Phase 11 MVP):** `mercado.yaml` catalog (8 datasets), full pipeline for `conab.oferta-demanda`, `make conab-mercado-mvp`
- **CONAB Mercado preços semanal UF (Phase 11 P1):** full pipeline for `conab.precos-agropecuarios-semanal-uf`, ISO-8859-1 → UTF-8 for portal TXT, `make conab-mercado-precos-mvp`
- **CONAB Mercado preços semanal município (Phase 11 P1):** full pipeline for `conab.precos-agropecuarios-semanal-municipio`, `cod_ibge` zero-padded in dbt, `make conab-mercado-precos-mvp`
- **CONAB Mercado preços mensal UF (Phase 11 P1):** full pipeline for `conab.precos-agropecuarios-mensal-uf`, monthly grain without `semana`, `make conab-mercado-precos-mvp`
- **CONAB Mercado preços mensal município (Phase 11 P1):** full pipeline for `conab.precos-agropecuarios-mensal-municipio`, `cod_ibge` zero-padded in dbt, `make conab-mercado-precos-mvp`
- **CONAB Mercado preços mínimos (Phase 11 P2):** full pipeline for `conab.precos-minimos`, vigency-period grain, `make conab-mercado-precos-minimos-mvp`
- **CONAB Prohort (Phase 11 P3):** full pipeline for `conab.prohort-diario` and `conab.prohort-mensal`, CEASA horticulture prices/trade, `make conab-mercado-prohort-mvp`
- **CONAB Frete (Phase 13 P1):** full pipeline for `conab.frete`, origin/destination IBGE grain, `make conab-armazenamento-logistica-mvp`
- **CONAB Capacidade Estática (Phase 13 P1):** full pipeline for `conab.serie-historica-capacidade-estatica`, UF × year grain from legacy `.xls`, `make conab-armazenamento-logistica-mvp`
- **CONAB Abastecimento + ANP combustíveis (Phase 12 MVP):** `abastecimento.yaml` (3 datasets), `anp/combustiveis.yaml` (2 datasets), full pipeline for all five datasets including operações and vendas balcão, `make conab-abastecimento-mvp`
- **ANP combustíveis standalone (Phase 12 P2):** `make anp-mvp` for LPC médios/postos only — `scripts/ci/seed_anp_silver.py`, `dbt-build-anp`, DuckDB views `analytics.anp_combustiveis_*`
- **CI ANP combustíveis (Phase 12 P2):** `make ci-anp-mvp` in GitHub Actions `dbt` job — mirrors offline ANP pipeline with isolated `/tmp` lake
- **P1 collection sprint (Waves 0–2):** `make p1-collection-mvp` — IBGE localidades (UF/região/meso/micro) + CONAB preços municipais + frete/capacidade with `validate-codigo-ibge`
- **CI P1 collection (sprint Waves 0–2):** `make ci-p1-collection-mvp` in GitHub Actions `dbt` job — mirrors offline collection pipeline with isolated `/tmp` lake
- **Macro collection (Phases 17–19):** `make collection-macro-mvp` — INMET climate + BCB SGS + CEPEA indicators in one offline lake with DuckDB analytics smoke
- **CI macro collection (Phases 17–19):** `make ci-collection-macro-mvp` in GitHub Actions `dbt` job — mirrors offline INMET/BCB/CEPEA pipeline with isolated `/tmp` lake
- **Full collection sprint exit:** `make collection-full-mvp` — runs `p1-collection-mvp`, `collection-macro-mvp`, `ibge-pam-mvp`, and `anp-mvp` end-to-end
- **MDIC Comex exportação agro (Phase 21):** `mdic.comex-exportacao-ncm-mes` — Comex Stat API client, GE suite, dbt mart, DuckDB view `analytics.mdic_comex_exportacao_ncm_mes`, `make mdic-comex-mvp` + `make ci-mdic-comex-mvp`
- **ANTT praças de pedágio (Phase 22):** `antt.pracas-pedagio` — CKAN CSV resolver, GE suite, dbt mart, DuckDB view `analytics.antt_pracas_pedagio`, `make dnit-antt-logistica-mvp` + `make ci-dnit-antt-logistica-mvp`
- **MAPA ZARC tábua de risco (Phase 23):** `mapa.zarc-tabua-risco` — CKAN latest-safra CSV resolver, GE suite, dbt mart, DuckDB view `analytics.mapa_zarc_tabua_risco`, `make mapa-dados-mvp` + `make ci-mapa-dados-mvp`
- **B3 futuros agro (Phase 24):** `b3.futuro-soja`, `b3.futuro-milho`, `b3.futuro-boi` — SPRD BVBG.187 parser, GE suites, dbt marts, DuckDB views `analytics.b3_futuro_*`, `make b3-futuros-mvp` + `make ci-b3-futuros-mvp`
- **USDA FAS PSD (Phase 25):** `usda.psd-soja`, `usda.psd-milho`, `usda.psd-trigo` — AMIS SOAP parser, GE suites, dbt marts, DuckDB views `analytics.usda_psd_*`, `make usda-psd-mvp` + `make ci-usda-psd-mvp`
- **FAO FAOSTAT prices (Phase 26):** `fao.prices-agro` — bulk normalized CSV parser, GE suite, dbt mart, DuckDB view `analytics.fao_prices_agro`, `make fao-faostat-mvp` + `make ci-fao-faostat-mvp`
- **World Bank Pink Sheet (Phase 27):** `worldbank.pink-sheet-monthly` — XLSX unpivot parser, GE suite, dbt mart, DuckDB view `analytics.worldbank_pink_sheet_monthly`, `make worldbank-commodities-mvp` + `make ci-worldbank-commodities-mvp`
- **NOAA climate indices (Phase 28):** `noaa.enso-indices`, `noaa.global-temp-anomaly` — ONI ASCII + NCEI CSV parsers, GE suites, dbt marts, DuckDB views `analytics.noaa_enso_indices` / `analytics.noaa_global_temp_anomaly`, `make noaa-climate-mvp` + `make ci-noaa-climate-mvp`
- **Unified PostgreSQL (Phase 29):** `processor sync-postgres`, migration `000005_analytics_schema`, manifest tables, join-key indexes, `make unified-db-sync` + `make ci-unified-db-sync` — see [docs/POSTGRES-UNIFIED-SYNC.md](docs/POSTGRES-UNIFIED-SYNC.md)
- **Roadmap sync:** `docs/ROADMAP.md` updated to reflect Go local-first stack, phases 0–19 status, and CI/collection sprint exit targets
- **Phase TASKS bulk sync:** `.local/phases/*/TASKS.md` checkboxes aligned with repo reality (phases 10–13, 15–17, sprint progress table)
- **CONAB Armazenamento e Logística (Phase 13 MVP):** `armazenamento-logistica.yaml` (3 datasets), legacy `.xls` ingest, full pipeline for `conab.armazenagem`, `make conab-armazenamento-mvp`
- **CONAB Agricultura Familiar (Phase 14 MVP):** `agricultura-familiar.yaml` (2 PAA datasets), full pipeline for entregas and propostas, `make conab-agricultura-familiar-mvp`
- **IBGE Localidades (Phase 15):** full E2E for municipios + UFs + regiões + meso/micro — dbt marts, DuckDB views `analytics.ibge_localidades_*`, `make ibge-localidades-mvp`
- **IBGE Localidades live smoke (Phase 15 P2):** `make ibge-localidades-live-smoke` — live ingestor for all five localidades datasets + `scripts/ci/check_ibge_localidades_bronze.py` row-count gate
- **validate-codigo-ibge-lake:** `make validate-codigo-ibge-lake` — cross-check CONAB/PAM `cod_ibge` against full `./lake` municipios mart (~5.5k rows)
- **Ingestor stress benchmark:** `make benchmark-ingestor-fast10-stress` — fast10 plus large CONAB tables (`operacoes-comercializacao`, `prohort-diario`) via `scripts/benchmark/profiles/fast10-stress.json`
- **IBGE cod_ibge validation (Phase 15 P4):** `scripts/quality/validate_codigo_ibge.py` cross-checks CONAB gold marts against `mart_ibge__localidades_municipios`, `make validate-codigo-ibge`
- **CONAB Mercado cod_ibge validation (Phase 11 P4):** `validate-codigo-ibge` wired into `conab-mercado-full-mvp`, `conab-mercado-precos-mvp`, and `conab-mercado-prohort-mvp`; shared `scripts/ci/reference_municipios.py` for CI seeds
- **CONAB Armazenamento cod_ibge validation (Phase 13 P4):** `validate-codigo-ibge` wired into `conab-armazenamento-mvp` and `conab-armazenamento-logistica-mvp`; frete origin/destination and armazenagem `cod_ibge` checked against IBGE localidades
- **CONAB Abastecimento + PAA cod_ibge validation (Phase 12/14 P4):** `validate-codigo-ibge` wired into `conab-abastecimento-mvp` and `conab-agricultura-familiar-mvp`; estoques públicos and Alimenta Brasil propostas checked against IBGE localidades
- **CONAB Produção cod_ibge validation (Phase 10 P4):** `validate-codigo-ibge` wired into `conab-mvp`; custo de produção `cod_ibge` checked against IBGE localidades
- **CI cod_ibge validation (Phase 15 P5):** `make ci-validate-codigo-ibge` seeds all CONAB marts with `cod_ibge`, runs dbt gold build, and cross-checks in GitHub Actions `dbt` job
- **CI PAM codigo_ibge validation (Phase 16 P4):** `ci-validate-codigo-ibge` extended with IBGE PAM gold marts (`codigo_ibge` vs localidades reference)
- **CONAB Mercado CI consolidation (Phase 11 §7):** `dbt-build-mercado` covers all 8 mercado marts, `conab-mercado-full-mvp`, committed `scripts/benchmark/profiles/fast10.json` with `precos-semanal-uf` + `frete`
- **IBGE PAM (Phase 16):** full E2E for area-quantidade, rendimento-valor, estabelecimentos — dbt marts, DuckDB views `analytics.ibge_pam_*`, `make ibge-pam-mvp`
- **CI IBGE PAM (Phase 16):** `make ci-ibge-pam-mvp` in GitHub Actions `dbt` job — mirrors offline PAM pipeline with `validate-codigo-ibge` on isolated `/tmp` lake
- **INMET Clima Histórico (Phase 17):** full E2E for station catalogs, BDMEP diário/mensal, pacote-anual-automaticas — dbt marts, DuckDB views, `make inmet-clima-mvp`
- **BCB Séries Macro (Phase 18):** full E2E for IPCA, IPCA 12m, IGP-M, PTAX compra/venda — dbt marts, DuckDB views, `make bcb-sgs-mvp`
- **CEPEA Preços Agro (Phase 19):** full E2E for soja Paranaguá/PR, milho, boi gordo — dbt marts, DuckDB views, `make cepea-indicadores-mvp`
- **Roadmap sync:** `docs/ROADMAP.md` updated to reflect Go local-first stack, phases 0–19 status, and CI/collection sprint exit targets
- **CI dbt mirror:** `make ci-dbt` extended with `ci-validate-codigo-ibge` and `ci-collection-full-mvp` to match GitHub Actions `dbt` job locally
- **Phase TASKS bulk sync:** `.local/phases/*/TASKS.md` checkboxes aligned with repo reality (phases 10–13, 15–17, sprint progress table)
- **OFFICIAL-SOURCES status sync:** normalized all dataset rows to `**Pn — implemented**`; added `scripts/ci/check_official_sources_status.py` gate
- **Benchmark docs sync:** `.local/benchmark/README.md` paths → `scripts/benchmark/profiles/`; fast10=16 / fast10-stress=18; `make benchmark-ingestor-fast10-stress` documented; `scripts/ci/check_benchmark_profiles.py` gate
- **IMPLEMENTATION-PLAN sync:** Phases 15–19 documented as full E2E with `make *-mvp` gates; grãos DoD marked complete; `scripts/ci/check_implementation_plan.py` gate
- **README sprint exit:** status + quick start updated for Phases 0–19 collection complete; `scripts/ci/check_readme_status.py` gate
- **Phase 6 quality docs:** GE vs `validate_codigo_ibge.py` split in phase README + `scripts/quality/README.md`; `scripts/ci/check_phase6_quality_docs.py` gate
- **NEW-PROJECT-CHECKLIST sync:** updated for Go local-first post-collection state; `scripts/ci/check_new_project_checklist.py` gate
- **Prohort OFFICIAL-REFERENCE:** live portal column mapping for `conab.prohort-diario` + `conab.prohort-mensal`; `scripts/ci/check_prohort_official_reference.py` gate
- **Phase 20 scaffold:** `.local/phases/20-analytics-crossing/` for post-collection analytics crossing (DATA-CROSSING-VISION); `scripts/ci/check_phase20_scaffold.py` gate
- **MinIO CI integration (Phase 2):** `make ci-minio` — Docker MinIO, bronze S3 Put/List, DuckDB `s3://` smoke; GitHub Actions `go` job; `scripts/ci/check_minio_ci.py` gate
- **R2 production runbook (Phase 2):** `infra/r2/README.md` deploy runbook, `make validate-r2-env` / `make ci-validate-r2-env`, optional `R2_INTEGRATION` live smoke; `scripts/ci/check_r2_runbook.py` gate
- **Delta Lake silver versioning (Phase 3):** `DELTA_MIN_VERSIONS` wired in `scripts/delta/promote.py`, append + DuckDB time-travel tests, `make ci-delta-versioning`; `scripts/ci/check_delta_versioning.py` gate
- **New dataset checklist:** `docs/NEW-DATASET-CHECKLIST.md` for adding catalog datasets; `make ci-new-dataset-checklist`; `scripts/ci/check_new_dataset_checklist.py` gate

### Changed

- **docker-compose MinIO images:** pin to `minio/minio:latest` and `minio/mc:latest` (official release tags removed from Docker Hub)
- **DuckDB S3 smoke:** `FORCE INSTALL httpfs`, robust `parseCountCSV` for extension setup output; MinIO integration test seeds bronze Parquet before read

- **Collection sprint exit (2026-06-26):** Phases 0–19 E2E, `make ci-collection-full-mvp` in GitHub Actions, public docs synced (ROADMAP, OFFICIAL-SOURCES, NEW-PROJECT-CHECKLIST, README)
