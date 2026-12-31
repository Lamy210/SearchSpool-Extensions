#!/usr/bin/env bash
# Verifies that the local Core schema snapshot and the remote Core raw files
# both match the SHA-256 digests declared in metadata/core-digests.json.
#
# Usage: bash scripts/verify-core-digests.sh
# Requires: curl, shasum (coreutils), jq
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIGESTS_FILE="$REPO_ROOT/metadata/core-digests.json"

if [[ ! -f "$DIGESTS_FILE" ]]; then
  echo "ERROR: $DIGESTS_FILE not found" >&2
  exit 1
fi

CORE_COMMIT=$(jq -r '.core_commit' "$DIGESTS_FILE")
EXPECTED_SCHEMA=$(jq -r '.digests["p0-draft.schema.json"]' "$DIGESTS_FILE")
EXPECTED_FIXTURE=$(jq -r '.digests["p0-fixtures.json"]' "$DIGESTS_FILE")
SCHEMA_URL=$(jq -r '.source_urls.schema' "$DIGESTS_FILE")
FIXTURE_URL=$(jq -r '.source_urls.fixtures' "$DIGESTS_FILE")
LOCAL_SCHEMA="$REPO_ROOT/metadata/p0-draft.schema.json"

echo "Core commit: $CORE_COMMIT"
echo "Verification date: $(date -u +%Y-%m-%d)"
echo ""

# 1. Local snapshot check
if [[ -f "$LOCAL_SCHEMA" ]]; then
  ACTUAL_LOCAL=$(shasum -a 256 "$LOCAL_SCHEMA" | awk '{print $1}')
  if [[ "$ACTUAL_LOCAL" != "$EXPECTED_SCHEMA" ]]; then
    echo "FAIL: local schema snapshot digest mismatch"
    echo "  expected: $EXPECTED_SCHEMA"
    echo "  actual:   $ACTUAL_LOCAL"
    exit 1
  fi
  echo "OK: local schema snapshot matches declared digest"
else
  echo "WARN: local schema snapshot not present at $LOCAL_SCHEMA (skipping local check)"
fi

# 2. Remote raw file check
ACTUAL_REMOTE_SCHEMA=$(curl -sfL "$SCHEMA_URL" | shasum -a 256 | awk '{print $1}')
if [[ "$ACTUAL_REMOTE_SCHEMA" != "$EXPECTED_SCHEMA" ]]; then
  echo "FAIL: remote schema digest mismatch"
  echo "  URL:      $SCHEMA_URL"
  echo "  expected: $EXPECTED_SCHEMA"
  echo "  actual:   $ACTUAL_REMOTE_SCHEMA"
  exit 1
fi
echo "OK: remote schema matches declared digest"

ACTUAL_REMOTE_FIXTURE=$(curl -sfL "$FIXTURE_URL" | shasum -a 256 | awk '{print $1}')
if [[ "$ACTUAL_REMOTE_FIXTURE" != "$EXPECTED_FIXTURE" ]]; then
  echo "FAIL: remote fixture digest mismatch"
  echo "  URL:      $FIXTURE_URL"
  echo "  expected: $EXPECTED_FIXTURE"
  echo "  actual:   $ACTUAL_REMOTE_FIXTURE"
  exit 1
fi
echo "OK: remote fixtures match declared digest"

echo ""
echo "All Core digest checks passed."
