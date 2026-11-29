# Architektúra

> **Tulajdonos:** Lead Programmer. A „Rögzített döntések” csak CD-jóváhagyással módosíthatók.
> **Utolsó frissítés:** 2026-11-29

## 1. Rögzített döntések

| # | Döntés | Érték |
|---|---|---|
| A-001 | Motor | **Godot 4.7.2 Stable** (beta vagy RC verzió nem használható). Telepítés: `tools/setup_godot.sh` (rögzített SHA-512 hash). |
| A-002 | Nyelv | **Csak GDScript**, statikus típusokkal. C# és GDExtension csak CD-jóváhagyással. |
| A-003 | Projekt helye | A Godot projekt a `game/` mappában van (`game/project.godot`). A repó gyökerében a dokumentáció és az eszközök vannak. |
| A-004 | Pixel-perfect renderelés | Nearest szűrő, egész számú skálázás (`stretch/scale_mode = integer`), 2D pixelsnap. Ezt egy automatizált teszt ellenőrzi. |
| A-005 | Adatvezérelt tartalom | A játéktartalom (tárgyak, lények, NPC-k, küldetések) a `game/data/` mappában van, nem a kódban. |
| A-006 | Szerver-authoritatív elv | Már a prototípusban is a bemenet csak szándék, a játékállapotot a szimuláció számolja. A logika a megjelenítéstől elválasztva. |
| A-007 | Tesztelés | Minden ellenőrzés a `tools/ci/run_all_checks.sh` szkripttel fut, helyben és a GitHub Actionsben is. |
| A-008 | Felbontás | 640×360 belső felbontás, alapértelmezett ablak 1280×720, `viewport` stretch, egész számú skálázás (CD, 2026-11-29). |
| A-009 | Renderelő | Godot **Compatibility** renderer (OpenGL 3 / WebGL 2) (CD, 2026-11-29). |

## 2. Javasolt döntések (CD-jóváhagyásra vár)

| # | Javaslat | Indoklás |
|---|---|---|
| P-003 | Hálózat (M2-től): Godot high-level multiplayer (ENet), dedikált headless szerver | Natív, GDScriptből használható. A prototípus után újraértékeljük az MMO-léptékhez. |
| P-004 | Adatbázis és backend | Nyitott, az M2 előtt döntünk (perzisztencia, fiókok, kereskedelem). |

## 3. Mappaszerkezet

```
pixelmmorpg/
├── CLAUDE.md                 # koordinátori utasítások
├── .claude/agents/           # subagentek
├── .claude/hooks/            # hook szkriptek (pl. QA path guard)
├── docs/                     # közös projektmemória
├── art/                      # forrás-art, paletták (Art Director)
├── tools/
│   ├── setup_godot.sh        # Godot 4.7.2 telepítő (rögzített checksum)
│   ├── art/                  # asset-validátor és generátorok
│   ├── data/                 # adatvalidátor
│   ├── qa/                   # QA-szkriptek (balansz, szimuláció)
│   ├── ci/                   # ellenőrző szkriptek
│   └── tests/                # Python-tesztek az eszközökhöz
├── game/                     # Godot projekt
│   ├── project.godot
│   ├── scenes/               # .tscn
│   │   ├── main.tscn         # boot: betölti a kezdő jelenetet (Main.load_world)
│   │   ├── entities/         # player.tscn (később ellenségek, NPC-k)
│   │   └── dev/              # fejlesztői tesztjelenetek (movement_test.tscn) – nem játéktartalom
│   ├── scripts/
│   │   ├── core/             # main.gd, json_data.gd, physics_layers.gd
│   │   ├── systems/          # tiszta logika: direction4, four_dir_input, movement_model, character_sprite_loader
│   │   ├── entities/         # vékony Node-ok: player.gd
│   │   ├── dev/              # a fejlesztői jelenetek szkriptjei
│   │   └── ui/
│   ├── data/                 # tartalomadatok (JSON): player.json, world/ (World Designer)
│   ├── assets/               # importált grafika (characters/<nev>/<nev>.json + sheetek, tiles/, props/, ui/)
│   └── tests/                # GDScript-tesztek (framework/, unit/)
└── .github/workflows/ci.yml  # automatizált ellenőrzés
```

## 4. Tesztelés

- **GDScript-tesztek:** saját, függőség nélküli mini keretrendszer (`game/tests/framework/`).
  - Egy tesztfájl: `game/tests/unit/test_*.gd`, amely a `res://tests/framework/test_case.gd` osztályból származik, a metódusai neve `test_` előtaggal kezdődik.
  - Futtatás: `tools/ci/run_godot_tests.sh` (importálás, majd `godot --headless --path game -s res://tests/framework/runner.gd`).
  - A runner az első main-loop iterációban indul (a gyökér-viewport ekkor már a fában van, a tesztben hozzáadott Node-ok
    `_ready()`-t kapnak), és **minden tesztmetódust `await`-tel hív**: a jelenettesztek valódi fizikai frame-eket várhatnak
    (`await tree.physics_frame`). Headless módban az `Input.action_press()` működik (lásd `test_player.gd`).
  - Elbukik a futás, ha bármelyik assert elbukik, vagy ha a kimenetben `SCRIPT ERROR` vagy `Parse Error` szerepel.
- **Python-tesztek:** `python3 -m unittest discover -s tools/tests` (validátorok, hookok).
- **Asset-validálás:** `tools/art/validate_assets.py`. **Adatvalidálás:** `tools/data/validate_data.py`.
- **Stúdióellenőrzés:** `tools/ci/check_studio.py` – a kötelező dokumentumok és az agentfájlok megléte, formátuma.

## 5. Kódolási konvenciók

- Fájlnevek: `snake_case.gd`, `snake_case.tscn`. Osztálynevek (`class_name`): `PascalCase`, csak megosztott típusokra.
- Statikus típusok mindenhol. A projekt figyelmeztet a típus nélküli deklarációkra.
- Jelek (signals) használata a felfelé irányuló kommunikációra, közvetlen hívás lefelé.
- Autoloadot csak indokolt esetben, az `ARCHITECTURE.md`-ben dokumentálva lehet felvenni.

## 6. Autoloadok

| Név | Szkript | Feladat |
|---|---|---|
| – | – | (még nincs; a TASK-M1-P1 sem vett fel autoloadot, a megosztott típusok `class_name`-mel érhetők el) |

## 7. Bemenet (Input Map)

A `project.godot` `[input]` szakaszában, **fizikai billentyűkóddal** (kiosztásfüggetlen, QWERTZ-n is ugyanott van).

| Akció | Billentyű / gomb | Megjegyzés |
|---|---|---|
| `move_up` | W, ↑ | 4 irányú mozgás, nincs átló |
| `move_down` | S, ↓ | |
| `move_left` | A, ← | |
| `move_right` | D, → | |
| `attack` | J, bal egérgomb | irányított támadás a nézési irányba (M1.C1) |
| `dodge` | K, Shift | kitérés (M1.C1) |
| `interact` | E | NPC, ajtó, tárgy (később) |

A Space szándékosan szabad (későbbi javaslat: dodge vagy interact alternatíva, CD/QA visszajelzés alapján).
Gamepad-kiosztás még nincs. Egy billentyű nem tartozhat két játékakcióhoz (teszt: `test_input_and_layers.gd`).

## 8. Fizikai rétegek (collision layer konvenció)

A nevek a `project.godot` `[layer_names]` szakaszában vannak, a kódban a `PhysicsLayers` osztály konstansait használjuk
(`PhysicsLayers.bit(PhysicsLayers.WORLD)`). A kettő egyezését teszt ellenőrzi.

| Réteg | Név | Ki van rajta | Ki figyeli (mask) |
|---|---|---|---|
| 1 | `world` | falak, akadályok, a pálya ütközői (StaticBody2D, TileMap) | játékos, ellenség |
| 2 | `player` | a játékos teste (CharacterBody2D) és később a hurtboxa (Area2D) | ellenség teste, `enemy_attack` |
| 3 | `enemy` | ellenségek teste és hurtboxa | játékos teste, `player_attack` |
| 4 | `player_attack` | a játékos támadási hitboxa (Area2D, rövid ideig aktív) | – (ő maga maszkol: `enemy`) |
| 5 | `enemy_attack` | ellenséges támadások hitboxa | – (maszk: `player`) |
| 6 | `interactable` | NPC-k, ajtók, felvehető tárgyak interakciós zónája | játékos interakciós szenzora |
| 7 | `trigger` | pályaváltó és esemény-zónák (Area2D) | játékos |

A játékos jelenleg: `collision_layer = player (2)`, `collision_mask = world (1) + enemy (3)`.
A támadási hitbox (Area2D) a saját rétegén van, és `area_entered`-rel a célréteg hurtboxait figyeli; a hurtbox külön
Area2D, nem a mozgási ütköző (GDD 5.1).

## 9. Rendszerek

### 9.1 Mozgás (TASK-M1-P1)
Adatfolyam tickenként (A-006): **bemenet → szándék → szimuláció → állapot → megjelenítés**.

| Osztály | Fájl | Feladat |
|---|---|---|
| `Direction4` | `scripts/systems/direction4.gd` | `enum Dir { NONE=-1, DOWN, LEFT, RIGHT, UP }` – a sorrend = a sprite sheet sorai. `to_vector`, `to_name`, `from_name`, `from_vector`, `opposite`, `animation_name("walk", dir) -> "walk_down"`. |
| `FourDirInput` | `scripts/systems/four_dir_input.gd` | Lenyomási sorrend → **egy** aktív irány. A legutóbb lenyomott, még nyomva tartott irány nyer; elengedéskor a korábbi, még lenyomott irányra vált. `press`, `release`, `sync(down, left, right, up)` (pollozás tickenként), `get_active()`, `clear()`. |
| `MovementModel` | `scripts/systems/movement_model.gd` | `step(intent) -> Vector2` velocity (soha nem átlós), `facing` (a mozgás iránya, álláskor megmarad), `locked` (támadás/sérülés alatt nincs mozgás és fordulás), `speed_multiplier`, `facing_vector()`, jel: `facing_changed(facing)`. `from_config(dict)` a `data/player.json`-ból. |
| `Player` | `scripts/entities/player.gd`, `scenes/entities/player.tscn` | Vékony `CharacterBody2D` (`MOTION_MODE_FLOATING`). A Node origója = a talppont. Ütköző: 14×8 px téglalap, alja a talpponton. `physics_step` → `read_input_intent()` → `simulate(intent, delta)` → `move_and_slide()`. `input_enabled = false` esetén az `external_intent` vezérli (hálózat, AI, átvezető). Jelek: `facing_changed`, `moving_changed`. |

Paraméterek: `game/data/player.json` – `move_speed` (px/s). Az alapérték **120 px/s** (3,75 tile/s): 60 Hz-es fizikánál
pontosan 2 px/tick, így a mozgás egyenletes egész pixeles lépésekből áll (a 96 px/s 1,6 px/tick lenne, ami 1–2 px-es
váltakozó lépésekkel enyhe akadozást okoz). A fizika rögzítetten 60 tick/s (`physics/common/physics_ticks_per_second`).
A harcértékek (HP, sebzés, cooldownok) később ugyanide kerülnek.

### 9.2 Pixel-perfect megjelenítés és kamera
- A fizikai pozíció lehet tört (csúszás falon, sebességszorzó), de a megjelenítés mindig egész pixelen van:
  a `Player/Visual` Node minden frame-ben `round(global_position) - global_position` eltolást kap, a `Camera2D`
  (`top_level = true`) pedig pontosan `round(global_position)`-ön áll. Így a sprite és a kamera **ugyanarra** az egész
  pixelre kerekít, nincs egymáshoz képesti 1 px-es remegés.
- `position_smoothing` kikapcsolva (tört kamerapozíciót és remegést okozna). Ha később kell, egész pixelre kerekített saját
  simítással oldjuk meg.
- `Player.set_camera_limits(Rect2i)`: a pályabetöltő állítja be a térkép pixelméretére.

### 9.3 Karakter-sprite betöltés
`CharacterSpriteLoader` (`scripts/systems/character_sprite_loader.gd`), az Art Directorral egyeztetett konvenció:
`game/assets/characters/<nev>/<nev>.json`:
```json
{"frame_size": [64, 64], "pivot": [32, 60], "directions": ["down", "left", "right", "up"],
 "animations": {"idle": {"file": "player_idle.png", "frames": 4, "fps": 4, "loop": true},
                "walk": {"file": "player_walk.png", "frames": 6, "fps": 10, "loop": true}}}
```
- Animációnként egy sheet: sorok = irányok (a `directions` sorrendjében, mind a 4 kötelező), oszlopok = kockák.
- Eredmény (`CharacterSpriteLoader.LoadResult`): `frames: SpriteFrames` (animációnevek: `<animacio>_<irany>`, pl. `walk_down`),
  `offset = -pivot` (`AnimatedSprite2D.centered = false` mellett a pivot pontosan a Node origójára esik), `frame_size`,
  `pivot`, `is_placeholder`, `errors`.
- Hiányzó vagy hibás asset esetén **nincs összeomlás**: kódból rajzolt, jól látható placeholder (16×40-es magenta test a
  talpponton, sárga irányjelző nyíl a fej fölött, `idle` 1 kocka, `walk` 2 kocka). A hibás egyedi animációt kihagyja
  (a többi használható), az okot az `errors` listába és figyelmeztetésként írja ki.
- Textúra: importált erőforrás (`load`), ennek hiányában `Image.load_from_file` (nem importált fájl, `user://` tesztsheet).
- Animációválasztás a `Player`-ben: `walk_<facing>` mozgás közben (falnak menve is), egyébként `idle_<facing>`; ha az egyik
  hiányzik, a másikra esik vissza.

### 9.4 Boot és fejlesztői tesztszoba
- `scenes/main.tscn` + `scripts/core/main.gd`: a `Main` a tartós gyökér, a `load_world(scene_path) -> Node` cseréli a
  világ-jelenetet (jel: `world_loaded(world)`). Most a `START_SCENE` = `res://scenes/dev/movement_test.tscn`.
- `scenes/dev/movement_test.tscn`: kódból rajzolt padló 32×32-es rácsvonalakkal (`dev_grid_floor.gd`, 30×20 tile),
  szegélyfalak és néhány akadály `StaticBody2D`-ként a `world` rétegen (`movement_test_room.gd`), `Entities` (y-sort) alatt
  a játékos. Nem játéktartalom; a valódi pályák a `game/data/world/` adataiból épülnek majd.

## 10. Változásnapló

| Dátum | Változás | Szerző |
|---|---|---|
| 2026-11-29 | Az első verzió: projektváz, pixel-perfect beállítások, tesztkeretrendszer, CI | Koordinátor (M0) |
| 2026-11-29 | TASK-M1-P1: Input Map (7. pont), fizikai réteg konvenció (8. pont), mozgásrendszer (`Direction4`, `FourDirInput`, `MovementModel`, `Player`), `CharacterSpriteLoader` placeholderrel, pixel-perfect kamera, `Main.load_world`, fejlesztői tesztszoba, `data/player.json`. A tesztrunner az első frame-ben indul és `await`-eli a teszteket (jelenettesztek valódi fizikai frame-ekkel). Autoload nem lett felvéve. | Lead Programmer |
