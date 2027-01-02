#!/usr/bin/env bash
# End-to-end verification entry point. Runs every check that the current
# baseline can express, prints an honest PASS/FAIL/UNKNOWN report, and
# exits non-zero if any check failed.
#
# Usage: bash scripts/run-all-checks.sh
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

pass=0; fail=0; unknown=0
record() {
  local status="$1" label="$2" detail="${3:-}"
  case "$status" in
    PASS)    echo "✅ PASS    $label${detail:+ — $detail}"; pass=$((pass+1)) ;;
    FAIL)    echo "❌ FAIL    $label${detail:+ — $detail}"; fail=$((fail+1)) ;;
    UNKNOWN) echo "⚠️  UNKNOWN $label${detail:+ — $detail}"; unknown=$((unknown+1)) ;;
    *)       echo "?? $status $label" ;;
  esac
}

echo "=== 1. Core digest drift check ==="
if bash scripts/verify-core-digests.sh >/tmp/digest.out 2>&1; then
  record PASS "Core digests (local + remote)" "$(grep 'Verification date' /tmp/digest.out | sed 's/Verification date: //')"
else
  record FAIL "Core digests" "$(tail -1 /tmp/digest.out)"
fi

echo ""
echo "=== 2. Shape validation (templates / examples / fixtures) ==="
run_shape() {
  local label="$1"; shift
  local out
  if out=$(bash scripts/validate-manifest.sh "$@" 2>&1); then
    record PASS "$label" "$(echo "$out" | tail -1)"
  else
    record FAIL "$label" "$(echo "$out" | tail -1)"
  fi
}

run_shape "templates (3)"           templates/manifest-template.json templates/source-template.json templates/profile-template.json
run_shape "examples/minimal (3)"    examples/minimal-extension/manifest.json examples/minimal-extension/sources/example-source.json examples/minimal-extension/profiles/example-profile.json
run_shape "positive fixtures (4)"   fixtures/positive/positive-manifest.json fixtures/positive/positive-source.json fixtures/positive/positive-profile.json fixtures/positive/positive-fileIndex.json

if bash scripts/validate-manifest.sh fixtures/negative/*.json >/tmp/neg.out 2>&1; then
  record FAIL "negative fixtures (11)" "expected shape rejection but ajv accepted all"
else
  invalid_count=$(grep -c '^invalid:' /tmp/neg.out || true)
  if [[ "$invalid_count" -eq 11 ]]; then
    record PASS "negative fixtures (11)" "all 11 rejected as expected (shape gate working)"
  else
    record FAIL "negative fixtures (11)" "only $invalid_count / 11 rejected"
  fi
fi

run_shape "semantic-denied fixtures (4, shape-only)" \
  fixtures/semantic-denied/unknown-adapter.json \
  fixtures/semantic-denied/unowned-source.json \
  fixtures/semantic-denied/path-normalization-required.json \
  fixtures/semantic-denied/undeclared-grant.json

echo ""
echo "=== 3. Semantic gate suite (self-verifying via fixture envelope) ==="
if bash scripts/validate-semantic.sh --suite > /tmp/suite.out 2>&1; then
  record PASS "semantic suite" "$(tail -1 /tmp/suite.out)"
else
  record FAIL "semantic suite" "$(tail -1 /tmp/suite.out)"
  echo "---- suite output ----"
  cat /tmp/suite.out | sed 's/^/    /'
  echo "-----------------------"
fi

echo ""
echo "=== 3.5 Lifecycle dry-run suite (E1.2) ==="
if bash scripts/validate-lifecycle.sh --suite > /tmp/lifecycle.out 2>&1; then
  record PASS "lifecycle suite" "$(tail -1 /tmp/lifecycle.out)"
else
  record FAIL "lifecycle suite" "$(tail -1 /tmp/lifecycle.out)"
  echo "---- lifecycle output ----"
  cat /tmp/lifecycle.out | sed 's/^/    /'
  echo "--------------------------"
fi

echo ""
echo "=== 3.6 Registry & operator policy suite (E1.3) ==="
if bash scripts/validate-registry.sh --suite > /tmp/registry.out 2>&1; then
  record PASS "registry suite" "$(tail -1 /tmp/registry.out)"
else
  record FAIL "registry suite" "$(tail -1 /tmp/registry.out)"
  echo "---- registry output ----"
  cat /tmp/registry.out | sed 's/^/    /'
  echo "--------------------------"
fi

echo ""
echo "=== 3.7 Evidence & cross-search suite (E1.4) ==="
if bash scripts/validate-evidence.sh --suite > /tmp/evidence.out 2>&1; then
  record PASS "evidence suite" "$(tail -1 /tmp/evidence.out)"
else
  record FAIL "evidence suite" "$(tail -1 /tmp/evidence.out)"
  echo "---- evidence output ----"
  cat /tmp/evidence.out | sed 's/^/    /'
  echo "--------------------------"
fi

echo ""
echo "=== 3.8 Golden set & quality evaluation suite (E1.5) ==="
if bash scripts/validate-golden-set.sh --suite > /tmp/golden.out 2>&1; then
  record PASS "golden set suite" "$(tail -1 /tmp/golden.out)"
else
  record FAIL "golden set suite" "$(tail -1 /tmp/golden.out)"
  echo "---- golden set output ----"
  cat /tmp/golden.out | sed 's/^/    /'
  echo "---------------------------"
fi

echo ""
echo "=== 4. OpenSpec document structure ==="
if command -v openspec >/dev/null 2>&1; then
  if openspec validate --strict extension-framework >/tmp/openspec.out 2>&1; then
    record PASS "openspec validate --strict extension-framework" "$(grep -E 'valid|invalid' /tmp/openspec.out | head -1)"
  else
    record FAIL "openspec validate --strict extension-framework" "$(tail -1 /tmp/openspec.out)"
  fi
else
  record UNKNOWN "openspec CLI" "not installed"
fi

echo ""
echo "=== 5. Items NOT verified by this baseline (honest UNKNOWNs) ==="
record UNKNOWN "Signature / trust root"          "E0.3 scope — no runtime or signing implemented"
record UNKNOWN "Lifecycle runtime / CLI"           "E1.2 defines contract only; no runtime or CLI implemented"
record UNKNOWN "Registry runtime / API"              "E1.3 defines declarative contracts only; no runtime registry server"
record UNKNOWN "Evidence / cross-search runtime"     "E1.4 defines declarative contracts only; no runtime search or evidence collection"
record UNKNOWN "Golden set runtime evaluation"       "E1.5 defines declarative contracts only; no runtime scoring or ranking"
record UNKNOWN "Catalog / marketplace (E3.2)"        "E3.2 scope — separate review required"
record UNKNOWN "MCP tool definition stability"   "EX-15 — no tools defined yet"
record UNKNOWN "Premise gates E0.2/E0.3/E0.4/H1.1" "all open as of $(date -u +%Y-%m-%d); baseline only references pinned Core artifacts"
record UNKNOWN "CI integration"                  "no workflow defined yet"
record UNKNOWN "Conformance across 5 languages"  "Change 1 scope"

echo ""
echo "============================================="
echo "Total: PASS=$pass  FAIL=$fail  UNKNOWN=$unknown"
echo "============================================="
[[ $fail -eq 0 ]]
