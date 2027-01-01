## ADDED Requirements

### Requirement: LC-01 Dry-Run 出力契約
ライフサイクル操作の dry-run は（SHALL）現在の状態、適用後の状態、結果、理由、権限 delta を含む JSON を返さなければならない。

#### Scenario: install dry-run success
- **GIVEN** 有効な manifest と fixture を持つパッケージ
- **WHEN** `install --dry-run` を実行
- **THEN** `{"action":"install","current_state":"uninstalled","target_state":"staged","result":"success","permission_delta":{...}}` を返す

#### Scenario: install dry-run denied by permission
- **GIVEN** 未許可 capability を含む manifest
- **WHEN** `install --dry-run` を実行
- **THEN** `{"result":"denied","reason":"unapproved-capability:xxx"}` を返し、状態遷移しない

### Requirement: LC-02 権限拡大更新の承認待ち（EX-14）
新バージョンに新規 capability が含まれる場合、システムは（SHALL）旧バージョンを維持し、operator の明示承認まで新権限を付与してはならない。

#### Scenario: update with new capability
- **GIVEN** v1.0 が enabled、v1.1 に新 capability `source.declare.private-api` を追加
- **WHEN** `update --dry-run` を実行
- **THEN** `{"result":"pending-approval","permission_delta":{"added":["source.declare.private-api"]},"current_state":"enabled","target_state":"update-pending"}` を返す

#### Scenario: update without permission change
- **GIVEN** v1.0 が enabled、v1.1 に権限変更なし
- **WHEN** `update --dry-run` を実行
- **THEN** `{"result":"success","target_state":"enabled"}` を返し、即時適用可能

### Requirement: LC-03 撤回による強制無効化（EX-19）
撤回信号を受信したパッケージは（SHALL）即座に revoked 状態に遷移し、再有効化をブロックしなければならない。

#### Scenario: revocation of enabled package
- **GIVEN** パッケージが enabled 状態
- **WHEN** catalog から撤回信号を受信（`revoke --dry-run`）
- **THEN** `{"action":"revoke","current_state":"enabled","target_state":"revoked","result":"success","reason":"security"}` を返し、適用時は即座に revoked へ遷移する

#### Scenario: transition from revoked is blocked
- **GIVEN** パッケージが revoked 状態
- **WHEN** `enable` または `update` を試行
- **THEN** `{"result":"blocked","reason":"cannot-transition-from-revoked"}` を返し、状態変更しない

#### Scenario: revoke on already revoked package is idempotent
- **GIVEN** パッケージが revoked 状態
- **WHEN** `revoke --dry-run` を再実行
- **THEN** `{"action":"revoke","current_state":"revoked","target_state":"revoked","result":"success"}` を返す（no-op）

### Requirement: LC-04 設定上書きの権限内制限（EX-12）
設定上書きは（SHALL）現在の実効権限内のみで許可され、未許可 source や budget 上限超過を含む場合は拒否しなければならない。

#### Scenario: profile override exceeds budget
- **GIVEN** operator policy で budget上限が 1000 tokens/day
- **WHEN** profile が 1500 tokens/day を要求
- **THEN** `{"result":"denied","reason":"budget-exceeded:requested=1500,limit=1000"}` を返す

#### Scenario: profile override uses unapproved source
- **GIVEN** source `private-db` が未許諾
- **WHEN** profile が `private-db` を含む
- **THEN** `{"result":"denied","reason":"unapproved-source:private-db"}` を返す

### Requirement: LC-05 Rollback の状態復元
rollback 操作は（SHALL）指定された過去バージョンの状態を復元し、権限 delta を逆方向に適用しなければならない。

#### Scenario: rollback to previous version
- **GIVEN** v1.1 が enabled、v1.0 が履歴に存在
- **WHEN** `rollback --to v1.0 --dry-run` を実行
- **THEN** `{"result":"success","target_state":"enabled","permission_delta":{"removed":["new-cap"],"added":[]}}` を返す

### Requirement: LC-06 Remove の完全削除
remove 操作は（SHALL）パッケージの全ローカル metadata を削除し、状態を uninstalled に戻さなければならない。

#### Scenario: remove enabled package
- **GIVEN** パッケージが enabled 状態
- **WHEN** `remove --dry-run` を実行
- **THEN** `{"result":"success","target_state":"uninstalled"}` を返し、警告に "all local metadata will be deleted" を含む
