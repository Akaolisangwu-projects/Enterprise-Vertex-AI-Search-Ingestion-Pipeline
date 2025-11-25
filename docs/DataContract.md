# Data Contract — Retail Search Platform

This contract ensures **safe, clean, and governed** data enters Vertex AI Search.

## Schema

| Field | Type | Notes |
|------|------|------|
id | string | Unique identifier |
title | string | Display name |
content | string | Searchable body text |
source | string | Allowed source set below |
tags | list | Optional keywords |
timestamp | string | ISO-8601 |

See `configs/discovery-engine/document-schema.json`.

## Allowed Sources
- jira
- confluence
- bitbucket
- nero

## Required Fields

- `id`
- `content`
- `source`

## Rejected Conditions

| Rule | Reason |
|---|---|
Empty content | No spam / blank docs |
PII patterns | Security & privacy |
Disallowed source | Access control |
Oversized doc >50KB | Cost & latency |

## Enforcement Layers

| Layer | Tool |
|---|---|
Pre-ingest | OPA (data-validation.rego) |
CI | JSON schema validation |
Runtime | Python transform validation |
Vertex | Content checks |

## What This Gives Us

✅ No PII in search  
✅ Only approved sources  
✅ Clean content for ML ranking  
✅ Consistent governance across pipelines

By codifying data rules, we replicate **Home Depot-grade search governance**.
