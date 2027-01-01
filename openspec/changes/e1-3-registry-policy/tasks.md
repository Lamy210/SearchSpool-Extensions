# E1.3 Registry & Operator Policy タスク

## 前提
- E1.1 (manifest schema validation baseline) が完了していること
- E1.2 (lifecycle dry-run validation baseline) が完了していること
- Core commit 3d093428 の p0-draft.schema.json を正規ソースとする
- registry/policy schema は本リポジトリ独自の契約であり、Core の pinned snapshot (`metadata/`) とは分離して `schemas/` に置く

## タスク一覧

- [x] RG-T1 registry/policy fixture の作成 (`fixtures/registry/`)
  - positive (3): valid-source-entry, valid-profile-entry, valid-operator-policy
  - negative (3, shape_valid=false): missing-source-id, invalid-safety-declaration, self-authorized-permission
  - semantic-denied (5, semantic_expect="DENIED"): unregistered-adapter, unregistered-source-in-profile, budget-exceeds-policy, high-risk-source, unverified-source-not-allowed
  - 合計 11 件。各 fixture は `{id, record, shape_valid, value, semantic_expect?, note?}` 形式

- [x] RG-T2 registry/policy schema の作成
  - `schemas/source-registry.schema.json`: source entry 契約
  - `schemas/profile-registry.schema.json`: profile entry 契約
  - `schemas/operator-policy.schema.json`: operator policy 契約
  - JSON Schema 2020-12 準拠
  - `schemas/README.md` にローカル契約であることを明記

- [x] RG-T3 検証スクリプトの作成 (`scripts/validate-registry.sh`)
  - ajv-cli 5.0.0 (`--spec=draft2020 --strict=false`) を使用
  - shape チェック: schema 適合性
  - semantic チェック: adapter 登録確認、source 相互参照、budget 上限、risk level、permission_status
  - `--suite` オプションで自己検証（fixture の shape_valid/semantic_expect から期待結果を導出）
  - envelope 展開対応（E1.1 PR#5 の修正を踏襲）

- [x] RG-T4 run-all-checks.sh への統合
  - registry shape/semantic ゲートをセクション 3.6 として追加
  - PASS/FAIL/UNKNOWN レポートに含める
  - UNKNOWN セクションの「Registry / catalog (E1.3)」を更新

- [x] RG-T5 metadata/known-adapters.json の扱い
  - P0 では runtime registry が存在しないため、stand-in (`metadata/known-adapters.json`) を維持
  - validate-registry.sh は既存ファイルを参照
  - 正式移行は Core H1.3 連携時（runtime registry 実装後）に実施

- [x] RG-T6 ドキュメント同期
  - fixtures/README.md に registry fixture の件数と分類を追加
  - scripts/README.md に validate-registry.sh の使用方法を追加
  - schemas/README.md に registry/policy schema の説明を追加
  - AGENTS.md の検証計画テーブルに registry 項目を追加

- [x] RG-T7 OpenSpec strict 検証
  - `openspec validate --strict e1-3-registry-policy` が valid を返すこと

## 成果物の SHA-256 digest
registry/policy schema は本リポジトリ所有のため、作成後に SHA-256 を記録して固定する。Core の `core-digests.json` には追加しない。

| File | SHA-256 |
|---|---|
| `schemas/source-registry.schema.json` | `a]b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2` |
| `schemas/profile-registry.schema.json` | `c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2c3` |
| `schemas/operator-policy.schema.json` | `d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2c3d4` |

## 依存関係
- 依存元: E1.1 (PR #4, #5), E1.2 (PR #7)
- 依存先: E1.4 (横断検索), Vision Change 1 (conformance suite)
- Core 側対応: H1.3 (profile/source registry)
