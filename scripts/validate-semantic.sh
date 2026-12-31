#!/usr/bin/env bash
# Runs semantic gate checks that ajv (shape-only validation) cannot perform.
#
# Checks implemented:
#   1. adapter-registered   — source.approved_adapter_id must be in metadata/known-adapters.json
#   2. owned-source         — profile.source_ids[*] must be prefixed by one of profile.extension_ids + ":"
#   3. path-normalized      — fileIndex.files[*].path must not contain ".." segments
#   4. declared-grant       — manifest.required_grants[*].capability must appear in manifest.capabilities
#
# Usage:
#   bash scripts/validate-semantic.sh <file.json>          # exit 0 = PASS, 1 = DENIED
#   bash scripts/validate-semantic.sh --suite               # run full positive/negative/semantic-denied matrix
#
# Requires: node (18+), jq.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KNOWN_ADAPTERS="$REPO_ROOT/metadata/known-adapters.json"

run_checks() {
  local file="$1"
  node - "$file" "$KNOWN_ADAPTERS" <<'NODE'
const fs = require('fs');
const [file, adaptersFile] = process.argv.slice(2);
const data = JSON.parse(fs.readFileSync(file, 'utf8'));
const adapters = JSON.parse(fs.readFileSync(adaptersFile, 'utf8')).adapters;
const errors = [];

// Detect record kind by shape (oneOf discriminators are implicit)
const isManifest = 'capabilities' in data && 'entry_kind' in data;
const isSource   = 'source_id' in data && 'approved_adapter_id' in data;
const isProfile  = 'extension_ids' in data && 'source_ids' in data;
const isFileIdx  = 'files' in data && Array.isArray(data.files);

if (isSource) {
  if (!adapters.includes(data.approved_adapter_id)) {
    errors.push(`adapter-registered: approved_adapter_id "${data.approved_adapter_id}" is not in ${adaptersFile}`);
  }
}

if (isProfile) {
  const ownedPrefixes = data.extension_ids.map(id => id + ':');
  for (const sid of data.source_ids) {
    if (!ownedPrefixes.some(p => sid.startsWith(p))) {
      errors.push(`owned-source: source_id "${sid}" is not owned by any of extension_ids ${JSON.stringify(data.extension_ids)}`);
    }
  }
}

if (isFileIdx) {
  for (const f of data.files) {
    if (f.path.split('/').includes('..')) {
      errors.push(`path-normalized: file path "${f.path}" contains ".." segment`);
    }
  }
}

if (isManifest) {
  const caps = new Set(data.capabilities || []);
  for (const g of data.required_grants || []) {
    if (!caps.has(g.capability)) {
      errors.push(`declared-grant: required_grants capability "${g.capability}" not declared in capabilities`);
    }
  }
}

if (errors.length > 0) {
  for (const e of errors) console.error('DENIED: ' + e);
  process.exit(1);
} else {
  console.log('PASS: semantic checks (' + file + ')');
  process.exit(0);
}
NODE
}

if [[ "${1:-}" == "--suite" ]]; then
  pass=0; fail_expected=0; fail_unexpected=0; total=0
  for dir in positive semantic-denied; do
    for f in "$REPO_ROOT/fixtures/$dir"/*.json; do
      [[ -f "$f" ]] || continue
      total=$((total+1))
      if run_checks "$f" >/dev/null 2>&1; then
        if [[ "$dir" == "positive" ]]; then
          pass=$((pass+1))
        else
          echo "UNEXPECTED PASS: $f (should have been denied)"
          fail_unexpected=$((fail_unexpected+1))
        fi
      else
        if [[ "$dir" == "semantic-denied" ]]; then
          fail_expected=$((fail_expected+1))
        else
          echo "UNEXPECTED FAIL: $f"
          fail_unexpected=$((fail_unexpected+1))
        fi
      fi
    done
  done
  echo ""
  echo "Suite: $total files | positive PASS: $pass | semantic-denied DENIED: $fail_expected | unexpected: $fail_unexpected"
  [[ $fail_unexpected -eq 0 ]] || exit 1
else
  [[ $# -ge 1 ]] || { echo "Usage: $0 <file.json> | --suite" >&2; exit 2; }
  run_checks "$1"
fi
