# M1 – B+ méretrend átállás: interfész-szerződés

> **Tulajdonos:** koordinátor. **Döntés:** GDD D-017 (CD, 2026-11-29). **Mérce:** `art/review/scale_study.png` (B és C sor),
> `art/review/scale_study_notes.md`. Kötelező az ART-S (Art Director), az LP-S (Lead Programmer) és a WD-S (World Designer) számára.

## 0. Cél és elvek

- A karakter marad: 64×64-es vászon, kb. 49 px magas (D-007). A tile marad: 32×32 (D-006).
- A környezet a karakterhez képest túlméretezett (B). A kiemelt elemek C-méretet kapnak (a „+”).
- A nagy elemek **több tile-t foglaló propok** (külön sprite). A talppontjuk a talajon van, és **a karakterekkel közösen
  y-sortolódnak**: a karakter elmehet a lombkorona vagy a tető mögött, és elé is léphet.
- Ütközés csak a valódi alapterületen van: a fánál a törzs körül, a háznál a fal alapjánál.
  A lombkorona és a tető alatti cellák a térképen nem járhatók (lásd 3.), így a játékos nem kerül „bele” a tárgyba.

## 1. Fájltulajdon

| Fájl / mappa | Tulajdonos |
|---|---|
| `game/assets/props/**`, `game/assets/tiles/**` (új kulcsok), `art/**`, `tools/art/**` | ART-S |
| `game/scripts/world/**`, `game/scenes/world/**`, `game/scripts/core/game_flow.gd`, tesztek a `game/tests/unit/test_world_*`, `test_props_*` alatt, `tools/ci/gen_tileset_fixtures.py` és a fixtúrák | LP-S |
| `game/data/world/**` (térképek, `locations.json`, `legend.json`, `npcs.json`), `docs/WORLD.md`, `docs/world/**` | WD-S |
| `docs/ART_BIBLE.md` 7. pont | ART-S |
| `docs/ARCHITECTURE.md` 9.6 | LP-S |

## 2. Prop-asset formátum (ART-S → LP-S)

`game/assets/props/<id>/<id>.json` + PNG(-ek):

```json
{
  "id": "tree_oak",
  "variants": ["tree_oak_a.png", "tree_oak_b.png", "tree_oak_c.png"],
  "size": [64, 96],
  "pivot": [32, 92],
  "footprint": [1, 1],
  "collision": {"rect": [-8, -6, 16, 8]},
  "frames": 1,
  "fps": 0,
  "biomes": ["village", "forest"]
}
```

- `size`: a kocka mérete px-ben. Minden variánsnak azonos a mérete. Animált prop: a kockák vízszintesen egymás mellett vannak, `frames` darab.
- `pivot`: a talppont a kockán belül. Ez az y-sort pontja, és a Node origója erre esik.
- `footprint`: hány tile-t foglal a térképen (szélesség × magasság). A pivot a lenyomat alsó sorának vízszintes közepére esik:
  1×1 lenyomatnál a cella alsó középpontja, 3×2 lenyomatnál az alsó sor középső cellájának alja.
- `collision.rect`: az ütközőtéglalap a pivothoz képest, px-ben (`[x, y, w, h]`). Ha hiányzik, a teljes lenyomat ütközik.
- **Nevek.** Ezeket az `<id>`-ket az LP-S keresi, a hiányzót placeholderrel pótolja:

| `<id>` | Mire | B-méret (magasság) | Megjegyzés |
|---|---|---|---|
| `tree_oak`, `tree_pine` | `T` jel (falu, erdő) | 78–95 px | 3+ variáns; lenyomat 1×1, ütközés a törzsnél |
| `tree_old` | kiemelt öreg fa (C) | 110–127 px | a WD jelöli (`locations.json → props`, lásd 3.) |
| `forest_wall` | erdőszél sűrű `T` tömbje | – | lásd 4.2: ezt nem egyenként rakjuk ki |
| `house_<w>x<h>` | `H`/`D` blokk (falu) | fal ~64 px + tető | **egy sprite a teljes blokkra**, pontosan `w*32 × h*32` (+ legfeljebb 32 px kémény felül); az ajtó a blokk alsó sorában, a `D` cella oszlopában (a generátor paraméterként kapja) |
| `lamp_post` | lámpa | 56–60 px | 1×1 |
| `barrel`, `crate`, `crate_stack`, `rock`, `produce_crate` | `o` jel (falu, erdő) | 30–40 px | 1×1; biomonként a `biomes` mező szűr |
| `crypt_pillar`, `crypt_bones`, `crypt_rubble` | `o` jel (kripta, szentély) | pillér ~64–72 px | 1×1 |
| `respawn_shrine` | `S` blokk | ~95 px (C: ~127) | **lenyomat 3×2**, animált (4 kocka); a régi 64×64-es fájl helyére |
| `victory_portal` | `W` blokk | ~64 px | 2 állapot: `frames: 2` (0 = inaktív, 1 = aktív), lenyomat a `W` blokk szerint |

- Paletta: `studio_base.hex` (+ a meglévő kiegészítők). Bináris alfa, sel-out körvonal, a fény balról-felülről esik.
  A `game/assets/props` rácsa 16 px (`asset_rules.json`), ezért minden prop-méret 16 többszöröse legyen.

## 3. Térkép-szabályok (WD-S → LP-S)

- A jelek nem változnak (`legend.json`). A WD-S a **lenyomatokat** igazítja a B+ méretekhez:
  - `H` blokk = a ház **teljes látható területe** (tető + fal), a `D` az alsó sorban.
    A B-méretű ház kb. 6–8 tile széles és 4–5 tile magas. A falu főépülete C-méretű (kb. 8–10 × 6 tile).
  - `S` (Örökmécses) = **3×2** blokk.
  - A magányos `T` (fa) cellák egymástól legalább 1 cella távolságra legyenek, mert a 64 px széles lombkorona átlóg a szomszéd cellákra.
    A falu fái ritkábbak.
  - A `T` tömbök (erdőszél) maradhatnak sűrűk, ezek erdőfalként rajzolódnak (4.2).
  - A lombkorona vagy tető miatt eltakart, járhatatlan sávokra nincs külön jel: a `H` blokk teljes egészében járhatatlan,
    a `T` cella is az.
- `locations.json` új, opcionális mezője: `"props": [{"id": "tree_old", "cell": [x, y]}, ...]` – a kiemelt (C-méretű) elemek
  explicit elhelyezése egy járhatatlan cellán (a cella jele ilyenkor `T` vagy `o`; az LP-S a megadott propot rakja oda
  az alapértelmezett helyett).
- A WD-S a változtatás után futtassa: `python3 tools/data/validate_data.py`. A térkép–adat konzisztenciát
  (BFS-elérhetőség, egyetlen `P`, a spawnok) az LP-S `test_world_map_data.gd` tesztje ellenőrzi. Ennek zöldnek kell maradnia.

## 4. Kirakási szabályok (LP-S)

1. **Prop-réteg:** a `Location` egy `Props` (y-sort) csomópontot kap, ugyanabban az y-sortolt szülőben, mint a karakterek.
   Minden propnak a pivotja a Node origója, az ütközése `StaticBody2D` a `world` rétegen a `collision.rect` szerint.
   A tile-ütközés a prop alatt megszűnik, csak a prop ütközése marad.
   **Kivétel:** a `H` blokk és a sűrű `T` tömb cellái járhatatlanok maradnak tile-ütközéssel, mert a lombkorona vagy a tető mögé nem lehet bemenni.
2. **Fák:** a magányos `T` (amelynek legfeljebb 1 oldalszomszédja `T`) → egy `tree_oak` vagy `tree_pine` prop a cella pivotján.
   A variáns determinisztikus, a meglévő `tile_hash` alapján. A biom dönt: a falu főleg tölgy, az erdő vegyes.
   A **sűrű `T` tömb** (erdőszél) → kb. 2×2 cellánként egy fa, determinisztikus eltolással (±8 px), soronként eltolva.
   Így a lombkoronák zárt erdőfalat adnak. A tömb minden cellája ütközik.
3. **Ház:** minden `H`/`D` téglalap-blokk → `house_<w>x<h>` prop a blokk alsó sorának közepén.
   Ütközés: a teljes blokk tile-ütközéssel (1.). Ha a pontos méretű ház-sprite hiányzik → placeholder ház (kódból rajzolt fal + tető a blokkra).
4. **Kisebb propok (`o`):** biom szerint a megfelelő `<id>` variánsai közül hash-sel választ; a kripta és a szentély `o`-ja pillér vagy dekor.
5. **Örökmécses és portál:** az új lenyomat szerint (3×2, illetve a `W` blokk).
6. **Talaj:** a prop alatti cellákon a biom talaja jelenik meg, ugyanúgy, mint most. A tile-réteg a `T`/`H` cellán már **nem** rajzol fát vagy házat.
7. Ha a prop-asset hiányzik: látható placeholder (kódból rajzolt, a B-méretnek megfelelő méretű téglalap vagy ellipszis), és ne omoljon össze.
8. A tileset-fixtúrák (`tools/ci/gen_tileset_fixtures.py`) frissítése a WD-S új térképei után; a `T`/`H` cellák várt értéke a talaj.

## 5. Elfogadás

- A Lámpásvölgy és a Suttogó Rengeteg a játékban (xvfb-képernyőkép) a `scale_study_B_*` képekhez hasonló arányokat mutat.
- A karakter elmegy a fák lombja és a házak teteje mögött (y-sort), és nem megy át a törzsön vagy a falon.
- `tools/ci/run_all_checks.sh` és `tools/qa/run_e2e.sh` zöld: a bot végigjátszása nem akad el az új lenyomatokon.
