# Design: 言語サポートマトリクス + wrapper 昇格ポリシー

## 1. 言語サポートマトリクス（P0 時点）

| 言語 | P0 (declarative) | P1 (worker) | P2 (WASM) | 公式 wrapper | 備考 |
|---|---|---|---|---|---|
| TypeScript | ✅ 完全対応 | ⏳ Core プロトコル依存 | ❓ 未定 | ❌ 需要待ち | ajv で即座に検証可能 |
| Python | ✅ 完全対応 | ⏳ Core プロトコル依存 | ❓ 未定 | ❌ 需要待ち | jsonschema/pydantic で即座に検証可能 |
| Rust | ✅ 完全対応 | ⏳ Core プロトコル依存 | ✅ WIT/WASI first-class | ❌ 需要待ち | jsonschema-rs で即座に検証可能 |
| Go | ✅ 完全対応 | ⏳ Core プロトコル依存 | ⚠️ TinyGo 限定 | ❌ 需要待ち | santhosh-tekuri で即座に検証可能 |
| Java | ✅ 完全対応 | ⏳ Core プロトコル依存 | ❌ 困難 | ❌ 需要待ち | networknt で即座に検証可能 |

**重要**: P0 は language-neutral。どの言語の作者も、既存の成熟バリデータで即座に拡張を作成・検証できる。ボトルネックは SDK ではなく、Core の P1 プロトコル選定。

## 2. 公式 / コミュニティ区分

| 区分 | 条件 | 配布元 | 保守責任 |
|---|---|---|---|
| **公式 wrapper** | ① 需要証拠 ≥2件 ② conformance 合格 ③ 保守コミット割り当て | SearchSpool-Extensions org | Lamy210 + 指名メンテナー |
| **コミュニティ wrapper** | ① conformance 合格 | 作者の個人リポジトリ | 作者 |
| **Language-neutral（SDK なし）** | なし | なし（Core schema 直接使用） | Core |

## 3. Wrapper 昇格ポリシー

### 3.1 昇格条件（コミュニティ → 公式）

| 条件 | 証拠 | 承認者 |
|---|---|---|
| **需要証拠** | 実ドラフト/要望 ≥2件（Issue/Discussion/PR） | 人間 |
| **Conformance 合格** | Conformance スイートで 19/19 PASS | 機械検証 |
| **保守コミット** | ≥1名のメンテナー割り当て | 人間 |
| **ドキュメント** | README + API リファレンス + サンプル | レビュー |
| **ライセンス互換** | Apache-2.0 or MIT | 機械検証 |

### 3.2 降格条件（公式 → コミュニティ）

- 6ヶ月間メンテナー不在
- Conformance 不合格が30日以上継続
- セキュリティ脆弱性の未対応

## 4. 需要測定方法

| ソース | カウント方法 | 重み |
|---|---|---|
| GitHub Issue（`wrapper-request` ラベル） | Issue 数 | 1 |
| GitHub Discussion（`show-and-tell`） | スレッド数 | 1 |
| PR（ドラフト提出） | PR 数 | 2（実装意思あり） |
| Paperclip 課題 | 課題数 | 2 |

**閾値**: 合計 ≥2 で昇格検討開始。

## 5. 意思決定ポイント

| ID | 判断事項 | 選択肢 | 推奨 |
|---|---|---|---|
| D3 | 公式 wrapper 昇格の閾値 | ≥1件 / **≥2件** / ≥5件 | **≥2件**（過剰投資を防ぎつつ、実需要に対応） |

## 6. 反証条件

- 特定言語の作者需要が 6ヶ月ゼロ → その言語の公式 wrapper 計画を凍結。
- コミュニティ wrapper が公式相当の品質に到達 → 昇格を検討。
