# Proposal: E1.4 Evidence & Cross-Search Contract

## Why
E1.3 で registry/policy の宣言的契約が確立されたが、検索結果に付随する証拠（evidence）の構造・検証・横断検索結果の返却形式は未定義である。EX-04（根拠の型付き返却）、EX-07（互換性と品質）、EX-15（MCPと利用方法）は、拡張が Core の既存検索を破壊せずに構造化された証拠を提供するための必須要件である。

P0 では runtime/CLI なしのため、**evidence metadata schema・cross-search result envelope・adapter capability declaration・検証 fixture/script** の宣言的契約に限定する。実際の検索実行や evidence 収集は Core H1.4 側に委ねる。

## What
- evidence metadata schema: 版・時刻・出典・通信経路・保持条件・検証状態の構造化（EX-04）
- cross-search result envelope: 公開技術資料 + ローカル fixture の横断検索結果の型付き返却フォーマット
- adapter capability declaration schema: 既存 adapter がサポートする evidence type/capability の宣言（EX-15）
- evidence verification gate: freshness/digest/integrity の検証 positive/negative/semantic-denied fixture
- MCP compatibility preservation: 無効時・Web専用時の従来動作維持の契約（EX-07）
- E1.1/E1.2/E1.3 と同じ shape + semantic gate 方式の検証スクリプト
- P0 constraints: language-neutral、runtime なし、declarative JSON only

## Scope
- evidence metadata / cross-search result / adapter capability の schema 定義
- 証拠検証（freshness, digest, integrity, provenance）の宣言的契約
- 検証 fixture と検証スクリプト
- run-all-checks.sh 統合
- AGENTS.md / fixtures/README.md / scripts/README.md / schemas/README.md 同期

## Out of Scope
- 実際の検索実行や evidence 収集の実装（Core H1.4 scope）
- runtime search server や API endpoint
- 署名/trust root の検証（E0.3 scope）
- high-risk/Onion 資料の取得（E3.1 scope）
- マルチテナントやリモート検索
- ranking/scoring アルゴリズム（E1.5 scope）

## Relationship
- 依存元: E1.1 (manifest), E1.2 (lifecycle), E1.3 (registry/policy)
- 依存先: E1.5 (golden set/quality evaluation), Vision Change 1 (conformance suite)
- Core 側対応: H1.4 (evidence & cross-search)
- 要件: EX-04, EX-07, EX-15

## Status
設計ドラフト。OpenSpec strict 未検証、実装なし。
