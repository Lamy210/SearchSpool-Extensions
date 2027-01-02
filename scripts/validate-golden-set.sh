#!/usr/bin/env bash
set -euo pipefail

# E1.5 Golden Set & Quality Evaluation validation script
# Validates fixtures/golden-set/ against schemas and semantic contracts.
# Usage: ./scripts/validate-golden-set.sh [--suite]

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
AJV_VERSION="5.0.0"
EXPECTED_TOTAL=11
FIXTURES_DIR="$REPO_ROOT/fixtures/golden-set"
SCHEMAS_DIR="$REPO_ROOT/schemas"
WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

SUITE_MODE=false
if [[ "${1:-}" == "--suite" ]]; then
  SUITE_MODE=true
fi

# --- Helpers ---

unwrap_to() {
  local src="$1" dst="$2" record_type="${3:-}"
  node -e '
    const fs = require("fs");
    const data = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    const out = data.value !== undefined ? data.value : data;
    if (process.argv[3]) out._recordType = process.argv[3];
    fs.writeFileSync(process.argv[2], JSON.stringify(out, null, 2));
  ' "$src" "$dst" "$record_type"
}

read_envelope() {
  local file="$1"
  node -e '
    const fs = require("fs");
    const d = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    const id = d.id || "";
    const shape = d.shape_valid === true ? "true" : "false";
    const sem = d.semantic_expect || "-";
    const rec = d.record || "";
    process.stdout.write(id + "\t" + shape + "\t" + sem + "\t" + rec + "\n");
  ' "$file"
}

schema_for_record() {
  local record="$1"
  case "$record" in
    quality-evaluation)   echo "$SCHEMAS_DIR/quality-evaluation.schema.json" ;;
    approval-request)     echo "$SCHEMAS_DIR/approval-request.schema.json" ;;
    conformance-evaluation) echo "$SCHEMAS_DIR/conformance-evaluation.schema.json" ;;
    golden-set-manifest)  echo "$SCHEMAS_DIR/golden-set-manifest.schema.json" ;;
    *) echo "" ;;
  esac
}

shape_ok() {
  local schema="$1" data="$2"
  npx -y "ajv-cli@${AJV_VERSION}" validate \
    --spec=draft2020 --strict=false \
    -s "$schema" -d "$data" >/dev/null 2>&1
}

check_invariants() {
  local file="$1"
  node -e '
const fs = require("fs");
const data = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const errors = [];
const rt = data._recordType;

if (rt === "quality-evaluation") {
  // GS-SEM-1: overall_result=fail requires non-empty blocking_reasons
  if (data.overall_result === "fail") {
    if (!Array.isArray(data.blocking_reasons) || data.blocking_reasons.length === 0) {
      errors.push("missing-blocking-reasons:overall_result=fail requires non-empty blocking_reasons");
    }
  }
}

if (rt === "approval-request") {
  // GS-SEM-2: pending-approval must not have applied=true (EX-09)
  if (data.status === "pending-approval" && data.applied === true) {
    errors.push("unapproved-rank-change-applied:status=pending-approval with applied=true violates EX-09");
  }
}

if (rt === "conformance-evaluation") {
  // GS-SEM-3: release_eligible=true requires all fixture_results to pass
  if (data.release_eligible === true && data.fixture_results) {
    const fr = data.fixture_results;
    if (fr.positive_pass < fr.positive_total) {
      errors.push("failed-fixture-release-eligible:positive_pass < positive_total but release_eligible=true");
    }
    if (fr.negative_rejected < fr.negative_total) {
      errors.push("failed-fixture-release-eligible:negative_rejected < negative_total but release_eligible=true");
    }
    if (fr.semantic_denied_correct < fr.semantic_denied_total) {
      errors.push("failed-fixture-release-eligible:semantic_denied_correct < semantic_denied_total but release_eligible=true");
    }
  }
  // GS-SEM-4: license.compatible=false must block release
  if (data.release_eligible === true && data.license && data.license.compatible === false) {
    errors.push("incompatible-license:license.compatible=false but release_eligible=true");
  }
  // GS-SEM-5: core_contract_version must match pinned version 0.1.0
  if (data.core_contract_version !== "0.1.0") {
    errors.push("stale-core-contract:core_contract_version=" + data.core_contract_version + " does not match pinned 0.1.0");
  }
}

process.stdout.write(errors.join("\n"));
' "$file"
}

# --- Main ---

pass=0
expected_fail=0
unexpected=0
skipped=0
total=0

while IFS=$'\t' read -r id shape_valid semantic_expect record; do
  total=$((total + 1))
  src_file=""
  # Find the fixture file by id
  found=$(find "$FIXTURES_DIR" -name "*.json" -exec grep -l "\"id\": *\"${id}\"" {} \; 2>/dev/null | head -1)
  if [[ -z "$found" ]]; then
    echo "SKIP $id (file not found)"
    skipped=$((skipped + 1))
    continue
  fi
  src_file="$found"

  # Unwrap envelope: clean copy for shape, injected copy for semantic
  unwrap_to "$src_file" "$WORKDIR/${id}-clean.json"
  unwrap_to "$src_file" "$WORKDIR/${id}-injected.json" "$record"

  schema=$(schema_for_record "$record")
  if [[ -z "$schema" ]]; then
    echo "SKIP $id (unknown record type: $record)"
    skipped=$((skipped + 1))
    continue
  fi

  # Shape check on clean copy (no _recordType)
  if shape_ok "$schema" "$WORKDIR/${id}-clean.json"; then
    shape_result="pass"
  else
    shape_result="fail"
  fi

  # Semantic check on injected copy
  semantic_errors=$(check_invariants "$WORKDIR/${id}-injected.json")
  if [[ -z "$semantic_errors" ]]; then
    semantic_result="pass"
  else
    semantic_result="denied"
  fi

  # Determine expected outcome
  if $SUITE_MODE; then
    if [[ "$shape_valid" == "false" ]]; then
      expect_shape="fail"
      expect_semantic="skip"
    elif [[ "$semantic_expect" == "DENIED" ]]; then
      expect_shape="pass"
      expect_semantic="denied"
    else
      expect_shape="pass"
      expect_semantic="pass"
    fi
  else
    expect_shape="pass"
    expect_semantic="pass"
  fi

  # Evaluate result
  matched=true
  if [[ "$shape_result" != "$expect_shape" ]]; then
    matched=false
  fi
  if [[ "$expect_semantic" != "skip" && "$semantic_result" != "$expect_semantic" ]]; then
    matched=false
  fi

  if $SUITE_MODE; then
    if [[ "$expect_shape" == "fail" ]]; then
      if [[ "$shape_result" == "fail" ]]; then
        expected_fail=$((expected_fail + 1))
        echo "EXPECTED-FAIL $id (shape)"
      else
        unexpected=$((unexpected + 1))
        echo "UNEXPECTED $id: expected shape fail but got pass"
      fi
    elif [[ "$expect_semantic" == "denied" ]]; then
      if [[ "$semantic_result" == "denied" ]]; then
        pass=$((pass + 1))
        echo "PASS $id (semantic-denied confirmed)"
      else
        unexpected=$((unexpected + 1))
        echo "UNEXPECTED $id: expected semantic denied but got $semantic_result"
      fi
    else
      if $matched; then
        pass=$((pass + 1))
        echo "PASS $id"
      else
        unexpected=$((unexpected + 1))
        echo "UNEXPECTED $id: shape=$shape_result semantic=$semantic_result (expected shape=$expect_shape semantic=$expect_semantic)"
        if [[ -n "$semantic_errors" ]]; then
          echo "  errors: $semantic_errors"
        fi
      fi
    fi
  else
    if $matched; then
      pass=$((pass + 1))
      echo "PASS $id"
    else
      unexpected=$((unexpected + 1))
      echo "FAIL $id: shape=$shape_result semantic=$semantic_result"
      if [[ -n "$semantic_errors" ]]; then
        echo "  errors: $semantic_errors"
      fi
    fi
  fi
done < <(
  find "$FIXTURES_DIR" -name "*.json" -print0 | sort -z | while IFS= read -r -d '' f; do
    read_envelope "$f"
  done
)

echo ""
echo "=== Golden Set Validation Summary ==="
echo "total=$total pass=$pass expected-fail=$expected_fail unexpected=$unexpected skipped=$skipped"

if [[ $total -ne $EXPECTED_TOTAL ]]; then
  echo "WARNING: expected $EXPECTED_TOTAL fixtures but found $total"
fi

if [[ $unexpected -gt 0 ]]; then
  exit 1
fi
