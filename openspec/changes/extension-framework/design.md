# Extension Framework 設計

## アーキテクチャ
Client → SearchSpool Core (MCP / authorization / planner / index / evidence) → Extension Registry (metadata only) → approved Provider/Extractor/Analyzer → untrusted evidence → Core policy gate → result.

## 所有境界
| 領域 | 所有者 | 権限 |
|---|---|---|
| Transport, SSRF, Tor | Core | 拡張から設定緩和不可 |
| Scope, grants, rate limits | Core | 呼び出しごとに検証 |
| Content provenance, index generation | Core | 拡張はメタデータを提案 |
| Source/profile rules | Extensions | 明示許可下の宣言 |
| Extraction/analysis worker | Extensions (optional) | Coreから制限付き能力を付与 |
| Worker isolation | Host/Core | OS/VM隔離が実現できないとき拒否 |

## 機能の段階
1. **P0 Declarative**: profiles/sources/manifestsの検証・dry-run。実行コードなし。既存承認済みCore adapterによるSource選択。
2. **P1 External workers**: 型付きIPC、deadline/cancel、owner-only領域、プロセス・ネットワーク・ディスク制限。承認された操作のみCore brokerを通す。
3. **P2 Remote workers/WASM**: 独立PoC・ADRで採否判断。

## IFの正本と統合
詳細はCoreの [interface-contract.md](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/interface-contract.md) を参照。本リポジトリはその契約を複製・変更しない。package version / schema_version / contract_version / core_rangeを分離。初期0.1.0はexact match、stableではmajor互換と能力交渉。全型の意味、権限、IPC、エラーコード、CLI案はCore正本と一致させる。

- [パッケージと配布](../../../docs/package-distribution.md): 自作、第三者、公式catalogは同じ契約。P0は設定型で、任意コードなし。
- [利用と連携](../../../docs/integration.md): operatorがローカルでinstall、検証・grant・enable、profile選択。MCPは従来toolだけ。
- [拡張作者の手順](../../../docs/authoring.md): Source / Profile / Provider / Extractor / Analyzer / Evaluator / rank presetの対応。
- [互換性と認証](../../../docs/conformance.md): schema/fixture/独立golden test/供給網/失効/品質/資源制御の受入計画。

## 適用段階と責務
P0は宣言的なsource/profile/rank presetおよび既存adapter参照のみ。第三者独自の任意コード・通信はP0に含まない。P1の外部workerはR08との重複解消・OS隔離PoC・別ゲートが条件。WASM/remote/公開catalog更新基盤は別審査。公開配布はデータ宣言bundleのみとし、MCP tool、prompt、shell/installer hook、Core内部APIの直接登録は禁止。ユーザーの明示的な権限承認とポリシー変更はCoreの管理面のみ。既存のWeb専用運用は常に維持する。

## セキュリティ
- 未知・未対応のcapabilityは拒否。署名/ハッシュが不一致ならロード拒否。
- ネットワーク操作を任意のworkerへ無制限に委譲しない。
- 既存ADR-0015はOnion自動検索を非目標とする。許諾済みOnion検索追加には後続ADRが必要。
- 単なる別プロセスは隔離にならない。Linux namespace/seccomp・VM等と実測で評価。
- 入力本文は常にuntrusted。MCP sibling toolの利用承認はクライアント側にも必要。
- 実行権限とデータ保持・開示権限を独立して扱う。

## 失敗時の振る舞い
timeout, inaccessible source, worker exit, corrupted manifest, revoked grant, disk full, secret detection → 対象拡張のみ拒否/縮退、根拠にmissing/degraded表示、Coreの既存検索機能は維持。

## 指標
hit@10, nDCG@10, source diversity, evidence correctness, permission denials, direct-connect leakage, token usage, RSS, disk, p95, fail counts. 既存baselineと同条件で比較。未知の値は未測定と記録。

## 独立ゲート
P0は既存Core公開契約/HC設計の承認を先行条件とする。P1、Onion/高リスク取得、remote、WASM、marketplaceの評価未完了をP0のリリースブロッカーにしない。各機能のみfail-closedで無効化。費用は設定型の既存ホスト運用・必須API ¥0を目標、追加worker/隔離VPS/取得・カタログ運営費はunknownで別見積。

## 第三者の設計時conformance
Core公開schema/fixtureの固定commit/sha256を[第三者workflow](../../../docs/third-party-workflow.md)に記録。author profileは自己package内に制限しoperatorが固定lockを複数合成。構造、semantic/trust/approvalを別gateとし、未対応instance・全source unavailable・部分失敗の診断はCoreが正本の意味を定義する。公式と第三者は同一gate。

## 拡張ポイント・合成・追加入口
[作者向け拡張設計](../../../docs/extension-patterns.md) と [カスタマイズ・制限](../../../docs/composition-guide.md) を追加。Core の [SPI](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/extension-spi.md) を正本にし、次版の point/型/metadata/hint/merge/失敗を独自に緩和しない。P0a schema を改変せず、P1 の追加型や [P0b](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/profile-search-option.md) は独立承認・個別 fixture の対象。Core 所有 mandatory gate と公開 tool schema は作者が変更不可。

## SDK・operator設定・データ管理
[開発者SDK](../../../docs/developer-sdk.md) は language-neutral Core契約と offline synthetic から始め、公式と第三者で同じ適合試験を使う。[設定・複数 instance](../../../docs/operator-configuration.md) は operator のみが固定 lock/実効設定を明示承認し Core の共有予算/失効を維持。[データ・配布](../../../docs/data-and-release-lifecycle.md) は Core の provenance/保持、cleanup、独立品質評価と supply-chain gate に従う。既存schema 0.1.0 の author fields は固定、追加 wrapper/marketplace/P1/P0b は別 gate、既存検索 default を維持。
