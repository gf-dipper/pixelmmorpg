# PixelMMORPG – AI Game Studio

Hosszú távú, multiplayer fantasy MMORPG: részletgazdag, anime stílusú pixel art, top-down 2D perspektíva, **Godot 4.7.2 Stable**, **GDScript**.

A projektet egy AI fejlesztőstúdió építi: a **Creative Director** (ember) irányítja, a **koordinátor** (Claude) szervezi a munkát,
és öt subagent dolgozik rajta (Art Director, Lead Programmer, World Designer, QA Engineer, Technical Writer).

## Belépési pontok

| Mit keresel? | Hol? |
|---|---|
| Hol tartunk? | [`docs/PROJECT_STATUS.md`](docs/PROJECT_STATUS.md) |
| Mi a terv? | [`docs/ROADMAP.md`](docs/ROADMAP.md) |
| A játék koncepciója | [`docs/GDD.md`](docs/GDD.md) |
| Grafikai szabályok | [`docs/ART_BIBLE.md`](docs/ART_BIBLE.md) |
| Világ és kánon | [`docs/WORLD.md`](docs/WORLD.md) |
| Technikai felépítés | [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) |
| Ki mit csinálhat? | [`docs/AGENT_RULES.md`](docs/AGENT_RULES.md) |
| Napló | [`docs/DEVLOG.md`](docs/DEVLOG.md) |

## Gyors indulás

```bash
tools/setup_godot.sh                 # Godot 4.7.2 Stable telepítése (ellenőrzött checksummal), az utolsó sor a bináris útvonala
export GODOT_BIN=<a fenti útvonal>   # vagy legyen a `godot` a PATH-ban
pip install Pillow
tools/ci/run_all_checks.sh           # minden ellenőrzés: stúdió, eszköztesztek, assetek, adatok, Godot-tesztek
```

A játék megnyitása az editorban: `godot --path game --editor`.
