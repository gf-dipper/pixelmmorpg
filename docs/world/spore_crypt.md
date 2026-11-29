# Spórakripta (`spore_crypt`)

> **Állapot:** Elfogadva (CD, D-019, 2026-11-29) (név és leírás). A térkép és az adatok munkaverzióként használhatók.
> **Adat:** `game/data/world/locations.json` · **Térkép:** `game/data/world/maps/spore_crypt.txt`

| Mező | Érték |
|---|---|
| Típus | Dungeon / instance (`dungeon`) |
| Biom | `crypt` (régi kőkripta, gombával benőve) |
| Méret | 40×30 tile (1280×960 px), 8 terem + folyosók |
| Hangulat | szűk · nyirkos · fojtogató |
| Szintsáv | – (az M1-ben nincs szintrendszer) |
| Cél a slice-ban | Szűk terek, erősebb ellenségek: a pozicionálás és a kitérés próbája 2 tile széles folyosókon |
| Lények | Spórás (`sporeling`) × 8, Kriptaspórás (`crypt_sporeling`, elit) × 4 |
| NPC-k | – |
| Kapcsolatok | `<` déli bejárat → Suttogó Rengeteg (`>`) · `>` északi kapu → Micéliumszentély (`<`) |
| Zene | `dark_claustrophobic` |

## Leírás

Lámpásvölgy alapítóinak ősi temetkezőhelye. A micélium átszőtte a falakat, a halottak csontjai közül gombák nőnek, és
a kripta mélyén formálódott meg a Spóraanya. A falakon régi lámpásjelek láthatók: a falu ősei egykor fénnyel
pecsételték le a kriptát, de a pecsétek kihunytak.

## Termek és útvonal

| Terem | Terület (x, y) | Tartalom |
|---|---|---|
| Bejárati csarnok | 15–24, 22–27 | 2 spórás (17,24), (22,25) – bemelegítés szűk térben |
| Középső folyosó | 19–20, 17–21 | 2 tile széles, összeköti a csarnokot a központi teremmel |
| Központi terem | 13–26, 9–16 | 4 oszlop (fedezék), 2 spórás (14,10), (25,15), 1 elit (19,12) – az első elit harc nyílt térben |
| Nyugati folyosó + összekötő | 6–12, 12–13 · 4–5, 11–16 | szűk, 2 tile széles |
| Nyugati északi terem | 2–9, 4–10 | 1 spórás (5,6) |
| Nyugati déli terem | 2–9, 17–24 | 1 spórás (8,21), 1 elit (4,19) – zsákutca, opcionális |
| Keleti folyosó + összekötő | 27–34, 11–13 | szűk, 2 tile széles |
| Keleti déli terem | 30–37, 14–22 | 1 spórás (31,20), 1 elit (35,17) – opcionális |
| Keleti északi terem | 30–37, 3–10 | 1 spórás (34,6) – összeköttetés az előcsarnokkal (kerülőút) |
| Északi folyosó | 19–20, 5–8 | a központi teremből az előcsarnokba |
| Előcsarnok | 15–24, 2–4 (+ 25–29, 3–4) | 1 elit (20,3) – a boss-kapu őre |

- Belépés: `<` (19–20, 29); kijárat a boss-terembe: `>` (19–20, 0).
- **Kritikus útvonal:** bejárati csarnok → középső folyosó → központi terem → északi folyosó → előcsarnok → `>`.
  Ezen 4 spórás és 2 elit van. Az oldalsó termek opcionálisak (felfedezés, gyakorlás).
- A keleti északi terem az előcsarnokba is átvezet: ezen a kerülőúton a játékos oldalról közelítheti meg a kapuőr elitet.
- Az elitek rohama (`charge`) a hosszú, egyenes folyosókon a legveszélyesebb: oldalra kitérés vagy dodge, utána ütési ablak.

## ASCII pályaterv (40×30)

Koordináták: x = oszlop (0–39), y = sor (0–29). A térkép tartalma pontosan megegyezik a `game/data/world/maps/spore_crypt.txt` fájléval.

```
###################>>###################
###################..###################
###############.....,....###############
###############.....L......,,....,...o##
##........#####....,.......,..........##
##........#########..#########........##
##..,E....#########..#########....E...##
##,.,.....#########..#########.,......##
##........#########..#########,...,.,.##
##.oo.,...###........o.....###,.......##
##........###,E............###.....,..##
####..#######..o..o.....o..######..#####
####..,............L.oo....,,......#####
####......,...,....................#####
####..#######..o........o..###..,.....##
####..#######............E,###........##
####..#######.,,,..........###........##
##........#########..#########.....L..##
##........#########..#########........##
##..L.....#########..#########........##
##,.,o....#########..#########.E,.....##
##......E.#########..#########........##
##........#####.....,....#####..,.....##
##.,,.....#####.......,..###############
##........#####..E.,.,...###############
###############..,....E,.###############
###############..........###############
###############.....,....###############
###################..###################
###################<<###################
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

## Vizuális brief az Art Directornak (`crypt` tileset)

Hangulat: hideg, kékesszürke kő, sötét lila árnyékok; a fényforrások a beteges zöld-türkiz biolumineszcens gombák és
néhány kihunyt bronzlámpás. Erős kontraszt a sötét falak és a járható padló között (olvashatóság!).

**Padló:** `.` kőlap padló (alap + 3 variáns: repedt, mohás, sima), `,` padlódekor: csontdarabok, törmelék, kis gombacsoport, micéliumfonal (4 variáns, járható).
**Falak:** `#` kriptafal – top-down nézetben a fal teteje + 1 tile magas falfelület a déli oldalon (terrain-autotile: egyenes, külső és belső sarok, folyosóvég), a nem járható belső tömb sötét kitöltéssel.
**Átjárók:** `<` és `>` boltíves kőkapu (2 tile széles), a `>` kapu micéliummal benőtt, halványan pulzáló zöld fénnyel (a boss közelségét jelzi).
**Propok (`o`):** kőoszlop (1×1, a teteje a felső rétegen), szarkofág (32×64), urna, ledőlt kőtömb, csontkupac, gombás oszlop.
**Dekoráció:** falra szerelt kihunyt lámpás (falprop), régi lámpásjel-reliefek a falon (a rejtett felfedezés nyoma, lásd WORLD.md 7.), pókháló a sarkokban, világító gombák a falak tövében.

## Változásnapló

- **2026-11-29 – B+ méretrend (TASK-M1-W2, GDD D-017):** a pillérek és a dekor (`o`) ellenőrizve a 2 tile széles
  folyosók mentén. Egyetlen helyen szűkült az út 1 tile-ra: az előcsarnok és a keleti északi terem közötti 2 soros
  átjáróban (x=30, y=3–4) álló oszlop. Ez (30,3) → (37,3) került, a terem sarkába. Minden más `o` és fal változatlan;
  a központi terem 4 oszlopa (15,11 · 24,11 · 15,14 · 24,14) a B+ pillérekkel (`crypt_pillar`, ~64–72 px) is körbefutható.
