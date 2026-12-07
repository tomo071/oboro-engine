# Oboro Engine 朧 🔥

**Memories fade. Stories remain. — 記憶は朧に、物語は栞に。**

**Build game worlds that remember. — あなたを覚えている世界を、つくろう。**

[English](#english) ・ [日本語](#日本語)

## English

Oboro Engine is a game framework written in [Mojo](https://www.modular.com/mojo), made together by the community.
Our first goal: give NPCs real memory — so they remember what you did, and talk to you about it.

> 🚧 **Status: very early.** We just started. Right now there is only a tiny math core.
> This is the best time to join — you can help shape everything.

### What does "Oboro" mean?

**Oboro (朧)** is a Japanese word for something soft and hazy — like the moon behind thin clouds.
In Japanese, we say *"oboroge na kioku"* (朧げな記憶) for a memory that is starting to fade.

That's exactly what we want to build:
characters whose memories slowly fade like real people's — but who never forget what truly matters.

The memory part of the engine is called **Shiori (栞)**, which means "bookmark".
Like a save point in an RPG, it keeps the important moments of your journey.

### Why I started this

Hi! I'm a web developer from Japan. To be honest, I'm new to game development.
But I love RPGs, and I believe AI can make games much, much more fun.

Imagine a blacksmith who still remembers that you saved his daughter 30 days ago.
Imagine a village where rumors change little by little as they spread.
Imagine casting a spell just by typing any words you like.

Today, making games like these is hard.
I want to make it easy — for everyone, not only for big studios.

### Why Mojo?

- **Fast like C, easy like Python.** Mojo is compiled, so heavy work can run every frame.
- **Python's AI world is right there.** We can use Python libraries for models and tools.
- **Positions and memories are both vectors.**
  A 3D position is `[x, y, z]`. A memory (embedding) is `[0.12, -0.8, ...]`.
  Mojo's SIMD can handle both in the same way.
  We think this is a really fun idea to build a game engine on.

### Roadmap

| Phase | What | Demo |
|---|---|---|
| 0 | `oboro.math` — Vec3, matrices, SIMD vector search | Benchmarks |
| 1 | `oboro.shiori` — NPC memory (importance, recency, forgetting, save/load) | Chat with an NPC in your terminal |
| 2 | 2D world + spatial memory (with Raylib) | NPCs walk, remember, and talk |
| 3 | 3D, GPU, more plugins | A fun AI game demo |

We don't plan to build everything from scratch.
We will connect great existing libraries (Raylib, Box2D, llama.cpp, ...) and focus on what makes Oboro special.

### Try it

Mojo runs on Linux, so we use Docker. On Windows, use WSL2 + Docker Desktop.
👉 **Step-by-step guide: [docs/setup.md](docs/setup.md)**

After setup:

```bash
docker compose run --rm mojo mojo run -I src examples/hello_vec3.mojo
```

```bash
docker compose run --rm mojo mojo run -I src tests/test_vec3.mojo
```

### Join us!

I don't have all the answers. That's exactly why I want to build this with you.

- New to Mojo? New to games? **Perfect — so am I.**
- Game developers, AI engineers, Mojo fans — all welcome.
- Ideas, questions, and "this is wrong" are all great contributions.

See [CONTRIBUTING.md](CONTRIBUTING.md) to get started.

**About language:** I'm Japanese and I use AI translation.
If my English sounds a little strange, that's why 😅
Please feel free to write in simple English or Japanese.

### License

[Apache License 2.0](LICENSE) — free to use in your own games, including commercial ones.

---

Let's make games where characters truly remember. 🔥

<br>

## 日本語

Oboro Engine は、[Mojo](https://www.modular.com/mojo) で書かれた、みんなで作るゲームフレームワークです。
最初の目標は、NPC に本当の「記憶」を持たせること。
あなたがしたことを覚えていて、それについて話しかけてくれる。そんなキャラクターを作れるようにします。

> 🚧 **現在：はじまったばかり。** いまは小さな数学コアしかありません。
> だからこそ、今が参加のベストタイミングです。すべてを一緒に形づくれます。

### 「朧」に込めた意味

**朧（おぼろ）** は、薄い雲に隠れた月のような、ぼんやりかすんだ様子を表す言葉です。
日本語では、薄れはじめた記憶を「朧げな記憶」と言います。

まさにそれが作りたいものです。
人間のように記憶が少しずつ薄れていく。でも、本当に大切なことは忘れない。そんなキャラクターです。

エンジンの記憶を担当する部分は **Shiori（栞）** と名付けました。
RPG のセーブポイントのように、あなたの旅の大切な瞬間を残しておく場所です。

### はじめた理由

こんにちは！日本の Web エンジニアです。
正直に言うと、ゲーム開発はまだ初心者です。
でも RPG が大好きで、AI を使えばゲームはもっともっと面白くなると信じています。

30日前に娘を助けてくれたことを、まだ覚えている鍛冶屋。
人から人へ伝わるうちに、少しずつ内容が変わっていく村の噂。
好きな言葉を入力するだけで生まれる魔法。

いまは、こういうゲームを作るのはとても大変です。
それを、大きな会社だけでなく、誰でも簡単に作れるようにしたい。それがこのプロジェクトです。

### なぜ Mojo？

- **C のように速く、Python のように書きやすい。** コンパイル言語なので、重い処理も毎フレーム回せます。
- **Python の AI 資産がそのまま使える。** モデルやツールは Python のライブラリを活用できます。
- **座標も記憶も「ベクトル」。**
  3D の位置は `[x, y, z]`、記憶（埋め込み）は `[0.12, -0.8, ...]`。
  Mojo の SIMD なら、どちらも同じ仕組みで計算できます。
  ここがゲームエンジンの土台としてすごく面白いところだと思っています。

### ロードマップ

| フェーズ | 内容 | デモ |
|---|---|---|
| 0 | `oboro.math` — Vec3・行列・SIMD ベクトル検索 | ベンチマーク |
| 1 | `oboro.shiori` — NPC の記憶（重要度・新しさ・忘却・セーブ／ロード） | ターミナルで NPC と会話 |
| 2 | 2D の世界＋空間記憶（Raylib） | NPC が歩いて、覚えて、話す |
| 3 | 3D・GPU・プラグイン拡充 | AI を使った面白いゲームのデモ |

すべてをゼロから作るつもりはありません。
Raylib、Box2D、llama.cpp などの優れた既存ライブラリとつなぎ、Oboro にしかできない部分に集中します。

### 動かしてみる

Mojo は Linux で動くので、Docker を使います。Windows の場合は WSL2 ＋ Docker Desktop です。
👉 **手順はこちら：[docs/setup.ja.md](docs/setup.ja.md)**

セットアップ後：

```bash
docker compose run --rm mojo mojo run -I src examples/hello_vec3.mojo
```

```bash
docker compose run --rm mojo mojo run -I src tests/test_vec3.mojo
```

### 一緒に作りませんか？

私はすべての答えを持っているわけではありません。だからこそ、みんなと一緒に作りたいと思っています。

- Mojo 初心者？ゲーム初心者？ **大歓迎です。私もそうです。**
- ゲーム開発者、AI エンジニア、Mojo 好きの方、誰でも歓迎します。
- アイデア、質問、「ここ間違ってるよ」の指摘も、立派なコントリビューションです。

参加方法は [CONTRIBUTING.md](CONTRIBUTING.md) を見てください。
Issue や PR は、英語でも日本語でも OK です。

### ライセンス

[Apache License 2.0](LICENSE)：商用を含め、あなたのゲームで自由に使えます。

---

キャラクターが本当に「覚えている」ゲームを、一緒に作りましょう 🔥
