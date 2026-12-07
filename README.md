<!-- Logo goes here (oboro moon + shiori bookmark) / ロゴの置き場所（朧月と栞のモチーフ） -->

# Oboro Engine 朧 🔥

[![CI](https://github.com/tomo071/oboro-engine/actions/workflows/ci.yml/badge.svg)](https://github.com/tomo071/oboro-engine/actions/workflows/ci.yml)
[![License: Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)
[![Mojo 1.2](https://img.shields.io/badge/Mojo-1.2-orange.svg)](https://www.modular.com/mojo)

**Memories fade. Stories remain. — 記憶は朧に、物語は栞に。**

**Your ideas, made into games you can really play. — あなたのアイデアを、本当に遊べるゲームへ。**

[English](#english) ・ [日本語](#日本語)

## English

Oboro Engine is a game framework written in [Mojo](https://www.modular.com/mojo), made together by the community.
It turns hard technologies — like AI and vector search — **into parts that anyone can use in their game.**
Our first step: give NPCs real memory, so they remember what you did and talk to you about it.

> 🚧 **Status: very early.** We just started. Right now there is only a tiny math core.
> This is the best time to join — you can help shape everything.

### Why I started this

Hi! I'm a web developer from Japan. To be honest, I'm an amateur at game development.
But I love RPGs, and I believe that with AI — and the technologies behind AI — we can make much more fun games.

For example, games like these:

- A blacksmith who still remembers that you saved his daughter 30 days ago.
- Village rumors that change little by little as they spread from person to person.
- A story that branches freely with your own words, not with fixed choices.
- A battle system where you suddenly *spark* a new skill, because two vectors came close.
  (Yes, that famous lightbulb moment 💡 from a certain "Romancing Sa■a"...
  wouldn't it be amazing to build it for real?)

To make ideas like these, you need things like AI and vector search.
For one person, that's a pretty high wall.

So I want to turn those hard parts into **modules that anyone can use**,
and hand them to developers who are full of ideas — so they can make those ideas real.

Oboro Engine is a project started by one amateur, with that wish.

### From ideas to modules

Every idea above is a real goal. Here is how Oboro will make each one possible.

| What we want to make | Technology behind it | Oboro module |
|---|---|---|
| A blacksmith who remembers you | Save, search, and slowly forget memories | `shiori` |
| Rumors that change as they spread | NPCs share memories, and details shift each time | `shiori` |
| A story that branches with your words | Local LLM connection | `story` (planned) |
| Sparking a new skill 💡 | How close two vectors are | `math` (vector search) |

**How does "sparking" work?**
We turn "the current battle situation" and "skills you don't know yet" into vectors.
When they are similar enough — 💡 you spark a new skill!
Mojo's fast vector search makes this easy to check, every turn.

### What does "Oboro" mean?

**Oboro (朧)** is a Japanese word for something soft and hazy — like the moon behind thin clouds.
In Japanese, we say *"oboroge na kioku"* (朧げな記憶) for a memory that is starting to fade.

That's exactly what we want to build:
characters whose memories slowly fade like real people's — but who never forget what truly matters.

The memory part of the engine is called **Shiori (栞)**, which means "bookmark".
Like a save point in an RPG, it keeps the important moments of your journey.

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
| 0 | `oboro.math` — Vec3, matrices, SIMD vector search | Benchmarks + a tiny "skill spark" 💡 demo |
| 1 | `oboro.shiori` — NPC memory (importance, recency, forgetting, save/load) | Talk to a blacksmith who remembers you |
| 2 | Shared memory + `oboro.story` (local LLM) | Rumors spread in a village / a story that branches with your words |
| 3 | 2D world + spatial memory (with Raylib) | NPCs walk, remember, and talk |
| 4 | 3D, GPU, more plugins | A fun AI game demo |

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

**🙏 Game developers and developers — please write [issues](https://github.com/tomo071/oboro-engine/issues/new/choose)!**
I'm an amateur at game development, so your know-how means a lot.
Even a one-line tip like "real games usually do it this way" is a big help.
See [CONTRIBUTING.md](CONTRIBUTING.md) for our small requests.

**🌐 About translation:** I'm Japanese. The English here is translated from Japanese with AI,
so some parts may not say exactly what I meant. The Japanese text below is the original.
If something sounds strange, please let me know 😅
Feel free to write in simple English or Japanese.

### License

[Apache License 2.0](LICENSE) — free to use in your own games, including commercial ones.

---

**Your ideas, made into games you can really play.** Let's build it together. 🔥

<br>

## 日本語

Oboro Engine は、[Mojo](https://www.modular.com/mojo) で書かれた、みんなで作るゲームフレームワークです。
AI やベクトル検索など、個人では扱いにくい技術を、**誰でもゲームに組み込める部品**にしていきます。
最初の一歩は、NPC に本当の「記憶」を持たせること。あなたがしたことを覚えていて、それについて話しかけてくれるキャラクターです。

> 🚧 **現在：はじまったばかり。** いまは小さな数学コアしかありません。
> だからこそ、今が参加のベストタイミングです。すべてを一緒に形づくれます。

### はじめた理由

こんにちは！日本の Web エンジニアです。
正直に言うと、ゲーム開発はまだ素人です。
でも RPG が大好きで、AI や AI で使われている技術を活用すれば、もっと面白いゲームが作れると信じています。

たとえば、こんなゲームです。

- 30日前に娘を助けてくれたことを、まだ覚えている鍛冶屋。
- 人から人へ伝わるうちに、少しずつ内容が変わっていく村の噂。
- 決められた選択肢ではなく、自分の言葉で自由に分岐していく物語。
- 戦いの中で、ベクトルの近さから新しい技を「閃く」システム。
  （そう、某「ロマ○シング サ○」のあの「ピコーン💡」です。
  あれを本気で作れたら、最高だと思いませんか？）

こうしたアイデアを形にするには、AI やベクトル検索などの技術が必要です。
個人で作るには、なかなか高い壁です。

だから、その難しい部分を **モジュールとして誰でも使えるようにしたい**。
そして、アイデアにあふれた開発者のみなさんに届けて、実現してほしい。

Oboro Engine は、そんな思いを持って、ひとりの素人が立ち上げたプロジェクトです。

### アイデアを、モジュールに

上に挙げたアイデアは、どれも本気の目標です。それぞれを Oboro のどの部分で実現するのか、まとめました。

| 作りたいもの | 支える技術 | Oboro のモジュール |
|---|---|---|
| あなたを覚えている鍛冶屋 | 記憶の保存・検索・ゆるやかな忘却 | `shiori` |
| 伝わるうちに変わっていく噂 | NPC 同士の記憶の共有と、伝わるたびの変化 | `shiori` |
| 自分の言葉で分岐する物語 | ローカル LLM との連携 | `story`（予定） |
| 技の「閃き」💡 | ベクトルの近さの判定 | `math`（ベクトル検索） |

**「閃き」の仕組み**
「今の戦況」と「まだ覚えていない技」をそれぞれベクトルにします。
2つの似ている度合いが一定を超えたら……💡 新しい技を閃きます！
Mojo の高速なベクトル検索なら、毎ターンこの判定を回せます。

### 「朧」に込めた意味

**朧（おぼろ）** は、薄い雲に隠れた月のような、ぼんやりかすんだ様子を表す言葉です。
日本語では、薄れはじめた記憶を「朧げな記憶」と言います。

まさにそれが作りたいものです。
人間のように記憶が少しずつ薄れていく。でも、本当に大切なことは忘れない。そんなキャラクターです。

エンジンの記憶を担当する部分は **Shiori（栞）** と名付けました。
RPG のセーブポイントのように、あなたの旅の大切な瞬間を残しておく場所です。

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
| 0 | `oboro.math` — Vec3・行列・SIMD ベクトル検索 | ベンチマーク＋小さな「閃き」💡デモ |
| 1 | `oboro.shiori` — NPC の記憶（重要度・新しさ・忘却・セーブ／ロード） | あなたを覚えている鍛冶屋と会話 |
| 2 | 記憶の共有＋`oboro.story`（ローカル LLM） | 村に広がる噂／自分の言葉で分岐する物語 |
| 3 | 2D の世界＋空間記憶（Raylib） | NPC が歩いて、覚えて、話す |
| 4 | 3D・GPU・プラグイン拡充 | AI を使った面白いゲームのデモ |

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

**🙏 ゲーム開発者・開発者のみなさん、ぜひ [Issue](https://github.com/tomo071/oboro-engine/issues/new/choose) を書いてください！**
私はゲーム開発の素人なので、みなさんの知恵がとても力になります。
「実際のゲームではこう作るよ」という一言だけでも、大きな助けです。
ちょっとしたお願いは [CONTRIBUTING.md](CONTRIBUTING.md) にまとめています。

**🌐 翻訳について：** このリポジトリの英語は、日本語の原文を AI で翻訳したものです。
意図どおりに訳せていない部分があるかもしれません。日本語が原文です。
Issue や PR は、英語でも日本語でも OK です。

### ライセンス

[Apache License 2.0](LICENSE)：商用を含め、あなたのゲームで自由に使えます。

---

**あなたのアイデアを、本当に遊べるゲームへ。** 一緒に作りましょう 🔥
