# 第三者の拡張開発・利用・移行（P0設計）

初期対象は宣言型author bundle。第三者は独立リポジトリに作業し、公式ExtensionsへのPRやCore再ビルドを必要としない。現段階ではCoreのruntime・SDK・インストールコマンドがないため、以下は設計手順。公開カタログは任意。

## 具体的な組み込みパターン
| やりたいこと | P0構成 | Core承認/制約 |
|---|---|---|
| 公式技術文書だけを重視する | source/profile/approved rank preset | 既存adapterから選択、source許諾とpolicy別審査 |
| 学術・公開OSS調査 | 学術文書/公開repositoryのsourceを組合せるoperator profile | arxiv/openalex/github等が現行候補。実際の対応adapter ID・許諾・規約・性能はunknown |
| 公開脆弱性advisoryと機密ローカル依存の照合 | 承認済みadvisoryのmetadataとCore内の認可されたローカルworkspace | ローカル機密を外部queryに含めない。検証状態、版、根拠、修正/安全な回帰テスト候補を表示 |
| 独自公開資料の読み取り | 審査済みCore adapterとsource設定の組合せ | P0の任意URL/通信先/認証ヘッダは不可。未対応adapterはCore別Change候補 |
| 独自アルゴリズム・変換 | P1の型付き隔離worker | PoC、IPC conformance、実効隔離・最小権限が必要。新規ネットワークプロトコルや任意通信は別審査 |

拡張の利用者がプロフィールを作成する時、複数の第三者packageや公式packageを選んで組合せられる。作者が配布する個別Profileは自分のbundle内のsourceに限定し、横断する選択はoperatorがCoreの有効なlockへ明示的に結び付ける。単一packageのバージョン違い・同名IDの曖昧解決を許容しない。ユーザーの評価済みrank presetの選択以外でランキングの自動合成を行わない。任意source unavailableはpartial/必須不成立はactivate拒否、全source unavailableは正常0結果と区別する。

## A. 作者の準備
1. 自分のrepositoryでpublisher.nameを決め、source/profileの目的・対象外・license・対応Coreとschema/contract版を公開する。
2. [Core draft schema](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/contracts/p0-draft.schema.json) の$defsで各ファイルの形状を検査する。[fixture](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/contracts/p0-fixtures.json) はsyntheticで非インストール可能。既存adapter IDを指定しても権限を得ない。
3. sourceのcanonical authorityは情報源を説明するメタデータ、実際の通信先はCore adapterとoperator policyが固定。permission_status=unknownの作者宣言は承認されていないことを表す。機械取得許諾/保持/開示の根拠を提示する。
4. manifest/fileIndexと全payloadを固定し、正式署名形式承認後に発行者identityに結合したartifactを公開する。実装前には、架空のsignature/digestを「検証合格」や実bundleとして公開しない。
5. schema shape / semantic-negative / security / compatibility / qualityの結果を分け、合格した範囲、使用したCore commit、schema/fixture digest、OS/feature、未検証項目をreportに記録する。
6. コア互換変更時は既存版を上書きせず新リリース。旧契約が未対応ならoperatorへupgrade/rollback可否、移行diffを案内。署名失効時は直ちに撤回通知し、危険版へrollbackしない。

## B. 利用者の導入と利用（仮称、未実装）
| 操作者 | 行為 | 期待される状態 |
|---|---|---|
| 作者 | 署名付き固定bundleを公開 | 利用者にはまだ権限なし |
| 利用者 | inspect / verify | schema/署名/版/要求権限/許諾案を確認、dry-run |
| 利用者 | install --file | installed-disabled。実行も通信もしない |
| 利用者 | grant / enable | source/operation/期限/資源ごとに承認、Core判定 |
| 利用者 | profiles validate | 参照lock・有効source・budget・rank・未許可部分を表示 |
| 利用者 | profile付きinstance起動 | 既存統合search条件を満たす場合のみ専門検索 |
| AIクライアント | 対象MCP instanceの既存search利用 | 同じschemaで型付き根拠、partial/unavailableを区別 |
| 利用者 | doctor / disable / revoke | 明示診断・次世代切替・許されないref遮断 |

Claude Code/OpenCode等の設定イメージ: 通常SearchSpoolと専門profileの2つを別名instanceとして登録、AIクライアントがoperatorの選んだ接続先を用いる。現行CoreのSetupはOpenCode/Claudeの設定snippet生成機能があるが、profile引数や新CLIは未実装。特定クライアントの現行設定形式/動作は未検証、実行可能設定例としては提供しない。選択したinstanceが利用条件（local-search/workspace等）を満たさない場合は診断し通常Webへ黙って切り替えない。Web専用での専門検索入口はCoreの別Changeの検討対象。

## C. コントラクトの同期
Coreのみがschemaとfixtureの正本。draft契約0.1.0はexact版、以下のbyte SHA-256で次のレビューの入力を固定（実装・正式公開の承認ではない）。
- schema: b04e06fdb0573006a5f16802320f3a297e69bd302cbcd015cbe42b071a8c0b7e
- fixtures: 606af5387c4a1e121cfc3eeed2fc2893d2c2a6ec79afcff984a45984f97046d0
- Core commit: 3d093428fb970bdec251f5289d8b7447f7673d1d
Core側のschema改訂は双方PRでreviewし、変更差分・fixture再実行・互換表を提出。作者の独自schemaでCoreの権限範囲を広げない。P0 shape testは19件期待一致、semantic/trust/runtime/MCP実動作は未検証。既存IFの将来worker部分はP0互換のため未実装と明示。

**Digest 実検証（2026-12-31）**: Core commit `3d093428` の raw ファイルを `curl -sL <raw.githubusercontent.com URL> | shasum -a 256` で取得・計算し、上記 schema/fixtures の SHA-256 値と字节一致を確認済み。OpenSpec CLI strict は npm offline cache 不足 (ENOTCACHED) のため未実行。

## D. 作者向けdiagnosticsと問い合わせ
エラーにはredacted error kind、package id/version、profile id、operation、短い修正案を提示する。例: INCOMPATIBLE → Core対応版を確認、DENIED → operatorのgrantとsource許諾を確認、POLICY_REVOKED → 停止・撤回通知、SOURCE_UNAVAILABLE → approved sourceの状態確認、INVALID_EVIDENCE → fixtureを確認。secret/token/query全文/生本文の報告は要求しない。Coreのバグ報告はCore repo、bundleの内容/許諾/ライセンスは作者repo、公式catalogのmetadataはExtensions repoへ。連携誤りが疑われる場合は両PRに同じschema version/fixture digestを示して報告する。

## E. 設定の更新、開発支援、配布
[SDK](developer-sdk.md) の synthetic 検証・diagnostics と [operator 設定](operator-configuration.md) の dry-run/expected generation/共有予算/復元を併用する。許諾・根拠・撤回・配布の責務は [ライフサイクル](data-and-release-lifecycle.md)。すべて設計候補、実行可能CLIや自動取得ではない。
