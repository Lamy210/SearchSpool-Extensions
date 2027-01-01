# Proposal: E1.2 Lifecycle Dry-Run & Permission Contract

## Why
E1.1 で manifest schema validation baseline が確立されたが、拡張のライフサイクル操作（install / disable / update / rollback / remove / revoke）に関する契約仕様と検証 fixture は未定義である。P0 段階ではランタイムや CLI が存在しないため、これらの操作を実装するのではなく、**将来の Core/CLI が準拠すべき契約仕様と、それを検証するための fixture・スクリプト** を先に確定する必要がある。

EX-12（明示的な権限と構成）、EX-14（ライフサイクルと更新）、EX-19（カタログと撤回）は、拡張の安全性と運用性を担保する必須要件であり、E1.3（registry）以降の実装タスクの前提となる。

## What
- ライフサイクル操作の状態遷移モデルと dry-run 出力フォーマットの仕様を定義する。
- 権限拡大更新時の承認待ち挙動、撤回/失効通知の metadata schema を規定する。
- EX-12/14/19 のシナリオに対応する検証 fixture を作成する。dry-run の `denied` / `blocked` / `pending-approval` は正当な出力なので、E1.1 の「negative = ajv が形状拒否」とは区別し、semantic-denied / semantic-blocked / semantic-pending に分類する（design.md の分類表）。
- E1.1 と同様の shape + semantic ゲート方式で fixture を自動検証するスクリプトを提供する。
- P0 の制約（language-neutral、ランタイムなし、宣言的 JSON のみ）を維持する。

## Scope
- ライフサイクル状態遷移図と dry-run 契約仕様
- 権限モデルと設定上書きの拒否ルール
- 撤回/失効 metadata の schema 拡張
- 検証 fixture と検証スクリプト
- AGENTS.md / docs/ の同期

## Out of Scope
- CLI やランタイムの実装（P1 以降）
- 実際の install / update / rollback 処理
- マルチテナントやリモートワーカーのライフサイクル
- E0.x ゲートの完了（Core 側の Host IF タスク H1.2 は参照のみ）
- 署名/暗号化の実装（EX-13 は別タスク）

## Relationship
- 依存元: E1.1 (manifest schema validation baseline)
- 依存先: E1.3 (profile/source registry), E1.4 (横断検索)
- Core 側対応: H1.2 (CLI dry-run・権限提示)
- 要件: EX-12, EX-14, EX-19

## Status
設計ドラフト。OpenSpec strict 未検証、実装なし。
