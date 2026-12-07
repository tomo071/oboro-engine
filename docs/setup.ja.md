# 環境構築ガイド

[English](setup.md)

Mojo は Linux 上で動かします。
みんなが同じ環境で開発できるように、**Docker のコンテナ（Linux）の中で Mojo を動かす**方法に統一しています。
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

Issue で気軽に聞いてください（日本語 OK）。
質問してもらえると、このガイドのわかりにくいところが見つかるので、とても助かります。
