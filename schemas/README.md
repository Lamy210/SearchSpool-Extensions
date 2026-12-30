# Contracts — proposals only

Core [interface-contract.md](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/interface-contract.md) がManifest / FileIndex / InstalledLock / Source / Profile / Grant / QueryContext / Candidate / Evidence / Analysis / Resultおよびcapability/IPCの正本。こちらは仕様承認後にCore契約版・schema digestを固定して配布・検証する。JSON Schema Draft 2020-12を候補とする。Core側にP0 author dataの構造検証用draft schemaとsynthetic fixturesが追加された。これはインストール可能bundleやRuntime SDKではない。ここではコピーせずCoreの固定版を参照する。未知の必須能力、remote reference、署名/identity/範囲不一致は拒否。Coreバージョン・draft contract・package versionを独立管理する。説明用のフィールド例は[作者ガイド](../docs/authoring.md)。


- [Core P0 schema](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/contracts/p0-draft.schema.json)
- [Core P0 fixtures](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/contracts/p0-fixtures.json)
- [Core Gate説明](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/contracts/README.md)
- [第三者workflow](../docs/third-party-workflow.md)のCore commit/digestがdraftレビューの基準。構造検証とsemantic/trust/operator判定は独立。19件のshape試験のみ合格、semantic/runtimeは未検証。
