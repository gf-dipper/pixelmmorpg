# Suttogó Rengeteg (`whispering_wilds`)

> **Állapot:** Javaslat – CD-jóváhagyásra vár (név és leírás). A térkép és az adatok munkaverzióként használhatók.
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

## ASCII pályaterv (50×35)

Koordináták: x = oszlop (0–49), y = sor (0–34). A térkép tartalma pontosan megegyezik a `game/data/world/maps/whispering_wilds.txt` fájléval.

```
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT###>>>###TTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT###...###TTTTT
TT.,......,....,T.T.~~.TTTTTTT.....,###...###...TT
TT........,......T..~~.TTTTTTT......###===###...TT
TT.,oT.T.T....,.T.T.~~.TTT.T.TT..o......=..,....TT
TT...TTTTT.,,...TT..~~..TTT,T.........o.=..,,...TT
TT,..T.TT......TTTT.~~.TTTTTT.To....E...=..,T.TTTT
TT...TTTTo..,.......~~.TT..TTTT........,=..TTTTTTT
TT.o.TTTT..o....,.,.bb...T..............=.T.TTTTTT
TT...TTT.TT,........~~............E.....=.,TT..TTT
TT....T.............~~T.......E......,T.=.,TTT.TTT
TT......oToTT.T...,.~~.............,....=.......TT
TT...TTT.T..T.,..T..~~....===============.,T....TT
TT....T..T.T,....T..~~.T..=........,.......,....TT
TT.....T.TTTT.......~~....=,.........,......E...TT
TT........,..,...T..~~....=.TTTT......T........,TT
<....,.........,.T..~~..,.=,TT.TTT....T...T.T...TT
<==============,,.,,~~...,=.TTTTTT.,.TTT,.......TT
<.............=.T.,.~~....=.TTTTTT...TTT........TT
TT...T.....,..=.,.,.~~....=.TTT.T....,..........TT
TT,......E.,..=.....~~....=..TT.T.........TT.T..TT
TT...T........=,....~~.,,,=.TT..TT...T....TTTT,TTT
TT.........E..=..E.T~~.E..=..TTT,..o.....,TTTT.TTT
TT..TTTTTT....=.....~~..,.=....,..........TTTTTTTT
TT...T.,TT,,..=.....~~....=........T......TTTTTTTT
TT...TTTTTT...=.....~~.,,.=,.......,.......T.,TTTT
TT.,T..T.TT...======bb=====..o......,......o...,TT
TT,T..T,TT....,.....~~....,.T..~~~~~.....,...,..TT
TT...TTTTTT...,..,..~~.T....,.~~~~~~~o...,.....oTT
TT.T.TTTTTT......oT.~~...T...,~~~~~~~......,....TT
TT..TT..oTT.....TT..~~..,.....~~~~~~~....,......TT
TT..............TTTT~~...,.....~~~~~........,...TT
TTT.....,......,T.TT~~..,.,..T....,.............TT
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
| `S` | `respawn_shrine` | Örökmécses (újraéledési szentély, 2×2) | nem |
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
**Akadályok:** `#` mohos sziklafal (a kriptakapu körül): fal, sarok, perem; a `>` nyílás egy boltíves, gyökerekkel benőtt kőkapu (3 tile széles, felső rétegen az ív).
**Fák:** `T` – 2–3 lombos fafajta (64×64 / 64×96 prop, lomb a felső rétegen), sűrű erdőszegély-tile a pálya szélére (zárt lombtakaró, nem kell egyedi fát rajzolni).
**Propok (`o`):** mohos kő (2 méret), korhadt tuskó, kidőlt fatörzs (64×32), tövises bokor, gombás tuskó.
**Dekoráció:** fénynyaláb-foltok a talajon (bináris alfa, dither), világító gombacsoport (2 kockás pulzálás), spórapelyhek (opcionális részecske, Lead Programmer).
