## ADDED Requirements

### Requirement: RG-01 Source Registry Entry 契約（EX-17）
source registry entry は（SHALL）許諾状態、provenance、Core 安全準拠宣言を含み、自己宣言による許諾済みステータスを禁止しなければならない。

#### Scenario: valid source entry
- **GIVEN** 許諾済み公開資料の source
- **WHEN** registry に登録
- **THEN** `permission_status: "verified"`, `safety_declaration.*: true`, `adapter_id` が Core approved list に含まれる

#### Scenario: self-authorized permission denied (EX-22)
- **GIVEN** source が `permission_status: "approved"` を自己宣言
- **WHEN** registry に登録を試行
- **THEN** shape gate で拒否（`permission_status` enum に "approved" が含まれない）

### Requirement: RG-02 Profile Registry Entry 契約（EX-02）
profile registry entry は（SHALL）登録済み source のみ参照し、権限拡大を禁止しなければならない。

#### Scenario: valid profile with registered sources
- **GIVEN** profile が registry 内の source のみを参照
- **WHEN** registry に登録
- **THEN** semantic gate PASS

#### Scenario: unregistered source in profile
- **GIVEN** profile が未登録 source `unknown:docs` を参照
- **WHEN** registry に登録を試行
- **THEN** semantic gate DENIED（reason: `unregistered-source:unknown:docs`）

### Requirement: RG-03 Operator Policy Core Safety Binding（EX-03）
operator policy は（SHALL）Core の安全判定に従うことを宣言し、独自安全判定の追加や Core 境界の上書きを禁止しなければならない。

#### Scenario: valid operator policy
- **GIVEN** policy が `core_safety_binding.*: "core-enforced"` を宣言
- **WHEN** registry に登録
- **THEN** semantic gate PASS

#### Scenario: custom safety check denied
- **GIVEN** policy が `transport_check: "custom-implementation"` を宣言
- **WHEN** registry に登録を試行
- **THEN** shape gate で拒否（enum 違反）

### Requirement: RG-04 Budget Limit Enforcement（EX-02, EX-12）
profile の budget limits は（SHALL）operator policy の上限を超えてはならない。

#### Scenario: budget within policy
- **GIVEN** operator policy `tokens_per_day: 5000`, profile `tokens_per_day: 3000`
- **WHEN** profile を登録
- **THEN** semantic gate PASS

#### Scenario: budget exceeds policy
- **GIVEN** operator policy `tokens_per_day: 5000`, profile `tokens_per_day: 8000`
- **WHEN** profile を登録を試行
- **THEN** semantic gate DENIED（reason: `budget-exceeded:requested=8000,policy-limit=5000`）

### Requirement: RG-05 Risk Level Restriction（EX-08）
P0 registry は（SHALL）high-risk source の登録を禁止しなければならない。

#### Scenario: low risk source accepted
- **GIVEN** source `risk_level: "low"`
- **WHEN** registry に登録
- **THEN** semantic gate PASS

#### Scenario: high risk source denied
- **GIVEN** source `risk_level: "high"`
- **WHEN** registry に登録を試行
- **THEN** semantic gate DENIED（reason: `high-risk-not-allowed-in-p0`）

### Requirement: RG-06 Adapter Registration Check（EX-01, EX-22）
source registry entry の adapter_id は（SHALL）Core approved adapter list に存在しなければならない。

#### Scenario: registered adapter
- **GIVEN** source `adapter_id: "fixture-local-docs"` が Core approved list に存在
- **WHEN** registry に登録
- **THEN** semantic gate PASS

#### Scenario: unregistered adapter
- **GIVEN** source `adapter_id: "unknown-adapter"` が Core approved list にない
- **WHEN** registry に登録を試行
- **THEN** semantic gate DENIED（reason: `unregistered-adapter:unknown-adapter`）
