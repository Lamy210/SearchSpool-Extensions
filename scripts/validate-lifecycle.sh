#!/usr/bin/env bash
# Lifecycle dry-run contract validation — shape (ajv) + semantic invariants.
#
# IMPORTANT: unlike E1.1's semantic gate, a lifecycle `denied` / `blocked` /
# `pending-approval` output is a VALID contract response, not a violation.
# So every shape-valid fixture must PASS the invariant checks. The fixture's
# `semantic_expect` declares which result the case is expected to produce;
# --suite verifies that the declared result matches the actual one.
#
#   shape gate    : ajv against schemas/lifecycle-dry-run.schema.json
#   semantic gate : transition legality, reason format, permission_delta rules
#   expectation   : semantic_expect (DENIED/BLOCKED/PENDING) vs actual result
#
# Usage:
#   bash scripts/validate-lifecycle.sh <file.json> [...]  # 0 = valid, 1 = invalid, 2 = usage
#   bash scripts/validate-lifecycle.sh --suite            # self-verifying matrix
#
# --suite derives expectations from each fixture's OWN shape_valid /
# semantic_expect fields, never from its directory name.
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCHEMA="$REPO_ROOT/schemas/lifecycle-dry-run.schema.json"
AJV_VERSION="5.0.0"
EXPECTED_TOTAL=16

if [[ ! -f "$SCHEMA" ]]; then
  echo "ERROR: schema not found at $SCHEMA" >&2
  exit 2
fi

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

# Prints "id<TAB>shape_valid<TAB>semantic_expect", or "none" for a plain record.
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

# Contract invariants. Exit 0 = conforms, 1 = violates the contract.
check_invariants() {
  node - "$1" <<'NODE'
const fs = require('fs');
const file = process.argv[2];
const d = JSON.parse(fs.readFileSync(file, 'utf8'));
const errors = [];

// action -> current_state -> allowed target_state on success
const SUCCESS_TRANSITIONS = {
  install:  { uninstalled: ['staged'] },
  enable:   { staged: ['enabled'], disabled: ['enabled'] },
  disable:  { enabled: ['disabled'] },
  update:   { enabled: ['enabled'] },
  rollback: { enabled: ['enabled'] },
  remove:   { staged: ['uninstalled'], enabled: ['uninstalled'], disabled: ['uninstalled'], 'update-pending': ['uninstalled'] },
  revoke:   { uninstalled: ['revoked'], staged: ['revoked'], enabled: ['revoked'], disabled: ['revoked'], revoked: ['revoked'], 'update-pending': ['revoked'] }
};
const REVOKE_REASONS = ['security', 'license-violation', 'integrity-failure', 'author-request'];

const transMap = SUCCESS_TRANSITIONS[d.action];
const legalFrom = transMap ? Object.prototype.hasOwnProperty.call(transMap, d.current_state) : false;

if (d.result === 'success') {
  if (!transMap) {
    errors.push('unknown-action: ' + d.action);
  } else if (!legalFrom) {
    errors.push('invalid-transition:' + d.action + ':' + d.current_state);
  } else if (!transMap[d.current_state].includes(d.target_state)) {
    errors.push('invalid-target:' + d.action + ':' + d.current_state + '->' + d.target_state);
  }
  if (d.action === 'revoke') {
    if (!REVOKE_REASONS.includes(d.reason)) {
      errors.push('revoke-success-reason-not-in-enum: ' + d.reason);
    }
  } else if (d.reason !== null) {
    errors.push('success-non-revoke-must-have-null-reason: ' + d.reason);
  }
}

if (d.result === 'denied') {
  if (!/^(unapproved-capability:|unapproved-source:|budget-exceeded:requested=\d+,limit=\d+$)/.test(d.reason || '')) {
    errors.push('invalid-denied-reason: ' + d.reason);
  }
  if (d.target_state !== null) {
    errors.push('denied-must-have-null-target: ' + d.target_state);
  }
  if (d.permission_delta !== null) {
    errors.push('denied-must-have-null-permission-delta');
  }
  const m = /^budget-exceeded:requested=(\d+),limit=(\d+)$/.exec(d.reason || '');
  if (m && Number(m[1]) <= Number(m[2])) {
    errors.push('budget-exceeded-but-requested<=limit: ' + d.reason);
  }
}

if (d.result === 'blocked') {
  if (d.target_state !== null) {
    errors.push('blocked-must-have-null-target: ' + d.target_state);
  }
  if (d.permission_delta !== null) {
    errors.push('blocked-must-have-null-permission-delta');
  }
  if (d.reason === 'cannot-transition-from-revoked') {
    if (d.current_state !== 'revoked') {
      errors.push('cannot-transition-from-revoked-but-state-is-' + d.current_state);
    }
    if (d.action === 'revoke') {
      errors.push('revoke-must-not-be-blocked-on-revoked');
    }
  } else if (/^invalid-transition:/.test(d.reason || '')) {
    const parts = d.reason.split(':');
    if (parts[1] !== d.action || parts.slice(2).join(':') !== d.current_state) {
      errors.push('blocked-reason-does-not-match-action-state: ' + d.reason);
    }
    if (legalFrom) {
      errors.push('blocked-as-invalid-transition-but-transition-is-legal: ' + d.reason);
    }
  } else {
    errors.push('invalid-blocked-reason: ' + d.reason);
  }
}

if (d.result === 'pending-approval') {
  if (!/^permission-expansion:\S+$/.test(d.reason || '')) {
    errors.push('invalid-pending-reason: ' + d.reason);
  }
  if (d.action !== 'update' || d.current_state !== 'enabled' || d.target_state !== 'update-pending') {
    errors.push('pending-must-be-update-enabled->update-pending: ' + d.action + ':' + d.current_state + '->' + d.target_state);
  }
  const pd = d.permission_delta;
  if (!pd || !Array.isArray(pd.added) || pd.added.length === 0) {
    errors.push('pending-must-have-nonempty-added-delta');
  } else {
    const cap = (d.reason || '').slice('permission-expansion:'.length);
    if (!pd.added.includes(cap)) {
      errors.push('pending-reason-capability-not-in-added: ' + cap);
    }
  }
}

if (errors.length > 0) {
  for (const e of errors) console.error('CONTRACT VIOLATION: ' + e);
  process.exit(1);
}
console.log('PASS: lifecycle contract (' + file + ')');
NODE
}

# Prints the fixture's actual result field.
actual_result() {
  node - "$1" <<'NODE'
const fs = require('fs');
process.stdout.write(String(JSON.parse(fs.readFileSync(process.argv[2], 'utf8')).result));
NODE
}

shape_ok() {
  npx -y "ajv-cli@${AJV_VERSION}" validate --spec=draft2020 --strict=false -s "$SCHEMA" -d "$1" >/dev/null 2>&1
}

if [[ "${1:-}" == "--suite" ]]; then
  pass=0; expected_fail=0; unexpected=0; total=0; skipped=0
  n_pos=0; n_neg=0; n_denied=0; n_blocked=0; n_pending=0
  for dir in positive negative semantic-denied semantic-blocked semantic-pending; do
    for f in "$REPO_ROOT/fixtures/lifecycle/$dir"/*.json; do
      [[ -f "$f" ]] || continue
      total=$((total+1))
      meta=$(read_envelope "$f")
      if [[ "$meta" == "none" ]]; then
        echo "SKIP (not a fixture envelope): $f"
        skipped=$((skipped+1))
        continue
      fi
      IFS=$'\t' read -r id shape_valid semantic_expect <<< "$meta"
      case "$semantic_expect" in
        DENIED)  n_denied=$((n_denied+1));  expected_result="denied" ;;
        BLOCKED) n_blocked=$((n_blocked+1)); expected_result="blocked" ;;
        PENDING) n_pending=$((n_pending+1)); expected_result="pending-approval" ;;
        *)
          expected_result="success"
          if [[ "$shape_valid" == "true" ]]; then n_pos=$((n_pos+1)); else n_neg=$((n_neg+1)); fi
          ;;
      esac

      payload="$WORKDIR/$id.json"
      unwrap_to "$f" "$payload"

      shape_actual="pass"
      shape_ok "$payload" || shape_actual="fail"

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

      # Shape-valid fixtures must all conform to the contract...
      if ! check_invariants "$payload" >"$WORKDIR/$id.log" 2>&1; then
        echo "UNEXPECTED CONTRACT VIOLATION: $id ($f)"
        sed 's/^/    /' "$WORKDIR/$id.log"
        unexpected=$((unexpected+1)); continue
      fi
      # ...and produce exactly the result their envelope declares.
      got=$(actual_result "$payload")
      if [[ "$got" != "$expected_result" ]]; then
        echo "UNEXPECTED RESULT: $id ($f) — semantic_expect=${semantic_expect:-none} implies $expected_result, got $got"
        unexpected=$((unexpected+1)); continue
      fi
      pass=$((pass+1))
    done
  done
  echo "Declared: positive=$n_pos negative=$n_neg semantic-denied=$n_denied semantic-blocked=$n_blocked semantic-pending=$n_pending (total $total)"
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
    payload="$WORKDIR/$(basename "$f")"
    unwrap_to "$f" "$payload"
    if ! shape_ok "$payload"; then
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