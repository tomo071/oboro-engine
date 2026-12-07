# Oboro Engine 朧 🔥

**Memories fade. Stories remain.**
**Build game worlds that remember.**

[日本語はこちら / Japanese](README.ja.md)

Oboro Engine is a game framework written in [Mojo](https://www.modular.com/mojo), made together by the community.
Our first goal: give NPCs real memory — so they remember what you did, and talk to you about it.

> 🚧 **Status: very early.** We just started. Right now there is only a tiny math core.
> This is the best time to join — you can help shape everything.

## What does "Oboro" mean?

**Oboro (朧)** is a Japanese word for something soft and hazy — like the moon behind thin clouds.
In Japanese, we say *"oboroge na kioku"* (朧げな記憶) for a memory that is starting to fade.

That's exactly what we want to build:
characters whose memories slowly fade like real people's — but who never forget what truly matters.

The memory part of the engine is called **Shiori (栞)**, which means "bookmark".
Like a save point in an RPG, it keeps the important moments of your journey.

## Why I started this

Hi! I'm a web developer from Japan. To be honest, I'm new to game development.
But I love RPGs, and I believe AI can make games much, much more fun.

Imagine a blacksmith who still remembers that you saved his daughter 30 days ago.
Imagine a village where rumors change little by little as they spread.
Imagine casting a spell just by typing any words you like.

Today, making games like these is hard.
I want to make it easy — for everyone, not only for big studios.

## Why Mojo?

- **Fast like C, easy like Python.** Mojo is compiled, so heavy work can run every frame.
- **Python's AI world is right there.** We can use Python libraries for models and tools.
- **Positions and memories are both vectors.**
  A 3D position is `[x, y, z]`. A memory (embedding) is `[0.12, -0.8, ...]`.
  Mojo's SIMD can handle both in the same way.
  We think this is a really fun idea to build a game engine on.

## Roadmap

| Phase | What | Demo |
|---|---|---|
| 0 | `oboro.math` — Vec3, matrices, SIMD vector search | Benchmarks |
| 1 | `oboro.shiori` — NPC memory (importance, recency, forgetting, save/load) | Chat with an NPC in your terminal |
| 2 | 2D world + spatial memory (with Raylib) | NPCs walk, remember, and talk |
| 3 | 3D, GPU, more plugins | A fun AI game demo |

We don't plan to build everything from scratch.
We will connect great existing libraries (Raylib, Box2D, llama.cpp, ...) and focus on what makes Oboro special.

## Try it

Mojo runs on Linux, so we use Docker. On Windows, use WSL2 + Docker Desktop.
👉 **Step-by-step guide: [docs/setup.md](docs/setup.md)**

After setup:

```bash
docker compose run --rm mojo mojo run -I src examples/hello_vec3.mojo
```

```bash
docker compose run --rm mojo mojo run -I src tests/test_vec3.mojo
```

## Join us!

I don't have all the answers. That's exactly why I want to build this with you.

- New to Mojo? New to games? **Perfect — so am I.**
- Game developers, AI engineers, Mojo fans — all welcome.
- Ideas, questions, and "this is wrong" are all great contributions.

See [CONTRIBUTING.md](CONTRIBUTING.md) to get started.

**About language:** I'm Japanese and I use AI translation.
If my English sounds a little strange, that's why 😅
Please feel free to write in simple English or Japanese.

## License

[Apache License 2.0](LICENSE) — free to use in your own games, including commercial ones.

---

Let's make games where characters truly remember. 🔥
