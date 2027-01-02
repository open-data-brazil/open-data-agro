# Documentation index — Open Data Agro

> **100% open-source** toolkit for Brazilian agricultural open data.
> All docs in English. Official sources only — no guesswork on schemas or codes.

---

## Start here

| Document | Purpose |
|----------|---------|
| [VISION.md](VISION.md) | Mission, scope, principles, non-goals |
| [GLOSSARY.md](GLOSSARY.md) | Ubiquitous language — use these terms in code |
| [OFFICIAL-SOURCES.md](OFFICIAL-SOURCES.md) | Primary sources per dataset (MAPA, IBGE, CONAB, INMET) |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Module layout, layers, design patterns |
| [CI.md](CI.md) | GitHub Actions workflows and local verification mirrors |
| [TROUBLESHOOTING.md](TROUBLESHOOTING.md) | Common local/CI failures and upstream quirks |
| [adr/README.md](adr/README.md) | Architecture Decision Records index and template |
| [API-CONTRACT.md](API-CONTRACT.md) | Public API contract (functions, types, errors) |
| [ROADMAP.md](ROADMAP.md) | Phases and priorities |
| [POSTGRES-UNIFIED-SYNC.md](POSTGRES-UNIFIED-SYNC.md) | Gold marts → PostgreSQL `analytics` schema (Stage G) |
| [NEW-PROJECT-CHECKLIST.md](NEW-PROJECT-CHECKLIST.md) | Pre-implementation checklist |

## Data operations & quality

| Document | Purpose |
|----------|---------|
| [SOURCE-HEALTH.md](SOURCE-HEALTH.md) | Daily source link health report (auto-generated) |
| [DEFERRED-SOURCES.md](DEFERRED-SOURCES.md) | Deferred/blocked datasets and re-enable checklist |
| [REFRESH-POLICY.md](REFRESH-POLICY.md) | Refresh cadence and validation policy |
| [DATA-HISTORY-RANGES.md](DATA-HISTORY-RANGES.md) | Historical coverage ranges per dataset |
| [NEW-DATASET-CHECKLIST.md](NEW-DATASET-CHECKLIST.md) | Step-by-step checklist for adding datasets |

## Governance (license, security, releases)

| Document | Purpose |
|----------|---------|
| [OPEN-SOURCE.md](OPEN-SOURCE.md) | 100% MIT open source commitment |
| [VERSIONING.md](VERSIONING.md) | SemVer, releases, support window |
| [SECURITY-PRACTICES.md](SECURITY-PRACTICES.md) | Maintainer & integrator security |
| [GOVERNANCE.md](GOVERNANCE.md) | Document map and decision log |
| [../LICENSE](../LICENSE) | MIT license text |
| [../SECURITY.md](../SECURITY.md) | Report vulnerabilities (private) |
| [../CONTRIBUTING.md](../CONTRIBUTING.md) | How to contribute |
| [../CHANGELOG.md](../CHANGELOG.md) | Release history |

## Use cases

| ID | File | Summary |
|----|------|---------|
| UC-001 | [use-cases/UC-001-lookup-municipality.md](use-cases/UC-001-lookup-municipality.md) | Resolve IBGE municipality code for ag data joins |

## For agents

1. Read [AGENTS.md](../AGENTS.md), [GLOSSARY.md](GLOSSARY.md), and [CONTRIBUTING.md](../CONTRIBUTING.md) first.
2. Optional local harness directories (`agent-harness/`, `agent-rules/`, `.cursor/rules/`) are gitignored and may be absent in a fresh clone; if present, use their rule-resolution scripts.
3. Implement only schemas traced to [OFFICIAL-SOURCES.md](OFFICIAL-SOURCES.md).
4. Check [API-CONTRACT.md](API-CONTRACT.md) before adding public exports.
5. Run `make ci-docs-status` and the relevant `make ci-*` gates before pushing.
