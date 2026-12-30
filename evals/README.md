# Evaluation plan

1. Golden queries: Developer / Academic / Security Researchを分離。変更後も従来Web検索をベースラインとして測定。
2. Metrics: success, hit@10, nDCG@10, evidence correctness, version precision, latency(all attempts), token count, memory, disk.
3. Security: unknown capability, permission revoked, Tor unreachable, DNS-leak, redirect policy, secret canary, malicious prompt injection, index TTL, worker crash.
4. Accept only with independent test set and all security leakage checks passing; ranking adjustment requires explicit feedback and approval.
5. 目標値・テスト件数は要承認。未実施の試験を合格済みと書かない。

詳細なHC/EX対応表、提案件数、受入/リリース条件は [conformance.md](../docs/conformance.md)。P0評価はP1/高リスク資料の審査から独立。未許可の実データは使わない。

## Core P0 fixture の再現手順（設計段階）

Core の draft schema/fixture は以下の手順で構造検証できる:

```bash
# Core commit固定
CORE_COMMIT="3d093428fb970bdec251f5289d8b7447f7673d1d"
SCHEMA_URL="https://raw.githubusercontent.com/Lamy210/SearchSpool/${CORE_COMMIT}/openspec/changes/extension-host-contract/contracts/p0-draft.schema.json"
FIXTURE_URL="https://raw.githubusercontent.com/Lamy210/SearchSpool/${CORE_COMMIT}/openspec/changes/extension-host-contract/contracts/p0-fixtures.json"

# SHA-256 検証
curl -sL "$SCHEMA_URL" | shasum -a 256
# 期待: b04e06fdb0573006a5f16802320f3a297e69bd302cbcd015cbe42b071a8c0b7e

curl -sL "$FIXTURE_URL" | shasum -a 256
# 期待: 606af5387c4a1e121cfc3eeed2fc2893d2c2a6ec79afcff984a45984f97046d0

# JSON shape 検証 (要: npm install -g ajv-cli)
curl -sL "$SCHEMA_URL" -o schema.json
curl -sL "$FIXTURE_URL" -o fixtures.json
# fixtures.json の各エントリを schema.json で検証
```

Core p0-fixtures.json の構成（19件、確認日 2026-12-31）:
- 4件: shape valid、期待通り受理（`positive-manifest`, `positive-source`, `positive-profile`, `positive-fileIndex`）
- 11件: shape invalid、期待通り拒否（例: `unknown-capability`, `self-authorization`, `worker-in-P0`, `bad-digest`）
- 4件: shape は valid だが意味的規則で拒否すべきケース（例: `unknown-adapter`, `unowned-source`, `path-normalization-required`, `undeclared-grant`）。fixture に `semantic_expect` フィールドは存在せず、拒否理由は `id` と `value` の内容から導出する。Core の構造検査だけでは拒否されないため、semantic gate が必須であることを示す。
