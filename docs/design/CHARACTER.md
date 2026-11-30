# Karakter – tervezési javaslat (T4)

> **Tulajdonos:** World Designer (a technikai oldalt a Lead Programmer pontosítja). **Állapot:** tervezési javaslat a CD-nek.
> **Semmit nem rögzít.** A CD a változatok közül választ, a döntést a Technical Writer veszi fel a GDD-be (D-xxx).
> **Keretek:** pillér 1–3, 11, 12; D-004 (anime, nem chibi), D-007/D-017 (64×64-es vászon, ~49 px-es alak), D-008 (4 irány; módosítva: D-036),
> D-013 (valós idejű harc), D-014 (prototípus-halál), D-016 (paletta), D-018 (120 px/s), D-021 (regeneráció), D-023 (egyedül is
> játszható), D-024 – D-029 (B fejlődési változat, 5 hely, gyógyítás képességből, stílus az Örökmécsesnél, egeres célzás),
> D-030 (kötött vándorok, csak ember 5 kultúrával), D-032 (tárgyirány), D-033 (bolt: csak kozmetika + karakterhely), D-034.
> **Kapcsolódó:** `PROGRESSION.md`, `PROGRESSION_TECH.md`, `WORLD_LORE.md` (T1), `ITEMS_ECONOMY.md` (T2), `TECH_ARCHITECTURE.md` (T3).
> A T1 és a T2 pontosítása párhuzamosan folyik: az eltéréseket a 9. pont gyűjti.
> **Utolsó frissítés:** 2026-11-30
> **CD-döntések (2026-11-30):** D-036 (8 irány), D-037 (Vándorrang), D-040 (karakterhely), a többi javaslat irányként (D-043);
> a Q-015 tesztelésre vár (GDD 6.1, TV-001). A döntési tábla: 8. pont.
>
> Minden szám **javaslat**; a végleges értékeket a QA balansztesztje után rögzítjük. Jelölés: **[J]** = új név vagy kánonelem
> (CD-jóváhagyásra vár) · **[K]** = elfogadott kánon.

## 0. Összefoglaló

A karakter **egy ember a kötött vándorok közül [K, D-030]**: a kultúrája csak a megjelenését és az első emlékét adja, statot nem.
A nyers erő a **felszerelésből** jön (Erő, Védelem, Életerő), a **szélesség** a mesteri szintekből, az **identitás** a stílusból.
A javaslat röviden:

| Téma | Javaslat |
|---|---|
| Karakterlétrehozás | 5 kultúra preset-ként, de szabadon keverhető; rétegezett sprite + palettacsere (a T9 validálja) |
| Karakterszint (Q-014) | **Vándorrang [J]** = a mesteri szintek összege; nyers erőt nem ad; mestereket, stílus-előfeltételt, kozmetikát, címet nyit |
| Statok | 3 fő stat a felszerelésből, a másodlagosak jegyekből; nincs pontelosztás, nincs ügyesség/intelligencia |
| Erőforrás (Q-015) | M3-ban **csak cooldown** és **„Fókusz” csak a varázslatokra** (hibrid) összevetése, adatkapcsolóval |
| Halál | Kopás (−10% tartósság) + újraéledés a **kötött mécsesnél**; részleges veszteség csak önkéntes PvP-zónában (T5) – a D-035 szerint PvP-zóna nincs |
| Mozgás (Q-013) | Cél: **8 irányú mozgás és sprite**, a test a célzás felé néz; M3-ban 8 irányú mozgás 4 irányú sprite-tal |
| Alt-karakterek | 4 hely realmenként (bolt: +8); fiókszintű a kozmetika, a bank és a Vándornapló tudása, karakterszintű minden erő |

## 1. Karakterlétrehozás

### 1.1 Az öt kultúra megjelenése (D-030, T1 4.1 A)

Mind ugyanazt a csontvázat és sziluettet használja (D-004, 64×64), a különbség a fejben, a színekben és a kezdő ruhában van.
A bőrtónus és a haj **nem kötött** a kultúrához: a kultúra csak az alapértelmezett ajánlatot adja.

| Kultúra | Testalkat (ajánlás) | Arc | Haj | Bőrtónus | Kezdő ruha (könnyű, Durva) | Hangzás (nevek, T1 8.2) |
|---|---|---|---|---|---|---|
| **Mohaszéli** | karcsú, könnyű | kerek, puha vonások, szeplő | barna, vörösesbarna; fonat, kócos rövid | világos – olíva | mohazöld kámzsás tunika, bőröv, lámpáscsat | rövid, puha (Liss, Edra) |
| **Kalászföldi** | erős, széles váll | szögletes áll, nyílt tekintet | szőke, búzaszín, gesztenye; rövid, copf | világos – napbarnított | vörös-okker mellény, vászoning, kalászhímzés | régies (-vard, -mund) |
| **Révparti** | szikár, inas | keskeny, éles, napszítta | fekete, sóbarna; kendő, rövid hullámos | barna – sötétbarna | kék-fehér csíkos ing, rövid kabát, kötélöv | gyors, pattogó [J] |
| **Lápi** | magas, nyúlánk | hosszúkás, nagy szemek | sötét, zöldes árnyalat; hosszú, nedves fürtök | olíva – halvány hamvas | szürkészöld, rétegzett lepel, gyökérgyöngyök | lágy, hosszú magánhangzók |
| **Hegyi** (dérbérci / hamuhegyi) | zömök, erős | erős orr, mély szemek, hegek | fehér, ezüst, kormos fekete; borotvált, varkocs | sápadt – mély bronz | prémes mellény *vagy* hamuszürke bőrkötény (2 változat) | kemény mássalhangzók |

- A paletta a 71 színű alap (D-016); a bőr- és hajszínek a palettán belüli rámpák. Új rámpát csak az Art Director vehet fel.
- A kultúra **hatása a játékban**: kezdő ruha, egy kulturális emlékfoszlány az első ébredéskor (1.4), két-három egyedi NPC-reakció
  (például Halvard másként köszönti a kalászföldit). **Stat, képesség, régiókötés nincs**: semmi nem zár be (pillér 1).

### 1.2 Mennyi testreszabás – és mennyibe kerül

| Elem | Javasolt választék | Technika | Art-költség |
|---|---|---|---|
| Testalkat | 2 (karcsú / erős), azonos csontváz | külön test-alapréteg | **2×** minden testhez illeszkedő ruharéteg (vagy a ruha rugalmas: 1,2×) |
| Bőrtónus | 8 | palettacsere (shader, index-paletta) | ~0 |
| Haj | 10 forma × 10 szín | külön réteg + palettacsere | 10 réteg × animációk × irányok |
| Arc / szem | 4 arc, 8 szemszín | fejréteg; a 64×64-en az arc ~6×6 px, kevés választék elég | kicsi |
| Kezdő ruha | 5 (+1 hegyi változat) | ruharéteg (a felszerelés rendszere) | ugyanaz, mint egy páncélszett |
| Egyéb | hang (3–4 készlet), alapértelmezett köpenyszín | – | kicsi |

**Pipeline-változatok (röviden, a T9 pontosítja):**

| | **Rétegezett paper doll + palettacsere** (javasolt) | Sült sprite (minden kombináció egy kép) |
|---|---|---|
| Lényeg | test + haj + fej + 6 felszerelés-réteg + fegyver külön sheet, futásidőben egymásra rakva; színek shaderrel | minden megjelenés külön, kész sprite |
| Kombinációk | korlátlan (2 test × 100 haj × 8 bőr × felszerelés) | csak ami elkészült; a felszerelés-megjelenés (T2 2.7) gyakorlatilag lehetetlen |
| PixelLab-kockázat | a rétegeknek képkockára pontosan egymásra kell illeszkedniük; a generált anyagot utómunkával kell igazítani | egyszerűbb generálni, de exponenciálisan sok |
| Költség-nagyság | rétegenként ≈ 6 animáció × 6 kocka × 4 irány ≈ 150 kocka (8 iránnyal ≈ 300) | nem skálázódik |

→ Átadás: Art Director – a rétegezett pipeline próbája PixelLabbal (1 test, 2 haj, 1 ruha, 1 fegyver, `idle` + `walk`) a T9-ben.

### 1.3 Név

- Realmenként egyedi (T3 4.2), 3–16 karakter, betűk (magyar ékezetekkel), legfeljebb egy szóköz vagy kötőjel.
- Tiltott: NPC-, frakció-, Unique- és helynevek (a szójegyzékből), sértő szavak (szűrő + bejelentés).
- **Névváltás:** játékon belül, aranyért (sink), 30 naponta egyszer; a Szerverkrónikában a régi név „korábban:” jelöléssel megmarad
  (pillér 8). Nem bolti termék (D-033).
- Fiók törlésekor a krónikában a név álnevesül (T3 6.).

### 1.4 Kezdő helyzet – az első ébredés (Mohaszél)

A kötött vándor **[K]** Lámpásvölgy Örökmécsesénél ébred (a kezdőpont `P` a mécses előtt van, WORLD 3.). Nem emlékszik, ki volt,
csak egy **emlékfoszlányra [J]** a kultúrájából (egy kép és egy mondat: búzamező, kikötői harang, lápi köd, hegyi szél, mohás kunyhó).

| Lépés | Ki | Mit tanít / ad | Rendszer |
|---|---|---|---|
| 1. Ébredés | Edra | „A láng hívott. Most már hozzá vagy kötve.” – a mécses **kötése** (1. újraéledési pont) | újraéledés, kötés (5.) |
| 2. Fegyverválasztás | Halvard | a falu fegyverládája: 3 kezdő készlet közül választasz (1.5), a többi később ingyen elvihető | D-024: nem zár be |
| 3. Első kör | Halvard | a falu bemutatása, a kripta mint cél | – |
| 4. Kitérés | Liss | telegraph-olvasás, kitérés; utána nyílik az 1. szabad hely | PROGRESSION 2. B |
| 5. Vándornapló | Edra | a napló, amelyben a nyomok gyűlnek (T1 6.1) | felfedezés |

### 1.5 Kezdő felszerelés

| Slot | Mit kap | Megjegyzés |
|---|---|---|
| Fő fegyver + kiegészítő | **választható:** kard + pajzs · íj + tegez · lámpásbot + lámpás (az M3 három iskolája, PROGRESSION 7.) | I. sáv, Durva (90%), 0 jegy |
| Test, láb | a kultúra kezdő ruhája | könnyű; a kozmetikai gyűjteménybe is felkerül |
| Fej, kéz, ékszer | üres | az első dungeonig megszerezhető |
| Táska | 2 gyógyfőzet (ha az erőforrás-teszt mana: + 2 fókuszfőzet), 20 réz | – |

A kezdő készlet **nem kereskedhető**, és nem adható el NPC-nek (különben a kezdő karakterek „aranybányák” lennének – bot-kockázat).

## 2. Karakterszint (Q-014)

**A CD szempontja:** „látsszon a szintjükön a beletett munkájuk”. **A rendszer korlátja:** a mesteri szint nem ad nyers sebzést
(PROGRESSION 3.1), a nyers erő a felszerelésből jön, és a váltás legyen olcsó (C3). A kérdés tehát nem az, hogy *erősebb* legyen-e a
karakter a szinttől, hanem hogy *mit mutasson és mit nyisson* a szint.

### 2.1 Változatok

| | **K-A: Nincs szint** (a PROGRESSION eredeti javaslata) | **K-B: Vándorrang [J] – a mesteri szintek összege** (javasolt, a koordinátor iránya) | K-C: Klasszikus szint 1–50 |
|---|---|---|---|
| Honnan nő | – | minden mesteri szintlépés +1 rang (7 iskola × 10 = **70** a kiadáskor; új iskolával nő a plafon) | minden XP (ölés, küldetés) |
| Mit ad | – | lásd 2.2: hozzáférés, előfeltétel, kozmetika, cím; **nyers erőt nem** | statot (HP, sebzés) és tárgykorlátot |
| Mit mutat | mesteri fák és felszerelés-sáv (inspect) | a név mellett egy szám + a fő iskola jele („**34** · Penge”) | szám |
| „Látszik a munka” | ❌ nem ránézésre | ✅ igen, és pontosan azt méri, amit a játék akar: a tanult szélességet | ✅ igen, de az időt méri, nem a tudást |
| Könnyű váltás (C3) | ✅ | ✅ a második iskola *növeli* a rangot (felzárkózás 2×, PROGRESSION 3.1) | ⚠️ független, de a szinttől függő erő elválasztja az új és régi játékost |
| Pillér 11 (vízszintes) | ✅ | ✅ a plafon felett is nő (új iskolák), erő nélkül | ❌ a max szint után új rendszer kell |
| Alt-karakter | semleges | a karakter munkája látszik; fiókszintű segítség: 7.2 | újra-grind |
| PvP-kép | csak a felszerelés | a rang „tapasztalat”, nem erő → nem félrevezető, ha a UI külön mutatja a felszerelés-sávot | erőkülönbség, alacsony szintű „gank” |
| Kockázat | a játékos nem érzi a haladást | rang-hajsza: „minden iskolát felhúzok, mert kell” → ezért a kapuk alacsonyak (2.2) | ütközik a „nyers erő a felszerelésből” elvvel |

**K-B finomhangolási lehetőségei:**

| Kérdés | Lehetőség | Javaslat |
|---|---|---|
| Képlet | F1: minden mesteri szint összege · F2: a legjobb 3 iskola összege (max 30) | **F1** – ez méri a teljes munkát; a „tisztán egy iskolás” játékost a kapuk alacsony küszöbe védi |
| Mesterségek | beszámít / külön **Mesterrang [J]** | **külön** (különben a crafting kötelezővé válna a rangért, D-023) |
| Felfedezés (stílusok, nyomok) | beszámít / külön | külön: a Vándornapló százaléka (a titok nem lehet rang-hajsza) |
| Szerény erő (K-B+) | rang 0–20 között összesen +10% Életerő, utána semmi | **nem**; ha a CD érezhető erőnövekedést kér, ez a legkisebb, ami még nem töri a PvP-t |

### 2.2 Mit nyit a Vándorrang (K-B) – példák

Elv: **a rang hozzáférést és identitást ad, nem belépőt a fő tartalomhoz.** A régiók nincsenek rangkapuval zárva; a fő történet és
a dungeonök a felszerelés-sávhoz igazodnak (T2 2.2). A régiók *ajánlott rangja* csak tájékoztat.

| Rang | Mit nyit | Típus |
|---|---|---|
| 5 | mécses-utazás a meglátogatott mécsesek között (aranyért, T2 5.2) | kényelem a világban (nem pénzért!) |
| 10 | a régiók **iskolamesterei** fogadnak (T1 3.5): mesteri láncok, kiegészítő-kozmetika | mester |
| 15 | egyes stílusok előfeltétele (pl. *Dérvirrasztó*: rang 15 + Jég 6 + Fény 4) | stílus-előfeltétel |
| 20 | rendházak belső termei (Csendkolostor kertje, Ködkéz alsó szintje): lore, kereskedők, kozmetika | helyszín (opcionális) |
| 25, 35, 50, 70 | címek („Kötött vándor” → „Lángjáró” → „Korszakhordozó” [J]), a névcímke kerete, a mécsesláng színe újraéledéskor | kozmetika, cím (pillér 8) |

**Ajánlott rang a T1 fokozataihoz:** I: 0–10 · II: 10–20 · III: 20–30 · IV: 30–40 · V: 40+. (A T1 3.3 a K-C-hez 1–50-es szintsávot
javasolt; K-B esetén ez a táblázat váltja fel – jelezve a 9. pontban.) (D-037 szerint frissítve, 2026-11-30: a
`WORLD_LORE.md` 5.3 átvette.)

**Javaslat: K-B, F1-képlettel, nyers erő nélkül.** Teljesíti a CD kérését (a munka látszik), és nem töri a „nyers erő a felszerelésből”
elvet. A rang a karakter *tudását* mutatja, a felszerelés-sáv az *erejét*; a UI mindkettőt jelzi (inspect: rang, sáv, a 7 fa).

## 3. Statok – a karakter oldaláról

### 3.1 Mi honnan jön

| Forrás | Erő | Védelem | Életerő (max HP) | Másodlagos | Egyéb |
|---|---|---|---|---|---|
| Alapkarakter | 0 (az „üres kéz” `player.json` értékei) | 0 | **100** (mint ma) | – | 120 px/s (D-018), kitérés |
| **Felszerelés** (sáv × minőség) | fő fegyver (+ kicsi a kiegészítőből) | páncél, pajzs | páncél | jegyekből (T2 2.3) | páncélsúly → kitérés-cd |
| Mesteri szint | – | – | – | – | új képesség, ágválasztás, kis passzív **használat közben** (PROGRESSION 3.1) |
| Stílus | – | – | lehet *ár* (pl. Parázstáncos −15%) | – | szabály + képesség-átalakítás |
| Vándorrang | – | – | – (D-037: statbónusz nincs, a K-B+ kizárva) | – | hozzáférés, kozmetika |
| Étel, főzet, olaj (T2 4.1) | ideiglenes | ideiglenes | ideiglenes | ideiglenes | harcon kívüli regeneráció gyorsítása (étel) |

- **Nincs karakterstat-pontelosztás** (erő/ügyesség/intelligencia nincs, T2 2.2 kérdésének lezárása): a „buildet” a felszerelés és a
  képességválasztás adja, nem egy respecre szoruló pontkészlet.
- Az **Erő minden képességet** szoroz (a szabad helyek mágiáit is) – így a kardos tűzvarázslata sem gyengébb (T2 2.2).
- Mozgási sebességet semmi nem módosít tartósan (D-018: 2 px/tick); ideiglenes képességhatás (Vadonjárás +30%) kivétel, ezt az LP
  pixel-lépésre kerekíti.

### 3.2 Javasolt képletek (kiindulás a QA-hoz)

| Érték | Képlet | Példa |
|---|---|---|
| Max HP | 100 + Életerő | I. sáv, közepes páncél: ≈ 100 + 40 = 140 |
| Sebzés / gyógyítás | képesség alapértéke × (1 + Erő / 100) | Erő 25 → ×1,25 |
| Sebzéscsökkentés | Védelem / (Védelem + 100), plafon 60% | Védelem 50 → 33% |

### 3.3 Mennyi látszik

| Hol | Mit mutat |
|---|---|
| HUD | HP-sáv (+ erőforrás-sáv, ha van), 5 hely cooldownnal, stílusikon |
| Karakterlap (1. fül) | a **3 fő stat** és két származtatott szám: *hatékony HP* és *sebzésszorzó* |
| Karakterlap (2. fül) | másodlagosak (krit, cd-csökkentés, ellenállások), forrás szerint bontva |
| Tárgy-tooltip | összevetés a viselt tárggyal: zöld/piros nyíl a 3 fő statra; a jegyek szövegesen |
| Más játékos (inspect) | Vándorrang, felszerelés-sáv (I–V), aktív stílus, a fák szintje; számszerű statot nem |

Elv: **három szám elég a döntéshez**; a mélység a jegyekben és a képességekben van, nem a statlapon.

## 4. Erőforrás (Q-015)

### 4.1 Változatok

| | **E-A: Csak cooldown** | E-B: Mana minden képességre | **E-C: Hibrid – Fókusz [J] csak a varázslatokra** | E-D: Erőnkénti erőforrás |
|---|---|---|---|---|
| Lényeg | minden képesség saját cd (ma is ez: `CooldownBank`) | egy készlet (100), lassú töltődés, minden képesség költ | fegyverképesség: csak cd; iskolai (mágia) képesség: cd + Fókusz; az alaptámadás találata Fókuszt tölt | Láng (fény, tűz): **Hő** – találatból gyűlik, harcon kívül kihűl · Fonat (természet): **Nedv** – folyamatosan, mozgás közben is töltődik · Dér (jég): **Csend** – akkor gyűlik, ha nem használsz képességet · halandó fegyver: csak cd |
| Harci ritmus | „cd-rotáció”; az alaptámadás töltelék | gazdálkodás, kockázat: kifogysz a boss közepén | a fegyver mindig megy, a mágia döntés; az alaptámadás értelmet kap | erős iskolaidentitás |
| Gyógyítás harcban (D-027) | csak a cd korlátoz | a mana korlátozza a gyógyítás-spamet | a gyógyító varázslat Fókuszba kerül → korlátozott | a fény Hője csak támadásból jön → a gyógyító is harcol |
| Olvashatóság (640×360) | a legjobb | 1 sáv | 1 sáv, csak ha van varázslat | 2–3 sáv (2 szabad hely, 2 erő) – zsúfolt |
| Egyedül (D-023) | ✅ nincs leállás | ⚠️ pihenő harcok között, ha nincs főzet | ✅ a fegyver sosem fogy ki | ✅, de bonyolult |
| Build-szabadság (C2) | ✅ | ⚠️ a kardos+mágia költséges lesz | ✅ ára van a mágiának, de nem tiltó | ⚠️ két erő keverése két sávot hoz |
| Fejlesztés | 0 (kész) | kicsi | kicsi–közepes | közepes–nagy (3 szabály, UI) |

### 4.2 Hatás a gazdaságra (T2)

| | E-A | E-B | E-C | E-D |
|---|---|---|---|---|
| Főzetek (Alkimista) | csak HP-főzet és buff | **nagy kereslet** (fókuszfőzet) – erős tárgy-sink, de „főzet nélkül nem megy” veszély | közepes (mágus-buildeknek) | kicsi, iskolánként eltérő |
| Jegyek (T2 2.3) | cd-csökkentés a csúcsjegy | + „Fókusz-töltődés”, „+max Fókusz” → több jegy, több zaj | + 1 jegy („Fókusz-töltődés”) | erőnként külön jegyek – szétaprózódás |
| Étel (hobbi) | regeneráció | + mana-regeneráció | + Fókusz harcon kívül | erőnkénti |
| Bot-kockázat | – | főzetfarm | kicsi | – |
| D-023 | – | a főzet NPC-tartalék „Rendes” minőségben kötelező | NPC-tartalék elég | – |

Szabály minden változatban: a főzeteknek **közös cooldownjuk** van (javaslat 20 s), hogy a harcot ne a főzetivás döntse el.

### 4.3 M3-tesztterv (adatvezérelten kapcsolható)

- **Kapcsoló:** egy adatfájl (javasolt `game/data/resource_rules.json`, a sémát az LP adja): `mode`: `cooldown_only` / `focus_all` (E-B) /
  `focus_spells` (E-C); Fókusz: `max`, `regen_per_s`, `on_basic_hit`; módonként `cooldown_scale` (a Fókusszal korlátozott
  képességek cd-je rövidebb lehet). Az `abilities.json` `cost` mezője már opcionális (PROGRESSION_TECH 1.2), `cooldown_only` módban
  figyelmen kívül marad. E-D az M3-ban **nem** készül; később stílusszintű kísérlet lehet (pl. a Parázstáncos „Hő”-je).
- **Menet:** ugyanaz a 3 build (kard + Fény, íj + Fény, lámpásbot), ugyanaz a Spóraanya-harc és egy 15 perces erdei szakasz;
  módonként 2 ülés, a sorrend játékosonként felcserélve (A→C és C→A).

| Mérőszám (telemetria) | Mit árul el |
|---|---|
| képességhasználat / perc, a használt helyek száma | kihasználja-e az 5 helyet, vagy „1 gomb” |
| az alaptámadás aránya | E-C-ben értelmet kap-e |
| erőforráshiányos idő %-a | E-B/E-C-ben fojtó-e (cél: < 15%) |
| állás / várakozás harcok között | E-B pihenőkényszere |
| gyógyítás harc közben / perc | korlátozott-e a gyógyítás-spam (D-027) |
| boss-idő (D-020: 60–120 s), halálok | balansz |
| főzethasználat / óra | gazdasági kereslet becslése |

**Kérdőív (1–5 skála + szöveg):** Melyikben érezted, hogy döntéseket hozol? Volt-e, hogy „nem tudtam semmit csinálni”? Érezted-e a
mágiát különlegesnek? Melyikben volt jobb a kardos + varázslat build? Melyiket játszanád 100 órán át?

**Döntési szabály:** ha E-C nem hoz mérhetően több döntést (használt helyek, alaptámadás-arány) és a kérdőív nem jobb, maradjon
**E-A** (olcsóbb, olvashatóbb). E-B csak akkor, ha a játékosok kifejezetten a gazdálkodást kérik.

**Javaslat:** M3-ban **E-A vs. E-C** a fő összevetés, E-B csak kapcsolóként. Az előzetes tippem az E-C (a fegyver mindig megy, a mágia
ára egy döntés, és az Alkimistának is jut szerep), de a teszt dönt.

## 5. Halál és büntetés a teljes játékban

**Lore [K/J]:** a kötött vándort a láng visszahívja (D-030). Ezt nem vesszük el: a halál **nem végleges, és nem vesz el tudást**
(mesteri szint, rang, stílus). A kérdés a kényelmetlenség mértéke.

### 5.1 Közös alap (minden változatban)

- **Kötött mécses [J]:** a vándor a meglátogatott mécsesek közül egyhez *köti* magát (szertartás, ingyen). Halál után ott éled újra;
  dungeonban a bejárat mécsesénél (vagy a T6 ellenőrzőpontjánál).
- **Felélesztés:** egy társ 3 s-os csatornázással felélesztheti a halott vándort 30% HP-val (csoport = előny, nem feltétel, D-023).
- **Halál után** a karakter 10 s-ig „hamvadó” állapotban várhat felélesztésre, utána bármikor kérheti a visszahívást.
- **Soha nem vész el:** XP, mesteri szint, Vándorrang, stílus, Unique (T2 3.3), kötött tárgy.

### 5.2 Változatok

| | **H-A: Csak kopás** (T2 javaslata) | H-B: Kopás + Hamvadtság [J] (ideiglenes gyengülés) | H-C: H-A + részleges veszteség az önkéntes PvP-zónában |
|---|---|---|---|
| PvE-halál | −10% tartósság a viselt tárgyakon | −10% tartósság **és** 3 percig −10% Erő és max HP (legfeljebb 3-szor halmozódik); a kötött mécsesnél imával azonnal eltűnik | mint H-A |
| PvP-halál nyílt PvP-zónában | mint PvE | mint PvE | a **táskában lévő alapanyag** 30–50%-a a földre esik (a győztes vagy bárki felveheti); felszerelés nem (T2 H-B) |
| Lore | a láng visszahív, a testen nyom marad | a visszahívás „éget”: a vándor egy időre halványabb (a T1 2.C-réteghez illik) | a zóna a mécsesek fényén kívül van |
| Gazdaság | stabil javítás-sink | ugyanaz | + alapanyag-sink, kockázat ↔ jobb lelőhely |
| D-023 (egyedül) | ✅ | ⚠️ halálspirál: aki egyedül próbálkozik egy bossal, egyre gyengébb lesz | ✅, ha a PvP-zóna opcionális és jelölt |
| Feszültség | alacsony–közepes | közepes | magas a PvP-zónában, máshol alacsony |
| Kockázat | „mindegy, ha meghalok” | frusztráció, a boss-tanulás büntetése | gyűjtők griefelése → zónajelzés, belépési figyelmeztetés |

**Javaslat: H-A alapnak, H-C csak a kijelölt, önkéntes PvP-zónákban** (a zónák létéről a T5 dönt). A H-B-t nem javaslom: a valós
idejű harcban a halál a *tanulás* része (boss-telegraph), és a gyengülés éppen az egyedül próbálkozót bünteti. A feszültséget
inkább a harc nehézsége adja (a CD végigjátszása 0 halállal: a tartalom volt könnyű, nem a büntetés kevés).

Következmény a világban: Edra mostani sora („büntetés nélküli újraéledés”, WORLD 5.) H-A esetén pontosítandó („a láng visszahív, de a
felszerelésed megviseli az út”) – ez a World Designer feladata a CD döntése után.

## 6. Mozgás és irányok (Q-013)

**A gond:** a célzás egeres, szabad irányú (D-029), a mozgás és a sprite viszont 4 irányú (D-008, `FourDirInput`, nincs átló). (D-036 szerint frissítve, 2026-11-30:
ez a mai kód állapota; a D-008-at a D-036 módosította.)
Ha a játékos átlósan céloz, a karakter oldalra néz, a lövés pedig átlósan megy.

### 6.1 Változatok (a játékos szemszögéből)

| | M-4/4: 4 irányú mozgás + 4 irányú sprite (ma) | **M-8/4: 8 irányú mozgás + 4 irányú sprite** | **M-8/8: 8 irányú mozgás + 8 irányú sprite** |
|---|---|---|---|
| Mozgás érzése | merev; kitérni csak 4 irányba lehet → a talajjelekből nehéz kilépni | szabad, a WASD-kombinációk működnek; átlós kitérés | szabad |
| Célzás ↔ test | a test a legközelebbi 4 irányba fordul; átlós lövésnél „oldalt néz, átlósan lő” | ugyanaz, de a mozgás már nem akadályoz | a test a lövés irányába néz (45°-os pontosság) – olvasható, „anime-akció” érzés |
| PvP-olvashatóság | gyenge (a test nem mutatja a célzást) | gyenge–közepes | **jó**: látszik, hova céloz az ellenfél |
| Art-költség (T9) | 1× | 1× | ~2× (5 egyedi irány + 3 tükrözött; a fegyveres kéz miatt a tükrözés nem mindig jó) |
| Technika (LP) | kész | az átló 120 px/s-nál nem egész px/tick (≈ 1,41) → váltakozó 1–2 px-es lépésminta vagy átlós sebességkorrekció kell (D-018) | mint M-8/4 |

**Kiegészítő szabály a nézési irányhoz** (M-8/4 és M-8/8): harcban (célzás, támadás, képesség) a test a **kurzor** felé néz, a lábak a
mozgás irányába lépnek (hátrálás: a `walk` visszafelé lejátszva); harcon kívül a mozgás irányába néz. Ez a kiting (íj, Hátraugrás-lövés)
alapja.

**Javaslat: cél az M-8/8.** M3-ban **M-8/4** átmenetként (a mozgás és a kitérés javul, a sprite marad), a 8 irányú sprite a PixelLab-
pipeline (T9) után jön. Ez a **D-008 módosítása** („kezdetben 4 irány”), ezért CD-döntés. A technikai és art-költséget a T5/T9 pontosítja.
**Eldöntve: D-036 (2026-11-30):** a végleges cél az M-8/8, az M3-ban a 4 irányú sprite átmeneti; a PixelLab-pipeline a 8 irányra
készül. A 8 irányú mozgás, a célzás és a harcérzet külön tesztje: GDD 6.1, TV-002 – TV-004.

## 7. Több karakter (alt-karakterek)

### 7.1 Karakterhelyek

| Változat | Alap | Bolt (D-033) | Megjegyzés |
|---|---|---|---|
| 2 hely / realm | kevés | +10 | a bolt „nyomást” érez – rossz érzet |
| **4 hely / realm** (javasolt) | elég a kísérletezéshez (a build-váltás amúgy is ingyenes, C3) | +8 (max 12 / realm) | a karakterhely nem ad erőt: minden alt nulláról épít |
| 8 hely / realm | bőkezű | +4 | a mesterség-korlát (T2 4.2: 2 mesterfok) könnyebben megkerülhető |

(D-040 szerint frissítve, 2026-11-30) A fizetős karakterhely **semmilyen gazdasági vagy fejlődési előnyt** nem biztosíthat.
Nyitott: az ingyenes helyek száma (itt 4, az `ITEMS_ECONOMY.md` 6.6-ban 6; T10), és hogy a 7.2 fiókszintű alt-segítsége
(+50% mesteri XP, közös Vándornapló-tudás) összefér-e a D-040-nel (World Designer).

Az alt kevésbé fontos, mint más MMO-kban, mert **egy karakter mindent megtanulhat** (nincs kaszt). Az alt főleg: más kultúra/megjelenés,
más realm, más mesterségpáros, „friss kezdés” élménye.

### 7.2 Mi fiókszintű és mi karakterszintű

| Elem | Szint | Indoklás |
|---|---|---|
| Kozmetikai gyűjtemény (megjelenések, festékek, bolti kozmetika) | **fiók** | T2 2.7; a bolt is fiókhoz köt |
| Raktár (bank) | **fiók + realm** (közös rekesz) + karakterenként saját | kényelmes, de az alapanyag-mozgatás realmon belül marad |
| Vándornapló – a *tudás* (talált nyomok, ismert stílusnevek, recept-ismeret) | **fiók** | az alt nem kezd vakon; a felfedezés élménye a *próba*, nem a keresgélés |
| Stílus – az *elnyerés* (szertartás, próba) | karakter | a stílus a karakter identitása (PROGRESSION 4.); az alt rövidebb lánccal szerezheti: csak az utolsó próba kell |
| Mesteri szintek, Vándorrang | karakter | „a karakter munkája”; fiókszintű segítség: az alt **+50% mesteri XP**-t kap egy iskolában a fiók legjobb szintjéig (a meglévő felzárkózással nem halmozódik) |
| Mesterségek | karakter | a 2 mesterfokos korlát értelme (T2 4.2) |
| Unique | karakter (max 1), az inaktivitás is karakterre (T2 3.3) | parkoltatás ellen |
| Címek, Szerverkrónika-bejegyzések | karakter (a tett a karakteré); a *cím-gyűjtemény* fiókszintű kijelzése nem | pillér 8 |
| Hírnév, frakció-jelvények | karakter | kötött jelvények (T2 5.1) |
| Ház | **fiók, realmenként 1 (D-044, D-045)** (D-045 szerint frissítve, 2026-11-30): a fiók minden karaktere használja; lakótárs nincs | `SOCIAL_HOUSING.md` 2.5; a D-040 (a karakterhely semleges) így teljesül |
| Beállítások (billentyűk, UI) | fiók | Nakama storage (T3 4.1) |

## 8. Döntésre vár (CD)

| # | Kérdés | Lehetőségek | Javaslat | Állapot (2026-11-30) |
|---|---|---|---|---|
| 1 | **Q-014:** globális karakterszint | K-A nincs / **K-B Vándorrang** (mesteri szintek összege) / K-C klasszikus 1–50 | **K-B**, F1-képlet, nyers erő nélkül, a mesterségek külön | **Eldöntve: D-037** (0–70-es Vándorrang, statbónusz nélkül) |
| 2 | Mit nyithat a Vándorrang? | csak kozmetika, cím / + mesterek, stílus-előfeltétel, opcionális helyszínek / + régiókapuk | **a középső**; régiót és fő történetet nem zár | **Eldöntve: D-037** (régiót, történetet és alapvető tartalmat nem zár); a középső lehetőség irányként (D-043) |
| 3 | **Q-015:** M3-teszt | E-A vs. E-C (+ E-B kapcsolóként) / csak E-A | **E-A vs. E-C**, a 4.3 döntési szabállyal | **Tesztelésre vár (M3):** GDD 6.1 TV-001, D-042 |
| 4 | Halálbüntetés a teljes játékban | H-A kopás / H-B + ideiglenes gyengülés / H-C + részleges veszteség PvP-zónában | **H-A**, és H-C csak önkéntes PvP-zónában (T5) | H-A irányként (D-043); a H-C (PvP-zóna) tárgytalan (D-035) |
| 5 | **Q-013:** mozgás és sprite | 4/4 / **8/4** / **8/8** | cél **8/8**, M3-ban **8/4**; a D-008 módosítása | **Eldöntve: D-036** (cél 8/8; M3-ban a 4 irányú sprite átmeneti) |
| 6 | Karakterlétrehozás mélysége és pipeline | sült sprite, kevés választék / **rétegezett paper doll + palettacsere** | rétegezett, 2 testalkat, a T9 PixelLab-próbája után véglegesítve | Irányként (D-043); véglegesítés a T9 próbája után (F-002); a költségbecslés újraszámolása függő (F-001, D-042) |
| 7 | Kezdő fegyver | mindenki karddal kezd / **3 közül választ** (a többi ingyen elvihető) | **választ** | Irányként elfogadva: D-043 |
| 8 | Karakterhelyek és fiókszint | 2 / **4** / 8 hely realmenként; fiókszintű tudás a Vándornaplóban | **4** (+8 a boltban), fiókszintű kozmetika, bank és napló-tudás | Irányként (D-043); **a fizetős hely semleges: D-040**; az ingyenes helyek száma nyitott (4 itt, 6 az `ITEMS_ECONOMY.md` 6.6-ban) |

## 9. Eltérések és jelzések (nem írtam felül semmit)

| # | Mi | Hol | Teendő |
|---|---|---|---|
| 1 | A PROGRESSION 6. pont 6. kérdése még „nincs globális szint”-et javasol | `PROGRESSION.md` | a CD döntése után a TW jelöli „felváltva: CHARACTER.md 2.” |
| 2 | `mastery_scaling.damage_pct_per_level: 2.0` a képességpéldában – ütközik a „mesteri szint nem ad nyers sebzést” elvvel (PROGRESSION 3.1) | `PROGRESSION_TECH.md` 1.2 | LP: a példát cd-/sugár-változatra vagy 0-ra cserélni |
| 3 | A T1 3.3 1–50-es szintsávot javasol a fokozatokhoz; K-B esetén rang 0–70 | `WORLD_LORE.md` 3.3 | a T1 pontosításakor összehangolni (2.2 táblázat) – a D-037 szerint megtörtént (`WORLD_LORE.md` 5.3, 2026-11-30) |
| 4 | A D-008 (4 irány) és a `FourDirInput` (nincs átló) a 6. javaslattal ütközik; a 8 irányú mozgás a D-018 egyenletes 2 px/tick lépését is érinti | GDD, `ARCHITECTURE.md` 7., 9.1 | CD-döntés, utána LP – **Eldöntve: D-036**; az LP-teendő marad |
| 5 | Edra sora „büntetés nélküli újraéledést” ígér | `WORLD.md` 5. | a halálbüntetés döntése után a WD frissíti |
| 6 | A `character` tábla nem tartalmazza: megjelenés (`appearance` JSONB: kultúra, test, bőr, haj, szín, arc, szem, hang), kötött mécses, Hamvadtság/erőforrás-állapot, Vándornapló (fiókszintű) | `TECH_ARCHITECTURE.md` 4.2 | LP (a rang származtatott, nem tárolandó) |
| 7 | A T2 2.2 a karakterstatokat a T4-re hagyta: itt lezárva – nincs pontelosztás | `ITEMS_ECONOMY.md` 2.2 | a T2 pontosításakor hivatkozni |
| 8 | A T2 6. (halál) a T4/T5-re hagyta a döntést: a javaslat egyezik (H-A + H-B a PvP-zónában = itt H-C) | `ITEMS_ECONOMY.md` 6. | nincs ütközés, csak elnevezés |

**Átadások (a CD döntése után):**
- Lead Programmer – `resource_rules.json` séma és kapcsoló (4.3), 8 irányú mozgás pixel-lépése (6.), `character.appearance` és kötött
  mécses az adatmodellben (9/6.), a `mastery_scaling` példa javítása (9/2.).
- Art Director – rétegezett paper-doll próba PixelLabbal (1.2), 8 irányú sprite költségbecslés, felső test / láb szétválasztás
  (célzás közbeni hátrálás) megvalósíthatósága (6.), kultúránkénti színrámpák a palettán belül (1.1).

## 10. Új fogalmak (javaslat – a CD döntése után kerülnek a `WORLD.md` szójegyzékébe)

| Fogalom (HU) | EN-javaslat | Jelentés |
|---|---|---|
| Vándorrang | Wayfarer Rank | A mesteri szintek összege; tudást és hozzáférést mutat, erőt nem (2.) |
| Mesterrang | Craft Rank | A mesterségszintek külön összege (2.1) |
| Fókusz | Focus | A varázslatok erőforrása az E-C/E-B változatban (4.) |
| Hő, Nedv, Csend | Heat, Sap, Hush | Erőnkénti erőforrás-ötletek (E-D, későbbi kísérlet) |
| Kötött mécses | Bound Flame | A mécses, amelyhez a vándor kötötte magát; ott éled újra (5.1) |
| Hamvadtság | Embered | Ideiglenes gyengülés halál után (H-B, nem javasolt) |
| Emlékfoszlány | Memory Shard | A vándor egyetlen emléke az első ébredéskor, kultúránként más (1.4) |
| Mohaszéli, kalászföldi, révparti, lápi, hegyi | Mossmarcher, Sheaflander, Coaster, Fenfolk, Highlander | Az öt játszható emberi kultúra (D-030) |
| Lángjáró, Korszakhordozó | Flamewalker, Agebearer | Vándorrang-címek (példák) |
