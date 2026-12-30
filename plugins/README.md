# Optional plugins — design taxonomy

P0: source.declare、profile.select、rank.preset、provider.search（既存approved Core adapterのみ）。P1: 隔離されたprovider/extractor/analyzer/evaluator workerをPoC後に審査。任意コード、MCP tool注入、OS/通信/秘密への直接アクセスは禁止。具体的な型・registry・IPCは [Core IF](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/interface-contract.md)、独立した第三者の配布は[作者ガイド](../docs/authoring.md)。すべて未実装。
