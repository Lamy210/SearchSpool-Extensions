# Metadata

Pinned reference artifacts from SearchSpool Core commit `3d093428fb970bdec251f5289d8b7447f7673d1d`. These files are committed so that verification works offline and so that any upstream drift is detected mechanically.

| File | Role |
|---|---|
| `core-digests.json` | Declares the Core commit, the two SHA-256 digests (schema + fixtures), the raw.githubusercontent.com source URLs, and the local snapshot path. Single source of truth for `scripts/verify-core-digests.sh`. |
| `p0-draft.schema.json` | **Snapshot** of the Core P0 author data contract (JSON Schema 2020-12, structural-only). Used by `scripts/validate-manifest.sh`. |
| `known-adapters.json` | Local stand-in for the Core approved-adapter registry. Used by `scripts/validate-semantic.sh` (adapter-registered check). Will be replaced by live Core registry integration in E1.3. |

## Update policy

These files are **not** updated automatically. When Core advances the extension-host-contract:

1. A new Core commit is pinned in `core-digests.json`.
2. The snapshot `p0-draft.schema.json` is replaced from the new commit.
3. The two digests are recomputed (`shasum -a 256`) and recorded.
4. `scripts/verify-core-digests.sh` is re-run to confirm the declaration.

Until then, the existing pin stands and any drift causes the verify script to fail loudly.
