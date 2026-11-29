# Suttogó Rengeteg (`whispering_wilds`)

> **Állapot:** Elfogadva (CD, D-019, 2026-11-29) (név és leírás). A térkép és az adatok munkaverzióként használhatók.
> **Adat:** `game/data/world/locations.json` · **Térkép:** `game/data/world/maps/whispering_wilds.txt`

| Mező | Érték |
|---|---|
| Típus | Vadon (`wild`) |
| Biom | `forest` (sűrű lombos erdő, patak, tó) |
| Méret | 50×35 tile (1600×1120 px) |
| Hangulat | zöld félhomály · nyugtalan · titokzatos |
| Szintsáv | – (az M1-ben nincs szintrendszer) |
| Cél a slice-ban | Az alap harc tesztelése: egyszerű ellenfél (járőrözés, üldözés, támadás), kitérés, sebzés, halál és újraéledés |
| Lények | Spórás (`sporeling`) × 8, négy kettes csoportban |
| NPC-k | – |
| Kapcsolatok | `<` nyugati szél → Lámpásvölgy (`>`) · `>` északi sziklakapu → Spórakripta (`<`) |
| Zene | `tense_mysterious` |

## Leírás

Öreg lombos erdő, ahol a fák között halk, szélnek tűnő suttogás hallatszik. A suttogás valójában a spórák neszezése: a
föld alatti gombafonal-hálózat (micélium) egészen a falu széléig ér. Egy patak szeli ketté az erdőt, két fahíddal.
Az ösvény délre kanyarodik a patak felé, majd északra fordul, egészen egy mohos sziklakapuig: ez a Spórakripta bejárata.

## Játékmenet és útvonal

- Belépés a nyugati szélen (`<`, x=0, y=16–18). A játékos a `<` zóna melletti első járható tile-on jelenik meg.
- Az ösvény (`=`) útvonala: (1,17) → (14,17) → le (14,26) → a déli hídon (`b`, 20–21,26) át → (26,26) → fel (26,12) → kelet (40,12) → fel a sziklakapuig (40,3) → `>` (39–41, 0).
- Encounter-csoportok (mindegyik 2 spórás, a csoportok között pihenő szakasz van):
  1. **Bevezető pár** (9,20) és (11,22) – az ösvény délnyugati kanyarjánál, nyílt terep, könnyű első harc.
  2. **Patakparti pár** (17,22) és (23,22) – a patak két oldalán, a déli híd előtt/után.
  3. **Tisztás** (30,10) és (34,9) – az északi ösvényszakasz fölött.
  4. **Kapuőrök** (36,6) és (44,14) – a sziklakapu előtt, illetve egy keleti mellékösvényen.
- Az északi híd (20–21,8) alternatív, ösvény nélküli útvonal a felfedezőknek (rövidítés a falu felől a tisztásig).
- A sűrű fák (`T`) és a sziklák/tuskók (`o`) fedezéket adnak, és megtörik a látóvonalat. A spórások üldözési távja (`leash_range`) visszahúzza őket a spawnjukhoz.

## Fák, erdőfal és kiemelt elemek (B+ méretrend, GDD D-017)

- **Erdőfal (sűrű `T` tömbök, `forest_wall`):** a 2 tile vastag szegély, valamint tömör (legalább 2×2-es) sűrűségek:
  északi (x=23–29, y=2–4 és x=24–28, y=5–6), északkeleti kiszögellés (x=44–47, y=6–10), délkeleti kiszögellés (x=43–47, y=21–25),
  északnyugati sűrűség (x=5–8, y=5–8), központi sűrűség az ösvény és a tó között (x=28–33, y=16–19, mellette x=37–39, y=17–18),
  délnyugati sűrűség (x=4–9, y=23–25), délnyugati sarok (x=2–9, y=29–32) és a patak menti déli sáv (x=16–19, y=30–32).
  A tömbök minden cellája járhatatlan; az LP kb. 2×2 cellánként rak ki egy fát.
- **Magányos fák:** 25 db, mindegyik körül legalább 1 szabad cella (8-szomszédság), így a 64 px széles lombkoronák nem
  csúsznak egymásba. A fák fedezéket adnak, de az ösvény és az encounter-helyek körül szabad a tér.
- **Kiemelt öreg fák (`tree_old`, C-méret, 110–127 px):** `locations.json → props`, mindegyik körül legalább 2 szabad cella.
  | Cella | Hely | Szerep |
  |---|---|---|
  | (10,14) | a nyugati bejárat fölött, az ösvény mellett | az első látvány az erdőben, tájékozódási pont |
  | (24,9) | az északi híd és a tisztás között | a felfedezők rövidítésének jele |
  | (38,10) | a kripta felé vezető ösvény (x=40) mellett | előrejelzi a sziklakaput |
- **Kriptakapu (`crypt_gate`, C-méret):** `locations.json → props`, cella **(38,3)** – lásd a vizuális briefet lent.

## ASCII pályaterv (50×35)

Koordináták: x = oszlop (0–49), y = sor (0–34). A térkép tartalma pontosan megegyezik a `game/data/world/maps/whispering_wilds.txt` fájléval.

```
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT###>>>###TTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT###...###TTTTT
TT.,......,....,....~~.TTTTTTT.....,###...###...TT
TT........,.....T...~~.TTTTTTT......##o===###...TT
TT.,o.......T.,.....~~.TTTTTTT...o......=..,....TT
TT...TTTT..,,.......~~..TTTTT.........o.=..,,...TT
TT,..TTTT.........T.~~..TTTTT..o....E...=..,TTTTTT
TT...TTTTo..,.......~~.........T.......,=...TTTTTT
TT.o.TTTT..o....,.,.bb..................=...TTTTTT
TT.........T........~~..T.........E.....=.,.TTTTTT
TT..................~~........E......,T.=.,.TTTTTT
TT....T.o.o.......,.~~.............,....=.......TT
TT............T.....~~....===============.T.....TT
TT..........,.......~~....=........,.......,....TT
TT........T.........~~....=,.........,......E...TT
TT........,..,...T..~~....=........T...........,TT
<....,.........,....~~..,.=,TTTTTT............T.TT
<==============,,.,,~~...,=.TTTTTT.,.TTT,.......TT
<.............=...,.~~....=.TTTTTT...TTT..T.....TT
TT...T.....,..=.,T,.~~....=.TTTTTT...,..........TT
TT,......E.,..=.....~~....=.....................TT
TT......T.....=,....~~.,,,=................TTTTTTT
TT.........E..=..E..~~.E..=.....,..o.....,.TTTTTTT
TT..TTTTTT....=.....~~..,.=....,....T......TTTTTTT
TT..TTTTTT,,..=.....~~....=................TTTTTTT
TT..TTTTTT....=.....~~.,,.=,.......,.......TTTTTTT
TT.,.......T..======bb=====..o......,......o...,TT
TT,....,......,.....~~....,....~~~~~.....,...,..TT
TT............,..,..~~......,.~~~~~~~o...,...T.oTT
TTTTTTTTTT...T...o..~~..T....,~~~~~~~......,....TT
TTTTTTTTTT......TTTT~~..,.....~~~~~~~....,......TT
TTTTTTTTTT......TTTT~~...,..T..~~~~~....T...,...TT
TTTTTTTTTT.....,TTTT~~..,.,.......,.............TT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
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

## Vizuális brief az Art Directornak (`forest` tileset)

Hangulat: zöld félhomály, hűvös árnyékok (kék-lila rámpa), a fénynyalábok foltokban érik a talajt; helyenként halványan
világító gombák utalnak a micéliumra. Moduláris elemek, 32×32-es tile-ok.

**Talaj:** `.` erdei fű/moha (alap + 3 variáns), `,` talajdekor: páfrány, lehullott levél, apró gombacsoport, gyökér (4 variáns, járható).
**Út:** `=` taposott földösvény, terrain-átmenettel a moha felé.
**Víz:** `~` erdei patak (animált, 2–4 kocka), partél-autotile kövekkel; `~` tó ugyanebből a készletből, nádas sarok-variánssal.
**Híd:** `b` rönkhíd, 2 tile hosszú, függőleges patakon vízszintes átkelés.
**Akadályok:** `#` mohos sziklafal (a kriptakapu körül): fal, sarok, perem (B+: a falfelület 48–64 px).
**Fák:** `T` – `tree_oak` és `tree_pine` (B: 78–95 px, 3+ variáns, a törzs 1 tile-on), sűrű tömbökben `forest_wall`; kiemelt `tree_old` (C: 110–127 px): vastag, göcsörtös, mohos törzs, a gyökerek közt halványan világító gombák, széles, lecsüngő lomb.
**Propok (`o`):** mohos kő (2 méret), korhadt tuskó, kidőlt fatörzs (64×32), tövises bokor, gombás tuskó.
**Dekoráció:** fénynyaláb-foltok a talajon (bináris alfa, dither), világító gombacsoport (2 kockás pulzálás), spórapelyhek (opcionális részecske, Lead Programmer).

### Kriptakapu (`crypt_gate`) – vizuális brief az Art Directornak (C-méret)

- **Mi ez:** a Spórakripta bejárata, a falu ősei által emelt boltíves kőkapu a mohos sziklafalban, a `>` nyílás
  (x=39–41, y=0–3, 3 tile széles ösvény) fölött. A slice második kiemelt építménye az Örökmécses után: innen látszik,
  hogy a játékos egy régi, lepecsételt helyre lép be.
- **Elhelyezés:** a `props` bejegyzés cellája **(38,3)**, a bal oldali kapupillér talpa (`o` jel, járhatatlan). A jobb oldali
  pillér a (42,3) `#` cellán áll. Az ív a két pillér között a járható ösvény (39–41) fölött ível át; a karakter alatta
  átsétál (y-sort: a pillérek talppontja y=3 alja, az ív a karakter mögé/elé a talpponthoz képest kerül).
- **Javasolt asset:** `game/assets/props/crypt_gate/crypt_gate.json`, `size` 160×160 (5×5 tile), `footprint` [1, 1],
  **`pivot` a bal pillér talpa** (kb. [16, 156]), így a sprite a cellától jobbra, a nyílás fölé nyúlik.
  `collision.rect` csak a bal pillér töve (kb. [-12, -8, 24, 8]); a jobb pillér ütközését a `#` cella adja.
  > Megjegyzés az LP-nek: a 3. pont szerint a prop cellája a lenyomat helye. Itt a pivot szándékosan nem a cella
  > közepén van, hanem a bal szélén. Ha ez nem fér bele a kirakási szabályba, a `cell` helyett kérünk egy `anchor` mezőt
  > (Átadás a Lead Programmernek, a WD-S nem változtat sémát).
- **Kinézet:** két masszív, faragott kőpillér (~120 px magas), köztük félköríves boltív zárókővel; a zárókövön a kihunyt
  **lámpásjel** (a pecsét) – sötét, repedt, halvány zöld micéliumfonalak kúsznak ki belőle. Az ívet gyökerek és moha
  borítják, a pillérek tövében gombacsoportok. A nyílás belseje sötét (a kriptába vezető lépcső teteje, 2–3 árnyalatnyi
  sötétedés). Statikus (1 kocka); opcionálisan 2 kockás, lassú zöld pulzálás a lámpásjel repedéseiben.
- **Paletta:** hideg mohazöld és szürke kő (az erdő kék-lila árnyékrámpájával), egyetlen meleg folt nincs – a kihunyt
  lámpásjel ellenpontja az Örökmécses meleg fényének. Fény balról-felülről, sel-out körvonal, bináris alfa.

## Változásnapló

- **2026-11-29 – B+ méretrend (TASK-M1-W2, GDD D-017):** a belső fák újrarendezve: tömör sűrűségek (erdőfal) és
  egymástól legalább 1 cellányira álló magányos fák; a korábbi szórt, egymásba csúszó facsoportok megszűntek.
  3 kiemelt öreg fa (`tree_old`) és a kriptakapu (`crypt_gate`, a (38,3) cella `#` → `o`) a `locations.json → props` mezőben.
  Az ösvény, a víz, a hidak, a kijáratok és mind a 8 spawn változatlan.
