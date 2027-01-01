# E1.2 Lifecycle Dry-Run タスク

## 前提
- E1.1 (manifest schema validation baseline) が完了していること
- Core commit 3d093428 の p0-draft.schema.json を正規ソースとする

## タスク一覧

- [ ] LC-T1 lifecycle fixture の作成 (`fixtures/lifecycle/`)
  - positive: install-success, update-no-permission-change, rollback-success, remove-success
  - negative: install-denied-capability, update-pending-new-capability, revoke-blocked-transition, budget-exceeded, unapproved-source
  - semantic_denied: revoked-cannot-enable, revoked-cannot-update
  - 各 fixture は `{id, record, shape_valid, value, semantic_expect?, note?}` 形式

- [ ] LC-T2 lifecycle schema の作成 (`schemas/lifecycle-dry-run.schema.json`)
  - JSON Schema 2020-12 準拠
  - dry-run 出力フォーマットと撤回 metadata を検証
  - oneOf で action ごとに variant を分離

- [ ] LC-T3 検証スクリプトの作成 (`scripts/validate-lifecycle.sh`)
  - ajv-cli 5.0.0 (`--spec=draft2020 --strict=false`) を使用
  - shape チェック: schema 適合性
  - semantic チェック: revoked ブロック、権限 delta の整合性、budget 判定
  - `--suite` オプションで自己検証（fixture の shape_valid/semantic_expect から期待結果を導出）
  - envelope 展開対応（E1.1 PR#5 の修正を踏襲）

- [ ] LC-T4 run-all-checks.sh への統合
  - lifecycle shape/semantic ゲートを追加
  - PASS/FAIL/UNKNOWN レポートに含める

- [ ] LC-T5 ドキュメント同期
  - fixtures/README.md に lifecycle fixture の件数と分類を追加
  - scripts/README.md に validate-lifecycle.sh の使用方法を追加
  - AGENTS.md の検証計画テーブルに lifecycle 項目を追加

- [ ] LC-T6 OpenSpec strict 検証
  - `openspec validate --strict e1-2-lifecycle-dry-run` が valid を返すこと

## 成果物の SHA-256 digest
Core p0-draft.schema.json と同様に、lifecycle schema/fixture も固定 digest で管理する。作成後に記録。

## 依存関係
- 依存元: E1.1 (PR #4, #5)
- 依存先: E1.3 (registry), Vision Change 1 (conformance suite)
