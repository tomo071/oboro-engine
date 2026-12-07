# How to make an extension 🧩

[日本語](extensions.ja.md)

An Oboro extension is **just a Mojo folder named `oboro_something`, plus a small `oboro.toml` file**.
No special build, no sign-up. Put it on GitHub, and anyone can add it with one line.

> 🚧 This is the first version of extensions. When Mojo gets an official package manager, we plan to support it, too. These rules are made so they can be used there as they are.

## 1. Copy the template

Copy the whole [docs/extension-template](extension-template) folder into your own repository.

```
oboro_hello/              ← your repository (any name)
├── oboro.toml            ← the description (required)
├── README.md
├── LICENSE               ← choose one yourself
├── oboro_hello/          ← the code. Same name as "name" in oboro.toml
│   └── __init__.mojo
├── examples/hello.mojo
└── tests/test_hello.mojo
```

Replace `oboro_hello` with your extension's name (for example `oboro_weather`). Rename the `hello` files, too.

## 2. Write `oboro.toml`

```toml
name = "oboro_weather"      # starts with oboro_. Small letters, numbers and _ only
version = "0.1.0"
description = "Rain and sun change how NPCs feel / 天気で NPC の気分が変わる"
authors = ["Your Name"]
license = "Apache-2.0"
homepage = "https://github.com/you/oboro_weather"
mojo = "1.2"                # the Mojo version you tested with
needs = []                  # "ai" if you use AI, "screen" if you draw
```

| Key | Meaning |
|---|---|
| `name` | The name people `import`. It cannot be the same as an official one (`oboro_ai`, `oboro_screen`) |
| `mojo` | People who add it with another Mojo version see a warning |
| `needs` | The containers it needs. People who add it are told which one to use |

## 3. Write the code

Write it in `oboro_weather/__init__.mojo`. You can use Oboro's core directly:

```mojo
from oboro.shiori import MemoryBook
from oboro_screen import Screen     # when needs = ["screen"]
```

For more files, add `.mojo` files in the same folder and load them in `__init__.mojo` with `from .rain import ...`.

## 4. Check it

Keep the extension you are making in `my-extensions/` inside the Oboro repository (for example `my-extensions/oboro_weather`). From inside Docker, folders outside the repository cannot be seen. Git ignores `my-extensions/`, so you won't commit it to Oboro by mistake.

Check its shape:

```bash
docker compose run --rm mojo python tools/oboro.py check my-extensions/oboro_weather
```

If it says `OK`, the shape is right. For your tests, add your extension's folder with `-I`:

```bash
docker compose run --rm mojo mojo run -I src -I my-extensions/oboro_weather my-extensions/oboro_weather/tests/test_weather.mojo
```

You can also try adding it straight from the folder:

```bash
docker compose run --rm mojo python tools/oboro.py add my-extensions/oboro_weather
```

## 5. Share it

1. Push it to GitHub.
2. When you pick a version, adding a tag is kind (for example `v0.1.0`).
3. People can add it with:

```bash
docker compose run --rm mojo python tools/oboro.py add https://github.com/you/oboro_weather@v0.1.0
```

Without `@v0.1.0`, the latest state is added. Either way, the exact commit is recorded.

4. To be listed in the README's "Community extensions", tell us in an issue or a PR 🎉

## Rules

- **Add a license.** Without one, others can't use it safely.
- **Explain in the README what it does and how to use it.** A screenshot helps a lot.
- **Measure it.** Paste the table from `tools/measure.py` into your README, so people know what PC they need.
- **No code that harms people**, like deleting files or sending data away. If we find any, we remove it from the list.

## What it can't do yet

- An extension that adds other extensions by itself (write it in your README, and people add them by hand)
- Extensions that need a new container, or a C library other than Raylib (please open an issue, let's talk!)
- Adding from places other than GitHub
