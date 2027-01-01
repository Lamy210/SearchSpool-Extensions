#!/usr/bin/env bash
# Evidence & cross-search contract validation — shape (ajv) + semantic gates.
#
# Shape gate: ajv against schemas/{evidence-metadata,cross-search-result,adapter-capability}.schema.json
# Semantic gate: source registration, verification status, disclosure restriction,
#                adapter capability, MCP compatibility
#
# Usage:
#   bash scripts/validate-evidence.sh <file.json> [...] # 0 = valid, 1 = invalid, 2 = usage
#   bash scripts/validate-evidence.sh --suite            # self-verifying matrix
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
EVIDENCE_SCHEMA="$REPO_ROOT/schemas/evidence-metadata.schema.json"
CROSS_SEARCH_SCHEMA="$REPO_ROOT/schemas/cross-search-result.schema.json"
ADAPTER_CAPABILITY_SCHEMA="$REPO_ROOT/schemas/adapter-capability.schema.json"
ADAPTERS_FILE="$REPO_ROOT/metadata/known-adapters.json"
REGISTRY_FIXTURES_DIR="$REPO_ROOT/fixtures/registry/positive"
AJV_VERSION="5.0.0"
EXPECTED_TOTAL=12

for f in "$EVIDENCE_SCHEMA" "$CROSS_SEARCH_SCHEMA" "$ADAPTER_CAPABILITY_SCHEMA" "$ADAPTERS_FILE"; do
  if [[ ! -f "$f" ]]; then
    echo "ERROR: required file not found at $f" >&2
    exit 2
  fi
done

WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

unwrap_to() {
  local src="$1" dst="$2" record_type="${3:-}"
  node - "$src" "$dst" "$record_type" <<'NODE'
const fs = require('fs');
const [src, dst, recordType] = process.argv.slice(2);
const raw = JSON.parse(fs.readFileSync(src, 'utf8'));
const isFixture = raw && typeof raw === 'object' && 'value' in raw && 'record' in raw;
const d = isFixture ? raw.value : raw;
if (recordType) d._recordType = recordType;
fs.writeFileSync(dst, JSON.stringify(d, null, 2));
NODE
}

read_envelope() {
  node - "$1" <<'NODE'
const fs = require('fs');
const raw = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const isFixture = raw && typeof raw === 'object' && 'value' in raw && 'record' in raw;
const TAB = String.fromCharCode(9);
if (isFixture) {
  process.stdout.write([raw.id, raw.shape_valid ? 'true' : 'false', raw.semantic_expect || '-', raw.record].join(TAB));
} else {
  process.stdout.write('none');
}
NODE
}

schema_for_record() {
  case "$1" in
    evidence-metadata)    echo "$EVIDENCE_SCHEMA" ;;
    cross-search-result)  echo "$CROSS_SEARCH_SCHEMA" ;;
    adapter-capability)   echo "$ADAPTER_CAPABILITY_SCHEMA" ;;
    *)                    echo "" ;;
  esac
}

shape_ok() {
  local schema="$1" payload="$2"
  npx -y "ajv-cli@${AJV_VERSION}" validate --spec=draft2020 --strict=false -s "$schema" -d "$payload" >/dev/null 2>&1
}

check_invariants() {
  node - "$1" "$ADAPTERS_FILE" "$REGISTRY_FIXTURES_DIR" <<'NODE'
const fs = require('fs');
const file = process.argv[2];
const adaptersFile = process.argv[3];
const registryFixturesDir = process.argv[4];
const d = JSON.parse(fs.readFileSync(file, 'utf8'));
let adapters = [];
try {
  const reg = JSON.parse(fs.readFileSync(adaptersFile, 'utf8'));
  adapters = reg.adapters || [];
} catch(e) {}

// Build registered source set from E1.3 positive fixtures
const registeredSources = new Set();
try {
  const files = fs.readdirSync(registryFixturesDir).filter(f => f.endsWith('.json'));
  for (const f of files) {
    const data = JSON.parse(fs.readFileSync(require('path').join(registryFixturesDir, f), 'utf8'));
    if (data && data.value && data.value.source_id) {
      registeredSources.add(data.value.source_id);
    }
  }
} catch(e) {}

const errors = [];
const recordType = d._recordType;

if (recordType === 'evidence-metadata') {
  // EV-04: invalid evidence excluded
  if (d.verification && d.verification.status === 'invalid') {
    errors.push('invalid-evidence-excluded');
  }
  // EV-01: incomplete evidence auto-promote check
  if (d.completeness && d.completeness.has_required_metadata === false) {
    errors.push('incomplete-evidence-auto-promote');
  }
  // EV-01: source registration check against E1.3 registry
  if (d.source_id && !registeredSources.has(d.source_id)) {
    errors.push('unregistered-source:' + d.source_id);
  }
}

if (recordType === 'cross-search-result') {
  // EV-05: MCP compatibility
  if (d.metadata && d.metadata.mcp_compatible === false) {
    errors.push('mcp-incompatible-result');
  }
  // EV-06: disclosure-denied evidence leak
  if (d.results) {
    for (const r of d.results) {
      if (r.evidence_ids) {
        for (const eid of r.evidence_ids) {
          if (eid.startsWith('operator-only:')) {
            errors.push('disclosure-denied-evidence-leak');
            break;
          }
        }
      }
      if (errors.length > 0) break;
    }
  }
}

if (recordType === 'adapter-capability') {
  // EV-03: adapter_id must be in approved list
  const adapterId = d.adapter_id;
  if (adapterId && adapters.length > 0) {
    const found = adapters.some(a => a.id === adapterId || a === adapterId);
    if (!found) {
      errors.push('unregistered-adapter:' + adapterId);
    }
  }
  // EV-03: supported_evidence_types must contain only valid enums
  if (d.supported_evidence_types) {
    const validTypes = ['public-docs', 'local-fixture', 'synthetic'];
    for (const t of d.supported_evidence_types) {
      if (!validTypes.includes(t)) {
        errors.push('unsupported-evidence-type:' + t);
      }
    }
  }
}

if (errors.length > 0) {
  console.log('DENIED:' + errors.join(','));
  process.exit(1);
} else {
  console.log('PASS');
  process.exit(0);
}
NODE
}

# Main logic
if [[ "${1:-}" == "--suite" ]]; then
  PASS=0
  EXPECTED_FAIL=0
  UNEXPECTED=0
  SKIPPED=0

  for category in positive negative semantic-denied; do
    dir="$REPO_ROOT/fixtures/evidence/$category"
    [[ -d "$dir" ]] || continue
    for file in "$dir"/*.json; do
      [[ -f "$file" ]] || continue
      envelope=$(read_envelope "$file")
      if [[ "$envelope" == "none" ]]; then
        echo "SKIP: $file (not a fixture envelope)"
        ((SKIPPED++)) || true
        continue
      fi
      IFS=$'\t' read -r id shape_valid semantic_expect record_type <<< "$envelope"
      [[ "$semantic_expect" == "-" ]] && semantic_expect=""

      schema=$(schema_for_record "$record_type")
      if [[ -z "$schema" ]]; then
        echo "SKIP: $id (unknown record type '$record_type')"
        ((SKIPPED++)) || true
        continue
      fi

      unwrapped="$WORKDIR/$id.json"
      unwrap_to "$file" "$unwrapped" "$record_type"

      # Shape check uses clean file (no _recordType injection needed since unwrap_to now embeds it)
      # But ajv rejects _recordType due to additionalProperties:false
      # So we need a clean copy for shape check and injected copy for semantic check
      clean="$WORKDIR/${id}-clean.json"
      cp "$unwrapped" "$clean"
      # Remove _recordType from clean copy for shape validation
      node -e "const fs=require('fs'); const d=JSON.parse(fs.readFileSync('$clean','utf8')); delete d._recordType; fs.writeFileSync('$clean',JSON.stringify(d,null,2));"

      actual_shape=true
      shape_ok "$schema" "$clean" || actual_shape=false

      actual_result="PASS"
      if $actual_shape; then
        actual_result=$(check_invariants "$unwrapped" 2>/dev/null || true)
      fi

      # Evaluate
      if [[ "$shape_valid" == "false" ]]; then
        if ! $actual_shape; then
          echo "EXPECTED_FAIL: $id (shape failure as expected)"
          ((EXPECTED_FAIL++)) || true
        else
          echo "UNEXPECTED: $id (expected shape failure but passed)"
          ((UNEXPECTED++)) || true
        fi
      elif [[ "$semantic_expect" == "DENIED" ]]; then
        if [[ "$actual_result" == DENIED:* ]]; then
          echo "EXPECTED_FAIL: $id (semantic denial as expected: $actual_result)"
          ((EXPECTED_FAIL++)) || true
        else
          echo "UNEXPECTED: $id (expected DENIED but got $actual_result)"
          ((UNEXPECTED++)) || true
        fi
      else
        if $actual_shape && [[ "$actual_result" == "PASS" ]]; then
          echo "PASS: $id"
          ((PASS++)) || true
        else
          echo "UNEXPECTED: $id (shape=$actual_shape, semantic=$actual_result)"
          ((UNEXPECTED++)) || true
        fi
      fi
    done
  done

  TOTAL=$((PASS + EXPECTED_FAIL + UNEXPECTED + SKIPPED))
  echo ""
  echo "=== Summary ==="
  echo "pass=$PASS expected-fail=$EXPECTED_FAIL unexpected=$UNEXPECTED skipped=$SKIPPED total=$TOTAL"

  if [[ $TOTAL -ne $EXPECTED_TOTAL ]]; then
    echo "WARNING: expected $EXPECTED_TOTAL fixtures but processed $TOTAL"
  fi

  if [[ $UNEXPECTED -gt 0 ]]; then
    exit 1
  fi
  exit 0
else
  # Single file mode
  if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <file.json> [...] | --suite" >&2
    exit 2
  fi
  for file in "$@"; do
    envelope=$(read_envelope "$file")
    if [[ "$envelope" == "none" ]]; then
      echo "ERROR: $file is not a fixture envelope" >&2
      exit 1
    fi
    IFS=$'\t' read -r id shape_valid semantic_expect record_type <<< "$envelope"
    schema=$(schema_for_record "$record_type")
    if [[ -z "$schema" ]]; then
      echo "ERROR: unknown record type '$record_type' in $file" >&2
      exit 1
    fi
    unwrapped="$WORKDIR/$id.json"
    unwrap_to "$file" "$unwrapped"
    node -e "const fs=require('fs'); const d=JSON.parse(fs.readFileSync('$unwrapped','utf8')); d._recordType='$record_type'; fs.writeFileSync('$unwrapped',JSON.stringify(d));"
    if ! shape_ok "$schema" "$unwrapped"; then
      echo "FAIL: $id (shape validation)"
      exit 1
    fi
    result=$(check_invariants "$unwrapped" 2>/dev/null || true)
    if [[ "$result" == DENIED:* ]]; then
      echo "FAIL: $id ($result)"
      exit 1
    fi
    echo "PASS: $id"
  done
fi
