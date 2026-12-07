# 拡張の作り方 🧩

[English](extensions.md)

Oboro の拡張は、**`oboro_〇〇` という名前の Mojo のフォルダと、説明書 `oboro.toml` だけ**でできています。
特別なビルドや登録は不要です。GitHub に置けば、誰でも1行で追加できます。

> 🚧 拡張の仕組みは第1版です。Mojo 公式のパッケージ管理ができたら、そちらにも載せられるようにする予定です。この約束ごとは、そのまま使えるように作っています。

## 1. お手本をコピーする

[docs/extension-template](extension-template) を丸ごとコピーして、自分のリポジトリにします。

```
oboro_hello/              ← リポジトリ（名前は自由）
├── oboro.toml            ← 説明書（必須）
├── README.md
├── LICENSE               ← 自分で選んで置く
├── oboro_hello/          ← コード本体。名前は oboro.toml の name と同じにする
│   └── __init__.mojo
├── examples/hello.mojo
└── tests/test_hello.mojo
```

`oboro_hello` を、自分の拡張の名前に置き換えてください（例：`oboro_weather`）。`hello` の付いたファイル名も変えてください。

## 2. `oboro.toml` を書く

```toml
name = "oboro_weather"      # oboro_ で始める。小文字・数字・_ だけ
version = "0.1.0"
description = "Rain and sun change how NPCs feel / 天気で NPC の気分が変わる"
authors = ["Your Name"]
license = "Apache-2.0"
homepage = "https://github.com/you/oboro_weather"
mojo = "1.2"                # 動作確認した Mojo のバージョン
needs = []                  # AI を使うなら "ai"、画面を使うなら "screen"
```

| 項目 | 意味 |
|---|---|
| `name` | `import` するときの名前。公式の拡張（`oboro_ai`、`oboro_screen`）と同じ名前は使えません |
| `mojo` | 違うバージョンの Mojo で追加すると、注意が表示されます |
| `needs` | 必要なコンテナ。追加した人に、どのコンテナで動かせばいいか表示されます |

## 3. コードを書く

`oboro_weather/__init__.mojo` に書きます。Oboro の本体はそのまま使えます。

```mojo
from oboro.shiori import MemoryBook
from oboro_screen import Screen     # needs = ["screen"] のとき
```

ファイルが増えたら、同じフォルダに `.mojo` ファイルを足して、`__init__.mojo` から `from .rain import ...` のように読み込みます。

## 4. 確かめる

作っている拡張は、Oboro のリポジトリの中の `my-extensions/` に置きます（例：`my-extensions/oboro_weather`）。Docker の中からは、リポジトリの外のフォルダが見えないためです。`my-extensions/` は Git で無視されるので、Oboro 側にうっかりコミットすることはありません。

形を確かめます。

```bash
docker compose run --rm mojo python tools/oboro.py check my-extensions/oboro_weather
```

`OK` と出れば、形は正しいです。テストは、自分の拡張のフォルダを `-I` に足して実行します。

```bash
docker compose run --rm mojo mojo run -I src -I my-extensions/oboro_weather my-extensions/oboro_weather/tests/test_weather.mojo
```

手元のフォルダのまま、追加を試すこともできます。

```bash
docker compose run --rm mojo python tools/oboro.py add my-extensions/oboro_weather
```

## 5. 公開する

1. GitHub に push します。
2. バージョンを決めたら、タグを付けておくと親切です（例：`v0.1.0`）。
3. 使う人は、次のコマンドで追加できます。

```bash
docker compose run --rm mojo python tools/oboro.py add https://github.com/you/oboro_weather@v0.1.0
```

`@v0.1.0` を付けないと、最新の状態が入ります。どちらの場合も、入れたコミットが記録されます。

4. [README の「みんなの拡張」](../README.md#拡張-)に載せたいときは、Issue か PR で教えてください 🎉

## 決まりごと

- **ライセンスを付けてください。** ないと、他の人が安心して使えません。
- **README に、何ができるかと使い方を書いてください。** スクリーンショットがあると、ぐっと伝わります。
- **使うメモリなどを測ってください。** `tools/measure.py` で測った表を README に貼ると、どんな PC で動くか伝わります。
- **人を困らせるコードは入れないでください。** ファイルを勝手に消す、通信で情報を送る、などです。見つかった場合は一覧から外します。

## いまできないこと

- 拡張が、別の拡張を自動で入れること（必要なら README に書いて、手で入れてもらってください）
- 新しいコンテナや、Raylib 以外の C ライブラリが必要な拡張（必要になったら Issue で相談してください！）
- GitHub 以外の場所からの追加
