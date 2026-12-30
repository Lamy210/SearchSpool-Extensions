# Proposal: SearchSpool Extension Framework

## Why
SearchSpoolの検索基盤は汎用性が高い。一方、専門検索（Developer、Academic、Adversarial Knowledge、Threat Intelligence、許諾済みOnion技術資料）をコアへ直結すると、依存肥大化・権限混線・互換性維持のコストが増える。用途固有機能をオプトインの拡張へ分離する。

## What
- 宣言的検索プロファイル・情報源カタログ・機能マニフェストの契約を設計する。
- Provider / Extractor / Analyzer / Evaluator の責務と型付き入出力を規定する。
- Core が最終的な認可・予算・通信・出典・索引の境界を保持する。
- 設定のみの拡張を先行し、外部プロセス/リモートワーカー/WASMは別途検証する。
- 高リスク資料やOnionは明示的な許諾と独立した安全審査の対象にする。

## 今回の詳細化
- 第三者がCore再ビルドなしに独立したパッケージを作成、検査、配布できる契約を追加する。
- 本体側 [extension-host-contract](https://github.com/Lamy210/SearchSpool/tree/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract) (HC-01–HC-30) をHost IFの正本にし、本リポジトリは作者/配布側の要件を規定する。
- P0は設定型・ローカル導入が対象。P1の隔離worker、WASM・remote・自動更新・公開marketplaceは独立した後続審査。
- 設定、管理CLI、MCP連携、publisher・署名・互換性・権限・失効、conformance fixtureを具体化する。

## Scope
仕様、サンプルmanifest案、プロファイル、情報源レジストリ、評価計画、互換性、実装順序。

## Out of Scope
- 本PRでの実装、依存追加、実行可能プラグイン、マージ。
- 機密情報・盗難認証情報・悪性バイナリの自動収集。
- Tor経路での規制回避、CAPTCHA/403/429回避。
- マルチテナント、リモートワーカーの無条件許可。
- SearchSpool R01–R18の既存契約の変更。

## Relationship
- SearchSpool PR #45: https://github.com/Lamy210/SearchSpool/pull/45
- Extension boundary: https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/unified-hybrid-retrieval/design/extension-boundary.md
- Tor ADR: https://github.com/Lamy210/SearchSpool/blob/main/docs/adr/0015-tor-transport.md

## Status
設計提案。OpenSpec strict未検証、実装なし。

## 追加詳細化
Core P0の構造検証schema/fixtureと現行接点の詳細化を参照し、[第三者workflow](../../../docs/third-party-workflow.md) を追加。実行可能SDK/署名/adapter登録/MCPクライアント設定は未実装、作者・operatorの責務と検証段階を分離する。

## 拡張ポイントとカスタマイズの追加
[拡張設計パターン](../../../docs/extension-patterns.md) と [合成/制限ガイド](../../../docs/composition-guide.md) を追加。Core の版付き SPI・固定 policy gate・operator による選択/合成・共有予算に従い、作者の独立配布の自由度を確保する。0.1.0 schema/digest は固定。専門 public-profile の workspace 非依存入口は Core の P0b 別 Change 候補で、現在は P0a のみを提案する。新 runtime/tool の実装なし。

## SDK・設定・運用・根拠管理の追加
[開発者 SDK](../../../docs/developer-sdk.md)、[operator 設定/協調](../../../docs/operator-configuration.md)、[データ/配布ライフサイクル](../../../docs/data-and-release-lifecycle.md) を追加し、Core HC-23–30 と EX-31–38 を対応。P0a の author schema/digest と既存 Core interface は変えず、同一ホストの資源/失効、設定変更、根拠、独立適合/手動配布の契約を詳細化する。thin wrapper/worker/marketplace は独立審査。
