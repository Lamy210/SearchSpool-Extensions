# Wrapper 昇格ポリシー（設計文書）

> **状態**: 設計のみ。実装・運用は未開始。

公式 wrapper の昇格・降格条件と需要測定方法を定義する。

## 1. 昇格条件（コミュニティ → 公式）

| 条件 | 証拠 | 承認者 |
|---|---|---|
| **需要証拠** | 実ドラフト/要望 ≥2件（Issue/Discussion/PR） | 人間 |
| **Conformance 合格** | Conformance スイートで 19/19 PASS | 機械検証 |
| **保守コミット** | ≥1名のメンテナー割り当て | 人間 |
| **ドキュメント** | README + API リファレンス + サンプル | レビュー |
| **ライセンス互換** | Apache-2.0 or MIT | 機械検証 |

### 1.1 昇格フロー

```mermaid
flowchart LR
  A[需要証拠の蓄積] --> B{閾値 ≥2件?}
  B -->|Yes| C[Conformance スイート実行]
  B -->|No| A
  C --> D{19/19 PASS?}
  D -->|Yes| E[人間レビュー]
  D -->|No| F[作者が修正]
  F --> C
  E --> G{承認?}
  G -->|Yes| H[公式 wrapper として登録]
  G -->|No| I[フィードバック]
  I --> F
```

## 2. 降格条件（公式 → コミュニティ）

- 6ヶ月間メンテナー不在
- Conformance 不合格が30日以上継続
- セキュリティ脆弱性の未対応（30日以内）

## 3. 需要測定方法

| ソース | カウント方法 | 重み |
|---|---|---|
| GitHub Issue（`wrapper-request` ラベル） | Issue 数 | 1 |
| GitHub Discussion（`show-and-tell`） | スレッド数 | 1 |
| PR（ドラフト提出） | PR 数 | 2（実装意思あり） |
| Paperclip 課題 | 課題数 | 2 |

**閾値**: 合計 ≥2 で昇格検討開始。

## 4. 意思決定ポイント

| ID | 判断事項 | 選択肢 | 推奨 |
|---|---|---|---|
| D3 | 公式 wrapper 昇格の閾値 | ≥1件 / **≥2件** / ≥5件 | **≥2件**（過剰投資を防ぎつつ、実需要に対応） |

## 5. 反証条件

- 特定言語の作者需要が 6ヶ月ゼロ → その言語の公式 wrapper 計画を凍結。
- コミュニティ wrapper が公式相当の品質に到達 → 昇格を検討。

## 6. 関連ドキュメント

- [developer-sdk.md](developer-sdk.md) §2 — 言語サポートマトリクス
- [conformance.md](conformance.md) — 適合性・認証の受入計画
- [package-distribution.md](package-distribution.md) — パッケージ配布と署名
