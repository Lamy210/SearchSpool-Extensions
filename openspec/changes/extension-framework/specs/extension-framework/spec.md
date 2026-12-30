## ADDED Requirements

### Requirement: EX-01 宣言的拡張登録
システムは（SHALL）拡張マニフェストと互換契約を検証し、未対応バージョンや未知の能力を拒否する。
#### Scenario: 未対応manifest
- **WHEN** contract_versionが未対応、または未宣言能力が要求される
- **THEN** 拡張を有効化せず理由を記録する。

### Requirement: EX-02 オプトイン検索プロファイル
システムは（SHALL）検索プロファイルで有効な情報源・拡張を明示指定できるようにし、プロファイル切替で利用権限を拡大してはならない。
#### Scenario: 未認可情報源
- **WHEN** profileが未承認sourceを参照する
- **THEN** 当該sourceへの送信を行わない。

### Requirement: EX-03 コア安全境界の維持
システムは（SHALL）Core側で取得URL・Tor経路・SSRF・robots・通信予算・キャッシュ権限を検査する。
#### Scenario: Tor停止
- **WHEN** Tor必須のsourceでTor経路が利用不可
- **THEN** 直接接続に切り替えず拒否する。

### Requirement: EX-04 根拠の型付き返却
システムは（SHALL）版・時刻・出典・通信経路・保持条件・検証状態を根拠に付与する。
#### Scenario: 欠落メタデータ
- **WHEN** 必須出典情報を付与できない
- **THEN** 信頼できる出典として自動昇格せず不完全を表示する。

### Requirement: EX-05 Workerの制限と縮退
システムは（SHALL）外部workerを任意とし、隔離・資源上限・時間制限を確認し、失敗時に既存検索を維持する。
#### Scenario: 隔離不能
- **WHEN** 必須隔離が利用できない
- **THEN** 対象workerを拒否しCore検索を継続する。

### Requirement: EX-06 許諾・保存・開示
システムは（SHALL）情報源ごとに取得権限・保存期限・開示権限を独立して管理する。
#### Scenario: 許諾撤回
- **WHEN** sourceの取得または保持許可が失効する
- **THEN** 再取得を停止し、許可されない索引・refから内容を返さない。

### Requirement: EX-07 互換性と品質
システムは（SHALL）拡張無効時に既存MCPとデフォルトビルドを維持し、品質・セキュリティの回帰を独立評価する。
#### Scenario: 拡張なし
- **WHEN** 拡張が導入されていない
- **THEN** 既存のSearchSpool検索ツールが従来どおり動作する。

### Requirement: EX-08 高リスク資料
システムは（SHALL）高リスク資料の取得を許諾済み・明示有効の情報源に限定し、隔離と非実行抽出を必要とする。
#### Scenario: 未審査Onion検索
- **WHEN** 情報源の利用許諾が未確認またはTor検索経路が未検証
- **THEN** 自動収集せず拒否する。

### Requirement: EX-09 評価データとランキング
システムは（SHALL）ソースごとの成功・失敗を計測し、ランキング変更は明示評価と管理者承認後に公開する。
#### Scenario: 未承認スコア
- **WHEN** 評価未合格のランキング設定が登録される
- **THEN** 運用中の設定は変更しない。

### Requirement: EX-10 第三者の独立配布
パッケージ作者は（SHALL）公式・第三者を同じ公開manifest/fixtureで検証でき、利用者はCore再ビルドなしでローカルbundleを選択できる。
#### Scenario: 非公式パッケージ
- **WHEN** 第三者がcompatibleな設定型bundleを提示
- **THEN** 公式と同じ検証・operator承認を経た場合のみ導入可能とする。

### Requirement: EX-11 Manifest版管理と衝突
システムは（SHALL）Core正本のpackage/schema/contract/Core対応版、publisher identity、digestを独立評価し、同一id/versionの不整合を拒否する。
#### Scenario: 同名衝突
- **WHEN** 公式名を別publisherが使用又は同一版のdigestが異なる
- **THEN** 衝突として拒否し既存パッケージを保持する。

### Requirement: EX-12 明示的な権限と構成
拡張は（SHALL）必須・任意capabilityおよびsourceを宣言し、最小権限を選択可能にする。設定上書きは現在の実効権限内のみ。
#### Scenario: 設定上書き
- **WHEN** ユーザー指定profileが未許可sourceやbudget上限超過を含む
- **THEN** 設定拒否・制限結果を明示し許諾は変更しない。

### Requirement: EX-13 署名と配布整合性
パッケージは（SHALL）全ファイル・manifest・版・trust identityを拘束する署名・固定digestを使用し、掲載/人気/署名済みを利用許可と同一視しない。
#### Scenario: 改ざんbundle
- **WHEN** ファイル改ざん、未承認鍵、未知issuer又はmanifestとの不一致がある
- **THEN** stageを拒否し実行・権限付与を行わない。

### Requirement: EX-14 ライフサイクルと更新
拡張の配布手順は（SHALL）明示install・disable・update・rollback・removeを支援し、更新時の権限差分と再承認を必要とする。
#### Scenario: 権限拡大更新
- **WHEN** 新バージョンに新規capabilityが含まれる
- **THEN** 明示承認まで旧有効版を維持し新権限を付与しない。

### Requirement: EX-15 MCPと利用方法
パッケージは（SHALL）既存Coreの統合検索契約から利用でき、既存Web専用/無効時とMCPツール定義を変更しない。
#### Scenario: 無効またはWeb専用
- **WHEN** operatorがプロファイルを指定しない又はlocal-search非対応
- **THEN** 従来ツールと検索を維持し拡張を公開しない。

### Requirement: EX-16 型付き入出力と障害
実行型を採用する場合、作者は（SHALL）Coreの型付きIPC、能力交渉、期限・取消・結果上限、redacted errorに従い、未対応型を拒否する。
#### Scenario: 不正メッセージ
- **WHEN** deadline超過又はschema違反のworker応答
- **THEN** 当該worker結果を棄却しCore側のpartial扱いとする。

### Requirement: EX-17 Sourceの許諾とprovenance
作者は（SHALL）機械取得許諾・利用条件・保持・再配布・鮮度・source authorityを提案し、Coreのoperator policy判定を尊重する。
#### Scenario: 許諾未確認
- **WHEN** source metadataに許諾根拠や確認時点がない
- **THEN** 自動取得は許可されずunknownとする。

### Requirement: EX-18 公開conformanceと評価
配布パッケージは（SHALL）Core契約版と対応する肯定/拒否fixture、品質・資源・安全テスト結果、license、既知制約を提供する。
#### Scenario: fixture未合格
- **WHEN** 権限・漏洩・互換性・品質の必須fixtureに失敗する
- **THEN** 推奨カタログ掲載・リリースを保留する。

### Requirement: EX-19 カタログと撤回
公式カタログは（SHALL）metadata、発行者、配布元、固定digest、確認時点・状態を公開し、撤回/失効理由を通知可能にする。無効化はCoreで執行する。
#### Scenario: 撤回版
- **WHEN** 掲載済み版が撤回・署名失効と判明
- **THEN** 新規推薦を停止しCore operatorに失効情報を提示して利用を遮断する。

### Requirement: EX-20 段階導入と保守
開発は（SHALL）P0宣言型を実行型から分離し、公開I/F変更を両リポジトリでreviewする。P1+は独立採用ゲートとする。
#### Scenario: 隔離未実証
- **WHEN** P1がOS隔離や法的許諾の受入を満たさない
- **THEN** P1を無効のままとしP0への依存を追加しない。

### Requirement: EX-21 契約成果物の固定
拡張作者は（SHALL）Coreのschema/fixture/commit/digest・対象Core/featureを公開し、構造検査と意味/信頼/配布承認を別結果として報告する。
#### Scenario: 契約成果物の不一致
- **WHEN** 作者のschema版又はdigestがCore対応契約と一致しない
- **THEN** 互換性合格を表示せず版の修正を求める。

#### Scenario: 構造合格のみ
- **WHEN** 形状検査だけに合格している
- **THEN** semantic、署名、runtime等を未検証として示す。

### Requirement: EX-22 作者宣言の境界
作者は（SHALL）自己namespace内source/profileを宣言し、未登録adapter、自己許諾、他packageへの暗黙依存を実効権限と見なさない。
#### Scenario: 自己許諾
- **WHEN** 作者がgrant又は許諾済みstatusをauthor dataに含める（例: `source.permission_status: "approved"`）
- **THEN** P0形式として拒否しoperator独立承認を要求する。Core schema の `permission_status` は `"const": "unknown"` のみ許容し、`"approved"` 等の自己宣言値は shape gate で拒否される（Core fixture `self-authorization` で確認、検証日 2026-12-31）。

#### Scenario: 未対応adapter
- **WHEN** schemaがvalidでもadapterがCoreに未登録である
- **THEN** sourceを使用不可として示す。

### Requirement: EX-23 独立した導入実例と診断
作者は（SHALL）検証用非実行fixture、operatorによる導入/profile選択・複数拡張合成・停止手順と未対応MCP環境を説明する。
#### Scenario: 選択不能
- **WHEN** 利用者が未対応instanceを選ぶ
- **THEN** 別経路へ切替を案内せず明示診断と対応条件を提示する。

#### Scenario: 全source失敗
- **WHEN** profileのsourceがすべて停止する
- **THEN** 0件ヒットと区別しunavailableとする。

### Requirement: EX-24 移行と診断報告
作者は（SHALL）版/権限/profile/sourceの変更差分、更新・再承認・失効時の手順を公開し、Core policy/lock/世代境界を越えない。
#### Scenario: 旧契約から更新
- **WHEN** 版又はsourceが変更され既存lockで使用できない
- **THEN** 新規bundle/再承認を案内しユーザー権限を自動継承しない。

#### Scenario: 障害報告
- **WHEN** ユーザーが互換性/失効問題を報告する
- **THEN** 対象contract/fixture/版とredacted errorのみを要求し機密本文を収集しない。

### Requirement: EX-25 作者の拡張ポイント宣言
作者は（SHALL）Core の公開 SPI/point registry と対応版を宣言し、Core 内部 API/ABI/MCP や正本 policy/Evidence を置換する能力を宣言してはならない。
#### Scenario: 未登録 point の作者
- **WHEN** 必要な拡張点が現行 Core に存在しない
- **THEN** Core の独立 point 提案を案内し任意実行・通信で補わない。

### Requirement: EX-26 次版契約と移行
作者は（SHALL）point/contract/schema digest、型、cardinality、必須/任意情報と互換範囲を公開し、新しい SPI を既存 0.1.0 author schema に独自追加しない。
#### Scenario: 旧版非互換
- **WHEN** 新型又は unknown mandatory point が旧 Core で未対応である
- **THEN** incompatible と表示し旧版を上書きしない。

#### Scenario: 型違い
- **WHEN** 選択した contribution の入力型が承認済み stage と一致しない
- **THEN** 合成不可の条件と対応版を提示し互換性合格にしない。

### Requirement: EX-27 合成とカスタマイズ
作者/配布文書は（SHALL）operator が承認済み contribution/source を明示選択、固定順、予算削減、必須/任意の指定で合成する条件を説明し、作者同士の直接呼出しや暗黙の優先上書きを要求しない。
#### Scenario: 競合する構成
- **WHEN** 二つのパックを組み合わせると単一 slot 又は依存関係が競合する
- **THEN** 明示選択/構成修正を求め自動上書きしない。

### Requirement: EX-28 限界と失敗報告
作者は（SHALL）入力/出力量・時間/資源・利用許諾・費用の上限/unknown と failure semantics を明記し、Core の共有予算、policy、cancel、provenance を遵守する。
#### Scenario: 合算上限
- **WHEN** 複数の選択済み contribution の要求が host/request の残上限を越える
- **THEN** 実行を追加せず、limit diagnostics と任意部分の欠測を説明する。

#### Scenario: 未信頼の提案
- **WHEN** 提案 metadata/score/ref が Core 契約を満たさない
- **THEN** 正本に採用せず不正提案として記録し、権限の拡大を求めない。

### Requirement: EX-29 profile 専用入口候補
配布文書は（SHALL）P0a の現行公開条件と P0b 独立審査候補を明確に区別する。新入口採用時も固定 Host tool のみとし、作者ごとの tool 注入を許さない。
#### Scenario: P0b 未提供
- **WHEN** workspace 非依存の独立 profile 検索を希望する利用者の Core が P0b 非対応である
- **THEN** 未対応と説明し既存 Web tool や任意 endpoint を代用として提示しない。

### Requirement: EX-30 個別 point の認証
作者は（SHALL）追加 point と合成の適合報告を段階別に分け、旧版回帰・評価・権限の独立 gate を通過するまで推奨/自動有効化しない。
#### Scenario: 追加機能の評価不足
- **WHEN** point の隔離/性能/品質/互換試験が未実施又は未達である
- **THEN** 該当 point の配布/推薦を保留し、P0a の独立利用条件を維持する。

### Requirement: EX-31 複数インスタンス利用
作者向け/利用者向け文書は（SHALL）operator が同一共有 state の Core instance を利用する条件、共有予算/失効/診断を明示し、独立 quota や grant の複製を利用可能と説明しない。
#### Scenario: 同時利用
- **WHEN** 二つの profile instance が同じ host/provider 予算を使用する
- **THEN** Core の共有上限と利用不能/partial を案内し別 instance で制限を避けない。

#### Scenario: 協調不能
- **WHEN** 共有 state/互換 protocol を確認できない
- **THEN** 該当構成を未対応と表示し独立 state で認可を復活させない。

### Requirement: EX-32 設定の責務と型
作者は（SHALL）0.1.0 author data、operator 設定、次版 point config を区別し、対応型/default/単位/merge/変更条件を文書化し未承認の任意 field を追加しない。
#### Scenario: 旧契約に新しい設定
- **WHEN** 利用者が 0.1.0 で未対応の config schema 又は point-specific field を選択する
- **THEN** 非対応を明示し Core の別契約承認を要求する。

### Requirement: EX-33 変更時の診断
作者は（SHALL）設定/版変更に伴う source/権限/資源/再起動/再索引差分を示し、operator の expected generation と再承認、失効を維持した復旧に従う。
#### Scenario: 古い設定差分
- **WHEN** operator の dry-run/diff が現行 generation と一致しない
- **THEN** 再計画を案内して自動適用/旧権限復活を行わない。

### Requirement: EX-34 情報源と派生根拠
作者は（SHALL）許諾/出典/版/鮮度/保持・開示制約、派生 parent/ref/変換条件を提示し、未知の権利を許可へ変換せず Core の認可を尊重する。
#### Scenario: 派生根拠の失効
- **WHEN** 必要な元情報源が撤回又は期限切れになる
- **THEN** 派生データを有効と報告せず Core の論理遮断/再評価を要求する。

#### Scenario: 未確認の出典
- **WHEN** 情報源の取得又は保持許諾を確認できない
- **THEN** 作者が自己許諾・自動取得・保存を指示しない。

### Requirement: EX-35 運用報告と独立評価
作者は（SHALL）cleanup の状態、独立 corpus/評価条件、出典/版/unknown、全失敗、redacted diagnostics を報告し、未検証の品質や削除完了を主張しない。
#### Scenario: cleanup 未完了
- **WHEN** 物理削除が保留又は検証不能である
- **THEN** 遮断と削除完了を区別し pending/unknown を提示する。

### Requirement: EX-36 SDK と独立開発
作者は（SHALL）Core 所有の immutable language-neutral 契約で開発でき、公式/非公式に共通 fixture/diagnostics を使う。wrapper は任意であり内部 ABI の直接依存を必要としない。
#### Scenario: 独自 wrapper 不一致
- **WHEN** wrapper の schema/fixture digest 又は対象 Core version が不一致である
- **THEN** compatibility 不合格を表示し承認済み成果物へ更新又は独立再検査を案内する。

### Requirement: EX-37 検証結果の分離
作者は（SHALL）shape、semantic、trust、operator、runtime/security、quality の pass/fail/skipped/unknown と artifact/環境/契約版を別 record に示し、synthetic simulation を実行時合格と混同しない。
#### Scenario: shape/simulation だけ合格
- **WHEN** Core trust/permission/実機確認が未実施である
- **THEN** 実際の利用可否/隔離/互換について合格と報告しない。

### Requirement: EX-38 配布と供給網
作者は（SHALL）immutable artifact/署名/発行者/対応範囲/ライセンス/撤回窓口を公開し、実行型成果物は追加 provenance/SBOM/隔離評価を要求する。自動更新/marketplace は別審査とする。
#### Scenario: 実行型の証跡不足
- **WHEN** P1 worker の artifact provenance 又は runtime safety の審査が不足する
- **THEN** 対象の推薦/配布承認を保留し P0a 手動利用を妨げない。

#### Scenario: カタログ未審査
- **WHEN** P2 update/catalog の trust/失効/運用が未承認である
- **THEN** metadata としてのみ扱い、自動取得・有効化・更新しない。
