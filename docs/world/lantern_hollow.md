# Lámpásvölgy (`lantern_hollow`)

> **Állapot:** Elfogadva (CD, D-019, 2026-11-29) (név és leírás). A térkép és az adatok munkaverzióként használhatók.
> **Adat:** `game/data/world/locations.json` · **Térkép:** `game/data/world/maps/lantern_hollow.txt`

| Mező | Érték |
|---|---|
| Típus | Település, biztonságos zóna (`town`) |
| Biom | `village` (falusi tisztás, patak) |
| Méret | 40×30 tile (1280×960 px), kb. 2×2,7 képernyőnyi (a B+ átállásnál nem változott) |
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
falu főépületéhez, a **Gyűlésházhoz** (a falu öregjének csarnoka) és a tóhoz, délre a kertekhez és a piachoz, keletre
a hídon át a Rengeteg felé.

## Játékmenet és útvonal

- A játékos a tér közepén, az Örökmécses előtt indul (`P`, tile 19,15). Halál után is ide tér vissza.
- Edra a mécses jobb első sarkánál áll (22,14), Halvard a tér délkeleti sarkában (22,18), Liss a keleti kapunál, a híd után (36,13).
  A természetes útvonal a P-től kelet felé mindhárom NPC mellett elvezet.
- A kijárat a keleti szélen van (`>`, x=39, y=14–17, 4 tile széles), a fő úton (`=`), a hídon (`b`) át.
- A házak (`H`) és az ajtók (`D`) az M1-ben nem járhatók (belső terek nincsenek), csak díszletként szolgálnak.
- A fő út (y=15–16) végig 2 tile széles és akadálymentes a P-től a kijáratig. A tér (x=16–24, y=11–18) körül csak
  3 lámpásoszlop áll, a fák és a propok a házak és a pálya széle felé húzódnak.

## Házak és kiemelt elemek (B+ méretrend, GDD D-017)

A `H`/`D` blokk a ház **teljes látható területe** (fal + tető), teljes egészében járhatatlan. Az ajtó (`D`) a blokk alsó
sorában van; a ház-sprite (`house_<w>x<h>`) a blokk alsó sorának közepére kerül (`docs/specs/M1_SCALE_BPLUS.md` 3–4.).

| Épület | Bal felső cella | Méret (sz × m) | Ajtó (`D`) | Méretkategória | Ajtó előtti út |
|---|---|---|---|---|---|
| Gyűlésház (a falu főépülete, Halvard csarnoka) | (3,3) | 9×6 | (7,8) | **C** | ösvény lefelé x=7 a fő útig, északi utca y=9 |
| Északkeleti ház | (24,3) | 7×5 | (27,7) | B | ösvény lefelé x=27 a fő útig |
| Délnyugati ház | (3,18) | 7×5 | (6,22) | B | déli utca y=24 |
| Délkeleti ház | (26,18) | 6×5 | (28,22) | B | déli utca y=24 |

- **Örökmécses (`S`):** 3×2 blokk, bal felső cella (19,12), vagyis x=19–21, y=12–13. A prop talppontja az alsó sor
  középső cellájának (20,13) alja. A `P` (19,15) a mécses előtt, a fő úton van.
- **Fák (`T`):** a pálya szélén a 2 tile vastag szegélyerdő (erdőfal). A faluban 13 magányos fa, mindegyik körül legalább
  1 szabad cella (a B-méretű lombkorona 2×3 tile-nyi helyet takar).
- **Propok (`o`):** 3 lámpásoszlop a tér sarkainál, hordók a házak mellett, piaci ládák a déli úton, kő a patak keleti partján.
- A Lámpásvölgyben nincs `locations.json → props` bejegyzés: a főépület C-méretét a blokk mérete adja.

## ASCII pályaterv (40×30)

Koordináták: x = oszlop (0–39, balról), y = sor (0–29, felülről). A térkép tartalma pontosan megegyezik a `game/data/world/maps/lantern_hollow.txt` fájléval.

```
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TT...............................~~...TT
TT.HHHHHHHHH...~~.......HHHHHHH..~~...TT
TT.HHHHHHHHHo.~~~~.....oHHHHHHHo.~~.T.TT
TT.HHHHHHHHH..~~~~......HHHHHHH..~~...TT
TT.HHHHHHHHH..~~~~......HHHHHHH..~~.,.TT
TT.HHHHHHHHH...~~.......HHHDHHH..~~,..TT
TT.HHHHDHHHH...............=.....~~...TT
TT.....=====================.....~~...TT
TT.....=.........=.........=..T..~~.o.TT
TT..T..=.,.....o=========o.=.....~~...TT
TT.....=...T....===SSS===..=.....~~...TT
TT...,.=........===SSS===..=,..T.~~.N.TT
TT.....=..,.....======N==..=.....~~....>
TT.================P=============bb====>
TT.==============================bb====>
TT..........T...=========........~~....>
TT.HHHHHHH.....o======N==.HHHHHH.~~..,TT
TT.HHHHHHH.#####...==.....HHHHHH.~~...TT
TT.HHHHHHH.#,,,#...==.....HHHHHH.~~...TT
TT.HHHHHHH.#,,,#...==..T..HHHHHH.~~.o.TT
TT.HHHDHHH.##.##...==oo...HHDHHH.~~...TT
TT....=......=.....==.......=....~~...TT
TT..============================.~~...TT
TT...........,............,......~~.T.TT
TT..T.....T....T.....,..T.....T..~~...TT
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
| `S` | `respawn_shrine` | Örökmécses (újraéledési szentély, 3×2) | nem |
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
**Fák:** `T` → `tree_oak` prop (B: 78–95 px, 3+ variáns, a törzs 1 tile-on áll, y-sort a karakterekkel), a pálya szélén `forest_wall` erdőfal.
**Házak:** `H`/`D` blokk → egy `house_<w>x<h>` sprite a teljes blokkra (pontosan `w*32 × h*32`, + legfeljebb 32 px kémény): kőlábazat, gerendavázas fal (~64 px, 2 tile), szalma- vagy zsindelytető; az ajtó (~52 px, a karakter magassága) a `D` oszlopában, lámpással felette. Szükséges méretek: `house_9x6` (Gyűlésház, C: magasabb fal ~88 px, faragott oromzat, két ablaksor, a falu jelképe: lámpás a bejárat fölött), `house_7x5`, `house_6x5`.
**Propok (`o`):** `lamp_post` (56–60 px), `barrel`, `crate`, `crate_stack`, `produce_crate` (30–40 px).
**Egyedi prop:** `S` **Örökmécses** – `respawn_shrine`, lenyomat 3×2 tile, C-méret (~127 px magas, 96 px széles), kőoszlop bronz lámpáskosárral, animált láng (4 kocka), meleg fényudvar a talajon (talajdekoráció-rétegként, bináris alfával, ditheres fény).
**Dekoráció (járható, talajdekor-réteg):** virágágyás, kerti zöldségsorok (`,` a kertben), kerékvágás, pocsolya.

## Változásnapló

- **2026-11-29 – B+ méretrend (TASK-M1-W2, GDD D-017):** a házblokkok a teljes látható ház-területet jelölik
  (1 db C-méretű 9×6-os főépület, 3 db B-méretű 7×5 / 6×5 ház, az ajtó az alsó sorban); a korábbi 5 kisebb ház helyett 4 épület.
  Az Örökmécses 2×2 → 3×2 (bal felső cella változatlanul (19,12)). Edra (21,13) → (22,14), mert a régi helye a mécses blokkjába esett.
  A tó a Gyűlésház és az északkeleti ház közé, a kert a tér délnyugati oldalára került; a magányos fák ritkábbak, egymástól
  legalább 1 cellányira. A pálya mérete, a `P`, a kijárat és a híd helye nem változott.
