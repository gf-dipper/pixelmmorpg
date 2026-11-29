# BUG-0007: A motor rajzolta talajszintű elemek (boss csapás-gyűrű, roham-porcsík, talajárnyékok) a talaj-tilemap alatt vannak, ezért a valódi helyszíneken nem látszanak

- **Súlyosság:** S3 (egy dokumentált harci visszajelzés és egy Art Bible-szabály hiányzik minden valódi helyszínen; a játék
  végigjátszható, nincs összeomlás, a sprite-alapú telegraph-ok olvashatók maradnak – a CD szerint „könnyű volt rájönni a
  szörnyek támadására”)
- **Állapot:** Javítva – a QA reprója FIXED (koordinátori integrációs javítás, 2026-11-29)
- **Terület:** grafika / megjelenítés – `scenes/entities/boss_spore_mother.tscn`, `scenes/entities/enemy.tscn`,
  `scenes/entities/player.tscn` (`z_index = -1`), `scenes/world/location.tscn` (`Ground`/`World` `TileMapLayer`, `z_index = 0`)
- **Jelentette:** qa-engineer – 2026-11-29 (TASK-M1-Q6, GFX-011 / ANI-007 ellenőrzés)
- **Commit, amelyen reprodukálva:** `2985883` (munkaág `ccr-83025543-yol91q`)
- **Felelős:** lead-programmer

## Összefoglaló
Az alábbi csomópontok `z_index = -1`-en vannak (relatív z). A `Location` `Ground` és `World` `TileMapLayer`-e `z_index = 0`-n.
A kisebb z előbb rajzolódik, ezért ezek a talaj-tile-ok **alá** kerülnek, és a teljesen fedett tile-ok (ART_BIBLE 7.1) eltakarják őket:

| Csomópont | Mi ez | Előírás |
|---|---|---|
| `BossSporeMother/Visual/SlamTelegraph` | a csapás 64 px-es talajgyűrűje (a windup alatt középről kifelé töltődik) | ARCHITECTURE 9.5, ART_BIBLE 6.5 („a 64 px-es talajgyűrűt a motor rajzolja”), GDD 5.1 (olvasható telegraph) |
| `Enemy/Visual/Telegraph` (`charge_telegraph.gd`) | a kriptaspórás rohamirányát jelző szaggatott porcsík | ARCHITECTURE 9.5, ART_BIBLE 6.5 |
| `Player/Visual/Shadow`, `Enemy/Visual/Shadow`, `BossSporeMother/Visual/Shadow` | motor rajzolta talajárnyék-ellipszis | ART_BIBLE 5. („a karakterek és a propok alá … talajárnyék kerül, egységesen”) |

A dev-szobákban (`combat_test.tscn`, `movement_test.tscn`) a padló `z_index = -10`, ott minden látszik – ezért nem tűnt fel.
A propok árnyéka (`WorldProps` → `FloorProps`) és a lövedék árnyéka (`Projectile`, z 0) **látszik**, így a talajárnyék most nem egységes:
a fák alatt van, a karakterek, NPC-k (NPC-nek nincs is árnyék-csomópontja) és lények alatt nincs.

## Reprodukciós lépések
1. `xvfb-run -a -s "-screen 0 1920x1080x24" godot --path game --rendering-driver opengl3 --resolution 1280x720 -s <repo>/tools/ci/capture_window.gd -- --start-location=mycelium_sanctum`
   `SHOT_STEPS=wait:20,move_up:100,wait:40` környezeti változóval (ugyanaz, mint a `06_boss_arena` kép, csak 55 lépéssel tovább felfelé).
2. A 160. képkockán a Spóraanya csapás-windupban van (fehér pöttyök, nyitott száj), a játékos a gyűrűn belül áll.

## Elvárt viselkedés
A boss körül egy 64 px sugarú (1280×720-on 128 px) gyűrű látszik ~92 %-ban kitöltve; a karakterek és lények alatt talajárnyék van.

## Tényleges viselkedés
- Képernyőkép: a fenti lépésekkel bármikor újra felvehető (a QA saját képe a scratchpadban maradt; leírás: QA-jelentés 14.4) – a gyűrű **nem látszik**, a boss alatt nincs árnyék.
- A repro ugyanebben a pillanatban:
```
frame 160: boss state=windup, slam ring visible=true, progress=0.92 (radius 64 px)
Ground TileMapLayer effective z=0, World TileMapLayer z=0
  boss Visual/SlamTelegraph    z=-1 -> BELOW the Ground layer (not visible)
  boss Visual/Shadow           z=-1 -> BELOW the Ground layer (not visible)
  player Visual/Shadow         z=-1 -> BELOW the Ground layer (not visible)
  enemy Visual/Shadow          z=-1 -> BELOW the Ground layer (not visible)
  enemy Visual/Telegraph       z=-1 -> BELOW the Ground layer (not visible)
BUG-0007 REPRODUCED (5 ground-level visuals below the Ground layer)
```
- A részletesen vizsgált dokumentációs képeken (`docs/reports/M1/screenshots/1280x720_01`, `_03`, `_04`, `_05`, `_06`) hiányzik
  a játékos, az NPC-k és a lények talajárnyéka (felnagyított kivágás: a játékos csizmája alatt csak a talajtextúra van), a fák
  árnyéka látszik. Mivel az ok a jelenetfa z-sorrendje, minden valódi helyszínen és felbontáson ugyanígy jelentkezik.

## Automatizált reprodukció
`godot --headless --path game -s res://tests/repro/repro_bug_0007_ground_visuals_below_tilemap.gd` → exit 1, `BUG-0007 REPRODUCED`
(javítás után exit 0, `BUG-0007 FIXED`). Nem CI-teszt; a javítás után regressziós unit tesztté érdemes alakítani
(„minden entitás talajszintű vizuálja ≥ a `Ground` réteg effektív z-je”).

## Javítási javaslat (opcionális, a QA nem alkalmazza)
A legkisebb változtatás: a talajrétegek kerüljenek a talajszintű effektek alá (mint a dev-szobákban).
```diff
--- a/game/scenes/world/location.tscn
+++ b/game/scenes/world/location.tscn
 [node name="Ground" type="TileMapLayer" parent="."]
+z_index = -10

 [node name="World" type="TileMapLayer" parent="."]
+z_index = -10
```
Ellenőrizendő: a `FloorProps` (prop-árnyékok, z 0) továbbra is a talaj fölött és a karakterek alatt marad (fa szerinti sorrend);
a `World` réteg falai a karakterek alá kerülnek, ami top-down nézetben a mai viselkedéssel azonos (eddig is előbb rajzolódtak).
Alternatíva: a három csomópont `z_index`-e 0, a fa-sorrend (az `AnimatedSprite2D` előtt állnak) így is a sprite alá teszi őket –
ekkor viszont a gyűrű a boss y-sort elemével együtt rajzolódik, és a boss mögött (északon) álló karakter lábára kerülhet.
Az NPC-k árnyéka (nincs `Shadow` csomópontjuk) az ART_BIBLE 5. pont egységessége miatt külön kérdés (Art Director + Lead Programmer).

## Javítás (a felelős tölti ki)
- Commit: …
- Regressziós teszt: …
- QA-ellenőrzés: …


## Javítás (koordinátor)
- `game/scenes/world/location.tscn`: a `Ground` és a `World` TileMapLayer `z_index = -10` (a dev-szobák padlójával egyezően), így a −1-es talajszintű vizuálok (boss-gyűrű, lény-telegraph, árnyékok) a tile-rétegek fölé kerülnek.
- Regressziós teszt: `game/tests/unit/test_bugfix_0007_ground_layers.gd`.
- Ellenőrzés: `bash tools/qa/run_e2e.sh` → `repro_bug_0007_ground_visuals_below_tilemap.gd: exit 0 - BUG-0007 FIXED`; `run_all_checks.sh` 280/280; xvfb-kép a Micéliumszentélyről: a slam-gyűrű látható.
