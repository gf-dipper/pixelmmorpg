# Harc és PvP – tervezési javaslat (T5)

> **Tulajdonos:** Lead Programmer (játéktervezői rész a World Designer szempontjaival). **Állapot:** tervezési javaslat a CD-nek.
> **Semmit nem rögzít.** A CD a változatok közül választ, a döntést a Technical Writer veszi fel a GDD-be (D-xxx).
> **Keretek:** pillér 8, 9, 12; D-008 (4 irány; módosítva: D-036), D-013 (valós idejű akcióharc, kitérhető telegraph, nincs tab-target), D-018
> (120 px/s), D-020 (boss 60–120 s), D-021/D-027 (gyógyulás), D-023 (segítség előny, nem feltétel), D-025 – D-029, D-030 (Három
> Erő), D-032/D-033 (gazdaság, csak kozmetikai bolt), D-034 / ARCHITECTURE A-010 – A-015 (hálózat, telegraph-szabály).
> **Párdokumentumok:** `PROGRESSION.md` (képességek, buildek), `PROGRESSION_TECH.md` (2.3 `StatusEffects`, 3.2 üzenetek, 4. balansz),
> `TECH_ARCHITECTURE.md` (2.4), `WORLD_LORE.md` (régiók, frakciók), `ITEMS_ECONOMY.md` (3.3, 6. halál és tárgyak).
> **Utolsó frissítés:** 2026-11-30
> **CD-döntések (2026-11-30):** D-036 (8 irány), D-038 (PvP-szabályok), D-039 (támadási jegyek), D-041 (Mélyülő 1–10), a többi
> javaslat irányként (D-043). A D-035 szerint PvP csak párbaj és aréna: az 5. pont PvP-zónás és céhháborús részei elvetve. A
> döntési tábla: 8. pont.
>
> Minden szám **javaslat**, a QA mérése után hangoljuk. Jelölés: **[J]** = új név vagy kánonelem (CD-jóváhagyásra vár).

## 0. Röviden

| Téma | Javaslat |
|---|---|
| Mélység | A nehézség **sűrűségből és kombinációból** nő, nem rövidebb windupból. A telegraph mindig igaz, és egy közös vizuális nyelvet használ. |
| Irányok (Q-013) | **8 irányú mozgás és 8 irányú játékos-sprite** (5 egyedi irány tükrözéssel), a lények 4 irányban. Eldöntve: D-036 (a D-008 módosítva). |
| PvE | 5 ellenfélszerep + elit-módosítók (max. 2) + boss-eszköztár; egyszemélyes változat minden mechanikára; Normál / Hősi / Mélyülő 1–10 (D-041 szerint frissítve, 2026-11-30). |
| Státusz | 8 hatás 4 kategóriában, kemény CC közös csökkenő hatással (DR), PvP-ben ≤ 1,5 s, bossokon „törésmérő”. |
| PvP | **B változat:** párbaj + arénák + önkéntes PvP-zónák + beleegyezéses céhháború. Halál: kopás, PvP-zónában a táska alapanyagának egy része. **D-035: csak párbaj és aréna; D-038: fokozatos bevezetés, aréna-statkiegyenlítés, ≥ 0,45 s PvP-előrejelzés.** |
| Hálózat | Visszatekerés ≤ 150 ms, a kitérés nyer; 8 tervezési szabály a képességekre (6.3). |

## 1. Harci alapelvek

**A CD visszajelzése (M1, Q-012):** „könnyű volt rájönni a támadásokra”, 0 halál. Ez jó jel az olvashatóságra, de a mélység
hiányzik: egy lény egy mintát, egyesével mutat. A cél nem a nehezebben olvasható támadás, hanem **több egyidejű döntés**.

| # | Elv | Mit jelent a gyakorlatban |
|---|---|---|
| E1 | **A telegraph igaz** | Ami villog, az pontosan ott és akkor talál, ahol jelzi (a gyűrű és a hitbox egy adatból, mint ma a `SlamTelegraph`). Nincs csel-windup. |
| E2 | **Egy vizuális nyelv** | Forma = alak (kör, kúp, vonal, roham-csík), szín = veszély (sárga: kitérhető; narancs: nagy sebzés; lila: CC; fehér körvonal: megszakítható). Lásd lent. |
| E3 | **Kitérés mindig van** | Minden nagy sebzésnek van kitérési útja: kisétálás, kitérés i-frame-mel, fedezék vagy megszakítás. A lassítás sosem rövidíti a kitérést. |
| E4 | **Pozíció számít** | Hátba támadás, fedezék a lövedékek elől, folyosó-tartás, a biztonságos zóna olvasása. |
| E5 | **Büntetési ablak** | A nagy támadás utáni recovery (mint a kriptaspórás `STUNNED`-je) a jutalom: itt jön a saját nagy sebzés. |
| E6 | **Mélység = kombináció** | Két egyszerű minta egyszerre (lásd a rétegeket) nehezebb, mint egy bonyolult. |
| E7 | **Windup-padló** | A kitérésre szánt ellenséges windup ≥ 0,35 s (A-015) minden nehézségen. A nehézség nem rövidíti. |

**A mélység rétegei** (a tartalom fokozatosan vezeti be őket, I. fokozat → V.):

| Réteg | Új készség | Első előfordulás (példa) |
|---|---|---|
| L1 | Egy lény, egy minta: olvasd és térj ki | Mohaszél, spórás (M1) |
| L2 | Egy lény 2–3 mintája, távolságfüggő választás | kriptaspórás, Spóraanya (M1) |
| L3 | Vegyes csoport: roham + távolsági egyszerre (prioritás) | Suttogó Rengeteg bővítése |
| L4 | Elit-módosítók: ismert minta új csavarral | II. fokozat |
| L5 | Boss-fázisok, terület-megtagadás, add-ok | dungeon-bossok |
| L6 | Környezet: hideg, hőség, sötétség, szűk folyosó | Dérbérc, Hamuhegység (IV.) |

**Támadási jegyek (PvE-olvashatósági szabály):** egy játékosra egyszerre legfeljebb **2 lény** lehet windupban (a rajzók
kivételek, de ők kis sebzésűek). A többi lény körbeveszi, pozicionál, vár. Így a csoport veszélyes, de olvasható marad.
A szabály adatból hangolható (`attack_tokens_per_target`), a nehézségi fokozat emelheti 3-ra.
(D-039 szerint frissítve, 2026-11-30: a CD a legfeljebb 2 lényes szabályt fogadta el, a rajzók kivételével. A nehézségi
fokozatonkénti 3-ra emelés ezzel ütközik: nyitott, lásd `PROJECT_STATUS.md`.)

## 2. Egeres célzás (D-029) és irányok (Q-013)

**Ütközés-jelzés:** a D-008 („kezdetben 4 irány”) és a mai Input Map (`ARCHITECTURE.md` 7.: „nincs átló”) a 4 irányra épül. Bármely
8 irányú változat a D-008 módosítását igényli (CD).
(D-036 szerint frissítve, 2026-11-30: a CD a D-008-at módosította. Végleges cél az I-C, 8 irányú mozgás és 8 irányú játékoskarakter;
az M3-ban a 4 irányú sprite átmeneti. Az Input Map és a `FourDirInput` a mai kód állapotát írja le.)

### 2.1 Változatok

| | I-A: 4 mozgás + 4 sprite | I-B: 8 mozgás + 4 sprite | **I-C: 8 mozgás + 8 sprite** (javasolt) |
|---|---|---|---|
| Játékérzet | Merev átlós menekülés; a karakter 45°-os célzáskor „oldalra néz” | Átlósan jár, de a sprite oldalt/elöl néz: „holdjárás”-érzet | Természetes kiting és körözés; a sprite a célzás felé néz |
| Egeres célzás illeszkedése | gyenge (90°-os lépcső a nézésben) | közepes | **jó** (45°-os lépcső, max. 22,5° eltérés) |
| Art-költség (relatív, 2.2) | 1,0 | 1,0 | **1,67** (tükrözéssel), 2,67 tükrözés nélkül |
| Technikai hatás | nincs (a mai kód) | átlós mozgás (lásd lent), a sprite kvantálása | ugyanaz, mint az I-B, + 8 irányú `AnimationLibrary` |
| PvP-olvashatóság | a nézés nem árulja el a célzást | részben | **jó**: látszik, merre céloz az ellenfél |

**Átlós mozgás pixel-pontosan (I-B, I-C):** a D-018 szerint 120 px/s = 2 px/tick tengelyen. Átlón a normalizált sebesség tengelyenként
1,414 px/tick, ez nem egész. Javaslat: tengelyenkénti **egész pixeles lépésminta** (Bresenham-szerű akkumulátor: 1 és 2 px
váltakozva), így átlagosan 120 px/s, a pozíció mindig egész, nincs remegés. Ez a `MovementModel` tiszta logikájában tesztelhető.

### 2.2 Art-költség (PixelLab: a 8 irány karakterenként azonos árú, az animáció irányonként fizetős)

Feltételezett játékos-animációkészlet: 6 általános (áll, jár, kitér, castol, sérül, meghal) + 4 fegyvercsalád (penge, tőr, íj, bot)
× 2 támadás = **14 animáció**. Tükrözéssel (balra = jobbra tükrözve) 4 iránynál 3, 8 iránynál 5 egyedi irány kell.

| | Egyedi irány | Animáció × irány | Megjegyzés |
|---|---|---|---|
| 4 irány, tükrözve | 3 | 42 | mai alap |
| **8 irány, tükrözve** | 5 | **70** | a fegyver a tükrözéskor kezet vált – pixel-RPG-kben elfogadott, az Art Director ítéli meg |
| 8 irány, tükrözés nélkül | 8 | 112 | csak ha a kézváltás zavaró |

- A **fegyver-rétegek** (ha a fegyver külön, rárajzolt réteg) ugyanígy szorzódnak: az irányszám a teljes tárgyvizuál költségét is ~1,67×-ra emeli.
- **Lények: 4 irány marad.** Sok van belőlük, a támadásuk irányát a telegraph mutatja. Kivétel: emberszabású elitek és bossok, egyedileg.
- A pontos költséget az Art Director a PixelLab árlistájából számolja (átadás).

### 2.3 Célzás a harcmagban

| Elem | Javaslat |
|---|---|
| Célzási vektor | Az `InputFrame` egy **szögindexet** küld (0–255, 1,4°-os lépés): determinisztikus, kicsi, a szerver ellenőrzi. |
| Rögzítés | A képesség iránya a **cast kezdő tickjén** rögzül (windup alatt nem követi az egeret). PvP-olvashatóság és hálózat miatt. |
| Hitbox | Szabad szögű (elforgatott téglalap / körcikk); a `CombatGeometry` bővül, a négyirányú eset ennek speciális esete marad. |
| Effekt-sprite | **Nem forgatjuk szabad szögben** (a pixel-art elforgatása megtöri a pixel-pontosságot, D-009). 8 (később 16) előre rajzolt szög, a legközelebbit játsszuk le; a hitbox a pontos szöget használja. |
| Sprite-nézés | Harcban (az utolsó 1,5 s-ban castolt vagy célzott) a sprite a kurzor felé néz (kvantálva), mozgás közben is (oldalazás, hátrálás ugyanazzal a járásanimációval); harcon kívül a mozgás irányába. |
| Alaptámadás | Egérrel: a kurzor felé. Billentyűzettel (J): a nézési irányba, mint ma – a 4 irányú játék nem romlik el. |

**Célzási segédek:** kurzor-célkereszt; a képesség **hatósugár-előnézete** gombnyomás tartásakor (talajjel csak a saját kliensen);
opcionális „gyors cast” (azonnali indítás előnézet nélkül). **Nincs célpont-rögzítés** (D-013). **Kontroller később:** két
karos irányítás (jobb kar = célzás); PvE-ben enyhe célzássegítés (±10° a legközelebbi ellenfél felé), **PvP-ben kikapcsolva**.

## 3. PvE-mélység

### 3.1 Ellenfélszerepek

| Szerep | Mit büntet | Telegraph | Ellenjáték | Példák (régió) |
|---|---|---|---|---|
| **Roham** | az egy vonalban állást | roham-csík, 0,6–0,9 s | oldalra lépés, utána büntetési ablak | kriptaspórás (Mohaszél), hamufarkas (Kalászföld) |
| **Távolsági** | az állóháborút, a nyílt teret | lövedék-legyező, célzócsík | fedezék, kitérés a rések felé, rárontás | lidércmoly, kalóz-lövész (Révpart) |
| **Támogató** | ha figyelmen kívül hagyod | gyógyító/erősítő aura, megszakítható cast (fehér körvonal) | **elsőként** megölni vagy megszakítani | gyökeres (gyógyítja a spórásokat) [J], Szürke Fonat-papnő |
| **Tank** | a frontális támadást | lassú, nagy csapás; pajzs elöl | megkerülés, hátba támadás, CC | zátonyrák (Révpart), fagyott lovag (Dérbérc) |
| **Rajzó** | a helyben állást, a tömegben ragadást | kis, rövid windup (≥ 0,35 s), sok egyed | területi képességek, folyosó, kitérés ki a gyűrűből | spórás (M1), sirályraj |

**Csoport-receptek:** egy csoportban legfeljebb 2 szerep domináljon (pl. tank + távolsági: „a tank elől fedezi a lövészt”), és a
régió fokozatával nő a kombináció (I.: 1 szerep, II.: 2, III.+: 3).

### 3.2 Elit-módosítók

Egy elit egy közönséges lény **legfeljebb 2 módosítóval**, jól látható aurával és névvel. A módosítók a Három Erőhöz kötődnek
(D-030), így a lore magyaráz, a szín pedig előre jelez.

| Módosító | Erő | Hatás | Ellenjáték |
|---|---|---|---|
| Parázsnyomos | Láng | égő nyomot hagy, ahol jár (terület-megtagadás) | ne kövesd egy vonalban |
| Lánghívó | Láng | 25% HP alatt 0,8 s telegraph után felrobban | menj ki a körből |
| Fonatkötött | Fonat | halálakor spórafelhő 3 s-ig | ne ott öld meg, ahol állsz |
| Gyökérszívó | Fonat | a közelében lévő lények lassan gyógyulnak | húzd el a csoporttól |
| Dérpáncélos | Dér | elölről −50% sebzés, oldalról/hátulról teljes | pozicionálás |
| Fagyos lehelet | Dér | lassító aura (20%) 2 tile-on | távolság, Láng-képesség kioltja (4.2) |
| Hívó | – | 2 rajzót idéz, 0,6 s megszakítható cast | megszakítás |
| Társas | – | két elit láncolva: ha az egyik meghal, a másik 10 s-ig erősebb | egyszerre fogyaszd őket |

### 3.3 Bossok mechanikai eszköztára

| Eszköz | Leírás | Olvashatósági szabály |
|---|---|---|
| **Fázisok** | HP-küszöbön (pl. 70% és 35%) új minta vagy aréna-változás | fázisváltáskor 1,5 s „szünet” animáció, nincs támadás |
| **Terület-megtagadás** | tartós talajfolt, szűkülő aréna, falak | a tartós folt halványan, de végig látszik; ≥ 30% szabad terület marad |
| **Add-ok** | időszakos kísérők (rajzó, támogató) | az add-hullám előtt hang- és vizuális jel; a támogató add a fő prioritás |
| **Kombinált telegraph** | két minta egymás után vagy egyszerre, eltérő formával | egyszerre max. 2 forma; a második windupja a első aktív fázisa után ≥ 0,35 s |
| **Biztonságos zóna** | „mindent elsöpör, csak a fénykör véd” | a biztonságos zóna is telegraph (fehér), és ≥ 2 s-mal előbb jelenik meg |
| **Megszakítható cast** | fehér körvonalas windup; a Megtörő csapás, Vakító villanás vagy elég sebzés megszakítja | megszakítás nélkül is túlélhető, csak nehezebb |
| **Törésmérő** (4.3) | a CC és a hátba támadás tölti; tele → 2 s büntetési ablak | a mérő a boss HP-sávja alatt |
| **Puha időkorlát** | hard enrage helyett a terület-megtagadás lassan nő | az egyedüli játékos (D-023) is végigér, csak szűkebb téren |

**Példa: Spóraanya 2.0** (a mai két minta megtartásával): 1. fázis: Kalapcsapás + Spóra-sortűz. 2. fázis (70%): 2 spórás
add, Spóraszőnyeg (tartós folt, a kitérés nem véd, ki kell lépni). 3. fázis (35%): kombinált telegraph – a Kalapcsapás gyűrűjén
kívülre sortűz jön, a biztonságos hely a gyűrű széle (a gyűrű előbb jelez). Megszakítható: „Spóraszív-ének” (gyógyítaná a bosst).

### 3.4 Csoportos és egyedüli mód (D-023)

Alapszabály: **minden mechanika egyszemélyes változata ugyanazt a készséget teszteli**, csak kevesebb egyidejű terheléssel.

| Mechanika | Csoportban (2–5 fő) | Egyedül (vagy NPC-társakkal) |
|---|---|---|
| Sebzésmegosztás („álljatok a körbe”) | a sebzés a körben állók között oszlik | egyedül is túlélhető összeg; az NPC-társ beáll |
| Kettős feladat (két kar egyszerre) | ketten egyszerre | ugyanaz egymás után, hosszabb ablakkal |
| Add-ok | létszám szerint | kevesebb add, nem erősebb (PROGRESSION 5.) |
| Boss-windup | alapérték | +20% (pl. 1,0 s → 1,2 s), sosem a padló alá |
| Aggro / „tank” | a boss a legnagyobb fenyegetést üldözi | nincs tank-feltétel; a boss mintái egyedül is kitérhetők |
| Boss HP | `base × f(n)` csökkenő hozammal (TECH 3.4) | `base`; a D-020 célja: 60–120 s egyedül, minden buildnél |

### 3.5 Nehézségi fokozatok (dungeon)

| Fokozat | Mi változik | Mi nem változik | Jutalom |
|---|---|---|---|
| **Normál** | alap | windup-padló, telegraph-nyelv | alap-loot, mesteri XP |
| **Hősi** | +1 elit-módosító a bossokon, sűrűbb csoportok, 3 támadási jegy (a D-039-cel ütközik, nyitott) | a windup nem rövidül | jobb minőségsáv, hírnév-jelvény |
| **Mélyülő 1–10** (heti forgó módosítókkal; D-041 szerint átnevezve, 2026-11-30 – a tartalmát a `CONTENT.md` 3.3-mal össze kell hangolni, nyitott) | 2–3 heti módosító, kombinált telegraph korábban, puha időkorlát szigorúbb | egyedül is teljesíthető (nehéz) | kozmetika, cím, krónika-bejegyzés (pillér 8) |

A nyílt világ fokozatai (I–V) a `WORLD_LORE.md` 3.3 szerint; a fenti hármas az instance-okra vonatkozik.

## 4. Státuszhatások

### 4.1 Hatások

| Hatás | Kategória | Erő | Alapidő | Hatás részletei | Láthatóság |
|---|---|---|---|---|---|
| Lassítás | mozgás (puha) | Dér / halandó | 1–4 s | max. −60% mozgás; **a kitérés hosszát nem csökkenti** | kék árnyalat, ikon |
| Gyökerezés | mozgás (kemény) | Fonat | 1–1,5 s | nem mozoghat, nem térhet ki; támadhat, castolhat | gyökerek a lábon |
| Fagyasztás | cselekvés (kemény) | Dér | 1–1,5 s | se mozgás, se cast; az első találat 50% extra sebzés, és feloldja | jégtömb-overlay |
| Kábítás | cselekvés (kemény) | halandó | 0,5–1 s | se mozgás, se cast, se kitérés | csillagok / lila árnyalat (mint ma) |
| Vakítás | cselekvés (puha) | Láng (fény) | 1 s | megszakítja a windupot; lény: célpontvesztés; játékos: látókör 3 tile-ra szűkül | fényvillanás, sötét képszél |
| Égés | sebzés idővel | Láng | 3–4 s | tick-sebzés; forrásonként 1 példány | lángok, narancs villanás |
| Méreg | sebzés idővel | Fonat | 3–6 s | tick-sebzés + **−30% kapott gyógyítás** | zöld buborék |
| Sebezhetőség | módosító | halandó | 4–6 s | +15% kapott sebzés, nem halmozódik (plafon +20%) | célzójel a fej felett |

### 4.2 Szabályok

| Szabály | Javaslat |
|---|---|
| **Csökkenő hatás (DR)** | a kemény CC (gyökerezés, fagyasztás, kábítás) közös kategória: 100% → 50% → 25% → **immunitás** 8 s-ig; a számláló 15 s CC nélkül nullázódik. PvE-ben a közönséges lényekre nincs DR, az elitekre van. |
| **Időtartam-plafon** | egy kemény CC PvP-ben ≤ 1,5 s; egy célponton 10 s-os ablakban a kemény CC összesen ≤ 3 s (QA-metrika, 7.). |
| **Bossok** | nem kábíthatók és nem fagyaszthatók; a kemény CC a **törésmérőt** tölti (4.3), a lassítás 50%-on hat. |
| **Puha CC** | lassítás: erősebb felülír, időtartam frissül (PROGRESSION_TECH 2.3); vakítás: 3 s-os immunitás utána. |
| **DoT** | forrásonként 1 példány, frissül; max. 3 különböző forrás egy célponton; a tick determinisztikus (akkumulátor, mint a `RegenModel`). |
| **Erők kölcsönhatása** (M4+, opcionális) | Láng ↔ Dér: az égés feloldja a fagyot és a lassítást, a fagy eloltja az égést. Láng → Fonat: az égés elégeti a gyökereket. Egyszerű, lore-szerű, a játékos „rájön”. |
| **Láthatóság** | ikon a HP-sáv fölött (8×8 px, max. 3 látszik, prioritás: kemény CC > DoT > többi); sprite-árnyalat a palettából; az immunitást fehér körvonal jelzi; minden CC-nek saját rövid hangja. 640×360-on tesztelendő (T8). |
| **Kitérés és CC** | a kitérés nem oldja a CC-t; gyökér/fagy/kábítás alatt nincs kitérés, ezért **minden kemény CC telegraphos és kitérhető** (nincs azonnali, jelzés nélküli kemény CC). |

### 4.3 Törésmérő (bossok, elit-tankok)

A kemény CC a bosson nem állít meg semmit, hanem pontot ad (kábítás 1 s = 30 pont, hátba támadás = 5, megszakítás = 40). 100
pontnál a boss **2 s-ig megtörik** (büntetési ablak, +25% kapott sebzés), utána a mérő 30 s-ig lassabban töltődik. Így a CC-s
buildek a bossharcban is értékesek, de a bosst nem lehet „lezárni”.

## 5. PvP

### 5.1 Változatok

| | P-A: Csak szervezett PvP | **P-B: Szervezett + önkéntes zónák** (javasolt) | P-C: Nyílt világ flaggel |
|---|---|---|---|
| Hol | párbaj (beleegyezéssel bárhol, a városon kívül), arénák (1v1, 3v3, Mécsvár), csatamező-instance (10v10) | P-A + **kijelölt PvP-zónák** (régiónként 0–1, pl. a Hamuhegység **Salakmezői** [J]) + **céhháború** beleegyezéssel | mindenhol az I. fokozaton és a városokon kívül, ha mindkét fél flagelt; vad zónában flag nélkül is |
| Tét | nincs veszteség; rangsor, kozmetika, cím | zónában: kopás + a táska alapanyagainak 30%-a (H-B); arénában semmi | H-B vagy H-C (teljes loot) |
| Griefing-kockázat | nincs | alacsony (önkéntes belépés, jelzés) | magas |
| D-023-illeszkedés | teljes | **teljes**, ha a zónák kincse máshol is elérhető | gyenge |
| Szervertörténelem (pillér 8) | arénabajnokok | + céhháborúk, zónauralom | + hírhedt játékosok |
| Fejlesztési költség | közepes (matchmaking, instance) | közepes + zónaszabályok | magas (griefing-eszközök, moderáció) |
| Kockázat | „steril”, a világ nem él | a zóna kiürülhet → vonzó, de nem kötelező jutalom kell | elriasztja a PvE-közönséget |

**Javaslat: P-B, ütemezve.** Az első PvP-mérföldkő a párbaj és az 1v1/3v3 aréna (ezen mérhető a balansz), utána a PvP-zóna, végül
a céhháború (a T7 céhrendszere után). **Ostrom** (céhház vagy erőd elfoglalása) csak a T7 után, külön CD-döntéssel.
(D-035 és D-038 szerint frissítve, 2026-11-30: a fokozatos bevezetés elfogadva, de csak a D-035 keretén belül – párbaj és aréna. A
PvP-zóna és a céhháború elvetve, ezért az 5.2–5.3 és az 5.5 zónás és céhháborús sorai tárgytalanok.)

### 5.2 Tét és jutalom

| Forma | Halál következménye | Jutalom | Mesteri XP |
|---|---|---|---|
| Párbaj | semmi (1 HP-n véget ér, nincs halál) | semmi | nincs |
| Aréna | semmi, nincs kopás | rangsor, szezonális cím és kozmetika, kötött PvP-jelvény | nincs |
| PvP-zóna | kopás (H-A) + a táska alapanyagainak 30%-a kiesik (H-B); **felszerelés és Unique soha** | jobb lelőhelyek, jelvény, zónauralom-bónusz a céhnek | igen, napi plafonnal |
| Céhháború | mint a zónában, de alapanyag-vesztés nélkül | háborús pontok, krónika-bejegyzés, céh-kozmetika | igen, napi plafonnal |

- **D-033:** a PvP-jutalom kozmetika, cím, hírnév vagy kötött jelvény; ha tárgy, akkor **azonos erejű** a PvE-ben szerezhetővel.
- **D-023:** nincs PvP-feltételű képesség, stílus, történet vagy erő. A PvP-zóna gyűjtőanyagai PvE-ben is elérhetők, csak ritkábban.
- **PvE-halál** (minden változatban): H-A (−10% tartósság), a D-014 végleges felülvizsgálata a T4 dolga.

### 5.3 Griefing és a kezdők védelme

| Veszély | Ellenszer |
|---|---|
| Kezdők vadászata | az I. fokozatú régiók, a városok és a mécsesek környéke **mindig** biztonságos; PvP-zónába csak saját szándékkal lehet belépni (figyelmeztető kapu) |
| Belépés-csapda | a belépő 10 s-ig védett, amíg nem támad |
| Hulla-táborozás | újraéledés a választott mécsesnél, 10 s védettség; azonos áldozat 10 percen belüli ismételt megölése 0 jutalom |
| Sorozatgyilkos | a sok gyengébb felszerelésű áldozat után **Vérjel** [J]: a gyilkos látszik a térképen, és a feje jutalmat ér (önszabályozó) |
| Céhháború-kényszer | mindkét céh vezetője elfogad, 24 órás bejelentés, bármelyik fél 7 nap után lezárhatja; a 7 napnál újabb tagok kimaradhatnak |
| Zaklatás | némítás, letiltás, bejelentés; párbajkérés-némítás |

### 5.4 PvP-balansz: közös vagy külön skála

| | Közös számok | **Közös + PvP-réteg** (javasolt) | Teljesen külön PvP-értékek |
|---|---|---|---|
| Működés | ugyanaz PvE-ben és PvP-ben | globális PvP-szorzók (pl. sebzés −20%, gyógyítás −30%, CC-plafon) + képességenként opcionális `pvp_overrides` adatmező | minden képességnek két értéksora |
| Előny | egyszerű, egy élmény | a PvE-hangolás nem töri a PvP-t; kevés kivétel | pontos |
| Hátrány | egyik mód mindig sérül | a játékosnak tudnia kell, hogy a PvP más (UI-jelzés) | kétszeres balansz-munka, zavaros |

- **Rangsorolt arénában stat-normalizálás** (elfogadva: D-038; hogy a szabad arénára is vonatkozik-e, nyitott)**:** minden viselt tárgy azonos minőségi szinten számít, a Nevezetes/Unique képességmódosítók
  kikapcsolva (ITEMS_ECONOMY 3.3). A tudás és a build dönt, nem a felszerelés. A szabad arénában és a zónákban nincs normalizálás.

### 5.5 PvP és szervertörténelem (pillér 8)

A Szerverkrónikába kerül: szezonális arénabajnok (1v1, 3v3), céhháborúk kimenetele, a Salakmezők heti uralma, „elsőként X győzelem”.
A PvP-krónika **külön fejezet**, így a PvE-közönség krónikája nem a PvP-ről szól.

## 6. Hálózati harc a gyakorlatban (A-015)

### 6.1 Mit érez a játékos

Alapadatok: sim 60 Hz, snapshot 20 Hz (átlagos snapshot-köz fele: 25 ms), PvP-interpoláció 100 ms. **Hatásos reakcióablak** (TECH
2.4): windup − (RTT + 25 ms), a 100 ms-os védekezői türelem ehhez adódik. PvP-visszatekerés = min(RTT/2 + 100 ms, 150 ms).

| RTT | Reakcióablak 0,35 s-os windupnál (türelem nélkül / vele) | PvP-visszatekerés | Érzés |
|---|---|---|---|
| 50 ms | 275 / 375 ms | 125 ms | szinte helyi; a „hátam mögött talált el” ritka |
| 100 ms | 225 / 325 ms | 150 ms (plafon) | jó; a védekező néha 1–2 tick késéssel érzi a találatot |
| 150 ms | **175** / 275 ms | 150 ms (plafon), a támadónak 25 ms-ot elé kell céloznia | érezhető; a ≥ 200 ms-os QA-cél **csak a türelemmel** teljesül |
| > 150 ms | nem támogatott versenyszinten; a rangsorolt aréna EU-szerveren, ping kijelzéssel | – | PvE játszható, PvP hátrányos |

**Javaslat:** a 0,35 s-os PvE-padló marad (a türelemmel 150 ms-nél is ≥ 200 ms), de a **PvP-ben kitérésre szánt nagy sebzésű
képesség windupja ≥ 0,45 s** legyen (türelem nélkül is ≥ 200 ms 150 ms-nél). **Elfogadva: D-038**; a mérés: GDD 6.1 TV-005.

### 6.2 Kockázatos képességtípusok

| Típus | Miért kockázatos | Kezelés |
|---|---|---|
| Azonnali teleport (blink) | a többi kliensen a karakter „eltűnik és megjelenik”; a visszatekerés rossz helyre tehet találatot | csak **dash** (folyamatos mozgás ≥ 0,15 s), vagy 0,1 s-os kiindulási/érkezési jel a szervertől; az Árnylépés dash legyen |
| Nagyon gyors windup (< 0,2 s) nagy sebzéssel | 100 ms+ RTT-n kitérhetetlen | **sebzés–windup költségvetés** (6.3, R2) |
| Behúzás, megragadás (pull/grab) | a célpont kliense látványosan visszaugrik (rubberband) | PvP-ben nincs; PvE-ben csak lényeken |
| Nagy hátralökés | pozíció-korrekció a célponton | ≤ 2 tile PvP-ben, és a lökés a szerver-eseménnyel indul |
| Reaktív ablak (Hárítás, 0,4 s) | a védekező későn látja a támadást | ugyanaz a 100 ms-os türelem, mint a kitérésnél |
| Követő célzás windup közben | a támadó kliense mást lát, mint a célpont | az irány a cast kezdő tickjén rögzül (2.3) |
| Szűk kombóablak (< 100 ms) | a jitter elnyeli | kombóablak ≥ 0,2 s, bemenet-puffer 0,15 s |
| Lopakodás | módosított kliens kirajzolja | érdekeltségi szűrés (TECH 6.3) |

### 6.3 Tervezési szabályok a képességekre (CI-ben ellenőrizhetők)

| # | Szabály |
|---|---|
| R1 | Kitérésre szánt ellenséges/PvP-képesség windupja ≥ 0,35 s; PvP-ben a nagy sebzésű (≥ 15% max. HP) ≥ 0,45 s. |
| R2 | **Sebzés–windup költségvetés:** a 0,2 s alatti windupú képesség egy találata ≤ 8% célpont-HP (PvP-szorzó után). |
| R3 | Nincs azonnali teleport; a mozgásképesség dash, ≥ 0,15 s. |
| R4 | Minden kemény CC telegraphos, kitérhető, PvP-ben ≤ 1,5 s, közös DR-rel. |
| R5 | PvP-ben nincs behúzás és megragadás; hátralökés ≤ 2 tile. |
| R6 | A képesség iránya a kezdő tickben rögzül; nincs automatikus célkövetés (D-013). |
| R7 | A lövedék a szerveren repül (nincs visszatekerés); a közelharc és az azonnali sugár visszatekert (≤ 150 ms), a kitérés nyer. |
| R8 | Reaktív képességek (kitérés, Hárítás, Pajzsfal) ugyanazt a 100 ms-os védekezői türelmet kapják. |

## 7. Mérhetőség (QA: `balance_sim`, E2E-bot)

| Eszköz | Mit mér | Bővítés |
|---|---|---|
| `tools/qa/balance_sim.py` | TTK, DPS, túlélés, boss-hossz (ma: M1) | buildek (`tools/qa/builds/*.json`, PROGRESSION_TECH 4.), elit-módosítók, fázisok; **PvP-mátrix**: build × build párbaj analitikusan, reakcióidő-paraméterrel (200/300/400 ms = játékos-tudás) |
| GDScript-szimuláció (`test_balance_builds.gd`) | ugyanaz a valódi harcmaggal | DR, törésmérő, CC-ablak, `pvp_overrides` |
| E2E-bot (`game/tests/e2e/e2e_bot.gd`) | végigjátszás | buildenkénti egyedüli boss-harc; „bot vs. bot” párbaj helyi szerver módban **mesterséges késleltetéssel** (50/100/150 ms); telegraph-találati arány rögzített reakcióidőnél |
| Adatellenőrzés (CI) | sémák, hivatkozások | R1–R5 automatikusan: windup-padló, költségvetés, CC-plafon, tiltott PvP-típusok |

**Elfogadási célok (javaslat):**

| Metrika | Cél |
|---|---|
| Egyedüli boss-harc buildenként | 60–120 s (D-020); egyik build sem > 30%-kal gyorsabb a mediánnál |
| PvP-mátrix | egyik build nyerési aránya sem > 60% a mezőny ellen (azonos reakcióidővel) |
| CC-lefedettség | egy célponton bármely 10 s-ban ≤ 3 s kemény CC |
| Hatásos reakcióablak | ≥ 200 ms 150 ms RTT-n (türelemmel; PvP nagy sebzésnél nélküle is) |
| Telegraph-találati arány | 250 ms-os reakcióidejű bot ≥ 90%-ban kitér a PvE-telegraphok elől Normál fokozaton |
| Olvashatóság | egy játékosra egyszerre ≤ 2 windup (támadási jegy), a rajzók kivételével |

## 8. Döntésre vár (CD)

| # | Kérdés | Javaslat | Állapot (2026-11-30) |
|---|---|---|---|
| 1 | **Q-013:** mozgás és sprite-irányok (a D-008 módosítása) | **8 irányú mozgás + 8 irányú játékos-sprite** tükrözéssel (5 egyedi irány, ~1,67× animációs költség); lények 4 irányban | **Eldöntve: D-036** (a D-008 módosítva; M3-ban a 4 irányú sprite átmeneti); tesztelésre: TV-002, TV-003 |
| 2 | PvP-forma | **P-B**: párbaj + aréna először, utána önkéntes PvP-zóna, végül beleegyezéses céhháború; ostrom csak a T7 után | **Eldöntve: D-038** (fokozatos bevezetés) a **D-035** keretén belül: csak párbaj és aréna; zóna és céhháború elvetve |
| 3 | Halál és tárgyvesztés | PvE és aréna: csak kopás (H-A); PvP-zónában a táska alapanyagainak 30%-a; **felszerelés és Unique soha** | PvE és aréna: H-A irányként (D-043); a PvP-zónás veszteség tárgytalan (D-035); a Unique nem esik ki és nem adható át (D-040) |
| 4 | PvP-balansz | közös számok + globális PvP-réteg + kevés `pvp_overrides`; rangsorolt arénában stat-normalizálás | **Eldöntve: D-038** (aréna-statkiegyenlítés); a közös számok + PvP-réteg irányként (D-043) |
| 5 | Státusz-szabályok | kemény CC közös DR (100/50/25/immun), PvP-plafon 1,5 s, bossokon törésmérő | Irányként elfogadva: D-043 |
| 6 | Nehézség | Normál / Hősi / Mélyülő 1–10; a nehézség sűrűség és kombináció, a windup-padló (0,35 s) sosem csökken | **Eldöntve: D-041** (Normál / Hősi / Mélyülő 1–10); a windup-padló irányként (D-043); tesztelésre: TV-004 |
| 7 | Hálózati képességszabályok | R1–R8 elfogadása (nincs blink, nincs PvP-behúzás, sebzés–windup költségvetés, PvP-windup ≥ 0,45 s nagy sebzésnél) | **Eldöntve: D-038** (PvP ≥ 0,45 s nagy sebzésnél); R1–R8 irányként (D-043); tesztelésre: TV-005 |
| 8 | PvP a szervertörténelemben | külön PvP-fejezet a Szerverkrónikában (arénabajnokok, céhháborúk); a Salakmezők és a Vérjel nevek [J] | Irányként elfogadva: D-043; a Salakmezők és a Vérjel a PvP-zónához kötődött, a D-035 után tárgytalan [ellenőrizendő] |
