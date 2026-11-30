# Felszerelés, crafting és gazdaság – tervezési javaslat (T2)

> **Tulajdonos:** World Designer. **Állapot:** tervezési javaslat a CD-nek. **Semmit nem rögzít.** A CD a változatok közül választ,
> a döntést a Technical Writer veszi fel a GDD-be (D-xxx).
> **Keretek:** pillér 4–8, 11, 12; D-011 (Buy-to-Play), D-014 (prototípus-halál), D-018 (120 px/s), D-023 (segítség előny, nem
> feltétel), D-024 – D-028 (B fejlődési változat, 5 képességhely, stílus az Örökmécsesnél).
> **Párdokumentumok:** `PROGRESSION.md` (2. B, 3.1, 5.), `PROGRESSION_TECH.md` (1.3, 1.6 módosító-lánc). Párhuzamosan készül:
> `WORLD_LORE.md` (T1), `TECH_ARCHITECTURE.md` (T3).
> **Utolsó frissítés:** 2026-11-30
>
> Minden szám **javaslat**; a végleges értékeket a QA balansztesztje után rögzítjük. A lore-nevek (Örökmécses, Spóraanya…) csak
> példák; az új nevek a T1 döntése után véglegesíthetők.

## 1. Összefoglaló és célok

A fegyver dönti el, **hogyan** harcolsz (D-025), a minősége, a „jegyei” és a ritka módosítói pedig azt, **mennyire jól**, és milyen
egyedi csavarral. A nyers erő tehát a felszerelésből jön, de **plafonos**: minden régiósávnak (tier) van egy felső minőségi határa,
így a maximális sáv után a fejlődés oldalirányú lesz (pillér 11): más jegyek, módosítók, kozmetika, Unique tárgyak, nem nagyobb számok.

| # | Cél | Hogyan |
|---|---|---|
| G1 | A loot legyen izgalmas | Ritka **jegyek** és **képességmódosítók** buildet formálnak, nem csak +%-ot adnak (2.4) |
| G2 | A crafting legyen értékes, de ne kötelező (D-023) | NPC-tartalék „Rendes” minőségen; a mesterember jobb minőséget, **választott** jegyet, javítást ad (4.5) |
| G3 | A gazdaság hosszú távon egészséges | Mért pénzkiáramlás (faucet) és -kivonás (sink), tárgykivonás (tartósság, szétszedés, fogyóeszköz) (5.6) |
| G4 | Kevés játékossal is működjön | Szerverszintű kereshető piactábla, vételi és gyártási megbízások, NPC-padlóár (5.4) |
| G5 | A Unique legyen legenda, ne zsarnok | Egyetlen példány, krónikával; „más”, nem „több”; inaktivitásnál visszatér a világba (3.) |
| G6 | Tisztességes üzlet (D-011, pillér 12) | Pénzért csak kiegészítő és fiókhoz kötött kozmetika; semmi kereskedhető (5.8) |
| G7 | Olvasható PvP | A fegyvertípus sziluettje nem rejthető transzmoggal; a módosítók látszanak (2.7) |

**Javaslat egy mondatban:** minőség + 0–2 jegy (hibrid ritkaság), javítható tartósság, vegyes kötődés, Unique inaktivitás után
visszatér, 2 mesterfokú mesterség, városi standok + szerverszintű piactábla, egyetlen kereskedhető pénz, pénzért csak kozmetika és
kiegészítő.

## 2. Tárgyrendszer

### 2.1 Slotok

| Slot | Db | Mit ad | Megjegyzés |
|---|---|---|---|
| **Fő fegyver** | 1 | alaptámadás + 2 képességhely listája (D-025), **Erő** | A fegyvertípus (kard, íj, tűzbot…) határozza meg a képességlistát |
| **Kiegészítő** | 1 | 1 képességhely + kis passzív, kis Erő vagy Védelem | pajzs, második tőr, tegez, fókusz (parázskő, lámpás…) |
| Fej | 1 | Védelem, Életerő | |
| Test | 1 | Védelem, Életerő (a legtöbb) | a láb a testtel egy darab: kevesebb paper-doll réteg a 64×64-es vásznon |
| Kéz | 1 | Védelem, jegy | |
| Láb (lábbeli) | 1 | Védelem, jegy | |
| Nyaklánc | 1 | csak jegyek (nincs Védelem) | az „építkezős” slot |
| Gyűrű | 2 | csak jegyek | |
| *Kozmetikai réteg* | 6 | csak megjelenés | fej, test, kéz, láb, köpeny, fegyver-megjelenés (2.7) |

**Páncélsúly (oldalirányú választás, kaszt nélkül):** könnyű / közepes / nehéz. Viselési követelmény **nincs** (D-024: bárki bármit).

| Súly | Védelem | Ára | Kinek való |
|---|---|---|---|
| Könnyű | 1× | – (kitérés-cooldown −15%) | íjász, tőrös, mágus |
| Közepes | 1,5× | – | általános |
| Nehéz | 2× | kitérés-cooldown +20%, kitérés-távolság −1 tile-negyed | pajzsos frontvonal |

> A mozgási sebességet **nem** módosítjuk tárgyakkal: a D-018 120 px/s = 2 px/tick egyenletes lépésre épül, egy +5% ezt eltörné.

### 2.2 Statok (kevés, érthető)

| Stat | Forrás | Hatás (javaslat) |
|---|---|---|
| **Erő** | fő fegyver (+ kicsi a kiegészítőből) | **Minden** képesség sebzését és gyógyítását szorozza, a szabad helyek mágiáiét is. Így egy kardos is ugyanolyan erővel használja a tűzvarázslatát (C2-cél, PROGRESSION 1.) |
| **Védelem** | páncél, pajzs | a bejövő sebzés %-os csökkentése, csökkenő hozammal (plafon 60%) |
| **Életerő** | páncél | +max HP |
| Másodlagos (csak jegyből, 2.3) | jegyek | kritikus esély, cooldown-csökkentés (plafon 20%), gyógyítás-erő, kitérés-visszatöltés, elemi ellenállás (tűz, jég, fény, spóra), mesteri XP-bónusz |

Karakterstat (erő/ügyesség/intelligencia) **nincs**; ezt a T4 (karakter) véglegesíti.

**Tier (régiósáv):** a tárgy alapértékét a sávja adja (I–V, a T1 régióihoz kötve). Egy sávon belül a minőség legfeljebb **+15%**
eltérést ad, a következő sáv alapja ≈ +25%. Az V. sáv a plafon; afölött csak oldalirányú fejlődés van (pillér 11).

### 2.3 Ritkaság és minőség – változatok

| | R1: Klasszikus színes ritkaság | R2: Minőségsáv + egyedi tulajdonság | R3: Kevés, de erős jegy |
|---|---|---|---|
| Lényeg | szürke/fehér/zöld/kék/lila/narancs, véletlen statok, több = jobb | a statok a tárgytípusból fixek; a minőség (1–5) ±%-ot ad; a Remek kap 1 tulajdonságot | az alaptárgy fix, 0–2 **jegy**, mindegyik érdemi (buildformáló) |
| Példa | „Kék Vaskard: +12 Erő, +3% krit, +8 HP” | „Mesteri Vaskard (110%)” | „Vaskard – *Visszavágó*: a sikeres Hárítás után a következő Kardív +50%” |
| Loot-izgalom | nagyon magas (jackpot) | alacsony | magas (új buildötlet) |
| Crafting-barát | gyenge (a drop vagy a craft mindig jobb) | **nagyon** (a minőség a mesteremberé) | közepes |
| Infláció / vertikális spirál | erős | gyenge | gyenge |
| Szemét-loot | sok | kevés | közepes |
| Balansz | nehéz (sok szám) | könnyű | közepes (jegyenként mérni) |
| 64×64 olvashatóság | a szín a kereten jól látszik | a csillag/keret jól látszik | ikon + név kell |

**Javaslat: R2 + R3 hibrid.** Minden tárgynak van **minősége** (1–5) és **0–2 jegye**. A minőség főleg a craftingból jön, a jegyek
dropból és craftingból is (a craftoló **választhat**, a drop véletlenszerű). A ritkasági szín a jegyek számát és a módosító meglétét
jelzi, nem egy stat-skálát.

| Minőség | Szorzó | Honnan | Jegyek |
|---|---|---|---|
| 1 Durva | 90% | gyenge drop, kezdő craft | 0 |
| 2 Rendes | 100% | **NPC-árus** (D-023), átlagos drop | 0–1 |
| 3 Finom | 105% | jó drop, gyakorlott mesterember | 0–1 |
| 4 Mesteri | 110% | mesterfokú mesterember, ritka drop | 1–2 |
| 5 Remek | 115% | mesterfok + jó alapanyag + műhely | 2, ebből 1 választott |

| Ritkasági jel | Feltétel |
|---|---|
| Közönséges (fehér) | 0 jegy |
| Jeles (kék) | 1–2 jegy |
| Nevezetes (arany) | jegyek + **képességmódosító** (2.4), több példányban létezik |
| Unique (bíbor + egyedi keret) | szerverenként 1 (3.) |

**Jegy-példák** (`affixes.json`, sávonként skálázva):

| Jegy | Slot | Hatás |
|---|---|---|
| Éles | fegyver | +4% krit |
| Gyors kezű | kéz | −6% cooldown |
| Mécsesfényű | nyaklánc | +10% gyógyítás-erő |
| Fürge | láb | −10% kitérés-cooldown |
| Spóraálló | test | +15% spóra-ellenállás |
| Visszavágó | fegyver (kard) | Hárítás után a következő Kardív +50% |
| Tanítvány | gyűrű | +10% mesteri XP (a második build felhúzásához) |

### 2.4 A fegyver mint képességforrás (D-025) és a képességmódosítók

A fegyver négy rétegből áll; mind a `PROGRESSION_TECH` 1.6 szerinti **egyetlen módosító-lánc** „fegyver” forrásába kerül:

| Réteg | Mit ad | Példa |
|---|---|---|
| Fegyvertípus | a képességlista (5–6) és az alaptámadás | kard → Kardív, Pengeroham, Forgószél, Hárítás… |
| Tier + minőség | Erő | V. sáv, Mesteri (110%) |
| Jegyek (0–2) | másodlagos stat vagy kis feltételes hatás | Visszavágó |
| Képességmódosító (csak Nevezetes/Unique) | egy képesség **viselkedését** változtatja | lásd alább |

**Képességmódosítók szintjei** (a D változat izgalma a D költsége nélkül, M3 után):

| Szint | Kör | Példa (lore-nevek csak példák) |
|---|---|---|
| Kicsi | a fegyver egy saját képessége | *Kriptaőr pengéje* (Nevezetes kard): a Pengeroham +1 tile, de cd +1 s |
| Közepes | a fegyver összes képessége vagy egy címke | *Hamuszív tőr*: a tőrképességek égést hagynak (3 s DoT) |
| Nagy (csak Unique) | a **szabad helyek** iskolai képességei is | *Parázsél* (Unique tőr): a tűziskola képességei nem lövedékek, hanem a pengére égnek (`replace_delivery` → melee) |

Szabályok:
- **Minden módosítónak ára van** (mint a stílusoknak, PROGRESSION 2.): +hatás ↔ −valami. A módosító oldalirányú, nem tiszta erősödés.
- Sorrend a láncban: alap → **fegyver** (minőség, jegyek, módosító) → egyéb felszerelés (jegyek) → mesteri szint → stílus. Ütközésnél
  a stílus `override`-ja nyer (a stílus a karakter identitása).
- Ugyanarra a képességre egyszerre **egy** képességmódosító hathat (a fegyveré). Ez megakadályozza a halmozott, kiszámíthatatlan buildet.
- PvP: a módosított képesség telegraph-ja megmarad, csak a színe/effektje jelzi a módosítást (Art Director-feladat).

### 2.5 Tartósság és javítás – változatok

| | T-A: Nincs | **T-B: Javítható** (javasolt) | T-C: Fogyó (a max. tartósság csökken) |
|---|---|---|---|
| Működés | a tárgy örök | 0-nál „megviselt”: −25% stat, nem törik el; javítás aranyért | minden javítás −10% max. tartósság; végül szétszedhető |
| Gold sink | nincs | **állandó, közepes** | erős |
| Tárgy-sink | nincs | gyenge (a szétszedés pótolja) | erős (a crafting örök keresletet kap) |
| Crafting-szerep | gyenge | javítás olcsóbban mesterembernél | nagyon erős |
| Frusztráció | nincs | alacsony | közepes–magas, a Unique-kal ütközik |
| C3 (könnyű váltás) | jó | jó (a nem viselt tárgy nem kopik) | gyengébb (a tartalék-build is fogy) |

Kopás: harcban viselt tárgy lassan (≈ 20 óra aktív harc 100 → 0), halálkor −10% (6.). A **Unique nem kopik**, csak „megviselt” lehet.

### 2.6 Kötődés – változatok

| | K-A: Minden szabad | K-B: Minden felvételkor köt | **K-C: Hibrid** (javasolt) |
|---|---|---|---|
| Gazdaság | a legmélyebb (minden piacon van) | sekély, a piac csak alapanyag | mély, a csúcs-boss-loot mégis „kiérdemelt” |
| RMT/bot-kockázat | magas | alacsony | közepes |
| D-023 (egyedül is) | jó (megveheted) | gyenge | jó |

**K-C szabályai:** alapanyag, craftolt tárgy, közönséges és jeles drop: **szabadon kereskedhető** (viselés sem köt). Nevezetes drop
dungeon-/raidbossból: **felvételkor köt**, de a csoport tagjai között 2 órán át átadható. Unique: lásd 3.4. Kozmetika: **fiókhoz kötött**.

### 2.7 Transzmog és kozmetika

- **Megjelenés-gyűjtemény** (fiókszintű): minden megszerzett tárgy megjelenése felkerül, bármikor alkalmazható **kis aranydíjért**
  (sink). A megjelenések egy része csak kihívásból, felfedezésből, szervertörténelmi eredményből jön (pillér 8): ezek a legértékesebbek.
- **PvP-olvashatóság:** fegyver megjelenése csak **azonos fegyvertípusra** cserélhető (a kard kard marad), a páncélsúly sziluettje
  (könnyű/nehéz) nem rejthető. A Unique megjelenése nem másolható.
- Festékek: craftolt (Alkimista) fogyóeszköz, paletta-szerű színsávok – kis tárgy-sink, a D-016 kiegészítő palettáival összhangban.
- **Art-költség:** a 64×64-es paper-doll rétegek × 4 (vagy 8, Q-013) irány × minden animáció. Javaslat: kevés, de erős sziluettű
  szett; a kiegészítő szín-variánsokkal szaporodjon. → Átadás az Art Directornak (T9).

## 3. Unique tárgyak (pillér 7: szerverenként egyszer)

**Mi egy Unique:** egyetlen példány a szerveren, saját névvel, történettel, egyedi megjelenéssel, egy **nagy** képességmódosítóval
(2.4), és egy **krónikával**: ki szerezte meg elsőként, kik hordozták, mit vittek véghez vele (szervertörténelem, pillér 8). Az
értékei az V. sáv Remek minőségével **egyenlők**, nem nagyobbak: a Unique **más**, nem **több**.

### 3.1 Hogyan szerezhető

| Út | Példa | Kinek kedvez |
|---|---|---|
| Első legyőzés / egyszeri világesemény | az első csapat, amely legyőzi a régió világfőnökét | erős csoportok |
| Rejtett felfedezési lánc (pillér 2–3) | lámpásjelek egy egész régión át, a végén egy kihunyt oltár | felfedezők, egyedül is (D-023) |
| Legendás recept (crafting) | egyszer elkészíthető, a mesterember neve a krónikába kerül | mesteremberek |
| Visszatérő esemény | ha egy Unique visszatért a világba (3.2), új „keresés” indul | mindenki, később csatlakozók is |

Javaslat: minden Unique-nak **egy** rögzített útja legyen, és a három fő típus (harc, felfedezés, crafting) kiegyensúlyozottan
oszoljon el.

### 3.2 Mi történik, ha a tulajdonos kilép vagy ritkán játszik – változatok

| | U-A: Örök birtok | **U-B: Visszatér a világba** (javasolt) | U-C: Szezonális | U-D: PvP-ben elvehető |
|---|---|---|---|---|
| Működés | soha nem vész el | X nap inaktivitás után „elhalványul” és új keresés indul | minden szezon végén (pl. 12 hét) visszatér | a tulajdonos legyőzője megszerzi |
| Új játékos esélye | szinte nulla | van | jó | van, de a legerősebbeké |
| Hordozó érzése | biztonság | biztonság, amíg aktív | „bérlet” | állandó vadászat |
| Szervertörténelem | statikus | **gazdag** (hordozók sora) | gazdag, de ismétlődő | drámai |
| Kockázat | halott tárgyak, a pillér elhal | az inaktivitás mérése | „nem az enyém” érzés | zaklatás, csoportos vadászat, alt-trükkök, RMT |

**U-B részletei (javaslat):**
- Inaktivitás: **45 nap** belépés nélkül (szabadság, betegség miatt bőkezűen). 30 nap után levél és figyelmeztetés.
- A tárgy az Örökmécsesnél (példa) „kihuny”, a világ bejelenti, és új keresés indul (3.1 negyedik sora).
- Az egykori hordozó megtartja a **címet** és egy **statok nélküli kozmetikai árnyékmásolatot** – a munkája nem vész el.
- Önkéntes lemondás bármikor: szertartás, a tárgy azonnal visszatér (a krónikába „átadta a lángot” bejegyzés kerül).
- Opcionális (CD): a hordozó legfeljebb évente egyszer **örökségként** átadhatja egy céhtársának, nyilvános bejegyzéssel. Eladni,
  cserélni, postázni **nem** lehet (RMT ellen).

### 3.3 PvP-veszélyek és ellenszerek

| Veszély | Ellenszer |
|---|---|
| A Unique viselője PvP-ben legyőzhetetlen | értékei = V. sáv Remek; arénában normalizálható (T5) |
| Vadászat a hordozóra | a Unique **soha** nem esik ki halálkor (6.), nem vehető el |
| RMT: valódi pénzért adják el | nem kereskedhető; az örökségátadás évente 1×, naplózva |
| Egy céh összegyűjti az összeset | karakterenként legfeljebb 1 viselt (vagy birtokolt) Unique |
| Alt-karakteren „parkoltatás” | az inaktivitás a **karakterre** vonatkozik, nem a fiókra |

### 3.4 Egészséges-e?

Igen, ha (1) nem ad nyers erőelőnyt, (2) visszakerülhet a világba, (3) nem kereskedhető, (4) a krónika fontosabb, mint a stat.
Ezek nélkül a pillér 7 a pay-to-win és a „korai játékos örök előnye” felé csúszik. Javasolt induló mennyiség: régiónként 2–3 Unique.

## 4. Gyűjtés és crafting

### 4.1 Mesterségek (3 gyűjtő + 5 készítő)

| Mesterség | Típus | Termékek | Kinek dolgozik |
|---|---|---|---|
| Bányász | gyűjtő | érc, kő, drágakő | Kovács, Ékszerész |
| Erdész | gyűjtő | fa, gyanta, kéreg | Fafaragó, Alkimista |
| Füvesember | gyűjtő | gyógyfű, gomba, spóra, rost | Alkimista, Szabó |
| Kovács | készítő | kard, tőr, nehéz és közepes páncél, pajzs, javítókészlet | harcosok |
| Fafaragó | készítő | íj, bot (tűz-, dér-, lámpás-, gyökérbot), tegez, fapajzs | íjászok, mágusok |
| Szabó | készítő | könnyű és közepes páncél (bőr, szövet), táska, köpeny | mindenki |
| Alkimista | készítő | bájital, fegyverolaj (ideiglenes jegy), festék, fókuszkő | mindenki (fogyóeszköz) |
| Ékszerész | készítő | gyűrű, nyaklánc, **jegyvésés** (jegy cseréje egy tárgyon) | a „buildépítők” |

- **Bőr, csont, lény-alapanyag:** a lényekből bárkinek esik, nem kell hozzá mesterség (a loot mindenkié marad).
- **Hobbik** (korlát nélkül, mindenkinek): főzés (étel-buff, harcon kívüli regenerációt gyorsít), halászat. Pihentető tartalom, kis
  gazdasági súllyal.

### 4.2 A korlátozott specializáció formája – változatok

| | **S-A: 2 mesterfok** (javasolt) | S-B: Pontkeret | S-C: 1 fő + 1 mellék |
|---|---|---|---|
| Működés | minden mesterség 1–5. szintig szabad; 6–10. (mesterfok) egyszerre csak **2** készítő mesterségben | pl. 1000 pont a 8 mesterségre, mesterségenként max 500 | 1 fő (1–10), 1 mellék (1–6), gyűjtés szabad |
| Egymásra utaltság | jó | jó, de bonyolult | erős |
| Érthetőség | **nagyon jó** | közepes | jó |
| Váltás (D-024 szelleme) | átképzés: a szint megmarad, csak „szunnyad”; 14 nap cooldown | pontok áthelyezése lassan | drága |

- **Gyűjtés:** korlátlan, mind a 3 gyűjtő mesterség mesterfokig vihető (a gyűjtő ne legyen „második rangú” játékos). Magasabb sávú
  lelőhelyhez szint kell.
- **Altok:** a Buy-to-Play miatt egy fiókon több karakter lehet, így a korlát megkerülhető. Elfogadjuk: a mesterfok elérése
  karakterenként hosszú munka (≈ 40–60 óra), ez maga a korlát.
- Mesterségszint: gyártásból és gyűjtésből nő, ismétlődő, alacsony szintű recepten csökkenő hozammal (makrózás ellen).

### 4.3 Receptek felfedezése

| Forrás | Mit ad | Megjegyzés |
|---|---|---|
| NPC-mester | alaprecept minden sávra, aranyért | gold sink, az alap mindig elérhető |
| Kísérletezés a műhelyben | 3 alapanyag + eszköz → ha létező receptet találsz, megtanulod | „meleg/hideg” visszajelzés; a szerveren **elsőként** felfedezett recept a krónikába kerül |
| Recepttekercs (drop, felfedezés) | Nevezetes tárgyak receptjei | kereskedhető → értékes piaci áru |
| Legendás recept | Unique (3.1) | egyszer használható |

A kísérletezés eredménye wikire kerül, ez rendben van: az **első** felfedezés a jutalom (cím, krónika), utána mindenkié a tudás.

### 4.4 Minőség a craftingban

`minőségpont = mesterségszint×8 + alapanyag-minőség átlaga×6 + műhely (0/5/10) + véletlen (0–10)` → sávra képezve (2.3): < 40 Durva, 40–69 Rendes, 70–94 Finom, 95–114 Mesteri, ≥ 115 Remek (csak mesterfokon). Maximum: 80 + 30 + 10 + 10 = 130.

| Bemenet | Mi befolyásolja | Kinek ad szerepet |
|---|---|---|
| Mesterségszint | a plafon (Remek csak mesterfokon) | mesterember |
| Alapanyag-minőség (1–5) | a gyűjtő szintje és a lelőhely sávja | gyűjtő |
| Műhely | házban/céhházban fejleszthető (pillér 5) | ház-tulajdonos, céh |
| Katalizátor | ritka alapanyag → a mesterember **választja** a jegyet | felfedező, boss-farmer |

A tárgyra a készítő neve kerül („Készítette: Halvard” – példa). Remek tárgyak után hírnév jár (pillér 8).

### 4.5 D-023: NPC-tartalék

| Szolgáltatás | NPC | Játékos-mesterember |
|---|---|---|
| Felszerelés | **Rendes (100%)** minden sávban, 0 jegy, fix ár | Finom–Remek (105–115%), választott jegy, ritka típusok, gyakran olcsóbban |
| Javítás | 100% díj | 60–80% díj (javítókészlet) |
| Jegyvésés | nincs | Ékszerész |
| Alapanyag-felvásárlás | **padlóár** (a piaci átlag ≈ 30%-a) | piaci ár |

- A tartalmat **Rendes** minőségre hangoljuk: minden dungeon, történet és boss teljesíthető NPC-felszereléssel. A mesterember
  +5–15%-ot ad, ez kényelem és büszkeség, nem belépő.
- **Gyártási megbízás:** a városi piactáblán (5.4) bárki feladhat rendelést („Finom tűzbot, 3 nap, 400 arany, alapanyag mellékelve”).
  A mesterember offline is teljesítheti, így kevés játékossal is működik.

## 5. Gazdaság

### 5.1 Pénznem – változatok

| | **P1: Egy kereskedhető pénz + kötött jelvények** (javasolt) | P2: Csak egy pénz | P3: Prémium valuta is |
|---|---|---|---|
| Működés | **arany** (réz/ezüst/arany csak kijelzés); hírnév-jelvények frakcióárusokhoz, kötött | minden aranyból | pénzért vett, aranyra váltható valuta |
| Infláció-kezelés | jó: a csúcs-jutalmak jelvényben, nem aranyban | gyengébb | nehéz |
| Pay-to-win | nincs | nincs | **sérti a D-011-et** – elvetendő |

### 5.2 Pénzbeáramlás és -kivonás

| Beáramlás (faucet) | Súly | Kivonás (sink) | Súly |
|---|---|---|---|
| Küldetés-jutalom | közepes | Javítás (2.5) | **nagy** |
| Lényekből hulló arany | **kicsi** (inkább alapanyag esik) | Piaci listázási díj + eladási adó (5.4) | **nagy** |
| Eladás NPC-nek (szemét, padlóár) | kicsi–közepes | NPC-társ bérlése (D-023) | közepes |
| Napi/heti feladatok | kicsi, plafonos | Ház és céhház: telek, építés, fenntartás (pillér 5, T7) | **nagy** |
| | | Recept NPC-mestertől, utazás (mécsesről mécsesre) | közepes |
| | | Transzmog-díj, festék, cím-plakett | kicsi–közepes |

**Stílus-szertartás (D-028):** ne kerüljön aranyba, mert a kísérletezést (C3) büntetné. Javaslat: egy olcsó, craftolt **áldozati
gyertya** (Alkimista) – tárgy-sink, nem gátló.

Célérték: a kivonás a beáramlás **90–100%-a** hetente, telemetriával mérve (a T3 naplózza).

### 5.3 NPC-árusok

Fix ár, korlátlan készlet, régiónként: Rendes felszerelés, alaprecept, alap-fogyóeszköz, padlóáras felvásárlás. Nem adnak jegyes,
Nevezetes vagy Unique tárgyat. Árak az `economy.json`-ban, régiós szorzóval.

### 5.4 Játékospiac – változatok

| | M-A: Globális aukciósház | M-B: Regionális piacok | M-C: Játékos-standok | **M-D: Hibrid** (javasolt) |
|---|---|---|---|---|
| Működés | egy kereshető felület mindenhonnan | városonként külön piac, szállítás kell | városi standok, ház-bolt, offline NPC-segéd | **standok + szerverszintű kereshető piactábla** |
| Kevés játékossal | **jó** | rossz (üres piacok) | rossz (keresés nehéz) | **jó** (a tábla minden standot mutat) |
| Városi élet, társas érzés | gyenge | jó | **nagyon jó** | jó |
| Árverseny, „1 rézzel olcsóbb” | erős | közepes | gyenge | közepes |
| Bot-arbitrázs | magas | közepes | alacsony | közepes |
| Házak (pillér 5) | nincs kapcsolat | – | erős | erős |

**M-D részletei:**
- A stand a városban bérelhető (heti díj – sink), vagy a saját házban működik (pillér 5). Offline is árul (segéd-NPC).
- **Piactábla** minden városban: a szerver összes standjának kínálata kereshető. **Vásárlás távolról: +5% díj**, személyesen a standnál:
  díj nélkül → érdemes a városba járni, de nem kötelező.
- **Vételi megbízás** (buy order): „vennék 50 vasércet 6 aranyért” – a gyűjtő azonnal eladhat, kevés vevő mellett is.
- **Gyártási megbízás** (4.5).
- Díjak: listázási díj 1% (akkor sem jár vissza, ha a tárgy nem kel el – sink), eladási adó 5% (a T7 céhháza csökkentheti a városában, pl. 4%-ra).

### 5.5 Közvetlen kereskedelem

Cserablak (mindkét fél jóváhagy, a végső állapotot újra mutatja), postai küldés kis díjjal (1–5 tárgy). Új fiók: az első 7 napban
napi aranyküldési plafon (RMT-futár ellen). Kötött tárgy nem cserélhető.

### 5.6 Infláció elleni eszközök

1. **Tárgy-sink a pénz-sink mellett:** tartósság, szétszedés (a tárgy → kevés alapanyag, a tárgy megszűnik), fogyóeszközök (bájital,
   étel, olaj, gyertya), jegyvésés (a régi jegy elvész).
2. **Kevés nyers arany a lényekből;** az érték főleg alapanyagban és tárgyban jön, ezt a játékosok egymás közt cserélik.
3. **Plafonos sávok** (2.2): a régi felszerelés nem lesz azonnal szemét, a sávváltás ritka esemény.
4. **Hangolható díjak** az `economy.json`-ban (adó, listázás, javítás) – nincs kódváltozás, csak adat.
5. **Telemetria:** heti pénzmennyiség/fő, a kivonás és a beáramlás aránya, kulcsáruk árindexe (vasérc, Rendes kard).

### 5.7 Bot és RMT elleni alapelvek

- Szerver-autoritatív minden (tárgy, pénz, gyűjtés, crafting) – T3.
- Gyűjtési lelőhelyek **vándorolnak** a régión belül, és a túlhasznált terület hozama csökken.
- Csökkenő hozam: mesterség-XP és arany ugyanabban a zónában órák óta ismétlődő tevékenységért.
- Nincs prémium valuta, nincs kereskedhető fizetős tárgy → nincs „legális” RMT-csatorna.
- Gyanús, aszimmetrikus cserék naplózása; új fiókok kereskedési plafonja (5.5); a Unique nem kereskedhető.

### 5.8 Buy-to-Play: mit árulhatunk

| Kategória | Javaslat | Indoklás |
|---|---|---|
| Alapjáték, kiegészítők (új régiók) | **igen** | a D-011 lényege |
| Kozmetika (megjelenés, effekt, házdísz) | **igen, fiókhoz kötve, nem kereskedhető** | ha kereskedhető lenne, pénzből aranyat lehetne „venni” |
| Extra karakterhely | **igen** | nem ad erőt (az altokat lásd 4.2) |
| Kényelem (XP-gyorsító, nagyobb táska, gyorsutazás) | **nem** | szürke zóna, időt pénzzé vált = enyhe pay-to-win |
| Erősebb tárgy, Unique, valuta, mesterségszint | **nem** | pillér 12 |

A pontos árazás és a kiegészítő-modell a T10 témája.

## 6. Halál és tárgyak (csak a gazdasági hatás; a döntés a T4/T5-ben)

A D-014 (prototípus: nincs veszteség) érvényes marad, amíg a T4 nem dönt.

| | H-A: Csak kopás | H-B: Kopás + részleges loot PvP-zónában | H-C: Teljes loot a vad PvP-zónában |
|---|---|---|---|
| PvE-halál | −10% tartósság a viselt tárgyakon | ugyanaz | ugyanaz |
| PvP-zónában | ugyanaz | a **táskában lévő alapanyag** 30–50%-a kiesik; a felszerelés nem | táska + viselt felszerelés (Unique és kötött kivételével) |
| Gazdasági hatás | stabil, közepes gold sink (javítás) | alapanyag-sink + kockázat–jutalom (a veszélyes zóna lelőhelyei jobbak) | nagyon erős tárgy-sink, a crafting kereslete örök |
| Kockázat | kevés feszültség | griefing a gyűjtőkre (ellenszer: zónajelzés, választható belépés) | elriasztja a D-023 közönségét, „csak a gankereké” |
| Illeszkedés a D-023-hoz | **teljes** | jó, ha a PvP-zóna opcionális | gyenge |

Gazdasági javaslat: **H-A alapnak**, a H-B csak kijelölt, önkéntes zónákban, ha a T5 akar nyílt PvP-t. A Unique **soha** nem esik ki.

## 7. Adat (vázlat – a Lead Programmer pontosítja)

A meglévő `{"entries": [...]}` formában, `snake_case` azonosítókkal (`PROGRESSION_TECH` 1.1).

| Fájl | Tartalom |
|---|---|
| `game/data/items/weapons.json` | fegyverek és kiegészítők (már tervezve): + `tier`, `base_power`, `weight`, `appearance` |
| `game/data/items/armor.json` | páncél: `slot`, `weight`, `tier`, `defense`, `life` |
| `game/data/items/jewelry.json` | nyaklánc, gyűrű: `tier`, jegyhelyek |
| `game/data/items/materials.json` | alapanyagok: `tier`, `source` (gyűjtő mesterség / lény), `floor_price` |
| `game/data/items/consumables.json` | bájital, étel, olaj, festék, gyertya |
| `game/data/affixes.json` | jegyek: `slots`, `weight` (drop-esély), `modifiers[]` sávonkénti értékkel, `exclusive_group` |
| `game/data/uniques.json` | Unique-definíciók: `acquire`, `modifiers[]`, `appearance`, krónika-sablon (a **példány** a szerver DB-ben él) |
| `game/data/recipes.json` | `profession`, `min_level`, `inputs[]`, `output`, `discovery` (`npc`/`experiment`/`scroll`/`legendary`) |
| `game/data/professions.json` | mesterségek, XP-görbe (`MasteryCurve` újrahasznosítva), mesterfok-korlát |
| `game/data/loot_tables.json` | lény/boss → súlyozott bejegyzések, minőség-eloszlás, jegyszám-eloszlás |
| `game/data/vendors.json` | NPC-árusok kínálata, régiós szorzó |
| `game/data/economy.json` | díjak és adók, tartósság-kopás, javítási ár, inaktivitási napok (Unique) |

**Definíció vs. példány.** Az adatfájl a definíció; a játékos tárgya egy **példány** (szerver DB, T3):

```json
{"uid": "it_8f3a…", "def": "iron_sword", "quality": 4, "quality_mult": 1.10,
 "affixes": [{"id": "riposte", "tier": 2}], "durability": 87, "bound": false,
 "maker": "char_1234", "chronicle": null}
```

Jegy-definíció, a `PROGRESSION_TECH` 1.6 `Modifier`-formájában (új mező nem kell, csak új forrás):

```json
{"id": "riposte", "slots": ["main"], "weapon_types": ["sword"], "weight": 5,
 "modifiers": [{"target": {"ability": "sword_slash"}, "field": "damage", "op": "mul", "value": 1.5,
                "condition": {"after_ability": "sword_parry", "window": 2.0}}]}
```

- **Módosító-lánc:** `AbilityResolver.resolve(def, sources)` forrásai: `base` → `weapon` (Erő × minőség, a fegyver jegyei és
  képességmódosítója) → `gear` (a többi slot jegyei) → `mastery` → `style`. A feloldás felszerelés-cserekor fut, mint ma a loadoutnál.
- **Új igények az LP felé:** feltételes módosító (`condition`, pl. „Hárítás után 2 s-ig”) – ez a mai zárt predikátum-nyelv bővítése;
  stat-réteg (Erő, Védelem, Életerő) a képességeken kívül; a validátor ellenőrizze, hogy egy képességre legfeljebb egy
  képességmódosító hat (2.4).

## 8. Döntésre vár (CD)

| # | Kérdés | Lehetőségek | Javaslat |
|---|---|---|---|
| 1 | Ritkasági modell | R1 színes ritkaság / R2 minőségsáv / R3 kevés erős jegy / **hibrid** | **Hibrid:** minőség (1–5) + 0–2 jegy; képességmódosító csak Nevezetes/Unique tárgyon; sávonkénti plafon |
| 2 | Tartósság | nincs / **javítható** / fogyó | **Javítható** (T-B), a Unique nem kopik |
| 3 | Kötődés | minden szabad / minden köt / **hibrid** | **Hibrid** (K-C): craft és alap-drop szabad, Nevezetes boss-drop köt, kozmetika fiókhoz |
| 4 | Unique, ha a tulajdonos eltűnik | örök / **visszatér** / szezonális / PvP-ben elvehető | **Visszatér** 45 nap után, a hordozó címet és árnyékmásolatot kap; nem kereskedhető |
| 5 | Mesterség-korlát | **2 mesterfok** / pontkeret / 1 fő + 1 mellék | **2 mesterfok**, a gyűjtés korlátlan, átképzés 14 naponta |
| 6 | Játékospiac | aukciósház / regionális / standok / **hibrid** | **Standok + szerverszintű piactábla** (+5% távoli díj), vételi és gyártási megbízással |
| 7 | Pénznem | **1 pénz + kötött jelvények** / csak 1 pénz | **1 kereskedhető arany + kötött hírnév-jelvények**; prémium valuta soha |
| 8 | Mit árul a bolt (B2P) | kiegészítő / kozmetika / karakterhely / kényelem | **Kiegészítő, fiókhoz kötött kozmetika, karakterhely**; kényelem és erő nem |

## 9. Új fogalmak (javaslat – a CD döntése után kerülnek a `WORLD.md` szójegyzékébe)

| Fogalom | Jelentés |
|---|---|
| Sáv (tier, I–V) | A tárgy régióhoz kötött erőszintje, plafonnal. |
| Minőség (Durva, Rendes, Finom, Mesteri, Remek) | 90–115%-os szorzó egy sávon belül. |
| Jegy | Tárgyon lévő kis tulajdonság (affix), 0–2 db. |
| Jeles, Nevezetes, Unique | Ritkasági jelek: jegyes; jegyes + képességmódosító; szerverenként egyetlen. |
| Képességmódosító | Egy képesség viselkedését változtató tárgytulajdonság (2.4). |
| Krónika | A Unique hordozóinak és tetteinek nyilvános története. |
| Mesterfok | A mesterség 6–10. szintje; egyszerre 2 készítő mesterségben. |
| Bányász, Erdész, Füvesember, Kovács, Fafaragó, Szabó, Alkimista, Ékszerész | A javasolt mesterségek. |
| Piactábla | Szerverszintű, kereshető index a városi standok kínálatáról. |
| Áldozati gyertya | Olcsó, craftolt kellék a stílus-szertartáshoz (D-028). |
