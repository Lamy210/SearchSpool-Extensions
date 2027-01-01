# E1.4 Evidence & Cross-Search Contract タスク

## 前提
- E1.1 (manifest schema validation baseline) が完了していること
- E1.2 (lifecycle dry-run validation baseline) が完了していること
- E1.3 (registry & operator policy validation baseline) が完了していること
- Core commit 3d093428 の p0-draft.schema.json を正規ソースとする
- evidence/cross-search schema は本リポジトリ独自の契約であり、`schemas/` に置く

## タスク一覧

- [ ] EV-T1 evidence/cross-search/adapter-capability fixture の作成 (`fixtures/evidence/`)
  - positive (4): valid-evidence-public-docs, valid-evidence-local-fixture, valid-cross-search-result, valid-adapter-capability
  - negative (3, shape_valid=false): missing-evidence-id, invalid-verification-status, invalid-origin-type
  - semantic-denied (5, semantic_expect="DENIED"): unregistered-source-in-evidence, incomplete-evidence-auto-promote, disclosure-denied-evidence-leak, unsupported-evidence-type, mcp-incompatible-result
  - 合計 12 件。各 fixture は `{id, record, shape_valid, value, semantic_expect?, note?}` 形式

- [ ] EV-T2 evidence/cross-search/adapter-capability schema の作成
  - `schemas/evidence-metadata.schema.json`: evidence metadata 契約
  - `schemas/cross-search-result.schema.json`: cross-search result envelope 契約
  - `schemas/adapter-capability.schema.json`: adapter capability declaration 契約
  - JSON Schema 2020-12 準拠
  - `schemas/README.md` にローカル契約であることを明記

- [ ] EV-T3 検証スクリプトの作成 (`scripts/validate-evidence.sh`)
  - ajv-cli 5.0.0 (`--spec=draft2020 --strict=false`) を使用
  - shape チェック: schema 適合性
  - semantic チェック: source 登録確認、verification status、disclosure restriction、adapter capability、MCP compatibility
  - `--suite` オプションで自己検証（fixture の shape_valid/semantic_expect から期待結果を導出）
  - envelope 展開対応（E1.1 PR#5 の修正を踏襲）

- [ ] EV-T4 run-all-checks.sh への統合
  - evidence shape/semantic ゲートをセクション 3.7 として追加
  - PASS/FAIL/UNKNOWN レポートに含める
  - UNKNOWN セクションの「Evidence / cross-search (E1.4)」を更新

- [ ] EV-T5 ドキュメント同期
  - fixtures/README.md に evidence fixture の件数と分類を追加
  - scripts/README.md に validate-evidence.sh の使用方法を追加
  - schemas/README.md に evidence/cross-search/adapter-capability schema の説明を追加
  - AGENTS.md の検証計画テーブルに evidence 項目を追加

- [ ] EV-T6 OpenSpec strict 検証
  - `openspec validate --strict e1-4-evidence-cross-search` が valid を返すこと

## 成果物の SHA-256 digest
evidence/cross-search/adapter-capability schema は本リポジトリ所有のため、作成後に SHA-256 を記録して固定する。Core の `core-digests.json` には追加しない。

| File | SHA-256 |
|---|---|
| `schemas/evidence-metadata.schema.json` | (作成後に記録) |
| `schemas/cross-search-result.schema.json` | (作成後に記録) |
| `schemas/adapter-capability.schema.json` | (作成後に記録) |

## 依存関係
- 依存元: E1.1 (PR #4, #5), E1.2 (PR #7), E1.3 (PR #9)
- 依存先: E1.5 (golden set/quality evaluation), Vision Change 1 (conformance suite)
- Core 側対応: H1.4 (evidence & cross-search)
