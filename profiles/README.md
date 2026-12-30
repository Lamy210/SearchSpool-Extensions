# Search profiles

宣言的な用途別構成案。プロファイルは**権限を付与しない**。一般検索・開発者・学術・セキュリティ研究を想定。既存Coreの認可、ネットワークポリシー、予算内でsource/backendを選択する。各profileの実行構文は後続schema確定後に定義する。

## 想定プロファイル（すべて設計・未実装、sourceはoperator承認が必要）
| profile | 何を検索するか | 期待出力 | 拡張による設定 |
|---|---|---|---|
| general | 通常の公式Web文書/許可済み文書 | 既存検索結果 | language・freshness・source選択 |
| developer | 公式API文書、OSS repository/公開package metadata、ローカルコード | 版・ファイル・根拠 | 公式文書優先・対象version指定 |
| academic | 公開論文・技術レポート | DOI等の書誌情報、引用、版 | 学術source/freshness/言語 |
| security-research | 公開防御研究・技術誌・許諾済みadvisory | 検証状態・弱点・対策・回帰テスト案 | 根拠/版/一次情報優先 |
| threat-intelligence | 明示許諾済みCTI/公開advisoryのメタデータ | 観測時刻、出典、影響対象、修正・検知候補 | freshness・出典階層/保持制約 |
| public-onion-research (reserved) | 現行ADRで許されるもの以外は無効 | 未対応 | 自動取得は別ADR/許諾/隔離審査を要する |

プロファイルはCoreの既存policy内でのみ組み合わせる。同名profileの優先順位を暗黙決定せず、完全修飾IDと固定lockによって選択する。profileを自作して任意のsourceを追加する場合も、既存adapter・source登録・operator許諾、schema適合、署名/版を確認する。複数profileの混合は明示構成でsource集合と予算を確認し、各sourceの個別policyは弱めない。[利用ガイド](../docs/integration.md)を参照。
