# Rendszer: grafikai pipeline

> **Tulajdonos:** Technical Writer (leírás). A pipeline gazdája az Art Director (`tools/art/`), a motor oldaláé a Lead Programmer.
> **Állapot:** M1, 2026-11-29. Szabályok és részletek: `docs/ART_BIBLE.md` 3–4., 6–9.; motoroldal: `docs/ARCHITECTURE.md` 9.3, 9.6.

## Az elv

Minden grafika **forrásból, szkripttel** készül, és ugyanabból a forrásból **bájtra azonos** PNG lesz. Nincs kézzel exportált,
reprodukálhatatlan kép. Ezért egy változtatás (szín, póz, tile) mindig visszakövethető a forrásig és a generátorig.

```
art/source/  ──(tools/art/build_*.py)──▶  game/assets/  ──▶  validátor + mérés (CI)  ──▶  Godot (nearest, mipmap nélkül)
                                     └──▶  art/review/*.png  (áttekintő lap a CD-nek)
```

## Lépések

| Lépés | Mi történik | Eszköz |
|---|---|---|
| 1. Forrás | Kézzel rajzolt pixeltérképek (egy betű = egy palettaszín) és „rig” leírások (végtagok, gomba-méretek) | `art/source/characters/<id>/`, paletták: `art/palettes/` |
| 2. Generálás | Karakter, harci pózok, lények, boss, effektek, tilesetek, propok, NPC-k; rétegenként 1 px-es színes (sel-out) körvonal | `build_character.py`, `character_combat.py`, `build_creature.py`, `creature_boss.py`, `build_effects.py`, `build_tilesets.py`, `build_props.py`, `build_npc.py` (`tools/art/`) |
| 3. Validálás | Rácsméret, bináris alfa, csak a megengedett paletta (alap + a mappához rendelt kiegészítő) | `tools/art/validate_assets.py` (CI) |
| 4. Mérés | Talppont, magasság, üres kocka, lapméret (kemény szabály); bbox-ugrás (figyelmeztetés). A magasságszabály lénytípusonként adatból jön | `tools/qa/sprite_metrics.py` + `sprite_metrics_rules.json` (CI) |
| 5. Áttekintés | Felnagyított review lapok a CD-nek | `make_character_review.py`, `make_combat_review.py`, `build_environment_review.py`, `make_npc_review.py` |
| 6. Betöltés | A karakterek `<id>.json` leíróból (kockaméret, pivot, irányok, animációk); hiányzó asset esetén kódból rajzolt placeholder, nincs összeomlás | `CharacterSpriteLoader` (ARCHITECTURE 9.3) |
| 7. Pixel-perfect ellenőrzés | A valódi játék ablakképe 2× és 3× skálán: minden 2×2 / 3×3 blokk egyszínű | `tools/ci/capture_m1_screens.sh` + `tools/qa/screenshot_check.py` |

## Paletta

Alappaletta: `art/palettes/studio_base.hex` (71 szín, D-016: kezdeti standard). Kiegészítő paletta mappánként rendelhető hozzá
(`tools/art/asset_rules.json` → `extra_palettes`, legfeljebb 24 szín). Az M1-ben egy van: `ext_mycelium` (11 szín) a Kriptaspórás,
a Spóraanya és a spóragömb számára. Az M1 környezeti assetjei csak az alappalettát használják.

## Tilesetek és a „cellapontos egyezés”

Biomonként egy 32×32-es lap és egy JSON-leíró (`game/assets/tiles/<biom>/`). A leíróban egy **lista** egyenrangú variánsokat jelent
(a motor a tile-koordináta hash-éből választ), egy **9-slice objektum** szomszédfüggő darabokat (útszél, sarok, belső sarok, egy tile
széles sáv). A kulcsválasztás szabálya: ART_BIBLE 7.1.

Az Art Director referenciaképe (`art/review/environment_review.png`) és a játék **ugyanazt a szabályt** használja. A
`tools/ci/gen_tileset_fixtures.py` a referencia-implementációból helyszínenként rögzíti minden cella várt tile-ját, a
`test_tileset_reference.gd` pedig mind a 4 helyszín minden celláját összeveti a játék által lerakottal. Így ami a review-képen
jóváhagyható, az pontosan úgy jelenik meg a játékban.

## Hogyan adj hozzá új assetet

1. Forrás az `art/source/` alá, generálás a megfelelő `build_*.py`-jal.
2. `python3 tools/art/validate_assets.py` és `python3 tools/qa/sprite_metrics.py` legyen zöld (vagy a teljes `tools/ci/run_all_checks.sh`).
3. Bejegyzés az ART_BIBLE 9. pontjának nyilvántartásába.
4. Tileset-változásnál a fixtúrák újragenerálása (`python3 tools/ci/gen_tileset_fixtures.py`; numpy kell hozzá).

## Nyitott kérdések

64×64-es karaktervászon (GDD Q-004), a boss 128×128-as vászna (Q-005), az Art Bible szerinti manuális ellenőrzés (M1.E2, Q-012).
