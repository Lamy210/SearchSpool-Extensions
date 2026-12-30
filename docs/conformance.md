# 互換性・第三者配布・受入評価（設計）

## 対応表
Core正本HC仕様とExtensions側EX仕様は同じ権限境界で審査する。HCはHostの強制、EXはpackage/author/catalogの責務。重複の実装をしない。

| Core | Extensions | 検証 |
|---|---|---|
| HC-01 | EX-01/11/16 | exact draft version、未知schema/capability、handshake |
| HC-02 | EX-11/13 | signature/digest、identity collision、archive path/size |
| HC-03 | EX-02/12 | grant交差、scope/expiry、profile上書き/更新 |
| HC-04 | EX-02/10/12 | 設定とapproved adapterのみ、script拒否 |
| HC-05 | EX-04/09/17 | 出典・revision・refの偽装、rank評価 |
| HC-06 | EX-14/19 | 原子的update/rollback/プロセス異常終了、失効 |
| HC-07 | EX-06/14/19 | in-flight revocation/cache/ref遮断、削除 |
| HC-08 | EX-05/16/20 | P1隔離、framing、timeout/cancel、bounded memory |
| HC-09 | EX-03/06/08/17 | policy/robots/Tor fail-closed/secret canary、許諾 |
| HC-10 | EX-07/15 | Web-only、拡張無し、tools/list/schema同一 |
| HC-11 | EX-07/09/18/20 | 固定独立テスト・性能・全失敗・審査 |
| HC-12 | EX-10/13/18/19 | 公式/第三者/ローカル同一契約・独立配布 |

## テスト計画
初期はCore-owned schemas + 共通fixture version/digest。Extensionsは作者向けgolden/negative fixtureを保つ。実装なしの本PRでは下表の試験は未実施。データはsyntheticまたは明示許諾済みのみ。悪性コンテンツ/credential等の実データを含めない。
| ケース | 期待条件（設計受入） | 段階 |
|---|---|---|
| 正常設定型、第三者作者 | 独立bundleを同一Core検証で受理、Core再ビルドなし | P0 |
| invalid manifest/duplicate id/digest/path/issuer | 一件もactivateしない、旧lock維持 | P0 |
| 設定差分/unknown source/権限拡大 | 送信・実行・公開が0件、明示承認なしに権限変更0件 | P0 |
| profile設定/通常検索 | source・根拠・版・保持/開示policyを追跡、未知はunknown | P0 |
| 撤回/更新/再起動/disk full | 失効したrefを返さず原子的復旧、復旧時間を計測 | P0 |
| 既存Web/default/no-extension | MCP schema diff 0、default依存追加0、従来の回帰ゲート全合格 | P0 |
| 運用負荷 | 30並列/24h、全失敗・p50/p95/p99、CPU/RSS、disk、tokens/結果品質を同条件で測定 | P0 |
| worker無効/停止/script/invalid IPC | 結果拒否・degraded、Core利用継続 | P1 |
| 実効隔離・カナリア | 無許可net/FS/secret leakage 0件、期限超過worker停止 | P1 |
| 署名・供給網/失効・offline | tamper/expired identity・失効版のrollback拒否 | P0/P1 |

評価用の暫定件数案: 公開技術資料/ローカル文書/許諾済み脆弱性advisory/学術の各20件＝80 query、dev/test分離（各用途で独立testを含む）、HC/EX拒否fixture最低各1件。nDCG@10、hit@10、根拠一致率、版精度、source coverage、freshness、latency(all attempts)、token/byte/RSS/disk/CPUを計測。品質はCore既存基準（既存nDCG@10の95%以上など）を下限候補とし、専門プロファイルの追加品質目標および評価母集団は承認時に固定。ランキング改善は評価者・評価版・差分・根拠を保存し、明示採否。いずれも未実測、件数と値は仮定。

## Release checklist
- [ ] Core contract/version/fixture manifestが一致。
- [ ] artifact digest/identity/license/terms、対応Core/OS/feature範囲を公開。
- [ ] 安全拒否fixtureとdefault regression全合格、独立レビュー。
- [ ] 更新/失効/削除と障害復旧の説明、実測のないOS/性能をunknownと明記。
- [ ] P1の隔離・リスク審査は独立。Onion自動検索/remote/marketplaceは別Change、P0には不要。

費用: 設定型bundleは既存Coreホスト使用、必須追加API ¥0目標。署名・CI・catalogの容量/運用、人手review、P1 sandboxのCPU/RAM/ストレージ/保守時間は測定後に見積。remote/VPSやOnionは本仕様の費用に含まない。

## 追加I/F対応
| Core | Extensions | 検証 |
|---|---|---|
| HC-13 | EX-21/22 | exact draft/schema gate、semantic拒否、API/adapter/source権限とtrust判定の分離 |
| HC-14 | EX-22/23 | 自己source境界、operator固定lock合成、競合/未許可source |
| HC-15 | EX-23/24 | profile fingerprint/世代隔離、欠測、失効、更新差分 |
| HC-16 | EX-23/24 | 専門instance選択、Web-only拒否、診断、0件とunavailable |

[Core fixtures](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/contracts/p0-fixtures.json) は架空19件、Python jsonschemaによるshape検証期待一致（8 valid、11 invalid）。うち4件は構造合格でも意味上拒否する必要があり、semantic gateは未試験。公式/第三者のconformance reportにはCore commit/schema digest/fixture digest、OS/feature・adapterの対応、Gateごとの試験数/失敗/未実施を明示する。署名/権限/実機・性能の合格とは区別。

## 拡張性の追加適合表
| Core | Extensions | 正負 fixture の設計計画 |
|---|---|---|
| HC-17 | EX-25/26 | 新旧版、未登録 point、型/authority/cardinality、0.1.0 fixed digest |
| HC-18 | EX-26/27 | DAG cycle、型違い、必須欠落、重複、normalized plan 順序 |
| HC-19 | EX-27/28 | 合算予算、fan-out、cancel/期限、optional partial と required unavailable |
| HC-20 | EX-25/28 | 偽 provenance、別 ref、範囲外 rank/metadata、許可外 source hint |
| HC-21 | EX-29 | default/Web-only off、P0b 独立承認後の scope/invalid input、0件と unavailable |
| HC-22 | EX-30 | point 未達時に無効、旧契約の回帰、独立安全評価/ablation |

上記は synthetic 受入計画のみ、実行なし。Core の [評価/上限](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/composition-and-limits.md) と一致させ、shape/semantic/trust/operator/runtime/quality を別計上。追加 point の受入不足を P0a の利用不可と混同しない。

## 運用・SDK・データ契約の追加適合表
| Core | Extensions | 受入 fixture の追加（未実行） |
|---|---|---|
| HC-23/24 | EX-31 | 2 Core process 同時予約、stale lease/generation、revocation、unknown dispatch 精算 |
| HC-25/26 | EX-32/33 | null/missing/unknown/default、正規化、stale diff、migration/restore/失効維持 |
| HC-27/28 | EX-34/35 | parent ref/provenance、freshness vs permission、tombstone、cleanup/backup |
| HC-29 | EX-36/37 | 固定 input/fixture digest、independent test、wrapper mismatch、simulation と runtime の区別 |
| HC-30 | EX-35/37/38 | id/署名/revocation、P1 SBOM/provenance、redacted diagnostics、manual/P2 gate 分離 |

[SDK](developer-sdk.md) の report status と [ライフサイクル](data-and-release-lifecycle.md) の独立評価で整理する。0.1.0 schema/fixture digest を維持。実測、署名/隔離/権限、PoC、公式CLI strict は未確認の状態を pass としない。
