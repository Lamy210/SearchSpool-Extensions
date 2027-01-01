# E1.2 Lifecycle Dry-Run 設計

## 概要
P0 におけるライフサイクル操作は、**宣言的 metadata の状態遷移**としてモデル化する。実際のコマンド実行やファイルシステム操作は行わず、dry-run 出力として「現在の状態」「適用後の状態」「拒否理由」を JSON で表現する。

## 状態遷移モデル

### ライフサイクル状態
| 状態 | 説明 |
|---|---|
| `uninstalled` | パッケージがローカルに存在しない |
| `staged` | バンドル検証済み、有効化待ち |
| `enabled` | operator が明示的に有効化、検索に使用可能 |
| `disabled` | operator が無効化、検索から除外 |
| `revoked` | 撤回/失効により強制無効化、再有効化不可 |
| `update-pending` | 新バージョンあり、権限差分の承認待ち |

### 遷移ルール
```
uninstalled → staged       : install (shape+semantic gate pass)
staged      → enabled      : operator explicit approval
enabled     → disabled     : operator disable
disabled    → enabled      : operator re-enable
enabled     → update-pending : new version with permission delta
update-pending → enabled   : operator approve new permissions
update-pending → enabled   : operator reject (keep old version)
enabled     → revoked      : catalog revocation signal
*           → revoked      : mandatory revocation override
revoked     → *            : BLOCKED (cannot transition out)
```

## Dry-Run 出力フォーマット

dry-run は以下の JSON 構造を返す：

```json
{
  "action": "install | enable | disable | update | rollback | remove",
  "package_id": "string",
  "current_state": "uninstalled | staged | enabled | disabled | revoked | update-pending",
  "target_state": "string | null",
  "result": "success | denied | blocked | pending-approval",
  "reason": "string | null",
  "permission_delta": {
    "added": ["capability:string"],
    "removed": ["capability:string"],
    "unchanged": ["capability:string"]
  } | null,
  "warnings": ["string"]
}
```

### 結果の意味
| result | 説明 |
|---|---|
| `success` | 状態遷移が有効、適用可能 |
| `denied` | 権限制御または policy により拒否 |
| `blocked` | 撤回済みなど永久ブロック |
| `pending-approval` | 権限拡大のため operator 承認待ち |

## 権限モデル（EX-12）

### 最小権限原則
- 拡張は manifest で必須・任意 capability を宣言する
- 設定上書きは現在の実効権限内のみ許可
- 未許可 source や budget 上限超過を含む profile は拒否

### 権限拡大更新（EX-14）
- 新バージョンに新規 capability が含まれる場合：
  - `update-pending` 状態に遷移
  - 旧バージョンを維持
  - operator の明示承認まで新権限を付与しない
- 権限縮小または変更なしの更新は即時適用可能

## 撤回と失効（EX-19）

### 撤回 metadata schema
```json
{
  "package_id": "string",
  "version": "string",
  "revoked_at": "ISO8601 timestamp",
  "reason": "security | license-violation | integrity-failure | author-request",
  "detail": "string (human-readable explanation)",
  "digest": "SHA-256 hex string"
}
```

### 撤回の振る舞い
- 撤回信号受信時、対象パッケージは即座に `revoked` に遷移
- 新規推薦を停止
- operator に失効情報を提示
- `revoked` からの遷移はすべてブロック

## P0 の制約
- ランタイム/CLI は実装しない
- 状態遷移は宣言的 JSON metadata のみで表現
- 検証は fixture + スクリプトによる静的チェック
- Core の権限や契約を変更しない
- language-neutral（JSON Schema 2020-12）

## セキュリティ考慮事項
- dry-run 出力に秘密情報を含めない
- 撤回理由は operator のみが閲覧可能
- 権限 delta は明示的に表示し、隠蔽しない
- unknown/untrusted capability は常に拒否
