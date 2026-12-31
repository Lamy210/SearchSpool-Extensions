#!/usr/bin/env bash
# Shape validation against the Core P0 schema (JSON Schema 2020-12).
#
# Core `p0-fixtures.json` wraps each case as {id, record, shape_valid, value, ...}.
# Those envelopes are committed verbatim under fixtures/ to preserve provenance,
# so this script unwraps them and validates `.value`. Plain records (templates,
# examples, author manifests) are passed through unchanged.
#
# Usage:
#   bash scripts/validate-manifest.sh <file> [<file> ...]
#   bash scripts/validate-manifest.sh fixtures/positive/*.json
#
# Exit: 0 = all shape-valid / 1 = at least one invalid / 2 = usage error
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCHEMA="$REPO_ROOT/metadata/p0-draft.schema.json"
AJV_VERSION="5.0.0"

if [[ ! -f "$SCHEMA" ]]; then
  echo "ERROR: schema not found at $SCHEMA" >&2
  exit 2
fi
if [[ $# -eq 0 ]]; then
  echo "Usage: $0 <file> [...]" >&2
  exit 2
fi

WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

unwrap() {
  node - "$1" "$2" <<'NODE'
const fs = require('fs');
const [src, dst] = process.argv.slice(2);
const raw = JSON.parse(fs.readFileSync(src, 'utf8'));
const isFixture = raw && typeof raw === 'object' && 'value' in raw && 'record' in raw;
fs.writeFileSync(dst, JSON.stringify(isFixture ? raw.value : raw, null, 2));
NODE
}

pass=0
fail=0
for f in "$@"; do
  if [[ ! -f "$f" ]]; then
    echo "skip (not a regular file): $f" >&2
    continue
  fi
  # Keep the original basename so ajv error output names the real case.
  payload="$WORKDIR/$(basename "$f")"
  unwrap "$f" "$payload"
  if out=$(npx -y "ajv-cli@${AJV_VERSION}" validate --spec=draft2020 --strict=false -s "$SCHEMA" -d "$payload" 2>&1); then
    echo "valid:   $f"
    pass=$((pass+1))
  else
    echo "invalid: $f"
    fail=$((fail+1))
    # awk reads the whole input: `head` would SIGPIPE under `set -o pipefail`.
    printf '%s\n' "$out" | awk 'NR<=14 {print "    " $0}'
  fi
done
echo "Summary: $pass valid / $fail invalid (of $((pass+fail)) files)"
[[ $fail -eq 0 ]]