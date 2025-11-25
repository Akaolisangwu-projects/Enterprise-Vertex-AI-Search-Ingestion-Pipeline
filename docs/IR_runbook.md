# Incident Response Runbook — Retail Search Platform

## Severity Levels

| Sev | Impact |
|---|---|
SEV1 | Search unavailable, business impact |
SEV2 | Degraded search quality/latency |
SEV3 | Connector backlog growing |
SEV4 | Misconfig or alert noise |

## On-Call Flow

1) Receive alert (PagerDuty / Slack)
2) Acknowledge within 5 minutes
3) Check dashboards / logs
4) Mitigate user impact
5) Document timeline
6) File RCA within 48 hours

## Common Playbooks

### Search returning no results
- Check Vertex AI Search logs
- Verify branch and ingestion
- Re-run ingestion job
- Validate schema / output format

### Connector failing
- Cloud Run logs: `gcloud run jobs executions list`
- Validate config in Secret Manager
- Check rate limits / endpoint

### Index stale
- Check Pub/Sub queue depth
- Rerun Cloud Run job
- Confirm scheduler

### Access issues
- Validate IAM bindings
- Confirm service account key rotation

## Communication

- SEV1/2: Exec + stakeholders
- SEV3: Platform + ML team
- SEV4: Internal SRE chat

## After Action
- Run RCA process
- Patch gaps (code, docs, monitoring)
- Update runbooks
