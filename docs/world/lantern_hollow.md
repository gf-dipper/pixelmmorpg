# Lámpásvölgy (`lantern_hollow`)

> **Állapot:** Javaslat – CD-jóváhagyásra vár (név és leírás). A térkép és az adatok munkaverzióként használhatók.
> **Adat:** `game/data/world/locations.json` · **Térkép:** `game/data/world/maps/lantern_hollow.txt`

| Mező | Érték |
|---|---|
| Típus | Település, biztonságos zóna (`town`) |
| Biom | `village` (falusi tisztás, patak) |
| Méret | 40×30 tile (1280×960 px), kb. 2×2,7 képernyőnyi |
| Hangulat | meleg · békés · lámpásfényes |
| Szintsáv | – (az M1-ben nincs szintrendszer) |
| Cél a slice-ban | Kiindulópont és újraéledési pont (D-014), 3 NPC, az irányítás és a harc szóbeli bevezetése |
| Lények | Nincsenek (biztonságos zóna) |
| NPC-k | Edra, a mécsesőr · Halvard, a falu öregje · Liss, a felderítő |
| Kapcsolatok | `>` keleti kapu → Suttogó Rengeteg (`<`) |
| Zene | `calm_warm` |

## Leírás

Kis falu egy erdei tisztáson, amelyet keletről egy patak határol. A falu közepén, a macskaköves téren áll az
**Örökmécses**: egy kőoszlopon égő, soha ki nem alvó láng. A falubeliek szerint a fénye tartja távol a spórákat.
Aki odakint elbukik, a mécses visszahívja: itt éled újra, veszteség nélkül. Az utak a térről indulnak: északra a
falu öregjének házához és a kertekhez, keletre a hídon át a Rengeteg felé.

## Játékmenet és útvonal

- A játékos a tér közepén, az Örökmécses előtt indul (`P`, tile 19,15). Halál után is ide tér vissza.
- Edra a mécses mellett áll (21,13), Halvard a tér délkeleti sarkában (22,18), Liss a keleti kapunál, a híd után (36,13).
  A természetes útvonal a P-től kelet felé mindhárom NPC mellett elvezet.
- A kijárat a keleti szélen van (`>`, x=39, y=14–17, 4 tile széles), a fő úton (`=`), a hídon (`b`) át.
- A házak (`H`) és az ajtók (`D`) az M1-ben nem járhatók (belső terek nincsenek), csak díszletként szolgálnak.

## ASCII pályaterv (40×30)

Koordináták: x = oszlop (0–39, balról), y = sor (0–29, felülről). A térkép tartalma pontosan megegyezik a `game/data/world/maps/lantern_hollow.txt` fájléval.

```
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TT.....................########..~~...TT
TT..~~~~~..HHHHH,......#,,,,,,#..~~...TT
TT.~~~~~~..HHHHH.,.==..#,,,,,,#,.~~.T.TT
TT.~~~~~~..HHDHH...==..#,,,,,,#..~~.,.TT
TT.~~~~~.....========.,###.####..~~..,TT
TT.....,...........==............~~...TT
TT.T.,......T......==.T...HHHHHHo~~...TT
TT..HHHHHHo........==,....HHHHHH.~~...TT
TT..HHHHHH.........==.....HHHHHH.~~.o.TT
TT..HHHHHH.....o========o.HHDHHHo~~...TT
TT..HHDHHHo....====SS====...=....~~...TT
TT....=.......,====SSN===...=..,.~~.N.TT
TT....=........==========...=.T..~~....>
TT..===============P=============bb====>
TT..=============================bb====>
TT....=..,.....==========..,=....~~....>
TT...,=........=======N==...=....~~...TT
TT..HHDHHH.,...o========o...=....~~...TT
TT..HHHHHHo........==....HHHDHHH.~~..,TT
TT..HHHHHH..,....o.==...,HHHHHHH.~~.o.TT
TT..HHHHHH.........==,..oHHHHHHH.~~...TT
TT..,...........T..==....HHHHHHH.~~...TT
TT.........ooooo...==...........,~~...TT
TT.T...............==............~~.T.TT
TT..T.,..T..,......==..T.....T...~~...TT
TT...............................~~...TT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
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
| `S` | `respawn_shrine` | Örökmécses (újraéledési szentély, 2×2) | nem |
| `P` | `player_spawn` | játékos-kezdőpont / újraéledés | igen |
| `E` | `enemy_spawn` | ellenség-spawn | igen |
| `L` | `elite_spawn` | elit ellenség-spawn | igen |
| `B` | `boss_spawn` | boss-spawn (a footprint közepe) | igen |
| `N` | `npc_spawn` | NPC | igen |
| `>` | `exit_next` | átjáró a következő helyszínre | igen |
| `<` | `exit_previous` | átjáró az előző helyszínre | igen |
| `W` | `victory_portal` | győzelmi portál (a boss halála után aktív) | igen |

## Vizuális brief az Art Directornak (`village` tileset)

Hangulat: késő délutáni, meleg fények, telített zöldek, mézszínű fa és szalma, a mécses körül borostyánszínű fény.
Fény balról felülről (Art Bible 5.). Moduláris elemek, 32×32-es tile-ok, a propok mérete a 16 többszöröse.

**Talaj (autotile / terrain):**
- `.` fű – alap + 3–4 variáns (sima, enyhe textúra, apró kavics)
- `,` talajdekoráció – virágos fű, lóhere, lehullott levél (2–3 variáns, járható)
- `=` út – földút + macskakő (a téren), terrain-átmenettel a fű felé (szélek, sarkok, belső sarkok)

**Víz:** `~` patak és tó, animált felszín (2–4 kocka), partél-autotile (fű → víz), sásos part variáns.
**Híd:** `b` fahíd, 2 tile széles, vízszintes és függőleges változat, korláttal (a korlát ne zárja el a járható sávot).
**Falak, kerítés:** `#` alacsony fakerítés (vízszintes, függőleges, sarok, kapunyílás-végek) – a kert körül.
**Fák:** `T` lombos fa (2 variáns), a lombkorona a felső rétegen (64×64 vagy 64×96 prop, a törzs 1 tile-on áll), plusz sűrű szegélyerdő-tile a pálya szélére.
**Házak:** `H` moduláris parasztház: kőlábazat, gerendavázas fal, szalma- vagy zsindelytető (tető a felső rétegen); méretek: 5×3, 6×4, 7×4 tile; `D` ajtó külön tile-ként (zárt faajtó, lámpás felette).
**Propok (`o`):** hordó, ládarakás, kút, piaci stand (5×1 sor, ponyvával), padok, szénakazal, lámpásoszlop.
**Egyedi prop:** `S` **Örökmécses** – 64×64 px (2×2 tile), kőoszlop bronz lámpáskosárral, animált láng (4 kocka), meleg fényudvar a talajon (talajdekoráció-rétegként, bináris alfával, ditheres fény).
**Dekoráció (járható, talajdekor-réteg):** virágágyás, kerti zöldségsorok (`,` a kertben), kerékvágás, pocsolya.
