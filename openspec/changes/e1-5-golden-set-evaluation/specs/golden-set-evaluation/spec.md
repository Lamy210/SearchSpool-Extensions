## ADDED Requirements

### Requirement: GS-01 Independent Golden Set Manifest（EX-18）
golden set manifest は（SHALL）E1.1〜E1.4 の全 fixture を列挙し、各 fixture の SHA-256 digest と期待結果を固定しなければならない。

#### Scenario: valid golden set manifest
- **GIVEN** 58件の fixture が全て登録され、digest が正しい
- **WHEN** manifest を検証
- **THEN** shape gate PASS、digest 整合性 PASS

#### Scenario: fixture digest mismatch
- **GIVEN** manifest に記録された digest と実ファイルの SHA-256 が不一致
- **WHEN** digest 整合性を検証
- **THEN** semantic gate DENIED（reason: `digest-mismatch:<fixture_id>`）

### Requirement: GS-02 Quality Evaluation Result 契約（EX-09）
quality evaluation result は（SHALL）source 単位の success/failure 計測、evidence スコア、permission 適合性、互換性評価を含み、overall_result が pass/fail/pending-approval のいずれかであるなければならない。

#### Scenario: valid quality evaluation pass
- **GIVEN** 全 metric が基準を満たす
- **WHEN** evaluation result を検証
- **THEN** `overall_result: "pass"`、`blocking_reasons` は空

#### Scenario: fail requires blocking reasons
- **GIVEN** `overall_result: "fail"`
- **WHEN** evaluation result を検証
- **THEN** `blocking_reasons` は空であってはならない（semantic gate DENIED if empty）

### Requirement: GS-03 Profile/Rank Approval 承認待ち契約（EX-09）
ranking/profile 変更の approval request は（SHALL）未承認の間は運用中の設定を変更せず、明示的 operator 承認後にのみ applied とならなければならない。

#### Scenario: pending approval not applied
- **GIVEN** `status: "pending-approval"`
- **WHEN** approval request を検証
- **THEN** `applied: false` でなければならない

#### Scenario: unapproved rank change applied
- **GIVEN** `status: "pending-approval"` かつ `applied: true`
- **WHEN** approval request を検証
- **THEN** semantic gate DENIED（reason: `unapproved-change-applied`）

### Requirement: GS-04 Conformance Evaluation Release 判定（EX-18）
conformance evaluation は（SHALL）fixture 結果・品質/安全/資源テスト・license の全てが合格しない限り、release_eligible を true にしてはならない。

#### Scenario: all tests pass release eligible
- **GIVEN** fixture_results/quality_tests/security_tests/resource_tests/license.compatible が全て合格
- **WHEN** conformance evaluation を検証
- **THEN** `release_eligible: true`

#### Scenario: failed fixture release eligible denied
- **GIVEN** fixture_results で positive/negative/semantic のいずれかが未達
- **WHEN** conformance evaluation を検証
- **THEN** `release_eligible: false` でなければならない（semantic gate DENIED if true）

### Requirement: GS-05 Core Contract Version 一致（EX-18）
conformance evaluation の core_contract_version は（SHALL）Core の pinned commit（3d093428）由来の version と一致しなければならない。

#### Scenario: matching core contract version
- **GIVEN** `core_contract_version` が pinned version と一致
- **WHEN** conformance evaluation を検証
- **THEN** semantic gate PASS

#### Scenario: stale core contract version
- **GIVEN** `core_contract_version` が pinned version と不一致
- **WHEN** conformance evaluation を検証
- **THEN** semantic gate DENIED（reason: `stale-core-contract:<provided>`）

### Requirement: GS-06 License Compatibility 判定（EX-18）
conformance evaluation は（SHALL）license.compatible が false の場合、release_eligible を true にしてはならない。

#### Scenario: compatible license
- **GIVEN** `license.compatible: true`
- **WHEN** conformance evaluation を検証
- **THEN** release_eligible 判定に影響しない

#### Scenario: incompatible license release eligible denied
- **GIVEN** `license.compatible: false` かつ `release_eligible: true`
- **WHEN** conformance evaluation を検証
- **THEN** semantic gate DENIED（reason: `incompatible-license-release-eligible`）
