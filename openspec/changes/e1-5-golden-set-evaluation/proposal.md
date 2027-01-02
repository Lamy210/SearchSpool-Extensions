# Proposal: E1.5 Golden Set & Quality Evaluation Contract

## Why
E1.4 で evidence & cross-search の宣言的契約が確立され、P0 の検証基盤は manifest/lifecycle/registry/evidence の4領域で合計58件の fixture に到達した。しかし EX-09（評価データとランキング）および EX-18（公開conformanceと評価）に対応する独立 golden set・品質評価 schema・profile/rank 承認契約は未定義である。

P0 では runtime なしのため、**E1.1〜E1.4 の全 fixture を統合した independent golden vector set、品質評価結果 schema、ranking/profile 変更の operator 承認契約、conformance report schema** の宣言的契約に限定する。実際の検索実行・評価計算・ランキング適用は Core H1.5 側に委ねる。

## What
- independent golden set manifest: E1.1〜E1.4 の全58 fixture を列挙し、各 fixture の SHA-256 digest と期待結果を固定する宣言的マニフェスト
- quality evaluation result schema: source 単位の success/failure 計測結果、evidence 検証スコア、permission 適合性、互換性評価の構造化フォーマット（EX-09）
- profile/rank approval contract: ランキング設定や profile 変更時の operator 明示承認フロー。未承認スコアは運用中の設定を変更しない（EX-09 scenario）
- conformance evaluation schema: 配布パッケージが Core 契約版・fixture・品質/安全テスト結果・license・既知制約を提供する際の必須/任意フィールド定義（EX-18）
- 検証スクリプト: golden set digest 整合性チェック + shape/semantic gate
- P0 constraints: language-neutral、runtime なし、declarative JSON only

## Scope
- golden set manifest schema と digest 固定リスト
- quality evaluation result schema（source metrics, evidence score, permission compliance, compatibility）
- profile/rank approval contract（pending-approval → approved/denied 状態遷移）
- conformance evaluation schema（EX-18 対応）
- 検証 fixture（positive/negative/semantic-denied）
- 検証スクリプト（golden set digest check + shape/semantic gate）
- run-all-checks.sh 統合
- AGENTS.md / fixtures/README.md / scripts/README.md / schemas/README.md 同期

## Out of Scope
- 実際の検索実行・評価計算・ランキングアルゴリズムの実装（Core H1.5 scope）
- runtime evaluation server や API endpoint
- 署名/trust root の検証（E0.3 scope）
- high-risk/Onion 資料の評価（E3.1 scope）
- マルチテナントやリモート評価
- 負荷テスト（30並列/24h は E1.10 scope）
- Vision Change 1 の conformance suite 実装（別 Change）

## Relationship
- 依存元: E1.1 (manifest), E1.2 (lifecycle), E1.3 (registry/policy), E1.4 (evidence/cross-search)
- 依存先: E1.6 (operator合成profile), E1.10 (公式/第三者同一fixture), Vision Change 1 (conformance suite)
- Core 側対応: H1.5 (quality evaluation & ranking)
- 要件: EX-09, EX-18

## Status
設計ドラフト。OpenSpec strict 未検証、実装なし。
