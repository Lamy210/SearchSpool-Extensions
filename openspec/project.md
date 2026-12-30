# Project: SearchSpool-Extensions

## Purpose
SearchSpool 本体に新しい専門検索を直接組み込まず、任意の検索情報源・検索プロファイル・抽出・解析を拡張パッケージとして設計する。

## Constraints
- 本体はRust/軽量/ローカルファースト/生成LLM非必須。
- Source of truthはSearchSpool CoreのPolicy/Transport/Index/Evidence。
- 本リポジトリは拡張の仕様とサンプルを所有し、コアの安全境界を所有しない。
- [SearchSpool PR #45](https://github.com/Lamy210/SearchSpool/pull/45)との互換性と仕様分割を維持。
- 実行可能な拡張機構、SDK、配布仕様はいずれも未実装。

## Scope
Declarative profiles, source definitions, plugin manifests, contract/evaluation fixtures.
