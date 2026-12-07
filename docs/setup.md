# Setup Guide

[日本語](setup.ja.md)

Right now, Mojo does not support Windows. It runs on Linux.
So that everyone develops in the same environment, we **run Mojo inside a Docker container (Linux)**.
(Dear Modular, we're waiting for Windows support... very, very patiently 🙏🔥)
The Mojo version is pinned in the `Dockerfile`, so "it only breaks on my PC" should rarely happen.

| Your PC | What you need |
|---|---|
| Windows | WSL2 (Ubuntu) + Docker Desktop ← **same as the maintainer** |
| Linux | Docker (Docker Engine or Docker Desktop) |
| macOS | Docker Desktop (should work, but not tested yet. Please tell us if it works!) |

---

## 1. Install WSL2 and Ubuntu (Windows only)

Open PowerShell **as Administrator** and run:

```powershell
wsl --install -d Ubuntu
```

Restart your PC. Ubuntu will start. Choose a user name and password.
From here, run every command in the **Ubuntu (WSL) terminal**.

## 2. Install Docker Desktop

1. Install and start [Docker Desktop](https://www.docker.com/products/docker-desktop/).
2. **On Windows:** go to Settings → Resources → **WSL integration**, and turn on Ubuntu.
3. Check it in the Ubuntu terminal:

```bash
docker compose version
```

If you see a version number, you're good.

## 3. Get the code

**On Windows:** put it inside WSL (for example, under `~/`).
If you put it under `/mnt/c/...` (a Windows folder), it will be very slow.

```bash
git clone https://github.com/tomo071/oboro-engine.git
```

```bash
cd oboro-engine
```

## 4. Build the container (first time only, takes a few minutes)

```bash
docker compose build
```

## 5. Run it

```bash
docker compose run --rm mojo mojo run -I src examples/hello_vec3.mojo
```

If the hero walks to the cave and you see `Arrived at the cave!`, it works 🎉

Let's run the tests too:

```bash
docker compose run --rm mojo mojo run -I src tests/test_vec3.mojo
```

## 6. AI features (optional)

`oboro_ai`, which compares the meaning of texts, needs extra Python libraries. They live in a separate `ai` container:

```bash
docker compose run --rm ai mojo run -I src examples/ai/blacksmith_talk.mojo
```

The first run builds the container and downloads the model (about 165 MB). If you don't use the AI parts, you can skip this.

The AI tests do not run in GitHub's CI. If you change `oboro_ai`, please run them on your PC:

```bash
docker compose run --rm ai mojo run -I src tests/ai/test_embed.mojo
```

## 7. Drawing in a window (optional)

`oboro_screen` opens a real window. It lives in a separate `screen` container:

```bash
docker compose run --rm screen mojo run -I src examples/screen/blacksmith_walk.mojo
```

**On Windows (WSL2)**, the window appears on your desktop. Nothing extra to install if your WSL has WSLg (Windows 11, or an updated Windows 10).
**On Linux and macOS**, we have not tested it yet. Please tell us how it went!

This draws with the CPU, so it works without a GPU. On Windows + WSL2 you can draw with the GPU, too:

```bash
docker compose run --rm screen-gpu mojo run -I src examples/screen/blacksmith_walk.mojo
```

The tests check the colors that were really drawn. They need no window. They do not run in GitHub's CI, so if you change `oboro_screen`, please run them on your PC:

```bash
docker compose run --rm screen xvfb-run -a mojo run -I src tests/screen/test_screen.mojo
```

## 8. See how much memory and CPU it uses

This measures every text sample and prints a table:

```bash
docker compose run --rm mojo python tools/measure.py
```

To measure just one, add its file name. You can play it as usual, and the table comes at the end:

```bash
docker compose run --rm mojo python tools/measure.py examples/blacksmith_shop.mojo
```

To include the AI sample, use the `ai` container:

```bash
docker compose run --rm ai python tools/measure.py
```

- **Peak memory** and **CPU time** are for the program alone. Very small programs (under 16 MB) cannot be measured exactly.
- **GPU** says "not measured" when the container cannot see the GPU. Use `screen-gpu` to measure it (NVIDIA only). It is for the whole PC, so close other apps first.
- Samples with a window are measured one by one. Close the window, and the table appears.

When you add a feature, please paste the table into your issue or pull request. It tells everyone what kind of PC they need.

## Tired of typing long commands?

Go inside the container, and you can use `mojo` directly:

```bash
docker compose run --rm mojo
```

```bash
mojo run -I src examples/hello_vec3.mojo
```

Type `exit` to leave.

## Editor

With VS Code, install the **WSL extension**, then run `code .` in the Ubuntu terminal.
Install the Mojo extension (by Modular) for syntax highlighting.

## Having trouble?

- **`docker` was working, but now it is "not found"** — is Docker Desktop running? If it is, check Settings → Resources → WSL integration again. It can turn itself off.

Feel free to ask in an issue (English or Japanese is fine).
Your questions help us find the confusing parts of this guide.
