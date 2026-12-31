# Proposal: 言語サポートマトリクス + wrapper 昇格ポリシー

## 背景

`docs/developer-sdk.md` §2 は SDK 段階を定義するが、言語別の対応状況・対応条件・公式/コミュニティ区分は明文化されていない。作者が来たときに一貫した回答ができない。

## 目的

1. 各言語 × 各段階（P0/P1/P2）の対応状況を明示する。
2. 公式 wrapper の昇格条件（需要証拠 + conformance 合格 + 保守コミット）を定義する。
3. Go/Java が SDK なしで P0 完全対応であることを明文化する。

## 対象外

- 実際の wrapper 実装（別途 Change で対応）。
- P2（WASM/Component Model）の言語対応設計。

## 成功基準

- `docs/developer-sdk.md` §2 にマトリクス表が追加されている。
- 昇格条件がレビュー通過している。

## 依存

- `extension-framework` (PR #1, commit 169cb63)
