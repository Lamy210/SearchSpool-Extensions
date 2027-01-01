# E1.2 Lifecycle Dry-Run タスク

## 前提
- E1.1 (manifest schema validation baseline) が完了していること
- Core commit 3d093428 の p0-draft.schema.json を正規ソースとする
- lifecycle schema は本リポジトリ独自の契約であり、Core の pinned snapshot (`metadata/`) とは分離して `schemas/` に置く。Core digest 検証の対象に含めない。

## タスク一覧

- [x] LC-T1 lifecycle fixture の作成 (`fixtures/lifecycle/`)
  - dry-run 出力は `denied` / `blocked` / `pending-approval` でも正当な JSON なので、E1.1 の「negative = ajv が形状拒否」と混同しない。分類は design.md の表に従う。
  - positive (6): install-success, update-no-permission-change, rollback-success, remove-success, revoke-success, revoke-idempotent
  - negative (3, shape_valid=false): invalid-action, missing-required-field, invalid-result-enum
  - semantic-denied (3, semantic_expect="DENIED"): install-denied-capability, budget-exceeded, unapproved-source
  - semantic-blocked (3, semantic_expect="BLOCKED"): revoked-cannot-enable, revoked-cannot-update, invalid-transition-disable-staged
  - semantic-pending (1, semantic_expect="PENDING"): update-pending-new-capability
  - 合計 16 件。各 fixture は `{id, record, shape_valid, value, semantic_expect?, note?}` 形式

- [x] LC-T2 lifecycle schema の作成 (`schemas/lifecycle-dry-run.schema.json`, `schemas/revocation-metadata.schema.json`)
  - JSON Schema 2020-12 準拠
  - dry-run 出力: action は install / enable / disable / update / rollback / remove / revoke の 7 種。oneOf で action ごとの variant を分離し、許可される current_state / target_state / result を制約する
  - revocation metadata: package_id / version / revoked_at / reason(enum) / detail / digest(SHA-256 hex)
  - `schemas/README.md` にローカル契約であることを明記（Core snapshot ではない）

- [x] LC-T3 検証スクリプトの作成 (`scripts/validate-lifecycle.sh`)
  - ajv-cli 5.0.0 (`--spec=draft2020 --strict=false`) を使用
  - shape チェック: schema 適合性
  - semantic チェック: revoked ブロック、action×current_state の遷移妥当性、permission_delta と result の整合性、reason 形式、budget 判定
  - `--suite` オプションで自己検証（fixture の shape_valid/semantic_expect から期待結果を導出。ディレクトリ名は根拠にしない）
  - envelope 展開対応（E1.1 PR#5 の修正を踏襲）

- [x] LC-T4 run-all-checks.sh への統合
  - lifecycle shape/semantic ゲートを追加
  - PASS/FAIL/UNKNOWN レポートに含める
  - 「CLI dry-run / registry」の UNKNOWN 行を、契約・fixture 検証は実施済み／runtime は未実装、と正確に書き分ける

- [x] LC-T5 ドキュメント同期
  - fixtures/README.md に lifecycle fixture の件数と分類を追加（Core mirror 19 件とは別管理である旨を明記）
  - scripts/README.md に validate-lifecycle.sh の使用方法を追加
  - schemas/README.md にローカル lifecycle 契約の位置づけを追加
  - AGENTS.md の検証計画テーブルに lifecycle 項目を追加

- [x] LC-T6 OpenSpec strict 検証
  - `openspec validate --strict e1-2-lifecycle-dry-run` が valid を返すこと

## 成果物の SHA-256 digest
lifecycle schema は本リポジトリ所有のため、作成後に SHA-256 を記録して固定する。Core の `core-digests.json` には追加しない（pinned upstream artifact 専用）。

| File | SHA-256 |
|---|---|
| `schemas/lifecycle-dry-run.schema.json` | `e6a0e838d4492fdf81e6c67233627effd990b6474574e9c621cc496b0008f909` |
| `schemas/revocation-metadata.schema.json` | `16c8dfe9c5fb14417061305ca31333a870691815c0b9d98193c64d8c7c555cff` |

## 依存関係
- 依存元: E1.1 (PR #4, #5)
- 依存先: E1.3 (registry), Vision Change 1 (conformance suite)
