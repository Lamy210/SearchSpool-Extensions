# Fixtures

Mirror of Core `p0-fixtures.json` (commit `3d093428fb970bdec251f5289d8b7447f7673d1d`, digest `606af538…`), split into three directories by expected outcome.

| Directory | Count | shape_valid | semantic_expect | Expected result |
|---|---|---|---|---|
| `positive/` | 4 | true | — | ajv PASS, semantic PASS |
| `negative/` | 11 | false | — | ajv FAIL |
| `semantic-denied/` | 4 | true | `"DENIED"` | ajv PASS, semantic FAIL |

Total: **19 cases** (E1.1 manifest) + **16 cases** (E1.2 lifecycle) + **11 cases** (E1.3 registry) + **12 cases** (E1.4 evidence).

## Lifecycle fixtures (E1.2)

`fixtures/lifecycle/` contains dry-run output envelopes for the lifecycle contract.

| Directory | Count | shape_valid | Expected result |
|---|---|---|---|
| `lifecycle/positive/` | 6 | true | ajv PASS, contract invariants PASS |
| `lifecycle/negative/` | 3 | false | ajv FAIL (expected) |
| `lifecycle/semantic-denied/` | 3 | true | DENIED by permission/policy |
| `lifecycle/semantic-blocked/` | 3 | true | BLOCKED (revoked or invalid transition) |
| `lifecycle/semantic-pending/` | 1 | true | PENDING (approval required) |

Total: **16 lifecycle cases**. Validated by `scripts/validate-lifecycle.sh --suite`.

## Registry fixtures (E1.3)
`fixtures/registry/` contains source/profile/operator-policy registry entry envelopes.
| Directory | Count | shape_valid | Expected result |
|---|---|---|---|
| `registry/positive/` | 3 | true | ajv PASS, semantic PASS |
| `registry/negative/` | 3 | false | ajv FAIL (expected) |
| `registry/semantic-denied/` | 5 | true | DENIED by registry/policy rules |

Total: **11 registry cases**. Validated by `scripts/validate-registry.sh --suite`.

## Evidence fixtures (E1.4)
`fixtures/evidence/` contains evidence metadata, cross-search result, and adapter capability envelopes.
| Directory | Count | shape_valid | Expected result |
|---|---|---|---|
| `evidence/positive/` | 4 | true | ajv PASS, semantic PASS |
| `evidence/negative/` | 3 | false | ajv FAIL (expected) |
| `evidence/semantic-denied/` | 5 | true | DENIED by evidence/contract rules |

Total: **12 evidence cases**. Validated by `scripts/validate-evidence.sh --suite`.

## Source of truth

These files are **generated** by extracting `cases[*]` from Core's `p0-fixtures.json`. If Core updates its fixtures, re-run the extraction rather than hand-editing:

```bash
# from opencode-dev drafts or any environment with the Core repo checked out at 3d093428
node -e "
const fs=require('fs'), path=require('path');
const core=JSON.parse(fs.readFileSync('<path-to-core>/p0-fixtures.json','utf8'));
for (const c of core.cases) {
  const dir = c.semantic_expect==='DENIED' ? 'semantic-denied'
            : c.shape_valid                ? 'positive'
            :                                'negative';
  fs.mkdirSync(path.join('fixtures',dir),{recursive:true});
  fs.writeFileSync(path.join('fixtures',dir,c.id+'.json'), JSON.stringify(c,null,2)+'\n');
}
"
bash scripts/verify-core-digests.sh   # confirms the remote source still matches
```

## Semantic-denied cases

The 4 cases in `semantic-denied/` **pass** shape validation (ajv). They are rejected by `scripts/validate-semantic.sh` for the following reasons:

| id | Denied because |
|---|---|
| `unknown-adapter` | `approved_adapter_id: "not-registered"` is not in `metadata/known-adapters.json` |
| `unowned-source` | profile references `source_ids: ["example.other:docs"]` which is not owned by its `extension_ids` |
| `path-normalization-required` | fileIndex contains `path: "../fixture"` with a `..` segment |
| `undeclared-grant` | `required_grants` asks for `provider.search` but `capabilities` only declares `profile.select` |

## Envelope

Each file is the **complete Core case envelope** (`{id, record, shape_valid, value, ...}`),
not just the inner value. The validation scripts unwrap `.value` automatically — see
[scripts/README.md](../scripts/README.md).

## Running the full matrix

```bash
bash scripts/run-all-checks.sh    # recommended: one-shot with PASS/FAIL/UNKNOWN report

# Or per bucket (multiple file arguments are supported):
bash scripts/validate-manifest.sh fixtures/positive/*.json          # expect 4 valid
bash scripts/validate-manifest.sh fixtures/negative/*.json          # expect 11 invalid (non-zero exit)
bash scripts/validate-manifest.sh fixtures/semantic-denied/*.json   # expect 4 valid

# Semantic gate — self-verifying: the expected outcome comes from each
# fixture's own shape_valid / semantic_expect fields, never from its
# directory name. Expect unexpected=0.
bash scripts/validate-semantic.sh --suite
```
