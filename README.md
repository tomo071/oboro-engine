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

> 🚧 **Status: very early.** We just started. Most things still run as text in the terminal, but we can now open a window and draw!
> What works now: vector search, NPC memory, skill sparks, comparing the meaning of texts, and a simple 2D screen (all first versions).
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
| A blacksmith who remembers you 🔨 — **[first version](#try-it)** | Save, search, and slowly forget memories | `shiori` |
| Rumors that change as they spread | NPCs share memories, and details shift each time | `shiori` + `story` |
| A story that branches with your words | Local LLM connection | `story` (planned) |
| Sparking a new skill 💡 — **[first version](#try-it)** | How close two vectors are | `spark` + `math` (vector search) |

**How does "sparking" work?**
We turn "the current battle situation" and "skills you don't know yet" into vectors.
When they are similar enough — 💡 you spark a new skill!
Mojo's fast vector search makes this easy to check, every turn.

### This might be possible, too 💭

**The way you live changes the skills you spark.**

| What you do | What grows |
|---|---|
| Help villagers, listen to their stories | Kindness |
| Haggle, threaten | Greed |
| Often tell your party to attack | Boldness |
| Often tell your party to defend or heal | Caution |

Two heroes fight the same enemy.
The one who always protected their friends sparks "Guardian's Hammer". The one who always charged ahead sparks "Reckless Crush".
It's not decided by picking from a menu. **The way you play becomes your skill.**

This is still just an idea. If you think "it would be fun to count this, too!", please tell us in [#20](https://github.com/tomo071/oboro-engine/issues/20)!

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

**Start with whatever you like!** There is no fixed order — every track is open at the same time.

| Track | What | Demos we want to make |
|---|---|---|
| 🧮 [Math & search](https://github.com/tomo071/oboro-engine/labels/oboro.math) — `oboro.math` | Vectors, matrices, SIMD vector search, benchmarks | A tiny "skill spark" 💡 battle |
| 🧠 [Memory & AI](https://github.com/tomo071/oboro-engine/labels/oboro.shiori) — `oboro.shiori` | NPC memory (importance, recency, forgetting, save/load), item search and commands in your own words | Talk to a blacksmith who remembers you |
| 📖 [Story & rumors](https://github.com/tomo071/oboro-engine/labels/oboro.story) — `oboro.story` | Shared memory between NPCs, local LLM | Rumors spread in a village / a story that branches with your words |
| 🗺 [2D & 3D world](https://github.com/tomo071/oboro-engine/labels/oboro.world) — `oboro.world` | 2D with Raylib, spatial memory, then 3D and GPU | NPCs walk, remember, and talk |

**What you can use now** (all first versions):

- `oboro.math` — `Vec3`, cosine similarity, top-k vector search
- `oboro.spark` — spark a new skill that fits the situation 💡
- `oboro.shiori` — NPC memories that fade, unless they matter 🔨

Official [extensions](#extensions-) — add them only if you need them:

- `oboro_ai` — turn text into vectors, in English and Japanese 💬
- `oboro_screen` — open a window, draw shapes, pictures and text (Japanese too), read the keyboard 🖼

How should NPCs remember and forget? We made a first version, and your opinion can still change it: [#10](https://github.com/tomo071/oboro-engine/issues/10), [#11](https://github.com/tomo071/oboro-engine/issues/11)
See the [roadmap issue](https://github.com/tomo071/oboro-engine/issues/24) for every task.

We don't plan to build everything from scratch.
We will connect great existing libraries (Raylib, Box2D, llama.cpp, ...) and focus on what makes Oboro special.

### Try it

Right now, Mojo does not support Windows. It runs on Linux.
That's why we run it inside Docker (Linux). On Windows, please use WSL2 + Docker Desktop.
(Dear Modular, we're waiting for Windows support... very, very patiently 🙏🔥)

👉 **Step-by-step guide: [docs/setup.md](docs/setup.md)**

After setup, you can try each feature with a small sample.

🖼 **Memories on a screen** (`oboro_screen` + `oboro.shiori`) — walk around the village and meet the blacksmith.
The panel on the right shows what is in his head. As the days go by, the letters fade away:

![Day 31: the nails are almost forgotten, but he still remembers who saved his daughter](docs/images/blacksmith_walk.png)

```bash
docker compose run --rm screen mojo run -I src examples/screen/blacksmith_walk.mojo
```

The first run builds a container for drawing, so it takes a few minutes. Walk with the arrow keys, act with Space, quit with Esc.

The samples below are text only.

💡 **Skill spark** (`oboro.spark`) — an automatic battle, different every time:

```bash
docker compose run --rm mojo mojo run -I src examples/skill_spark.mojo
```

🔨 **NPC memory** (`oboro.shiori`) — do something in the village, then see what the blacksmith remembers after 3, 30 or 300 days:

```bash
docker compose run --rm mojo mojo run -I src examples/blacksmith.mojo
```

💰 **Actions become memories** (`oboro.shiori`) — buying, haggling or helping changes his prices and the choices you see:

```bash
docker compose run --rm mojo mojo run -I src examples/blacksmith_shop.mojo
```

💬 **Comparing meaning** (`oboro_ai`) — talk to the blacksmith in your own words (English or Japanese).
Teach him something with `/tell`, let time go by with `/sleep 30`, and see what he still remembers:

```bash
docker compose run --rm ai mojo run -I src examples/ai/blacksmith_talk.mojo
```

This one uses a small AI model on your own PC. The first run takes a few minutes: it builds the AI container and downloads the model (about 165 MB). After that, it works offline.

Other small example and tests:

```bash
docker compose run --rm mojo mojo run -I src examples/hello_vec3.mojo
```

```bash
docker compose run --rm mojo mojo run -I src tests/test_vec3.mojo
```

### Will it run on my PC?

**Nothing we have today needs a GPU.** Here is what we measured:

| What | Memory | GPU |
|---|---|---|
| Memory, sparks, vector search | about 20 MB | not needed |
| Comparing meaning (AI) | about 510 MB | not needed |
| Drawing in a window | about 160 MB | not needed (faster with one) |
| Building them (for developers) | about 380–510 MB | not needed |

These are small samples on the maintainer's PC (Intel Core i9-11900, WSL2).
Docker itself uses more memory on top of this, and the containers take about 1.1 GB of disk (1.3 GB with AI).

**How about your PC?** This measures the text samples and prints a table you can paste into an issue:

```bash
docker compose run --rm mojo python tools/measure.py
```

### Extensions 🧩

Oboro is split into a small **core** and **extensions** you add only when you need them.

| | What | Where |
|---|---|---|
| Core | `oboro` — math, vector search, memory, sparks. No extra libraries | `src/oboro/` |
| Official extensions | `oboro_ai`, `oboro_screen` | `src/oboro_ai/`, `src/oboro_screen/` |
| Community extensions | Made by anyone! | added to `packages/` |

Add one from GitHub:

```bash
docker compose run --rm mojo python tools/oboro.py add https://github.com/someone/oboro_weather
```

Then use it with `mojo run -I src -I packages your_game.mojo`. `list` shows what you have, and `remove` takes one away.
An extension is someone else's code, and it runs on your PC. Please add only ones you trust.

**Make your own!** Weather, fishing, a card game, a better way to forget... anything that could help someone's game.
👉 **[How to make an extension](docs/extensions.md)** — copy the [template](docs/extension-template), and you're halfway there.

**Community extensions**

| Extension | What it does |
|---|---|
| *Yours could be the first!* | Made one? Open an issue or a PR to add it here 🎉 |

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

> 🚧 **現在：はじまったばかり。** ほとんどはまだターミナルの文字だけですが、ウィンドウを開いて絵を描けるようになりました！
> いま動く機能は、ベクトル検索、NPC の記憶、技の閃き、文章の意味の比較、簡単な 2D 画面です（どれも第1版）。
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
| あなたを覚えている鍛冶屋 🔨 — **[第1版あり](#動かしてみる)** | 記憶の保存・検索・ゆるやかな忘却 | `shiori` |
| 伝わるうちに変わっていく噂 | NPC 同士の記憶の共有と、伝わるたびの変化 | `shiori`＋`story` |
| 自分の言葉で分岐する物語 | ローカル LLM との連携 | `story`（予定） |
| 技の「閃き」💡 — **[第1版あり](#動かしてみる)** | ベクトルの近さの判定 | `spark`＋`math`（ベクトル検索） |

**「閃き」の仕組み**
「今の戦況」と「まだ覚えていない技」をそれぞれベクトルにします。
2つの似ている度合いが一定を超えたら……💡 新しい技を閃きます！
Mojo の高速なベクトル検索なら、毎ターンこの判定を回せます。

### こんなことも、できるかも 💭

**日頃の行いで、閃く技が変わる。**

| あなたの行動 | 育つもの |
|---|---|
| 村人を助ける、話をよく聞く | 思いやり |
| 値切る、脅す | 強欲 |
| 仲間に「攻めろ」とよく指示する | 大胆 |
| 仲間に「守れ」「回復して」とよく指示する | 慎重 |

同じ敵と戦っても、仲間を守ってきた人は「守り手の槌」を、攻め続けてきた人は「捨て身砕き」を閃く。
選択肢で決まるのではなく、**あなたの遊び方そのものが、技になります。**

まだアイデアの段階です。「こんな行動も数えたら面白そう」があれば、[#20](https://github.com/tomo071/oboro-engine/issues/20) で教えてください！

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

**好きな分野からどうぞ！** 決まった順番はありません。どの分野も同時に募集中です。

| 分野 | 内容 | 作りたいデモ |
|---|---|---|
| 🧮 [数学・検索](https://github.com/tomo071/oboro-engine/labels/oboro.math) — `oboro.math` | ベクトル・行列・SIMD ベクトル検索・ベンチマーク | 小さな「閃き」💡バトル |
| 🧠 [記憶・AI](https://github.com/tomo071/oboro-engine/labels/oboro.shiori) — `oboro.shiori` | NPC の記憶（重要度・新しさ・忘却・セーブ／ロード）、自分の言葉でのアイテム検索やコマンド入力 | あなたを覚えている鍛冶屋と会話 |
| 📖 [物語・噂](https://github.com/tomo071/oboro-engine/labels/oboro.story) — `oboro.story` | NPC 同士の記憶の共有、ローカル LLM | 村に広がる噂／自分の言葉で分岐する物語 |
| 🗺 [2D・3D の世界](https://github.com/tomo071/oboro-engine/labels/oboro.world) — `oboro.world` | Raylib で 2D、空間記憶、その先に 3D・GPU | NPC が歩いて、覚えて、話す |

**いま使える機能**（どれも第1版です）：

- `oboro.math` — `Vec3`、コサイン類似度、上位 k 件のベクトル検索
- `oboro.spark` — 状況に合った技を閃く 💡
- `oboro.shiori` — 大事なこと以外は薄れていく、NPC の記憶 🔨

公式の[拡張](#拡張-)（必要なときだけ使えば OK）：

- `oboro_ai` — 文章をベクトルにする。日本語と英語に対応 💬
- `oboro_screen` — ウィンドウを開き、図形・画像・文字（日本語も）を描いて、キー操作を受け取る 🖼

NPC はどう覚えて、どう忘れるべき？ 第1版を作りましたが、まだまだ変えられます。ぜひ意見をください：[#10](https://github.com/tomo071/oboro-engine/issues/10)、[#11](https://github.com/tomo071/oboro-engine/issues/11)
すべての作業は [ロードマップ Issue](https://github.com/tomo071/oboro-engine/issues/24) にまとまっています。

すべてをゼロから作るつもりはありません。
Raylib、Box2D、llama.cpp などの優れた既存ライブラリとつなぎ、Oboro にしかできない部分に集中します。

### 動かしてみる

現在、Mojo は Windows に対応しておらず、Linux 上で動きます。
そのため、Docker（Linux）の中で動かす形にしています。Windows の場合は WSL2 ＋ Docker Desktop を使ってください。
（Modular さん、Windows 対応を首を長〜くして待っています…早く対応して〜🙏🔥）

👉 **手順はこちら：[docs/setup.ja.md](docs/setup.ja.md)**

セットアップ後、それぞれの機能を小さなサンプルで試せます。

🖼 **画面で見る記憶**（`oboro_screen`＋`oboro.shiori`） — 村を歩いて、鍛冶屋に会いに行きます。
右の欄は彼の頭の中です。日がたつと、文字も薄れていきます：

![31日目：釘のことは忘れかけていても、娘を助けてくれた人のことは覚えている](docs/images/blacksmith_walk.png)

```bash
docker compose run --rm screen mojo run -I src examples/screen/blacksmith_walk.mojo
```

初回は画面用のコンテナを作るので、数分かかります。矢印キーで歩き、スペースで行動、Esc で終了します。

ここから下のサンプルは、文字だけで動きます。

💡 **技の閃き**（`oboro.spark`） — 自動で進む戦い。毎回変わります：

```bash
docker compose run --rm mojo mojo run -I src examples/skill_spark.mojo
```

🔨 **NPC の記憶**（`oboro.shiori`） — 村で何かをして、3日後・30日後・300日後に鍛冶屋が何を覚えているか確かめます：

```bash
docker compose run --rm mojo mojo run -I src examples/blacksmith.mojo
```

💰 **行動が記憶になる**（`oboro.shiori`） — 買う、値切る、助けるといった行動で、値段や選択肢が変わります：

```bash
docker compose run --rm mojo mojo run -I src examples/blacksmith_shop.mojo
```

💬 **意味の比較**（`oboro_ai`） — 自分の言葉で鍛冶屋に話しかけられます（日本語でも英語でも OK）。
`/tell` で何かを教えて、`/sleep 30` で日を進めて、まだ覚えているか聞いてみてください：

```bash
docker compose run --rm ai mojo run -I src examples/ai/blacksmith_talk.mojo
```

これだけは、自分の PC の中で動く小さな AI モデルを使います。初回は AI 用コンテナの作成とモデルのダウンロード（約 165MB）で数分かかりますが、その後はネットなしで動きます。

ほかの小さな例とテスト：

```bash
docker compose run --rm mojo mojo run -I src examples/hello_vec3.mojo
```

```bash
docker compose run --rm mojo mojo run -I src tests/test_vec3.mojo
```

### 自分の PC で動く？

**今ある機能は、どれも GPU なしで動きます。** 実際に測った値はこちらです。

| 内容 | メモリ | GPU |
|---|---|---|
| 記憶・閃き・ベクトル検索 | 約 20MB | 不要 |
| 意味の比較（AI） | 約 510MB | 不要 |
| ウィンドウに描く | 約 160MB | 不要（あると速い） |
| これらのビルド（開発する人向け） | 約 380〜510MB | 不要 |

メンテナの PC（Intel Core i9-11900、WSL2）で、小さなサンプルを測った値です。
これとは別に Docker 自体もメモリを使います。ディスクは、コンテナに約 1.1GB（AI 入りは 1.3GB）必要です。

**あなたの PC ではどうでしょう？** 文字だけのサンプルを全部測って、Issue にそのまま貼れる表を出します。

```bash
docker compose run --rm mojo python tools/measure.py
```

### 拡張 🧩

Oboro は、小さな **本体** と、必要なときだけ足す **拡張** に分かれています。

| | 内容 | 場所 |
|---|---|---|
| 本体 | `oboro` — 数学・ベクトル検索・記憶・閃き。追加のライブラリ不要 | `src/oboro/` |
| 公式の拡張 | `oboro_ai`、`oboro_screen` | `src/oboro_ai/`、`src/oboro_screen/` |
| みんなの拡張 | 誰でも作れます！ | `packages/` に追加 |

GitHub から追加するには：

```bash
docker compose run --rm mojo python tools/oboro.py add https://github.com/someone/oboro_weather
```

あとは `mojo run -I src -I packages your_game.mojo` で使えます。`list` で一覧、`remove` で外せます。
拡張は他の人が書いたコードで、あなたの PC で動きます。信頼できるものだけを入れてください。

**あなたも作ってみませんか？** 天気、釣り、カードゲーム、もっと上手な忘れ方……誰かのゲームの役に立ちそうなものなら、何でも。
👉 **[拡張の作り方](docs/extensions.ja.md)** — [お手本](docs/extension-template)をコピーすれば、半分できたようなものです。

**みんなの拡張**

| 拡張 | できること |
|---|---|
| *最初の1つは、あなたの拡張かも！* | 作ったら、Issue か PR でここに載せてください 🎉 |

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
