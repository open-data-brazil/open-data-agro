#!/usr/bin/env bash
# Start Docker MinIO, seed bucket, run STORAGE_MODE=minio Go integration tests.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

if ! command -v docker >/dev/null 2>&1; then
  echo "run_minio_integration: docker required" >&2
  exit 1
fi

echo "Starting MinIO (docker compose)..."
docker compose up -d minio

echo "Waiting for MinIO health..."
for _ in $(seq 1 30); do
  if curl -sf http://localhost:9000/minio/health/live >/dev/null 2>&1; then
    break
  fi
  sleep 2
done
if ! curl -sf http://localhost:9000/minio/health/live >/dev/null 2>&1; then
  echo "run_minio_integration: MinIO did not become healthy" >&2
  docker compose logs --tail=50 minio >&2 || true
  exit 1
fi

docker compose run --rm minio-init

export MINIO_INTEGRATION=1
export MINIO_ENDPOINT="${MINIO_ENDPOINT:-http://localhost:9000}"
export MINIO_ACCESS_KEY="${MINIO_ACCESS_KEY:-minioadmin}"
export MINIO_SECRET_KEY="${MINIO_SECRET_KEY:-minioadmin}"
export MINIO_BUCKET="${MINIO_BUCKET:-open-data-agro}"

run_with_retry() {
  local attempt
  for attempt in 1 2 3; do
    if "$@"; then
      return 0
    fi
    echo "run_minio_integration: attempt ${attempt} failed: $*" >&2
    sleep 2
  done
  return 1
}

echo "MinIO bronze store (Put/List)..."
run_with_retry go test ./internal/storage -run TestMinIOListPrefixIntegration -count=1

PATH="${ROOT}/.local/bin:${PATH}"
export DUCKDB_BIN="${DUCKDB_BIN:-${ROOT}/.local/bin/duckdb}"

echo "MinIO DuckDB smoke (s3:// bronze URI)..."
run_with_retry go test ./internal/processor -run TestSmokeMinIOPathSwap -count=1

echo "run_minio_integration: PASS"
