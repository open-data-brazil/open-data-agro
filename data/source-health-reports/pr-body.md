## Source health daily probe

### Source health probe

- Executed at: 2026-12-31T13:18:48Z
- Run date: 2026-12-31
- Datasets probed: 131
- OK: 127 · Warning: 4 · Critical: 0
- Updated samples: 11
- Deprecated (2+ days): 0
- Metadata-only confirmations: 0

### Source health alerts

- **anp.combustiveis-precos-medios-municipios** (warning, day 1): Possible link deprecation — official source unreachable after retries. (fetch LPC listing: Get "https://www.gov.br/anp/pt-br/assuntos/precos-e-defesa-da-concorrencia/precos/levantamento-de-precos-de-combustiveis-ultimas-semanas-pesquisadas": read tcp 10.1.1.21:35404->161.148.164.31:443: read: connection reset by peer)
  - https://www.gov.br/anp/pt-br/assuntos/precos-e-defesa-da-concorrencia/precos/levantamento-de-precos-de-combustiveis-ultimas-semanas-pesquisadas
- **mdic.comex-importacao-ncm-mes** (warning, day 1): Possible link deprecation — official source unreachable after retries. (https://api-comexstat.mdic.gov.br/general: probe failed after 3 attempts: Post "https://api-comexstat.mdic.gov.br/general": context deadline exceeded (Client.Timeout exceeded while awaiting headers))
  - https://api-comexstat.mdic.gov.br/general
  - https://comexstat.mdic.gov.br/
- **mdic.comex-exportacao-uf-ncm** (warning, day 1): Possible link deprecation — official source unreachable after retries. (https://api-comexstat.mdic.gov.br/general: probe failed after 3 attempts: Post "https://api-comexstat.mdic.gov.br/general": context deadline exceeded (Client.Timeout exceeded while awaiting headers))
  - https://api-comexstat.mdic.gov.br/general
  - https://comexstat.mdic.gov.br/
- **mdic.comex-importacao-diesel-ncm** (warning, day 1): Possible link deprecation — official source unreachable after retries. (https://api-comexstat.mdic.gov.br/general: probe failed after 3 attempts: Post "https://api-comexstat.mdic.gov.br/general": context deadline exceeded (Client.Timeout exceeded while awaiting headers))
  - https://api-comexstat.mdic.gov.br/general
  - https://comexstat.mdic.gov.br/


See `data/source-health-reports/latest.json` for full outcomes.
