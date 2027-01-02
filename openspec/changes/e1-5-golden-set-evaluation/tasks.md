# E1.5 Golden Set & Quality Evaluation タスク

## 前提
- E1.1 (manifest schema validation baseline) が完了していること
- E1.2 (lifecycle dry-run validation baseline) が完了していること
- E1.3 (registry & operator policy validation baseline) が完了していること
- E1.4 (evidence & cross-search validation baseline) が完了していること
- Core commit 3d093428 の p0-draft.schema.json を正規ソースとする
- golden set/evaluation schema は本リポジトリ独自の契約であり、`schemas/` に置く

## タスク一覧

- [ ] GS-T1 golden set/evaluation/approval/conformance fixture の作成 (`fixtures/golden-set/`)
  - positive (3): valid-quality-evaluation, valid-approval-request-pending, valid-conformance-report
  - negative (3, shape_valid=false): missing-evaluation-id, invalid-overall-result, invalid-error-rate
  - semantic-denied (5, semantic_expect="DENIED"): unapproved-rank-change-applied, failed-fixture-release-eligible, missing-blocking-reasons, incompatible-license, stale-core-contract
  - 合計 11 件。各 fixture は `{id, record, shape_valid, value, semantic_expect?, note?}` 形式

- [ ] GS-T2 golden set/evaluation/approval/conformance schema の作成
  - `schemas/golden-set-manifest.schema.json`: golden set manifest 契約
  - `schemas/quality-evaluation.schema.json`: quality evaluation result 契約
  - `schemas/approval-request.schema.json`: profile/rank approval request 契約
  - `schemas/conformance-evaluation.schema.json`: conformance evaluation 契約
  - JSON Schema 2020-12 準拠
  - `schemas/README.md` にローカル契約であることを明記

- [ ] GS-T3 検証スクリプトの作成 (`scripts/validate-golden-set.sh`)
  - ajv-cli 5.0.0 (`--spec=draft2020 --strict=false`) を使用
  - shape チェック: schema 適合性
  - semantic チェック: digest 整合性、blocking_reasons 必須、unapproved applied 禁止、release_eligible 条件、core_contract_version 一致、license compatibility
  - `--suite` オプションで自己検証（fixture の shape_valid/semantic_expect から期待結果を導出）
  - envelope 展開対応（E1.1 PR#5 の修正を踏襲）

- [ ] GS-T4 run-all-checks.sh への統合
  - golden set shape/semantic ゲートをセクション 3.8 として追加
  - PASS/FAIL/UNKNOWN レポートに含める
  - UNKNOWN セクションに「Golden set runtime evaluation — E1.5 defines declarative contracts only; no runtime scoring or ranking」を追加

- [ ] GS-T5 ドキュメント同期
  - fixtures/README.md に golden set fixture の件数と分類を追加（Total を 58+11=69 に更新）
  - scripts/README.md に validate-golden-set.sh の使用方法を追加
  - schemas/README.md に golden set/evaluation/approval/conformance schema の説明を追加
  - AGENTS.md の検証計画テーブルに golden set 項目を追加

- [ ] GS-T6 OpenSpec strict 検証
  - `openspec validate --strict e1-5-golden-set-evaluation` が valid を返すこと

## 成果物の SHA-256 digest
golden set/evaluation/approval/conformance schema は本リポジトリ所有のため、作成後に SHA-256 を記録して固定する。Core の `core-digests.json` には追加しない。

| File | SHA-256 |
|---|---|
| `schemas/golden-set-manifest.schema.json` | (作成後に記録) |
| `schemas/quality-evaluation.schema.json` | (作成後に記録) |
| `schemas/approval-request.schema.json` | (作成後に記録) |
| `schemas/conformance-evaluation.schema.json` | (作成後に記録) |

## 依存関係
- 依存元: E1.1 (PR #4, #5), E1.2 (PR #7), E1.3 (PR #9), E1.4 (PR #12)
- 依存先: E1.6 (operator合成profile), E1.10 (公式/第三者同一fixture), Vision Change 1 (conformance suite)
- Core 側対応: H1.5 (quality evaluation & ranking)
