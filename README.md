# SearchSpool-Extensions

[SearchSpool](https://github.com/Lamy210/SearchSpool) 向けの **任意導入型検索拡張パッケージ／検索プロファイル** の設計・配布リポジトリです。SearchSpool のコアや安全上の権限境界を置き換えません。

> **状態：設計のみ。** このリポジトリには実装済みのSDK・プラグインランタイム・有効化可能なOnion検索プラグインはありません。仕様の受入後に別途PoC・実装を行います。

## 責務の分離

| リポジトリ | 所有するもの |
|---|---|
| [SearchSpool](https://github.com/Lamy210/SearchSpool) | MCP、検索・索引・ランキング、根拠、認可・予算、SSRF・Tor通信制御 |
| **SearchSpool-Extensions** | 検索プロファイル、情報源定義、Provider/Extractor/Analyzerの提案、評価データ |

本体の [Draft PR #45](https://github.com/Lamy210/SearchSpool/pull/45)（R01〜R18）に対して**後続の拡張契約**を設計します。本体PRの既存要件や軽量デフォルトビルドを変更しません。

## 主要ディレクトリ

- [OpenSpec](openspec/changes/extension-framework/proposal.md) — proposal / design / requirements / tasks
- [安全性](docs/security.md) — 情報源ごとの許諾、取得・保存・開示、隔離・fail-closed
- [本体との統合](docs/integration.md) — 利用フロー、管理CLI案、MCP連携、カスタマイズ
- [第三者のパッケージと配布](docs/package-distribution.md) — namespace、署名、catalog、更新・撤回
- [拡張作者ガイド](docs/authoring.md) — 拡張点、作成・公開・利用の流れ
- [互換性・評価](docs/conformance.md) — Core HC/Extensions EX対応、fixture、受入と配布ゲート
- [Profiles](profiles/README.md) — 用途別検索設定（権限の付与は不可）
- [Security Research](profiles/security-research.md) — 公開セキュリティ研究、CWE・CAPEC・MITRE D3FEND・OSV・CTI
- [Sources](sources/README.md) — 情報源登録と取得許可の管理
- [Plugins](plugins/README.md) — Provider / Extractor / Analyzer / Evaluator
- [Schemas](schemas/README.md) — 将来の型付き契約
- [Evals](evals/README.md) — 品質・出典・セキュリティの受入試験

## 開発原則

- **安全な既定値**：すべての外部拡張は明示有効化、未承認の権限や通信は拒否。
- **Coreが最終判定**：拡張はSSRF対策、robots、Torの直接接続禁止、キャッシュ隔離を緩和できない。
- **軽量互換**：拡張なしでSearchSpoolの既存検索とMCPツールが動作すること。
- **不要な依存なし**：生成LLM・GPU・有料APIを必須としない。
- **測定と出典**：未検証性能、許諾、互換性はunknownと記載する。

## Tor / Onion の取り扱い

現行 [Tor ADR-0015](https://github.com/Lamy210/SearchSpool/blob/main/docs/adr/0015-tor-transport.md) では、自動Onion検索は非目標です。公開技術資料の取得や防御研究への利用を将来検討しますが、**許諾確認・独立したADRの承認・隔離および通信経路の実測**が済むまで有効にしません。無許可スクレイピング、アクセス制御・レート制限回避、流出認証情報の収集を追加しません。

## 検証状況

設計文書の初期作成段階です。OpenSpec strict、Rustビルド、サンドボックス、通信漏洩、検索品質、実コストはいずれも未検証です。

## 第三者拡張の方針
公式リポジトリへのPRに限定せず、別リポジトリの固定releaseやlocal bundleを手動導入できる設計。Coreが [Host IFの正本](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/interface-contract.md) を所有し、公式・第三者を同じ検査/承認で扱う。P0は設定型のみ、P1 workerは別ゲート。任意の第三者コードの自動実行や公開marketplaceは初期スコープ外。

## 拡張性の設計
- [デザインパターン・拡張ポイント](docs/extension-patterns.md) — どの機能を拡張できるか、P0a/P1/P2 と次版候補。
- [カスタマイズ・制限](docs/composition-guide.md) — 複数拡張の合成、競合、予算、障害時の診断。
- 公開資料の workspace 非依存検索は本体の [P0b 検討案](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/profile-search-option.md)（profile 指定で公開 source を検索する固定 MCP 入口の候補）として別審査。既存の Web-only/統合検索の公開規則は維持。

## 開発・運用の詳細
- [開発者SDK・検証・診断](docs/developer-sdk.md)
- [利用者設定と複数インスタンス](docs/operator-configuration.md)
- [データ/品質/配布ライフサイクル](docs/data-and-release-lifecycle.md)
設計段階であり、実利用可能な SDK/runtime/marketplace はまだない。
