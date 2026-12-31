# Templates

Author-facing starter JSON for the three P0 record kinds. Each file is a **direct instance** of one variant of the Core `p0-draft.schema.json` `oneOf` (no wrapper object).

| File | Schema variant | When to use |
|---|---|---|
| `manifest-template.json` | manifest | One per extension package. Declares id/version/capabilities/grants. |
| `source-template.json` | source | One per data source your extension exposes. |
| `profile-template.json` | profile | One per search profile. `extension_ids` is pinned to `maxItems: 1` in P0. |

## Conventions baked into the templates

- `schema_version` and `contract_version` are both const `"0.1.0"`.
- `core_range` uses strict pin `"=…"` (pattern `^=\S+$`). For fixtures we use `"=0.0.0-fixture"`; real extensions pin to the Core version they were validated against.
- `entry_kind` is const `"declarative"` in P0. Worker entries are rejected (P1+).
- `permission_status` is const `"unknown"`. Self-authorization (e.g. `"approved"`) is rejected by the semantic gate (EX-22).
- `dependencies` is `maxItems: 0` in P0. Any declared dependency fails shape validation.
- `capabilities` is a closed 4-value enum. Unknown values (e.g. `"shell.exec"`) are rejected.

## Validation

```bash
bash scripts/validate-manifest.sh templates/manifest-template.json
bash scripts/validate-manifest.sh templates/source-template.json
bash scripts/validate-manifest.sh templates/profile-template.json
```

All three must print `<file> valid`.
