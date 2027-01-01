# E1.3 Profile/Source Registry & Operator Policy 設計

## 概要
P0 における registry は、**宣言的 metadata の集合**としてモデル化する。runtime server や API は実装せず、JSON ファイルとして配布・検証可能な契約を定義する。Core の安全境界（EX-03）は Extensions 側で再実装せず、「Core の判定に従う」ことを宣言する policy template で表現する。

## Registry 構成

### Source Registry Entry
各 source は以下の metadata を持つ：

```json
{
  "source_id": "string (namespace:name)",
  "adapter_id": "string (Core approved adapter)",
  "permission_status": "unknown | verified",
  "license": {
    "type": "string",
    "acquisition_verified_at": "ISO8601 | null",
    "retention_until": "ISO8601 | null",
    "disclosure_allowed": "boolean"
  },
  "provenance": {
    "authority": "string",
    "freshness_policy": "max-age-hours | on-demand | unknown",
    "last_verified_at": "ISO8601 | null"
  },
  "safety_declaration": {
    "respects_core_transport": true,
    "respects_core_budget": true,
    "respects_core_tor_policy": true,
    "respects_core_robots": true
  },
  "risk_level": "low | medium | high | unknown",
  "notes": "string (optional)"
}
```

#### 制約
- `permission_status` は `"verified"` のみ許容（P0 では許諾済み公開資料のみ）。`"approved"` 等の自己宣言値は EX-22 により拒否
- `safety_declaration.*` は全て `true` が必須。Core の安全判定に従わない source は登録不可
- `risk_level: "high"` は E3.1 scope（Tor/Onion）のため、P0 registry には含めない
- `adapter_id` は Core approved adapter list に存在すること

### Profile Registry Entry
各 profile は以下の metadata を持つ：

```json
{
  "profile_id": "string (namespace:name)",
  "description": "string",
  "source_ids": ["string"],
  "required_capabilities": ["string"],
  "optional_capabilities": ["string"],
  "budget_limits": {
    "tokens_per_day": "integer | null",
    "requests_per_hour": "integer | null"
  },
  "operator_policy_ref": "string (policy_id)"
}
```

#### 制約（EX-02）
- `source_ids` に含まれる全 source が registry に登録済みであること
- `required_capabilities` は manifest で宣言された capability の部分集合であること
- profile 切替で権限を拡大してはならない（lifecycle dry-run で検証）
- `budget_limits` は operator policy の上限を超えてはならない

### Operator Policy
operator が Core の安全判定に従うことを宣言する template：

```json
{
  "policy_id": "string",
  "version": "string (semver)",
  "core_safety_binding": {
    "transport_check": "core-enforced",
    "ssrf_check": "core-enforced",
    "tor_policy": "core-enforced",
    "robots_check": "core-enforced",
    "budget_enforcement": "core-enforced",
    "cache_permission": "core-enforced"
  },
  "source_permission_model": "opt-in-only",
  "revocation_handling": "immediate-block",
  "max_risk_level": "medium",
  "allow_unverified_sources": false
}
```

#### 制約（EX-03, EX-06）
- `core_safety_binding.*` は全て `"core-enforced"` が必須。Extensions 側で独自安全判定を追加しない
- `source_permission_model` は `"opt-in-only"` のみ許容（EX-02）
- `allow_unverified_sources: false` が必須（EX-17）
- `max_risk_level` は `"low"` または `"medium"` のみ（`"high"` は E3.1 scope）

## Fixture 分類

E1.2 と同じ envelope `{id, record, shape_valid, value, semantic_expect?, note?}` を使用。

| 分類 | shape_valid | semantic_expect | 期待挙動 |
|---|---|---|---|
| positive | true | — | ajv PASS、semantic PASS |
| negative | false | — | ajv FAIL（形状違反） |
| semantic-denied | true | `"DENIED"` | ajv PASS、registry/policy 違反で拒否 |

### Fixture ケース（予定）

#### Positive
- valid-source-entry: 許諾済み public docs source
- valid-profile-entry: registered source + valid capabilities
- valid-operator-policy: core-enforced binding + opt-in-only

#### Negative (shape_valid=false)
- missing-source-id: source_id フィールド欠落
- invalid-safety-declaration: safety_declaration.respects_core_transport が false
- self-authorized-permission: permission_status が "approved"（EX-22 違反）

#### Semantic-Denied
- unregistered-adapter: adapter_id が Core approved list にない
- unregistered-source-in-profile: profile が未登録 source を参照
- budget-exceeds-policy: profile budget が operator policy 上限超過
- high-risk-source: risk_level "high" が P0 registry で拒否
- unverified-source-not-allowed: allow_unverified_sources=false で未検証 source 拒否

## P0 の制約
- runtime registry server は実装しない
- JSON ファイルとしての宣言的契約のみ
- Core の安全判定を再実装しない（policy で binding を宣言）
- 許諾済み公開資料のみ（高リスク・未検証は除外）
- language-neutral（JSON Schema 2020-12）

## セキュリティ考慮事項
- registry entry に秘密情報を含めない
- `permission_status` は自己宣言を禁止（EX-22）
- `safety_declaration` は Core 準拠のみ許容
- operator policy は Core 安全境界の上書きを禁止
- unknown/untrusted adapter は常に拒否

## metadata/known-adapters.json の移行
- E1.3 完了後、`metadata/known-adapters.json` は正式 registry schema に置き換え
- stand-in の `adapters` array は source registry の `adapter_id` 検証用 list に統合
- 移行期間中は両方を維持し、validate-registry.sh で cross-check
