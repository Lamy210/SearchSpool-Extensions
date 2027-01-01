## ADDED Requirements

### Requirement: CS-01 Multi-Language Validator Mapping
conformance suite は（SHALL）5言語（TS/Python/Rust/Go/Java）それぞれの推奨バリデータとバージョン、spec サポートを明示しなければならない。

#### Scenario: valid validator mapping
- **GIVEN** 言語 `typescript` の推奨バリデータ
- **WHEN** conformance matrix を参照
- **THEN** `ajv-cli 5.0.0`, `spec: draft2020`, `--strict=false` が記載されている

#### Scenario: unsupported language excluded
- **GIVEN** P0 対象外の言語（例: C++, Ruby）
- **WHEN** conformance matrix を参照
- **THEN** 当該言語は含まれない

### Requirement: CS-02 Golden Vector Fixture Integrity
conformance suite は（SHALL）全 fixture セットの SHA-256 digest を固定し、ドリフトを検出しなければならない。

#### Scenario: digest match
- **GIVEN** Core p0-fixtures.json の digest `606af538...`
- **WHEN** ローカルファイルの digest を検証
- **THEN** 一致すれば PASS

#### Scenario: digest mismatch detected
- **GIVEN** ローカルファイルが変更されている
- **WHEN** digest を検証
- **THEN** FAIL となり、drift 警告を出力

### Requirement: CS-03 Conformance Report Structure
conformance report は（SHALL）language/validator/core_commit/fixture_digests/results/summary/environment/limitations/report_digest を含み、mismatched=0 でなければ pass と認められない。

#### Scenario: valid passing report
- **GIVEN** 全 fixture が expected result と一致
- **WHEN** report を検証
- **THEN** `summary.mismatched == 0`, `report_digest` valid

#### Scenario: failing report rejected
- **GIVEN** 1件以上の fixture が expected と不一致
- **WHEN** report を検証
- **THEN** conformance pass と認めず、mismatch 詳細を提示

### Requirement: CS-04 Validator Normalization Rules
conformance suite は（SHALL）バリデータ間の差異（additionalProperties, $ref, enum strictness, date-time, integer/number）を吸収する normalization ルールを定義しなければならない。

#### Scenario: additionalProperties handling
- **GIVEN** バリデータが strict mode で unknown key を拒否
- **WHEN** P0 schema を検証
- **THEN** `--strict=false` 相当の設定で PASS

#### Scenario: date-time format enforcement
- **GIVEN** evidence metadata の `retrieved_at` フィールド
- **WHEN** RFC3339 準拠でない値を検証
- **THEN** shape gate FAIL

### Requirement: CS-05 Independent Report Generation
各言語の作者は（SHALL）推奨バリデータで golden vector を検証し、独立 conformance report を生成できなければならない。

#### Scenario: Python author generates report
- **GIVEN** Python 作者が jsonschema ≥4.20 を使用
- **WHEN** 全 fixture を検証
- **THEN** valid conformance report JSON が生成される

#### Scenario: report without runtime dependency
- **GIVEN** 作者がローカル環境で検証
- **WHEN** report を生成
- **THEN** ネットワーク接続や Core runtime は不要

### Requirement: CS-06 Wrapper Escalation Gate
公式 wrapper への昇格は（SHALL）conformance report pass を必須条件とし、需要証拠とメンテナー割り当てとともに判定しなければならない。

#### Scenario: wrapper promotion with passing report
- **GIVEN** 需要証拠 ≥2件、conformance pass、メンテナー割り当て済み
- **WHEN** 公式 wrapper 昇格を申請
- **THEN** 昇格条件を満たす

#### Scenario: wrapper promotion denied without report
- **GIVEN** 需要証拠 ≥2件だが conformance report 未提出
- **WHEN** 公式 wrapper 昇格を申請
- **THEN** 昇格拒否（reason: `conformance-report-required`）
