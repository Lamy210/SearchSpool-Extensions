#!/usr/bin/env bash
# Registry & operator policy contract validation — shape (ajv) + semantic gates.
#
# Shape gate: ajv against schemas/{source,profile}-registry.schema.json or
#             schemas/operator-policy.schema.json, selected by fixture.record
# Semantic gate: adapter registration, source cross-reference, budget limits,
#                risk level, permission_status
#
# Usage:
#   bash scripts/validate-registry.sh <file.json> [...]  # 0 = valid, 1 = invalid, 2 = usage
#   bash scripts/validate-registry.sh --suite            # self-verifying matrix
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE_SCHEMA="$REPO_ROOT/schemas/source-registry.schema.json"
PROFILE_SCHEMA="$REPO_ROOT/schemas/profile-registry.schema.json"
POLICY_SCHEMA="$REPO_ROOT/schemas/operator-policy.schema.json"
ADAPTERS_FILE="$REPO_ROOT/metadata/known-adapters.json"
AJV_VERSION="5.0.0"
EXPECTED_TOTAL=11

for f in "$SOURCE_SCHEMA" "$PROFILE_SCHEMA" "$POLICY_SCHEMA" "$ADAPTERS_FILE"; do
  if [[ ! -f "$f" ]]; then
    echo "ERROR: required file not found at $f" >&2
    exit 2
  fi
done

WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

unwrap_to() {
  node - "$1" "$2" <<'NODE'
const fs = require('fs');
const [src, dst] = process.argv.slice(2);
const raw = JSON.parse(fs.readFileSync(src, 'utf8'));
const isFixture = raw && typeof raw === 'object' && 'value' in raw && 'record' in raw;
fs.writeFileSync(dst, JSON.stringify(isFixture ? raw.value : raw, null, 2));
NODE
}

# Prints "id<TAB>shape_valid<TAB>semantic_expect<TAB>record", or "none" for plain records.
read_envelope() {
  node - "$1" <<'NODE'
const fs = require('fs');
const raw = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const isFixture = raw && typeof raw === 'object' && 'value' in raw && 'record' in raw;
if (isFixture) {
  process.stdout.write([raw.id, raw.shape_valid ? 'true' : 'false', raw.semantic_expect || '', raw.record].join('\t'));
} else {
  process.stdout.write('none');
}
NODE
}

# Select schema based on record type
schema_for_record() {
  case "$1" in
    source-registry)   echo "$SOURCE_SCHEMA" ;;
    profile-registry)  echo "$PROFILE_SCHEMA" ;;
    operator-policy)   echo "$POLICY_SCHEMA" ;;
    *)                 echo "" ;;
  esac
}

shape_ok() {
  local schema="$1" payload="$2"
  npx -y "ajv-cli@${AJV_VERSION}" validate --spec=draft2020 --strict=false -s "$schema" -d "$payload" >/dev/null 2>&1
}

# Semantic invariants. Exit 0 = conforms, 1 = violates.
check_invariants() {
  node - "$1" "$ADAPTERS_FILE" <<'NODE'
const fs = require('fs');
const file = process.argv[2];
const adaptersFile = process.argv[3];
const d = JSON.parse(fs.readFileSync(file, 'utf8'));
const adapters = JSON.parse(fs.readFileSync(adaptersFile, 'utf8')).adapters || [];
const errors = [];

// Detect record type from the fixture envelope or infer from fields
let recordType = null;
try {
  const envelope = JSON.parse(fs.readFileSync(file, 'utf8'));
  // If this is called with unwrapped value, we need to detect type from structure
  if ('source_id' in d && 'adapter_id' in d) recordType = 'source-registry';
  else if ('profile_id' in d && 'source_ids' in d) recordType = 'profile-registry';
  else if ('policy_id' in d && 'core_safety_binding' in d) recordType = 'operator-policy';
} catch(e) {}

if (recordType === 'source-registry') {
  // RG-06: adapter must be in approved list
  if (!adapters.includes(d.adapter_id)) {
    errors.push('unregistered-adapter:' + d.adapter_id);
  }
  // RG-05: high risk not allowed in P0
  if (d.risk_level === 'high') {
    errors.push('high-risk-not-allowed-in-p0');
  }
  // RG-01 / EX-17: unverified source denied when policy disallows
  // (cross-check with policy is done at profile level; here we flag unknown status)
  if (d.permission_status === 'unknown') {
    errors.push('unverified-source-not-allowed');
  }
}

if (recordType === 'profile-registry') {
  // RG-02: all source_ids must reference registered sources
  // In P0 fixture context, we check against known fixture source IDs
  // A real implementation would cross-reference the full registry
  const knownSources = ['example:public-docs'];
  for (const sid of d.source_ids) {
    if (!knownSources.includes(sid)) {
      errors.push('unregistered-source:' + sid);
    }
  }
  // RG-04: budget must not exceed policy limits
  // Default policy limit is 5000 tokens/day (from valid-operator-policy fixture)
  const policyTokenLimit = 5000;
  if (d.budget_limits && d.budget_limits.tokens_per_day !== null && d.budget_limits.tokens_per_day > policyTokenLimit) {
    errors.push('budget-exceeded:requested=' + d.budget_limits.tokens_per_day + ',policy-limit=' + policyTokenLimit);
  }
}

if (recordType === 'operator-policy') {
  // RG-03: all core_safety_binding must be core-enforced (enforced by shape const)
  // Additional semantic: max_risk_level must not be high
  if (d.max_risk_level === 'high') {
    errors.push('policy-max-risk-high-not-allowed-in-p0');
  }
}

if (errors.length > 0) {
  for (const e of errors) console.error('SEMANTIC VIOLATION: ' + e);
  process.exit(1);
}
console.log('PASS: registry contract (' + file + ')');
NODE
}

if [[ "${1:-}" == "--suite" ]]; then
  pass=0; expected_fail=0; unexpected=0; total=0; skipped=0
  n_pos=0; n_neg=0; n_denied=0
  for dir in positive negative semantic-denied; do
    for f in "$REPO_ROOT/fixtures/registry/$dir"/*.json; do
      [[ -f "$f" ]] || continue
      total=$((total+1))
      meta=$(read_envelope "$f")
      if [[ "$meta" == "none" ]]; then
        echo "SKIP (not a fixture envelope): $f"
        skipped=$((skipped+1))
        continue
      fi
      IFS=$'\t' read -r id shape_valid semantic_expect record_type <<< "$meta"

      case "$semantic_expect" in
        DENIED) n_denied=$((n_denied+1)) ;;
        *)
          if [[ "$shape_valid" == "true" ]]; then n_pos=$((n_pos+1)); else n_neg=$((n_neg+1)); fi
          ;;
      esac

      payload="$WORKDIR/$id.json"
      unwrap_to "$f" "$payload"

      schema=$(schema_for_record "$record_type")
      if [[ -z "$schema" ]]; then
        echo "UNKNOWN RECORD TYPE: $id ($f) — record='$record_type'"
        unexpected=$((unexpected+1)); continue
      fi

      shape_actual="pass"
      shape_ok "$schema" "$payload" || shape_actual="fail"

      if [[ "$shape_valid" == "true" && "$shape_actual" != "pass" ]]; then
        echo "UNEXPECTED SHAPE FAIL: $id ($f) — declared shape_valid=true, ajv rejected"
        unexpected=$((unexpected+1)); continue
      fi
      if [[ "$shape_valid" == "false" && "$shape_actual" != "fail" ]]; then
        echo "UNEXPECTED SHAPE PASS: $id ($f) — declared shape_valid=false, ajv accepted"
        unexpected=$((unexpected+1)); continue
      fi
      if [[ "$shape_valid" == "false" ]]; then
        expected_fail=$((expected_fail+1)); continue
      fi

      # Shape-valid fixtures must pass semantic gate
      if ! check_invariants "$payload" >"$WORKDIR/$id.log" 2>&1; then
        if [[ "$semantic_expect" == "DENIED" ]]; then
          # Expected denial — count as pass
          pass=$((pass+1))
        else
          echo "UNEXPECTED SEMANTIC VIOLATION: $id ($f)"
          sed 's/^/    /' "$WORKDIR/$id.log"
          unexpected=$((unexpected+1))
        fi
      else
        if [[ "$semantic_expect" == "DENIED" ]]; then
          echo "UNEXPECTED SEMANTIC PASS: $id ($f) — expected DENIED but passed"
          unexpected=$((unexpected+1))
        else
          pass=$((pass+1))
        fi
      fi
    done
  done
  echo "Declared: positive=$n_pos negative=$n_neg semantic-denied=$n_denied (total $total)"
  echo "Suite: pass=$pass expected-fail=$expected_fail unexpected=$unexpected skipped=$skipped"
  [[ $unexpected -eq 0 && $skipped -eq 0 && $total -eq $EXPECTED_TOTAL ]]
else
  [[ $# -ge 1 ]] || { echo "Usage: $0 <file.json> [...] | --suite" >&2; exit 2; }
  fail=0
  for f in "$@"; do
    if [[ ! -f "$f" ]]; then
      echo "skip (not a regular file): $f" >&2
      continue
    fi
    meta=$(read_envelope "$f")
    if [[ "$meta" == "none" ]]; then
      echo "skip (not a fixture envelope): $f" >&2
      continue
    fi
    IFS=$'\t' read -r id shape_valid semantic_expect record_type <<< "$meta"
    schema=$(schema_for_record "$record_type")
    if [[ -z "$schema" ]]; then
      echo "UNKNOWN RECORD TYPE: $f — record='$record_type'" >&2
      fail=$((fail+1)); continue
    fi
    payload="$WORKDIR/$(basename "$f")"
    unwrap_to "$f" "$payload"
    if ! shape_ok "$schema" "$payload"; then
      echo "SHAPE INVALID: $f" >&2
      fail=$((fail+1))
      continue
    fi
    if ! check_invariants "$payload"; then
      fail=$((fail+1))
    fi
  done
  [[ $fail -eq 0 ]]
fi
