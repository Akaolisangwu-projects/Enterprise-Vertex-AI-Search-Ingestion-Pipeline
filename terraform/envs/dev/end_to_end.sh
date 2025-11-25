#!/usr/bin/env bash
set -euo pipefail

PROJECT_ID="sonorous-hangar-340803"
REGION="us-central1"
DATASTORE_ID="retail-search-ds-2025-11-10-v1"

RAW_BUCKET="gs://${PROJECT_ID}-raw"
PROCESSED_BUCKET="gs://${PROJECT_ID}-processed"
DATE_TAG="$(date +%Y%m%d-%H%M%S)"
EVID="evidence-${DATE_TAG}"
mkdir -p "$EVID"

echo "Project: $PROJECT_ID | Region: $REGION | Datastore: $DATASTORE_ID"
echo "Evidence dir: $EVID"

echo "==> Checking Cloud Run Jobs..."
for c in jira confluence bitbucket nero; do
  JOB="connector-${c}"
  echo "   - $JOB"
  gcloud run jobs describe "$JOB" --region "$REGION" --project "$PROJECT_ID" >/dev/null
done
echo "OK."

echo "==> Executing jobs..."
for c in jira confluence bitbucket nero; do
  JOB="connector-${c}"
  echo "Running $JOB ..."
  gcloud run jobs execute "$JOB" --region "$REGION" --project "$PROJECT_ID" --wait || true
done

echo "==> Capturing logs as NDJSON..."
function latest_exec() {
  gcloud run jobs executions list --job "$1" --region "$REGION" --project "$PROJECT_ID" \
    --format='value(name)' --sort-by="~createTime" --limit=1
}

for c in jira confluence bitbucket nero; do
  JOB="connector-${c}"
  EXEC=$(latest_exec "$JOB" || true)
  OUT_LOCAL="${EVID}/raw-${c}-${DATE_TAG}.ndjson"

  if [[ -n "${EXEC:-}" ]]; then
    echo "  - Fetching logs for $JOB ($EXEC)"
    gcloud logging read \
      'resource.type="cloud_run_job" AND labels."run.googleapis.com/execution_name"="'$EXEC'"' \
      --project "$PROJECT_ID" --limit=2000 --format='value(textPayload)' \
      | sed '/^$/d' > "$OUT_LOCAL" || true
  fi

  if [[ -s "$OUT_LOCAL" ]]; then
    echo "     Saved $(wc -l < "$OUT_LOCAL") lines → $OUT_LOCAL"
  else
    echo "     WARN: No lines captured for $JOB."
  fi
done

echo "==> Upload RAW NDJSON"
for f in ${EVID}/raw-*.ndjson; do
  gsutil cp "$f" "${RAW_BUCKET}/raw/${DATE_TAG}/"
done

echo "==> Transform RAW → PROCESSED"
TRANS_DIR="${EVID}/processed"
mkdir -p "$TRANS_DIR"

python3 - <<'PY'
import json, glob, os
raw_files = glob.glob("evidence-*/raw-*.ndjson") + glob.glob("raw-*.ndjson")
out_dir = [d for d in os.listdir('.') if d.startswith('evidence-')][-1] + "/processed"
os.makedirs(out_dir, exist_ok=True)
for rf in raw_files:
    base = os.path.basename(rf).replace("raw-", "processed-")
    out = os.path.join(out_dir, base)
    with open(rf, 'r', encoding='utf-8', errors='ignore') as inp, open(out, 'w') as outp:
        for line in inp:
            line = line.strip()
            if not line:
                continue
            try:
                obj = json.loads(line)
            except:
                continue
            json.dump(obj, outp, separators=(',', ':'))
            outp.write('\n')
PY

echo "==> Upload PROCESSED NDJSON"
gsutil -m cp "${TRANS_DIR}/processed-"*.ndjson "${PROCESSED_BUCKET}/processed/${DATE_TAG}/" || true

echo "==> Importing into Discovery Engine..."
TOKEN="$(gcloud auth print-access-token)"
IMPORT_BODY="${EVID}/import-request.json"
IMPORT_OUT="${EVID}/import-response.json"

cat > "$IMPORT_BODY" <<JSON
{
  "gcsSource": {
    "inputUris": ["${PROCESSED_BUCKET}/processed/${DATE_TAG}/*.ndjson"]
  },
  "autoGenerateIds": true
}
JSON

curl -s -X POST \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "X-Goog-User-Project: ${PROJECT_ID}" \
  -H "Content-Type: application/json" \
  -d @"${IMPORT_BODY}" \
  "https://discoveryengine.googleapis.com/v1/projects/${PROJECT_ID}/locations/global/collections/default_collection/dataStores/${DATASTORE_ID}/branches/default_branch/documents:import" \
  | tee "$IMPORT_OUT"

OP_NAME=$(jq -r '.name // empty' "$IMPORT_OUT" || true)
if [[ -n "$OP_NAME" && "$OP_NAME" != "null" ]]; then
  echo "Polling import op: $OP_NAME"
  for i in {1..30}; do
    sleep 5
    curl -s -H "Authorization: Bearer ${TOKEN}" -H "X-Goog-User-Project: ${PROJECT_ID}" \
      "https://discoveryengine.googleapis.com/v1/${OP_NAME}" \
      | tee "${EVID}/import-op-${i}.json"
    DONE=$(jq -r '.done // false' "${EVID}/import-op-${i}.json")
    [[ "$DONE" == "true" ]] && break
  done
fi

echo "==> Test search"
SEARCH_Q="jira"
SEARCH_REQ="${EVID}/search-request.json"
SEARCH_OUT="${EVID}/search-response.json"

cat > "$SEARCH_REQ" <<JSON
{
  "query": "${SEARCH_Q}",
  "pageSize": 5
}
JSON

curl -s -X POST \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "X-Goog-User-Project: ${PROJECT_ID}" \
  -H "Content-Type: application/json" \
  -d @"${SEARCH_REQ}" \
  "https://discoveryengine.googleapis.com/v1/projects/${PROJECT_ID}/locations/global/collections/default_collection/dataStores/${DATASTORE_ID}/servingConfigs/default_search:search" \
  | tee "$SEARCH_OUT"

echo "Top result titles:"
jq -r '.results[].document.derivedStructData.title // .results[].document.structData.title // "—"' "$SEARCH_OUT" | head -n 5

echo "==> Evidence"
gcloud artifacts docker images list "us-central1-docker.pkg.dev/${PROJECT_ID}/connectors" \
  --project "$PROJECT_ID" | tee "${EVID}/artifact-images.txt"

for c in jira confluence bitbucket nero; do
  JOB="connector-${c}"
  gcloud run jobs describe "$JOB" --region "$REGION" --project "$PROJECT_ID" \
    --format='yaml(name,template.template.spec.containers[0].image,template.template.spec.containers[0].env)' \
    | tee -a "${EVID}/jobs-describe.yaml"
  EXEC=$(latest_exec "$JOB" || true)
  echo "${JOB}: latest execution = ${EXEC}" | tee -a "${EVID}/jobs-executions.txt"
done

gsutil ls "${RAW_BUCKET}/raw/${DATE_TAG}/" | tee "${EVID}/raw-files.txt" || true
gsutil ls "${PROCESSED_BUCKET}/processed/${DATE_TAG}/" | tee "${EVID}/processed-files.txt" || true

echo "======================================="
echo "DONE. Evidence pack: ${EVID}/"
echo "======================================="

