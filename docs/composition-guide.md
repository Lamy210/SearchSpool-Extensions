# カスタマイズ・制限・診断ガイド（設計のみ）

## 1. 操作と合成契約

P0a（既存設定型）で operator が利用できる予定の調整は承認済み source の集合・言語・freshness・rank preset・budget の絞込。作者 profile は自己 package だけを参照する。P1 を承認した場合に限り [Core constrained DAG](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/composition-and-limits.md) の許容 stage を組み合わせる（同文書は合成・上限・解決規則を規定し、個々の point の型・入出力は [Core SPI](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/extension-spi.md) が正本）。以下は設計例で、現行 schema に新 field を追加することを意味しない。

| step | 操作・確認 | 合格条件 |
|---|---|---|
| 1 | author bundle の目的/point/版/必要資源、許諾/非依存範囲を確認 | 対応する Core contract/feature が存在 |
| 2 | install/verify/grant/enable（既存設計の仮称） | 署名/固定 digest・権限・期限を確認、未承認 disabled |
| 3 | operator profile を作成 | 明示 package/source/必須・任意、単一 rank preset |
| 4 | profiles validate（仮称） | effective plan、競合、使用不能部分、上限、実効権限、固定 digest 表示 |
| 5 | instance を選択 | P0a 統合検索利用条件、P0b 未承認なら利用不可。選択した scope のみ |
| 6 | doctor / disable（仮称） | partial/unavailable/complete（0件含む）を判別、失効旧結果遮断 |

## 2. 制限の意味 (Core 正本を参照)
各作者の max は使用権を意味しない。hard ceiling ∩ operator grant/source ∩ profile/contribution ∩ query で決定する。複数パックに各100の予算を申告させても host/request の共有上限以上は使えない。request 全体の quota を分割 reservation する。期限切れ・取消・失効でも後続処理を続けない。

| limit | 作者が公開する内容 | 利用者の変更範囲 |
|---|---|---|
| 入出力/IPC | schema digest、最大本文/件数/byte、必要形式 | 上限内で削減。完全な本文・任意 field の出力不可 |
| 実行時間/並列 | 想定時間、CPU/RSS/queue 根拠、対応OS (未実測はunknown) | Host の deadline/同時数を割り増さない |
| 情報源 | source ID、許諾/出典、保持期限、rate/取得・開示条件 | 不許可 source を有効化しない |
| コスト | 必須/任意API 有無、課金単位、測定条件 | 予算が不明な有料処理は実行しない |
| cache/保存 | 必要容量、保持/破棄の根拠 | 既存 index 正本と quota の範囲だけ |
| 構成 | input/output schema、cardinality、required/optional、compatibility | cycle/型の不一致・優先権衝突を解消する |

目安（Core 設計仮値、実測なし）: 既存 0.1.0 構造上限 50 results/1MiB/30s、64 sources、256 file entries。次版候補は optional nodes 最大8、contribution 最大16、fan-out 4、request 全体の利用 source 最大8、host optional stage 同時2、有限 queue 32。実運用はより小さい Core/許諾/操作上限が優先。これを実績や SLA と表示しない。既定 mandatory API ¥0、追加 worker/review/CI の費用は unknown。

## 3. 第三者作者の対応表
| redacted diagnostic | 作者/利用者の対応 |
|---|---|
| INCOMPATIBLE | contract/schema/point 版と feature を確認、対応 bundle を選ぶ |
| DENIED | operator の grant/source/用途を確認。制限回避を提案しない |
| LIMIT_EXCEEDED / DEADLINE | 小さい profile や候補数を選ぶ、optional を無効化する |
| INVALID_EVIDENCE | synthetic fixture で型/ref/出典提案を確認、Core正本を変更しない |
| WORKER_FAILED / SOURCE_UNAVAILABLE | optional なら部分結果、必須なら unavailable とする |
| POLICY_REVOKED / QUARANTINED | 対象を止め撤回・版差分・再承認の案内。失効版へ戻らない |

報告には point/package/contract version、plan digest の表示可能な情報、失敗数と再現 fixture を含める。秘密、本文、query 全文、raw internal ref は不要。計測は stage off/on、同一 corpus/host/条件、全失敗含む。独立した評価を通るまで optional point を推薦しない。

## 4. 次版の互換性
P0a の fixed schema に contribution/pipeline fields を足さない。新しいポイントは Core IDL/digest/fixture/compatibility 表の発行が前提。unknown mandatory は選択不可、unknown optional は明示 inactive。作者 SDK は schema からの任意 wrapper に限定し、公式と非公式に差を作らない。P0b は [独立入口候補](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/profile-search-option.md) の審査を通過するまでは未対応と表示する。P0b は workspace 非依存の公開検索入口（既存 MCP tool の parameter 拡張または別 tool）で、Core 側の独立承認が条件。

## 5. 複数インスタンスの共有予算
[operator 設定](operator-configuration.md) と [Core協調契約](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/shared-state-and-coordination.md) に従う。各プロセスで quota を複製せず、generation/lease/reservation/失効の正本を共有。未確認 dispatch の費用や concurrency slot を勝手に回収しない。
