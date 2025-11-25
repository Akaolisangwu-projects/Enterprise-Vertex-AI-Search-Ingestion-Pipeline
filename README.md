# Enterprise-Vertex-AI-Search-Ingestion-Pipeline

## Executive Summary
Enterprise-Vertex-AI-Search-Ingestion-Pipeline is an end-to-end, enterprise-grade ingestion and semantic search platform that centralizes organizational knowledge from Jira, Confluence, Bitbucket, Nero, and other internal systems into a unified, AI-ready dataset. I designed this platform to solve the long‑standing challenge of knowledge fragmentation within large organizations by building a standardized ingestion, validation, transformation, and search architecture aligned to Vertex AI Search and modern enterprise governance standards.

This project establishes a fully governed, contract‑driven data ingestion pipeline that transforms scattered enterprise content into structured, validated, enriched documents suitable for semantic search, Retrieval-Augmented Generation (RAG), internal copilots, LLM applications, and discovery workflows. The platform is engineered with SRE principles, DevSecOps guardrails, Terraform-based infrastructure orchestration, and policy-as-code governance to ensure scalability, reliability, and long-term maintainability.

## Architecture
```text
 ┌─────────────────────────────────────────┐
 │ Enterprise Source Systems               │
 │ Jira · Confluence · Bitbucket · Nero   │
 └─────────────────────┬───────────────────┘
                       │
                       ▼
 ┌─────────────────────────────────────────┐
 │ Ingestion Connectors (Dockerized Apps) │
 │ Auth · Pagination · Extraction         │
 └─────────────────────┬───────────────────┘
                       │
                       ▼
 ┌─────────────────────────────────────────┐
 │ Raw Storage Layer (GCS + KMS)          │
 │ Encrypted raw documents                │
 └─────────────────────┬───────────────────┘
                       │
                       ▼
 ┌─────────────────────────────────────────┐
 │ Transformation Pipeline                 │
 │ Normalize · Clean · Enrich             │
 └─────────────────────┬───────────────────┘
                       │
                       ▼
 ┌─────────────────────────────────────────┐
 │ Processed Storage Layer (GCS)          │
 │ Schema-aligned enriched documents      │
 └─────────────────────┬───────────────────┘
                       │
                       ▼
 ┌──────────────────────────────────────────┐
 │ Schema + Contract Validation (OPA)       │
 │ Field checks · Access rules · Governance │
 └─────────────────────┬────────────────────┘
                       │
                       ▼
 ┌──────────────────────────────────────────┐
 │ Vertex AI Search (Discovery Engine)      │
 │ Batch import · Indexing · Serving        │
 └─────────────────────┬────────────────────┘
                       │
                       ▼
 ┌──────────────────────────────────────────┐
 │ Enterprise Search & AI Layer             │
 │ Semantic search · RAG · Copilots         │
 └──────────────────────────────────────────┘
```

## Repository Structure
```text
Enterprise-Vertex-AI-Search-Ingestion-Pipeline/
│
├── configs/
│   ├── params/
│   │   ├── env-dev.yaml
│   │   └── access-groups.yaml
│   ├── connectors/
│   │   ├── jira.yaml
│   │   ├── confluence.yaml
│   │   ├── bitbucket.yaml
│   │   └── nero.yaml
│   ├── discovery-engine/
│   │   ├── document-schema.json
│   │   └── datasource-contract.yaml
│   ├── sre/
│   │   ├── slos.yaml
│   │   └── alerts.yaml
│   ├── policy/
│   │   ├── tfsec.yml
│   │   ├── conftest-policy.rego
│   │   └── data-validation.rego
│   ├── ci/
│   │   └── github-actions.yaml
│   └── samples/
│       ├── doc-batch.ndjson
│       └── query.json
│
├── terraform/
│   ├── envs/
│   │   └── dev/
│   │       ├── .terraform.lock.hcl
│   │       ├── end_to_end.sh
│   │       ├── import-op-1.json
│   │       ├── import-request.json
│   │       ├── import-response.json
│   │       ├── main.tf
│   │       ├── search-request.json
│   │       ├── search-response.json
│   │       └── variables.tf
│   └── modules/
│       ├── networking/
│       ├── security/
│       ├── data-plane/
│       ├── discovery-engine/
│       ├── monitoring/
│       └── iam/
│
├── connectors/
│   ├── jira_pull/
│   │   ├── main.py
│   │   └── Dockerfile
│   ├── confluence_pull/
│   │   ├── main.py
│   │   └── Dockerfile
│   ├── bitbucket_pull/
│   │   ├── main.py
│   │   └── Dockerfile
│   └── nero_pull/
│       ├── main.py
│       └── Dockerfile
│
├── transform/
│   ├── main.py
│   └── requirements.txt
│
├── docs/
│   ├── POLICY-AS-CODE.md
│   ├── SLOs.md
│   ├── IR_runbook.md
│   ├── RCA_template.md
│   └── DataContract.md
│
└── .github/
    └── workflows/
        └── github-actions.yaml
```

## What This Platform Implements
I designed this platform to behave like a production-ready enterprise ingestion service, not a simple ETL script. It includes:

### Multi‑Source Ingestion Connectors
Each connector independently handles:
- Authentication and token lifecycle
- Pagination across large enterprise datasets
- Rich metadata extraction from Jira, Confluence, Bitbucket, and Nero
- Normalized raw output into secure GCS buckets

### Transformation Layer
The transformation engine:
- Sanitizes HTML and wiki formats
- Converts nested JSON into flattened structures
- Enriches metadata (tags, labels, URLs, timestamps, access groups)
- Normalizes all sources into a consistent enterprise document schema

### Contract-Driven Validation
I enforce total governance before indexing using:
- JSON Schema validation
- Datasource contract validation
- OPA Rego-based policy enforcement

### Terraform-Based Infrastructure
Modular Terraform provisions:
- Vertex AI Search data stores
- GCS storage layers (raw, processed, rejected)
- IAM service accounts per connector
- KMS encryption
- Monitoring and alerting
- Networking and security controls

### CI/CD Automation
GitHub Actions validates:
- Policy compliance via Conftest
- IaC security via tfsec
- Transformation schema compliance
- Connector builds and tests
- Terraform plan and enforcement

### SRE Reliability Engineering
I implemented:
- SLOs for ingestion freshness, index health, import latency
- Log-based alerting rules
- Incident response runbook
- RCA workflow templates

## How the Platform Integrates with Vertex AI Search
### Schema Registration
The Discovery Engine schema defines:
- Identifiers
- Content fields
- Metadata fields
- Filterable dimensions

### Document Import
Validated documents flow into:
- GCS → Import pipeline → Discovery Engine DataStore

### Search Capabilities Enabled
- Hybrid search (vector + keyword)
- Metadata faceting
- Semantic relevance
- Fast retrieval for RAG / LLM workflows

### Downstream AI Systems
The platform directly powers:
- Enterprise copilots
- Internal search portals
- Incident response bots
- Knowledge discovery engines

## Enterprise Benefits
### Enterprise Knowledge Unification
- Centralizes all engineering and organizational knowledge
- Removes silos across Jira/Confluence/Bitbucket/Nero

### AI Readiness at Scale
- Produces structured, enriched, validated documents ready for LLMs

### Governance and Compliance
- Policy-as-code guarantees safe ingestion
- Contract-driven validation prevents schema drift

### Operational Reliability
- SLOs + alerts + runbooks = production-ready reliability

### Scalability and Extensibility
- Easy onboarding of new sources
- Repeatable multi-environment deployments

## Deployment Guide
1. Configure environment files:
   - `configs/params/env-dev.yaml`: set project ID, region, bucket prefixes, and environment-specific flags.
   - `configs/params/access-groups.yaml`: define logical access groups and how they map to identities/roles.
2. Configure connector YAML files for each source under `configs/connectors/` (Jira, Confluence, Bitbucket, Nero).
3. Validate schema and contract under `configs/discovery-engine/`:
   - `document-schema.json`: adjust or extend schema fields if needed.
   - `datasource-contract.yaml`: align business rules and contract expectations with your document types.
4. Deploy infrastructure:
```bash
cd terraform/envs/dev
terraform init
terraform apply
```
5. Build and push images:
```bash
docker build -t <registry>/jira connectors/jira_pull
docker push <registry>/jira

docker build -t <registry>/confluence connectors/confluence_pull
docker push <registry>/confluence

docker build -t <registry>/bitbucket connectors/bitbucket_pull
docker push <registry>/bitbucket

docker build -t <registry>/nero connectors/nero_pull
docker push <registry>/nero
```
6. Deploy ingestion services (for example as Cloud Run jobs) wired to the images, configs, and service accounts created by Terraform.
7. Validate imports using:
   - `terraform/envs/dev/import-request.json` to model a batch import.
   - `terraform/envs/dev/import-response.json` to verify that the request is accepted and processed.
   - `terraform/envs/dev/search-request.json` and `terraform/envs/dev/search-response.json` to validate real search behavior.

## Local Development Instructions
### Run transform pipeline
```bash
cd transform
pip install -r requirements.txt
python main.py --input ../configs/samples/doc-batch.ndjson --output ./out.ndjson
```
Use this to iterate on transformation logic, verify schema alignment, and check metadata enrichment locally.

### Run connectors locally
```bash
python connectors/jira_pull/main.py --config configs/connectors/jira.yaml --env configs/params/env-dev.yaml
```
Run similar commands for Confluence, Bitbucket, and Nero to debug authentication, pagination, and payload structure without redeploying containers.

### Policy validation
```bash
conftest test configs/policy
tfsec terraform/
```
Use this to quickly confirm that configuration, policies, and Terraform changes still comply with governance and security rules before pushing to CI.

### Terraform testing
```bash
cd terraform/envs/dev
terraform validate
terraform plan
```
Validate syntax and preview infrastructure changes for the dev environment to ensure that adjustments to modules or variables behave as expected.

## Evidence Pack

This project includes full enterprise evidence artifacts that show how the platform is governed, operated, and validated end-to-end:

- `docs/SLOs.md`  
  Documents the service-level objectives for this platform (for example ingestion freshness, error budgets, and latency targets) so reliability expectations are explicit and measurable.

- `docs/POLICY-AS-CODE.md`  
  Describes how I implement governance and security using policy-as-code, including where OPA, Conftest, and tfsec are applied in the pipeline and what types of misconfigurations they are designed to catch.

- `docs/IR_runbook.md`  
  Provides a step-by-step incident response playbook for this ingestion and search stack, detailing how I expect engineers to triage, investigate, and recover from ingestion failures, import errors, or degraded search results.

- `docs/RCA_template.md`  
  Defines a consistent structure for root cause analysis after incidents, capturing symptoms, impact, contributing factors, and corrective actions so the platform continuously improves over time.

- `docs/DataContract.md`  
  Explains the document data contract in human-readable terms: required fields, allowed values, metadata expectations, and lifecycle rules for content flowing into Vertex AI Search.

- `configs/discovery-engine/datasource-contract.yaml`  
  Encodes the data contract in a machine-readable format that the platform uses to validate documents before they are imported, ensuring only contract-compliant content is sent to the index.

- `terraform/envs/dev/import-request.json`  
  Example Discovery Engine import request body that shows how processed NDJSON files in GCS are referenced and imported into the Vertex AI Search datastore.

- `terraform/envs/dev/import-response.json`  
  Sample response from the import API used to verify that the request was accepted, to inspect any per-document errors, and to confirm that the import pipeline is functioning correctly.

- `terraform/envs/dev/search-request.json`  
  Example search request payload that demonstrates how clients query the search endpoint (query text, pagination, and parameters) once documents are indexed.

- `terraform/envs/dev/search-response.json`  
  Example search response showing the shape of results returned from Vertex AI Search, including mapped fields and metadata, used to validate that ingestion and indexing produced the expected search behavior.

- `terraform/envs/dev/end_to_end.sh`  
  End-to-end dev orchestration script that runs connector jobs, captures logs as NDJSON, uploads raw and processed files to GCS, triggers a Discovery Engine import, polls the long-running operation, executes a test search, and writes all artifacts into a timestamped `evidence-*` directory as a full proof-of-life for the platform.
