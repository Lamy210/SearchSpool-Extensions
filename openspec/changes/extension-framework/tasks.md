# 実装タスク（設計段階・全件未着手）

## 0. 仕様・契約
- [ ] E0.1 (Gate) Core R01–R18/ADR-0015/HC-01–30およびEX-01–38を相互承認。Core側後続Change承認を条件とする。
- [ ] E0.2 (E0.1) manifest/profile/source/fixtureをHost IFの版と同期、package ID、互換表、移行文書を確定 (EX-01/10/11/12)。
- [ ] E0.3 (E0.1) 署名トラストルート、license、配布権、安全・MSRV/Core依存を検証 (EX-03/06/13/17/19)。
- [ ] E0.4 (E0.2, H0.4) Core固定schema/fixture/digestとauthoring guide、配布report shape/semantic/trustの整合 (EX-21/22)。
- [ ] E0.5 (E0.1, H0.5) 作者向け point catalog/論理型/制限・互換/合成/個別 gate を同期 (EX-25–30)。

- [ ] E0.6 (E0.1, H0.6, H0.7) operator state/config/SDK/data lifecycle の Core 正本と作者・利用者の要件/文書を同期 (EX-31–38)。

## 1. P0 設定型・第三者導入
- [ ] E1.1 (E0.2, E0.3, E0.4, H1.1) ローカルbundleサンプル・authoring template・fixed digest metadata・negative fixture (EX-01/10/11/13)。
- [ ] E1.2 (E1.1, H1.2) CLI dry-run・権限提示・更新/撤回/rollback/disableの相互運用試験 (EX-12/14/19)。
- [ ] E1.3 (E1.2, H1.3) profile/source registryの初期設定（許諾済み公開資料の候補のみ）、operator policy fixture (EX-02/03/06/17)。
- [ ] E1.4 (E1.3, H1.4) 既存adapterで通常の公開技術資料とローカルfixtureの横断検索、証拠検証 (EX-04/07/15)。
- [ ] E1.5 (E1.4) independent golden set、quality/evidence/permission/互換評価、profile/rank承認 (EX-09/18)。
- [ ] E1.6 (E1.4, H1.7) operator合成profile、instance/未対応/0件/partial/診断、移行差分の受入fixture (EX-22/23/24)。
- [ ] E1.7 (E0.6, E1.6, H1.9, H1.10) 共有 instance/予算、設定移行、stale dry-run/revoked/restore の作者/利用者向け fixture と診断 (EX-31–33)。
- [ ] E1.8 (E0.6, E1.4, H1.11) synthetic evidence/派生/ref/許諾/freshness/cleanup の検証、独立データ評価 (EX-34/35)。
- [ ] E1.9 (E0.6, E1.1, H1.12) language-neutral author scaffold/fixture/独立 report/compatibility matrix・manual bundle release/撤回の検証 (EX-36–38)。
- [ ] E1.10 (E1.5, E1.6, E1.7, E1.8, E1.9, H1.5) 公式・第三者同一fixture、default/Web-only、負荷30並列/24h、文書と実行手順照合 (EX-07/10/18)。
- [ ] E1.11 (E1.10) P0リリースレビュー、OpenSpec strict、必要な実装側cargo検証/監査、catalog metadataのみ任意掲載 (EX-18/19/20)。
## 2. P1 任意隔離Worker（P0には非依存）
- [ ] E2.1 (E1.10, H2.1) 型付きIPC/OS別実効隔離・ライセンス・資源/期限をCoreとPoC (EX-05/16)。
- [ ] E2.2 (E2.1, H2.2) Extractor/Analyzer/Evaluatorと承認済みProviderのfixture、異常応答・cancel・revoke・no networkの試験 (EX-03/04/05/16)。
- [ ] E2.3 (E2.2, H2.3) 独立セキュリティ/品質評価、P1配布採否 (EX-08/18/20)。
## 3. 別審査（P0/P1通常利用の必須条件でない）
- [ ] E3.1 (E0.1) 許諾確認・独立Core ADR/Change・隔離/取得/保持/開示の承認なしに自動Onion検索を有効化しない (EX-08)。
- [ ] E3.2 (E1.11) 更新基盤/marketplace/WASM/remote/VPSを別ADR、必要性・予算・単一ホスト境界から検討 (EX-20)。

## 4. 次版 SPI・追加入口（P0a 非依存）
- [ ] E4.1 (E0.5, H3.1) 独立作者の synthetic composition/競合/型・旧版 fixture、固定 digest を確認 (EX-25–27)。
- [ ] E4.2 (E4.1, H3.2, E2.2) 個別承認済み worker/point の limits/故障/権限境界試験、適合報告 (EX-28/30)。
- [ ] E4.3 (E4.2, H3.3) quality/compatibility/全失敗・コストの独立比較、point の推薦/無効化採否 (EX-30)。
- [ ] E4.4 (E0.5, H3.4) P0b 独立 Change 承認時のみ専用 instance の author/user guide と固定 MCP fixture を同期。未承認は非対応と表示 (EX-29)。

## 5. 任意SDK・供給網（P0a 非依存）
- [ ] E5.1 (E1.11, H4.1) 必要言語の thin wrapper と同一 golden vectors/生成差分、独立作者の DX/保守コストを評価 (EX-32/36/37)。
- [ ] E5.2 (E2.3, H4.2) 承認済み worker の SBOM/provenance/target/隔離・独立適合 report (EX-38)。
- [ ] E5.3 (E1.11, H4.3) metadata/catalog/update の独立審査・運用体制/費用/失効。P0a には自動更新を導入しない (EX-38)。
