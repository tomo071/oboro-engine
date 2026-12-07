# 環境構築ガイド

[English](setup.md)

現在、Mojo は Windows に対応しておらず、Linux 上で動きます。
そのため、みんなが同じ環境で開発できるように、**Docker のコンテナ（Linux）の中で Mojo を動かす**方法に統一しています。
（Modular さん、Windows 対応を首を長〜くして待っています…早く対応して〜🙏🔥）
Mojo のバージョンも `Dockerfile` で固定しているので、「自分の PC だけ動かない」が起きにくくなります。

| あなたの PC | 必要なもの |
|---|---|
| Windows | WSL2（Ubuntu）＋ Docker Desktop ← **メンテナと同じ構成** |
| Linux | Docker（Docker Engine または Docker Desktop） |
| macOS | Docker Desktop（動くはずですが未確認です。動いたら教えてください！） |

---

## 1. WSL2 と Ubuntu を入れる（Windows のみ）

PowerShell を **管理者として実行** して、次のコマンドを入力します。

```powershell
wsl --install -d Ubuntu
```

PC を再起動すると Ubuntu が起動します。ユーザー名とパスワードを決めてください。
以降のコマンドは、すべて **Ubuntu（WSL）のターミナル** で実行します。

## 2. Docker Desktop を入れる

1. [Docker Desktop](https://www.docker.com/products/docker-desktop/) をインストールして起動します。
2. **Windows の場合**：Settings → Resources → **WSL integration** で、Ubuntu をオンにします。
3. Ubuntu のターミナルで、次のコマンドを実行して確認します。

```bash
docker compose version
```

バージョンが表示されれば OK です。

## 3. リポジトリを取得する

**Windows の場合**：WSL の中（例：`~/` の下）に置いてください。
`/mnt/c/...`（Windows 側のフォルダ）に置くと、動作がとても遅くなります。

```bash
git clone https://github.com/tomo071/oboro-engine.git
```

```bash
cd oboro-engine
```

## 4. コンテナを作る（初回のみ・数分かかります）

```bash
docker compose build
```

## 5. 動かしてみる

```bash
docker compose run --rm mojo mojo run -I src examples/hello_vec3.mojo
```

勇者が洞窟に向かって歩き、最後に `Arrived at the cave!` と表示されれば成功です 🎉

テストも実行してみましょう。

```bash
docker compose run --rm mojo mojo run -I src tests/test_vec3.mojo
```

## 6. AI を使う機能（使いたい人だけ）

文章の意味を比べる `oboro_ai` には、追加の Python ライブラリが必要です。専用の `ai` コンテナを用意しています。

```bash
docker compose run --rm ai mojo run -I src examples/ai/blacksmith_talk.mojo
```

初回だけ、コンテナの作成とモデルのダウンロード（約 165MB）があります。AI を使わないなら、この手順は不要です。

AI 部分のテストは、GitHub の CI では動かしていません。`oboro_ai` を変更したら、手元で実行してください。

```bash
docker compose run --rm ai mojo run -I src tests/ai/test_embed.mojo
```

## 7. ウィンドウに描く（使いたい人だけ）

`oboro_screen` は、本物のウィンドウを開きます。専用の `screen` コンテナを用意しています。

```bash
docker compose run --rm screen mojo run -I src examples/screen/blacksmith_walk.mojo
```

**Windows（WSL2）の場合**、デスクトップにウィンドウが出ます。WSL に WSLg が入っていれば（Windows 11、または更新済みの Windows 10）、追加のインストールは不要です。
**Linux と macOS** ではまだ試せていません。どうだったか、ぜひ教えてください！

CPU で描くので、GPU がなくても動きます。Windows＋WSL2 なら、GPU で描くこともできます。

```bash
docker compose run --rm screen-gpu mojo run -I src examples/screen/blacksmith_walk.mojo
```

テストは、実際に描かれた色を確かめます。ウィンドウは開きません。GitHub の CI では動かしていないので、`oboro_screen` を変更したら、手元で実行してください。

```bash
docker compose run --rm screen xvfb-run -a mojo run -I src tests/screen/test_screen.mojo
```

## 8. メモリや CPU をどれくらい使うか測る

文字だけのサンプルを全部測って、表で出します。

```bash
docker compose run --rm mojo python tools/measure.py
```

1つだけ測るときは、ファイル名を付けます。いつも通り遊べて、終わると表が出ます。

```bash
docker compose run --rm mojo python tools/measure.py examples/blacksmith_shop.mojo
```

AI のサンプルも測るときは、`ai` コンテナを使います。

```bash
docker compose run --rm ai python tools/measure.py
```

- **Peak memory**（最大メモリ）と **CPU time**（CPU を使った時間）は、そのプログラムだけの値です。16MB 未満の小さなプログラムは正確に測れません。
- **GPU** は、コンテナから見えないときは「not measured（測っていません）」と出ます。測るときは `screen-gpu` を使ってください（NVIDIA のみ）。PC 全体の値なので、他のアプリは先に閉じておきます。
- ウィンドウを開くサンプルは、1つずつ測ります。ウィンドウを閉じると表が出ます。

機能を追加したら、この表を Issue や PR に貼ってください。どんな PC なら動くのか、みんなに伝わります。

## 毎回コマンドを打つのが面倒なとき

コンテナの中に入ると、`mojo` コマンドを直接使えます。

```bash
docker compose run --rm mojo
```

```bash
mojo run -I src examples/hello_vec3.mojo
```

終わるときは `exit` と入力します。

## エディタ

VS Code を使う場合は、**WSL 拡張機能** を入れてから、Ubuntu のターミナルで `code .` を実行すると便利です。
Mojo の拡張機能（Modular 公式）を入れると、シンタックスハイライトが効きます。

## うまくいかないときは

- **昨日まで使えた `docker` が「見つからない」と言われる** — Docker Desktop は起動していますか？ 起動しているなら、Settings → Resources → WSL integration をもう一度確認してください。いつの間にかオフになることがあります。

Issue で気軽に聞いてください（日本語 OK）。
質問してもらえると、このガイドのわかりにくいところが見つかるので、とても助かります。
