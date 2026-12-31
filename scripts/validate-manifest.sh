#!/usr/bin/env bash
# Validates one or more JSON files against the Core P0 schema (JSON Schema 2020-12).
# Wraps ajv-cli with the correct --spec and --strict flags pinned for this project.
#
# Usage: bash scripts/validate-manifest.sh <path-or-glob> [<path-or-glob> ...]
# Examples:
#   bash scripts/validate-manifest.sh templates/manifest-template.json
#   bash scripts/validate-manifest.sh "fixtures/positive/*.json"
#   bash scripts/validate-manifest.sh examples/minimal-extension/manifest.json
#
# Requires: npx (Node.js 18+), network access on first run to fetch ajv-cli.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCHEMA="$REPO_ROOT/metadata/p0-draft.schema.json"
AJV_VERSION="5.0.0"

if [[ ! -f "$SCHEMA" ]]; then
  echo "ERROR: schema not found at $SCHEMA" >&2
  echo "Run 'bash scripts/verify-core-digests.sh' first to fetch it." >&2
  exit 1
fi

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 <path-or-glob> [...]" >&2
  exit 2
fi

# Pass all arguments through to ajv. Quote globs in the caller if needed.
exec npx -y "ajv-cli@${AJV_VERSION}" validate \
  --spec=draft2020 \
  --strict=false \
  -s "$SCHEMA" \
  -d "$@"
