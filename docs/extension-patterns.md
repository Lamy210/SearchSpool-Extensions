# 拡張設計パターンと自由度（設計・作者/利用者向け）

これは未実装の設計。正本は Core の [拡張ポイントと SPI](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/extension-spi.md)、[合成と制約](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/composition-and-limits.md)。既存 [0.1.0 author schema](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/contracts/README.md) を上書きしない。追加 IF/point は個別承認されるまで利用不可。

## 1. 何を作りたいかで選ぶ
| 目的 | 適した作り方 | 再ビルド/審査 |
|---|---|---|
| 既存対応の公開公式情報源や専門 profile を追加 | P0a: 宣言 source/profile + approved adapter、rank preset | 対応契約内なら Core 再ビルド不要（設計目標）。source 許諾・署名・operator 承認は必要 |
| 複数の作者の資料を横断検索 | P0a: operator が固定 lock と source を選ぶ | 作者の bundle を改変しない。重複/未対応を dry-run |
| 別形式の純粋な抽出や注釈 | P1: typed worker (extractor/analyzer) | 隔離・版・上限・品質の point 別 PoC |
| 新しい検索方式 | P1: provider candidate + approved broker | 新しい通信先/プロトコルが必要な場合は Core 独立 Change。任意 URL/直接通信なし |
| 独自 filter/rerank/metadata | 次版 SPI 候補: bounded hint | 個別 point/IDL/評価を承認後。必須 policy/出典は変更不可 |
| 独自モデル・embedding | 承認済み model registry と R04/R05/R08 を利用する候補 | 重量 runtime を Core の既定依存に追加しない |
| 独自の見せ方 | P1 format hint 候補 | disclosure 後の view のみ、新 MCP tool/prompt/自由な schema は不可 |
| 評価指標を追加 | P1 offline evaluator | 許諾済み固定 corpus で独立評価、rank 自動変更なし |
| WASI/remote | P2 比較候補 | 別 ADR、隔離/費用・通信/互換 PoC。初期導入に不要 |

## 2. 作者が理解するデザインパターン
- **Ports & Adapters**: Core の公開 SPI に合わせたデータ/機能を提供する。内部 DB・Rust の変更を追い続けない。
- **Strategy**: 目的ごとに利用可能な provider/transform/rank preset を選ぶ。選ばれなければ実行されない。
- **Registry / Factory**: manifest が capability/版/設定の候補を宣言し、Host が互換・権限を検査して実体を解決する。
- **Pipeline**: 固定の stage 間で型付きデータを交換する。他作者の機能を直接呼ばず Host が合成する。
- **Decorator / Policy Gate**: 追加 filter は絞り込みだけ。Core gate は拡張や profile から除去不可。
- **Snapshot**: package/設定/権限/plan 版を固定。切替途中の混線を防ぐ。
- **Observer**: 将来の計測のみ、redacted aggregate を受け取る候補。自動検索や tool 実行を開始しない。

比較根拠: [VS Code](https://code.visualstudio.com/api/get-started/extension-anatomy)、[Eclipse](https://help.eclipse.org/latest/topic/org.eclipse.platform.doc.isv/guide/runtime_model.htm)、[OSGi Resolver](https://docs.osgi.org/specification/osgi.core/7.0.0/service.resolver.html)、[WASI](https://wasi.dev/)（公式資料確認 2026-12-30）。参照する設計上の考え方のみであり、SDK や runtime を取り込む決定ではない。

## 3. 作者/利用者/Host の自由度
| 変更対象 | 作者 | 利用者(operator) | Core |
|---|---|---|---|
| source/profile/rank | 自己 namespace で提案 | 複数 bundle から有効なものを選択、明示 rank | registry・許可・評価を確定 |
| 新しい stage/型 | point 追加を提案 | 対応版の既知 slot のみ選択 | 公開 point と IDL の審査 |
| 順序/必須・任意 | 互換型・条件を宣言 | 既知 node/edge のみ選択 (次版) | DAG/競合/上限/順序を解決 |
| リソース | 必要量と上限を申告 | caps を設定・削減 | 硬い ceiling、計測、全枝 reservation |
| 取得・保存・開示・通信 | 許諾の根拠を提示、制限を狭める | 明示的承認、停止 | ADR と実効 grant/policy を強制 |
| 任意ツール・FS・ネットワーク・shell | 不可 | 拡張設定で解禁不可 | 既存境界、新能力は独立 Change |

## 4. 合成例 (synthetic、非実行)
- 公式文書パック A と学術メタデータパック B: P0a operator が承認済み source を選択し既存 preset 一つを採用。A/B を同時導入しても作者は互いのファイルや権限を参照しない。
- 追加 extractor C と annotation D を利用: P1 で承認後、固定 typed slot のみ選べる。C が必須なら失敗時その依存 plan は unavailable。D が optional なら partial と理由、Core 根拠は保持する。
- 独自 rank E と F: 暗黙マージせず operator が一つの許可済み preset/hint を選択（次版候補）。評価未達を既定採用しない。
- ローカル workspace がない公開資料調査: 既存 P0a は未対応を診断する。[P0b 候補](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/profile-search-option.md) は Core が別 Change で承認した場合だけ利用可能。新しい tool を作者が作ることは不可。**P0b とは**: workspace 非依存の公開資料検索入口。既存 MCP search tool の parameter 拡張または専用 tool として、profile 指定のみで公開 source を検索する固定入口の候補。

## 5. 新しい point を提案する手順
既存 point で解決できない問題を説明 → 入出力/許可/非目標/availability/資源/失敗と merge 規則を固定 → Core と Extensions に同じ change proposal → 正負 fixture/旧版回帰/独立安全評価 → Core contract 版・固定 schema digest 公開 → 作者が該当版を参照した bundle を配布。旧版 author schema に任意 field を足したり、shell/任意ネットワークで代用しない。利便性のために権限を拡張することは採用理由にならない。
