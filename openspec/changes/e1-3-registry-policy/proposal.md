# Proposal: E1.3 Profile/Source Registry & Operator Policy

## Why
E1.2 で lifecycle dry-run 契約と検証基盤が確立されたが、profile/source の登録・検索・許諾管理に関する宣言的契約は未定義である。現在 `metadata/known-adapters.json` は P0 semantic validation 用の stand-in に過ぎず、E1.3 でこれを正式な registry schema に置き換える必要がある。

EX-02（オプトイン検索プロファイル）、EX-03（コア安全境界の維持）、EX-06（許諾・保存・開示）、EX-17（Source の許諾と provenance）は、拡張が Core の安全境界を尊重しつつ operator が情報源を制御するための必須要件である。P0 では runtime なしのため、**registry entry の宣言的 schema と operator policy fixture** を先に確定する。

## What
- source registry entry schema: 許諾済み公開資料の候補のみを登録する宣言的 metadata 構造
- profile registry entry schema: source/capability/budget の組み合わせを定義し、権限拡大を禁止する制約
- operator policy schema: Core の安全判定に従うことを宣言する policy template
- EX-02/03/06/17 対応 positive/negative/semantic-denied fixture
- E1.1/E1.2 と同じ shape + semantic gate 方式の検証スクリプト
- `metadata/known-adapters.json` を正式 registry に移行（stand-in は削除）
- P0 constraints: language-neutral、runtime なし、declarative JSON only

## Scope
- source/profile/operator-policy registry schema 定義
- 許諾・provenance・安全境界の宣言的 metadata 契約
- 検証 fixture と検証スクリプト
- run-all-checks.sh 統合
- AGENTS.md / fixtures/README.md / scripts/README.md / schemas/README.md 同期
- metadata/known-adapters.json の正式 registry への移行

## Out of Scope
- runtime registry server や API endpoint の実装
- 実際の source 接続・Tor 経路・SSRF 検査（Core H1.3 側）
- 署名/trust root の検証（E0.3 scope）
- 非公開・高リスク資料の自動取得
- マルチテナントやリモート registry
- catalog/marketplace 機能（E3.2 scope）

## Relationship
- 依存元: E1.1 (manifest schema), E1.2 (lifecycle dry-run)
- 依存先: E1.4 (横断検索), Vision Change 1 (multi-lang conformance)
- Core 側対応: H1.3 (profile/source registry)
- 要件: EX-02, EX-03, EX-06, EX-17

## Status
設計ドラフト。OpenSpec strict 未検証、実装なし。
