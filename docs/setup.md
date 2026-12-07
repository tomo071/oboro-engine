# Setup Guide

[日本語](setup.ja.md)

Mojo runs on Linux.
So that everyone develops in the same environment, we **run Mojo inside a Docker container (Linux)**.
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
git clone https://github.com/<owner>/oboro-engine.git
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

Feel free to ask in an issue (English or Japanese is fine).
Your questions help us find the confusing parts of this guide.
