# Tasks: 言語サポートマトリクス + wrapper 昇格ポリシー

## Dependencies

- `extension-framework` (PR #1, commit 169cb63) — ✅ merged

## タスク一覧

### T1: 言語サポートマトリクス作成（2h）

- [ ] T1.1 `docs/developer-sdk.md` §2 を拡張
- [ ] T1.2 5言語 × P0/P1/P2 の対応表を追加
- [ ] T1.3 各言語の推奨バリデータを明記
- **完了条件**: マトリクス表がレビュー通過

### T2: Wrapper 昇格ポリシー文書化（2h）

- [ ] T2.1 `docs/wrapper-escalation-policy.md` を新規作成
- [ ] T2.2 昇格条件（需要証拠 + conformance + 保守コミット）を定義
- [ ] T2.3 降格条件を定義
- [ ] T2.4 承認フローを明記
- **完了条件**: ポリシー文書がレビュー通過

### T3: 需要測定方法の定義（1h）

- [ ] T3.1 GitHub Issue ラベル `wrapper-request` を作成
- [ ] T3.2 測定スクリプト（Issue/Discussion/PR 集計）を作成
- [ ] T3.3 閾値（≥2件）を文書化
- **完了条件**: 測定スクリプトが動作し、結果が出力される

### T4: docs/developer-sdk.md 統合（1h）

- [ ] T4.1 §2 にマトリクス表を挿入
- [ ] T4.2 `wrapper-escalation-policy.md` へのリンクを追加
- [ ] T4.3 既存の「arbitrary future candidates」記述を更新
- **完了条件**: `docs/developer-sdk.md` がレビュー通過

## 見積もり

| タスク | 時間 |
|---|---|
| T1 | 2h |
| T2 | 2h |
| T3 | 1h |
| T4 | 1h |
| **合計** | **6h** |

## 検証コマンド

```bash
# Markdown リンク検証
grep -r "\[.*\](\.\." docs/developer-sdk.md docs/wrapper-escalation-policy.md

# 相対パス確認
ls -la docs/wrapper-escalation-policy.md
```
