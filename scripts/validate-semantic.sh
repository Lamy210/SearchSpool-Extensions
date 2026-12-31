#!/usr/bin/env bash
# Semantic gate — rules that shape-only (ajv) validation cannot express.
#
#   1. adapter-registered : source.approved_adapter_id must be listed in metadata/known-adapters.json
#   2. owned-source       : profile.source_ids[*] must start with one of profile.extension_ids + ":"
#   3. path-normalized    : fileIndex.files[*].path must be relative, with no "." or ".." segment
#   4. declared-grant     : manifest.required_grants[*].capability must appear in manifest.capabilities
#
# Core fixture envelopes {id, record, shape_valid, value, ...} are unwrapped automatically.
#
# Usage:
#   bash scripts/validate-semantic.sh <file.json>   # 0 = PASS, 1 = DENIED, 2 = usage
#   bash scripts/validate-semantic.sh --suite       # self-verifying matrix over fixtures/
#
# --suite derives the expected outcome from each fixture's OWN shape_valid /
# semantic_expect fields, never from its directory name.
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KNOWN_ADAPTERS="$REPO_ROOT/metadata/known-adapters.json"
SCHEMA="$REPO_ROOT/metadata/p0-draft.schema.json"
AJV_VERSION="5.0.0"
# Inventory of Core p0-fixtures.json at the pinned commit (metadata/core-digests.json).
EXPECTED_TOTAL=19

run_checks() {
  node - "$1" "$KNOWN_ADAPTERS" <<'NODE'
const fs = require('fs');
const [file, adaptersFile] = process.argv.slice(2);
const data = JSON.parse(fs.readFileSync(file, 'utf8'));
const adapters = JSON.parse(fs.readFileSync(adaptersFile, 'utf8')).adapters;
const errors = [];
const isManifest = 'capabilities' in data && 'entry_kind' in data;
const isSource   = 'source_id' in data && 'approved_adapter_id' in data;
const isProfile  = 'extension_ids' in data && 'source_ids' in data;
const isFileIdx  = 'files' in data && Array.isArray(data.files);

if (isSource && !adapters.includes(data.approved_adapter_id)) {
  errors.push(`adapter-registered: approved_adapter_id "${data.approved_adapter_id}" is not registered`);
}
if (isProfile) {
  const owned = data.extension_ids.map(id => id + ':');
  for (const sid of data.source_ids) {
    if (!owned.some(p => sid.startsWith(p))) {
      errors.push(`owned-source: source_id "${sid}" is not owned by extension_ids ${JSON.stringify(data.extension_ids)}`);
    }
  }
}
if (isFileIdx) {
  for (const f of data.files) {
    const segs = f.path.split('/');
    if (f.path.startsWith('/')) {
      errors.push(`path-normalized: file path "${f.path}" is absolute`);
    } else if (segs.includes('..') || segs.includes('.')) {
      errors.push(`path-normalized: file path "${f.path}" contains a "." or ".." segment`);
    }
  }
}
if (isManifest) {
  const caps = new Set(data.capabilities || []);
  for (const g of data.required_grants || []) {
    if (!caps.has(g.capability)) {
      errors.push(`declared-grant: required_grants capability "${g.capability}" is not declared in capabilities`);
    }
  }
}
if (errors.length > 0) {
  for (const e of errors) console.error('DENIED: ' + e);
  process.exit(1);
}
console.log('PASS: semantic checks (' + file + ')');
NODE
}

unwrap_to() {
  node - "$1" "$2" <<'NODE'
const fs = require('fs');
const [src, dst] = process.argv.slice(2);
const raw = JSON.parse(fs.readFileSync(src, 'utf8'));
const isFixture = raw && typeof raw === 'object' && 'value' in raw && 'record' in raw;
fs.writeFileSync(dst, JSON.stringify(isFixture ? raw.value : raw, null, 2));
NODE
}

# Prints "id<TAB>shape_valid<TAB>semantic_expect", or "none" for a plain record.
# With `node - <file>`, process.argv is [node, '-', file] — the file is argv[2].
read_envelope() {
  node - "$1" <<'NODE'
const fs = require('fs');
const raw = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const isFixture = raw && typeof raw === 'object' && 'value' in raw && 'record' in raw;
if (isFixture) {
  process.stdout.write([raw.id, raw.shape_valid ? 'true' : 'false', raw.semantic_expect || ''].join('\t'));
} else {
  process.stdout.write('none');
}
NODE
}

if [[ "${1:-}" == "--suite" ]]; then
  WORKDIR="$(mktemp -d)"
  trap 'rm -rf "$WORKDIR"' EXIT
  pass=0; expected_fail=0; unexpected=0; total=0; skipped=0
  n_pos=0; n_neg=0; n_sem=0
  for dir in positive negative semantic-denied; do
    for f in "$REPO_ROOT/fixtures/$dir"/*.json; do
      [[ -f "$f" ]] || continue
      total=$((total+1))
      meta=$(read_envelope "$f")
      if [[ "$meta" == "none" ]]; then
        echo "SKIP (not a fixture envelope): $f"
        skipped=$((skipped+1))
        continue
      fi
      IFS=$'\t' read -r id shape_valid semantic_expect <<< "$meta"
      if [[ "$semantic_expect" == "DENIED" ]]; then
        n_sem=$((n_sem+1))
      elif [[ "$shape_valid" == "true" ]]; then
        n_pos=$((n_pos+1))
      else
        n_neg=$((n_neg+1))
      fi

      payload="$WORKDIR/$id.json"
      unwrap_to "$f" "$payload"

      shape_actual="pass"
      if ! npx -y "ajv-cli@${AJV_VERSION}" validate --spec=draft2020 --strict=false -s "$SCHEMA" -d "$payload" >/dev/null 2>&1; then
        shape_actual="fail"
      fi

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

      if run_checks "$payload" >/dev/null 2>&1; then
        if [[ "$semantic_expect" == "DENIED" ]]; then
          echo "UNEXPECTED SEMANTIC PASS: $id ($f) — declared semantic_expect=DENIED"
          unexpected=$((unexpected+1))
        else
          pass=$((pass+1))
        fi
      else
        if [[ "$semantic_expect" == "DENIED" ]]; then
          expected_fail=$((expected_fail+1))
        else
          echo "UNEXPECTED SEMANTIC FAIL: $id ($f)"
          unexpected=$((unexpected+1))
        fi
      fi
    done
  done
  echo "Declared: positive=$n_pos negative=$n_neg semantic-denied=$n_sem (total $total)"
  echo "Suite: pass=$pass expected-fail=$expected_fail unexpected=$unexpected skipped=$skipped"
  [[ $unexpected -eq 0 && $skipped -eq 0 && $total -eq $EXPECTED_TOTAL ]]
else
  [[ $# -ge 1 ]] || { echo "Usage: $0 <file.json> | --suite" >&2; exit 2; }
  WORKDIR="$(mktemp -d)"
  trap 'rm -rf "$WORKDIR"' EXIT
  payload="$WORKDIR/payload.json"
  unwrap_to "$1" "$payload"
  run_checks "$payload"
fi