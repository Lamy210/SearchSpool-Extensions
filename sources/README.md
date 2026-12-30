# Source registry

Sourceごとに名称、公式URL、データ形式、利用規約/ライセンス、機械取得許可、レート制限、認証、保持期限、再配布可否、最終確認日時、責任者、通信経路、情報の信頼性を記録する。収集許可がunknownなら自動取得しない。

候補: CWE、CAPEC、D3FEND、MITRE ATT&CK、OSV、CISA KEV、Openwall、Phrack、JPCERT/CC等。**候補として列挙するだけでは自動収集を許可しない**。

## Source提案と実効ポリシー
Source recordの型は [Core IF](https://github.com/Lamy210/SearchSpool/blob/3d093428fb970bdec251f5289d8b7447f7673d1d/openspec/changes/extension-host-contract/interface-contract.md)。供給元・category・canonical authority・approved adapter ID・取得/保持/開示範囲・許諾根拠と確認時点・限度・transport policy・信頼性の提案を提出する。operatorが独立審査・登録しなければ権限は発生しない。未対応・不明時はsource unavailable。情報源追加と通信/adapterの新設は別の変更として扱う。高リスク資料やOnion自動検索は現行ADRを維持し別設計・許諾なしに実行しない。
