# Scripts

Verification entry points. All are pure read-only checks against committed artifacts.

| Script | Purpose | External network? | Runtime |
|---|---|---|---|
| `run-all-checks.sh` | One-shot end-to-end run of everything below with an honest PASS / FAIL / UNKNOWN report | Yes (digest curl + first `npx` fetch) | bash + node |
| `verify-core-digests.sh` | SHA-256 digest match of local snapshot + remote Core raw files against `metadata/core-digests.json` | Yes (curl to raw.githubusercontent.com) | bash + jq + shasum |
| `validate-manifest.sh` | Shape validation against Core P0 schema (JSON Schema 2020-12). Accepts multiple files. | First run only (npx fetches `ajv-cli@5.0.0`) | Node.js 18+ |
| `validate-semantic.sh` | Semantic gate (adapter registry / source ownership / path normalization / grant declaration). `--suite` is self-verifying. | No | Node.js 18+ |
| `validate-lifecycle.sh` | E1.2 lifecycle dry-run contract validation (state transitions / permission delta / revocation). `--suite` is self-verifying against 16 fixtures. | No | bash + Node.js 18+ |
| `validate-registry.sh` | E1.3 registry & operator policy validation (adapter registration / source cross-ref / budget / risk / permission). `--suite` is self-verifying against 11 fixtures. | No | bash + Node.js 18+ |
| `validate-evidence.sh` | E1.4 evidence & cross-search contract validation (source registration / verification status / disclosure restriction / adapter capability / MCP compatibility). `--suite` is self-verifying against 12 fixtures. | No | bash + Node.js 18+ |

## Envelope unwrapping

Core `p0-fixtures.json` wraps every case as `{id, record, shape_valid, value, ...}`.
The committed fixtures keep that envelope verbatim so the case id and expected
outcome stay with the data. `validate-manifest.sh` and `validate-semantic.sh`
detect the envelope and validate the inner `.value`. Plain records (templates,
examples, author manifests) are passed through unchanged.

## Typical order

```bash
bash scripts/run-all-checks.sh   # recommended: runs everything, prints the report

# Or step by step:
bash scripts/verify-core-digests.sh    # 1. confirm Core artifacts haven't drifted
bash scripts/validate-manifest.sh templates/manifest-template.json templates/source-template.json templates/profile-template.json
bash scripts/validate-semantic.sh --suite   # 2. run the full fixture matrix
```

## What the report means

- **PASS** — the check ran and matched expectation.
- **FAIL** — the check ran and did not match; fix before trusting the baseline.
- **UNKNOWN** — outside this baseline's scope (signature/trust root, CLI dry-run,
  registry, MCP tool stability, premise gates E0.2/E0.3/E0.4/H1.1, CI,
  multi-language conformance). Listed explicitly so a green run is never
  mistaken for full coverage.

## Pinned versions

- `ajv-cli`: `5.0.0` (hardcoded in `validate-manifest.sh`)
- `--spec=draft2020` (JSON Schema 2020-12 — matches Core schema `$schema`)
- `--strict=false` (Core schema uses `oneOf` with shared property names across variants; strict mode flags these as warnings)

## What these scripts are NOT

- Not a runtime. No adapter, provider, or search is executed.
- Not a signature/trust check. Trust root is E0.3 scope.
- Not a substitute for Core's own validation. Core retains final authority over grants, transport, SSRF, Tor, and index generation.
- Not CI. No workflow file is defined yet.
