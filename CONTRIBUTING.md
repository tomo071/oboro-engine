# Contributing to Oboro Engine / 参加ガイド

Thank you for being here! 来てくれてありがとう！

English and Japanese are both welcome in issues and pull requests.
Issue や PR は、英語でも日本語でも OK です。

## Ways to help / 参加のしかた

You don't have to write code to help. コードを書かなくても参加できます。

- 💡 Share an idea for a fun AI game feature / 面白い AI ゲームのアイデアを共有する
- ❓ Ask a question (questions show us where the docs are unclear) / 質問する（わかりにくい所が見つかります）
- 🐛 Report a bug / バグを報告する
- 📝 Improve docs or translations / ドキュメントや翻訳を直す
- 🔥 Write Mojo code / Mojo のコードを書く

## Ideas for first contributions / 最初の一歩のアイデア

- Add `Vec2` and `Vec4` next to `Vec3` / `Vec3` の隣に `Vec2`、`Vec4` を追加
- Add a `Mat4` (4x4 matrix) type / 4x4 行列 `Mat4` を追加
- Add `cosine_similarity` for embedding vectors using SIMD / SIMD を使った埋め込みベクトルのコサイン類似度
- Write a benchmark comparing with NumPy / NumPy と比較するベンチマーク

## Development / 開発の流れ

0. Set up your environment: [docs/setup.md](docs/setup.md) / 環境構築：[docs/setup.ja.md](docs/setup.ja.md)
1. Fork this repository and create a branch. / リポジトリを Fork してブランチを作る
2. Make your change. Add a test in `tests/` if you can. / 変更して、できれば `tests/` にテストを追加
3. Run the tests: / テストを実行

   ```bash
   docker compose run --rm mojo mojo run -I src tests/test_vec3.mojo
   ```

4. Open a pull request. Small PRs are easier to review! / PR を出す（小さい PR ほどレビューしやすいです）

## Project rules / 方針

- **Every frame code → Mojo. Setup and tools → Python is OK.**
  毎フレーム動く処理は Mojo で。準備やツールは Python 連携で OK。
- **Mojo version is pinned** (see `Dockerfile`). Upgrades happen in a dedicated PR.
  Mojo のバージョンは固定しています。上げるときは専用の PR で。
- **Be kind.** We are all learning. / **優しく。** みんな学んでいる途中です。

## License / ライセンス

By contributing, you agree that your contributions are licensed under the [Apache License 2.0](LICENSE).
コントリビューションは Apache License 2.0 で公開されることに同意したものとみなします。
