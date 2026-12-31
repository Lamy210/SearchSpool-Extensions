# Examples

Runnable reference packages showing how the templates compose into a complete P0 extension bundle.

## `minimal-extension/`

The smallest possible installable-shape extension (synthetic, **not actually installable** — no signature, no trust, no runtime):

```
minimal-extension/
├── manifest.json                 # declares source.declare + profile.select + provider.search
├── sources/
│   └── example-source.json       # one source, category=docs, permission_status=unknown
└── profiles/
    └── example-profile.json      # one profile referencing the manifest's source
```

### Cross-file consistency rules (semantic gate)

| Rule | How this example satisfies it |
|---|---|
| profile.extension_ids contains the manifest id | `"example.minimal"` |
| profile.source_ids are owned by one of extension_ids | `"example.minimal:docs"` starts with `"example.minimal:"` |
| manifest.required_grants[*].capability is declared | `"provider.search"` is in `capabilities` |
| source.approved_adapter_id is registered | `"fixture-local-docs"` is in `metadata/known-adapters.json` |

### Validate end-to-end

```bash
bash scripts/validate-manifest.sh "examples/minimal-extension/**/*.json"
bash scripts/validate-semantic.sh examples/minimal-extension/manifest.json
bash scripts/validate-semantic.sh examples/minimal-extension/sources/example-source.json
bash scripts/validate-semantic.sh examples/minimal-extension/profiles/example-profile.json
```
