#!/usr/bin/env python3
"""
Transform raw connector docs into Vertex Search-ready format.

Pipeline:
1. Read NDJSON input (stdin or file)
2. Validate required fields
3. Clean text content
4. Enforce data contract
5. Output NDJSON
"""

import sys, json, re
from datetime import datetime
from bs4 import BeautifulSoup

REQUIRED_FIELDS = {"id", "content", "source"}
ALLOWED_SOURCES = {"jira", "confluence", "bitbucket", "nero"}

PII_PATTERNS = [
    r"\b\d{3}-\d{2}-\d{4}\b",         # SSN format
    r"\b4[0-9]{12}(?:[0-9]{3})?\b",   # VISA card
]

def clean_text(text):
    if not text:
        return ""
    # Strip HTML
    text = BeautifulSoup(text, "lxml").get_text()
    # Normalize whitespace
    text = " ".join(text.split())
    # Lowercase for consistency
    return text.strip()

def violates_pii(text):
    for pattern in PII_PATTERNS:
        if re.search(pattern, text):
            return True
    return False

def transform_record(record):
    # Required field check
    if not REQUIRED_FIELDS.issubset(record.keys()):
        return None, "missing_required_fields"

    # Allowed source check
    if record.get("source") not in ALLOWED_SOURCES:
        return None, f"disallowed_source:{record.get('source')}"

    content = clean_text(record.get("content", ""))

    if not content:
        return None, "empty_content"

    if violates_pii(content):
        return None, "pii_detected"

    return {
        "id": record["id"],
        "title": clean_text(record.get("title", "")),
        "content": content,
        "tags": record.get("tags", []),
        "source": record["source"],
        "timestamp": record.get("timestamp") or datetime.utcnow().isoformat() + "Z"
    }, None

def main():
    input_stream = sys.stdin

    for line in input_stream:
        try:
            record = json.loads(line.strip())
        except json.JSONDecodeError:
            continue

        processed, err = transform_record(record)
        if processed:
            print(json.dumps(processed))
        else:
            # Send errors to stderr for monitoring, not pipeline breakage
            print(f"[REJECTED] {err}: {record.get('id')}", file=sys.stderr)

if __name__ == "__main__":
    main()
