# Fixtures

Mirror of Core `p0-fixtures.json` (commit `3d093428fb970bdec251f5289d8b7447f7673d1d`, digest `606af538…`), split into three directories by expected outcome.

| Directory | Count | shape_valid | semantic_expect | Expected result |
|---|---|---|---|---|
| `positive/` | 4 | true | — | ajv PASS, semantic PASS |
| `negative/` | 11 | false | — | ajv FAIL |
| `semantic-denied/` | 4 | true | `"DENIED"` | ajv PASS, semantic FAIL |

Total: **19 cases**.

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
