# Contributing to Oboro Engine / 参加ガイド

Thank you for being here! 来てくれてありがとう！

English and Japanese are both welcome in issues and pull requests.
Issue や PR は、英語でも日本語でも OK です。

## 🌐 About translation / 翻訳について

The maintainer is Japanese. **The English in this repository is translated from Japanese with AI.**
Some parts may not say exactly what I meant. The Japanese text is the original.
If something is unclear or sounds strange, please tell me — I'll be happy to fix it.
My replies in English may also be AI-translated, so please be patient with me 🙏

メンテナは日本人です。**このリポジトリの英語は、日本語の原文を AI で翻訳したものです。**
意図どおりに訳せていない部分があるかもしれません。日本語の文章が原文です。
わかりにくい所や不自然な所があれば、遠慮なく教えてください。喜んで直します。

## 🙏 Please write issues! / Issue を書いてください！

**Your issues are the most valuable help for this project.**
I'm an amateur at game development, so I especially want to hear from **game developers** and **other developers**.

**Issue は、このプロジェクトにとって一番ありがたい協力です。**
私はゲーム開発の素人なので、特に **ゲーム開発者** や **開発者** のみなさんの声を聞かせてほしいです。

### Especially welcome / 特に大歓迎な Issue

- 🎮 **Game dev know-how** — "In real games, this is usually done like this." "This design will hurt performance."
  **ゲーム開発の知恵** — 「実際のゲームではこう作ることが多いよ」「この設計だと重くなるよ」
- 💡 **Ideas for fun AI games** — "I want to make this. What would Oboro need?"
  **AI ゲームのアイデア** — 「こんなゲームを作りたい。Oboro に何が必要？」
- 🐛 **Bugs** — anything that doesn't work as written.
  **バグ** — 書いてある通りに動かないもの全部
- ❓ **Questions and "I didn't understand this"** — this shows us where the docs are unclear.
  **質問や「ここがわからなかった」** — ドキュメントのわかりにくい所が見つかります

Short comments are totally fine. A one-line tip from experience can save us weeks!
短いコメントでも大丈夫です。経験からの一言が、何週間分もの回り道を防いでくれます！

### Our small requests / ちょっとしたお願い

1. **Pick a template.** When you open a new issue, choose the one that fits. If none fits, a blank issue is fine.
   **テンプレートを選んでください。** 合うものがなければ、白紙の Issue で大丈夫です。
2. **One topic per issue.** It makes discussion easier.
   **1つの Issue に1つの話題。** 議論しやすくなります。
3. **Search first.** Maybe someone already wrote about it. If so, a comment or 👍 is great.
   **先に検索を。** 同じ話題があれば、コメントや 👍 をもらえると嬉しいです。
4. **For bugs, tell us how to reproduce it.** Steps, what you expected, and your environment (OS / Mojo version).
   **バグは再現方法を。** 手順、期待した動き、環境（OS／Mojo のバージョン）を書いてください。
5. **For ideas, start with the experience.** "What fun moment do you want the player to have?" comes first. Technology comes second.
   **アイデアは「体験」から。** 「プレイヤーにどんな楽しい瞬間を届けたいか」を先に、技術はその次で OK です。
6. **Use simple words.** Simple English or Japanese helps AI translation work well.
   **シンプルな言葉で。** 簡単な英語や日本語だと、AI 翻訳がうまく働きます。
7. **Be kind.** Everyone here is learning, including the maintainer.
   **優しく。** メンテナも含めて、みんな学んでいる途中です。

For casual chat, use [Discussions](https://github.com/tomo071/oboro-engine/discussions).
雑談は [Discussions](https://github.com/tomo071/oboro-engine/discussions) へどうぞ。

## Ways to help / 参加のしかた

You don't have to write code to help. コードを書かなくても参加できます。

- 💡 Share an idea for a fun AI game feature / 面白い AI ゲームのアイデアを共有する
- ❓ Ask a question (questions show us where the docs are unclear) / 質問する（わかりにくい所が見つかります）
- 🐛 Report a bug / バグを報告する
- 📝 Improve docs or translations / ドキュメントや翻訳を直す
- 🔥 Write Mojo code / Mojo のコードを書く
- 🧩 Make an extension: [docs/extensions.md](docs/extensions.md) / 拡張を作る：[docs/extensions.ja.md](docs/extensions.ja.md)

## Ideas for first contributions / 最初の一歩のアイデア

The whole plan is in the 🗺 [Roadmap issue (#24)](https://github.com/tomo071/oboro-engine/issues/24).
全体の計画は 🗺 [ロードマップ Issue（#24）](https://github.com/tomo071/oboro-engine/issues/24) にまとまっています。

🔰 Good first issues / はじめての方におすすめ：

- [#3 Add `Vec2`](https://github.com/tomo071/oboro-engine/issues/3) / `Vec2` を追加
- [#4 Add `Vec4`](https://github.com/tomo071/oboro-engine/issues/4) / `Vec4` を追加
- [#18 Guess-the-word minigame by meaning](https://github.com/tomo071/oboro-engine/issues/18) / 意味の近さで当てるミニゲーム

A bit more challenging / もう少し歯ごたえがほしい方へ：

- [#5 `Mat4` (4x4 matrix)](https://github.com/tomo071/oboro-engine/issues/5) / 4x4 行列 `Mat4`
- [#8 Benchmarks vs Python / NumPy](https://github.com/tomo071/oboro-engine/issues/8) / ベンチマーク

No code needed — just your opinion / コード不要、意見だけでも大歓迎：

- [`design` issues](https://github.com/tomo071/oboro-engine/labels/design) — let's think about the design together / 設計を一緒に考える
- [`gamedev-advice` issues](https://github.com/tomo071/oboro-engine/labels/gamedev-advice) — game developers, your know-how helps a lot! / ゲーム開発者の方の知恵をぜひ！

💬 Before you start, please leave a short comment like "I'll try this!" on the issue, so two people don't do the same work.
💬 始める前に、Issue に「やってみます！」と一言コメントしてもらえると、作業がかぶらずに済みます。

## Development / 開発の流れ

0. Set up your environment: [docs/setup.md](docs/setup.md) / 環境構築：[docs/setup.ja.md](docs/setup.ja.md)
1. Fork this repository and create a branch. / リポジトリを Fork してブランチを作る
2. Make your change. Add a test in `tests/` if you can. / 変更して、できれば `tests/` にテストを追加
3. Run the tests: / テストを実行

   ```bash
   docker compose run --rm mojo mojo run -I src tests/test_vec3.mojo
   ```

4. Added a feature? Measure it, and paste the table into your PR: / 機能を追加したら、使うメモリなどを測って、表を PR に貼る

   ```bash
   docker compose run --rm mojo python tools/measure.py examples/skill_spark.mojo
   ```

5. Open a pull request. Small PRs are easier to review! / PR を出す（小さい PR ほどレビューしやすいです）

## Project rules / 方針

- **Every frame code → Mojo. Setup and tools → Python is OK.**
  毎フレーム動く処理は Mojo で。準備やツールは Python 連携で OK。
- **Mojo version is pinned** (see `Dockerfile`). Upgrades happen in a dedicated PR.
  Mojo のバージョンは固定しています。上げるときは専用の PR で。
- **Be kind.** We are all learning. / **優しく。** みんな学んでいる途中です。

## License / ライセンス

By contributing, you agree that your contributions are licensed under the [Apache License 2.0](LICENSE).
コントリビューションは Apache License 2.0 で公開されることに同意したものとみなします。
