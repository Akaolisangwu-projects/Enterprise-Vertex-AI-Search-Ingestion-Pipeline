# SLOs — Vertex Retail Search Platform

## Availability

| Objective | Target |
|---|---|
Search API uptime | 99.9% monthly |
UI uptime | 99.5% monthly |

## Reliability

| Metric | Target |
|---|---|
Ingestion success rate | 99% |
Freshness | 90% documents < 24 hours |
Search latency p95 | < 500ms |

## Error Budgets

| Window | Budget |
|---|---|
30 days | 43.2 min downtime |

## Monitoring

| Signal | Source |
|-------|--------|
Latency | Cloud Monitoring metrics |
Errors | Cloud Run / Vertex logs |
Document freshness | Pub/Sub & timestamps |
Connector failures | Cloud Run jobs |

## Dashboards

- Cloud Monitoring dashboard
- Connector success/failure charts
- Index growth and freshness trend
- Latency p95 / p99

## Alerting

| Condition | Alert |
|---|---|
Freshness < 90% for 6h | Medium |
Ingest pipeline < 99% | High |
p95 latency > 500ms | Medium |
Job failures spike | High |

SLOs drive **business reliability** and support retail use cases like store ops, inventory search, and knowledge lookup.
