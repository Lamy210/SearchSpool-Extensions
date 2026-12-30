# セキュリティ方針（設計案）

SearchSpool-Extensionsは拡張の宣言・資料を保持するが、Coreの権限強制を代替しない。

## 脅威と制御
| 脅威 | 制御 | 検証 |
|---|---|---|
| pluginが認可外のURLに接続 | Core-managed transport、送信前grant判定 | 偽workerで直接通信・DNS漏洩検査 |
| Prompt injection | 原文はuntrusted、権限ある操作を実行しない | 悪性HTML fixture |
| 権限昇格 | manifestの最小権限、unknown拒否 | profile切替・capability偽装 |
| 情報源の許諾変更 | source政策の再評価、索引の失効 | revoked ref/TTL |
| Pluginの供給網 | 固定版・digest、署名方式はPoC前提 | 改ざんmanifest |
| DoS | CPU/RAM/disk/time budget、queue bounded | 巨大入力・worker crash |
| 機密情報の外部送信 | local-only default、機密canary、監査 | ネットワーク0の試験 |
| Tor通信漏洩 | SOCKS5H、fail-closed、直結禁止 | Tor停止・redirect |
| クロスホスト認可漏洩 | 初期スコープ外。リモートは新ADR | local-only回帰 |

## 取得ポリシー
- 公開されていても利用条件・著作権・robots・レート制限を確認する。
- Ahmiaなどの検索サービスの無許可スクレイピングをしない。
- 流出資格情報・個人情報・マルウェア実行バイナリの収集を標準機能に含めない。
- ファイル、macro、埋め込みscriptを実行しない。
- 禁止・未確認事項を回避する目的でTor/別IPへ切り替えない。

## 未検証
gVisor/WASM/VMの隔離性能、各データセットのライセンス、Tor実機の成功経路、ソース単位の許諾・費用、運用SLOは未検証。

## 第三者向け追加対策
署名はidentityと全payloadを拘束する。カタログ掲載は実行許可でない。publisher namespace衝突、unsafe archive、unknown schema/capability/issuer、改ざん/失効は拒否。operator権限を版・digest・scope・source・期限に結合し、更新で再承認。disable/revoke時はin-flight失効とref/索引遮断をCoreで実行。宣言型は任意コード・任意URLを含まず、workerは実効隔離とread-only brokerのみに制限。署名/更新方式の比較とrelease運用は [package-distribution.md](package-distribution.md)、既知の拒否fixtureは [conformance.md](conformance.md)。

## 運用とデータ失効
Core [共有状態](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/shared-state-and-coordination.md) による同一 host/OS user の grant/revocation/reservation と [根拠ライフサイクル](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/evidence-lifecycle-and-quality.md) の logical tombstone → cleanup を適用。古い backup 復元で許可や消費済み予算を復活させない。診断は許可リストの redacted fields のみ、外部 telemetry は既定無効。初期手動配布、Onion 自動検索非対応/許諾条件は変更しない。
