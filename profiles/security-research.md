# Security Research Profile — design only

## Objectives
- CWE/CAPEC/MITRE D3FEND/ATT&CK/OSV/KEV、公開技術誌・研究資料から防御コーディングに必要な根拠を発見。
- 未検証の脆弱性主張を事実と扱わず、出典・バージョン・観測時刻を保存。
- Onion資料は**オプトインかつ許諾済みの公開技術資料のみ**。現行コアの自動Onion検索は非対応であり有効化しない。

## Outputs
source, version, evidence, weakness category, conditions, mitigation, suggested regression tests, confidence.
コード変更・攻撃実行は本プロファイルの責務外。

## Evaluation
独立golden set、許諾、通信漏洩、脆弱性の根拠整合、コードへの対応付けを評価。

## 取得・分析・防御コードの連携（設計）
1. Coreがoperator選択のプロファイルと許諾済みsourceを照合。既存transportと予算で取得できる範囲に限定し、許諾不明は取得しない。
2. Evidenceを版/観測時刻/出典/保持条件と共に保持、未確認主張を区別し、複数の独立した公式/研究出典を照合する。諸情報源の人気は真偽の根拠ではない。
3. Coreの許可されたローカル依存・コード解析結果と照合。外部へのworkspace送信は不要。防御策の提案には影響する機能、前提、根拠、緩和策、安全な回帰テスト候補、未確認事項を付す。検証環境と明示承認はクライアント側の責務。
4. クライアントのコーディングエージェントが防御コードの提案を行う。拡張はコード編集・コマンド起動・権限変更を行わず、攻撃実行や再現手順を提供しない。未検証の提案は自動適用しない。

## 出典評価
一次ベンダ/公式advisory、一次研究、二次整理、未検証主張をラベル（順位ヒント）として保持。版・観測日・保守責任、根拠の独立性、利用許諾、整合/矛盾、訂正履歴を記録。unknownを信頼済みとして扱わない。評価時はsource tierごとの根拠一致率、版適合率、freshness、誤った防御提案、未検証表示の見落としを測る。プロファイル側のrank変更にはEX-09/18の承認を必要とする。

## 根拠・評価とデータ寿命
[データ/配布ライフサイクル](../docs/data-and-release-lifecycle.md) と Core の [Evidence](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/evidence-lifecycle-and-quality.md) を参照。派生資料にも元出典の許諾/expiry を適用し、失効後は cache/ref を新規公開しない。適用版・不明事項・独立根拠・防御案と安全な回帰テスト候補を分け、外部への機密送信・自動編集や実行をしない。
