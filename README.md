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
| Hogyan működnek a rendszerek? | [`docs/systems/`](docs/systems/) |
| M1-beszámoló és képernyőképek | [`docs/reports/M1/M1_REPORT.md`](docs/reports/M1/M1_REPORT.md) |

## Gyors indulás

```bash
tools/setup_godot.sh                 # Godot 4.7.2 Stable telepítése (ellenőrzött checksummal), az utolsó sor a bináris útvonala
export GODOT_BIN=<a fenti útvonal>   # vagy legyen a `godot` a PATH-ban
pip install Pillow
tools/ci/run_all_checks.sh           # minden ellenőrzés: stúdió, eszköztesztek, assetek, adatok, Godot-tesztek
```

A játék megnyitása az editorban: `godot --path game --editor`.

## Játék futtatása

```bash
godot --path game                                         # a játék (M1 vertical slice), Lámpásvölgyből indul
godot --path game -- --start-location=mycelium_sanctum    # közvetlenül egy helyszínre (fejlesztői kapcsoló)
```

| Akció | Billentyű |
|---|---|
| Mozgás (4 irány) | W A S D vagy nyilak |
| Támadás | J vagy bal egérgomb |
| Kitérés | K vagy Shift |
| Beszélgetés NPC-vel / következő sor | E |

Az útvonal: Lámpásvölgy → Suttogó Rengeteg → Spórakripta → Micéliumszentély (boss) → győzelmi portál. További fejlesztői kapcsolók:
[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) 9.6. A rendszerek játéktervezői leírása: [`docs/systems/`](docs/systems/).

## Képernyőképek / beszámoló

- Az M1 részletes fejlesztési beszámolója: [`docs/reports/M1/M1_REPORT.md`](docs/reports/M1/M1_REPORT.md).
- Képernyőképek (8 jelenet, 1280×720 és 1920×1080): [`docs/reports/M1/screenshots/`](docs/reports/M1/screenshots/).
  Újrafelvétel: `bash tools/ci/capture_m1_screens.sh <célmappa>` (Xvfb kell hozzá).
- Automatizált végigjátszás: `bash tools/qa/run_e2e.sh`.
- Böngészős változat: `bash tools/ci/export_web.sh <célmappa>` (Godot 4.7.2 Web export, egyszálú; az indító oldal: `web/game.html`).

![Lámpásvölgy](docs/reports/M1/screenshots/1280x720_01_lantern_hollow.png)
