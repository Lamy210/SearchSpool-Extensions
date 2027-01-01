# Contracts — proposals only

Core [interface-contract.md](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/interface-contract.md) がManifest / FileIndex / InstalledLock / Source / Profile / Grant / QueryContext / Candidate / Evidence / Analysis / Resultおよびcapability/IPCの正本。こちらは仕様承認後にCore契約版・schema digestを固定して配布・検証する。JSON Schema Draft 2020-12を候補とする。Core側にP0 author dataの構造検証用draft schemaとsynthetic fixturesが追加された。これはインストール可能bundleやRuntime SDKではない。ここではコピーせずCoreの固定版を参照する。未知の必須能力、remote reference、署名/identity/範囲不一致は拒否。Coreバージョン・draft contract・package versionを独立管理する。説明用のフィールド例は[作者ガイド](../docs/authoring.md)。


- [Core P0 schema](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/contracts/p0-draft.schema.json)
- [Core P0 fixtures](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/contracts/p0-fixtures.json)
- [Core Gate説明](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/contracts/README.md)
- [第三者workflow](../docs/third-party-workflow.md)のCore commit/digestがdraftレビューの基準。構造検証とsemantic/trust/operator判定は独立。19件のshape試験のみ合格、semantic/runtimeは未検証。

## Local contracts (E1.2+)

以下の schema は本リポジトリ独自の契約であり、Core の pinned snapshot (`metadata/`) とは分離して管理する。Core digest 検証の対象には含めない。

| File | Purpose | Schema version |
|---|---|---|
| `lifecycle-dry-run.schema.json` | E1.2 lifecycle dry-run 出力フォーマット（7 action, 6 state, 4 result） | JSON Schema 2020-12 |
| `revocation-metadata.schema.json` | E1.2 撤回 metadata 契約（package_id, version, revoked_at, reason, detail, digest） | JSON Schema 2020-12 |
| `source-registry.schema.json` | E1.3 source registry entry 契約（permission_status, provenance, safety_declaration） | JSON Schema 2020-12 |
| `profile-registry.schema.json` | E1.3 profile registry entry 契約（source_ids, capabilities, budget_limits） | JSON Schema 2020-12 |
| `operator-policy.schema.json` | E1.3 operator policy 契約（core_safety_binding, opt-in-only） | JSON Schema 2020-12 |
| `evidence-metadata.schema.json` | E1.4 evidence metadata 契約（origin, verification, completeness, retention） | JSON Schema 2020-12 |
| `cross-search-result.schema.json` | E1.4 cross-search result envelope 契約（results, metadata, mcp_compatible） | JSON Schema 2020-12 |
| `adapter-capability.schema.json` | E1.4 adapter capability declaration 契約（supported_evidence_types, supported_transports） | JSON Schema 2020-12 |

これらの schema は `scripts/validate-lifecycle.sh`, `scripts/validate-registry.sh`, `scripts/validate-evidence.sh` で検証され、`run-all-checks.sh` セクション 3.5〜3.7 に統合されている。
