## ADDED Requirements

### Requirement: EV-01 Evidence Metadata 契約（EX-04）
evidence metadata は（SHALL）版・時刻・出典・通信経路・保持条件・検証状態を含み、不完全な evidence を信頼できる出典として自動昇格してはならない。

#### Scenario: valid public-docs evidence
- **GIVEN** 許諾済み公開資料の evidence
- **WHEN** evidence registry に登録
- **THEN** `source_id` が E1.3 registry に存在、`verification.status: "verified"`, `completeness.has_required_metadata: true`

#### Scenario: incomplete evidence not auto-promoted
- **GIVEN** evidence `completeness.has_required_metadata: false`
- **WHEN** 検索結果に含める
- **THEN** 信頼できる出典として自動昇格せず、`warnings` に不完全情報を表示

### Requirement: EV-02 Cross-Search Result Envelope
横断検索結果は（SHALL）型付き envelope で返却され、evidence 参照・source 統計・MCP 互換性フラグを含まなければならない。

#### Scenario: valid cross-search result
- **GIVEN** 複数 source の横断検索
- **WHEN** 結果を返却
- **THEN** `results[].evidence_ids` が全て valid、`metadata.mcp_compatible: true`

#### Scenario: degraded search preserves core
- **GIVEN** 一部 source が失敗
- **WHEN** 結果を返却
- **THEN** `metadata.degraded: true`、Core 検索は維持

### Requirement: EV-03 Adapter Capability Declaration（EX-15）
adapter capability declaration は（SHALL）Core approved adapter のみを対象とし、サポートする evidence type/transport を明示しなければならない。

#### Scenario: valid adapter capability
- **GIVEN** Core approved adapter
- **WHEN** capability を宣言
- **THEN** `adapter_id` が Core approved list に存在、`supported_evidence_types` が非空

#### Scenario: unsupported evidence type denied
- **GIVEN** adapter が未対応 evidence type を含む capability を宣言
- **WHEN** 検証
- **THEN** semantic gate DENIED（reason: `unsupported-evidence-type:<type>`）

### Requirement: EV-04 Evidence Verification Gate
evidence verification は（SHALL）freshness/digest/integrity を検証し、invalid/stale evidence を検索結果から除外しなければならない。

#### Scenario: verified evidence accepted
- **GIVEN** evidence `verification.status: "verified"`, digest 一致
- **WHEN** 検証
- **THEN** semantic gate PASS

#### Scenario: invalid evidence excluded
- **GIVEN** evidence `verification.status: "invalid"`
- **WHEN** 検索結果に含めようとする
- **THEN** semantic gate DENIED（reason: `invalid-evidence-excluded`）

### Requirement: EV-05 MCP Compatibility Preservation（EX-07, EX-15）
拡張は無効時または Web 専用運用時に（SHALL）既存 MCP ツール定義と検索機能を変更してはならない。

#### Scenario: extension disabled preserves MCP
- **GIVEN** 拡張が無効
- **WHEN** 検索を実行
- **THEN** 既存 SearchSpool 検索ツールが従来どおり動作、`metadata.mcp_compatible: true`

#### Scenario: web-only mode no extension exposure
- **GIVEN** operator が local-search 非対応プロファイルを指定
- **WHEN** 検索を実行
- **THEN** 拡張を公開せず従来ツールと検索を維持

### Requirement: EV-06 Disclosure Restriction Enforcement
evidence の `disclosure_allowed: false` は（SHALL）operator のみの参照に制限し、公開検索結果への含入を禁止しなければならない。

#### Scenario: disclosure-denied evidence in public result
- **GIVEN** evidence `retention.disclosure_allowed: false`
- **WHEN** 公開検索結果に含めようとする
- **THEN** semantic gate DENIED（reason: `disclosure-denied-evidence-leak`）

#### Scenario: disclosure-denied evidence for operator
- **GIVEN** evidence `retention.disclosure_allowed: false`、operator 認証済み
- **WHEN** operator が参照
- **THEN** semantic gate PASS（operator-only access）
