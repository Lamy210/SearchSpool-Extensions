# Vision Change 1: Multi-Language Conformance Suite 設計

## 概要
P0 の conformance suite は、**言語非依存の宣言的検証契約**としてモデル化する。各言語の作者は、推奨バリデータで同一の golden vector fixture を検証し、独立 conformance report を生成できる。公式 wrapper 昇格にはこの report の pass が必須条件となる。

## Conformance Matrix

| 言語 | 推奨バリデータ | バージョン | Spec | 備考 |
|---|---|---|---|---|
| TypeScript | ajv-cli | 5.0.0 | draft2020 | `--strict=false` 必須（oneOf 共有プロパティ警告回避） |
| Python | jsonschema | ≥4.20 | draft2020 | `referencing` library で $ref 解決 |
| Rust | jsonschema-rs | ≥0.17 | draft2020 | CLI: `jsonschema validate` |
| Go | santhosh-tekuri/jsonschema | ≥6.0 | draft2020 | CLI: `jv` |
| Java | networknt/json-schema-validator | ≥1.4 | draft2020 | Maven/Gradle plugin |

### Validator 差異の Normalization

| 差異 | 問題 | Normalization ルール |
|---|---|---|
| `additionalProperties` | strict モードで未知キーを拒否するバリデータがある | P0 schema は `additionalProperties: false` を明示しない。検証時は `--strict=false` 相当の設定を推奨 |
| `$ref` 解決 | 相対パス/URL の扱いが異なる | 全 fixture は単一ファイル完結（$ref なし）。Core schema のみ外部参照 |
| enum strictness | 一部バリデータが type+enum の組み合わせを厳密に検査 | P0 fixture は valid な値のみ使用。invalid は negative fixture で明示 |
| date-time format | ISO8601 の許容範囲が異なる | `format: "date-time"` は RFC3339 準拠。timezone offset 必須 |
| integer vs number | JSON の数値型区別 | schema で `type: "integer"` を明示。バリデータの strict number mode に注意 |

## Golden Vector Fixture Set

P0 conformance suite の対象 fixture は以下の合計58件（E1.4 実装後）：

| Source | Count | Categories |
|---|---|---|
| Core p0-fixtures.json | 19 | positive 4, negative 11, semantic-denied 4 |
| E1.2 lifecycle | 16 | positive 6, negative 3, semantic-denied 3, semantic-blocked 3, semantic-pending 1 |
| E1.3 registry | 11 | positive 3, negative 3, semantic-denied 5 |
| E1.4 evidence | 12 | positive 4, negative 3, semantic-denied 5 |
| **Total** | **58** | |

### Digest 固定

各 fixture セットの SHA-256 digest を固定し、ドリフトを検出する：

| File | SHA-256 | Note |
|---|---|---|
| `fixtures/core/p0-fixtures.json` | `606af538...` | Core commit 3d093428 pin |
| `fixtures/lifecycle/*.json` | (E1.2 merge 後に記録) | |
| `fixtures/registry/*.json` | (E1.3 merge 後に記録) | |
| `fixtures/evidence/*.json` | (E1.4 merge 後に記録) | |

## Conformance Report Format

```json
{
  "report_id": "string (uuid)",
  "generated_at": "ISO8601",
  "language": "typescript | python | rust | go | java",
  "validator": {
    "name": "string",
    "version": "string (semver)",
    "spec_support": "draft2020"
  },
  "core_commit": "string (git sha)",
  "fixture_digests": {
    "core_p0": "SHA-256 hex",
    "lifecycle": "SHA-256 hex",
    "registry": "SHA-256 hex",
    "evidence": "SHA-256 hex"
  },
  "results": [
    {
      "fixture_id": "string",
      "category": "positive | negative | semantic-denied | semantic-blocked | semantic-pending",
      "shape_result": "pass | fail",
      "semantic_result": "pass | fail | skipped | unknown",
      "expected_shape": "pass | fail",
      "expected_semantic": "pass | fail | blocked | pending",
      "match": "boolean",
      "error_detail": "string | null"
    }
  ],
  "summary": {
    "total": "integer",
    "matched": "integer",
    "mismatched": "integer",
    "skipped": "integer",
    "unknown": "integer"
  },
  "environment": {
    "os": "string",
    "arch": "string",
    "runtime_version": "string"
  },
  "limitations": ["string"],
  "report_digest": "SHA-256 hex (self-hash excluding this field)"
}
```

### Report 検証ルール
- `summary.mismatched == 0` でなければ conformance pass と認めない
- `summary.unknown > 0` は許容するが、理由を `limitations` に記載必須
- `report_digest` は自身を除く全フィールドの canonical JSON の SHA-256

## 言語ごとの検証手順

### TypeScript (ajv-cli)
```bash
# Shape check
ajv validate --spec=draft2020 --strict=false -s schemas/manifest.schema.json -d fixtures/core/p0-fixtures.json

# Semantic gate
node scripts/validate-semantic.sh --suite
```

### Python (jsonschema)
```python
import jsonschema
from referencing import Registry, Resource

# Load schema with $ref resolution
# Validate each fixture envelope's .value field
```

### Rust (jsonschema-rs)
```bash
jsonschema validate --draft 2020 schemas/manifest.schema.json fixtures/core/p0-fixtures.json
```

### Go (jv)
```bash
jv -draft 2020 schemas/manifest.schema.json fixtures/core/p0-fixtures.json
```

### Java (networknt)
```java
JsonSchemaFactory factory = JsonSchemaFactory.getInstance(SpecVersion.VersionFlag.V202012);
JsonSchema schema = factory.getSchema(schemaNode);
Set<ValidationMessage> errors = schema.validate(fixtureNode);
```

## P0 の制約
- offline validation only（ネットワーク接続不要）
- Core schema commit pin（3d093428）からのドリフト検出
- 各言語の runtime/installer は提供しない（作者が自行設定）
- conformance report は作者が生成・提出
- 公式 wrapper 昇格は report pass + 需要証拠 ≥2件 + メンテナー割り当て

## セキュリティ考慮事項
- conformance report に秘密情報を含めない
- fixture は公開資料のみ（high-risk/Onion は除外）
- validator の脆弱性情報は別途追跡（SBOM は P1 scope）
- report_digest で改竄検出

## MCP 互換性
- conformance suite は MCP ツール定義を変更しない
- Web-only/default build への影響なし
- 拡張無効時も従来検索を維持
