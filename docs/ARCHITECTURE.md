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
| A-010 | Hálózati modell | Godot 4.7.2 **headless zónaszerverek** futtatják a szimulációt ugyanazzal a GDScript-harcmaggal, mint a kliens (szerver-authoritatív, A-006); sim 60 Hz, snapshot 20 Hz; ENet saját, tömör replikációs protokollal (nem MultiplayerSynchronizer). Részletek: `docs/design/TECH_ARCHITECTURE.md` (CD, 2026-11-30, D-034). |
| A-011 | Backend és adatbázis | Saját üzemeltetésű **Nakama OSS** (fiók, chat, céh, tárolás) + **PostgreSQL**; játékadat a `game` sémában, csak a Nakama-modul írja; a Unique-egyediség adatbázis-kényszer (`PRIMARY KEY (realm_id, template_id)`); kettős könyvelésű ledger, `tx_id`-idempotencia, append-only szervertörténelem (CD, 2026-11-30, D-034). |
| A-012 | Szerveroldali nyelvek | A zónaszerver **GDScript** (A-002 kiterjesztése). **Szűk kivétel az A-002 alól:** a Nakama-modul **TypeScript**, a kritikus gazdasági műveletek Postgres-függvényben/kényszerben; Go csak mérés indokolta esetben, külön CD-döntéssel (CD, 2026-11-30, D-034). |
| A-013 | Hosting és üzemeltetés | **Hetzner EU** (GDPR), Docker; alfa: 1 VPS (~15–25 €/hó); menedzselt backend nincs. Új gyökérmappa: `server/` (Nakama-modul, migrációk, compose). Nincs új Godot-addon: saját vékony Nakama-kliens a `game/`-ben (CD, 2026-11-30, D-034). |
| A-014 | Platformok | Elsődleges: asztali (Steam), ENet/UDP. A webes build csak playtest (WebSocket) (CD, 2026-11-30, D-034). |
| A-015 | Hálózati telegraph-szabály (D-013) | Ellenséges windup ≥ 0,35 s; a telegraph a szerver kezdő tickjét hordozza; 100 ms-os védekezői türelem (a korábbi időbélyegű kitérés nyer); PvP-visszatekerés ≤ 150 ms (a T5 pontosítja). CCU-célok: alfa 50, béta 300–500, kiadás 1000–2000/realm (az M2-es terhelésmérés után megerősítendő) (CD, 2026-11-30, D-034). |

## 2. Javasolt döntések (CD-jóváhagyásra vár)

| # | Javaslat | Indoklás |
|---|---|---|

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
- Animációnként egy sheet: sorok = irányok (a `directions` sorrendjében), oszlopok = kockák. A `directions` lehet részhalmaz,
  de a `down` kötelező: a hiányzó irányok a `down` sort kapják (a boss csak `["down"]`, M1_INTERFACES 2.). A `"loop": false` érvényes (pl. `death`).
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

### 9.5 Harc (TASK-M1-P2, LP-C)
Valós idejű akcióharc (GDD 5.1, D-013), tab-target nincs. Ugyanaz az elv, mint a mozgásnál (A-006): **bemenet → szándék
(`CombatIntent`) → tiszta szimuláció `step(delta)`-val → állapot → vékony Node (fizika, megjelenítés)**. Minden logikai osztály
jelenetfa és `Input` nélkül, rögzített `delta`-val tesztelhető (QA 7.1).

**Komponensek** (`scripts/combat/`, `scripts/ai/`):

| Osztály | Fájl | Feladat |
|---|---|---|
| `DamageInfo` | `combat/damage_info.gd` | Egy találat: `amount`, `source`, `source_id`, `direction` (egységvektor, a támadótól el), `knockback` (px). |
| `Health` | `combat/health.gd` | `max_hp`, `hp`, `invulnerable_time` (+ tartós `invulnerable`), `apply_damage(info) -> bool` (halott/sérthetetlen → `false`), `grant_invulnerability(s)` (csak hosszabbít), `reset()`, `step(delta)`. Jelek: `damaged(info, current)`, `health_changed(current, maximum)`, `died()` (egyszer). |
| `AttackTimeline` | `combat/attack_timeline.gd` | Állapotgép: **IDLE → WINDUP → ACTIVE → RECOVERY → COOLDOWN → IDLE**. A maradék idő átkerül a következő fázisba (pontos tickszám). `cooldown` = két támadás **kezdete** közötti minimum (start-to-start). `start()`, `step()`, `cancel()`, `skip_to_recovery()`, `is_active()`, `is_busy()` (= mozgás zárva), `cooldown_remaining()`, `phase_progress()`. Jelek: `phase_changed`, `activated`, `deactivated`. |
| `DodgeModel` | `combat/dodge_model.gd` | Kitérés: rögzített irány, `speed × duration` út, start-to-start `cooldown`. Az i-frame-et a tulajdonos adja (`Health.grant_invulnerability(duration)`). |
| `CombatIntent` | `combat/combat_intent.gd` | Tickenkénti szándék: `move` (Direction4), `attack` (tartva = ismétlés cooldownonként), `dodge` (él). |
| `PlayerCombatModel` | `combat/player_combat_model.gd` | A játékos harca tisztán: `step(intent, delta) -> velocity`. Állapot: `normal`/`attack`/`dodge`/`hurt`/`dead`. A támadás iránya az indításkor lenyomott irány, egyébként a `facing`; támadás alatt a mozgás és a fordulás zárva (`MovementModel.locked`). Sérülés: villanás, `stagger_time` alatt hátralökés, `invulnerable_time` i-frame. `receive_hit(info)`, `respawn()`. |
| `RegenModel` | `combat/regen_model.gd` | Gyógyulás (D-021, lent: „Gyógyulás”): harcon kívüli regeneráció `step(health, delta, engaged) -> int`, `notify_combat()`, `is_engaging_state(name)`, akkumulátor; Örökmécses-közelség `is_near_shrine(feet, pivots)`, `try_shrine_heal(health, feet, pivots) -> int`. |
| `CombatGeometry` | `combat/combat_geometry.gd` | Hitbox-elhelyezés: a `[szélesség, mélység]` méret lefelé néző lényre értendő, balra/jobbra a tengelyek felcserélődnek; `origin: "front"` = a test elülső szélétől indul; domináns tengely szerinti irány. |
| `Hurtbox` | `combat/hurtbox.gd` | Külön `Area2D` (nem a mozgási ütköző), a tulajdonos testrétegén (`player`/`enemy`), csak `monitorable`. `accept_hit: Callable` dönt (i-frame, halál), jel: `hit_received(info)`. `enabled = false` → minden találat elutasítva. |
| `Hitbox` | `combat/hitbox.gd` | Támadási `Area2D` a `player_attack`/`enemy_attack` rétegen, maszk: az ellenfél testrétege (`set_team`). Az alakzat mindig engedélyezett, az `active` kapuz: **aktiváláskor azonnal** és utána minden fizikai tickben sebzi az átfedő hurtboxokat, aktiválásonként egyszer; az elutasított találatot (i-frame) a következő tickben újrapróbálja. `push_from_center` az AoE-hoz. Jel: `hit_landed`. |
| `Projectile` | `combat/projectile.gd` | Egyenes lövedék a talajsíkon (a gömb 12 px-rel feljebb rajzolva, árnyékkal): `enemy_attack` réteg, a `player` hurtboxot találja egyszer, i-frame-en átrepül. A `world` rétegen (fal, oszlop, tilemap) **alakzat-lekérdezéssel** ütközik, és eltűnik; `projectile_range` px vagy `active_time` s után is. Jel: `finished(reason)`: `hit`/`wall`/`range`. |
| `EnemyBrain` | `ai/enemy_brain.gd` | Közönséges lény AI-ja (lásd lent). |
| `BossBrain` | `ai/boss_brain.gd` | A Spóraanya AI-ja (lásd lent). |
| `CreatureDb` | `combat/creature_db.gd` | `find(id)`, `load_entries()` a `data/world/creatures.json`-ból (csak olvas). |
| `CombatFx`, `GroundShadow`, `SlashEffect`, `SlamTelegraph` | `combat/*.gd`, `combat/flash.gdshader` | Megjelenítés: villanó shader (a sprite alfája bináris marad), animáció-visszaesés, palettaszínek; motor rajzolta talajárnyék (félig átlátszó pixel-ellipszis); kardív (`assets/effects/slash`, hiányában kódból rajzolt ív); boss-gyűrű. |

**Ellenség-AI (`EnemyBrain`)** – `step(delta, self_pos, target_pos, has_target, line_clear) -> velocity`:
`IDLE ⇄ PATROL` (a spawn körül, `patrol_radius`, rögzített magú RNG: `creature_id.hash()`) → `CHASE` (célpont `aggro_range`-en
belül) → `WINDUP` (telegraph, irány rögzítve) → `ATTACK` (hitbox él) → `RECOVERY` → `CHASE`. Roham (`charge`): `WINDUP` →
`ATTACK` (egyenes vonal `charge_speed`-del, `charge_distance`-ig vagy falig) → `STUNNED` (= `recovery`, ütési ablak).
`RETURN` (leash): ha a célpont vagy a lény a spawntól `leash_range`-nél messzebb van, visszamegy, majd `IDLE`.
Választás: `attack_range`-en belül a `melee_arc`; különben a `charge`, ha a táv a `use_when_distance` ablakban van, a célpont
egy vonalban (merőleges eltérés ≤ 12 px) és a vonal szabad (a Node sugárral ellenőrzi a `world` rétegen). Ha a roham-ablakban
nincs egy vonalban, a kisebbik tengelyen igazodik. A windup hossza az attack `windup` mezője (ennek hiányában a lény
`telegraph_time`-ja). **Lény `attack_cooldown`: szünet a támadás vége (recovery) és a következő windup között.**

**Boss-AI (`BossBrain`)**: `DORMANT` → `activate()` → `IDLE` (a játékos felé fordul, lassan felé sodródik, de a spawntól
`aggro_range / 2`-nél messzebb nem; `attack_cooldown` szünet) → `WINDUP` → `ATTACK` → `RECOVERY` → `IDLE`. Mintaválasztás
(`choose_attack(distance)`): az első támadás, amelynek `use_when_distance` ablaka tartalmazza a távot (zárt intervallum, az
adatsorrend szerint: 96 px még csapás); ha egyik sem, a legközelebbi ablakú. `slam_aoe`: kör-hitbox a talpponton, sugár =
`hitbox.size[0]`, a `SlamTelegraph` gyűrű **ugyanebből az értékből**, a kitöltés a windup alatt középről kifelé nő.
`projectile`: a windup végén `projectile_count` lövedék `spread_deg` legyezőben a játékos **kioldáskori** helyzetére; a boss
ACTIVE fázisa ilyenkor egyetlen pillanat, az `active_time` a lövedék élettartama.

**Jelenetek és API** (a `GameFlow`/LP-W hívja):

| Jelenet | API | Jelek |
|---|---|---|
| `scenes/entities/player.tscn` (`Player`) | `respawn(at_position)` (teljes HP, élő, D-014: nincs veszteség), `is_dead()`, `is_moving_by_intent()` (az utolsó tick saját szándékú mozgás volt: járás mozgási szándékkal `normal` állapotban, vagy kitérés; hátralökés, állás, támadás, halál alatt `false`), `get_health()`, `get_max_health()`, `is_invulnerable()`, `attack_hitbox_active()`, `cooldown_remaining()`, `get_state_name()`, `apply_damage(info)`, `input_enabled`, `external_intent` / `external_attack` / `external_dodge`, `simulate_intent(intent, delta)` (a régi `simulate(intent, delta)` megmaradt), `try_shrine_heal(pivots) -> int`, `is_engaged_by_creatures()` (D-021) | `died()`, `health_changed(current, maximum)`, `damaged(amount)`, `healed(amount, source)` (`"regen"`/`"shrine"`), `respawned()`, `attack_started(dir)`, `dodge_started(dir)`, `facing_changed`, `moving_changed` |
| `scenes/entities/enemy.tscn` (`Enemy`) | `configure(creature)` (add_child előtt vagy után), `set_spawn(at)` (alapértelmezés: a pozíció az első tickben), `ai_enabled`, `is_dead()`, `get_health()`, `get_state_name()`, `is_telegraphing()`, `apply_damage(info)` | `died(creature_id)` (a halál pillanatában; a Node a halál-animáció után `queue_free`), `health_changed`, `damaged(amount)`, `state_changed(name)` |
| `scenes/entities/boss_spore_mother.tscn` (`BossSporeMother`) | `configure(creature)` (nélküle a `creatures.json` `spore_mother`-ét tölti), `activate()` (egy találat is felébreszti), `is_active()`, `is_dead()`, `get_health()`, `get_display_name()`, `choose_pattern(distance)`, `slam_radius()`, `projectile_parent` (alapértelmezés: a szülő Node) | `died(creature_id)`, `health_changed(current, maximum)`, `damaged`, `activated()`, `state_changed(name)` |
| `scenes/ui/hud.tscn` (`Hud`, `CanvasLayer`, layer 10) | `bind_player(player)`, `bind_boss(boss)` (`null` → rejtve; a boss halálakor **és amikor a boss elhagyja a jelenetfát** – a helyszíne kiürül – magától eltűnik és elengedi a referenciát; a korábbi, már felszabadított boss mellett is biztonságos, BUG-0001), `show_damage_number(world_pos, amount, on_player)`, `show_heal_number(world_pos, amount)` (zöld „+N”, D-021). A kötés az `add_child` előtt is működik. | – |

- Csoportok: `player` (a Player maga veszi fel; a lények innen keresik a célpontot), `enemies`, `bosses`, `hud`. A sebzésszámot a
  lények a `hud` csoporton át kérik (`CombatFx.show_damage_number`), így nincs szükség HUD-referenciára, és HUD nélkül sem hibáznak.
- Rétegek (8. pont): Player test `player` (maszk `world+enemy`), Player hurtbox `player`, Player hitbox `player_attack` → `enemy`;
  lény teste `enemy` (maszk `world+player+enemy`), hurtbox `enemy`, hitbox/lövedék `enemy_attack` → `player` (+ `world` a lövedéknél).
  A halott lény teste réteg nélküli (nem blokkol).
- Hurtbox-geometria: Player 12×20 téglalap, alja a talpponton; lény/boss: kör `hurtbox.size[0]` sugárral, a középpont `(0, -r)`.
  A Player hitboxa 28×20, a középpontja a test közepétől 20 px-re a nézési irányban; a slash effekt ugyanide kerül.
- Megjelenítés: a sérülés fehér villanás (shader, 0,1 s), utána bináris villogás az i-frame alatt; a telegraph sárgás pulzálás
  (lény, boss), a roham irányát szaggatott porcsík jelzi, a kábulás lila árnyalat. A hiányzó animáció visszaesik
  (pl. `hurt` → `idle`, `charge` → `attack` → `walk`, halál nélkül sötét árnyalat + villogás). Placeholder-sprite esetén a lények
  színezést kapnak (spórás vörös, kriptaspórás lila, boss zöld és 2× egész skála), hogy megkülönböztethetők legyenek.
- HUD: minden kódból rajzolva, egész pixeleken, `HudPixelFont` (3×5-ös bitmap betűk, ékezet → alapbetű), nincs élsimított font.
  Játékos HP-sáv bal felül, boss HP-sáv a név alatt alul középen, sebzésszám 2× skálán, 0,7 s alatt 14 px-t emelkedik, a végén villog.

**Adatmezők** – `game/data/player.json` (LP-C, a QA hangolja): `move_speed` 120, `max_hp` 100, `hurtbox_size` [12, 20],
`attack.{damage 10, windup 0.1, active_time 0.12, recovery 0.08, cooldown 0.35, hitbox_size [28, 20], hitbox_offset 20, knockback 6}`,
`dodge.{duration 0.25, speed 160, cooldown 0.8}`, `hurt.{invulnerable_time 0.4, knockback 4, stagger_time 0.15, flash_time 0.1}`,
`heal.{out_of_combat_delay 6.0, regen_per_second 2.0, shrine_radius 97, shrine_heal "full"}` (D-021; a `shrine_heal` szám is lehet:
ennyi HP-t gyógyít a teljes helyett).
A `creatures.json`-ból (World Designer) használt mezők: `id`, `name`, `hp`, `damage`, `move_speed`, `patrol_speed`, `patrol_radius`,
`attack_cooldown`, `aggro_range`, `leash_range`, `attack_range`, `telegraph_time`, `hurtbox.size`, `attacks[]`: `id`, `pattern`
(`melee_arc`/`charge`/`slam_aoe`/`projectile`), `damage`, `windup`, `active_time`, `recovery`, `hitbox.{shape,size,origin}`,
`use_when_distance`, `charge_speed`, `charge_distance`, `projectile_count`, `spread_deg`, `projectile_speed`, `projectile_range`,
opcionálisan `knockback` (px; hiányában lény 4, csapás 6, lövedék 4).

**Fejlesztői harc-tesztszoba:** `scenes/dev/combat_test.tscn` (`scripts/dev/combat_test_room.gd`): 44×26 tile-os szoba, játékos,
2 spórás, 1 kriptaspórás, a Spóraanya egy 4 oszlopos arénában (fal választja el, 4 tile-os nyílással), HUD. A boss 260 px-en belül
ébred; a lények 5 s, a játékos 1,5 s múlva újraéled. Nem játéktartalom, a `main.tscn` nem tölti be (közvetlenül futtatható).

**Gyógyulás (TASK-M1-P8, GDD D-021):** tiszta logika a `RegenModel`-ben (Node nélkül), a `PlayerCombatModel` birtokolja
(`regen`), az értékek a `player.json` → `heal` szakaszból jönnek.
- **Harcban van a játékos** (D-021: „harc közben nincs gyógyulás”), ha (a) az utolsó `out_of_combat_delay` másodpercben
  elfogadott találat érte (`receive_hit` → `true`) vagy támadást indított (`attack.start()` sikeres), VAGY (b) egy élő lény
  harcol vele: az `enemies` csoport tagjának `get_state_name()`-je a `RegenModel.ENGAGING_STATES`-ben van (`chase`, `windup`,
  `attack` – a roham is –, `recovery`, `stunned`; nem: `idle`, `patrol`, `return` = a leash után feladta, `dead`), VAGY (c) a
  `bosses` csoportban aktív (`is_active()`), élő boss van. A lények csak a `player` csoportot célozzák, és csak az aktuális helyszín
  van a jelenetfában, így ez a feltétel „őt célozza a helyszínen”. A (b)/(c) feltételt a `Player.is_engaged_by_creatures()` gyűjti
  (duck typing) minden `simulate_intent` elején, és a `PlayerCombatModel.engaged` mezőn adja át; a tiszta `RegenModel.step(...,
  engaged)` minden ilyen tickben nullázza az időzítőt (`notify_combat()`). Szerveroldalon ugyanez a lekérdezés a szimulációban fut.
- **Harcon kívüli regeneráció:** a `calm_time` minden fizikai tickben `delta`-val nő, amíg a játékos nincs harcban. Nullázza (az
  akkumulátorral együtt) a fenti (a)–(c) bármelyike. Az elutasított találat (i-frame) és a kitérés önmagában nem nulláz (de aktív
  boss mellett a (c) igen). Ha `calm_time ≥ out_of_combat_delay` (6,0 s = pontosan 360 tick), a
  **következő** ticktől a tört HP egy akkumulátorba gyűlik (`regen_per_second × delta`), és csak egész HP kerül a `Health`-be
  (`Health.heal`, ez küldi a `health_changed`-et → a HUD-sáv frissül). 60 Hz-en: az első HP a sebződés/támadás után 6,5 s-mal
  (390 tick), utána 30 tickenként 1 HP. A maximumon az akkumulátor 0 (nincs „bankolt” HP), halott játékos nem regenerál,
  az újraéledés (`respawn`) nullázza az időzítőt. A lépés a `PlayerCombatModel.step()` elején fut (a `health.step` után),
  az ugyanabban a tickben indított támadás utána nulláz. Determinisztikus: csak a `delta`-k összegétől függ
  (`EPSILON` = 1e-6 a lebegőpontos maradékra).
- **Örökmécses:** a `GameFlow._physics_process` minden tickben meghívja a `player.try_shrine_heal(location.shrine_positions())`-t
  (duck typing; halál és újraéledésre várás alatt nem). A `Location.shrine_positions()` a `respawn_shrine` prop-csomópontok
  világkoordinátája (= a prop pivotja, a 3×2-es `S` blokk alsó sorának közepe). Feltétel: **a játékos talppontja a pivottól
  legfeljebb `shrine_radius` (97) px-re** (zárt kör), élő és sérült játékos. Hatás: teljes HP (vagy `shrine_heal` HP), azonnal,
  **a harci időzítőtől függetlenül** (a falu biztonságos zóna). Választás a sugár mellett az „S blokk körüli 1 cellás sáv” helyett:
  egyetlen adatérték, nem függ a térkép rácsától és a prop lenyomatától, tisztán tesztelhető. **A 97 px indoklása:** a pivot a
  3×2-es `S` blokk alsó élének közepe (Lámpásvölgy: (656, 448); a prop-JSON pivotja (48, 108) ide kerül). A blokk körüli 1 cellás
  gyűrű járható celláinak talppontja (`MapData.cell_feet`: a cella közepe, 8 px-rel az alja felett): dél 24–68 px, oldalak
  64,5–75,5 px, észak középen 72–78,8 px, **az északi sarokcellák 96,3 px**; a `P` cella 64,5 px. A 80 px a 4-szomszédos cellákat
  és a `P`-t lefedné, a sarokcellákat nem, ezért a legkisebb egész, ami mindet lefedi: **97**. A teszt
  (`test_radius_covers_every_walkable_cell_around_the_s_block`) a térképből és a valódi pivotból számol, így egy térkép- vagy
  pivotváltozás után jelez. A falu biztonságos zóna, ezért a nagyobb sugárnak nincs harci kockázata.
- **Visszajelzés:** a mécses-gyógyítás `healed(amount, "shrine")` jelet küld; a `Player` zöld (`CombatFx.COLOR_GREEN_LIGHT`) „+N”
  lebegő számot kér a `hud` csoporton át (`CombatFx.show_heal_number` → `Hud.show_heal_number`; ugyanaz a sebzésszám-csomópont
  `prefix`-szel), és 0,25 s zöld villanást kap (`heal_flash_left`, a sérülés fehér villanása elsőbbséget élvez). A regenerációs
  tickek (`"regen"`) **nem** jelenítenek meg számot, csak a HP-sáv nő.
- Tesztek: `test_healing_regen.gd` (késleltetés, nullázás találatra/támadásra, elutasított találat és kitérés nem nulláz,
  maximum, halott, boss-harc szimuláció 90 s folyamatos támadással és 4 s-onkénti találattal, determinizmus; aktív boss mellett
  csak kitérő játékos nem regenerál – tiszta modellel és valódi boss-jelenettel –, a spórás `EnemyBrain` leash-e után pontosan
  6,5 s-mal jön az első HP, `ENGAGING_STATES`),
  `test_healing_shrine.gd` (sugár határa, távol/nincs mécses, halott, részleges `shrine_heal`, HUD zöld „+N”, regen-tick szám nélkül,
  az `S` blokk körüli összes járható cella és a `P` a sugáron belül, `GameFlow`: a `P`-n is teljes gyógyulás).

### 9.6 Világ és játékfolyam (TASK-M1-P3, LP-W)

A helyszínek **futásidőben** épülnek a World Designer adataiból (`game/data/world/`: `locations.json`, `legend.json`,
`maps/<id>.txt`, `creatures.json`, `npcs.json`). A kód nem tartalmaz pályát vagy párbeszédszöveget (A-005).

| Osztály / fájl | Feladat |
|---|---|
| `MapData` (`scripts/world/map_data.gd`) | Tiszta adat, Node nélkül. Az ASCII és a legend betöltése (`from_text`, `load_file`, `for_location`), méret-validálás a `size_tiles` ellen (a hibák az `errors` listába kerülnek, nincs összeomlás), `glyph_at`, `semantic_at`, `is_walkable`, `is_trigger`, `find_glyph`, `zones(glyph)` (a 4-szomszédos azonos jelek egy zónát alkotnak), `reachable_from` (BFS), `arrival(glyph)`, `terrain_glyph_at` (a jelölők és az `S` alatti talaj, a referencia-mockkal azonos szabállyal, lásd lent: „Kirakási szabály”). Segédek: `cell_feet` (a talppont a tile-on: x+16, y+24), `cell_center`, `pixel_to_cell`, `row_runs`. |
| `TilesetDef` (`scripts/world/tileset_def.gd`) | A `game/assets/tiles/<biome>/<biome>_tiles.json` olvasása a szerződés (M1_INTERFACES 3.) és az ART_BIBLE 7.1 kiterjesztései szerint: lista = variánsok; 9-slice objektum a 9 alapkulccsal és a kiterjesztett kulcsokkal (`v h v_t v_b h_l h_r single in_tl in_tr in_bl in_br`); `connects_with`; `nine_slice_variants`. A kulcsválasztás (`nine_key`, `neighbour_key`), a visszaesés (`resolved_slice_key`) és a hash (`variant_hash`) a referencia-implementációval azonos (lásd lent). Tiszta függvény: `atlas_for(map, x, y) -> Vector2i` (`NONE`, ha a cellára nem kell objektum-tile), `ground_atlas_for(x, y)`. `create_placeholder(biome)`: kódból generált palettás atlasz (`placeholder_tile_painter.gd`, a `studio_base.hex` színeivel, biomonként eltérő talajjal). |
| `WorldBuilder` (`scripts/world/world_builder.gd`) | Futásidejű `TileSet`: a 0. forrás a biom PNG-je (ha van), az 1. forrás a placeholder atlasz (mindig megvan, szemantikánkénti tartalék, figyelmeztetéssel). Két `TileMapLayer`: **Ground** (minden cellán a biom talaja) és **World** (út, dekor, víz, fal, híd). A fa, a ház, az ajtó és az `o` B+ óta prop (lásd „Prop-rendszer”), ezeken a cellákon a World réteg nem rajzol (`TilesetDef.PROP_SEMANTICS`, az `atlas_for` `NONE`-t ad), így a talaj látszik – kivéve a sűrű `T` (erdőfal) cellát: ott a régi sötét `tree` tile marad a „padló” (Art Director-javaslat, zártabb erdőfal). Minden nem járható cella teljes tile-os ütközőt kap a `world` fizikai rétegen, **alternatív tile-lal** (így ugyanaz az atlasz-tile ütközővel és anélkül is használható), **kivéve** a `populate(ground, world, prop_collision_cells)` harmadik paraméterében kapott cellákat (`PropPlacer.tile_free_cells`: magányos fa, `o`, `S` – ott a prop ütközése él). A tile nélküli blokkoló cella (ház, erdőfal) átlátszó ütköző tile-t kap. Tesztsegéd: `cell_has_collision(layer, cell)`. |
| `WorldData` (`scripts/world/world_data.gd`) | A JSON-ok beolvasása: `location(id)`, `creature(id)`, `npcs_in(id)`, `respawn_location_id()` (`respawn_point: true`), `map_for(id)` (gyorsítótárral), `scene_for_creature(entry)`: `enemy`/`elite` → `res://scenes/entities/enemy.tscn`, `boss` → `res://scenes/entities/boss_<id>.tscn`. |
| `Location` (`scenes/world/location.tscn`, `scripts/world/location.gd`) | Egy helyszín. Gyerekei: `Ground`, `World` (tile-ok), `FloorProps` (a propok talajárnyékai, mindig a karakterek alatt), `Entities` (**y-sort**: játékos, NPC-k, lények, lövedékek) és alatta `Entities/Props` (**y-sort**: minden prop, a portál és az Örökmécses is), `Triggers`. Mezők: `props`, `prop_placer`, `shrines`, `portal`, `props_root`. `setup(entry, world, {"defeated": [...], "portal_active": bool})`; a tartalom a `_ready`-ben épül, így a lény-jelenetek `_ready`-je a `configure()` előtt lefut. Trigger-zónák (`Area2D`, réteg: `trigger`, maszk: `player`, soronként összevont téglalapokkal): kijáratok (`exit_entered(connection)`), portál (`portal_entered`), boss-aréna (`arena_entered`: azok a járható cellák, amelyek 2 tile-nál messzebb vannak minden `<`/`>` cellától). Lények: spawn-jelenként egy példány; ha a jelenet nincs meg, `placeholder_creature.gd` (a szerződés felülete: `configure`, `activate`, `died`, `health_changed`, és teszthez `kill()`). Jelek: `boss_died`, `creature_died`. |
| NPC (`scenes/entities/npc.tscn`, `scripts/world/npc.gd`) | `configure(npcs.json bejegyzés)`, a talppont a `spawn_tile`-on. Sprite: az `npc_<id>` asset (előbb a közös betöltővel, majd egy helyi, „csak down sor” olvasóval), különben kódból rajzolt placeholder. Kis ütköző a `world` rétegen (nem lehet átsétálni rajta), `InteractArea` az `interactable` rétegen (egy későbbi játékos-szenzorhoz). `can_interact(pos)`: 40 px-en belül. „[E]” jelzés a feje fölött. |
| Párbeszéd | `DialogueState` (tiszta: `start`, `advance`, `close`; jelek: `line_changed`, `finished`) + `dialogue_box.gd` (`CanvasLayer`, egész pixeles doboz a 640×360-as vásznon, palettaszínek, élsimítás nélküli betű a `PixelUi` segítségével). Párbeszéd alatt `player.input_enabled = false`, a végén az előző érték áll vissza. |
| Propok | `PropDef`, `PropLibrary`, `PropPlacer`, `WorldProps`, `placeholder_prop_painter.gd`, `victory_portal.gd`, `looping_sprite.gd` – lásd lent: „Prop-rendszer (TASK-M1-P7)”. |
| `GameFlow` (`scripts/core/game_flow.gd`) | A futás állapota és a játékmenet. A tartós `Player` példány a helyszínek között átkerül (a HP és a többi állapot megmarad, LOC-004). A HUD-ot (`res://scenes/ui/hud.tscn`, ha létezik) példányosítja: `bind_player`, az arénába lépéskor `bind_boss`. Párbeszéd és „Győzelem!” felirat. Lásd lent. |
| `DevArgs` (`scripts/core/dev_args.gd`) | A fejlesztői és QA-kapcsolók tiszta értelmezője (lásd lent). |

**Kirakási szabály (TASK-M1-P4)** – a referencia-implementáció a `tools/art/envlib.py` (`nine_key`) és a
`tools/art/build_environment_review.py` (`render_map`, `resolve_underlying`, `tile_hash`), amely az
`art/review/environment_review.png`-t rajzolja. A játék cellára pontosan ugyanazt az atlasz-cellát teszi le:
1. **Talaj a jelölők alatt** (`MapData.terrain_glyph_at`): `P` alatt út. A többi jelölő (`E L B N < > W`) és az `S` alatt akkor
   út, ha legalább 2 oldalszomszédja „út-szerű” (`=`, `P`, `b` – a nyers jel számít, más jelölő nem), vagy a pálya szélén áll
   legalább 1 út-szerű szomszéddal, vagy `S` legalább 1 út-szerű szomszéddal; különben talaj. Ez a referencia szabálya, nem a
   `legend.json` szövege (az `E`/`L`/`B` alá „ground”-ot ír). Az M1 térképein a kettő egyezik (egyik `E`/`L`/`B`-nek sincs 2
   út-szomszédja), ezért a referenciáét követjük: így a review-kép és a játék garantáltan azonos.
2. **Lista** → `variants[variant_hash(x, y, 0) % n]`. **9-slice** → a 8 szomszéd alapján `nine_key` (ART_BIBLE 7.1 táblázata): a
   nyitott oldalak (N/E/S/W) halmazából a kulcs (`c t b l r tl tr bl br v h v_t v_b h_l h_r single`); ha egyik oldal sem nyitott,
   de pontosan egy átló igen → `in_tl`/`in_tr`/`in_bl`/`in_br`. „Azonos” = ugyanaz a szemantika vagy a `connects_with[<név>]`
   listájában szerepel (egyirányú). **A térképen kívüli szomszéd azonos.** Ha a descriptorban nincs `connects_with` kulcs, a
   `DEFAULT_CONNECTS_WITH` él (ház ↔ ajtó, víz → híd, út → híd); ha van (akár üresen), csak az számít.
3. **Visszaesés:** hiányzó kiterjesztett kulcs → a szerződés szerinti alapkulcs (amit egy csak 9 kulcsot ismerő motor választana,
   `base_slice_key`, pl. `v_t` → `tl`, belső sarok → `c`) → `c` → az első meglévő darab. A referencia közvetlenül `c`-re esik vissza;
   a jelenlegi 4 lapon ez sehol sem ad eltérést (a fixtúra-teszt ellenőrzi). Ha egy jövőbeli lapon eltérne, a teszt jelez.
4. **`nine_slice_variants[<név>][<kulcs>]`** (a visszaesés utáni kulcsra) → `options[variant_hash(x, y, 7) % n]`.
5. **Hash:** `h = (x·73856093) ^ (y·19349663) ^ (salt·83492791)`, `(h ^ (h >> 13)) & 0x7FFFFFFF` – bitre azonos a referencia
   `tile_hash`-ével (a korábbi saját hash és a szemantikánkénti salt megszűnt, mert más képet adott volna).
6. A `bridge` és a `house_door` 9-slice objektum is lehet (a village lapon az); a `WorldBuilder` minden hivatkozott cellát (a
   variánsokat is) létrehoz az atlaszban.

**Egyezés-ellenőrzés:** a `tools/ci/gen_tileset_fixtures.py` a referencia `render_map`-jét futtatja (a Pillow-képet egy rögzítő
helyettesíti), és helyszínenként kiírja a `game/tests/fixtures/tileset_expected_<location>.json`-t (minden cella atlasz-koordinátája
és a jelölők alatti talaj). A `test_tileset_reference.gd` ezt cellánként összeveti a `TilesetDef`-fel és a `WorldBuilder` által
feltöltött rétegekkel mind a 4 helyszínen. Térkép-, legend- vagy tileset-JSON-változás után a fixtúrát újra kell generálni
(`python3 tools/ci/gen_tileset_fixtures.py`, `--check`: csak összevet). A generátorhoz numpy is kell (az `envlib` miatt), ezért
nem része a `run_all_checks.sh`-nak; a GDScript-teszt viszont elbukik, ha a fixtúra és a kód eltér.

**Prop-rendszer (TASK-M1-P7, B+ méretrend, GDD D-017, szerződés: `docs/specs/M1_SCALE_BPLUS.md`)**

| Osztály / fájl | Feladat |
|---|---|
| `PropDef` (`scripts/world/prop_def.gd`) | Tiszta adat. A `game/assets/props/<id>/<id>.json` olvasása (szerződés 2.): `variants` (a hiányzó PNG kimarad, `errors`), `size`, `pivot`, `footprint`, `collision.rect` (a pivothoz képest; ha nincs, a teljes lenyomat: `effective_collision()`), `frames`, `fps`, `biomes` (`allows_biome`), opcionális `anchor` (`cell_bottom_center` – alapértelmezés –, `cell_bottom_left`, `cell_bottom_right`; `pivot_on(block)`: a pivot világkoordinátája a lenyomat-blokkon; a `crypt_gate` az alapértelmezéssel a cella alsó közepén áll, a saját pivotja a bal pillér talpa), `"collision": null` → nincs ütközés (`no_collision`, pl. a járható portál), `door_variants` (`{"<ajtóoszlop>": png}` → `variant_for_door(col, cell)`; ismeretlen oszlop → `variants[0]`), `shadow.ellipse` (`[dx, dy, rx, ry]` a pivothoz képest). A többi mezőt (`height_px`, `note`, `walkable`, `door_rect`, `main_building`, `wall_h`) a kód nem használja. Variáns: `variant_for_cell(cell)` = `TilesetDef.variant_hash(x, y, 11) % n` (a referencia `tile_hash`-e). `texture(variant)`: a variáns képe (`frames` kocka vízszintesen; méreteltérésnél figyelmeztet). |
| `PropLibrary` (`scripts/world/prop_library.gd`) | `create(root)`: id szerinti keresés gyorsítótárral (`find(id)` → `PropDef` vagy `null`). Ha az új JSON hiányzik, a **régi formátum** a tartalék: `respawn_shrine_anim.png` (N × 64×64, 6 fps), majd `respawn_shrine.png`, illetve a 64×32-es `victory_portal.png` (cellánként egy 32×32-es sprite, `is_legacy`). `placeholder(id, footprint, door_col)`: kódból rajzolt prop. `from_defs({...})`: tesztekhez, fájlelérés nélkül. |
| `PropPlacer` (`scripts/world/prop_placer.gd`) | **Tiszta szabály, Node nélkül:** `PropPlacer.place(map, biome, library, locations.json → props)`. Kimenet: `placements` (lent), `tile_free_cells` (azok a nem járható cellák, ahol a tile-ütközés helyett a prop ütközése él), `cell_owner` (cella → elhelyezés; `owner_of`), `warnings`. A blokkméretek a térképből jönnek (régi és B+ térképen is működik). |
| `WorldProps` (`scripts/world/world_props.gd`) | `make_prop(placement)`: `Node2D` a pivoton (név: `<id>_<x>_<y>`, meta: `prop_id`, `kind`, `placeholder`), benne `Sprite` (`Sprite2D`, vagy `looping_sprite.gd`, ha `frames > 1` és `fps > 0`; `centered = false`, `offset = -pivot`, `hframes = frames`) és `Collision` (`StaticBody2D` a `world` rétegen, maszk 0, a `collision_rect` szerinti `RectangleShape2D`). Ha a textúra nem tölthető be → placeholder. `make_portal`: a `victory_portal.gd`. `make_shadow(placement)`: `GroundShadow` (motor rajzolta, félátlátszó pixel-ellipszis) a `shadow.ellipse` szerint; a `Location` a `FloorProps` alá teszi. |
| `placeholder_prop_painter.gd` | `make_def(id, footprint, door_col)`: palettás, bináris alfás, körvonalas B-méretű alakzatok: fa 64×96 (3 variáns, lomb ~60 px + törzs), fenyő 48×96, öreg fa 96×128 (C), ház a teljes blokkra (`w·32 × h·32` + 32 px kéményhely, 2 tile-os fal, tető, ajtó a `door_col` oszlopban), Örökmécses ≥96×112 (4 kocka, 6 fps), portál `w·32 × 64` (2 kocka), lámpa 16×64, hordó/ládarakás 32×48, láda/szikla/csont/törmelék 32×32, termésláda 48×32, kriptapillér 32×80. Ütközés: törzs 16×8, kisebb prop talpa ~22×12. |
| `victory_portal.gd` | `setup_placement(placement)`: új formátumban egy sprite a teljes `W` blokkra (0. kocka inaktív, 1. aktív), régi formátumban `W`-cellánként egy 32×32-es sprite. `set_active`, `is_active`, `sprites()`. Nincs ütközése (a `W` járható). |

Elhelyezés (`Dictionary`): `id` (a használt asset-id vagy a placeholder id-je), `candidates` (a sorban keresett id-k),
`kind` (`tree`, `forest_tree`, `house`, `obstacle`, `shrine`, `portal`, `explicit`), `anchor` (a blokk alsó sorának középső
cellája), `block` (`Rect2i`, cellában), `cells` (a cellák, amelyeket a prop képvisel), `pivot_px` (`Vector2`, egész pixel),
`variant`, `door_col` (-1, ha nincs), `collision_rect` (`Rect2` a pivothoz képest, üres = nincs prop-ütközés), `placeholder`, `def`.

Szabályok (szerződés 4.):
1. **Magányos `T`** (legfeljebb 1 oldalszomszédja `T`): egy fa a cella alsó közepén. A faj a `variant_hash(x, y, 13)`-ból:
   a faluban 5-ből 1 fenyő, a többi tölgy, máshol 50–50 (`tree_ids`: az első a választott, a második a tartalék).
   **Ütközés: csak a törzs** (`StaticBody2D`); a cella tile-ütközése megszűnik. A térképen a cella **továbbra is járhatatlan**
   (`MapData.is_walkable` nem változik: a BFS, a spawnok, a QA-bot és a jövőbeli szerver ezt használja), fizikailag viszont a
   lombkorona alá, a törzs mögé be lehet lépni – ez adja a „mögötte elmegy” hatást. Döntés a szerződés 1. pontja szerint: a
   kivétel csak a sűrű `T` tömb és a `H` blokk.
2. **Sűrű `T`** (2+ `T` oldalszomszéd, erdőfal): fa a páratlan sorokban, minden második oszlopban, sorpáronként eltolva
   (≈ 2×2 cellánként egy), majd hézagkitöltés alulról fölfelé: minden sűrű cellától legfeljebb 1 cellára (Chebyshev) legyen
   fa. Eltolás: x ∈ [-8, 8], y ∈ [-8, 0] px (`variant_hash` 17/19-es sóval; csak felfelé, hogy a törzs a tömbön belül
   maradjon). Id-sorrend: `forest_wall`, majd a biom fája. Nincs prop-ütközés: **a tömb minden cellája tile-ütközős marad**, és a padlója a sötét `tree` tile.
3. **`H`/`D` blokk** (4-szomszédos összefüggő): egy ház a befoglaló téglalapon (nem téglalap blokknál figyelmeztetés), pivot a
   blokk alsó szélének közepén. Id-sorrend: `house_<w>x<h>_d<ajtóoszlop>`, `house_<w>x<h>` (az Art Director ezt szállítja, a képet a `door_variants[ajtóoszlop]` választja), végül placeholder ház. Az ajtóoszlop
   a `D` cella oszlopa a blokkon belül (az alsó sor `D`-je az elsődleges). **Ütközés: a teljes blokk tile-lal.**
4. **`o`:** a biom listájából (`OBSTACLE_IDS`: falu `barrel crate crate_stack produce_crate lamp_post`, erdő `rock crate barrel`,
   kripta és szentély `crypt_pillar crypt_bones crypt_rubble`) `variant_hash(x, y, 23)`-mal. Ha van asset: azok közül választ,
   amelyek `biomes` listája tartalmazza a biomot (üres lista esetén a fenti alapértelmezés számít); ha egy sincs, placeholder.
   Ütközés az asset szerint, a tile-ütközés megszűnik.
5. **`S` blokk:** `respawn_shrine` a blokk alsó közepén (3×2 blokknál a középső cella alja). Ütközés: `collision.rect`, ha
   nincs, a teljes blokk; a tile-ütközés megszűnik. **`W` blokk:** `victory_portal`, ütközés nélkül.
6. **`locations.json → props`** (`[{"id", "cell": [x, y]}]`): a megadott prop a cellán áll az alapértelmezett helyett (pivot: a
   cella alsó közepe, vagy az asset `anchor`-ja). Járható vagy pályán kívüli cellánál figyelmeztetés, és kimarad. Erdőfalban
   vagy házban a tile-ütközés marad, máshol a prop ütközése él.
7. **Minden prop-ütközést a prop saját (nem járható) celláira vágunk** (`collision_rect ∩ blokk`; ha az eredmény üres, a teljes
   blokk). Így a térkép marad a járhatóság egyetlen forrása: egy prop sosem zár el járható cellát (a szerződés példájában a fa
   `[-8, -6, 16, 8]`-as téglalapja 2 px-t lógna a lenti cellába, ezt levágjuk). A széles explicit propnál (pl. `crypt_gate`)
   a szomszédos cellák ütközése a saját jelükből jön (pl. `#`).

**Rajzolási sorrend:** az `Entities` és az `Entities/Props` is `y_sort_enabled`; a Godot az egymásba ágyazott y-sort csomópontok
gyerekeit együtt rendezi, ezért a propok a karakterekkel közösen, a pivot (talppont) y-ja szerint rendeződnek: a pivot felett
(kisebb y) álló karakter a lomb vagy a tető **mögött**, alatta **előtte** rajzolódik. A propok `z_index`-e 0, mint a karaktereké.

**Talaj:** a prop-cellákon a World réteg nem rajzol (a Ground réteg talaja látszik), a sűrű `T` cellán a `tree` tile marad. A
fixtúra-generátor ehhez a referenciát a `H D o` jeleket „ground”-ra cserélt legenddel, a magányos `T`-ket pedig egy talajként
rajzolt helyettesítő jellel (`LONE_TREE`, `mark_lone_trees`) futtatja; a `terrain` sor a valódi jeleket tartalmazza. Így a
magányos fa, a ház és az `o` celláján a referencia talaj-variánsa, a sűrű `T`-n a fa-tile a várt érték; minden más cella változatlan. Új térképek után: `python3 tools/ci/gen_tileset_fixtures.py` (ellenőrzés: `--check`).

**Keresett asset-id-k:** `tree_oak`, `tree_pine`, `forest_wall`, `tree_old` (explicit), `house_<w>x<h>_d<col>`, `house_<w>x<h>`,
`barrel`, `crate`, `crate_stack`, `rock`, `produce_crate`, `lamp_post`, `crypt_pillar`, `crypt_bones`, `crypt_rubble`,
`respawn_shrine`, `victory_portal`, valamint bármely `locations.json → props` id (pl. `crypt_gate`).

**Játékfolyam (GameFlow):**
- Indulás: a `respawn_point: true` helyszínen (Lámpásvölgy), a `P`-n. A kamera határa a pálya pixelmérete (`Player.set_camera_limits`).
- Helyszínváltás **csak szándékos mozgásra** (BUG-0002): a kijárat-zóna `body_entered` jele csak akkor vált, ha a játékos
  `is_moving_by_intent()`; ha a hátralökés tolta be, a `GameFlow._physics_process` minden tickben újravizsgálja
  (`Location.exit_connection_under(player)`, az `Area2D` átfedési listájából), és **csak a kijárat felé** tett saját lépésnél
  vagy kitérésnél vált (BUG-0006): `Player.deliberate_direction()` (kitérés alatt a kitérés, járáskor a mozgási szándék
  iránya) egyezzen a `Location.exit_direction(connection)`-nel. A kijárat „kifelé” iránya a zóna pályaszéli oldala
  (`MapData.exit_direction(glyph)`: utolsó sor → le, 0. sor → fel, 0. oszlop → balra, utolsó oszlop → jobbra, a legtöbb
  cellát tartalmazó oldal nyer; a `Location` kijárat-zónánként eltárolja). Nem pályaszéli vagy kétértelmű zónánál `NONE`, és
  bármely szándékos lépés vált. A zónában a kijárattal ellentétes vagy oldalirányú lépés nem vált. Így a hátralökés sosem
  visz át helyszínt, a bemenet nélkül álló játékos a helyén marad, és nem kell a spawn-pontokat a zónáktól messzebb tenni.
  A kívülről besétáló játékosnál (`body_entered`) elég a szándékos mozgás. (A portálra nem vonatkozik: az csak a boss
  halála után aktív.)
- A kijárat-zónába lépve (deferred hívással, a fizikai callbackon kívül) betölti a célt, és a cél `arrive_via`
  zónája melletti első járható, nem trigger tile-ra teszi a játékost (a zóna közepétől indulva, a pálya közepe felé eső oldalt
  előnyben részesítve), befelé nézve. Így nem pattan vissza (LOC-005). Egyszerre csak egy váltás fut. A lények újratöltéskor újraéledenek.
- Halál (`Player.died`, ha létezik): a boss-sáv azonnal eltűnik, `RESPAWN_DELAY` = 1,5 s **szimulációs idő** (a fizikai `delta`-k
  összege, 60 Hz-en pontosan 90 tick; a halál tickje nem számít, BUG-0005) múlva betölti a Lámpásvölgyet, a játékost a `P`-re
  teszi, majd meghívja a `player.respawn(pos)`-t (ha létezik). Nincs veszteség (D-014). A várakozás alatti ismételt `died` nem
  duplázódik. Ugyanígy tickalapú a „Győzelem!” felirat 6 s-a. A `GameFlow` nem használ `SceneTree.create_timer`-t.
- Vezérlési mód (BUG-0003): a `GameFlow` csak azt oldja fel, amit maga zárt le. A párbeszéd megnyitásakor elmenti a
  `player.input_enabled` értékét, és a végén (a halál miatti bezáráskor is) ezt állítja vissza; az újraéledés nem nyúl hozzá.
  A külső vezérlés (`input_enabled = false`, `external_*`) így halál és párbeszéd után is megmarad.
- Helyszínváltáskor és halálkor a `GameFlow` `hud.bind_boss(null)`-t hív (BUG-0001).
- „Győzelem!” felirat: külön `CanvasLayer` (layer 15), a 640×360-as vászon felső harmadában, egész pixeleken
  (`VICTORY_LABEL_RECT` = (0, 40, 640, 32)), így nem takarja a képernyő közepén álló játékost és az Örökmécsest.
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
belépési pontok), `test_tileset_def.gd` (9-slice, kiterjesztett kulcsok, belső sarok, egyedüli tile, `connects_with`, visszaesés, `nine_slice_variants`, a referencia hash-e, jelölő-talaj szabály, placeholder), `test_tileset_reference.gd` (cellánkénti egyezés a referenciával a 4 helyszínen), `test_world_props.gd` (prop-JSON olvasása, animált prop, régi formátumú Örökmécses és portál tartalékként, a portál 2 állapota, ütköző a `world` rétegen), `test_props_placer.gd` (a `PropPlacer` mind a 4 valódi térképen: minden `T/H/D/o/S/W` cella lefedve, magányos fa vs. erdőfal, házblokk és ajtóoszlop, id-tartalékok, `S`/`W` blokk, explicit propok és `anchor`, determinizmus, eltolás, biom-szűrés, ütközés a saját cellákon belül, placeholder minden id-re), `test_props_scene.gd` (közös y-sort szülő, origó = pivot, a karakter a pivot felett mögötte / alatta előtte, a játékos nem megy át a törzsön, placeholder hiányzó assetnél), `test_world_builder.gd` (ütközés pontosan
a nem járható cellákon, propokkal: a prop-cellákon nincs tile és tile-ütközés, a ház és az erdőfal megtartja, valódi tileset PNG + JSON használata, szemantikánkénti tartalék), `test_game_flow.gd` (a helyszínlánc
oda-vissza, valódi trigger és tile-ütközés fizikai frame-ekkel, halál → újraéledés a `P`-n, aréna, a portál csak a boss halála
után aktív, párbeszéd, kapcsolók, `main.tscn` boot), `test_world_misc.gd` (`DevArgs`, `DialogueState`, NPC-jelenet, lény-placeholder).

## 10. Változásnapló

| Dátum | Változás | Szerző |
|---|---|---|
| 2026-11-29 | Az első verzió: projektváz, pixel-perfect beállítások, tesztkeretrendszer, CI | Koordinátor (M0) |
| 2026-11-29 | TASK-M1-P1: Input Map (7. pont), fizikai réteg konvenció (8. pont), mozgásrendszer (`Direction4`, `FourDirInput`, `MovementModel`, `Player`), `CharacterSpriteLoader` placeholderrel, pixel-perfect kamera, `Main.load_world`, fejlesztői tesztszoba, `data/player.json`. A tesztrunner az első frame-ben indul és `await`-eli a teszteket (jelenettesztek valódi fizikai frame-ekkel). Autoload nem lett felvéve. | Lead Programmer |
| 2026-11-29 | TASK-M1-P3 (LP-W): „Világ és játékfolyam” (9.6): `MapData`, `TilesetDef` + placeholder atlasz, `WorldBuilder` (TileMapLayer, futásidejű TileSet, ütközés alternatív tile-lal), `WorldData`, `Location`, NPC és párbeszéd, propok, `GameFlow` (helyszínváltás, halál → újraéledés, boss-aréna, győzelmi portál), `DevArgs` kapcsolók és `--qa-screenshot`. A `main.tscn` a `GameFlow`-t indítja, a tesztszobák a `--dev-scene` kapcsolóval érhetők el (a `test_player.gd` boot-tesztje a `test_game_flow.gd`-be került). Új mappák: `scenes/world/`, `scripts/world/`. Autoload nem lett felvéve. | Lead Programmer (LP-W) |
| 2026-11-29 | TASK-M1-P2 (LP-C): harc (9.5) – `Health`, `AttackTimeline`, `DodgeModel`, `Hitbox`/`Hurtbox`, `Projectile`, `PlayerCombatModel`, `EnemyBrain`, `BossBrain`; Player támadás/kitérés/sérülés/halál/`respawn`; `enemy.tscn`, `boss_spore_mother.tscn`, `hud.tscn`, `combat_test.tscn`; `player.json` harcértékek. A `CharacterSpriteLoader` elfogad `down`-t tartalmazó irány-részhalmazt (9.3). Autoload nem lett felvéve. | Lead Programmer |
| 2026-11-29 | TASK-M1-P4 (LP-W): a 9.6 „Kirakási szabály”: `TilesetDef` kiterjesztett 9-slice kulcsok (belső sarkokkal), `connects_with`, `nine_slice_variants`, a referencia hash-e, visszaesés kiterjesztett kulcs → alapkulcs → `c`; a jelölők alatti talaj a referencia szabályával (`MapData.terrain_glyph_at`); animált Örökmécses (`looping_sprite.gd`). Fixtúra-generátor a referenciából (`tools/ci/gen_tileset_fixtures.py`) és cellánkénti egyezés-teszt. Autoload nem lett felvéve. | Lead Programmer (LP-W) |
| 2026-11-29 | TASK-M1-P5: QA-hibajavítások. BUG-0001: a HUD a felszabadított bosst `is_instance_valid` mellett engedi el, a boss `tree_exiting` jelére elrejti a sávot, a `GameFlow` helyszínváltáskor/halálkor `bind_boss(null)`-t hív. BUG-0002: helyszínváltás csak szándékos mozgásra (`Player.is_moving_by_intent()`, `Location.exit_connection_under()`, tickenkénti újravizsgálat). BUG-0003: a párbeszéd előtti `input_enabled` visszaállítása, az újraéledés nem kapcsolja vissza a helyi bemenetet. BUG-0005: az újraéledés és a győzelmi felirat időzítése a fizikai tickekből (90 tick). A „Győzelem!” felirat a képernyő felső harmadába került. Regressziós tesztek: `test_bugfix_*.gd`. Autoload nem lett felvéve. | Lead Programmer |
| 2026-11-29 | TASK-M1-P6: BUG-0006 – a zónába lökött játékos csak a kijárat felé tett szándékos lépésre vagy kitérésre vált helyszínt (9.6): `MapData.exit_direction()` (a zóna pályaszéli oldala), `Location.exit_direction()`, `Player.deliberate_direction()`, `GameFlow._player_moves_towards_exit()`. Adatséma nem változott. Regressziós teszt: `test_bugfix_0006_exit_zone_direction.gd`. Autoload nem lett felvéve. | Lead Programmer |
| 2026-11-29 | TASK-M1-P7 (LP-S, B+ méretrend, GDD D-017): többtile-os, y-sortolt prop-rendszer (9.6 „Prop-rendszer”): `PropDef` (prop-JSON, `anchor`), `PropLibrary` (régi formátum tartalékként, placeholderek), `PropPlacer` (tiszta elhelyezési szabály: magányos fa, erdőfal, ház `house_<w>x<h>[_d<col>]`, `o`, `S`, `W`, explicit `props`), `placeholder_prop_painter.gd`, `WorldProps.make_prop`; `Location`: `Entities/Props` y-sort csomópont; `WorldBuilder.populate(..., prop_collision_cells)`; `TilesetDef.PROP_SEMANTICS` (a `T H D o` cellán talaj). A fixtúra-generátor a prop-jeleket talajként várja. Adatséma-bővítés: `locations.json → props` (opcionális). Autoload nem lett felvéve. | Lead Programmer (LP-S) |
| 2026-11-29 | TASK-M1-P8: gyógyulás (GDD D-021, 9.5 „Gyógyulás”): `RegenModel` (harcon kívüli regeneráció akkumulátorral, Örökmécses-gyógyítás `shrine_radius` px-en belül), `PlayerCombatModel.regen` + `healed` jel + `try_shrine_heal`, `Player.try_shrine_heal`/`healed`, `Location.shrine_positions()`, `GameFlow` tickenkénti mécses-ellenőrzés, `Hud.show_heal_number` (zöld „+N”), `CombatFx.show_heal_number`; `player.json` → `heal` szakasz (adatséma-bővítés). Autoload nem lett felvéve. | Lead Programmer |
| 2026-11-29 | TASK-M1-P8 (2. kör, koordinátori kérés): „harcban” állapot bővítése (9.5 „Gyógyulás”): élő, a játékost üldöző/támadó lény (`RegenModel.ENGAGING_STATES`) vagy aktív, élő boss mellett nincs regeneráció (`Player.is_engaged_by_creatures()` → `PlayerCombatModel.engaged` → `RegenModel.step(..., engaged)`); `shrine_radius` 56 → 97 (az `S` blokk körüli összes járható cella és a `P` lefedve). | Lead Programmer |
