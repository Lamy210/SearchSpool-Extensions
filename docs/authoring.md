# 拡張作者ガイド（設計）

## 1. 何を拡張できるか
| 拡張点 | 要件・入力 | 出力 | 実行段階 |
|---|---|---|---|
| source.declare | 許諾・出典・形式・既存approved adapter | Source提案 | P0 |
| profile.select | 選択source、language、budget、rank preset | Profile/plan hint | P0 |
| rank.preset | Core許容parameter・評価fixture | 評価付きhint | P0 |
| provider.search | QueryContextの必要最小限/既存承認adapter | Candidate[] | P0 adapter、P1 worker |
| extractor.transform | 許可済みデータのbounded text/ref | Chunk[] | P1 |
| analyzer.annotate | bounded Evidence ref/入力 | Analysis[] | P1 |
| evaluator.score | 許諾済み固定fixture | ScoreReport | P1 (offline) |

Coreが [IF](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/interface-contract.md) の正本。Core API/DBへリンクするSDKではなく版付きlanguage-neutral契約を使用する。Python/TypeScript/Rust SDK wrapperは任意の将来候補、実装/配布しない。MCP toolとして直接動く拡張ではない。
P0はCoreに既にあるadapterしか使えない。未対応情報源/protocolはCoreの独立Change。ユーザー入力を任意URL/HTTP headerへ変換するテンプレート、script、shell、installer hook、権限宣言による自己認可は不可。P1 workerも直接通信せず、隔離かつapproved broker readのみ。

## 2. 初めての第三者パッケージ
1. 独立repoでsource/profileを選び、目的・対象外・許諾/ライセンスを文書化する。
2. [package layout](package-distribution.md) に従いmanifest、source/profile schemaの対応版を固定、必要最小限のcapabilityを宣言。独立publisher namespaceを使う。
3. profile構成でsource、language、freshness、rank、予算の絞り込みを指定。Coreの取得・通信・秘密・保持・権限は変更しない。
4. [conformance](conformance.md) の正負fixtureを同梱し、対象Coreのsupported contract版、OS、未対応機能、必要資源を開示。設定型はOS非依存を目標とするが実測未確認。
5. immutable bundle、digest、署名、release note、license、security contactを配布。第三者独自GitHub releaseをoperatorに案内し、公式catalog掲載は任意。
6. operatorがinstall・grant・enable後、既存MCP検索を使って受入fixtureを確認する。問題があればdisable/revokeとreport。作者はoperatorの権限を遠隔変更しない。
7. breaking changeは新contract/majorと移行ガイド、両リポジトリレビュー。既知脆弱性発見時は撤回・修正版を公開する。

## 3. 例: example.docs-public（架空/設計値のみ）
| manifest/profile欄 | 例 |
|---|---|
| publisher/id | example / example.docs-public |
| package version | 0.1.0 |
| schema_version / contract_version | 0.1.0 / 0.1.0 (draft exact) |
| core_range | 対応するテスト済みpre-release版の明示範囲（未定） |
| entry_kind | declarative |
| capability | source.declare、profile.select、rank.preset |
| source | operator承認済み公式文書source参照（実URL未設定） |
| profile | bounded source list, language=ja, max結果=10 (例値) |
| grants | Core grant候補。operator未承認なのでdisabled |
| output | 既存Core Evidenceにsource_id/revision/fetched_at/出典を付与 |
| fixture | offline synthetic文書A/B、source denied、unknown capability、digest mismatch |

これは実行可能manifestではない。実際のschema、署名、Core API、コマンドは承認・実装後に公開する。専門検索、社内資料、学術資料も同一のauthoring flow。セキュリティ研究は防御用の公開/許諾済み資料に限定し、根拠・影響条件・修正案・安全な回帰試験の提案だけを返す。実攻撃、秘密収集や実行指示は拡張の責務外。

## 4. P0構造契約と第三者の作業順
[第三者workflow](third-party-workflow.md) と [Core draft schema](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/contracts/p0-draft.schema.json) にauthor dataの形、fixture、実際の導入/利用/移行を具体化。draft schemaでinstallや通信を行うことはできない。作者profileは自己package内のsourceのみ、複数packageの合成はoperator側。sourceのpermission_statusはunknownであり承認手続きと分離する。構造上validでも署名・意味・実行安全性を証明しない。

## 5. 次の拡張ポイントを追加したい場合
[拡張設計パターン](extension-patterns.md) と [制限/合成](composition-guide.md) に従い、新 point を Core 側へ提案する。0.1.0 author data に任意 field や point を独自に足さない。次版の typed contribution、point version/schema digest、cardinality、required/optional、limits、merge/failure semantics を対応 Core 発行後に公開する。第三者作者は Core gate や実効 grant に触れない。

## 6. 開発環境・適合性・更新
[SDK設計](developer-sdk.md) の固定 contract/fixture、scaffold/validate/offline simulation/diagnostic、compatibility matrix を参照。P0a は language-neutral で完結、言語 wrapper/新 point は独立審査。公開、撤回、ライセンス、派生根拠は [データ・配布](data-and-release-lifecycle.md) に従う。
