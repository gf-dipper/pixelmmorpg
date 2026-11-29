# M1 – Interfész-szerződés (3. fázis)

> **Tulajdonos:** koordinátor. Kötelező minden M1 3. fázisú agentnek. Eltérés csak a koordinátorral egyeztetve.
> **Dátum:** 2026-11-29

A 3. fázisban négy agent dolgozik párhuzamosan:

| Agent | Kód | Felelősség |
|---|---|---|
| Art Director | ART-C | Karakterek és harc-grafika |
| Art Director | ART-E | Környezet: tilesetek, propok, NPC-k |
| Lead Programmer | LP-C | Harc, AI, boss, HUD |
| Lead Programmer | LP-W | Világ: pályaépítés, átjárók, spawn, NPC, játékfolyam |

Ez a dokumentum rögzíti a köztük lévő határokat.

## 1. Fájltulajdon (ütközés elkerülése)

| Fájl / mappa | Tulajdonos |
|---|---|
| `game/assets/characters/**`, `game/assets/effects/**` | ART-C |
| `game/assets/tiles/**`, `game/assets/props/**`, `game/assets/characters/npc_*/**` | ART-E |
| `tools/art/asset_rules.json` | ART-C (ART-E új szabályt a válaszában kér) |
| `docs/ART_BIBLE.md` | ART-C: 6. pont. ART-E: 7. pont és egy új „7.x” alfejezet. A 9. pont nyilvántartásába mindkettő csak új sort ír. |
| `game/scripts/entities/player.gd`, `game/scenes/entities/player.tscn` | LP-C |
| `game/scripts/combat/**`, `game/scripts/ai/**`, `game/scenes/entities/enemy*.tscn`, `game/scenes/entities/boss_*.tscn`, `game/scripts/ui/hud*.gd`, `game/scenes/ui/**` | LP-C |
| `game/scripts/world/**`, `game/scenes/world/**`, `game/scripts/core/main.gd`, `game/scripts/core/game_flow.gd`, `game/scenes/entities/npc.tscn` | LP-W |
| `game/data/player.json`, `game/data/combat.json` | LP-C |
| `game/data/world/**` | World Designer (LP-W csak olvassa; ha mezőt kell hozzáadnia, jelezze) |
| `game/project.godot` | LP-W. LP-C a szükséges input- vagy rétegváltozást a válaszában kéri, a koordinátor integrálja. |
| `docs/ARCHITECTURE.md` | Mindkét LP csak a saját új alfejezetét írja (LP-C: „Harc”, LP-W: „Világ és játékfolyam”). |

## 2. Karakter- és lény-sprite konvenció (ART-C → LP-C)

Változatlan az M1.B1 formátumhoz képest: `game/assets/characters/<id>/<id>.json` + sheetek.
A sorok sorrendje: down, left, right, up. Az oszlopok a kockák. A pivot a talppont.

| `<id>` | Vászon | Pivot | Animációk (név: kockák) |
|---|---|---|---|
| `player` | 64×64 | (32,60) | `idle`:4, `walk`:6 (megvan), **új:** `attack`:4, `dodge`:4, `hurt`:2, `death`:5 (a `death` loop nélkül) |
| `sporeling` | 64×64 | (32,60) | `idle`:4, `walk`:4, `windup`:2, `attack`:3, `hurt`:2, `death`:4 |
| `crypt_sporeling` | 64×64 | (32,60) | mint a `sporeling`, plusz `charge`:2, `stunned`:2 |
| `spore_mother` (boss) | 128×128 | (64,120) | `idle`:4, `slam_windup`:3, `slam`:3, `volley_windup`:3, `volley`:2, `hurt`:2, `death`:6. **Csak a `down` sor kötelező**, a többi irány opcionális. Ha egy irány hiányzik, a betöltő a `down` sort használja: a JSON-ban `"directions": ["down"]`. |

- A 128×128-as boss-vászon a D-007 alóli kivétel. **CD-jóváhagyásra vár, ideiglenesen használjuk.**
- A kardív **nem** a karakter vásznán van, hanem külön effektként (az ART-C javaslata, a 64×64-es vászon változatlan):
  `game/assets/effects/slash/slash.json` – 64×64-es kockák, 4 sor (down, left, right, up) × 4 kocka, `pivot` (32,32).
  A pivot a hitbox középpontjára kerül.
- Lövedék (boss): `game/assets/effects/spore_orb/spore_orb.json` – 16×16-os kockák, 1 sor × 4 kocka (loop), `directions: ["down"]`.
- A talajárnyékot a motor rajzolja (LP-C, félig átlátszó ellipszis, nem asset).
- Ha egy asset még hiányzik, a `CharacterSpriteLoader` placeholderje jelenik meg. Az LP-C hiányzó animációnál a meglévőre essen vissza (például `hurt` helyett `idle`).

## 3. Tileset-konvenció (ART-E → LP-W)

Biomonként egy lap és egy leíró. A biomok: `village`, `forest`, `crypt`, `crypt_sanctum`.

`game/assets/tiles/<biome>/<biome>_tiles.png` – 32×32-es rács.
`game/assets/tiles/<biome>/<biome>_tiles.json`:

```json
{
  "tile_size": 32,
  "image": "<biome>_tiles.png",
  "tiles": {
    "ground":       [[0,0],[1,0],[2,0]],
    "ground_decor": [[3,0],[4,0]],
    "path":         {"tl":[0,1],"t":[1,1],"tr":[2,1],"l":[0,2],"c":[1,2],"r":[2,2],"bl":[0,3],"b":[1,3],"br":[2,3]},
    "wall":         {"...9-slice...": []},
    "water":        {"...9-slice...": []},
    "tree":         [[5,0],[6,0]],
    "house":        {"...9-slice...": []},
    "house_door":   [[7,1]],
    "bridge":       [[8,1]],
    "prop_obstacle":[[9,0],[10,0]]
  }
}
```

- **Lista** = egyenrangú variánsok. Az LP-W determinisztikusan választ közülük (a tile-koordináta hash-e alapján).
- **9-slice objektum** (`tl,t,tr,l,c,r,bl,b,br`) = szomszédfüggő darab. Az LP-W azt nézi, hogy a négy oldalszomszéd
  ugyanilyen jel-e. Hiányzó kulcs esetén a `c` darab kerül oda.
  - A `house` esetében a felső sor a tető, az alsó sor a fal az ajtóval (`D` = `house_door`).
- Csak azokat a szemantikus neveket kell megadni, amelyek az adott biom térképein előfordulnak (lásd `game/data/world/maps/`).
- A jelölő tile-ok (`P`, `E`, `L`, `B`, `N`, `<`, `>`, `W`) alatt a legend szerinti talaj van. Ezekhez nem kell tile.
- Propok (külön képek, nem tile-ok):
  - `game/assets/props/respawn_shrine/respawn_shrine.png`: 64×64, a 2×2-es `S` blokk.
  - `game/assets/props/victory_portal/victory_portal.png`: 32×32, 2 kocka egymás mellett (64×32): inaktív és aktív.
  - `game/assets/props/transition_marker/…` (opcionális): az átjárók jelzése.
- NPC-k: `game/assets/characters/npc_<id>/npc_<id>.json` (a 2. pont szerint, 64×64, csak `idle`:2 a `down` sorban, `directions: ["down"]`).
  Az `<id>` a `game/data/world/npcs.json` szerinti azonosító.
- Ha egy tileset hiányzik, az LP-W kódból generált, palettás egyszínű placeholder tile-okat használ (PNG asset nélkül).

## 4. Harc ↔ világ API (LP-C ↔ LP-W)

**Player** (LP-C bővíti):
- `signal died()`, `signal health_changed(current: int, maximum: int)`
- `func respawn(at_position: Vector2) -> void`: teljes HP, élő állapot, a pozíció beállítása. Nincs tárgy- vagy XP-veszteség (D-014).
- `func is_dead() -> bool`
- `var input_enabled: bool` (megvan)

**Lény-jelenetek** (LP-C készíti):
- `res://scenes/entities/enemy.tscn`: a `sporeling` és a `crypt_sporeling` közös jelenete.
  - `func configure(creature: Dictionary) -> void`: a `creatures.json` egy bejegyzése. A sprite-ot az `id` alapján tölti.
  - `signal died(creature_id: String)`
- `res://scenes/entities/boss_spore_mother.tscn`:
  - `func configure(creature: Dictionary) -> void`
  - `signal died(creature_id: String)`, `signal health_changed(current: int, maximum: int)`
  - `func activate() -> void`: felébred, amikor a játékos belép az arénába (a hívás az LP-W dolga).
- Minden lény a `PhysicsLayers.ENEMY` rétegen van. A célpontot a „player” csoportból keresi (`get_tree().get_first_node_in_group("player")`).
  A Player felveszi magát a „player” csoportba.

**Világ** (LP-W):
- `role` szerint választ jelenetet: `enemy`/`elite` → `enemy.tscn`, `boss` → `boss_<id>.tscn`. Ha a jelenet még nem létezik,
  egyszerű placeholdert spawnol, és nem omlik össze.
- A boss `died` jelére aktiválja a győzelmi portált (`W`). A portálba lépve a játékos visszakerül a Lámpásvölgybe.
- A Player `died` jelére: rövid várakozás (kb. 1,5 s), utána a Lámpásvölgy betöltése, és `respawn(P pozíció)`.
- **Helyszínváltás:** a kijárat-zónába (`>` vagy `<`) lépve betölti a célhelyszínt, és a cél `arrive_via` zónája melletti
  első járható tile-ra teszi a játékost.
  - A helyszín ellenségei újratöltéskor újraéledhetnek (egyszerű prototípus).
  - A boss legyőzött állapota a futás végéig megmarad (`GameFlow` állapot).

**HUD** (LP-C): a játékos HP-sávja a bal felső sarokban, a boss HP-sávja alul (csak boss-harcban), sebzésszámok.
A HUD egy `CanvasLayer`. A `GameFlow` példányosítja, és a Playerhez köti.

## 5. Harcértékek

Az alapértékek a `creatures.json`-ból (World Designer) és a `game/data/player.json`-ból (LP-C) jönnek.
A játékos javasolt alapértékei:

| Érték | Javaslat |
|---|---|
| HP | 100 |
| Normál támadás | 10 sebzés, 0,1 s felkészülés, 0,12 s aktív hitbox (28×20 px a nézési irányban, a talpponttól kb. 20 px-re), 0,35 s cooldown |
| Kitérés | 0,25 s, 160 px/s × kb. 0,25 s ≈ 40 px, i-frame a teljes időtartamra, 0,8 s cooldown |
| Sérülés | 0,4 s sérthetetlenség, 4 px hátralökés, fehér villanás |

Minden érték adatfájlból jön, a QA hangolja.
