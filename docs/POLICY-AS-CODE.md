# Policy-as-Code for Vertex Retail Search Platform

This project enforces **security and data governance** through policy automation.

## Why Policy-as-Code?

| Goal | Mechanism |
|------|-----------|
Prevent insecure infra | tfsec + OPA Terraform policies |
Prevent bad data in search index | OPA data validation |
Protect secrets | Secret Manager + no hardcoded keys |
Ensure least-privilege IAM | Terraform IAM + SA scoping |
Prevent public buckets | OPA + tfsec alerts |

## Tools

| Tool | Purpose |
|------|--------|
tfsec | Static IaC security scanning |
OPA Conftest | Run policy logic against Terraform plan + docs |
GitHub Actions | CI gate for infra/data security |
KMS CMEK | Customer-managed encryption keys |
Secret Manager | Connector + AI config |

## Pipeline Flow

1. Developer commits code
2. GitHub Actions runs:
   - Terraform fmt/validate/plan
   - tfsec security scan
   - OPA policy checks on plan.json
   - OPA data rules on sample docs
   - JSON Schema validation
3. Build allowed → manual or automated apply

## Policy Rules Enforced

### Infrastructure Policies (OPA + tfsec)
- All GCS buckets must use CMEK
- No public buckets
- No public service accounts
- Cloud Run jobs must specify SA + VPC
- Secret Manager used for config
- Artifact Registry only (no public Docker Hub pulls)

### Data Policies (OPA)
- No empty documents
- Allowed `source:` values only (jira, confluence, bitbucket, nero)
- Reject PII patterns (extendable)
- Max record size enforced

## Key Files

| File | Purpose |
|------|--------|
`configs/policy/tfsec.yml` | IaC security config |
`configs/policy/conftest-policy.rego` | Terraform rules |
`configs/policy/data-validation.rego` | Data rules |

## Result

> The search platform **cannot deploy or index** without passing enforceable enterprise security rules.

This simulates how Home Depot enforces controls across cloud + AI workloads.
