# oboro_hello 👋

An example [Oboro Engine](https://github.com/tomo071/oboro-engine) extension: NPCs greet you like an old friend, or like a stranger.
[Oboro Engine](https://github.com/tomo071/oboro-engine) の拡張のお手本です。NPC が、顔なじみか初対面かで挨拶を変えます。

```bash
docker compose run --rm mojo python tools/oboro.py add https://github.com/you/oboro_hello
```

```mojo
from oboro_hello import greeting
```

How to make your own: [docs/extensions.md](https://github.com/tomo071/oboro-engine/blob/main/docs/extensions.md)
自分で作るには：[docs/extensions.ja.md](https://github.com/tomo071/oboro-engine/blob/main/docs/extensions.ja.md)
