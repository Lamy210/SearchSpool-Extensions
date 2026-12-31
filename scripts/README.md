# Scripts

Three verification entry points. All are pure read-only checks against committed artifacts.

| Script | Purpose | External network? | Runtime |
|---|---|---|---|
| `verify-core-digests.sh` | SHA-256 digest match of local snapshot + remote Core raw files against `metadata/core-digests.json` | Yes (curl to raw.githubusercontent.com) | bash + jq + shasum |
| `validate-manifest.sh` | Shape validation against Core P0 schema (JSON Schema 2020-12) | First run only (npx fetches `ajv-cli@5.0.0`) | Node.js 18+ |
| `validate-semantic.sh` | Semantic gate (adapter registry / source ownership / path normalization / grant declaration) | No | Node.js 18+ |

## Typical order

```bash
bash scripts/verify-core-digests.sh           # 1. confirm Core artifacts haven't drifted
bash scripts/validate-manifest.sh templates/*.json examples/minimal-extension/**/*.json
bash scripts/validate-semantic.sh --suite     # 2. run the full fixture matrix
```

## Pinned versions

- `ajv-cli`: `5.0.0` (hardcoded in `validate-manifest.sh`)
- `--spec=draft2020` (JSON Schema 2020-12 — matches Core schema `$schema`)
- `--strict=false` (Core schema uses `oneOf` with shared property names across variants; strict mode flags these as warnings)

## What these scripts are NOT

- Not a runtime. No adapter, provider, or search is executed.
- Not a signature/trust check. Trust root is E0.3 scope.
- Not a substitute for Core's own validation. Core retains final authority over grants, transport, SSRF, Tor, and index generation.
