# SearchSpoolとの統合・利用ガイド（設計/未実装）

## 正本と連携先
- [SearchSpool PR #45](https://github.com/Lamy210/SearchSpool/pull/45) の既存R01–R18はそのまま維持。
- Coreの独立した [extension-host-contract](https://github.com/Lamy210/SearchSpool/tree/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract) がHC-01–30と [IFの正本](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/interface-contract.md) を所有。
- 本リポジトリの [extension-framework](../openspec/changes/extension-framework/proposal.md) は作者/配布/評価のEX-01–38を規定。相互に循環した実装依存を作らない。Core P0→配布P0、P1は独立ゲート。

## どのように使うか
```mermaid
flowchart TD
 A[GitHub 公式・第三者・自作パッケージ] --> B[ローカルoperatorが検証]
 B --> C[インストール済み・無効]
 C --> D[必要権限/利用条件を確認・承認]
 D --> E[プロファイルを明示選択]
 E --> F[SearchSpool Core]
 G[Claude Code / OpenCode / その他MCP client] --> F
 F --> H[既存検索・source adapter]
 F --> I[既存index・Evidence・rank]
 H --> I
 I --> G
```
MCPは既存のツールだけを利用する。profileは指定されたCoreインスタンス内の統合search機能で利用（local-search/登録workspaceなど既存公開条件を満たす場合）。既存Web4ツールは変更なし、第三者ツールの自動公開もなし。インストール・権限変更はエージェントではなくoperatorの管理CLIから行う。複数用途を使う場合はoperatorが選んだprofileでインスタンスを構成できる（同一OS利用者/同一ホスト、状態/予算ポリシーを分離）。通常のMCPクライアント設定方式の互換性はPoCで確認。

## 想定操作（コマンド名案であり実行不可・未実装）
| 操作 | IF/CLI案 | 効果・確認内容 |
|---|---|---|
| 1. 確認 | extensions discover / inspect | ローカル/明示catalog metadataのみ。作者・対応版・必要権限・署名・license |
| 2. 検査 | extensions verify | 署名/固定digest/schema/source policyのdry-run。状態はまだ変わらない |
| 3. 導入 | extensions install --file | 検証済みbundleをdisabledで登録。コード実行/自動有効化なし |
| 4. 承認 | extensions grant / enable | 版・digest・scope・期限、sourceごとの許諾/予算をoperatorが承認 |
| 5. 構成 | profiles list / inspect / validate | 実効source/ランキング・予算/未承認部分を確認 |
| 6. 利用 | 起動引数 --profile <id> | 選択済みoperator profileで検索。MCP tool定義は変わらない |
| 7. 運用 | extensions list / doctor / disable | health、degraded、権限、資源、任意停止を確認 |
| 8. 更新 | extensions update / rollback / remove | 署名、版差分、再承認、失効拒否、保持/削除確認 |

初期はローカルbundleの管理だけ（自動download/updateはしない）。catalog閲覧も明示操作。管理CLIはMCPツールにならない。SDK/CLI名称はレビュー確定前の案。

## カスタマイズの優先順位
Core hard policy > operator grants/source policy > manifest要求/declared bounds > 選択profile > queryの絞り込み。下位層は上位層を拡大不可。プロファイルが複数のパッケージを参照するときはlockされた版・digestで選択。矛盾、循環（P0拡張依存は空）、重複id、未知capability、未許可sourceを可視化し、必須条件不成立ならprofileをactivateしない。optional sourceの欠測はpartialとして記録し、別の原因の検索結果と混同しない。独立したprofileに設定のoverride案（language、freshness、source selection、rank preset、budget削減）を持たせる。権限・実行・ネットワーク・保持のoverrideは禁止。

## 例（実データ収集なし）
- 一般技術検索: 開発者が承認済みの公開公式文書sourceを選択し、既存adapter・ランキングを使用。
- OSS依存関係調査: 承認済み公開advisoryの根拠を、ローカルworkspaceの依存名/版とCore側で照合する。秘密workspace情報は外部へ送らない。
- 社内文書: operatorが許可したローカル文書だけをCoreが索引化。拡張へroot pathやDBへの直接権限を与えない。
- セキュリティ研究: 公開技術資料/許諾済み脅威情報を検証付きEvidenceへ変換し、対策チェックリスト・回帰テスト候補にする。実行・悪性コンテンツ取得・攻撃手順生成・Onion自動収集は対象外。

## 非互換の禁止
既存MCP schema変更、default bundle依存追加、必須有料API/LLM、Tor ADR違反・ネットワーク回避、索引正本の二重化、R08/R10/R11/R12との重複、クロスホスト認可伝播を禁止。新機能は別Changeで審査。

## 現行コード接点と複数拡張の利用
[Core接続・運用契約](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/integration-sequences.md) は現行SearchBackend/Engine/Config/CLI Setup/MCPの実コード確認と後続接点を規定。作者profileを複数packageで暗黙混合せず、operatorが固定lockを明示選択する。従来Web-only toolでは専門profileを利用できず、未対応を診断する。profileごとのinstance利用とCLIの流れは[第三者workflow](third-party-workflow.md)を参照。既存MCP schemaを変える入口の追加は別Change・レビューが必要。

## 追加のカスタマイズ
[合成ガイド](composition-guide.md) の手順で、既存 P0a の operator source/profile 選択を利用する。承認済み次版のみ型付き stage を選べる。workspace なしの専門公開検索は Core の [P0b 固定入口候補](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/profile-search-option.md) を別 Change で審査し、承認されるまで未対応。既存 Web-only で使えると案内しない。MCP tool の作者別追加は不可。P0b は profile 指定で公開 source を検索する固定 MCP 入口（既存 tool の parameter 拡張または別 tool）の候補。

## 複数インスタンス・設定更新
[operator 設定](operator-configuration.md) と Core の [共有 state](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/shared-state-and-coordination.md) を参照。profile ごとの process が独立した予算/権限を増やさない。dry-run の expected generation、失効、復元、状態診断を同一ホストで検証する。P0b 未承認、既存 Web-only の contract は維持。
