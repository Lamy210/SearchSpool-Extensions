# E1.4 Evidence & Cross-Search Contract 設計

## 概要
P0 における evidence/cross-search は、**宣言的 metadata の契約**としてモデル化する。runtime での検索実行や evidence 収集は行わず、JSON ファイルとして配布・検証可能な構造を定義する。Core の既存検索機能（EX-07）は常に維持され、拡張は無効時に影響を与えない。

## Evidence Metadata Schema
各 evidence は以下の metadata を持つ：

```json
{
  "evidence_id": "string (namespace:name)",
  "source_id": "string (registry registered source)",
  "version": "string (semver)",
  "retrieved_at": "ISO8601 timestamp",
  "origin": {
    "type": "public-docs | local-fixture | synthetic | unknown",
    "url": "string | null",
    "transport": "https | file | core-adapter | unknown"
  },
  "retention": {
    "expires_at": "ISO8601 | null",
    "disclosure_allowed": "boolean"
  },
  "verification": {
    "status": "verified | unverified | stale | invalid",
    "digest": "SHA-256 hex string | null",
    "last_checked_at": "ISO8601 | null"
  },
  "completeness": {
    "has_required_metadata": "boolean",
    "missing_fields": ["string"]
  }
}
```

### 制約（EX-04）
- `source_id` は E1.3 registry に登録済みであること
- `verification.status: "invalid"` の evidence は検索結果に含めない
- `completeness.has_required_metadata: false` の場合、信頼できる出典として自動昇格せず不完全を表示
- `origin.type: "unknown"` は許容するが、検証済みとしては扱わない
- `retention.disclosure_allowed: false` の evidence は operator のみ参照可能

## Cross-Search Result Envelope
横断検索の結果は以下の envelope で返却される：

```json
{
  "query_id": "string",
  "timestamp": "ISO8601",
  "results": [
    {
      "result_id": "string",
      "evidence_ids": ["string"],
      "snippet": "string",
      "relevance_score": "number (0.0-1.0) | null",
      "source_type": "public-docs | local-fixture | mixed",
      "warnings": ["string"]
    }
  ],
  "metadata": {
    "total_sources_searched": "integer",
    "sources_with_results": "integer",
    "sources_failed": "integer",
    "degraded": "boolean",
    "mcp_compatible": "boolean"
  }
}
```

### 制約
- `results[].evidence_ids` は全て valid な evidence を参照すること
- `metadata.degraded: true` の場合、一部 source が失敗したが Core 検索は維持
- `metadata.mcp_compatible: true` は EX-15 準拠を示す
- `relevance_score` は P0 では optional（ranking は E1.5 scope）

## Adapter Capability Declaration
既存 adapter がサポートする evidence type を宣言：

```json
{
  "adapter_id": "string (Core approved)",
  "supported_evidence_types": ["public-docs", "local-fixture", "synthetic"],
  "supported_transports": ["https", "file"],
  "max_results_per_query": "integer",
  "supports_verification": "boolean",
  "supports_freshness_check": "boolean",
  "notes": "string (optional)"
}
```

### 制約（EX-15）
- `adapter_id` は Core approved adapter list に存在すること
- `supported_evidence_types` は空配列を許容しない（最低1種）
- `supports_verification: false` の adapter は evidence verification gate で制限
- 既存 MCP ツール定義を変更しない

## Fixture 分類

E1.2/E1.3 と同じ envelope `{id, record, shape_valid, value, semantic_expect?, note?}` を使用。

| 分類 | shape_valid | semantic_expect | 期待挙動 |
|---|---|---|---|
| positive | true | — | ajv PASS、semantic PASS |
| negative | false | — | ajv FAIL（形状違反） |
| semantic-denied | true | `"DENIED"` | ajv PASS、evidence/contract 違反で拒否 |

### Fixture ケース（予定）

#### Positive
- valid-evidence-public-docs: 許諾済み公開資料の evidence
- valid-evidence-local-fixture: ローカル fixture の evidence
- valid-cross-search-result: 複数 source の横断検索結果
- valid-adapter-capability: Core approved adapter の capability 宣言

#### Negative (shape_valid=false)
- missing-evidence-id: evidence_id フィールド欠落
- invalid-verification-status: verification.status が enum 外の値
- invalid-origin-type: origin.type が enum 外の値

#### Semantic-Denied
- unregistered-source-in-evidence: evidence が未登録 source を参照
- incomplete-evidence-auto-promote: has_required_metadata=false で自動昇格拒否
- disclosure-denied-evidence-leak: disclosure_allowed=false の evidence が公開結果に含まれる
- unsupported-evidence-type: adapter が未対応 evidence type を宣言
- mcp-incompatible-result: mcp_compatible=false で EX-15 違反

## P0 の制約
- runtime search server は実装しない
- JSON ファイルとしての宣言的契約のみ
- Core の既存検索機能を再実装しない
- language-neutral（JSON Schema 2020-12）
- ranking/scoring は E1.5 scope（P0 では optional）

## セキュリティ考慮事項
- evidence に秘密情報を含めない
- `disclosure_allowed: false` の evidence は operator のみ参照
- `verification.status: "invalid"` は常に除外
- unknown/untrusted adapter は常に拒否
- 入力本文は常に untrusted（design.md §セキュリティ と一致）

## MCP 互換性（EX-07, EX-15）
- 拡張無効時は既存 MCP とデフォルトビルドを維持
- cross-search result envelope は MCP tool 出力として利用可能
- Web-only/無効時は従来ツールと検索を維持し拡張を公開しない
