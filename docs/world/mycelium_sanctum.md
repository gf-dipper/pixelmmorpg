# Micéliumszentély (`mycelium_sanctum`)

> **Állapot:** Elfogadva (CD, D-019, 2026-11-29) (név és leírás). A térkép és az adatok munkaverzióként használhatók.
> **Adat:** `game/data/world/locations.json` · **Térkép:** `game/data/world/maps/mycelium_sanctum.txt`

| Mező | Érték |
|---|---|
| Típus | Boss-terem, a dungeon vége (`boss_room`) |
| Biom | `crypt_sanctum` (a kripta szíve, sűrű micéliummal) |
| Méret | 20×15 tile (640×480 px): szélességben pontosan egy képernyő, függőlegesen kb. 1,3 |
| Hangulat | baljós · lüktető · fenséges |
| Szintsáv | – |
| Cél a slice-ban | Egy boss legalább 2 olvasható, kitérhető támadási mintával, győzelmi állapottal (M1.D5) |
| Lények | Spóraanya (`spore_mother`, boss) × 1 |
| Kapcsolatok | `<` déli kapu → Spórakripta (`>`) · `W` győzelmi portál (a boss halála után aktív) → Lámpásvölgy (`P`) |
| Zene | `intense_battle` |

## Leírás

Kerek, oszlopos szentélyterem a kripta legmélyén. A padlót és a falakat vastag, fehéres micéliumháló borítja, amely
lassan lüktet, mint egy szív. A terem közepén a Spóraanya trónol: egy hatalmas gombaanya, gyökértömeggel és maszkszerű
arccal. A falu ősei az északi falnál egy lámpásoltárt emeltek; a boss halála után itt gyullad fel újra a fény
(győzelmi portál).

## Harc és pályahasználat

- Belépés: `<` (9–10, 14). A boss a teremben aktiválódik (`aggro_range` = az egész aréna), és nem hagyja el a termet.
- **Boss:** `B` (9,6) = a 4×4 tile-os (128×128 px) footprint középpontja.
- **4 oszlop** (`o`: 5,5 · 14,5 · 5,9 · 14,9) fedezéket ad a spóra-sortűz (`spore_volley`) ellen; a kalapcsapás
  (`cap_slam`, 64 px sugár) ellen a távolság vagy a jól időzített kitérés véd. Az oszlopok a szélektől 3 tile-ra vannak,
  így körbe lehet futni a termet.
- A falak melletti bemélyedések (x=1 és x=18, y=4–10; y=1, x=4–15) extra mozgásteret adnak a kitéréshez.
- **Győzelmi állapot:** a boss halála után a `W` portál (9–10, 2) megjelenik és járhatóvá válik; belépve a játékos
  Lámpásvölgybe kerül (`P`). (Javaslat a Lead Programmernek; a „győzelem” felirat/UI az ő hatásköre.)
- Az M1-ben a terem ajtaja harc közben nem záródik be (nincs új rendszer); a kimenekülés a `<` kapun megengedett.

## Boss-minták összefoglalója (részletek: WORLD.md 4. és `creatures.json`)

| Minta | Mikor | Telegraph | Hitbox | Ellenjáték |
|---|---|---|---|---|
| Kalapcsapás (`slam_aoe`) | a játékos ≤ 96 px | 1,0 s: felemelkedik, a talajon kitöltődő gyűrű | kör, r = 64 px, a boss körül | kisétálni a gyűrűből, vagy dodge a becsapódáskor; utána 1,2 s ütési ablak |
| Spóra-sortűz (`projectile`) | a játékos > 96 px | 0,7 s: a kalap felfúvódik, 3 izzó gömb jelenik meg | 3 lövedék, r = 6 px, 30°-os legyező, 120 px/s | oldalra lépni a gömbök közé, dodge, vagy oszlop mögé bújni |

## ASCII pályaterv (20×15)

Koordináták: x = oszlop (0–19), y = sor (0–14). A térkép tartalma pontosan megegyezik a `game/data/world/maps/mycelium_sanctum.txt` fájléval.

```
####################
####............####
###......WW......###
##..,..,...,......##
#........,.....,...#
#....o.....,,.o....#
#......,.B.........#
#.............,....#
#........,.........#
#....o..,.....o....#
#..,..,.....,..,.,.#
##..,.............##
###..........,...###
#########..#########
#########<<#########
```

Jelmagyarázat (egységes mind a 4 térképen, forrás: `game/data/world/legend.json`):

| Jel | Azonosító | Jelentés | Járható |
|---|---|---|---|
| `.` | `ground` | talaj (fű / kőpadló, biomtól függően) | igen |
| `,` | `ground_decor` | talajdekoráció (járható) | igen |
| `=` | `path` | út / ösvény | igen |
| `#` | `wall` | fal / akadály (kerítés, szikla, kriptafal) | nem |
| `T` | `tree` | fa / sűrű erdő | nem |
| `H` | `house` | ház (nem járható) | nem |
| `D` | `house_door` | ajtó (díszlet, nem járható az M1-ben) | nem |
| `~` | `water` | víz | nem |
| `b` | `bridge` | híd (járható) | igen |
| `o` | `prop_obstacle` | prop-akadály (hordó, kő, oszlop …) | nem |
| `S` | `respawn_shrine` | Örökmécses (újraéledési szentély, 3×2) | nem |
| `P` | `player_spawn` | játékos-kezdőpont / újraéledés | igen |
| `E` | `enemy_spawn` | ellenség-spawn | igen |
| `L` | `elite_spawn` | elit ellenség-spawn | igen |
| `B` | `boss_spawn` | boss-spawn (a footprint közepe) | igen |
| `N` | `npc_spawn` | NPC | igen |
| `>` | `exit_next` | átjáró a következő helyszínre | igen |
| `<` | `exit_previous` | átjáró az előző helyszínre | igen |
| `W` | `victory_portal` | győzelmi portál (a boss halála után aktív) | igen |

## Vizuális brief az Art Directornak (`crypt_sanctum` tileset)

A `crypt` tileset kiegészítése (azonos fal- és padlóelemekre épül, ne legyen új alapkészlet).

**Padló:** `.` kőlap, sűrű micéliumhálóval benőtt variánsok (3), `,` lüktető micéliumcsomó, csont, kis gombák (járható, 2 kockás pulzálás opcionális).
**Falak:** `#` a kriptafal micéliummal benőtt változata (fehéres fonalak lógnak a falfelületről), lekerekített sarokelemek a kerek terem hatásához.
**Propok:** `o` micéliummal körbefont kőoszlop (1×1, felső rész a felső rétegen); a lövedékeket blokkolja.
**Egyedi elemek:**
- `W` lámpásoltár / győzelmi portál – 64×32 px (2×1 tile): kihunyt állapot (díszlet) és aktív állapot (meleg arany fény, 4 kockás animáció).
- Boss-arénajelölések: a `slam_aoe` gyűrű és a lövedék-gömbök VFX-e (palettán belüli meleg narancs-vörös a figyelmeztetésre, a spórák halványzöldek); a pontos megvalósítás az Art Director és a Lead Programmer egyeztetése.
- `<` déli kapu: a kripta kapujával azonos.
**Hangulat:** a terem közepe felé erősödő zöld fény, a sarkok sötétek, de a játéktér határa mindig jól olvasható.

## Változásnapló

- **2026-11-29 – B+ méretrend (TASK-M1-W2, GDD D-017):** ellenőrizve, a térkép nem változott. A 4 oszlop
  (`crypt_pillar`, ~64–72 px) a falaktól 3 tile-ra áll, a déli 2 tile széles kapu (x=9–10, y=13–14) szabad, a `W` portál
  (9–10, 2) 2×1-es blokk marad (`victory_portal`, 2 állapot).
