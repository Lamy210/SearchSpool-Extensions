# 拡張のデータ・評価・配布ライフサイクル（未実装）

Core 正本: [根拠ライフサイクル](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/evidence-lifecycle-and-quality.md)、[SDK・供給網](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/sdk-and-release-contract.md)。本書は作者/配布者の責務。認可・通信・データ削除・索引の正本は Core。作者に任意取得や権限を与えない。

## 1. 情報源と派生データ
作者が公開する source proposal は利用条件・ライセンス・公開/取得/保持/開示の許諾根拠、更新日/見直し条件、出典型、approved adapter operation、freshness の候補と必要最小限の資源。unknown は unknown のまま、許諾済みと自己宣言できない。許諾された資料/fixture のみ、Onion 自動検索・任意 crawler/URL/直接通信・資格情報の収集は対象外。

| データ | 作者の報告 | Core の責務 |
|---|---|---|
| source proposal | source id、根拠、terms/review date、制約 | 独立承認・policy revision |
| evidence | bounded typed candidate/metadata、source reference | actual fetch provenance/revision/hash、認可、表示/保持 |
| transformed evidence | parent ref、point/version、設定、limitations | parent の許諾交差、Core-issued ref、派生経路 |
| evaluation | 固定許諾 corpus、独立データ、測定条件 | 評価結果の検査、ranking の明示採否 |
| withdrawal | revocation scope/version、理由、通知 | 新規アクセス遮断、キャッシュ/索引/派生の cleanup |

freshness と permission expiry は別。古いが閲覧可能な場合のみラベル付き結果、失効は表示不可。論理遮断→物理 cleanup の順。pending を削除完了と表示しない、既に外部クライアントへ公開された bytes の削除は保証しない。作者自身の corpus/report にも許諾/削除条件を守る。

## 2. 独立評価と安全な防御利用
評価は同一 corpus/環境/入力/制限、stage on/off の差分、全失敗含む。開発用/held-out test を分け、複製出典を独立根拠と数えない。一般・学術・コード・公開セキュリティ資料は profile 別に nDCG/hit@k、根拠/版一致率、鮮度、根拠なし断定、偏り、partial/unavailable、byte/token/CPU/RSS/disk/費用を計測。80 query の既存候補と thresholds は未実測・承認前。防御コーディング用途は、許諾済み資料に基づく影響版・条件・弱点分類・対策/安全な回帰テスト候補と unknown を提供し、エージェントが明示許可下で検証する。拡張はコード編集、攻撃実行/再現手順提供、機密 workspace の外部送信、自動適用を行わない。

## 3. 配布の段階
| 段階 | 必要な成果物 | 非目標 |
|---|---|---|
| P0a local/third-party bundle | 固定 version/digest、署名、manifest/index、許諾/ライセンス、compat matrix、conformance report、README/SECURITY/CHANGELOG、撤回窓口 | 自動 download/update/enable、必須有償サービス |
| P1 executable worker (承認後) | さらに対応 OS/target、SBOM/依存、build provenance、隔離/権限/性能の独立 gate | 署名だけで実行許可、native load |
| P2 metadata catalog/marketplace（別審査） | owner/contact、artifact metadata、review scope、compat/withdrawal/expiry、署名された更新メタデータ候補 | 無条件自動インストール、評判で信頼判定、リモート認可伝播 |

署名・SBOM・provenance は安全性/取得許諾の保証ではない。SLSA/TUF は検証可能な供給網と将来の更新対策の参考で、認証レベル/対応の主張はしない。operator が独立に signer identity、artifact、期限、source/grants を承認する。作者が status を reviewed/supported と自己認定して Core gate を省略しない。撤回は version/digest/scope と根拠を明示し、offline 時の再確認不能を区別。旧版 support は実際に test 済みの matrix で公表、互換を推測しない。作者の CI/署名費・配布 storage/人手 review/市場運営の費用は未測定、初期は既存ホスト利用と手動配布で mandatory API ¥0 目標。
