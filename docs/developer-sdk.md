# SDK・拡張開発環境の設計（未実装）

公開 IF の正本は [Core SDK/配布契約](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/sdk-and-release-contract.md)。第三者が独立 repository で P0a の source/profile/rank preset を作ることを最初の開発者体験とする。SDK が任意ネットワーク、任意コード、DB 直接アクセス、独自 MCP tool、grant を付与することはない。現在は設計と固定 0.1.0 の schema/fixture のみ、稼働する SDK/CLI/installer は未提供。

## 1. 開発の流れ
```mermaid
flowchart TD
 A[Select approved extension point] --> B[Scaffold local metadata and fixtures]
 B --> C[Validate fixed contract]
 C --> D[Offline simulate synthetic data]
 D --> E[Inspect package and review deltas]
 E --> F[Independent conformance report]
 F --> G[Manual signed release]
 G --> H[Operator verifies and grants in Core]
```
| ステップ | 作者が操作する設計 IF（仮称） | 結果 |
|---|---|---|
| 選ぶ | contract export / point matrix | Core contract/shape/feature、point support status |
| 作る | scaffold | 0.1.0 author data、README/利用条件・架空 fixture。P0a に script/worker なし |
| 検査 | validate | parse/shape/semantic/trust を分けた diagnostic、未試験はunknown |
| 動作確認 | simulate | offline synthetic provider/fixture の expected plan/trace、仮想の権限/資源不足。実権限の付与・通信なし |
| 比較 | inspect / conformance | 固定 artifact/source/permission/limit 差分、version matrix、独立 test report |
| 配布 | package | operator が検査できる immutable bundle/署名/manifest index。自動取得/有効化しない |
| 障害対応 | doctor | redacted diagnostic + version/fixture/安全な修正案、Core への連携窓口 |

すべて仮称。現行利用可能コマンドとは説明しない。P0a は既存 Core approved adapter の範囲に限る。未対応の新 point は [Core SPI](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/extension-spi.md) へ proposal を送る。

## 2. SDK の段階と配布形態
| 種類 | 内容 | 状態 |
|---|---|---|
| language-neutral | versioned JSON Schema、fixture、型/エラー文書、compatibility matrix | P0a 最初。既存 0.1.0 は固定 |
| Rust/TS/Python thin wrapper | 同一承認 IDL の validator/型/便利な入出力変換。Core authority は持たない | P0a 後の候補。実需要・generator/validatorの互換と保守費から選ぶ |
| worker adapter | approved point の RPC/型のみ | P1 隔離/IPC PoC と独立承認後 |
| Component SDK | WIT/WASI 等 | P2 別審査 |

wrapper は型を生成しただけで runtime validator になると主張しない。generated output と generator 作成版・依存 lock・input schema digest を固定し、変換後も Core が同じ契約で検証する。SDK/API の対応言語/OS/feature/support window は合格した matrix のみ掲載。Core 内部 Rust crate を第三者の安定 API と見なさない。P0a の wrapper 必須化、任意 SDK の自身による runtime download/execute は不要。

### 2.1 言語サポートマトリクス（P0 時点）

| 言語 | P0 (declarative) | P1 (worker) | P2 (WASM) | 公式 wrapper | 推奨バリデータ |
|---|---|---|---|---|---|
| TypeScript | ✅ 完全対応 | ⏳ Core プロトコル依存 | ❓ 未定 | ❌ 需要待ち | ajv (`--spec=draft2020`) |
| Python | ✅ 完全対応 | ⏳ Core プロトコル依存 | ❓ 未定 | ❌ 需要待ち | jsonschema / pydantic |
| Rust | ✅ 完全対応 | ⏳ Core プロトコル依存 | ✅ WIT/WASI first-class | ❌ 需要待ち | jsonschema-rs |
| Go | ✅ 完全対応 | ⏳ Core プロトコル依存 | ⚠️ TinyGo 限定 | ❌ 需要待ち | santhosh-tekuri/jsonschema |
| Java | ✅ 完全対応 | ⏳ Core プロトコル依存 | ❌ 困難 | ❌ 需要待ち | networknt/json-schema-validator |

**重要**: P0 は language-neutral。どの言語の作者も、既存の成熟 JSON Schema 2020-12 バリデータで即座に拡張を作成・検証できる。ボトルネックは SDK ではなく、Core の P1 プロトコル選定。

### 2.2 公式 / コミュニティ区分

| 区分 | 条件 | 配布元 | 保守責任 |
|---|---|---|---|
| **公式 wrapper** | ① 需要証拠 ≥2件 ② conformance 合格 ③ 保守コミット割り当て | SearchSpool-Extensions org | Lamy210 + 指名メンテナー |
| **コミュニティ wrapper** | ① conformance 合格 | 作者の個人リポジトリ | 作者 |
| **Language-neutral（SDK なし）** | なし | なし（Core schema 直接使用） | Core |

### 2.3 Wrapper 昇格ポリシー

公式 wrapper への昇格条件・降格条件・需要測定方法は [wrapper-escalation-policy.md](wrapper-escalation-policy.md) を参照。

## 3. 第三者テストセット
| fixture group | 正常系・拒否系の期待 |
|---|---|
| shape | exact schema、閉じた fields、invalid/unknown/上限を拒否 |
| semantic | ID 所有、同名衝突、未登録 adapter/source、別 package refs を拒否 |
| trust | digest/signature/issuer、撤回・版不一致を拒否（runtime/trust は別試験） |
| plan | 複数構成、必須/任意、予算/権限の不足、duplicate/cycle を診断 |
| evidence | synthetic ref の出典・revision・parent/expiry、偽根拠を拒否 |
| operations | stale generation、worker/host 障害、失効・partial/unavailable、削除 pending |
| compatibility | old schema/digest、default/Web-only tool surface、承認済み Core 版のみ |

既存19架空 fixtureの shape 結果と未実行 semantic 含む期待を尊重し、次版/追加 fixture は別 ID/digest。作者が独立 test の expected を上書きしない。CI compatibility は artifact + Core commit + fixture digest に拘束する。未対応 OS/feature/SDK を pass と表示しない。

## 4. レポート IF（候補）
ConformanceReport は package id/version/digest、Core version/commit/features/OS、contract/point/schema/fixture digest、SDK generator version、checks (gate/id/status/pass-fail-skipped-unknown)、redacted reason、environment/measurement、limitations、report digest を持つ。offline simulation と実機の合否を別に表記。診断は code/gate/版/安全な field path/再現 fixture、秘密/本文/任意 raw ref は収集しない。独立作者の test completion time、問題の診断性、再現率を測定し改善する。候補値・wrapper support は未検証。
