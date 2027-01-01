# Vision Change 1: Multi-Language Conformance Suite タスク

## 前提
- E1.1 (manifest schema validation baseline) が完了していること
- E1.2 (lifecycle dry-run validation baseline) が完了していること
- E1.3 (registry & operator policy validation baseline) が完了していること
- E1.4 (evidence & cross-search contract) の OpenSpec ドラフトが作成済みであること
- Core commit 3d093428 の p0-fixtures.json を正規ソースとする
- Vision `vision-20261231-182137` Change 1 に対応する

## タスク一覧

- [ ] VC1-T1 conformance matrix の文書化
  - docs/developer-sdk.md §2.1 の言語サポートマトリクスを拡張
  - 各言語の推奨バリデータ・バージョン・spec・normalization notes を追加
  - P0 対象外言語の明示的除外

- [ ] VC1-T2 golden vector fixture digest の確定
  - Core p0-fixtures.json: `606af538...` (既存)
  - E1.2 lifecycle fixtures: SHA-256 計算・記録
  - E1.3 registry fixtures: SHA-256 計算・記録
  - E1.4 evidence fixtures: E1.4 実装後に SHA-256 計算・記録
  - `metadata/golden-vector-digests.json` に集約

- [ ] VC1-T3 conformance report schema の作成
  - `schemas/conformance-report.schema.json`: JSON Schema 2020-12
  - report_digest の自己検証ロジック定義
  - `schemas/README.md` に追加

- [ ] VC1-T4 言語ごとの検証手順ガイド作成
  - `docs/conformance-guide.md`: 5言語それぞれの検証コマンド・コード例・注意点
  - normalization ルールの適用方法
  - report 生成テンプレート

- [ ] VC1-T5 run-all-checks.sh への統合計画
  - Section 4: Multi-Language Conformance (planned)
  - P0 では TypeScript (ajv-cli) のみ実行、他言語は UNKNOWN
  - 各言語の CI 統合は P1 scope

- [ ] VC1-T6 ドキュメント同期
  - AGENTS.md の検証計画テーブルに conformance suite 項目を追加
  - fixtures/README.md に golden vector 総件数を追加
  - schemas/README.md に conformance-report schema を追加

- [ ] VC1-T7 OpenSpec strict 検証
  - `openspec validate --strict vision-change1-conformance-suite` が valid を返すこと

## 成果物の SHA-256 digest

| File | SHA-256 |
|---|---|
| `schemas/conformance-report.schema.json` | (作成後に記録) |
| `metadata/golden-vector-digests.json` | (作成後に記録) |

## 依存関係
- 依存元: E1.1 (PR #4/#5), E1.2 (PR #7), E1.3 (PR #9), E1.4 (PR #10)
- 依存先: Vision Change 2 (language-matrix, PR #3 完了), Change 3 (first-wrapper)
- Core 側対応: H1.x conformance gate
- Vision: `vision-20261231-182137` Change 1
