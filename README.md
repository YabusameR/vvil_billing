# vvil_billing

職業の人が、近くのお客さんに請求書を送るリソースです。お客さんは sky_phone の請求書アプリで払い、お金は職業の口座に入ります。

[English](#english)

## できること

- 職業ごとの料金表から選ぶか、自由に書く
- 支払い期限を選べる
- 送った請求書の一覧と取り消し。ボスは職業全体の分を見られる
- 払われたお金は、定期的に職業の口座へ移す（Renewed-Banking / qb-banking / esx_addonaccount）

## 必要なもの

- [ox_lib](https://github.com/overextended/ox_lib)
- [oxmysql](https://github.com/overextended/oxmysql)
- qbx_core / qb-core / es_extended のどれか（自動で見分けます）
- sky_phone（請求書アプリ）

## 入れ方

1. `vvil_billing` フォルダを `resources` に入れます
2. `server.cfg` に `ensure vvil_billing` を足します（上の必要なものより後）
3. `config.lua` で言語（`Config.Locale = 'ja'`）と設定を変えます

データベースの表は、はじめて動かしたときに自動で作られます。

## コマンド

| コマンド | 内容 |
| --- | --- |
| `/bill または /invoice` | 請求書のメニュー |

## 状態

サーバー側の計算は自動テストで確かめました。ゲームの中での動作確認は、これからです。

## もとにしたもの

[FiveTownJP](https://github.com/FiveTownJP) の ft_billing の機能を参考に、コードは新しく書きました。

## English

Lets job members send invoices to nearby customers. Customers pay in the sky_phone billing app and the money goes to the job's shared account.

### Features

- Pick from a price list per job or write your own
- Selectable payment terms
- List and cancel sent invoices. Bosses see the whole job
- Paid money is moved to the job account regularly (Renewed-Banking, qb-banking or esx_addonaccount)

### Requirements

- [ox_lib](https://github.com/overextended/ox_lib)
- [oxmysql](https://github.com/overextended/oxmysql)
- qbx_core, qb-core or es_extended (detected automatically)
- sky_phone (billing app)

### Installation

1. Put the `vvil_billing` folder in `resources`
2. Add `ensure vvil_billing` to `server.cfg`, after the requirements
3. Set the language (`Config.Locale`) and options in `config.lua`

Database tables are created on first start.

### Commands

| Command | What it does |
| --- | --- |
| `/bill or /invoice` | Invoice menu |

### Status

Server logic is covered by automated tests. It has not been tested in game yet.

### Credits

Inspired by the features of ft_billing by [FiveTownJP](https://github.com/FiveTownJP). The code was written from scratch.

### License

MIT
