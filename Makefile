.PHONY: test lint build build-processor clean duckdb-install python-install dbt-deps dbt-build dbt-build-mercado dbt-build-mercado-precos dbt-build-mercado-prohort dbt-build-abastecimento dbt-build-anp dbt-build-armazenamento dbt-build-armazenamento-logistica dbt-build-agricultura-familiar dbt-build-ibge-localidades dbt-build-ibge-pam dbt-build-bcb-sgs dbt-build-cepea dbt-build-inmet-clima dbt-build-mdic-comex dbt-build-antt-pedagios dbt-build-mapa-zarc dbt-build-b3-futuros ibge-localidades-mvp ibge-localidades-live-smoke ibge-pam-mvp ci-ibge-pam-mvp inmet-clima-mvp bcb-sgs-mvp cepea-indicadores-mvp mdic-comex-mvp ci-mdic-comex-mvp dnit-antt-logistica-mvp ci-dnit-antt-logistica-mvp mapa-dados-mvp ci-mapa-dados-mvp b3-futuros-mvp ci-b3-futuros-mvp dbt-build-usda-psd usda-psd-mvp ci-usda-psd-mvp dbt-build-fao-faostat fao-faostat-mvp ci-fao-faostat-mvp dbt-build-worldbank-commodities worldbank-commodities-mvp ci-worldbank-commodities-mvp dbt-build-international-extended international-extended-mvp ci-international-extended-mvp dbt-build-br-new-sources br-new-sources-mvp ci-br-new-sources-mvp dbt-build-international-new-sources international-new-sources-mvp ci-international-new-sources-mvp dbt-build-br-sources-wave-2 br-sources-wave-2-mvp ci-br-sources-wave-2-mvp dbt-build-br-sources-wave-3 br-sources-wave-3-mvp ci-br-sources-wave-3-mvp dbt-build-international-sources-wave-2 international-sources-wave-2-mvp ci-international-sources-wave-2-mvp dbt-build-international-sources-wave-3 international-sources-wave-3-mvp ci-international-sources-wave-3-mvp ingestor-signoff-mvp ci-ingestor-signoff-mvp ingestor-signoff-wave-3-mvp ci-ingestor-signoff-wave-3-mvp verify-wave3-gold-manifest spot-check-wave3-duckdb dbt-build-noaa-climate noaa-climate-mvp ci-noaa-climate-mvp dbt-build-analytics-crossing analytics-crossing-mvp ci-analytics-crossing-mvp unified-db-sync ci-unified-db-sync seed-unified-db-gold anp-mvp ci-anp-mvp p1-collection-mvp ci-p1-collection-mvp collection-macro-mvp ci-collection-macro-mvp collection-full-mvp ci-collection-full-mvp ci-go ci-minio ci-validate-r2-env validate-r2-env validate-r2-env-live ci-delta-versioning ci-new-dataset-checklist ci-dbt ci-validate-codigo-ibge validate-codigo-ibge validate-codigo-ibge-lake benchmark-ingestor benchmark-ingestor-fast10 benchmark-ingestor-fast10-stress benchmark-ingestor-fast10-stress-clean migrate-install migrate-up migrate-down seed analytics-init analytics-smoke conab-reference conab-mvp conab-mercado-mvp conab-mercado-full-mvp conab-mercado-precos-mvp conab-mercado-precos-minimos-mvp conab-mercado-prohort-mvp conab-abastecimento-mvp conab-armazenamento-mvp conab-armazenamento-logistica-mvp conab-agricultura-familiar-mvp source-health-bot ci-source-health-bot source-health-publish re-enable-deferred-mvp ci-re-enable-deferred-mvp ci-docs-status vulncheck verify ci-shellcheck ci-python-compile

BIN_DIR := bin
DUCKDB_VERSION ?= 1.5.4
GOLANGCI_LINT_VERSION ?= v2.12.2
GOVULNCHECK_VERSION ?= latest
LAKE_LOCAL_ROOT ?= ./lake
LAKE_ABS := $(abspath $(LAKE_LOCAL_ROOT))
DUCKDB_PATH ?= ./duckdb/open_data_agro.duckdb
DUCKDB_BIN ?= $(CURDIR)/.local/bin/duckdb
POSTGRES_HOST_PORT ?= 5432
DATABASE_URL ?= postgresql://open_data_agro:open_data_agro@localhost:$(POSTGRES_HOST_PORT)/open_data_agro?sslmode=disable
MIGRATIONS_PATH := infra/postgres/migrations
MIGRATE ?= migrate
BENCHMARK_PROFILE ?= scripts/benchmark/profiles/fast10.json
BENCHMARK_STRESS_PROFILE ?= scripts/benchmark/profiles/fast10-stress.json
MERCADO_DBT_SELECT := stg_conab__oferta_demanda+ stg_conab__precos_semanal_uf+ stg_conab__precos_semanal_municipio+ stg_conab__precos_mensal_uf+ stg_conab__precos_mensal_municipio+ stg_conab__precos_minimos+ stg_conab__prohort_diario+ stg_conab__prohort_mensal+
CI_COD_IBGE_LAKE ?= /tmp/cod-ibge-ci-lake
COD_IBGE_DBT_SELECT := stg_conab__custo_producao+ stg_conab__precos_semanal_municipio+ stg_conab__precos_mensal_municipio+ stg_conab__frete+ stg_conab__armazenagem+ stg_conab__estoques_publicos+ stg_conab__alimenta_brasil_propostas+ stg_conab__prohort_diario+ stg_conab__prohort_mensal+ stg_ibge__pam_area_quantidade+ stg_ibge__pam_rendimento_valor+ stg_ibge__pam_estabelecimentos+
COLLECTION_P1_LAKE ?= /tmp/p1-collection-lake
COLLECTION_P1_DUCKDB ?= /tmp/p1-collection.duckdb
CI_P1_COLLECTION_LAKE ?= /tmp/p1-collection-ci-lake
CI_P1_COLLECTION_DUCKDB ?= /tmp/p1-collection-ci.duckdb
COLLECTION_P1_DBT_SELECT := stg_ibge__localidades_ufs+ stg_ibge__localidades_regioes+ stg_ibge__localidades_mesorregioes+ stg_ibge__localidades_microrregioes+ stg_conab__precos_semanal_municipio+ stg_conab__precos_mensal_municipio+ stg_conab__frete+ stg_conab__capacidade_estatica+
COLLECTION_MACRO_LAKE ?= /tmp/macro-collection-lake
COLLECTION_MACRO_DUCKDB ?= /tmp/macro-collection.duckdb
CI_COLLECTION_MACRO_LAKE ?= /tmp/macro-collection-ci-lake
CI_COLLECTION_MACRO_DUCKDB ?= /tmp/macro-collection-ci.duckdb
CI_IBGE_PAM_LAKE ?= /tmp/ibge-pam-ci-lake
CI_IBGE_PAM_DUCKDB ?= /tmp/ibge-pam-ci.duckdb
CI_ANP_LAKE ?= /tmp/anp-ci-lake
CI_ANP_DUCKDB ?= /tmp/anp-ci.duckdb
CI_MDIC_LAKE ?= /tmp/mdic-ci-lake
CI_MDIC_DUCKDB ?= /tmp/mdic-ci.duckdb
CI_MDIC_COMEX_EXTENDED_LAKE ?= /tmp/mdic-comex-extended-ci-lake
CI_MDIC_COMEX_EXTENDED_DUCKDB ?= /tmp/mdic-comex-extended-ci.duckdb
CI_ANTT_PEDAGIOS_LAKE ?= /tmp/antt-pedagios-ci-lake
CI_ANTT_PEDAGIOS_DUCKDB ?= /tmp/antt-pedagios-ci.duckdb
CI_ANTT_LOGISTICA_EXTENDED_LAKE ?= /tmp/antt-logistica-extended-ci-lake
CI_ANTT_LOGISTICA_EXTENDED_DUCKDB ?= /tmp/antt-logistica-extended-ci.duckdb
CI_MAPA_ZARC_LAKE ?= /tmp/mapa-zarc-ci-lake
CI_MAPA_ZARC_DUCKDB ?= /tmp/mapa-zarc-ci.duckdb
CI_B3_FUTUROS_LAKE ?= /tmp/b3-futuros-ci-lake
CI_B3_FUTUROS_DUCKDB ?= /tmp/b3-futuros-ci.duckdb
CI_USDA_PSD_LAKE ?= /tmp/usda-psd-ci-lake
CI_USDA_PSD_DUCKDB ?= /tmp/usda-psd-ci.duckdb
CI_FAO_FAOSTAT_LAKE ?= /tmp/fao-faostat-ci-lake
CI_FAO_FAOSTAT_DUCKDB ?= /tmp/fao-faostat-ci.duckdb
CI_WORLDBANK_COMMODITIES_LAKE ?= /tmp/worldbank-commodities-ci-lake
CI_WORLDBANK_COMMODITIES_DUCKDB ?= /tmp/worldbank-commodities-ci.duckdb
CI_NOAA_CLIMATE_LAKE ?= /tmp/noaa-climate-ci-lake
CI_NOAA_CLIMATE_DUCKDB ?= /tmp/noaa-climate-ci.duckdb
CI_ANALYTICS_CROSSING_LAKE ?= /tmp/analytics-crossing-ci-lake
CI_ANALYTICS_CROSSING_DUCKDB ?= /tmp/analytics-crossing-ci.duckdb
CI_ML_DATASET_LAKE ?= /tmp/ml-dataset-ci-lake
CI_ML_EXPORT_DIR ?= /tmp/ml-dataset-ci-export
CI_ML_BASELINES_DIR ?= /tmp/ml-dataset-ci-baselines
CI_ML_CORR_DIR ?= /tmp/ml-dataset-ci-corr
CI_ML_TRAIN_DIR ?= /tmp/ml-train-ci
CI_ML_REPORTS_DIR ?= /tmp/ml-reports-ci
CI_ML_REGISTRY_DIR ?= /tmp/ml-registry-ci
CI_ML_FRETE_LAKE ?= /tmp/ml-frete-ci-lake
CI_ML_FRETE_EXPORT_DIR ?= /tmp/ml-frete-ci-export
CI_ML_FRETE_TRAIN_DIR ?= /tmp/ml-frete-ci-train
CI_ML_FRETE_BASELINES_DIR ?= /tmp/ml-frete-ci-baselines
CI_ML_FRETE_REPORTS_DIR ?= /tmp/ml-frete-ci-reports
CI_ML_FRETE_REGISTRY_DIR ?= /tmp/ml-frete-ci-registry
ML_EXPORT_DIR ?= $(CURDIR)/.local/ml/export
ML_BASELINES_DIR ?= $(CURDIR)/.local/ml/baselines
ML_CORR_DIR ?= $(CURDIR)/.local/ml/corr
ML_TRAIN_DIR ?= $(CURDIR)/.local/ml/train
ML_REPORTS_DIR ?= $(CURDIR)/.local/ml/reports
ML_REGISTRY_DIR ?= $(CURDIR)/.local/ml/registry
ML_FRETE_EXPORT_DIR ?= $(CURDIR)/.local/ml/export_frete
ML_FRETE_BASELINES_DIR ?= $(CURDIR)/.local/ml/baselines_frete
ML_FRETE_TRAIN_DIR ?= $(CURDIR)/.local/ml/train_frete
ML_FRETE_REGISTRY_DIR ?= $(CURDIR)/.local/ml/registry
ML_SOY_REAL_MIN_ROWS ?= 1000
CI_INTERNATIONAL_EXTENDED_LAKE ?= /tmp/international-extended-ci-lake
CI_INTERNATIONAL_EXTENDED_DUCKDB ?= /tmp/international-extended-ci.duckdb
CI_BR_NEW_SOURCES_LAKE ?= /tmp/br-new-sources-ci-lake
CI_BR_NEW_SOURCES_DUCKDB ?= /tmp/br-new-sources-ci.duckdb
CI_INTERNATIONAL_NEW_SOURCES_LAKE ?= /tmp/international-new-sources-ci-lake
CI_INTERNATIONAL_NEW_SOURCES_DUCKDB ?= /tmp/international-new-sources-ci.duckdb
CI_UNIFIED_DB_LAKE ?= /tmp/unified-db-ci-lake
UNIFIED_DB_SYNC_MARTS ?=
COLLECTION_MACRO_DBT_SELECT := stg_inmet__estacoes_automaticas+ stg_inmet__estacoes_convencionais+ stg_inmet__bdmep_diario+ stg_inmet__bdmep_mensal+ stg_inmet__pacote_anual_automaticas+ stg_bcb__sgs_ipca+ stg_bcb__sgs_ipca_12m+ stg_bcb__sgs_igpm+ stg_bcb__sgs_ptax_usd_venda+ stg_bcb__sgs_ptax_usd_compra+ stg_cepea__soja_paranagua+ stg_cepea__soja_parana+ stg_cepea__milho+ stg_cepea__boi_gordo+

test:
	go test ./...

vulncheck:
	go run golang.org/x/vuln/cmd/govulncheck@$(GOVULNCHECK_VERSION) ./...

ci-shellcheck:
	find scripts -name '*.sh' -print0 | xargs -0 shellcheck -f gcc

ci-python-compile:
	python3 -m compileall -q scripts

verify: test lint vulncheck ci-docs-status ci-shellcheck ci-python-compile

# Mirror GitHub Actions CI jobs locally (see .github/workflows/ci.yml).
ci-go: duckdb-install python-install
	go work sync
	go test ./...
	go test -race ./internal/ingest/... ./internal/sourceprobe/... -count=1
	PATH="$(PWD)/.local/bin:$$PATH" DUCKDB_BIN="$(PWD)/.local/bin/duckdb" DUCKDB_INTEGRATION=1 go test ./internal/processor -run 'SmokeLocal|PreviewPromote' -count=1
	GE_INTEGRATION=1 go test ./internal/processor -run 'Quality' -count=1

# Docker MinIO + STORAGE_MODE=minio integration (see .github/workflows/ci.yml go job).
ci-minio: duckdb-install
	bash scripts/ci/run_minio_integration.sh

# Offline R2 runbook + env validation gate (no Cloudflare credentials).
ci-validate-r2-env:
	python3 scripts/ci/check_r2_runbook.py
	VALIDATE_R2_FIXTURE=1 bash scripts/deploy/validate_r2_env.sh
	go test ./internal/config -run 'R2|ValidateR2' -count=1

# Production: validate STORAGE_MODE=r2 credentials in .env (optional live Put/List with R2_INTEGRATION=1).
validate-r2-env:
	bash scripts/deploy/validate_r2_env.sh

validate-r2-env-live: validate-r2-env
	R2_INTEGRATION=1 bash scripts/deploy/validate_r2_env.sh

# Native Delta Lake silver versioning (promote append + DuckDB time travel).
ci-delta-versioning: duckdb-install python-install
	bash scripts/ci/run_delta_versioning.sh

ci-new-dataset-checklist:
	python3 scripts/ci/check_new_dataset_checklist.py

ci-data-history-ranges:
	python3 scripts/ci/check_data_history_ranges.py

ci-dbt: duckdb-install python-install
	rm -rf /tmp/open-data-agro-lake /tmp/open-data-agro-ci.duckdb /tmp/open-data-agro-analytics.duckdb
	LAKE_LOCAL_ROOT=/tmp/open-data-agro-lake python3 scripts/ci/seed_dbt_silver.py
	cp -f dbt/profiles.yml.example dbt/profiles.yml
	cd dbt && PATH="$(CURDIR)/.local/bin:$$PATH" DUCKDB_BIN="$(CURDIR)/.local/bin/duckdb" \
		LAKE_LOCAL_ROOT=/tmp/open-data-agro-lake DUCKDB_PATH=/tmp/open-data-agro-ci.duckdb \
		dbt deps --profiles-dir . && \
		LAKE_LOCAL_ROOT=/tmp/open-data-agro-lake DUCKDB_PATH=/tmp/open-data-agro-ci.duckdb \
		dbt build --profiles-dir . --select 'stg_conab__serie_historica_graos stg_conab__estimativa_graos+'
	cd dbt && PATH="$(CURDIR)/.local/bin:$$PATH" DUCKDB_BIN="$(CURDIR)/.local/bin/duckdb" \
		LAKE_LOCAL_ROOT=/tmp/open-data-agro-lake DUCKDB_PATH=/tmp/open-data-agro-ci.duckdb \
		dbt docs generate --profiles-dir .
	PATH="$(PWD)/.local/bin:$$PATH" DUCKDB_BIN="$(PWD)/.local/bin/duckdb" \
		LAKE_LOCAL_ROOT=/tmp/open-data-agro-lake python3 scripts/ci/seed_mercado_silver.py
	cd dbt && PATH="$(CURDIR)/.local/bin:$$PATH" DUCKDB_BIN="$(CURDIR)/.local/bin/duckdb" \
		LAKE_LOCAL_ROOT=/tmp/open-data-agro-lake DUCKDB_PATH=/tmp/open-data-agro-analytics.duckdb \
		dbt build --profiles-dir . --select 'stg_conab__oferta_demanda+'
	cd "$(CURDIR)" && PATH="$(CURDIR)/.local/bin:$$PATH" DUCKDB_BIN="$(CURDIR)/.local/bin/duckdb" \
		LAKE_LOCAL_ROOT=/tmp/open-data-agro-lake DUCKDB_PATH=/tmp/open-data-agro-analytics.duckdb \
		$(MAKE) analytics-init analytics-smoke
	$(DUCKDB_BIN) /tmp/open-data-agro-analytics.duckdb -c "SELECT COUNT(*) FROM analytics.conab_oferta_demanda"
	$(DUCKDB_BIN) /tmp/open-data-agro-analytics.duckdb -c "SELECT * FROM analytics.conab_estimativa_graos LIMIT 10"
	$(MAKE) ci-validate-codigo-ibge CI_COD_IBGE_LAKE=$(CI_COD_IBGE_LAKE)
	$(MAKE) ci-collection-full-mvp
	$(MAKE) ci-data-history-ranges

# Offline CI: seed CONAB + IBGE PAM marts with cod_ibge/codigo_ibge, build gold, cross-check.
ci-validate-codigo-ibge: duckdb-install python-install dbt-deps
	rm -rf $(CI_COD_IBGE_LAKE) /tmp/cod-ibge-ci.duckdb
	cp -f dbt/profiles.yml.example dbt/profiles.yml
	LAKE_LOCAL_ROOT=$(CI_COD_IBGE_LAKE) python3 scripts/ci/seed_dbt_silver.py
	LAKE_LOCAL_ROOT=$(CI_COD_IBGE_LAKE) python3 scripts/ci/seed_mercado_silver.py
	LAKE_LOCAL_ROOT=$(CI_COD_IBGE_LAKE) python3 scripts/ci/seed_armazenamento_silver.py
	LAKE_LOCAL_ROOT=$(CI_COD_IBGE_LAKE) python3 scripts/ci/seed_abastecimento_silver.py
	LAKE_LOCAL_ROOT=$(CI_COD_IBGE_LAKE) python3 scripts/ci/seed_agricultura_familiar_silver.py
	LAKE_LOCAL_ROOT=$(CI_COD_IBGE_LAKE) python3 scripts/ci/seed_ibge_pam_silver.py
	cd dbt && PATH="$(CURDIR)/.local/bin:$$PATH" DUCKDB_BIN="$(CURDIR)/.local/bin/duckdb" \
		LAKE_LOCAL_ROOT=$(CI_COD_IBGE_LAKE) DUCKDB_PATH=/tmp/cod-ibge-ci.duckdb \
		dbt build --profiles-dir . --select '$(COD_IBGE_DBT_SELECT)'
	python3 scripts/quality/validate_codigo_ibge.py --lake-root $(CI_COD_IBGE_LAKE)

# P1 collection sprint: Waves 0–2 (localidades + municipal prices + logistics) in one offline lake.
p1-collection-mvp: duckdb-install python-install dbt-deps
	go test ./internal/ibge/... ./internal/ingest/ -run 'IBGE|Localidades|Precos|Frete|Capacidade'
	rm -rf $(COLLECTION_P1_LAKE) $(COLLECTION_P1_DUCKDB)
	cp -f dbt/profiles.yml.example dbt/profiles.yml
	LAKE_LOCAL_ROOT=$(COLLECTION_P1_LAKE) python3 scripts/ci/seed_ibge_localidades_silver.py
	LAKE_LOCAL_ROOT=$(COLLECTION_P1_LAKE) python3 scripts/ci/seed_mercado_silver.py
	LAKE_LOCAL_ROOT=$(COLLECTION_P1_LAKE) python3 scripts/ci/seed_armazenamento_silver.py
	cd dbt && PATH="$(CURDIR)/.local/bin:$$PATH" DUCKDB_BIN="$(CURDIR)/.local/bin/duckdb" \
		LAKE_LOCAL_ROOT=$(COLLECTION_P1_LAKE) DUCKDB_PATH=$(COLLECTION_P1_DUCKDB) \
		dbt build --profiles-dir . --select '$(COLLECTION_P1_DBT_SELECT)'
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(COLLECTION_P1_LAKE) DUCKDB_PATH=$(COLLECTION_P1_DUCKDB)
	$(DUCKDB_BIN) $(COLLECTION_P1_DUCKDB) -c "SELECT COUNT(*) AS mesorregioes FROM analytics.ibge_localidades_mesorregioes"
	$(DUCKDB_BIN) $(COLLECTION_P1_DUCKDB) -c "SELECT COUNT(*) AS microrregioes FROM analytics.ibge_localidades_microrregioes"
	$(DUCKDB_BIN) $(COLLECTION_P1_DUCKDB) -c "SELECT COUNT(*) AS precos_mun FROM analytics.conab_precos_semanal_municipio"
	$(DUCKDB_BIN) $(COLLECTION_P1_DUCKDB) -c "SELECT COUNT(*) AS frete_rows FROM analytics.conab_frete"
	$(DUCKDB_BIN) $(COLLECTION_P1_DUCKDB) -c "SELECT uf, ano, quantidade_mil_t FROM analytics.conab_capacidade_estatica WHERE uf = 'MT' LIMIT 3"
	$(MAKE) validate-codigo-ibge LAKE_LOCAL_ROOT=$(COLLECTION_P1_LAKE)

# Mirror GitHub Actions: offline P1 collection sprint (Waves 0–2).
ci-p1-collection-mvp:
	$(MAKE) p1-collection-mvp \
		COLLECTION_P1_LAKE=$(CI_P1_COLLECTION_LAKE) \
		COLLECTION_P1_DUCKDB=$(CI_P1_COLLECTION_DUCKDB)

# Phases 17–19: INMET climate + BCB macro + CEPEA port prices in one offline lake.
collection-macro-mvp: duckdb-install python-install dbt-deps
	go test ./internal/inmet/... ./internal/bcb/... ./internal/cepea/... ./internal/ingest/ -run 'INMET|BCB|SGS|CEPA|Cepea|Flatten'
	rm -rf $(COLLECTION_MACRO_LAKE) $(COLLECTION_MACRO_DUCKDB)
	cp -f dbt/profiles.yml.example dbt/profiles.yml
	LAKE_LOCAL_ROOT=$(COLLECTION_MACRO_LAKE) python3 scripts/ci/seed_inmet_silver.py
	LAKE_LOCAL_ROOT=$(COLLECTION_MACRO_LAKE) python3 scripts/ci/seed_bcb_sgs_silver.py
	LAKE_LOCAL_ROOT=$(COLLECTION_MACRO_LAKE) python3 scripts/ci/seed_cepea_silver.py
	cd dbt && PATH="$(CURDIR)/.local/bin:$$PATH" DUCKDB_BIN="$(CURDIR)/.local/bin/duckdb" \
		LAKE_LOCAL_ROOT=$(COLLECTION_MACRO_LAKE) DUCKDB_PATH=$(COLLECTION_MACRO_DUCKDB) \
		dbt build --profiles-dir . --select '$(COLLECTION_MACRO_DBT_SELECT)'
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(COLLECTION_MACRO_LAKE) DUCKDB_PATH=$(COLLECTION_MACRO_DUCKDB)
	$(DUCKDB_BIN) $(COLLECTION_MACRO_DUCKDB) -c "SELECT COUNT(*) AS estacoes_auto FROM analytics.inmet_estacoes_automaticas"
	$(DUCKDB_BIN) $(COLLECTION_MACRO_DUCKDB) -c "SELECT COUNT(*) AS bdmep_diario FROM analytics.inmet_bdmep_diario"
	$(DUCKDB_BIN) $(COLLECTION_MACRO_DUCKDB) -c "SELECT COUNT(*) AS pacote_anual FROM analytics.inmet_pacote_anual_automaticas"
	$(DUCKDB_BIN) $(COLLECTION_MACRO_DUCKDB) -c "SELECT COUNT(*) AS ipca FROM analytics.bcb_sgs_ipca"
	$(DUCKDB_BIN) $(COLLECTION_MACRO_DUCKDB) -c "SELECT COUNT(*) AS ptax FROM analytics.bcb_sgs_ptax_usd_venda"
	$(DUCKDB_BIN) $(COLLECTION_MACRO_DUCKDB) -c "SELECT COUNT(*) AS soja_paranagua FROM analytics.cepea_soja_paranagua"
	$(DUCKDB_BIN) $(COLLECTION_MACRO_DUCKDB) -c "SELECT produto, praca, data, preco_rs_sc FROM analytics.cepea_milho LIMIT 3"

# Mirror GitHub Actions: offline macro collection (Phases 17–19).
ci-collection-macro-mvp:
	$(MAKE) collection-macro-mvp \
		COLLECTION_MACRO_LAKE=$(CI_COLLECTION_MACRO_LAKE) \
		COLLECTION_MACRO_DUCKDB=$(CI_COLLECTION_MACRO_DUCKDB)

# Sprint exit: P1 prices/logistics + macro indicators + PAM + ANP offline pipelines.
collection-full-mvp:
	$(MAKE) p1-collection-mvp
	$(MAKE) collection-macro-mvp
	LAKE_LOCAL_ROOT=/tmp/collection-pam-lake DUCKDB_PATH=/tmp/collection-pam.duckdb $(MAKE) ibge-pam-mvp
	LAKE_LOCAL_ROOT=/tmp/collection-anp-lake DUCKDB_PATH=/tmp/collection-anp.duckdb $(MAKE) anp-mvp

# Mirror GitHub Actions: full collection sprint exit (isolated /tmp lakes per sub-pipeline).
ci-collection-full-mvp:
	$(MAKE) ci-p1-collection-mvp
	$(MAKE) ci-collection-macro-mvp
	$(MAKE) ci-ibge-pam-mvp
	$(MAKE) ci-anp-mvp

# Phase 33 — collection hardening: full MVP + stress benchmark + history doc gate.
collection-hardening-mvp:
	$(MAKE) collection-full-mvp
	$(MAKE) benchmark-ingestor-fast10-stress
	python3 scripts/ci/check_data_history_ranges.py
	python3 scripts/ci/check_benchmark_profiles.py

# CI mirror: offline collection gates + Phase 33 documentation checks (no live backfill).
ci-collection-hardening-mvp:
	python3 scripts/ci/check_data_history_ranges.py
	python3 scripts/ci/check_benchmark_profiles.py
	$(MAKE) ci-collection-full-mvp

benchmark-ingestor:
	@test -f .env || (echo "copy .env.example to .env first" && exit 1)
	@set -a && . ./.env && set +a && python3 scripts/benchmark/ingestor_benchmark.py --json .local/benchmark/ingestor-latest.json

benchmark-ingestor-clean:
	@test -f .env || (echo "copy .env.example to .env first" && exit 1)
	@set -a && . ./.env && set +a && python3 scripts/benchmark/ingestor_benchmark.py --clean --all

benchmark-ingestor-fast10: build
	@test -f .env || (echo "copy .env.example to .env first" && exit 1)
	@set -a && . ./.env && set +a && python3 scripts/benchmark/ingestor_benchmark.py --profile $(BENCHMARK_PROFILE)

benchmark-ingestor-fast10-clean: build
	@test -f .env || (echo "copy .env.example to .env first" && exit 1)
	@set -a && . ./.env && set +a && python3 scripts/benchmark/ingestor_benchmark.py --profile $(BENCHMARK_PROFILE) --clean

benchmark-ingestor-fast10-stress: build
	@test -f .env || (echo "copy .env.example to .env first" && exit 1)
	@set -a && . ./.env && set +a && python3 scripts/benchmark/ingestor_benchmark.py --profile $(BENCHMARK_STRESS_PROFILE)

benchmark-ingestor-fast10-stress-clean: build
	@test -f .env || (echo "copy .env.example to .env first" && exit 1)
	@set -a && . ./.env && set +a && python3 scripts/benchmark/ingestor_benchmark.py --profile $(BENCHMARK_STRESS_PROFILE) --clean

lint:
	go run github.com/golangci/golangci-lint/v2/cmd/golangci-lint@$(GOLANGCI_LINT_VERSION) run ./...

build:
	@mkdir -p $(BIN_DIR)
	go build -o $(BIN_DIR)/ingestor ./cmd/ingestor

build-processor:
	@mkdir -p $(BIN_DIR)
	go build -o $(BIN_DIR)/processor ./cmd/processor

python-install:
	python3 -m pip install -r toolchain/python-requirements.txt

python-install-ml: python-install
	python3 -m pip install -r toolchain/python-requirements-ml.txt

duckdb-install:
	curl -fsSL https://install.duckdb.org | DUCKDB_VERSION=$(DUCKDB_VERSION) sh
	@mkdir -p .local/bin
	@# Prefer the pinned version path — install.duckdb.org does not always refresh
	@# ~/.duckdb/cli/latest, which left .local/bin/duckdb as a broken symlink in CI.
	@if [ -x "$(HOME)/.duckdb/cli/$(DUCKDB_VERSION)/duckdb" ]; then \
		ln -sfn "$(HOME)/.duckdb/cli/$(DUCKDB_VERSION)/duckdb" .local/bin/duckdb; \
	elif [ -x "$(HOME)/.duckdb/cli/latest/duckdb" ]; then \
		ln -sfn "$(HOME)/.duckdb/cli/latest/duckdb" .local/bin/duckdb; \
	else \
		echo "duckdb binary missing after install (expected $(HOME)/.duckdb/cli/$(DUCKDB_VERSION)/duckdb)" >&2; \
		exit 1; \
	fi
	@test -x .local/bin/duckdb
	@.local/bin/duckdb --version

dbt-deps:
	cp -f dbt/profiles.yml.example dbt/profiles.yml
	cd dbt && dbt deps --profiles-dir .

dbt-build: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) dbt build --profiles-dir . --select 'stg_conab__serie_historica_graos stg_conab__estimativa_graos+ mart_conab__serie_historica_graos stg_conab__estimativa_cana+ stg_conab__serie_historica_cana+ mart_conab__serie_historica_cana stg_conab__estimativa_cafe+ stg_conab__serie_historica_cafe+ mart_conab__serie_historica_cafe stg_conab__custo_producao+'

migrate-install:
	go install -tags 'postgres' github.com/golang-migrate/migrate/v4/cmd/migrate@v4.18.2

migrate-up:
	$(MIGRATE) -path $(MIGRATIONS_PATH) -database "$(DATABASE_URL)" up

migrate-down:
	$(MIGRATE) -path $(MIGRATIONS_PATH) -database "$(DATABASE_URL)" down 1

seed:
	go run ./cmd/seed

seed-mvp:
	go run ./cmd/seed --mvp

analytics-init:
	@chmod +x duckdb/scripts/analytics-init.sh duckdb/export-mart.sh
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) DUCKDB_PATH=$(DUCKDB_PATH) DUCKDB_BIN="$(DUCKDB_BIN)" ./duckdb/scripts/analytics-init.sh

analytics-smoke:
	@test -x "$(DUCKDB_BIN)" || (echo "run: make duckdb-install" && exit 1)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS rows FROM analytics.conab_estimativa_graos"

conab-reference:
	@chmod +x scripts/conab/fetch_reference_samples.sh
	./scripts/conab/fetch_reference_samples.sh

dbt-build-mercado: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select '$(MERCADO_DBT_SELECT)'

dbt-build-mercado-precos: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_conab__precos_semanal_uf+ stg_conab__precos_semanal_municipio+ stg_conab__precos_mensal_uf+ stg_conab__precos_mensal_municipio+ stg_conab__precos_minimos+'

dbt-build-mercado-prohort: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_conab__prohort_diario+ stg_conab__prohort_mensal+'

conab-mercado-full-mvp:
	go test ./internal/ingest/ -run 'OfertaDemanda|Precos|Prohort'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_mercado_silver.py
	$(MAKE) dbt-build-mercado LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS oferta FROM analytics.conab_oferta_demanda"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS precos_uf FROM analytics.conab_precos_semanal_uf"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS precos_mun FROM analytics.conab_precos_semanal_municipio"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS precos_min FROM analytics.conab_precos_minimos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS prohort_diario FROM analytics.conab_prohort_diario"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS prohort_mensal FROM analytics.conab_prohort_mensal"
	$(MAKE) validate-codigo-ibge LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)

conab-mercado-prohort-mvp:
	go test ./internal/ingest/ -run 'Prohort'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_mercado_silver.py
	$(MAKE) dbt-build-mercado-prohort LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS diario_rows FROM analytics.conab_prohort_diario"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS mensal_rows FROM analytics.conab_prohort_mensal"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT produto, municipio_ceasa, cod_ibge_municipio, preco_diario FROM analytics.conab_prohort_diario WHERE cod_ibge_municipio = '3550308' LIMIT 5"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT produto, municipio_ceasa, cod_ibge_municipio_ceasa, qtd_comercializada_kg FROM analytics.conab_prohort_mensal WHERE cod_ibge_municipio_ceasa = '3550308' LIMIT 5"
	$(MAKE) validate-codigo-ibge LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)

conab-mercado-precos-minimos-mvp:
	go test ./internal/ingest/ -run 'PrecosMinimos'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_mercado_silver.py
	$(MAKE) dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_conab__precos_minimos+'
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS rows FROM analytics.conab_precos_minimos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT produto, uf, ano_inicio_vigencia, preco, unidade_comercializacao FROM analytics.conab_precos_minimos WHERE upper(trim(produto)) = 'SOJA' AND uf = 'MT' ORDER BY ano_inicio_vigencia DESC LIMIT 5"

conab-mercado-mvp:
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_mercado_silver.py
	$(MAKE) dbt-build-mercado LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS rows FROM analytics.conab_oferta_demanda"

conab-mercado-precos-mvp:
	go test ./internal/ingest/ -run 'Precos'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_mercado_silver.py
	$(MAKE) dbt-build-mercado-precos LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS uf_rows FROM analytics.conab_precos_semanal_uf"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS mun_rows FROM analytics.conab_precos_semanal_municipio"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS mensal_uf_rows FROM analytics.conab_precos_mensal_uf"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS mensal_mun_rows FROM analytics.conab_precos_mensal_municipio"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT produto, municipio, cod_ibge, mes, valor_produto_kg FROM analytics.conab_precos_mensal_municipio WHERE upper(trim(produto)) = 'SOJA' AND cod_ibge = '5107925' ORDER BY ano, mes LIMIT 5"
	$(MAKE) validate-codigo-ibge LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)

dbt-build-abastecimento: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_conab__estoques_publicos+ stg_conab__operacoes_comercializacao+ stg_conab__vendas_balcao+ stg_anp__combustiveis_precos_medios_municipios+ stg_anp__combustiveis_precos_postos+'

dbt-build-anp: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_anp__combustiveis_precos_medios_municipios+ stg_anp__combustiveis_precos_postos+'

anp-mvp:
	go test ./internal/ingest/ -run 'ANP'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_anp_silver.py
	$(MAKE) dbt-build-anp LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS medios FROM analytics.anp_combustiveis_precos_medios_municipios"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS postos FROM analytics.anp_combustiveis_precos_postos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT estado, municipio, produto, preco_medio_revenda FROM analytics.anp_combustiveis_precos_medios_municipios ORDER BY estado, municipio LIMIT 5"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT municipio, estado, produto, preco_revenda FROM analytics.anp_combustiveis_precos_postos WHERE estado = 'SAO PAULO' LIMIT 5"

# Mirror GitHub Actions: offline ANP combustíveis pipeline (Phase 12 P2).
ci-anp-mvp:
	$(MAKE) anp-mvp \
		LAKE_LOCAL_ROOT=$(CI_ANP_LAKE) \
		DUCKDB_PATH=$(CI_ANP_DUCKDB)

conab-abastecimento-mvp:
	go test ./internal/ingest/ -run 'Estoques|Operacoes|VendasBalcao|ANP'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_abastecimento_silver.py
	$(MAKE) dbt-build-abastecimento LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS estoques FROM analytics.conab_estoques_publicos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS operacoes FROM analytics.conab_operacoes_comercializacao"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS vendas FROM analytics.conab_vendas_balcao"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT produto, uf_armazem_origem, qtd_negociada FROM analytics.conab_operacoes_comercializacao WHERE upper(trim(produto)) = 'SOJA' LIMIT 5"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT municipio_armazem_venda, uf, ano, mes, qtd_produto_kg FROM analytics.conab_vendas_balcao WHERE uf = 'MT' ORDER BY ano DESC, mes DESC LIMIT 5"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS medios FROM analytics.anp_combustiveis_precos_medios_municipios"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS postos FROM analytics.anp_combustiveis_precos_postos"
	$(MAKE) validate-codigo-ibge LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)

dbt-build-armazenamento: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_conab__armazenagem+'

dbt-build-armazenamento-logistica: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_conab__frete+ stg_conab__capacidade_estatica+'

conab-armazenamento-mvp:
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_armazenamento_silver.py
	$(MAKE) dbt-build-armazenamento LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS armazens FROM analytics.conab_armazenagem"
	$(MAKE) validate-codigo-ibge LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)

conab-armazenamento-logistica-mvp:
	go test ./internal/ingest/ -run 'Frete|Capacidade'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_armazenamento_silver.py
	$(MAKE) dbt-build-armazenamento-logistica LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS frete_rows FROM analytics.conab_frete"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS capacidade_rows FROM analytics.conab_capacidade_estatica"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT uf, ano, quantidade_mil_t FROM analytics.conab_capacidade_estatica WHERE uf IN ('MT', 'PR', 'RS') ORDER BY ano DESC LIMIT 5"
	$(MAKE) validate-codigo-ibge LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)

dbt-build-agricultura-familiar: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) dbt build --profiles-dir . --select 'stg_conab__alimenta_brasil_entregas+ stg_conab__alimenta_brasil_propostas+'

conab-agricultura-familiar-mvp:
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_agricultura_familiar_silver.py
	$(MAKE) dbt-build-agricultura-familiar LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS entregas FROM analytics.conab_alimenta_brasil_entregas"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS propostas FROM analytics.conab_alimenta_brasil_propostas"
	$(MAKE) validate-codigo-ibge LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)

validate-codigo-ibge: python-install
	python3 scripts/quality/validate_codigo_ibge.py --lake-root $(LAKE_ABS)

validate-codigo-ibge-lake: python-install
	@test -f $(LAKE_ABS)/gold/mart_ibge__localidades_municipios/mart.parquet || \
		(echo "Missing gold mart — ingest + promote + dbt on ./lake first" && exit 1)
	$(MAKE) validate-codigo-ibge LAKE_LOCAL_ROOT=./lake

IBGE_LOCALIDADES_LIVE_DATASETS := ibge.localidades-municipios ibge.localidades-ufs ibge.localidades-regioes ibge.localidades-mesorregioes ibge.localidades-microrregioes

ibge-localidades-live-smoke: python-install
	@test -f .env || (echo "Missing .env — copy .env.example and set DATABASE_URL" && exit 1)
	@set -a && . ./.env && set +a && \
	for ds in $(IBGE_LOCALIDADES_LIVE_DATASETS); do \
		echo "==> ingest $$ds"; \
		go run ./cmd/ingestor run $$ds || exit 1; \
	done
	python3 scripts/ci/check_ibge_localidades_bronze.py --lake-root $(LAKE_ABS)

ibge-localidades-mvp:
	go test ./internal/ibge/... ./internal/ingest/ -run 'IBGE|Localidades|Flatten|3550308'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_ibge_localidades_silver.py
	$(MAKE) dbt-build-ibge-localidades LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS municipios FROM analytics.ibge_localidades_municipios"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT codigo_ibge, nome, sigla_uf FROM analytics.ibge_localidades_municipios WHERE codigo_ibge = '3550308'"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS ufs FROM analytics.ibge_localidades_ufs"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS regioes FROM analytics.ibge_localidades_regioes"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT codigo_regiao, sigla_regiao, nome FROM analytics.ibge_localidades_regioes ORDER BY codigo_regiao"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS mesorregioes FROM analytics.ibge_localidades_mesorregioes"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT codigo_mesorregiao, nome, sigla_uf FROM analytics.ibge_localidades_mesorregioes WHERE sigla_uf = 'MT' ORDER BY codigo_mesorregiao LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS microrregioes FROM analytics.ibge_localidades_microrregioes"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT codigo_microrregiao, nome, codigo_mesorregiao FROM analytics.ibge_localidades_microrregioes WHERE codigo_microrregiao = '51006'"

dbt-build-ibge-localidades: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_ibge__localidades_municipios+ stg_ibge__localidades_ufs+ stg_ibge__localidades_regioes+ stg_ibge__localidades_mesorregioes+ stg_ibge__localidades_microrregioes+'

dbt-build-ibge-pam: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_ibge__pam_area_quantidade+ stg_ibge__pam_rendimento_valor+ stg_ibge__pam_estabelecimentos+'

ibge-pam-mvp:
	go test ./internal/ibge/... ./internal/ingest/ -run 'PAM|SIDRA|pam|FlattenPAM'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_ibge_pam_silver.py
	$(MAKE) dbt-build-ibge-pam LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) validate-codigo-ibge LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_pam_area_quantidade"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT municipio, ano, variavel, valor FROM analytics.ibge_pam_rendimento_valor LIMIT 2"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_pam_estabelecimentos"

# Mirror GitHub Actions: offline IBGE PAM pipeline (Phase 16).
ci-ibge-pam-mvp:
	$(MAKE) ibge-pam-mvp \
		LAKE_LOCAL_ROOT=$(CI_IBGE_PAM_LAKE) \
		DUCKDB_PATH=$(CI_IBGE_PAM_DUCKDB)

inmet-clima-mvp:
	go test ./internal/inmet/... ./internal/ingest/ -run 'INMET|FlattenEstacoes|BDMEP|Missing'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_inmet_silver.py
	$(MAKE) dbt-build-inmet-clima LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.inmet_estacoes_automaticas"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT cd_estacao, data, variavel, valor FROM analytics.inmet_bdmep_diario LIMIT 2"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.inmet_pacote_anual_automaticas"

dbt-build-inmet-clima: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_inmet__estacoes_automaticas+ stg_inmet__estacoes_convencionais+ stg_inmet__bdmep_diario+ stg_inmet__bdmep_mensal+ stg_inmet__pacote_anual_automaticas+'

dbt-build-bcb-sgs: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_bcb__sgs_ipca+ stg_bcb__sgs_ipca_12m+ stg_bcb__sgs_igpm+ stg_bcb__sgs_ptax_usd_venda+ stg_bcb__sgs_ptax_usd_compra+'

bcb-sgs-mvp:
	go test ./internal/bcb/... ./internal/ingest/ -run 'BCB|SGS|FlattenSGS'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_bcb_sgs_silver.py
	$(MAKE) dbt-build-bcb-sgs LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.bcb_sgs_ipca"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.bcb_sgs_ptax_usd_venda"

cepea-indicadores-mvp:
	go test ./internal/cepea/... ./internal/ingest/ -run 'CEPA|Cepea|FlattenIndicador|ParseIndicator'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_cepea_silver.py
	$(MAKE) dbt-build-cepea LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.cepea_soja_paranagua"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT produto, praca, data, preco_rs_sc FROM analytics.cepea_milho LIMIT 2"

dbt-build-cepea: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_cepea__soja_paranagua+ stg_cepea__soja_parana+ stg_cepea__milho+ stg_cepea__boi_gordo+'

dbt-build-mdic-comex: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_mdic__comex_exportacao_ncm_mes+'

mdic-comex-mvp:
	go test ./internal/mdic/... ./internal/ingest/ -run 'MDIC|Comex|FlattenComex'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_mdic_silver.py
	$(MAKE) dbt-build-mdic-comex LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mdic_comex_exportacao_ncm_mes"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT co_ncm, produto_slug, data, valor_fob_usd FROM analytics.mdic_comex_exportacao_ncm_mes LIMIT 3"

ci-mdic-comex-mvp:
	$(MAKE) mdic-comex-mvp \
		LAKE_LOCAL_ROOT=$(CI_MDIC_LAKE) \
		DUCKDB_PATH=$(CI_MDIC_DUCKDB)

dbt-build-mdic-comex-extended: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_mdic__comex_importacao_ncm_mes+ stg_mdic__comex_exportacao_uf_ncm+ stg_mdic__comex_importacao_diesel_ncm+'

mdic-comex-extended-mvp:
	go test ./internal/mdic/... ./internal/ingest/ -run 'MDIC|Comex|FlattenComex'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_mdic_comex_extended_silver.py
	$(MAKE) dbt-build-mdic-comex-extended LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mdic_comex_importacao_ncm_mes"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT co_ncm, produto_slug, data, valor_cif_usd FROM analytics.mdic_comex_importacao_ncm_mes LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mdic_comex_exportacao_uf_ncm"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT uf, co_ncm, produto_slug, valor_fob_usd FROM analytics.mdic_comex_exportacao_uf_ncm LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mdic_comex_importacao_diesel_ncm"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT produto_slug, data, valor_cif_usd FROM analytics.mdic_comex_importacao_diesel_ncm LIMIT 3"

ci-mdic-comex-extended-mvp:
	$(MAKE) mdic-comex-extended-mvp \
		LAKE_LOCAL_ROOT=$(CI_MDIC_COMEX_EXTENDED_LAKE) \
		DUCKDB_PATH=$(CI_MDIC_COMEX_EXTENDED_DUCKDB)

dbt-build-antt-pedagios: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_antt__pracas_pedagio+'

dnit-antt-logistica-mvp:
	go test ./internal/antt/... ./internal/ingest/ -run 'ANTT|PracasPedagio|ResolveURLCKAN'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_antt_pedagios_silver.py
	$(MAKE) dbt-build-antt-pedagios LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.antt_pracas_pedagio"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT rodovia, uf, praca_de_pedagio, situacao FROM analytics.antt_pracas_pedagio LIMIT 3"

ci-dnit-antt-logistica-mvp:
	$(MAKE) dnit-antt-logistica-mvp \
		LAKE_LOCAL_ROOT=$(CI_ANTT_PEDAGIOS_LAKE) \
		DUCKDB_PATH=$(CI_ANTT_PEDAGIOS_DUCKDB)

dbt-build-antt-logistica-extended: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_antt__volume_trafego_pedagio+ stg_antt__receita_por_praca+'

br-logistica-extended-mvp:
	go test ./internal/antt/... ./internal/ingest/ -run 'ANTT|PracasPedagio|VolumeTrafego|ReceitaPorPraca|ResolveURLCKAN'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_antt_logistica_extended_silver.py
	$(MAKE) dbt-build-antt-logistica-extended LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.antt_volume_trafego_pedagio"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT concessionaria, praca, mes_ano, volume_total FROM analytics.antt_volume_trafego_pedagio LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.antt_receita_por_praca"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT concessionaria, praca_de_pedagio, rodovia, mes_ano FROM analytics.antt_receita_por_praca LIMIT 3"

ci-br-logistica-extended-mvp:
	$(MAKE) br-logistica-extended-mvp \
		LAKE_LOCAL_ROOT=$(CI_ANTT_LOGISTICA_EXTENDED_LAKE) \
		DUCKDB_PATH=$(CI_ANTT_LOGISTICA_EXTENDED_DUCKDB)

dbt-build-mapa-zarc: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_mapa__zarc_tabua_risco+'

mapa-dados-mvp:
	go test ./internal/mapa/... ./internal/ingest/ -run 'MAPA|ZARC|ZarcTabua|ResolveURLLatestSafra'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_mapa_zarc_silver.py
	$(MAKE) dbt-build-mapa-zarc LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mapa_zarc_tabua_risco"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT nome_cultura, uf, municipio, safra_ini, safra_fim FROM analytics.mapa_zarc_tabua_risco LIMIT 3"

ci-mapa-dados-mvp:
	$(MAKE) mapa-dados-mvp \
		LAKE_LOCAL_ROOT=$(CI_MAPA_ZARC_LAKE) \
		DUCKDB_PATH=$(CI_MAPA_ZARC_DUCKDB)

dbt-build-b3-futuros: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_b3__futuro_soja+ stg_b3__futuro_milho+ stg_b3__futuro_boi+'

b3-futuros-mvp:
	go test ./internal/b3/... ./internal/ingest/ -run 'B3|Futuro|FlattenFuturo'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_b3_futuros_silver.py
	$(MAKE) dbt-build-b3-futuros LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.b3_futuro_soja"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.b3_futuro_milho"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.b3_futuro_boi"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT refdate, symbol, price, currency FROM analytics.b3_futuro_soja LIMIT 3"

ci-b3-futuros-mvp:
	$(MAKE) b3-futuros-mvp \
		LAKE_LOCAL_ROOT=$(CI_B3_FUTUROS_LAKE) \
		DUCKDB_PATH=$(CI_B3_FUTUROS_DUCKDB)

dbt-build-usda-psd: dbt-deps
	@echo "usda.psd-* deferred — see docs/DEFERRED-SOURCES.md"

usda-psd-mvp:
	@echo "usda.psd-* deferred — see docs/DEFERRED-SOURCES.md"

ci-usda-psd-mvp:
	@echo "usda.psd-* deferred — see docs/DEFERRED-SOURCES.md"

dbt-build-fao-faostat: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_fao__prices_agro+'

fao-faostat-mvp:
	go test ./internal/fao/... ./internal/ingest/ -run 'FAO|Prices|FlattenPrices'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_fao_faostat_silver.py
	$(MAKE) dbt-build-fao-faostat LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.fao_prices_agro"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT area_name, commodity_slug, year, element_name, value FROM analytics.fao_prices_agro LIMIT 3"

ci-fao-faostat-mvp:
	$(MAKE) fao-faostat-mvp \
		LAKE_LOCAL_ROOT=$(CI_FAO_FAOSTAT_LAKE) \
		DUCKDB_PATH=$(CI_FAO_FAOSTAT_DUCKDB)

dbt-build-worldbank-commodities: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_worldbank__pink_sheet_monthly+'

worldbank-commodities-mvp:
	go test ./internal/worldbank/... ./internal/ingest/ -run 'WorldBank|PinkSheet|FlattenPinkSheet'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_worldbank_commodities_silver.py
	$(MAKE) dbt-build-worldbank-commodities LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.worldbank_pink_sheet_monthly"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT refmonth, commodity_slug, series_name, value FROM analytics.worldbank_pink_sheet_monthly LIMIT 3"

ci-worldbank-commodities-mvp:
	$(MAKE) worldbank-commodities-mvp \
		LAKE_LOCAL_ROOT=$(CI_WORLDBANK_COMMODITIES_LAKE) \
		DUCKDB_PATH=$(CI_WORLDBANK_COMMODITIES_DUCKDB)

dbt-build-international-extended: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_fao__producao_agro+ stg_worldbank__ag_indices+'

international-extended-mvp:
	go test ./internal/fao/... ./internal/worldbank/... ./internal/ingest/ -run 'Producao|AgIndices|GoldenVector'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_international_extended_silver.py
	$(MAKE) dbt-build-international-extended LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.fao_producao_agro"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT area_name, commodity_slug, year, value FROM analytics.fao_producao_agro LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.worldbank_ag_indices"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT refmonth, commodity_slug, series_name, value FROM analytics.worldbank_ag_indices LIMIT 3"

ci-international-extended-mvp:
	$(MAKE) international-extended-mvp \
		LAKE_LOCAL_ROOT=$(CI_INTERNATIONAL_EXTENDED_LAKE) \
		DUCKDB_PATH=$(CI_INTERNATIONAL_EXTENDED_DUCKDB)

dbt-build-br-new-sources: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_ibge__lspa_area_producao+ stg_bcb__sgs_selic+'

br-new-sources-mvp:
	go test ./internal/ibge/... ./internal/bcb/... ./internal/ingest/ -run 'LSPA|FlattenLSPA|SGS|GoldenVector'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_br_new_sources_silver.py
	$(MAKE) dbt-build-br-new-sources LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_lspa_area_producao"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT uf, mes, produto_slug, variavel, valor FROM analytics.ibge_lspa_area_producao LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.bcb_sgs_selic"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT data, valor FROM analytics.bcb_sgs_selic LIMIT 3"

ci-br-new-sources-mvp:
	$(MAKE) br-new-sources-mvp \
		LAKE_LOCAL_ROOT=$(CI_BR_NEW_SOURCES_LAKE) \
		DUCKDB_PATH=$(CI_BR_NEW_SOURCES_DUCKDB)

dbt-build-international-new-sources: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_eia__petroleum_prices+ stg_usda__wasde+ stg_igc__goi_index+ stg_un__comtrade_bulk+'

international-new-sources-mvp:
	go test ./internal/eia/... ./internal/usda/... ./internal/igc/... ./internal/un/... ./internal/ingest/ -run 'Petroleum|FlattenPetroleum|WASDE|FlattenWASDE|FlattenGOI|Comtrade|GoldenVector'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_international_new_sources_silver.py
	$(MAKE) dbt-build-international-new-sources LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.eia_petroleum_prices"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT series_name, commodity_slug, refdate, value FROM analytics.eia_petroleum_prices LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.usda_wasde"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT commodity, market_year, attribute, value FROM analytics.usda_wasde LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.igc_goi_index"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT index_slug, refdate, value FROM analytics.igc_goi_index LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.un_comtrade_bulk"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT flow_code, hs_code, commodity_slug, trade_value_usd FROM analytics.un_comtrade_bulk LIMIT 3"

ci-international-new-sources-mvp:
	$(MAKE) international-new-sources-mvp \
		LAKE_LOCAL_ROOT=$(CI_INTERNATIONAL_NEW_SOURCES_LAKE) \
		DUCKDB_PATH=$(CI_INTERNATIONAL_NEW_SOURCES_DUCKDB)

CI_BR_SOURCES_WAVE_2_LAKE ?= /tmp/br-sources-wave-2-ci-lake
CI_BR_SOURCES_WAVE_2_DUCKDB ?= /tmp/br-sources-wave-2-ci.duckdb
CI_INTERNATIONAL_SOURCES_WAVE_2_LAKE ?= /tmp/international-sources-wave-2-ci-lake
CI_INTERNATIONAL_SOURCES_WAVE_2_DUCKDB ?= /tmp/international-sources-wave-2-ci.duckdb

dbt-build-br-sources-wave-2: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_mapa__agrofit_produtos_formulados+ stg_mapa__agrofit_produtos_tecnicos+ stg_ana__hidrologia_series+'

br-sources-wave-2-mvp:
	go test ./internal/mapa/... ./internal/ana/... ./internal/ingest/ -run 'Agrofit|ANA|Hidrologia|GoldenVector'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_br_sources_wave_2_silver.py
	$(MAKE) dbt-build-br-sources-wave-2 LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mapa_agrofit_produtos_formulados"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT nr_registro, marca_comercial, cultura FROM analytics.mapa_agrofit_produtos_formulados LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mapa_agrofit_produtos_tecnicos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT numero_registro, produto_tecnico_marca_comercial FROM analytics.mapa_agrofit_produtos_tecnicos LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ana_hidrologia_series"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT station_code, observed_at, daily_mean FROM analytics.ana_hidrologia_series LIMIT 3"

ci-br-sources-wave-2-mvp:
	$(MAKE) br-sources-wave-2-mvp \
		LAKE_LOCAL_ROOT=$(CI_BR_SOURCES_WAVE_2_LAKE) \
		DUCKDB_PATH=$(CI_BR_SOURCES_WAVE_2_DUCKDB)

CI_BR_SOURCES_WAVE_3_LAKE ?= /tmp/br-sources-wave-3-ci-lake
CI_BR_SOURCES_WAVE_3_DUCKDB ?= /tmp/br-sources-wave-3-ci.duckdb

dbt-build-br-sources-wave-3: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_dnit__snv_rodovias_federais+ stg_ipea__series_macro_regionais+ stg_ibge__pevs_producao_vegetal+ stg_ibge__ppm_producao_municipal+ stg_aneel__tarifas_energia+ stg_bndes__financiamento_agro+ stg_inmet__sequia_monitor+'

br-sources-wave-3-mvp:
	go test ./internal/dnit/... ./internal/ipea/... ./internal/ibge/... ./internal/aneel/... ./internal/bndes/... ./internal/inmet/... ./internal/ingest/ -run 'DNIT|IPEA|PEVS|PPM|Seca|ResolveURL|StripMetadata|GoldenVector'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_br_sources_wave_3_silver.py
	$(MAKE) dbt-build-br-sources-wave-3 LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.dnit_snv_rodovias_federais"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT br, uf, codigo, jurisdicao FROM analytics.dnit_snv_rodovias_federais LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ipea_series_macro_regionais"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT series_code, refdate, value, region_level FROM analytics.ipea_series_macro_regionais LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_pevs_producao_vegetal"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT codigo_uf, ano, variavel, valor FROM analytics.ibge_pevs_producao_vegetal LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_ppm_producao_municipal"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT codigo_ibge, ano, variavel, valor FROM analytics.ibge_ppm_producao_municipal LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.aneel_tarifas_energia"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT DatCompetencia, NomBandeiraAcionada FROM analytics.aneel_tarifas_energia LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.bndes_financiamento_agro"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT ano, mes, agropecuaria FROM analytics.bndes_financiamento_agro LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.inmet_sequia_monitor"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT mapa_id, ano, mes, categoria_seca, area_km2 FROM analytics.inmet_sequia_monitor LIMIT 3"

ci-br-sources-wave-3-mvp:
	$(MAKE) br-sources-wave-3-mvp \
		LAKE_LOCAL_ROOT=$(CI_BR_SOURCES_WAVE_3_LAKE) \
		DUCKDB_PATH=$(CI_BR_SOURCES_WAVE_3_DUCKDB)

CI_BR_SOURCES_WAVE_4_LAKE ?= /tmp/br-sources-wave-4-ci-lake
CI_BR_SOURCES_WAVE_4_DUCKDB ?= /tmp/br-sources-wave-4-ci.duckdb

dbt-build-br-sources-wave-4: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_ibge__censo_agro_estabelecimentos+ stg_ibge__pnad_continua_rural+ stg_suframa__comercio_mercadorias_zfm+ stg_transportes__mtr_bit_malha_rodoviaria+ stg_mapa__sif_abate_estatisticas+ stg_ons__carga_energetica+ stg_inpe__deter_alertas_desmatamento+ stg_dnit__condicoes_conservacao_rodovias+'

br-sources-wave-4-mvp:
	go test ./internal/ibge/... ./internal/suframa/... ./internal/transportes/... ./internal/mapa/... ./internal/ons/... ./internal/inpe/... ./internal/dnit/... ./internal/ingest/ -run 'Censo|PNAD|SUFRAMA|MTR|SIF|ONS|DETER|Condicoes|StripMetadata|GoldenVector'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_br_sources_wave_4_silver.py
	$(MAKE) dbt-build-br-sources-wave-4 LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_censo_agro_estabelecimentos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT codigo_uf, ano, variavel, valor FROM analytics.ibge_censo_agro_estabelecimentos LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_pnad_continua_rural"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT codigo_uf, trimestre, variavel, valor FROM analytics.ibge_pnad_continua_rural LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.suframa_comercio_mercadorias_zfm"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.transportes_mtr_bit_malha_rodoviaria"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c 'SELECT BR, UF, "Código" FROM analytics.transportes_mtr_bit_malha_rodoviaria LIMIT 3'
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mapa_sif_abate_estatisticas"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT MES_ANO, UF_PROCEDENCIA, CATEGORIA FROM analytics.mapa_sif_abate_estatisticas LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ons_carga_energetica"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT id_subsistema, din_instante, val_cargaenergiamwmed FROM analytics.ons_carga_energetica LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.inpe_deter_alertas_desmatamento"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT view_date, uf, class_name FROM analytics.inpe_deter_alertas_desmatamento LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.dnit_condicoes_conservacao_rodovias"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT Rodovia, km, ICM FROM analytics.dnit_condicoes_conservacao_rodovias LIMIT 3"

ci-br-sources-wave-4-mvp:
	$(MAKE) br-sources-wave-4-mvp \
		LAKE_LOCAL_ROOT=$(CI_BR_SOURCES_WAVE_4_LAKE) \
		DUCKDB_PATH=$(CI_BR_SOURCES_WAVE_4_DUCKDB)

dbt-build-international-sources-wave-2: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_igc__goi_index+ stg_eurostat__ag_prices+ stg_argentina__bcra_cambio+'

international-sources-wave-2-mvp:
	go test ./internal/igc/... ./internal/eurostat/... ./internal/argentina/... ./internal/ingest/ -run 'IGC|GOI|Eurostat|Argentina|BCRA|GoldenVector'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_international_sources_wave_2_silver.py
	$(MAKE) dbt-build-international-sources-wave-2 LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.igc_goi_index"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT index_name, index_slug, refdate, value FROM analytics.igc_goi_index LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.eurostat_ag_prices"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT product_name, year, index_value FROM analytics.eurostat_ag_prices LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.argentina_bcra_cambio"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT refdate, exchange_rate FROM analytics.argentina_bcra_cambio LIMIT 3"

ci-international-sources-wave-2-mvp:
	$(MAKE) international-sources-wave-2-mvp \
		LAKE_LOCAL_ROOT=$(CI_INTERNATIONAL_SOURCES_WAVE_2_LAKE) \
		DUCKDB_PATH=$(CI_INTERNATIONAL_SOURCES_WAVE_2_DUCKDB)

CI_INTERNATIONAL_SOURCES_WAVE_3_LAKE ?= /tmp/international-sources-wave-3-ci-lake
CI_INTERNATIONAL_SOURCES_WAVE_3_DUCKDB ?= /tmp/international-sources-wave-3-ci.duckdb

dbt-build-international-sources-wave-3: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_oecd__ag_outlook+ stg_fao__food_price_index+ stg_argentina__magyp_producion_granos+'

international-sources-wave-3-mvp:
	go test ./internal/oecd/... ./internal/fao/... ./internal/argentina/... ./internal/ingest/ -run 'OECD|FFPI|Granos|AgOutlook|GoldenVector'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_international_sources_wave_3_silver.py
	$(MAKE) dbt-build-international-sources-wave-3 LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.oecd_ag_outlook"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT commodity_code, measure_code, year, value FROM analytics.oecd_ag_outlook LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.fao_food_price_index"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT index_slug, refmonth, value FROM analytics.fao_food_price_index LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.argentina_magyp_producion_granos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT commodity_slug, refyear, value FROM analytics.argentina_magyp_producion_granos LIMIT 3"

ci-international-sources-wave-3-mvp:
	$(MAKE) international-sources-wave-3-mvp \
		LAKE_LOCAL_ROOT=$(CI_INTERNATIONAL_SOURCES_WAVE_3_LAKE) \
		DUCKDB_PATH=$(CI_INTERNATIONAL_SOURCES_WAVE_3_DUCKDB)

CI_INTERNATIONAL_SOURCES_WAVE_4_LAKE ?= /tmp/international-sources-wave-4-ci-lake
CI_INTERNATIONAL_SOURCES_WAVE_4_DUCKDB ?= /tmp/international-sources-wave-4-ci.duckdb

WAVE4_INTL_DBT_SELECT := stg_cftc__cot_agricultural_futures+ stg_jrc__mars_crop_yield+ stg_fao__giews_crop_prospects+ stg_fao__amis_market_monitor+ stg_sagis__grain_supply_statistics+ stg_japan__maff_ag_trade+ stg_fred__commodity_indexes+ stg_nasa__power_agroclimatology+ stg_copernicus__era5_agroclimate+

dbt-build-international-sources-wave-4: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select '$(WAVE4_INTL_DBT_SELECT)'

international-sources-wave-4-mvp:
	go test ./internal/cftc/... ./internal/jrc/... ./internal/fred/... ./internal/nasa/... ./internal/sagis/... ./internal/japan/... ./internal/copernicus/... ./internal/fao/... ./internal/ingest/ -run 'CFTC|JRC|GIEWS|AMIS|SAGIS|MAFF|FRED|NASA|ERA5|GoldenVector|Flatten'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_international_sources_wave_4_silver.py
	$(MAKE) dbt-build-international-sources-wave-4 LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.cftc_cot_agricultural_futures"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT commodity_slug, report_date, open_interest_all FROM analytics.cftc_cot_agricultural_futures LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.jrc_mars_crop_yield"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT country, crop_slug, forecast_yield_kg_ha FROM analytics.jrc_mars_crop_yield LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.fred_commodity_indexes"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT series_id, refmonth, value FROM analytics.fred_commodity_indexes LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.nasa_power_agroclimatology"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT parameter_slug, refdate, value FROM analytics.nasa_power_agroclimatology LIMIT 3"

ci-international-sources-wave-4-mvp:
	$(MAKE) international-sources-wave-4-mvp \
		LAKE_LOCAL_ROOT=$(CI_INTERNATIONAL_SOURCES_WAVE_4_LAKE) \
		DUCKDB_PATH=$(CI_INTERNATIONAL_SOURCES_WAVE_4_DUCKDB)

ingestor-signoff-mvp: br-sources-wave-2-mvp international-sources-wave-2-mvp
	@echo "ingestor wave 2 MVPs passed"

ci-ingestor-signoff-mvp:
	$(MAKE) ci-br-sources-wave-2-mvp
	$(MAKE) ci-international-sources-wave-2-mvp
	@echo "ingestor signoff CI passed"

WAVE3_SYNC_MARTS := dnit_snv_rodovias_federais,ipea_series_macro_regionais,ibge_pevs_producao_vegetal,ibge_ppm_producao_municipal,aneel_tarifas_energia,bndes_financiamento_agro,inmet_sequia_monitor,oecd_ag_outlook,fao_food_price_index,argentina_magyp_producion_granos

CI_INGESTOR_SIGNOFF_WAVE_3_LAKE ?= /tmp/ingestor-signoff-wave-3-ci-lake
CI_INGESTOR_SIGNOFF_WAVE_3_DUCKDB ?= /tmp/ingestor-signoff-wave-3-ci.duckdb

verify-wave3-gold-manifest:
	LAKE_LOCAL_ROOT=$(LAKE_ABS) python3 scripts/ci/verify_wave3_gold_manifest.py

spot-check-wave3-duckdb:
	DUCKDB_BIN="$(DUCKDB_BIN)" python3 scripts/ci/spot_check_analytics.py --duckdb "$(DUCKDB_PATH)" --wave3

ingestor-signoff-wave-3-mvp: br-sources-wave-3-mvp international-sources-wave-3-mvp
	$(MAKE) verify-wave3-gold-manifest LAKE_LOCAL_ROOT=$(LAKE_ABS)
	$(MAKE) spot-check-wave3-duckdb DUCKDB_PATH=$(DUCKDB_PATH)
	@echo "ingestor wave 3 signoff: MVPs + gold manifest + duckdb spot-check passed"

ci-ingestor-signoff-wave-3-mvp:
	$(MAKE) ingestor-signoff-wave-3-mvp \
		LAKE_LOCAL_ROOT=$(CI_INGESTOR_SIGNOFF_WAVE_3_LAKE) \
		DUCKDB_PATH=$(CI_INGESTOR_SIGNOFF_WAVE_3_DUCKDB)

CI_INGESTOR_SIGNOFF_WAVE_4_LAKE ?= /tmp/ingestor-signoff-wave-4-ci-lake
CI_INGESTOR_SIGNOFF_WAVE_4_DUCKDB ?= /tmp/ingestor-signoff-wave-4-ci.duckdb

verify-wave4-gold-manifest:
	LAKE_LOCAL_ROOT=$(LAKE_ABS) python3 scripts/ci/verify_wave4_gold_manifest.py

spot-check-wave4-duckdb:
	DUCKDB_BIN="$(DUCKDB_BIN)" python3 scripts/ci/spot_check_analytics.py --duckdb "$(DUCKDB_PATH)" --wave4

ingestor-signoff-wave-4-mvp: br-sources-wave-4-mvp international-sources-wave-4-mvp
	$(MAKE) verify-wave4-gold-manifest LAKE_LOCAL_ROOT=$(LAKE_ABS)
	$(MAKE) spot-check-wave4-duckdb DUCKDB_PATH=$(DUCKDB_PATH)
	@echo "ingestor wave 4 signoff: MVPs + gold manifest + duckdb spot-check passed"

ci-ingestor-signoff-wave-4-mvp:
	$(MAKE) ingestor-signoff-wave-4-mvp \
		LAKE_LOCAL_ROOT=$(CI_INGESTOR_SIGNOFF_WAVE_4_LAKE) \
		DUCKDB_PATH=$(CI_INGESTOR_SIGNOFF_WAVE_4_DUCKDB)

verify-wave5-discovery-probe:
	python3 scripts/ci/verify_wave5_discovery_probe.py

ci-wave5-discovery-probe:
	python3 scripts/ci/verify_wave5_discovery_probe.py

CI_BR_SOURCES_WAVE_5_IBGE_LAKE ?= /tmp/br-sources-wave-5-ibge-ci-lake
CI_BR_SOURCES_WAVE_5_IBGE_DUCKDB ?= /tmp/br-sources-wave-5-ibge-ci.duckdb

dbt-build-br-sources-wave-5-ibge: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_ibge__ppm_efetivo_rebanhos+ stg_ibge__ppm_vacas_ordenhadas+ stg_ibge__ppm_ovinos_tosquiados+ stg_ibge__ppm_aquicultura+ stg_ibge__pam_precos_produtor+ stg_ibge__pam_culturas_estendidas+ stg_ibge__lspa_rendimento_medio+ stg_ibge__censo_agro_area_uso_solo+ stg_ibge__censo_agro_maquinario+ stg_ibge__pnad_rural_renda_ocupacao+'

br-sources-wave-5-ibge-mvp:
	go test ./internal/ibge/... ./internal/ingest/ -run 'PPM|PAM|LSPA|Censo|PNAD|Flatten|GoldenVector|BuildPPM'
	chmod +x scripts/ci/seed_br_sources_wave_5_ibge_silver.py
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_br_sources_wave_5_ibge_silver.py
	$(MAKE) dbt-build-br-sources-wave-5-ibge LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_ppm_efetivo_rebanhos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT codigo_uf, ano, variavel FROM analytics.ibge_ppm_efetivo_rebanhos LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_ppm_vacas_ordenhadas"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_pam_precos_produtor"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT codigo_ibge, ano, variavel FROM analytics.ibge_pam_precos_produtor LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_lspa_rendimento_medio"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_censo_agro_area_uso_solo"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibge_pnad_rural_renda_ocupacao"

ci-br-sources-wave-5-ibge-mvp:
	$(MAKE) br-sources-wave-5-ibge-mvp \
		LAKE_LOCAL_ROOT=$(CI_BR_SOURCES_WAVE_5_IBGE_LAKE) \
		DUCKDB_PATH=$(CI_BR_SOURCES_WAVE_5_IBGE_DUCKDB)

CI_BR_SOURCES_WAVE_5_MAPA_LAKE ?= /tmp/br-sources-wave-5-mapa-ci-lake
CI_BR_SOURCES_WAVE_5_MAPA_DUCKDB ?= /tmp/br-sources-wave-5-mapa-ci.duckdb

dbt-build-br-sources-wave-5-mapa: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_mapa__sipeagro_estabelecimentos+ stg_mapa__sipeagro_produtos+ stg_mapa__sigef_producao_sementes+ stg_mapa__sigef_areas+ stg_mapa__sisser_seguro_rural+'

br-sources-wave-5-mapa-mvp:
	go test ./internal/mapa/... ./internal/ingest/ -run 'SIPEAGRO|SIGEF|SISSER|MAPASIPEAGRO|MAPASIGEF|MAPASISSER|MergeSIPEAGRO|ParseSIPEAGRO|ParseSISSER|ResolveSIPEAGRO'
	chmod +x scripts/ci/seed_br_sources_wave_5_mapa_silver.py
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_br_sources_wave_5_mapa_silver.py
	$(MAKE) dbt-build-br-sources-wave-5-mapa LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mapa_sipeagro_estabelecimentos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT linha_produto, uf FROM analytics.mapa_sipeagro_estabelecimentos LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mapa_sipeagro_produtos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mapa_sigef_producao_sementes"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT Safra, UF FROM analytics.mapa_sigef_producao_sementes LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mapa_sigef_areas"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.mapa_sisser_seguro_rural"

ci-br-sources-wave-5-mapa-mvp:
	$(MAKE) br-sources-wave-5-mapa-mvp \
		LAKE_LOCAL_ROOT=$(CI_BR_SOURCES_WAVE_5_MAPA_LAKE) \
		DUCKDB_PATH=$(CI_BR_SOURCES_WAVE_5_MAPA_DUCKDB)

CI_BR_SOURCES_WAVE_5_ENV_LOGISTICS_LAKE ?= /tmp/br-sources-wave-5-env-logistics-ci-lake
CI_BR_SOURCES_WAVE_5_ENV_LOGISTICS_DUCKDB ?= /tmp/br-sources-wave-5-env-logistics-ci.duckdb

dbt-build-br-sources-wave-5-env-logistics: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_ibama__sisfogo_incendios+ stg_ibama__licencas_ambientais+ stg_ibama__autos_infracao+ stg_ana__pluviometria_redes+ stg_embrapa__agroapi_agrofit+ stg_transportes__mtr_bit_malha_shapefile+'

br-sources-wave-5-env-logistics-mvp:
	go test ./internal/ibama/... ./internal/embrapa/... ./internal/ana/... ./internal/transportes/... ./internal/ingest/ -run 'IBAMA|Embrapa|ANAPluviometria|TransportesMTRBIT|ExtractAutos|ParseDBF|SISFOGO|Licencas|AgroAPI|Pluviometria|Shapefile'
	chmod +x scripts/ci/seed_br_sources_wave_5_env_logistics_silver.py
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_br_sources_wave_5_env_logistics_silver.py
	$(MAKE) dbt-build-br-sources-wave-5-env-logistics LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibama_sisfogo_incendios"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT UF, MUNICIPIO FROM analytics.ibama_sisfogo_incendios LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibama_licencas_ambientais"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ibama_autos_infracao"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.ana_pluviometria_redes"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT station_code, daily_mean FROM analytics.ana_pluviometria_redes LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.embrapa_agroapi_agrofit"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.transportes_mtr_bit_malha_shapefile"

ci-br-sources-wave-5-env-logistics-mvp:
	$(MAKE) br-sources-wave-5-env-logistics-mvp \
		LAKE_LOCAL_ROOT=$(CI_BR_SOURCES_WAVE_5_ENV_LOGISTICS_LAKE) \
		DUCKDB_PATH=$(CI_BR_SOURCES_WAVE_5_ENV_LOGISTICS_DUCKDB)

CI_BR_SOURCES_WAVE_5_FINANCE_LAKE ?= /tmp/br-sources-wave-5-finance-ci-lake
CI_BR_SOURCES_WAVE_5_FINANCE_DUCKDB ?= /tmp/br-sources-wave-5-finance-ci.duckdb

dbt-build-br-sources-wave-5-finance: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_bcb__cim_agro_credito_rural+ stg_bndes__desembolsos_linhas_agro+ stg_anp__etanol_precos+'

br-sources-wave-5-finance-mvp:
	go test ./internal/bcb/... ./internal/bndes/... ./internal/anp/... ./internal/ingest/ -run 'BCB|BNDES|ANP|Etanol|CIM|Desembolsos|Financiamento|FilterEthanol|SGS'
	chmod +x scripts/ci/seed_br_sources_wave_5_finance_silver.py
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_br_sources_wave_5_finance_silver.py
	$(MAKE) dbt-build-br-sources-wave-5-finance LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.bcb_cim_agro_credito_rural"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT data, valor FROM analytics.bcb_cim_agro_credito_rural LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.bndes_desembolsos_linhas_agro"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT ano, mes, bndes_finem FROM analytics.bndes_desembolsos_linhas_agro LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.anp_etanol_precos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT estado, municipio, produto, preco_medio_revenda FROM analytics.anp_etanol_precos LIMIT 3"
	curl -sfS "https://api.bcb.gov.br/dados/serie/bcdata.sgs.21087/dados?formato=json&dataInicial=01/01/2024&dataFinal=01/02/2024" | head -c 80 >/dev/null

ci-br-sources-wave-5-finance-mvp:
	$(MAKE) br-sources-wave-5-finance-mvp \
		LAKE_LOCAL_ROOT=$(CI_BR_SOURCES_WAVE_5_FINANCE_LAKE) \
		DUCKDB_PATH=$(CI_BR_SOURCES_WAVE_5_FINANCE_DUCKDB)

CI_INDUSTRY_SOURCES_WAVE_5_LAKE ?= /tmp/industry-sources-wave-5-ci-lake
CI_INDUSTRY_SOURCES_WAVE_5_DUCKDB ?= /tmp/industry-sources-wave-5-ci.duckdb

dbt-build-industry-sources-wave-5: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_abiove__balanco_complexo_soja+ stg_abiove__exportacoes_complexo_soja+ stg_abiove__capacidade_instalada_esmagamento+ stg_b3__futuro_cafe+ stg_b3__futuro_acucar+'

industry-sources-wave-5-mvp:
	go test ./internal/abiove/... ./internal/b3/... ./internal/ingest/ -run 'Abiove|B3|Futuro|Flatten|ICF|CNL|ConvertWorkbook'
	chmod +x scripts/ci/seed_industry_sources_wave_5_silver.py
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_industry_sources_wave_5_silver.py
	$(MAKE) dbt-build-industry-sources-wave-5 LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.abiove_balanco_complexo_soja"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT row_label, metric, value FROM analytics.abiove_balanco_complexo_soja LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.abiove_exportacoes_complexo_soja"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.abiove_capacidade_instalada_esmagamento"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.b3_futuro_cafe"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT refdate, symbol, price FROM analytics.b3_futuro_cafe LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.b3_futuro_acucar"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT refdate, symbol, price FROM analytics.b3_futuro_acucar LIMIT 3"
	curl -sfS "https://abiove.org.br/abiove_content/Abiove/exp_202605.xlsx" -o /dev/null
	curl -sfS "https://www.b3.com.br/pesquisapregao/download?filelist=SPRD250627.zip" -o /dev/null

ci-industry-sources-wave-5-mvp:
	$(MAKE) industry-sources-wave-5-mvp \
		LAKE_LOCAL_ROOT=$(CI_INDUSTRY_SOURCES_WAVE_5_LAKE) \
		DUCKDB_PATH=$(CI_INDUSTRY_SOURCES_WAVE_5_DUCKDB)

re-enable-deferred-mvp:
	chmod +x scripts/ci/verify_deferred_reenable_probe.py
	python3 scripts/ci/verify_deferred_reenable_probe.py
	python3 scripts/ci/verify_wave5_discovery_probe.py
	go test ./internal/antaq/... ./internal/fao/... ./internal/usda/... ./internal/wto/... ./internal/mexico/... ./internal/noaa/... ./internal/ingest/ -run 'DeferredReenable|FlattenComercio|FlattenPSD|FlattenGATS|FlattenITSTrade|FlattenGPCC|SIAP'
	@echo "Phase 57: 0/9 deferred datasets re-enabled — blockers unchanged; see docs/DEFERRED-SOURCES.md"

ci-re-enable-deferred-mvp:
	$(MAKE) re-enable-deferred-mvp

CI_INGESTOR_SIGNOFF_WAVE_5_LAKE ?= /tmp/ingestor-signoff-wave-5-ci-lake
CI_INGESTOR_SIGNOFF_WAVE_5_DUCKDB ?= /tmp/ingestor-signoff-wave-5-ci.duckdb

WAVE5_SYNC_MARTS := mapa_sipeagro_estabelecimentos,mapa_sipeagro_produtos,mapa_sigef_producao_sementes,mapa_sigef_areas,mapa_sisser_seguro_rural,ibge_ppm_efetivo_rebanhos,ibge_ppm_vacas_ordenhadas,ibge_ppm_ovinos_tosquiados,ibge_ppm_aquicultura,ibge_pam_precos_produtor,ibge_pam_culturas_estendidas,ibge_lspa_rendimento_medio,ibge_censo_agro_area_uso_solo,ibge_censo_agro_maquinario,ibge_pnad_rural_renda_ocupacao,ibama_sisfogo_incendios,ibama_licencas_ambientais,ibama_autos_infracao,ana_pluviometria_redes,embrapa_agroapi_agrofit,transportes_mtr_bit_malha_shapefile,bcb_cim_agro_credito_rural,bndes_desembolsos_linhas_agro,anp_etanol_precos,abiove_balanco_complexo_soja,abiove_exportacoes_complexo_soja,abiove_capacidade_instalada_esmagamento,b3_futuro_cafe,b3_futuro_acucar

br-sources-wave-5-mvp: br-sources-wave-5-ibge-mvp br-sources-wave-5-mapa-mvp br-sources-wave-5-env-logistics-mvp br-sources-wave-5-finance-mvp

verify-wave5-gold-manifest:
	LAKE_LOCAL_ROOT=$(LAKE_ABS) python3 scripts/ci/verify_wave5_gold_manifest.py

spot-check-wave5-duckdb:
	DUCKDB_BIN="$(DUCKDB_BIN)" python3 scripts/ci/spot_check_analytics.py --duckdb "$(DUCKDB_PATH)" --wave5

ingestor-signoff-wave-5-mvp: br-sources-wave-5-mvp industry-sources-wave-5-mvp
	$(MAKE) verify-wave5-gold-manifest LAKE_LOCAL_ROOT=$(LAKE_ABS)
	$(MAKE) spot-check-wave5-duckdb DUCKDB_PATH=$(DUCKDB_PATH)
	@echo "ingestor wave 5 signoff: MVPs + gold manifest + duckdb spot-check passed (29 marts)"

ci-ingestor-signoff-wave-5-mvp:
	$(MAKE) ingestor-signoff-wave-5-mvp \
		LAKE_LOCAL_ROOT=$(CI_INGESTOR_SIGNOFF_WAVE_5_LAKE) \
		DUCKDB_PATH=$(CI_INGESTOR_SIGNOFF_WAVE_5_DUCKDB)

dbt-build-noaa-climate: dbt-deps
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'stg_noaa__enso_indices+ stg_noaa__global_temp_anomaly+'

noaa-climate-mvp:
	go test ./internal/noaa/... ./internal/ingest/ -run 'NOAA|ENSO|GlobalTemp|FlattenENSO|FlattenGlobalTemp|FlattenClimate'
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_noaa_climate_silver.py
	$(MAKE) dbt-build-noaa-climate LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.noaa_enso_indices"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.noaa_global_temp_anomaly"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT refyear, season_code, anomaly FROM analytics.noaa_enso_indices LIMIT 3"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT refmonth, anomaly FROM analytics.noaa_global_temp_anomaly LIMIT 3"

ci-noaa-climate-mvp:
	$(MAKE) noaa-climate-mvp \
		LAKE_LOCAL_ROOT=$(CI_NOAA_CLIMATE_LAKE) \
		DUCKDB_PATH=$(CI_NOAA_CLIMATE_DUCKDB)

dbt-build-analytics-crossing: dbt-deps
	LAKE_LOCAL_ROOT=$(LAKE_ABS) python3 scripts/ci/ensure_analytics_crossing_stubs.py
	mkdir -p $(LAKE_ABS)/gold/dim_municipio $(LAKE_ABS)/gold/mart_ml__soy_daily_features $(LAKE_ABS)/gold/mart_cross__soja_features_monthly
	cd dbt && LAKE_LOCAL_ROOT=$(LAKE_ABS) dbt build --profiles-dir . --select 'path:models/intermediate/cross path:models/marts/ml path:models/marts/cross assert_mart_ml_soy_daily_no_leakage assert_mart_cross_soja_monthly_no_leakage'

analytics-crossing-mvp:
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_analytics_crossing_gold.py
	$(MAKE) dbt-build-analytics-crossing LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS n FROM analytics.ml_soy_daily_features"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT produto_slug, data, preco_rs_sc, feature_as_of_max FROM analytics.ml_soy_daily_features ORDER BY data LIMIT 5"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS municipios FROM analytics.dim_municipio"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) AS n_monthly FROM analytics.cross_soja_features_monthly"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT produto_slug, cod_ibge, refmonth, preco_local_kg, feature_as_of_max FROM analytics.cross_soja_features_monthly ORDER BY refmonth, cod_ibge LIMIT 5"
	LAKE_LOCAL_ROOT=$(LAKE_ABS) python3 scripts/ci/check_phase20_scaffold.py
	@echo "analytics-crossing MVP: mart_ml__soy_daily_features + mart_cross__soja_features_monthly + leakage tests + docs gate passed"

ci-analytics-crossing-mvp:
	$(MAKE) analytics-crossing-mvp \
		LAKE_LOCAL_ROOT=$(CI_ANALYTICS_CROSSING_LAKE) \
		DUCKDB_PATH=$(CI_ANALYTICS_CROSSING_DUCKDB)

ml-dataset-export:
	LAKE_LOCAL_ROOT=$(LAKE_ABS) ML_EXPORT_DIR=$(ML_EXPORT_DIR) \
		python3 scripts/ml/export_soy_daily_dataset.py --lake-root $(LAKE_ABS) --out-dir $(ML_EXPORT_DIR)
	ML_EXPORT_DIR=$(ML_EXPORT_DIR) python3 scripts/ml/verify_manifest.py --export-dir $(ML_EXPORT_DIR)

ml-baselines:
	ML_EXPORT_DIR=$(ML_EXPORT_DIR) ML_BASELINES_DIR=$(ML_BASELINES_DIR) \
		python3 scripts/ml/baselines_soy.py --export-dir $(ML_EXPORT_DIR) --out-dir $(ML_BASELINES_DIR)

ml-corr:
	ML_EXPORT_DIR=$(ML_EXPORT_DIR) ML_CORR_DIR=$(ML_CORR_DIR) \
		python3 scripts/ml/corr_soy.py --export-dir $(ML_EXPORT_DIR) --out-dir $(ML_CORR_DIR)

ci-ml-dataset-export:
	python3 scripts/ci/test_ml_export_unit.py
	LAKE_LOCAL_ROOT=$(CI_ML_DATASET_LAKE) python3 scripts/ci/seed_ml_soy_daily_features.py
	$(MAKE) ml-dataset-export \
		LAKE_LOCAL_ROOT=$(CI_ML_DATASET_LAKE) \
		ML_EXPORT_DIR=$(CI_ML_EXPORT_DIR)
	$(MAKE) ml-baselines \
		ML_EXPORT_DIR=$(CI_ML_EXPORT_DIR) \
		ML_BASELINES_DIR=$(CI_ML_BASELINES_DIR)
	$(MAKE) ml-corr \
		ML_EXPORT_DIR=$(CI_ML_EXPORT_DIR) \
		ML_CORR_DIR=$(CI_ML_CORR_DIR)
	ML_EXPORT_DIR=$(CI_ML_EXPORT_DIR) ML_BASELINES_DIR=$(CI_ML_BASELINES_DIR) ML_CORR_DIR=$(CI_ML_CORR_DIR) \
		python3 scripts/ci/check_phase30_ml_dataset.py
	@echo "ml-dataset-export CI: unit + export + baselines + corr + docs gate passed"

ml-train-soy: python-install-ml
	ML_EXPORT_DIR=$(ML_EXPORT_DIR) ML_TRAIN_DIR=$(ML_TRAIN_DIR) ML_REGISTRY_DIR=$(ML_REGISTRY_DIR) \
		python3 scripts/ml/train_soy.py --export-dir $(ML_EXPORT_DIR) --out-dir $(ML_TRAIN_DIR) \
		--registry-dir $(ML_REGISTRY_DIR) --require-gate
	ML_EXPORT_DIR=$(ML_EXPORT_DIR) ML_REPORTS_DIR=$(ML_REPORTS_DIR) \
		python3 scripts/ml/shap_ablation_soy.py --export-dir $(ML_EXPORT_DIR) --out-dir $(ML_REPORTS_DIR)
	ML_EXPORT_DIR=$(ML_EXPORT_DIR) ML_REPORTS_DIR=$(ML_REPORTS_DIR) \
		python3 scripts/ml/early_warning_soy.py --export-dir $(ML_EXPORT_DIR) --out-dir $(ML_REPORTS_DIR)

ci-ml-train-soy: python-install-ml
	python3 scripts/ci/test_ml_train_unit.py
	LAKE_LOCAL_ROOT=$(CI_ML_DATASET_LAKE) python3 scripts/ci/seed_ml_soy_daily_features.py
	$(MAKE) ml-dataset-export \
		LAKE_LOCAL_ROOT=$(CI_ML_DATASET_LAKE) \
		ML_EXPORT_DIR=$(CI_ML_EXPORT_DIR)
	$(MAKE) ml-train-soy \
		ML_EXPORT_DIR=$(CI_ML_EXPORT_DIR) \
		ML_TRAIN_DIR=$(CI_ML_TRAIN_DIR) \
		ML_REPORTS_DIR=$(CI_ML_REPORTS_DIR) \
		ML_REGISTRY_DIR=$(CI_ML_REGISTRY_DIR)
	ML_TRAIN_DIR=$(CI_ML_TRAIN_DIR) ML_REPORTS_DIR=$(CI_ML_REPORTS_DIR) ML_REGISTRY_DIR=$(CI_ML_REGISTRY_DIR) \
		python3 scripts/ci/check_phase31_ml_train.py
	@echo "ml-train-soy CI: unit + seed export + LightGBM + SHAP + early-warning + docs gate passed"

ml-frete-export:
	LAKE_LOCAL_ROOT=$(LAKE_ABS) ML_FRETE_EXPORT_DIR=$(ML_FRETE_EXPORT_DIR) \
		python3 scripts/ml/export_frete_dataset.py --lake-root $(LAKE_ABS) --out-dir $(ML_FRETE_EXPORT_DIR)

ml-frete-baselines:
	ML_FRETE_EXPORT_DIR=$(ML_FRETE_EXPORT_DIR) ML_FRETE_BASELINES_DIR=$(ML_FRETE_BASELINES_DIR) \
		python3 scripts/ml/baselines_frete.py --export-dir $(ML_FRETE_EXPORT_DIR) --out-dir $(ML_FRETE_BASELINES_DIR)

ml-train-frete: python-install-ml ml-frete-export ml-frete-baselines
	ML_FRETE_EXPORT_DIR=$(ML_FRETE_EXPORT_DIR) ML_FRETE_TRAIN_DIR=$(ML_FRETE_TRAIN_DIR) \
	ML_FRETE_REGISTRY_DIR=$(ML_FRETE_REGISTRY_DIR) \
		python3 scripts/ml/train_frete.py --export-dir $(ML_FRETE_EXPORT_DIR) --out-dir $(ML_FRETE_TRAIN_DIR) \
		--registry-dir $(ML_FRETE_REGISTRY_DIR) --require-gate
	ML_FRETE_EXPORT_DIR=$(ML_FRETE_EXPORT_DIR) ML_REPORTS_DIR=$(ML_REPORTS_DIR) \
		python3 scripts/ml/shap_ablation_frete.py --export-dir $(ML_FRETE_EXPORT_DIR) --out-dir $(ML_REPORTS_DIR)
	ML_FRETE_EXPORT_DIR=$(ML_FRETE_EXPORT_DIR) ML_REPORTS_DIR=$(ML_REPORTS_DIR) \
		python3 scripts/ml/early_warning_frete.py --export-dir $(ML_FRETE_EXPORT_DIR) --out-dir $(ML_REPORTS_DIR)
	@echo "ml-train-frete: export + baselines + LightGBM + SHAP + alerts done"

ci-ml-frete: python-install-ml
	python3 scripts/ci/test_ml_frete_unit.py
	LAKE_LOCAL_ROOT=$(CI_ML_FRETE_LAKE) python3 scripts/ci/seed_ml_frete.py
	$(MAKE) ml-train-frete \
		LAKE_LOCAL_ROOT=$(CI_ML_FRETE_LAKE) \
		ML_FRETE_EXPORT_DIR=$(CI_ML_FRETE_EXPORT_DIR) \
		ML_FRETE_BASELINES_DIR=$(CI_ML_FRETE_BASELINES_DIR) \
		ML_FRETE_TRAIN_DIR=$(CI_ML_FRETE_TRAIN_DIR) \
		ML_REPORTS_DIR=$(CI_ML_FRETE_REPORTS_DIR) \
		ML_FRETE_REGISTRY_DIR=$(CI_ML_FRETE_REGISTRY_DIR)
	ML_FRETE_EXPORT_DIR=$(CI_ML_FRETE_EXPORT_DIR) ML_FRETE_TRAIN_DIR=$(CI_ML_FRETE_TRAIN_DIR) \
	ML_REPORTS_DIR=$(CI_ML_FRETE_REPORTS_DIR) ML_FRETE_REGISTRY_DIR=$(CI_ML_FRETE_REGISTRY_DIR) \
		python3 scripts/ci/check_phase32_ml_frete.py
	@echo "ci-ml-frete: unit + seed + train + docs gate passed"

# Real soy train on local lake (fails if CEPEA history / export too small).
ml-train-soy-real: python-install-ml
	@echo "Exporting real soy training set from $(LAKE_ABS) ..."
	$(MAKE) ml-dataset-export LAKE_LOCAL_ROOT=$(LAKE_ABS) ML_EXPORT_DIR=$(ML_EXPORT_DIR)
	@python3 -c "import json,sys; m=json.load(open('$(ML_EXPORT_DIR)/manifest.json')); n=m.get('row_count',0); \
min_n=int('$(ML_SOY_REAL_MIN_ROWS)'); \
print(f'real soy export rows={n} min={min_n}'); \
sys.exit(0 if n>=min_n else 1)" || (echo "BLOCKED: CEPEA/soy feature history too short. See .local/phases/32-real-ml-hardware-tests/TASKS.md R1–R2" >&2; exit 1)
	$(MAKE) ml-train-soy \
		ML_EXPORT_DIR=$(ML_EXPORT_DIR) \
		ML_TRAIN_DIR=$(ML_TRAIN_DIR) \
		ML_REPORTS_DIR=$(ML_REPORTS_DIR) \
		ML_REGISTRY_DIR=$(ML_REGISTRY_DIR)
	@echo "ml-train-soy-real: PASS"

# Phase 32 Track R — rebuild CEPEA history + features + real soy train on this machine.
cepea-soja-paranagua-history:
	python3 scripts/ml/build_cepea_paranagua_history_bulk.py \
		--out $(CURDIR)/.local/ml/bulk/cepea_soja_paranagua_history.json \
		--min-rows $(ML_SOY_REAL_MIN_ROWS)
	CEPEA_BULK_PATH=$(CURDIR)/.local/ml/bulk/cepea_soja_paranagua_history.json \
	LAKE_LOCAL_ROOT=$(LAKE_ABS) \
		python3 scripts/ml/land_cepea_paranagua_history.py --min-rows $(ML_SOY_REAL_MIN_ROWS)

rebuild-soy-daily-features-local:
	LAKE_LOCAL_ROOT=$(LAKE_ABS) python3 scripts/ml/rebuild_soy_daily_features_local.py --min-rows $(ML_SOY_REAL_MIN_ROWS)

ml-train-soy-real-full: python-install-ml cepea-soja-paranagua-history rebuild-soy-daily-features-local
	$(MAKE) ml-train-soy-real
	@echo "ml-train-soy-real-full: history + features + train done"

unified-db-sync: build-processor migrate-up
	@test -n "$(DATABASE_URL)"
	LAKE_LOCAL_ROOT=$(LAKE_ABS) DATABASE_URL="$(DATABASE_URL)" DUCKDB_BIN="$(DUCKDB_BIN)" DUCKDB_PATH=$(DUCKDB_PATH) UNIFIED_DB_SYNC_MARTS="$(UNIFIED_DB_SYNC_MARTS)" ./$(BIN_DIR)/processor sync-postgres
	DATABASE_URL="$(DATABASE_URL)" python3 scripts/ci/verify_unified_db_sync.py --lake-root "$(LAKE_ABS)"
	@(command -v psql >/dev/null 2>&1 && psql "$(DATABASE_URL)" -c "\dt analytics.*") || docker compose exec -T postgres psql -U open_data_agro -d open_data_agro -c "\dt analytics.*"

ci-unified-db-sync: seed-unified-db-gold
	$(MAKE) unified-db-sync \
		LAKE_LOCAL_ROOT=$(CI_UNIFIED_DB_LAKE) \
		DATABASE_URL="$(DATABASE_URL)"

seed-unified-db-gold:
	LAKE_LOCAL_ROOT=$(CI_UNIFIED_DB_LAKE) python3 scripts/ci/seed_unified_db_gold.py

conab-mvp:
	LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT) python3 scripts/ci/seed_dbt_silver.py
	$(MAKE) dbt-build LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)
	$(MAKE) analytics-init LAKE_LOCAL_ROOT=$(LAKE_ABS) DUCKDB_PATH=$(DUCKDB_PATH)
	$(MAKE) analytics-smoke DUCKDB_PATH=$(DUCKDB_PATH)
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.conab_serie_historica_graos"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.conab_estimativa_cana"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.conab_serie_historica_cana"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.conab_estimativa_cafe"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.conab_serie_historica_cafe"
	$(DUCKDB_BIN) $(DUCKDB_PATH) -c "SELECT COUNT(*) FROM analytics.conab_custo_producao"
	$(MAKE) validate-codigo-ibge LAKE_LOCAL_ROOT=$(LAKE_LOCAL_ROOT)

clean:
	rm -rf $(BIN_DIR)

source-health-bot:
	go run ./cmd/source-health-bot

ci-source-health-bot:
	go test ./internal/sourceprobe/... -count=1
	go test ./internal/ingest/... -count=1
	rm -rf /tmp/source-health-reports-ci
	OPEN_DATA_AGRO_ROOT=$(CURDIR) go run ./cmd/source-health-bot --report-dir /tmp/source-health-reports-ci

ci-docs-status:
	python3 scripts/ci/check_readme_status.py
	python3 scripts/ci/check_official_sources_status.py
	python3 scripts/ci/check_implementation_plan.py
	python3 scripts/ci/check_new_dataset_checklist.py
	python3 scripts/ci/check_new_project_checklist.py
	python3 scripts/ci/check_data_history_ranges.py
	python3 scripts/ci/check_benchmark_profiles.py
	python3 scripts/ci/check_prohort_official_reference.py
	python3 scripts/ci/check_phase6_quality_docs.py
	python3 scripts/ci/check_docs_links.py
	python3 scripts/ci/check_workflow_permissions.py

source-health-publish:
	bash scripts/source-health-publish.sh
