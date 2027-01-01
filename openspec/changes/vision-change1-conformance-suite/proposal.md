# Proposal: Vision Change 1 — Multi-Language Conformance Suite

## Why
SearchSpool-Extensions の多言語SDK戦略（Vision `vision-20261231-182137`）で承認された「戦略A: プロトコル優先＋需要駆動ラッパー」の実現には、P0 の language-neutral 契約（JSON Schema 2020-12 + fixture）が5言語すべてで同等に検証できる基盤が必要である。

現在 E1.1〜E1.4 で確立した検証基盤は ajv-cli（Node.js/TypeScript）による実装であり、Python/Rust/Go/Java の作者が自言語で同一の shape/semantic gate を実行する手段が未定義である。公式 wrapper 昇格条件（需要証拠 ≥2件 + conformance pass）を満たすためにも、言語非依存の conformance suite 仕様を先に確定する必要がある。

## What
- 5言語（TS/Python/Rust/Go/Java）× 推奨バリデータの conformance matrix
- 各言語での shape/semantic gate 実行手順と期待結果の定義
- Core p0-fixtures.json（19件）+ E1.2 lifecycle（16件）+ E1.3 registry（11件）+ E1.4 evidence（12件予定）の全 fixture を対象とした golden vector
- 言語ごとの validator 差異（enum strictness, additionalProperties handling, $ref resolution）を吸収する normalization ルール
- Independent conformance report format（language/validator version/digest/pass-fail-skipped-unknown）
- P0 constraints: runtime なし、offline validation only、Core schema commit pin

## Scope
- conformance matrix と validator mapping の文書化
- golden vector fixture set の確定（SHA-256 digest 固定）
- 各言語での検証手順ガイド（scaffold/template）
- conformance report schema
- run-all-checks.sh への multi-lang gate 統合計画
- AGENTS.md / docs/developer-sdk.md 同期

## Out of Scope
- 各言語の公式 wrapper 実装（需要検証後の別 Change）
- P1 IPC プロトコル選定（Core 所有 `searchspool-core-p1-protocol-eval`）
- CI/CD パイプラインでの自動実行（P0 は手動/offline）
- ランタイム検証やネットワーク接続を伴うテスト
- マルチテナントやリモート検証サーバー

## Relationship
- 依存元: E1.1 (manifest), E1.2 (lifecycle), E1.3 (registry), E1.4 (evidence)
- 依存先: Vision Change 2 (language-matrix, PR #3 完了), Change 3 (first-wrapper)
- Core 側対応: H1.x conformance gate
- Vision: `vision-20261231-182137` Change 1 (`searchspool-ext-conformance-suite`)

## Status
設計ドラフト。OpenSpec strict 未検証、実装なし。
