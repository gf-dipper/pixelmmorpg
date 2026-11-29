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
│   │   ├── main.tscn         # boot: elindítja a GameFlow-t (vagy --dev-scene esetén egy tesztszobát)
│   │   ├── entities/         # player.tscn, npc.tscn (később ellenségek)
│   │   ├── world/            # location.tscn (a futásidőben épített helyszín váza)
│   │   └── dev/              # fejlesztői tesztjelenetek (movement_test.tscn) – nem játéktartalom
│   ├── scripts/
│   │   ├── core/             # main.gd, game_flow.gd, dev_args.gd, json_data.gd, physics_layers.gd
│   │   ├── systems/          # tiszta logika: direction4, four_dir_input, movement_model, character_sprite_loader
│   │   ├── world/            # pályaépítés és világ: map_data, tileset_def, world_builder, world_data, location, npc, párbeszéd, propok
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
- `scenes/main.tscn` + `scripts/core/main.gd`: a `Main` a tartós gyökér, a `load_world(scene_path) -> Node` és a
  `set_world(node)` cseréli a világot (jel: `world_loaded(world)`). Indításkor a `start_game()` egy `GameFlow`-t tesz be
  (lásd 9.6). A fejlesztői tesztszobák a `-- --dev-scene=movement_test` (vagy `combat_test`, vagy `res://…tscn`) kapcsolóval
  indulnak.
- `scenes/dev/movement_test.tscn`: kódból rajzolt padló 32×32-es rácsvonalakkal (`dev_grid_floor.gd`, 30×20 tile),
  szegélyfalak és néhány akadály `StaticBody2D`-ként a `world` rétegen (`movement_test_room.gd`), `Entities` (y-sort) alatt
  a játékos. Nem játéktartalom; a valódi pályák a `game/data/world/` adataiból épülnek majd.

### 9.6 Világ és játékfolyam (TASK-M1-P3, LP-W)

A helyszínek **futásidőben** épülnek a World Designer adataiból (`game/data/world/`: `locations.json`, `legend.json`,
`maps/<id>.txt`, `creatures.json`, `npcs.json`). A kód nem tartalmaz pályát vagy párbeszédszöveget (A-005).

| Osztály / fájl | Feladat |
|---|---|
| `MapData` (`scripts/world/map_data.gd`) | Tiszta adat, Node nélkül. Az ASCII és a legend betöltése (`from_text`, `load_file`, `for_location`), méret-validálás a `size_tiles` ellen (a hibák az `errors` listába kerülnek, nincs összeomlás), `glyph_at`, `semantic_at`, `is_walkable`, `is_trigger`, `find_glyph`, `zones(glyph)` (a 4-szomszédos azonos jelek egy zónát alkotnak), `reachable_from` (BFS), `arrival(glyph)`, `terrain_glyph_at` (a jelölők alatti talaj: `P` → út; `N`, `<`, `>`, `S` → út, ha van út-szomszédjuk, különben talaj; `E`, `L`, `B`, `W` → talaj). Segédek: `cell_feet` (a talppont a tile-on: x+16, y+24), `cell_center`, `pixel_to_cell`, `row_runs`. |
| `TilesetDef` (`scripts/world/tileset_def.gd`) | A `game/assets/tiles/<biome>/<biome>_tiles.json` olvasása a szerződés (M1_INTERFACES 3.) szerint. Lista = variánsok, determinisztikus választással (`variant_hash(x, y, salt)`, platformfüggetlen egész hash). 9-slice = a négy oldalszomszéd alapján (`slice_key(up, down, left, right)`); hiányzó kulcs esetén `c`. Csoportok a szomszédszabályhoz: az ajtó a ház része (`house` + `house_door`), a híd nem vágja ketté a vizet (`water` + `bridge`); a pálya széle „azonosnak” számít. Tiszta függvény: `atlas_for(map, x, y) -> Vector2i` (`NONE`, ha a cellára nem kell objektum-tile), `ground_atlas_for(x, y)`. `create_placeholder(biome)`: kódból generált palettás atlasz (`placeholder_tile_painter.gd`, a `studio_base.hex` színeivel, biomonként eltérő talajjal). |
| `WorldBuilder` (`scripts/world/world_builder.gd`) | Futásidejű `TileSet`: a 0. forrás a biom PNG-je (ha van), az 1. forrás a placeholder atlasz (mindig megvan, szemantikánkénti tartalék, figyelmeztetéssel). Két `TileMapLayer`: **Ground** (minden cellán a biom talaja) és **World** (út, dekor, víz, fal, fa, ház, akadály). Minden nem járható cella teljes tile-os ütközőt kap a `world` fizikai rétegen, **alternatív tile-lal** (így ugyanaz az atlasz-tile ütközővel és anélkül is használható). A tile nélküli blokkoló cella (az `S` szentély) átlátszó ütköző tile-t kap. Tesztsegéd: `cell_has_collision(layer, cell)`. |
| `WorldData` (`scripts/world/world_data.gd`) | A JSON-ok beolvasása: `location(id)`, `creature(id)`, `npcs_in(id)`, `respawn_location_id()` (`respawn_point: true`), `map_for(id)` (gyorsítótárral), `scene_for_creature(entry)`: `enemy`/`elite` → `res://scenes/entities/enemy.tscn`, `boss` → `res://scenes/entities/boss_<id>.tscn`. |
| `Location` (`scenes/world/location.tscn`, `scripts/world/location.gd`) | Egy helyszín. Gyerekei: `Ground`, `World` (tile-ok), `FloorProps` (győzelmi portál), `Entities` (**y-sort**: játékos, NPC-k, lények, szentély), `Triggers`. `setup(entry, world, {"defeated": [...], "portal_active": bool})`; a tartalom a `_ready`-ben épül, így a lény-jelenetek `_ready`-je a `configure()` előtt lefut. Trigger-zónák (`Area2D`, réteg: `trigger`, maszk: `player`, soronként összevont téglalapokkal): kijáratok (`exit_entered(connection)`), portál (`portal_entered`), boss-aréna (`arena_entered`: azok a járható cellák, amelyek 2 tile-nál messzebb vannak minden `<`/`>` cellától). Lények: spawn-jelenként egy példány; ha a jelenet nincs meg, `placeholder_creature.gd` (a szerződés felülete: `configure`, `activate`, `died`, `health_changed`, és teszthez `kill()`). Jelek: `boss_died`, `creature_died`. |
| NPC (`scenes/entities/npc.tscn`, `scripts/world/npc.gd`) | `configure(npcs.json bejegyzés)`, a talppont a `spawn_tile`-on. Sprite: az `npc_<id>` asset (előbb a közös betöltővel, majd egy helyi, „csak down sor” olvasóval), különben kódból rajzolt placeholder. Kis ütköző a `world` rétegen (nem lehet átsétálni rajta), `InteractArea` az `interactable` rétegen (egy későbbi játékos-szenzorhoz). `can_interact(pos)`: 40 px-en belül. „[E]” jelzés a feje fölött. |
| Párbeszéd | `DialogueState` (tiszta: `start`, `advance`, `close`; jelek: `line_changed`, `finished`) + `dialogue_box.gd` (`CanvasLayer`, egész pixeles doboz a 640×360-as vásznon, palettaszínek, élsimítás nélküli betű a `PixelUi` segítségével). Párbeszéd alatt `player.input_enabled = false`. |
| Propok | `WorldProps`: `respawn_shrine.png` (64×64, a 2×2-es `S` blokk, az origó az alján a y-sorthoz), `victory_portal.png` (64×32: inaktív és aktív kocka). Hiányzó PNG esetén kódból rajzolt placeholder. `victory_portal.gd`: `set_active`, `is_active`. |
| `GameFlow` (`scripts/core/game_flow.gd`) | A futás állapota és a játékmenet. A tartós `Player` példány a helyszínek között átkerül (a HP és a többi állapot megmarad, LOC-004). A HUD-ot (`res://scenes/ui/hud.tscn`, ha létezik) példányosítja: `bind_player`, az arénába lépéskor `bind_boss`. Párbeszéd és „Győzelem!” felirat. Lásd lent. |
| `DevArgs` (`scripts/core/dev_args.gd`) | A fejlesztői és QA-kapcsolók tiszta értelmezője (lásd lent). |

**Játékfolyam (GameFlow):**
- Indulás: a `respawn_point: true` helyszínen (Lámpásvölgy), a `P`-n. A kamera határa a pálya pixelmérete (`Player.set_camera_limits`).
- Helyszínváltás: a kijárat-zónába lépve (deferred hívással, a fizikai callbackon kívül) betölti a célt, és a cél `arrive_via`
  zónája melletti első járható, nem trigger tile-ra teszi a játékost (a zóna közepétől indulva, a pálya közepe felé eső oldalt
  előnyben részesítve), befelé nézve. Így nem pattan vissza (LOC-005). Egyszerre csak egy váltás fut. A lények újratöltéskor újraéledenek.
- Halál (`Player.died`, ha létezik): `RESPAWN_DELAY` = 1,5 s múlva betölti a Lámpásvölgyet, a játékost a `P`-re teszi, majd
  meghívja a `player.respawn(pos)`-t (ha létezik). Nincs veszteség (D-014). A várakozás alatti ismételt `died` nem duplázódik.
- Boss: az arénába lépve `boss.activate()`. A `died` jelére `defeated_bosses[id] = true` (a futás végéig megmarad), és a portál
  aktív lesz. Újratöltéskor a legyőzött boss nem jelenik meg, a portál aktív marad. A portálba lépve (csak aktív állapotban) a
  `W` kapcsolat céljára kerül (`lantern_hollow`, `P`), és 6 s-ig „Győzelem!” felirat látszik (`victory` jel).
- Interakció: az `interact` (E) akció a legközelebbi, 40 px-en belüli NPC-vel párbeszédet indít, majd soronként léptet.
- A harc-API-t (LP-C) **duck-typinggal** használja (`has_signal`/`has_method`), így harc nélkül is fut.
  Jelek: `location_changed(id)`, `player_respawned(pos)`, `boss_defeated(id)`, `victory()`.

**Fejlesztői és QA-kapcsolók** (a `--` utáni felhasználói argumentumok, `OS.get_cmdline_user_args()`):

| Kapcsoló | Hatás |
|---|---|
| `--start-location=<id>` | Ezen a helyszínen indul (ismeretlen id esetén a városban, figyelmeztetéssel). Az alapértelmezett belépési pont a `P`, ha nincs, a `<` zóna. |
| `--spawn=<x>,<y>` | Erre a tile-ra kerül (ha nem járható, a belépési pontra, figyelmeztetéssel). |
| `--boss-defeated` | Minden boss legyőzöttnek számít (a portál aktív, a boss nem jelenik meg). |
| `--dialogue=<npc_id>` | Indításkor megnyitja az NPC párbeszédét (képernyőképhez). |
| `--dev-scene=<név vagy res://…>` | A játék helyett egy fejlesztői tesztszoba (`movement_test`, `combat_test` vagy egy `.tscn` útvonal). |
| `--qa-screenshot=<abszolút útvonal.png>` | N képkocka után elmenti a **640×360-as belső** képet PNG-be, majd kilép (ablakos futás kell). |
| `--qa-frames=<n>` | A képernyőkép előtti képkockák száma (alapértelmezés: 30). |

Példa (képernyőkép a Spórakriptáról, xvfb-vel):
```
xvfb-run -a -s "-screen 0 1280x720x24" godot --path game --rendering-driver opengl3 --resolution 1280x720 \
  -- --start-location=spore_crypt --spawn=20,27 --qa-screenshot=/tmp/crypt.png --qa-frames=20
```
A 2×-es és 3×-os ablakkép (RND-006 – RND-010) ellenőrzéséhez a teljes ablakot külső eszközzel kell rögzíteni (például
`import -window root` az xvfb kijelzőn), mert a `--qa-screenshot` a skálázás előtti belső képet menti.

**Tesztek:** `test_world_map_data.gd` (a 4 valódi térkép: méret, egyetlen `P`, kapcsolatok, spawnok, NPC-k, BFS-elérhetőség,
belépési pontok), `test_tileset_def.gd` (9-slice, variáns-determinizmus, placeholder), `test_world_builder.gd` (ütközés pontosan
a nem járható cellákon, valódi tileset PNG + JSON használata, szemantikánkénti tartalék), `test_game_flow.gd` (a helyszínlánc
oda-vissza, valódi trigger és tile-ütközés fizikai frame-ekkel, halál → újraéledés a `P`-n, aréna, a portál csak a boss halála
után aktív, párbeszéd, kapcsolók, `main.tscn` boot), `test_world_misc.gd` (`DevArgs`, `DialogueState`, NPC-jelenet, lény-placeholder).

## 10. Változásnapló

| Dátum | Változás | Szerző |
|---|---|---|
| 2026-11-29 | Az első verzió: projektváz, pixel-perfect beállítások, tesztkeretrendszer, CI | Koordinátor (M0) |
| 2026-11-29 | TASK-M1-P1: Input Map (7. pont), fizikai réteg konvenció (8. pont), mozgásrendszer (`Direction4`, `FourDirInput`, `MovementModel`, `Player`), `CharacterSpriteLoader` placeholderrel, pixel-perfect kamera, `Main.load_world`, fejlesztői tesztszoba, `data/player.json`. A tesztrunner az első frame-ben indul és `await`-eli a teszteket (jelenettesztek valódi fizikai frame-ekkel). Autoload nem lett felvéve. | Lead Programmer |
| 2026-11-29 | TASK-M1-P3 (LP-W): „Világ és játékfolyam” (9.6): `MapData`, `TilesetDef` + placeholder atlasz, `WorldBuilder` (TileMapLayer, futásidejű TileSet, ütközés alternatív tile-lal), `WorldData`, `Location`, NPC és párbeszéd, propok, `GameFlow` (helyszínváltás, halál → újraéledés, boss-aréna, győzelmi portál), `DevArgs` kapcsolók és `--qa-screenshot`. A `main.tscn` a `GameFlow`-t indítja, a tesztszobák a `--dev-scene` kapcsolóval érhetők el (a `test_player.gd` boot-tesztje a `test_game_flow.gd`-be került). Új mappák: `scenes/world/`, `scripts/world/`. Autoload nem lett felvéve. | Lead Programmer (LP-W) |
