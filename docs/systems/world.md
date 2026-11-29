# Rendszer: világ, helyszínek, NPC-k, játékfolyam

> **Tulajdonos:** Technical Writer (leírás). A tartalom gazdája a World Designer, a kódé a Lead Programmer. **Állapot:** M1, 2026-11-29.
> Kánon és helyszínleírások: `docs/WORLD.md`, `docs/world/<id>.md`. Technikai részletek: `docs/ARCHITECTURE.md` 9.6.

## Az M1 útvonala

**Lámpásvölgy** (város, 40×30 tile) `>` → **Suttogó Rengeteg** (erdő, 50×35) `>` → **Spórakripta** (dungeon, 40×30) `>` →
**Micéliumszentély** (boss-terem, 20×15). A boss legyőzése után a szentély győzelmi portálja (`W`) visszavisz Lámpásvölgybe.
A nevek javaslatok, CD-döntésre várnak (GDD Q-008).

## Hogyan épül fel egy helyszín

A pályák **nincsenek a kódban**: minden helyszín futásidőben épül egy ASCII-térképből. Egy karakter = egy 32×32-es tile.

| Jel | Jelentés | Jel | Jelentés |
|---|---|---|---|
| `.` `,` | talaj, talajdekoráció | `P` | kezdő- és újraéledési pont (csak Lámpásvölgyben) |
| `=` | út | `E` / `L` / `B` | alap ellenség / elit / boss spawnja |
| `#` | fal | `N` | NPC helye |
| `T` | fa | `>` / `<` | átjáró a következő / előző helyszínre |
| `H` `D` | ház, ajtó | `W` | győzelmi portál |
| `~` `b` | víz, híd | `S` | Örökmécses (2×2) |
| `o` | akadály (hordó, oszlop…) | | |

A teljes jelmagyarázat és a járható jelek listája: `game/data/world/legend.json`. Ami nem járható, az teljes tile-os ütközőt kap.
A grafika a helyszín biomjának tilesetjéből jön; a 9-slice szabály a szomszédok alapján választja a megfelelő darabot (pl. útszél,
sarok, egy tile széles fal). Lásd [`pipeline.md`](pipeline.md).

## Játékfolyam

- **Indulás:** Lámpásvölgy, `P` pont.
- **Helyszínváltás:** az átjáró-zónába **saját mozgással** belépve töltődik be a következő helyszín; a játékos a célhelyszín ellentétes
  átjárója mellé, befelé nézve érkezik. A HP és az állapot megmarad, a lények újraéledenek. A hátralökés önmagában nem visz át
  (BUG-0002). Ismert szélsőeset: ha a hátralökés a zónába tolta a játékost, bármely irányú első lépése vált (BUG-0006): ilyenkor csak a kijárat felé tett lépés vagy kitérés vált; a kijárat iránya a zóna pályaszéli oldala (ARCHITECTURE 9.6).
- **Boss:** az arénába lépve felébred. A legyőzött boss a futás végéig legyőzött marad, a portál aktív marad.
- **Győzelem:** az aktív portálba lépve vissza Lámpásvölgybe, 6 s-ig „Győzelem!” felirat (GDD Q-009).
- **Halál:** 1,5 s múlva újraéledés Lámpásvölgyben, büntetés nélkül (lásd [`combat.md`](combat.md)).

## NPC-k és párbeszéd

Három NPC áll Lámpásvölgyben: **Edra** (az Örökmécses őre, az újraéledést magyarázza), **Halvard** (a falu öregje, a kripta felé
irányít), **Liss** (felderítő, a telegraphokat és a kitérést magyarázza). 40 px-en belül az **E** gomb indítja a párbeszédet, és soronként
léptet; közben a játékos nem mozog. Bolt, küldetés és jutalom az M1-ben nincs.

## Hangolás és tartalom (World Designer)

| Mit | Fájl |
|---|---|
| Helyszínek: név, biom, méret, átjárók (`connections`: `via`, `arrive_via`), újraéledési pont, spawnok (melyik jelölőn melyik lény) | `game/data/world/locations.json` |
| Térképek (pontosan a `size_tiles` méretben) | `game/data/world/maps/<id>.txt` |
| Jelmagyarázat, járhatóság | `game/data/world/legend.json` |
| NPC-k: név, helyszín, `spawn_tile`, párbeszédsorok | `game/data/world/npcs.json` |
| Lények | `game/data/world/creatures.json` – lásd [`combat.md`](combat.md) |

Térkép-, jelmagyarázat- vagy tileset-változás után a tile-egyezés fixtúráit újra kell generálni: `python3 tools/ci/gen_tileset_fixtures.py`
(ARCHITECTURE 9.6). Az adatfájlokat a `tools/data/validate_data.py` ellenőrzi a CI-ben.

## Fejlesztői kapcsolók

Bármely helyszín közvetlenül indítható, pl. `godot --path game -- --start-location=spore_crypt`. A teljes lista (`--spawn`,
`--boss-defeated`, `--dialogue`, `--dev-scene`, `--qa-screenshot`): ARCHITECTURE 9.6.
