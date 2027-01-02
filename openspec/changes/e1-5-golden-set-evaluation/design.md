# E1.5 Golden Set & Quality Evaluation 設計

## 概要
P0 における golden set と quality evaluation は、**宣言的 metadata の集合**としてモデル化する。runtime evaluation engine や scoring algorithm は実装せず、JSON ファイルとして配布・検証可能な契約を定義する。Core が実際の評価計算とランキング適用を実行し、Extensions 側は契約仕様と検証基盤を提供する。

## Independent Golden Set Manifest

### 目的
E1.1〜E1.4 の全 fixture を統合し、各 fixture の SHA-256 digest と期待結果を固定する。これにより、どの言語のバリデータでも同一の入力に対して同一の結果が得られることを検証できる（Vision Change 1 と連携）。

### Schema

```json
{
  "golden_set_id": "string (uuid)",
  "version": "string (semver)",
  "generated_at": "ISO8601 timestamp",
  "core_commit": "string (git sha)",
  "total_fixtures": "integer",
  "fixtures": [
    {
      "fixture_id": "string",
      "source": "core | e1-2-lifecycle | e1-3-registry | e1-4-evidence",
      "category": "positive | negative | semantic-denied | semantic-blocked | semantic-pending",
      "file_path": "string (relative path from repo root)",
      "digest_sha256": "string (SHA-256 hex)",
      "expected_shape": "pass | fail",
      "expected_semantic": "pass | fail | blocked | pending | skipped"
    }
  ],
  "manifest_digest": "string (SHA-256 hex, self-hash excluding this field)"
}
```

### Fixture 集計（E1.4 完了時点）

| Source | Count | positive | negative | semantic-denied | semantic-blocked | semantic-pending |
|---|---|---|---|---|---|---|
| Core p0-fixtures | 19 | 4 | 11 | 4 | 0 | 0 |
| E1.2 lifecycle | 16 | 6 | 3 | 3 | 3 | 1 |
| E1.3 registry | 11 | 3 | 3 | 5 | 0 | 0 |
| E1.4 evidence | 12 | 4 | 3 | 5 | 0 | 0 |
| **Total** | **58** | **17** | **20** | **17** | **3** | **1** |

### Digest 固定ルール
- 各 fixture file の SHA-256 を記録
- `manifest_digest` は自身を除く canonical JSON の SHA-256
- Core commit pin（3d093428）からのドリフト検出に使用
- fixture 追加・変更時は version bump + digest 再計算が必要

## Quality Evaluation Result Schema

### 目的
EX-09「ソースごとの成功・失敗を計測」の宣言的出力フォーマット。実際の計測は Core が実行し、この schema に準拠した結果を返す。

### Schema

```json
{
  "evaluation_id": "string (uuid)",
  "evaluated_at": "ISO8601 timestamp",
  "package_id": "string",
  "version": "string (semver)",
  "source_metrics": [
    {
      "source_id": "string",
      "success_count": "integer >= 0",
      "failure_count": "integer >= 0",
      "error_rate": "number (0.0-1.0)",
      "avg_latency_ms": "number | null",
      "last_evaluated_at": "ISO8601 timestamp"
    }
  ],
  "evidence_score": {
    "completeness": "number (0.0-1.0)",
    "freshness_compliance": "number (0.0-1.0)",
    "integrity_verified": "boolean",
    "provenance_confirmed": "boolean"
  },
  "permission_compliance": {
    "all_capabilities_declared": "boolean",
    "budget_within_limits": "boolean",
    "sources_approved": "boolean",
    "violations": ["string"]
  },
  "compatibility_evaluation": {
    "mcp_compatible": "boolean",
    "default_build_preserved": "boolean",
    "web_only_fallback_works": "boolean",
    "known_limitations": ["string"]
  },
  "overall_result": "pass | fail | pending-approval",
  "blocking_reasons": ["string"]
}
```

### 制約
- `error_rate` は `failure_count / (success_count + failure_count)` で計算（分母0の場合は null）
- `overall_result: "fail"` の場合、`blocking_reasons` は空であってはならない
- `overall_result: "pending-approval"` は EX-09 の「未承認スコア」シナリオに対応

## Profile/Rank Approval Contract

### 目的
EX-09「ランキング変更は明示評価と管理者承認後に公開する」の宣言的契約。未承認の ranking 設定は運用中の設定を変更しない。

### 状態遷移

| 現在状態 | アクション | 遷移先 | 条件 |
|---|---|---|---|
| unsubmitted | submit for review | pending-approval | evaluation result pass |
| pending-approval | operator approve | approved | 明示的 operator 承認 |
| pending-approval | operator deny | denied | 明示的 operator 拒否 |
| approved | revoke | revoked | 撤回シグナル受信 |
| denied | resubmit | pending-approval | 修正後再提出 |
| revoked | — | BLOCKED | 再承認不可（E1.2 lifecycle と連動） |

### Approval Request Schema

```json
{
  "request_id": "string (uuid)",
  "package_id": "string",
  "version": "string (semver)",
  "change_type": "rank-preset | profile-update | new-source",
  "current_state": "string",
  "target_state": "string",
  "evaluation_result_ref": "string (evaluation_id)",
  "submitted_at": "ISO8601 timestamp",
  "status": "pending-approval | approved | denied | revoked",
  "operator_decision": {
    "decided_by": "string",
    "decided_at": "ISO8601 | null",
    "reason": "string | null"
  } | null,
  "applied": "boolean",
  "rollback_ref": "string | null"
}
```

### 制約（EX-09）
- `status: "pending-approval"` の間、運用中の ranking/profile は変更されない
- `applied: true` は `status: "approved"` かつ operator 明示承認後のみ
- `change_type: "rank-preset"` は quality evaluation result が `overall_result: "pass"` でなければならない

## Conformance Evaluation Schema（EX-18）

### 目的
EX-18「配布パッケージは Core 契約版と対応する肯定/拒否fixture、品質・資源・安全テスト結果、license、既知制約を提供する」の宣言的契約。

### Schema

```json
{
  "conformance_id": "string (uuid)",
  "package_id": "string",
  "version": "string (semver)",
  "core_contract_version": "string (semver)",
  "evaluated_at": "ISO8601 timestamp",
  "fixture_results": {
    "positive_pass": "integer >= 0",
    "positive_total": "integer >= 0",
    "negative_rejected": "integer >= 0",
    "negative_total": "integer >= 0",
    "semantic_denied_correct": "integer >= 0",
    "semantic_denied_total": "integer >= 0"
  },
  "quality_tests": {
    "passed": "boolean",
    "details": ["string"]
  },
  "security_tests": {
    "passed": "boolean",
    "details": ["string"]
  },
  "resource_tests": {
    "passed": "boolean",
    "details": ["string"]
  },
  "license": {
    "spdx_id": "string",
    "compatible": "boolean"
  },
  "known_limitations": ["string"],
  "release_eligible": "boolean",
  "blocking_reasons": ["string"]
}
```

### 制約（EX-18）
- `release_eligible: false` の場合、推奨カタログ掲載・リリースは保留される
- `fixture_results` で positive/negative/semantic のいずれかが未達の場合、`release_eligible` は false でなければならない
- `core_contract_version` は Core の pinned commit（3d093428）由来の version と一致しなければならない

## Fixture 分類

E1.1〜E1.4 と同じ envelope `{id, record, shape_valid, value, semantic_expect?, note?}` を使用。

| 分類 | shape_valid | semantic_expect | 期待挙動 |
|---|---|---|---|
| positive | true | — | ajv PASS、semantic PASS |
| negative | false | — | ajv FAIL（形状違反） |
| semantic-denied | true | `"DENIED"` | ajv PASS、evaluation/approval 違反で拒否 |

### Fixture ケース（予定）

#### Positive
- valid-quality-evaluation: 全 metric pass、overall_result pass
- valid-approval-request-pending: submit 直後の pending-approval 状態
- valid-conformance-report: 全 test pass、release_eligible true

#### Negative (shape_valid=false)
- missing-evaluation-id: evaluation_id フィールド欠落
- invalid-overall-result: overall_result が enum 外の値
- invalid-error-rate: error_rate が 0.0-1.0 範囲外

#### Semantic-Denied
- unapproved-rank-change-applied: status pending-approval なのに applied true
- failed-fixture-release-eligible: fixture_results 未達なのに release_eligible true
- missing-blocking-reasons: overall_result fail なのに blocking_reasons 空
- incompatible-license: license.compatible false で release_eligible true
- stale-core-contract: core_contract_version が pinned version と不一致

## P0 の制約
- runtime evaluation engine は実装しない
- JSON ファイルとしての宣言的契約のみ
- 実際の評価計算・ランキング適用は Core H1.5 が実行
- language-neutral（JSON Schema 2020-12）
- golden set digest は offline で検証可能

## セキュリティ考慮事項
- evaluation result に秘密情報を含めない
- `manifest_digest` / `report_digest` で改竄検出
- 未承認スコアの自動適用を禁止（EX-09）
- 不合格 fixture の自動リリースを禁止（EX-18）
- unknown/untrusted evaluation は常に拒否

## Vision Change 1 との関係
- Vision Change 1 の conformance suite は本 E1.5 の golden set manifest を入力として使用する
- 58件の fixture digest は両方で共有される
- conformance report の `fixture_digests` フィールドは golden set manifest の digest と照合する
