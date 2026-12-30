# 第三者パッケージ・配布とライフサイクル（設計）

## 形態
| 種類 | 配布対象 | 利用可能段階 |
|---|---|---|
| 公式 | SearchSpool-Extensionsでreviewされたbundle | P0以降 |
| 第三者 | 作者の独立GitHub/任意配布リポジトリの固定release bundle | P0以降（同じ署名/承認） |
| ローカル | 利用者が作成し、自ら信頼する鍵で署名したbundle | P0以降 |
| worker | platform-targeted executable bundle | P1、隔離実証後のみ |
| 公開marketplace/auto update | 検証済みmetadata/配布基盤 | 将来別ADR、P0必須でない |

P0ではローカルファイルを手動で取り込む。公開カタログはmetadata検索のみに留める。第三者が公式リポジトリにPRを作らなくても利用できる。official/verified/reviewed/self-published/revokedは別ステータス。公式掲載、download数、星、署名、reviewは安全性や利用権限の保証ではない。

## Package layout（論理構造、形式詳細はCore IF承認後）
| path | 目的 |
|---|---|
| manifest.json | publisher.name、version、schema/contract/Core範囲、entry_kind、capabilities/grants、source refs、license、files_index_digest |
| files-index.json | 全payloadのrelative path/size/SHA-256。署名対象manifestはindex外 |
| signatures/ | detached envelope。manifest bytesとpayload indexを拘束する信頼identity。方式はPoCで確定 |
| profiles/ | 検索構成（許可範囲のみ） |
| sources/ | 情報源ポリシー提案（operatorが別に承認） |
| config/ (次版候補) | approved config schema/canned adapter参照案。P0a 0.1.0 は config_schema_ref/任意 config schema 未対応、script不可 |
| fixtures/ | synthetic/許諾済み正負判定および期待結果 |
| README、LICENSE、CHANGELOG、SECURITY | 利用手順・責任者、条件・既知制約・変更・報告先 |

サンプルID example.docs-public は説明用。配布版は不変。Core lockがbundle hashを保持し、発行者identityと組み合わせてnamespaceを検証。aliasesはローカル表示のみ、正規IDを上書きしない。P0 package dependencyは空（任意追加依存/循環/自動取得禁止）。rankやprofile同士の参照は固定lockで解決。危険なrelative path、symlink、巨大archive、未知型、署名不一致を拒否し前の状態を保つ。

## 手動導入 & 審査
作者がschema/fixture/利用条件/更新履歴/署名を作成 → immutable release bundle → operatorが明示取得 → Core staged validation → installed-disabled → 権限確認 → enabled。Coreにpublisher trust rootを別操作で明示登録する。未確認鍵・不明issuer・署名検証不能を拒否。署名候補は [Sigstore](https://docs.sigstore.dev/cosign/verifying/verify/) または明示信頼鍵。offline検証と信頼ルート、鍵更新、破損復旧、依存/MSRVは未検証。正式方式はCoreとのPoC合意後に一つ以上の対応方式を仕様化する（独自暗号の実装は避ける）。

## Catalog metadata（案）
id, publisher_identity, version, contract_version, core_range, artifact_url, artifact_digest, manifest_digest, license, category, requested_capabilities, source_policy_summary, reviewed_at, review_scope, compatibility_report, maintainers, security_contact, revocation_status。URLをカタログから取得してもartifactを自動ダウンロード・有効化しない。公式審査はschema・fixture・権限・ライセンス・署名・既知問題を人間が確認し、review範囲を記録する。危険権限や不審な出典、同一ID衝突を拒否し、撤回情報は期限/根拠と共に公開。公開catalogの自動連携は [TUF security](https://theupdateframework.io/docs/security/) 等のrollback/freeze対策、trust root、metadata署名/期限を独立設計後。

## 更新・停止
- 版・digest・capability・source/保持条件の差分を表示して再承認する。権限を新版へ自動持ち越ししない。新bundleが失敗すれば旧承認済みsnapshot作動（旧版が失効していれば停止）。
- disable/revoke: 呼び出し停止、in-flight cancel、失効したref/索引アクセス遮断。取得申請・記録・集約統計は保持ポリシーに従って処理。
- rollback: 明示操作で、失効していない署名検証済み版のみ再承認。removeは当該設定・lock・許可の整理、データの保持/削除を個別確認。
- catalog/署名サービス障害は既存lockの許可範囲で縮退。ただし新規導入や再確認の必須条件を満たさない場合は拒否。
- 配布基盤や有償リポジトリ、オンデマンドVPSは初期の必須コストではない。署名/CI/パッケージ容量、人手レビュー、将来のmetadata更新運用は測定・見積もりが必要。

## 開発者の成果物・供給網
[SDK](developer-sdk.md) と [データ/配布ライフサイクル](data-and-release-lifecycle.md) に conformance report、fixed version/digest、対応版、SBOM/provenance の P1 ゲート、将来更新の独立審査を追加。P0a は手動 local bundle のまま、旧 schema/digest を変更しない。
