# 利用者の設定・複数インスタンス管理（設計）

正本: [Core 設定と移行](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/configuration-and-migration.md)、[共有状態と協調](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/shared-state-and-coordination.md)。P0a の作者 schema 0.1.0 は変更しない。operator の設定は別物。CLI 名・画面表示は未実装の案。

## 1. 自分でカスタマイズできるもの
| 対象 | 例（架空） | ルール |
|---|---|---|
| source | 公式文書Aと論文情報Bを選択 | 両者の承認済み source ID と固定 lock を選択 |
| language/freshness | ja、30日以内 | Core/source policy の範囲内（30日は説明用） |
| 結果件数/時間 | 10件、より短い deadline | 既存上限を超えず query で更に削減 |
| rank | 既存 approved preset の選択 | 二つの preset を暗黙合成しない |
| optional stage | 将来の extractor/annotator を選択 | P1/次版 point 審査済みの型のみ |
| 権限/通信/保持 | operator で許諾を確認 | profile の上書きでは変更しない |

missing/null/empty の意味を区別。作者の default は Core が承認済み merge 規則で解決し、未知 key や任意 config schema は P0a 不可。future point config には型、単位、range、required/default、merge class、変更影響の versioned descriptor が必要。設定のエラーがある場合に無制限を選択しない。設定 export/diagnostics に秘密や raw ref を含めない。

## 2. 操作順
1. package/version/署名/digest を確認し installed-disabled で登録。
2. author の source policy/必要資源を確認、operator が scope/expiry/limit を承認。
3. profile の固定 lock/source/rank と必要/任意条件を選び validate。effective config、許可/拒否理由と generation、予算を確認。
4. redacted diff (source/permission/budget/restart/reindex) を承認し expected generation を伴う apply。競合で stale なら再 validate。worker/通信を実行しない dry-run と commit を分離。
5. operator が同一 OS 利用者・同一ホストで使用する instance を登録。P0a は既存統合 search 条件が必須。P0b の独立入口は別 Change の候補。
6. status/doctor で instance、active generation、shared budget、partial/unavailable、失効・cleanup を確認。停止/rollback は current policy を再確認する。

## 3. 複数の MCP クライアント
Claude Code と OpenCode の各々で別 profile instance を利用しても、同一 operator の拡張に使える host/provider/source の枠が増えない。二つの instance が同じ共有上限を要求した場合、一方が待つ又は limit 診断となる。共有 store が使えない時は独立に再作成せず該当拡張を停止。従来 Web-only を影響させない。既存 Web budget と接続できなければ安全な分割が承認されるまで該当利用不可（Core PoCで確認）。

## 4. トラブル対応
| 事象 | 期待する診断と対応 |
|---|---|
| conflict/stale generation | 現在の実効構成を再取得、diff を再承認 |
| LIMIT_EXCEEDED/DEADLINE | 一部 source/stage の無効化又は予算内の設定に縮小 |
| unknown dispatch / stale lease | 結果・容量を不正復活させず、operator が安全な状態を確認 |
| policy revoke | 新しい dispatch/公開決定を遮断、旧 ref 不可、cleanup 状況を確認 |
| restore/schema mismatch | 保護された状態で再検証。旧失効、消費済み予算を戻さない |

同一 user/host の信頼境界、外部 telemetry 無効、リモート協調や複数 OS user は別ADR。これらは UI/CLI 実装・運用計測前の設計値。
