# Felszerelés, crafting és gazdaság (T2, 2. változat)

> **Tulajdonos:** World Designer. **Állapot:** az irányt a CD elfogadta (**D-032**, **D-033**, 2026-11-30). Ez a változat a CD négy
> pontosítását dolgozza ki: a Unique-visszatérés biztonsága, a valódi gazdasági specializáció, a pénznyelő-rendszer és a fizetős bolt.
> **Jelölések:** **[E]** = elfogadott irány (D-032 / D-033), csak CD-döntéssel változhat. **[J]** = új javaslat: a részletek, a
> számok és a szabályok CD-jóváhagyásra (gazdasági szabály, AGENT_RULES 3.) és QA-balansztesztre várnak.
> **Keretek:** pillér 4–8, 11, 12; D-011, D-014, D-018, D-023 – D-033. **Párdokumentumok:** `PROGRESSION.md`, `PROGRESSION_TECH.md`
> (1.6 módosító-lánc), `TECH_ARCHITECTURE.md` (4.2 adatmodell: `unique_item`, `ledger`, `tx_id`; 6.3 csalás; 6.4 GDPR),
> `WORLD_LORE.md` (6.4 az Elnyelt Korok ereklyéi).
> **Utolsó frissítés:** 2026-11-30
> **CD-döntések (2026-11-30):** D-040 (karakterenként 2, fiókonként 3 mesterfok; a Unique nem adható át; a fizetős karakterhely
> semleges), a többi javaslat irányként (D-043). A döntési tábla: 9. pont.
> **Házak:** (D-044 szerint frissítve, 2026-11-30) a házakról a `SOCIAL_HOUSING.md` (T7) szól: **fiókonként 1 ház**, Vándorkamra → Kunyhó → Ház →
> Udvarház, ingyenes Vándorkamra, a városi műhely azonos alapfunkciója (D-044). Az e dokumentumban szereplő házas számok és a
> műhely-szerszámzat házhoz kötése **[J]**. (D-045 szerint frissítve, 2026-11-30) **Realmenként 1 ház, nincs lakótárs**; a házban
> a Unique **szellemváltozata** állítható ki, a valódi tárgy a hordozónál marad (D-045, 3.3.5).
>
> Minden szám **javaslat**; a végleges értékeket a QA balansztesztje után rögzítjük.

## 0. Mi elfogadott, és mi javaslat?

| Terület | Elfogadott irány [E] | Új javaslat ebben a változatban [J] | Fejezet |
|---|---|---|---|
| Ritkaság | Minőség 1–5 + 0–2 jegy; képességmódosító csak Nevezetes/Unique tárgyon; sávonkénti plafon (D-032) | – (változatlan) | 2.3 |
| Tartósság | Javítható kopás, a Unique nem kopik (D-032) | javítási díjképlet | 2.5, 5.3 |
| Kötődés | Hibrid: craft és alap-drop szabad, Nevezetes boss-drop köt, kozmetika fiókhoz (D-032) | – | 2.6 |
| Unique | Szerverenként 1 példány; az Elnyelt Korok ereklyéi (D-030); inaktivitás után visszatér a világba (D-032) | **aktivitás-definíció, figyelmeztetési lánc, pihentetés, fiókvédelem, karbantartási szabály, visszatérési folyamat, élhatások** | 3.3 |
| Mesterség | 2 mesterfok, a gyűjtés korlátlan (D-032) | **Mesterpecsét (fiókszintű keret), mesterágak, mesterjel és mesterhírnév, megrendeléstábla** | 4.3 |
| Mesterségek hasznossága | – (CD-kérés, 2026-11-30) | **Minden mesterség megéri:** folyamatos kereslet fázisonként, mesterség-mátrix, egyedi termékek, céhszövetségi megbízások, mutatók, új játékos választása | 4.7 |
| Piac | Standok + szerverszintű piactábla (D-032) | díjak pontosítása | 5.8 |
| Pénznem | 1 kereskedhető arany + kötött hírnév-jelvények; prémium valuta soha (D-032, D-033) | – | 5.1 |
| Infláció | Mért beáramlás és kivonás (D-032) | **pénzforgalmi modell, konkrét nyelők számokkal, indikátorok, beavatkozási lépcső, szimuláció** | 5.2–5.6 |
| Fizetős bolt | **Csak kozmetika és karakterhely**, nincs fizetős erő, nincs kényelmi előny, prémium valuta soha (D-033) | tiltólista, véletlen nélküli vásárlás, játékkal szerezhető kozmetika, a karakterhelyek mellékhatásainak kezelése | 6. |
| Ház (T7) (D-044 szerint frissítve, 2026-11-30) | Fiókonként 1 ház, fokozatok, ingyenes Vándorkamra, büntetés nélküli fenntartás, a városi műhely azonos alapfunkciója (D-044) | a fenntartás összegei és a szerszámzat házhoz kötése [J]; a Unique kiállítása: szellemváltozat, realmenként 1 ház, nincs lakótárs (D-045 szerint frissítve, 2026-11-30) (T7 3.5, 4.2, 6., 9., 10.) | 4.5, 5.3, 6.6 |

**Változások az 1. változathoz képest:** a CD által eldöntött kérdések változat-összehasonlító táblázatait egy-egy sorra rövidítettük
(„elfogadva: …, elvetve: …”). A 3.3, 4.3, 4.7, 5.2–5.6 és 6. fejezet új. Az 5.8 (régi bolt-táblázat) helyére a 6. fejezet lépett:
a kiegészítők Buy-to-Play eladása a D-033 szerint a T10 kérdése, nem a bolté.

## 1. Összefoglaló és célok

A fegyver dönti el, **hogyan** harcolsz (D-025), a minősége, a jegyei és a ritka módosítói pedig azt, **mennyire jól**, és milyen
egyedi csavarral. A nyers erő a felszerelésből jön, de **plafonos**: minden régiósávnak felső minőségi határa van, a maximális sáv
után a fejlődés oldalirányú (pillér 11).

| # | Cél | Hogyan |
|---|---|---|
| G1 | A loot legyen izgalmas | Ritka **jegyek** és **képességmódosítók** buildet formálnak (2.3–2.4) |
| G2 | A crafting legyen értékes, de ne kötelező (D-023) | NPC-tartalék „Rendes” minőségen; a mesterember jobb minőséget, választott jegyet, javítást ad (4.6) |
| G3 | **Valódi** gazdasági specializáció, és minden mesterség megéri | Fiókszintű mesterfok-keret, mesterágak, a készítő neve a tárgyon, megrendeléstábla (4.3); folyamatos kereslet és egyedi termék minden mesterségnek (4.7) |
| G4 | A gazdaság hosszú távon egészséges | Mért pénzforgalom, konkrét nyelők, indikátorok, hangolható beavatkozás (5.2–5.6) |
| G5 | Kevés játékossal is működjön | Szerverszintű piactábla, vételi és gyártási megbízások, NPC-padlóár (5.8) |
| G6 | A Unique legyen legenda, ne zsarnok, és a hordozója biztonságban érezze magát | Egy példány, krónika; „más”, nem „több”; átlátható, figyelmeztetéssel és pihentetéssel védett visszatérés (3.) |
| G7 | Tisztességes üzlet (D-011, D-033) | Pénzért csak fiókhoz kötött, nem véletlenszerű kozmetika és karakterhely (6.) |
| G8 | Olvasható PvP | A fegyvertípus sziluettje nem rejthető, a módosítók látszanak, a kozmetika nem utánozhat támadásjelzést (2.7, 6.3) |

## 2. Tárgyrendszer [E]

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

**Páncélsúly (oldalirányú választás, kaszt nélkül):** könnyű (1× Védelem, kitérés-cooldown −15%) / közepes (1,5×) / nehéz (2×,
kitérés-cooldown +20%, kitérés-távolság −1 tile-negyed). Viselési követelmény **nincs** (D-024).

> A mozgási sebességet **nem** módosítjuk tárgyakkal: a D-018 120 px/s = 2 px/tick egyenletes lépésre épül.

### 2.2 Statok

| Stat | Forrás | Hatás (javaslat) |
|---|---|---|
| **Erő** | fő fegyver (+ kicsi a kiegészítőből) | **Minden** képesség sebzését és gyógyítását szorozza, a szabad helyek mágiáiét is |
| **Védelem** | páncél, pajzs | a bejövő sebzés %-os csökkentése, csökkenő hozammal (plafon 60%) |
| **Életerő** | páncél | +max HP |
| Másodlagos (csak jegyből) | jegyek | kritikus esély, cooldown-csökkentés (plafon 20%), gyógyítás-erő, kitérés-visszatöltés, elemi ellenállás, mesteri XP-bónusz |

**Sáv (tier, I–V):** a tárgy alapértékét a sávja adja (a T1 régióihoz kötve). Egy sávon belül a minőség legfeljebb **+15%** eltérést
ad, a következő sáv alapja ≈ +25%. Az V. sáv a plafon.

### 2.3 Ritkaság és minőség (elfogadva: R2 + R3 hibrid; elvetve: klasszikus színes ritkaság)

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

**Jegy-példák** (`affixes.json`, sávonként skálázva): Éles (fegyver, +4% krit), Gyors kezű (kéz, −6% cooldown), Mécsesfényű
(nyaklánc, +10% gyógyítás-erő), Fürge (láb, −10% kitérés-cooldown), Spóraálló (test, +15% spóra-ellenállás), Visszavágó (kard:
Hárítás után a következő Kardív +50%), Tanítvány (gyűrű, +10% mesteri XP).

### 2.4 A fegyver mint képességforrás és a képességmódosítók

| Réteg | Mit ad | Példa |
|---|---|---|
| Fegyvertípus | a képességlista (5–6) és az alaptámadás | kard → Kardív, Pengeroham, Forgószél, Hárítás… |
| Sáv + minőség | Erő | V. sáv, Mesteri (110%) |
| Jegyek (0–2) | másodlagos stat vagy kis feltételes hatás | Visszavágó |
| Képességmódosító (csak Nevezetes/Unique) | egy képesség **viselkedését** változtatja | kicsi: a fegyver egy képessége; közepes: a fegyver összes képessége; nagy (csak Unique): a szabad helyek iskolai képességei is |

Szabályok: minden módosítónak ára van (+hatás ↔ −valami); a lánc sorrendje alap → fegyver → egyéb felszerelés → mesteri szint →
stílus, ütközésnél a stílus `override`-ja nyer; egy képességre egyszerre **egy** képességmódosító hathat; PvP-ben a módosított
képesség támadásjelzése (telegraph) megmarad, csak a színe/effektje jelzi a módosítást.

### 2.5 Tartósság és javítás (elfogadva: javítható kopás; elvetve: nincs kopás, fogyó max. tartósság)

- Harcban viselt tárgy lassan kopik (≈ 20 óra aktív harc 100 → 0), halálkor −10%. 0-nál „megviselt”: −25% stat, nem törik el.
- Javítás aranyért NPC-nél (100%), mesterembernél javítókészlettel olcsóbban (60–80%). A díjképlet az 5.3-ban van.
- A nem viselt tárgy nem kopik (a tartalék build ingyen tartható, PROGRESSION C3). A **Unique nem kopik**, csak „megviselt” lehet.

### 2.6 Kötődés (elfogadva: hibrid K-C)

Alapanyag, craftolt tárgy, közönséges és jeles drop: **szabadon kereskedhető** (viselés sem köt). Nevezetes drop dungeon-/raidbossból:
**felvételkor köt**, de a csoport tagjai között 2 órán át átadható. Unique: lásd 3. Kozmetika (játékbeli és bolti is): **fiókhoz kötött**.

### 2.7 Transzmog és kozmetika

- **Megjelenés-gyűjtemény** (fiókszintű): minden megszerzett tárgy megjelenése felkerül, és kis aranydíjért alkalmazható (5.3).
  A megjelenések egy része csak kihívásból, felfedezésből, szervertörténelmi eredményből jön (pillér 8): ezek a legértékesebbek, és
  **soha nem kerülnek a boltba** (6.5).
- **PvP-olvashatóság:** fegyver megjelenése csak **azonos fegyvertípusra** cserélhető, a páncélsúly sziluettje nem rejthető, a Unique
  megjelenése nem másolható (kivétel: a hordozó saját árnyékmásolata, 3.3.7).
- Festékek: craftolt (Alkimista) és NPC-alapfesték aranyért (5.3), a D-016 kiegészítő palettáival összhangban.
- **Art-költség:** 64×64-es paper-doll rétegek × irányok × animációk. Kevés, de erős sziluettű szett, szín-variánsokkal. → Átadás az
  Art Directornak (T9).

## 3. Unique tárgyak: az Elnyelt Korok ereklyéi

### 3.1 Alapszabályok [E]

Egyetlen példány a szerveren (realmenként), saját névvel, történettel, egyedi megjelenéssel, egy **nagy** képességmódosítóval és
egy **krónikával** (Szerverkrónika, D-030): ki szerezte meg elsőként, kik hordozták, mit vittek véghez vele. Az értékei az V. sáv
Remek minőségével **egyenlők**: a Unique **más**, nem **több**. Nem kereskedhető, halálkor soha nem esik ki, és inaktivitás után
**visszatér a Fonatba** (lore: az ereklye emlék, amelyet a Fonat visszavesz és újra elrejt).

### 3.2 Megszerzés [E]

| Út | Példa | Kinek kedvez |
|---|---|---|
| Első legyőzés / egyszeri világesemény | az első csapat, amely legyőzi a régió világfőnökét | erős csoportok |
| Rejtett felfedezési lánc (`WORLD_LORE` 6.) | lámpásjelek egy egész régión át, a végén egy próba | felfedezők, egyedül is (D-023) |
| Legendás recept (crafting) | egyszer elkészíthető, a mesterember neve a krónikába kerül | mesteremberek |
| **Visszhang-keresés** (3.3.7) | ha egy ereklye visszatért a Fonatba, új keresés indul érte | mindenki, a később csatlakozók is |

Minden Unique-nak **egy** rögzített első útja van; a harc, a felfedezés és a crafting kiegyensúlyozottan oszlik el. Induló
mennyiség: régiónként 2–3 Unique.

### 3.3 A visszatérés biztonsága [J]

Cél: a hordozó **soha ne veszítse el meglepetésként** az ereklyét; a tárgy ne ragadjon be egy elhagyott karakternél; és a szabály
ne legyen kijátszható (bot, fiókfeltörés, altok).

#### 3.3.1 Állapotok

```
            megszerzés                      45 csendes nap / lemondás / törlés
  (keresés) ─────────► HORDOZOTT ◄──────────────────────────────────┐
      ▲                 │    ▲  │                                   │ visszahívás (72 órán belül,
      │      pihentetés │    │  └──────────────► DÉR-CSEND ─────────┘  csak az előző hordozó)
      │                 ▼    │ vége / korai          │ 72 óra letelt
      │              PIHENŐ ──┘                      ▼
      └──────────────────────────────────── VISSZHANG-KERESÉS
```

| Állapot | Hol a tárgy | A hordozó használhatja? | A halványulás-számláló |
|---|---|---|---|
| **Hordozott** | a hordozó karakternél (viselve, táskában vagy a karakter saját bankjában) | igen | fut, ha a nap csendes |
| **Pihenő** | az Örökmécses ereklyetartójában, a hordozó nevére lepecsételve | **nem** | áll |
| **Dér-csend** | a Fonatban (a világon kívül), 72 órán át | nem, de visszahívhatja | – |
| **Visszhang-keresés** | a Fonatban, a keresési lánc végén | – | – |

#### 3.3.2 Mi számít aktivitásnak?

A számláló **csendes napokat** számol a **hordozó karakteren** (nem a fiókon: így egy ereklye nem „parkoltatható” egy altnál).

| Fogalom | Szabály (javaslat) | Indoklás |
|---|---|---|
| **Aktív nap** | A realm egy naptári napján (realm-idő, napforduló 04:00-kor) a hordozó karakter legalább **30 perc aktív játékidőt** tölt **és** végez legalább **egy érdemi tevékenységet** | A puszta bejelentkezés túl könnyen automatizálható; 30 perc egy rövid esti játék |
| Aktív játékidő | A szerver méri: azok a percek, amelyekben volt valódi bemenet (mozgás, harc, interakció). **5 perc bemenet nélkül = AFK**, ez az idő nem számít | A kliens nem tud „aktivitást” jelenteni, csak a szerver számol (A-006) |
| Érdemi tevékenység | harc egy lénnyel, gyűjtés, crafting, küldetéslépés, piaci vétel/eladás, csoportos tartalom, stílus-szertartás | Bármilyen valódi játék elég; nem kell harcolni |
| Robotgyanús nap | Ha a T3 botdetektora (bemenet-időzítés, útvonal-ismétlődés, 24 órás aktivitás-jelzők, `TECH_ARCHITECTURE` 6.3) a napot automatizáltnak jelöli, az **nem aktív nap**, amíg egy moderátor felül nem bírálja | A bot ne tarthassa életben az ereklyét. Önmagában a jelzés **nem** indít visszatérést, csak nem nullázza a számlálót |
| Nullázás | Egyetlen aktív nap **0-ra** állítja a számlálót | Bőkezű: aki 6 hetente egyszer valóban játszik, megtartja |
| Csendes nap | Minden nap, amely nem aktív nap, kivéve a **semleges napokat** (3.3.6) | |

Az alt-karakteren végzett aktivitás **nem** állítja meg a számlálót, de a figyelmeztetések a fiók minden karakterén megjelennek
(3.3.3), így a játékos tudja, hogy az ereklye halványul. (Nyitott kérdés, lásd 9. pont, 2.)

**Számlálási korlát a fiókra:** realmenként és fiókonként legfeljebb **2** hordozott (vagy pihenő) Unique, karakterenként legfeljebb 1.
Ez a karakterhelyek vásárlásával (D-033) nyitható kiskaput is lezárja.

#### 3.3.3 Figyelmeztetési lánc

| Csendes nap | Mi történik | Csatorna |
|---|---|---|
| 1–29 | Semmi látható. A tárgy leírásában (tooltip) a hordozó látja: „Az ereklye nyugodt.” | – |
| **30.** | **1. figyelmeztetés:** „A(z) {ereklye} halványul. 15 nap múlva visszatér a Fonatba. Egy rövid játék elég, hogy megtartsd.” Az ikon halványuló keretet kap | **Játékon belüli levél** a hordozónak + **értesítés a fiók minden karakterén** belépéskor (felugró ablak, egyszer) + **e-mail, ha a hordozó kérte** |
| **40.** | **2. figyelmeztetés:** „5 nap van hátra.” + a pihentetés lehetőségének leírása | ugyanaz |
| **44.** | **3., utolsó figyelmeztetés:** „24 órán belül visszatér a Fonatba.” | ugyanaz; az e-mail tárgysora egyértelmű |
| **45.** | Visszatérés (3.3.7): Dér-csend 72 órára | levél + értesítés + e-mail: „visszahívhatod 72 órán belül” |
| 45 + 72 óra | Visszhang-keresés indul; a világ bejelenti | levél: az előző hordozó jutalmai (cím, árnyékmásolat) |

**E-mail és GDPR:**
- **Opt-in:** a Unique megszerzésekor egy egyszerű kérdés: „Kérsz e-mailt, ha az ereklyéd halványul?” Alapból **nem** jelölt.
  Bármikor kikapcsolható a beállításokban és az e-mail alján egy kattintással.
- **Adattakarékosság:** csak a fiók meglévő e-mail-címét használjuk (`TECH_ARCHITECTURE` 6.4), új adatot nem kérünk. Az e-mail
  szolgáltatási értesítés, nem marketing: nincs benne ajánlat, link a boltra vagy követőpixel. Tartalma: a karakter neve, az ereklye
  neve, a hátralévő napok és a pihentetés lehetősége.
- **Külső szolgáltatás:** az e-mail-küldéshez EU-s levelezőszolgáltató és adatfeldolgozási szerződés kell; ez új külső függőség →
  CD-jóváhagyás (9. pont, 4.). Amíg nincs, csak a játékon belüli csatornák működnek; a szabály e nélkül is biztonságos, mert az
  első figyelmeztetés 15 nappal a visszatérés előtt érkezik.
- Steam-kliensnél (később) a Steam saját értesítési csatornája nem használható erre megbízhatóan, ezért nem építünk rá.

**Idővonal (egy hordozó, aki eltűnik):**

```
 nap 0    ── utolsó aktív nap
 nap 30   ── 1. figyelmeztetés: levél + értesítés (+ e-mail, ha kérte); az ikon halványul
 nap 40   ── 2. figyelmeztetés („5 nap”), a pihentetés ajánlása
 nap 44   ── 3. figyelmeztetés („24 óra”)
 nap 45   ── visszatér a Fonatba → Dér-csend (72 óra): az előző hordozó belépéssel visszahívhatja
 nap 48   ── Visszhang-keresés indul; az előző hordozó fiókja 14 napig nem szerezheti meg újra
 nap 62   ── a keresés mindenki előtt nyitva áll
```

Egy pihentetéssel tervezett távollét: a hordozó a 0. napon 60 napra pihenteti az ereklyét → a 60. napig a számláló áll → a 60.
napon az ereklye visszakerül hozzá „hordozott” állapotba, a számláló 0-ról indul → legkorábban a 90. napon kap figyelmeztetést, a
105. napon tér vissza. **Bejelentett távollét esetén tehát legfeljebb kb. 3,5 hónap telhet el veszteség nélkül.**

#### 3.3.4 Ereklye-pihentetés (szabadság)

| Szabály | Érték (javaslat) | Visszaélés elleni indoklás |
|---|---|---|
| Hol | Az Örökmécsesnél, rövid szertartással (D-028 helyszíne, lore: a láng őrzi az ereklyét) | Csak játékban, belépve: nem lehet kívülről „távirányítani” |
| Időtartam | 7–60 nap egy alkalommal | A 7 napos alsó határ miatt nem lehet napi ki-be kapcsolgatással trükközni |
| Éves keret | **60 nap / gördülő 365 nap**, legfeljebb **2 alkalom** | A pihentetés nem lehet végtelen birtoklás |
| Mit jelent | Az ereklye az ereklyetartóba kerül, **a hordozó nem használhatja**; a számláló áll | Aki pihentet, ne játsszon közben a tárggyal; így nincs értelme visszaélni vele |
| Korai befejezés | Bármikor, az Örökmécsesnél. A fel nem használt napok **elvesznek** az aktuális alkalomból, de az éves keretbe csak a ténylegesen eltelt napok számítanak | Rugalmas, de nem gyűjthető |
| Lejáratkor | Automatikusan „hordozott” lesz, a számláló 0-ról indul, a hordozó levelet kap | Nincs meglepetés |
| Korlát | Nem kezdhető, ha a fiókon az elmúlt 72 órában biztonsági esemény volt (3.3.5) | Feltört fiókkal ne lehessen „elrejteni” a tárgyat |
| Rendkívüli pihentetés | Ügyfélszolgálati kérésre, **indoklás és dokumentum nélkül**, évente egyszer legfeljebb +90 nap, auditnaplóval | Kórház, katonai szolgálat, gyász. **Egészségügyi adatot nem kérünk** (GDPR különleges adatkategória) |

#### 3.3.5 Fiókfeltörés és visszaélés elleni védelem

| Védelem | Szabály |
|---|---|
| Nem mozdítható | A Unique **nem** cserélhető, nem postázható, nem tehető piacra vagy céhbankba, nem dobható el, nem szedhető szét, nem semmisíthető meg. A karakter saját bankjába tehető. (D-044 szerint frissítve, 2026-11-30) (D-045 szerint frissítve, 2026-11-30) **Kiállítás a házban: csak a szellemváltozata** (D-045): statok nélküli, nem használható, nem átadható kiállítási másolat, a valódi tárgy közben a hordozónál marad, és ugyanúgy viselhető és használható; a tárgy tehát nem mozdul, és ez a védelem érintetlen. A fogalom a 3.3.7 statok nélküli **árnyékmásolatához** kapcsolódik; a visszatéréskor a kiállított szellemváltozat az egykori hordozó árnyékmásolataként marad (D-046; `SOCIAL_HOUSING.md` 6., 12.). A céhház trófeatermére ugyanez érvényes (D-046). (D-046 szerint frissítve, 2026-11-30) |
| Egyetlen önkéntes kiút | **Lemondás** az Örökmécsesnél: kétlépcsős megerősítés (beírandó ereklyenév), majd **24 óra visszagondolási idő**, ami alatt a hordozó visszavonhatja. A krónikába „átadta a lángot” bejegyzés kerül |
| Biztonsági zár | Ha a fiókon **72 órán belül** biztonsági esemény volt (új eszközről belépés, jelszó- vagy e-mail-csere, 2FA kikapcsolása), a lemondás, a pihentetés indítása és az örökségátadás (D-040 szerint frissítve, 2026-11-30: örökségátadás nincs, a Unique nem adható át) **le van zárva**. Bekapcsolt 2FA esetén a lemondás 2FA-kódot kér |
| Helyreállítás (rollback-szabály) | Ha egy feltörés vagy támogatási hiba miatt került ki az ereklye, a támogatás **30 napon belül** visszaállíthatja. A visszaállítás **nem** adatbázis-visszagörgetés, hanem egy új, ellentételező átmenet saját `tx_id`-vel (`unique_custody`, 3.3.9). A krónika csak hozzáfűzhető: az eredeti bejegyzés mellé „visszavonva: fiókvédelmi helyreállítás” bejegyzés kerül, és a nyilvános nézet elrejti a visszavont sort |
| Ütközés új hordozóval | Ha a helyreállításkor az ereklye már Dér-csendben van, egyszerűen visszakerül. Ha már új hordozónál van, **nem** vesszük el tőle (ő jóhiszeműen szerezte meg): a károsult a címet, az árnyékmásolatot és egy krónika-bejegyzést kap („elveszítette a sötétben”), és a következő 90 napban egy rá vonatkozó csendes visszatérés esetén elsőbbséget kap. A 72 órás Dér-csend és a 24 órás visszagondolás együtt kb. 4 napot ad arra, hogy ez ritkán forduljon elő |
| Naplózás | Minden állapotváltás `tx_id`-vel, okkóddal (`acquire`, `rest_start`, `rest_end`, `return_inactive`, `renounce`, `recall`, `restore`, `ban_return`), az admin-műveletek külön szerepkörrel és auditnaplóval (`TECH_ARCHITECTURE` 6.1) |

#### 3.3.6 Karbantartás és szerverhiba: a számláló megáll

| Helyzet | Szabály |
|---|---|
| **Semleges nap** | Az a realm-nap, amelyen a realm vagy a belépés **összesen legalább 4 órán át** nem volt elérhető (tervezett karbantartás vagy hiba). Ez a nap nem csendes és nem aktív: a számláló **áll** |
| Hosszabb leállás | Az üzemeltetés egy adatfájlban vagy admin-paranccsal **globális fagyasztást** kapcsolhat be (pl. nagy frissítés, adatközpont-hiba). A fagyasztás alatti napok semlegesek; minden fagyasztás naplózott és a játékban bejelentett |
| Visszatérés időpontja | A visszatérést egy **napi feldolgozás** végzi (pl. 05:00 realm-idő). Karbantartás alatt nem fut, utána pótolja. A feldolgozás idempotens: a `tx_id` = (realm, ereklye, hordozó, nap) kivonata, ismételt futás nem okoz kettős visszatérést |
| Teljes adatbázis-visszaállítás (katasztrófa, PITR) | Az ereklyék állapota a mentés pillanatára áll vissza; a visszaállítás és a mentés közötti napok semlegesek. Ha ebben az ablakban valaki jóhiszeműen szerzett meg egy ereklyét, és ez elveszett, kézi kártalanítás (cím + krónika-bejegyzés), a duplikáció lehetetlen (`unique_item` elsődleges kulcs) |
| Kliens- vagy belépési hiba csak egy játékosnál | Nem automatikus; ügyfélszolgálati kérésre a támogatás legfeljebb 7 semleges napot adhat, auditnaplóval |

#### 3.3.7 A visszatérés folyamata

1. **Dér-csend (72 óra).** A napi feldolgozás egy tranzakcióban: az ereklye állapota `returning`, a tárgy kikerül a karakter
   felszereléséből (a build automatikusan a 2. mentett összeállításra vagy fegyver nélküli alapállapotra vált), krónika-bejegyzés:
   „A(z) {ereklye} visszatért a Fonatba, miután {hordozó} {N} napig hordozta.” Az előző hordozó levelet és értesítést kap.
2. **Visszahívás.** A 72 órán belül az előző hordozó egy aktív nappal (vagy közvetlenül az Örökmécsesnél) visszahívhatja.
   Krónika-bejegyzés: „{hordozó} visszahívta.” Ez nem számít új megszerzésnek, a krónika folytatódik.
3. **Visszhang-keresés.** 72 óra után a világ bejelenti („A Fonat suttog: a(z) {ereklye} újra a világban van”), és megnyílik egy
   keresési lánc. Ez az eredeti lánc **rövidebb változata** (az eredeti hosszának kb. 30–50%-a), a nyomok egy **nagyobb készletből
   sorsolt** helyeken jelennek meg (pl. 8 lehetséges helyből 3), így a wiki segít, de nem teszi azonnalivá. Az előző hordozó
   fiókja 14 napig nem szerezheti meg újra.
4. **Ugyanaz a tárgy marad.** Ugyanaz a példány-azonosító, ugyanaz a krónika, ugyanaz a név és módosító. A „megviselt” állapot
   visszatéréskor törlődik. A micélium-emlék (`WORLD_LORE` 6.4) minden új hordozónak újra lejátszódik, és egy új sorral bővül:
   az előző hordozó nevével („Emlékszem a kezére…”).
5. **Az előző hordozó jutalmai** (megmaradnak, nem vehetők el): egy cím („a(z) {ereklye} egykori hordozója”), egy **statok
   nélküli árnyékmásolat** a megjelenés-gyűjteményben (halványabb, áttetsző effekttel; PvP-ben nem téveszthető össze az eredetivel),
   és a neve a krónikában. A munkája tehát nem vész el.

#### 3.3.8 Élhatások

| Eset | Szabály (javaslat) |
|---|---|
| **Karakter törlése** | A törlés előtt a kliens figyelmeztet („ennél a karakternél van a(z) {ereklye}”). A törlés 7 napig visszavonható (puha törlés); ez alatt az ereklye **pihenő** állapotban van, a pihentetési keretbe nem számít bele. Ha a törlés véglegessé válik: Dér-csend **visszahívás nélkül**, krónika: „{hordozó} útja véget ért” |
| **Fiók törlése (GDPR)** | Mint fent; a krónikában a név **álnevesül** („Névtelen vándor”, `TECH_ARCHITECTURE` 6.4), a krónika többi része megmarad |
| **Ideiglenes kitiltás** | A számláló normálisan fut (a kitiltás nem véd), pihentetés nem indítható a kitiltás alatt. A figyelmeztetések ugyanúgy mennek. 45 napnál hosszabb kitiltás gyakorlatilag visszatérést jelent |
| **Végleges kitiltás** | Azonnali Dér-csend visszahívás nélkül. Ha a kitiltás oka a tárgy megszerzésével függ össze (bot, exploit), a krónikába „érvénytelenítve” bejegyzés kerül, az eredeti megszerzési sor rejtett lesz, és az elsőként-cím (pillér 8) a következő jogosultra száll |
| **Kitiltás visszavonása fellebbezésre** | Ha az ereklye még Dér-csendben vagy keresésben van: visszakerül. Ha új hordozónál van: a 3.3.5 „Ütközés új hordozóval” szabálya érvényes |
| **Karakter átnevezése** | A krónika a **karakterazonosítót** és a név pillanatképét tárolja: „{régi név} (ma: {új név})”. A számlálót nem érinti |
| **Átköltözés másik realmre** | Az ereklye **realmhez kötött** (`unique_item` elsődleges kulcsa realmenként). Az átköltözés előtt a hordozónak le kell mondania (a folyamat ezt kiírja és megerősítteti); a forrásrealmen Dér-csend visszahívás nélkül. A cím és az árnyékmásolat vele megy |
| Karakter halála, PvP | Nincs hatása: az ereklye soha nem esik ki (7.) |
| Két ereklye egy fióknál | Legfeljebb 2 realmenként és fiókonként (3.3.2). A harmadik megszerzése nem indítható el, a lánc utolsó lépése ezt előre jelzi |

#### 3.3.9 Megvalósíthatóság a T3 adatmodelljével

- A `unique_item` sora (`PRIMARY KEY (realm_id, template_id)`) a visszatéréskor **megmarad**: a „szerverenként egyszer” garancia
  változatlan. A visszatérés és az újraszerzés **nem új INSERT**, hanem az `item_instance` tulajdonosának átírása egy feltételes
  UPDATE-tel (`... WHERE state = 'searching'`): két egyidejű megszerzés közül pontosan egy sikerül.
- Javasolt új mezők a `unique_item` táblán: `state` (`held`/`resting`/`returning`/`searching`), `holder_character`, `state_since`,
  `silent_days`, `rest_until`, `rest_days_used_365`. Javasolt új, csak hozzáfűzhető tábla: `unique_custody` (`realm_id`,
  `template_id`, `tx_id` UNIQUE, `from`, `to`, `reason`, `ts`, `actor` [rendszer/játékos/admin]). A krónika a `server_history`
  táblából épül.
- Az aktív napot a zónaszerver percenkénti aktivitás-összesítéséből a Nakama-modul számolja (`character_activity_day`:
  karakter, nap, aktív perc, érdemi tevékenység igen/nem, botjelzés). A realm elérhetőségét a monitorozás naplózza (semleges nap).
- Ezek adatséma-bővítések → **Átadás a Lead Programmernek** (`TECH_ARCHITECTURE` 4.2 pontosítása).

### 3.4 PvP-veszélyek és ellenszerek [E]

| Veszély | Ellenszer |
|---|---|
| A Unique viselője PvP-ben legyőzhetetlen | értékei = V. sáv Remek; arénában normalizálható (T5) |
| Vadászat a hordozóra | a Unique **soha** nem esik ki halálkor, nem vehető el |
| RMT: valódi pénzért adják el | nem kereskedhető; minden állapotváltás naplózott (3.3.5) |
| Egy céh összegyűjti az összeset | karakterenként 1, fiókonként és realmenként 2 (3.3.2) |
| Alt-karakteren parkoltatás | az aktivitás a **hordozó karakterre** vonatkozik (3.3.2) |

## 4. Gyűjtés és crafting

### 4.1 Mesterségek: 3 gyűjtő + 5 készítő [E]

| Mesterség | Típus | Termékek | Kinek dolgozik |
|---|---|---|---|
| Bányász | gyűjtő | érc, kő, drágakő | Kovács, Ékszerész |
| Erdész | gyűjtő | fa, gyanta, kéreg | Fafaragó, Alkimista |
| Füvesember | gyűjtő | gyógyfű, gomba, spóra, rost | Alkimista, Szabó |
| Kovács | készítő | kard, tőr, nehéz és közepes páncél, pajzs, javítókészlet | harcosok |
| Fafaragó | készítő | íj, bot, tegez, fapajzs | íjászok, mágusok |
| Szabó | készítő | könnyű és közepes páncél, táska, köpeny | mindenki |
| Alkimista | készítő | bájital, fegyverolaj, festék, fókuszkő, áldozati gyertya | mindenki (fogyóeszköz) |
| Ékszerész | készítő | gyűrű, nyaklánc, **jegyvésés** | a buildépítők |

A lényekből eső bőr, csont és lény-alapanyag mindenkié (nem kell hozzá mesterség). Hobbik korlát nélkül: főzés, halászat.

### 4.2 Mesterfok [E]

Minden mesterség 1–5. szintig szabad; a 6–10. szint (**mesterfok**) karakterenként egyszerre csak **2** készítő mesterségben érhető
el. A gyűjtés korlátlan. Átképzés: a szint megmarad, csak „szunnyad”; 14 nap cooldown (díj: 5.3). (D-040 szerint frissítve,
2026-11-30: karakterenként 2, fiókonként 3 mesterfok – a Mesterpecsét, 4.3.) Mesterségszint gyártásból és
gyűjtésből nő, ismétlődő, alacsony szintű recepten csökkenő hozammal.

### 4.3 Valódi gazdasági specializáció [J]

#### 4.3.1 A probléma

A „2 mesterfok karakterenként” önmagában nem tart fenn specializációt:

1. **Altok:** egy fiókon több karakter lehet, így egy játékos idővel mind az 5 készítő mesterséget mesterfokra viheti, és
   senkire nem szorul.
2. **Fizetős karakterhely (D-033):** ha a mesterfok csak karakterenként korlátozott, akkor egy megvett karakterhely több
   mesterfokot, vagyis gazdasági előnyt ad. Ez a D-033 szellemével ütközik („nincs játékbeli előny”).
3. **Egy mesterségen belül mindenki ugyanazt tudja:** a Kovács-mesterek egymás tökéletes helyettesítői, nincs ok egy adott
   mesteremberhez menni.
4. **Névtelen termék:** ha nem látszik, ki készítette, nem épül hírnév (pillér 8).

#### 4.3.2 Változatok

| | **V1: Fiókszintű mesterség** | **V2: Karakterhez kötött, hosszú út** | **V3: Mesterpecsét + mesterágak** (javasolt) |
|---|---|---|---|
| Működés | A mesterségszint a **fiókhoz** tartozik, és minden karaktere használja. Fiókonként (realmenként) 2 mesterfok | Marad a karakterenkénti 2; a mesterfok olyan hosszú (≈ 80–120 óra), hogy több karakterre ritkán fér bele | Karakterenként 2 mesterfok marad, de fiókonként (realmenként) legfeljebb **3 Mesterpecsét**; a mesterfokon belül **egy ág csúcsa**; karakterhez kötött mesterhírnév |
| Alt-probléma | megoldva (az altnak nincs saját mesterfoka) | csak lassítva; a sokat játszók mindent elérnek | megoldva (3 mesterfok/fiók, a fizetős hely nem ad többet) |
| Fizetős karakterhely | semleges | **gazdasági előny** (a D-033-mal ütközik) | semleges |
| Specializáció mélysége | sekély: 2 mesterség, ágak nélkül | sekély | **mély:** 5 mesterség × 3 ág = 15 csúcs; egy fiók legfeljebb 3-at birtokol |
| Karakter-identitás | gyenge (a mesterség nem a karakteré) | erős | erős (a hírnév és a mesterjel a karakteré) |
| Egyedül játszó (D-023) | jó | rossz (hosszú grind, nincs NPC-pótlás) | jó: NPC-tartalék és 3 pecsét elég a saját alapigényekhez |
| Bonyolultság | alacsony | alacsony | közepes (egy új fogalom: pecsét; egy választás: ág) |
| Fő kockázat | „egy fiók = egy mesterember”, kevés karakterfantázia | grind, kiégés, a korlát látszólagos | a 3. pecsét és az ágak hangolása; a többfiókos játékosok (külön vásárlás) ellen nem véd |

**Javaslat: V3.** A V1 a legegyszerűbb, de elveszi a karakter-identitást; a V2 nem old meg semmit, és a fizetős karakterhellyel
előnyt adna. A V3 a fizetős karakterhelyet gazdaságilag semlegessé teszi, és a mesterségen belüli ágakkal ad valódi szűkösséget.
A külön megvásárolt második fiók (új Buy-to-Play vásárlás) ellen egyik változat sem véd. Ezt elfogadjuk: a második fiók drága és
nem ad semmi olyat, amit egy második játékos ne adna.

#### 4.3.3 A V3 szabályai

**Mesterpecsét (fiókszintű keret):**

| Szabály | Érték (javaslat) |
|---|---|
| Pecsét / fiók / realm | **3** |
| Mesterfok / karakter | legfeljebb **2** (D-032 marad) |
| Példa | „Halvard” (karakter 1): Kovács + Alkimista; „Liss” (karakter 2): Szabó. Egy negyedik mesterfokhoz egy pecsétet át kell helyezni |
| Pecsét áthelyezése karakterek között | 30 nap cooldown + díj (5.3); a régi karakter szintje szunnyad, nem vész el |
| Mit nem korlátoz | a gyűjtés (korlátlan), az 1–5. szint (szabad), a hobbik, a javítás alapszintje |

**Mesterágak (egy mesterségen belül egy csúcs):** a 6–8. szint a mesterség **minden** ágát nyitja, a **9–10. szint (csúcs)
egyszerre csak egy ágban** érhető el. Ágváltás: 30 nap + díj (5.3); a régi ág csúcsa szunnyad.

| Mesterség | 1. ág | 2. ág | 3. ág |
|---|---|---|---|
| Kovács | **Fegyverkovács** (kard, tőr; Remek fegyver, fegyver-képességmódosító receptek) | **Páncélkovács** (nehéz és közepes páncél, pajzs) | **Szerszám- és javítómester** (javítókészlet −20% díj, gyűjtőszerszám: +1 alapanyag-minőség esélye, műhelyeszközök) |
| Fafaragó | **Íjász-mester** (íj, tegez) | **Botfaragó** (mágusbotok, fókusz-fa) | **Műhelyépítő** (bútor, műhely-fejlesztés házba és céhházba, pillér 5) |
| Szabó | **Bőrvarga** (könnyű páncél) | **Posztós** (közepes páncél, köpeny) | **Divatmester** (kozmetikai szettek, festék-alkalmazás 2 színnel, táska) |
| Alkimista | **Gyógyszerész** (bájitalok, gyógyító fogyó) | **Fegyverolaj-mester** (ideiglenes jegyek) | **Festékmester** (ritka festékek, áldozati gyertya, fókuszkő) |
| Ékszerész | **Gyűrűmíves** (gyűrű, nyaklánc) | **Jegyvéső** (jegycsere, jegy-szint emelése) | **Kőcsiszoló** (fókuszkő, katalizátor-finomítás a 4.5-höz) |

A legjobb (Remek, 2 jegy, választott jegy) termékek **ág-csúcsrecepthez** kötöttek. Az ágon kívüli termékek a mesterfokon
legfeljebb **Mesteri** (110%) minőségűek lehetnek. Így egy Fegyverkovács-csúcs és egy Páncélkovács-csúcs nem helyettesíti egymást.

**Mesterút hossza (javaslat, a QA méri):** 1–5. szint ≈ 10–15 óra, 6–8. szint ≈ 25–35 óra, 9–10. szint (egy ág) ≈ 30–40 óra;
egy mesterség csúcsa összesen ≈ 65–90 óra. A hosszúság nem az alt elleni korlát (azt a pecsét adja), hanem a mesterré válás íve.

**Mesterjel és mesterhírnév (pillér 8):**

| Elem | Szabály |
|---|---|
| **Mesterjel** | Minden Finom vagy jobb craftolt tárgyon: „Készítette: {név}” + a készítő választott jele (kis ikon a tooltipben). Nem távolítható el, a transzmog nem rejti el. A karakterazonosítót és a név pillanatképét tárolja (átnevezésnél: „{régi név} (ma: {új név})”) |
| **Mesterhírnév** | **Karakterhez kötött**, nem adható át és pecsét-áthelyezéssel sem vihető. Ebből nő: (1) a **mások által viselt** saját tárgyak harcban töltött ideje; (2) határidőre teljesített megrendelések (4.3.4); (3) a szerveren elsőként elkészített receptek |
| Önkereskedés elleni védelem | A saját fiók (és a hozzá kapcsolt fiókok, pl. azonos fizetési eszköz) vásárlásai és megrendelései **nem** adnak hírnevet. Egy vevő fiókjától heti legfeljebb 3 tárgy után jár hírnév |
| Hírnévfokok | Inas → Legény → Mester → Nagymester → **Ágmester** (realmenként és áganként a legmagasabb hírnevű 3 karakter, havonta frissül) |
| Mit ad a hírnév | csak elismerést, erőt nem: választható mesterjel-ikonok, címek, a stand címere és fényeffektje, bejegyzés a krónika „Mesterek csarnoka” részébe, kozmetikai műhely-dísz. Az Ágmesterek neve a városi céhcsarnok tábláján is látszik |

**Mester-receptek:**
- Az ágcsúcs-receptek egy része **kísérletezéssel** fedezhető fel (4.4); a szerveren az első felfedező bekerül a krónikába.
- **Mesterremek-receptek:** ritka recepttekercsből tanulhatók, ágcsúcs kell hozzájuk, és **kozmetikai** különlegességet adnak
  (egyedi megjelenés, a készítő jelével díszítve), erőt nem. Ezek a gazdaság presztízstárgyai.

#### 4.3.4 Kölcsönös függés: pozitív ösztönzők (D-023: előny, nem feltétel)

| Ösztönző | Működés | Ha nincs partner |
|---|---|---|
| **Részegység** | Egy tárgy receptje elfogadhat egy másik mesterség által készített részegységet (pl. kard: Fafaragó markolata; íj: Kovács vasalása; köpeny: Alkimista festéke). Játékos-részegység: **+5 minőségpont** (4.5), és mindkét készítő jele rákerül („Közös mű”) | NPC-részegység: +0 pont |
| Gyűjtői minőség | Az alapanyag-minőség a minőségpont kb. negyede (4.5) | NPC-alapanyag (Rendes) |
| Céhház-műhely | Ha a céhben legalább 3 különböző ágcsúcs van, a céhház műhelye +3 minőségpontot ad (pillér 5, T7) | a saját házi műhely továbbra is működik |
| Javítás | Szerszám- és javítómester javítókészlete 60% díjjal javít | NPC-javítás 100% |
| Megrendelési hírnév | Más fiók megrendelése a mesterembernek dupla hírnevet ad | – |

#### 4.3.5 Megrendeléstábla (gyártási megbízások piaca)

A piactábla része (5.8), minden városból elérhető.

| Elem | Szabály (javaslat) |
|---|---|
| Feladás | A megrendelő megadja: tárgy (recept), minimális minőség, kívánt jegy (opcionális), határidő (1–7 nap), ár. Alapanyagot mellékelhet |
| Letét | Az ár és a mellékelt alapanyag **letétbe** kerül (ledger: letét-számla, `tx_id`-vel). Feladási díj 1% (nem jár vissza) |
| Nyilvános vagy célzott | Nyilvános: bármely jogosult mesterember elvállalhatja. Célzott: egy megnevezett mesterembernek szól (a hírnév így ér valamit) |
| Elvállalás | Egyszerre egy mesterember, a határidőig zárolva. Offline is teljesíthető (a mesterember a műhelyében elkészíti, a tábla kézbesíti) |
| Teljesítés | Ha a minőség és a jegy megfelel: a tárgy postán megy a megrendelőnek, az ár a mesterembernek, **2% közvetítési díj** levonásával (nyelő) |
| Késés, elutasítás | Határidő után a letét visszajár (a feladási díj nem), a mesterember megrendelési hírneve kicsit csökken |
| Visszaélés | Saját fiók és kapcsolt fiók megrendelése nem ad hírnevet; páronként heti 3 megrendelés után a hírnév 0 |
| Kevés játékossal | A nyilvános megrendelés 72 óra után opcionálisan átváltható **NPC-teljesítésre** (Rendes minőség, NPC-áron), így senki nem marad tárgy nélkül (D-023) |

#### 4.3.6 Kockázatok

| Kockázat | Ellenszer |
|---|---|
| Túl kevés mesterember egy ágban kis szerveren | NPC-tartalék (4.6); a megrendelés NPC-re váltható; a hiányzó ág csúcsa piaci rést jelez (a pecsét áthelyezhető) |
| A 3. pecsét túl sok vagy túl kevés | adatból hangolható (`professions.json`); telemetria: ágcsúcsok eloszlása realmenként |
| Hírnév-farmolás baráti fiókokkal | vevőnkénti heti plafon, kapcsolt fiókok kizárása, a viselési idő csak valódi harcban számít |
| A divatmester (kozmetika) ág a fizetős bolttal verseng | ez szándékos: a játékbeli kozmetika és a bolti egymás mellett él, a presztízs-kozmetika csak játékból jön (6.5) |
| A csúcsrecept-korlát „kötelezővé” teszi a mesterembert | nem: a tartalom Rendes minőségre van hangolva (4.6); a csúcs +5–15% és választott jegy, nem belépő |

### 4.4 Receptek felfedezése [E]

| Forrás | Mit ad | Megjegyzés |
|---|---|---|
| NPC-mester | alaprecept minden sávra, aranyért | nyelő (5.3), az alap mindig elérhető |
| Kísérletezés a műhelyben | 3 alapanyag + eszköz → ha létező receptet találsz, megtanulod | „meleg/hideg” visszajelzés; a szerveren **elsőként** felfedezett recept a krónikába kerül |
| Recepttekercs (drop, felfedezés) | Nevezetes és mesterremek-receptek | kereskedhető, értékes piaci áru |
| Legendás recept | Unique (3.2) | egyszer használható |

### 4.5 Minőség a craftingban [E, a részegység J]

`minőségpont = mesterségszint×8 + alapanyag-minőség átlaga×6 + műhely (0/5/10) + részegység (0/5) + véletlen (0–10)` → < 40 Durva,
40–69 Rendes, 70–94 Finom, 95–114 Mesteri, ≥ 115 Remek (**csak ágcsúcson**, 4.3.3). Maximum: 80 + 30 + 10 + 5 + 10 = 135.
Katalizátor (ritka alapanyag): a mesterember **választja** a jegyet.
(D-044 szerint frissítve, 2026-11-30) A „műhely (0/5/10)” tag és a ház kapcsolata **[J]**: a D-044 szerint a városi műhely ugyanazokat az alapfunkciókat adja,
mint a házi, ezért a T7 hordozható szerszámzatot javasol városi padbérrel (`SOCIAL_HOUSING.md` 4.2; jelzés: 9. pont, CD-kérdés:
10. pont 6.). Amíg a CD nem dönt, a tag házhoz kötése sem végleges.

### 4.6 D-023: NPC-tartalék [E]

| Szolgáltatás | NPC | Játékos-mesterember |
|---|---|---|
| Felszerelés | **Rendes (100%)** minden sávban, 0 jegy, fix ár | Finom–Remek (105–115%), választott jegy, ritka típusok, gyakran olcsóbban |
| Javítás | 100% díj | 60–80% díj (javítókészlet) |
| Jegyvésés | nincs | Ékszerész (Jegyvéső ág) |
| Alapanyag-felvásárlás | **padlóár** (a piaci átlag ≈ 30%-a) | piaci ár |

A tartalmat **Rendes** minőségre hangoljuk: minden dungeon, történet és boss teljesíthető NPC-felszereléssel.

### 4.7 Minden mesterség megéri [J]

> CD-kérés (2026-11-30): „a mesterségek kidolgozásán is el kell gondolkozni, hogy tudnánk az összeset hasznossá tenni, hogy
> bármelyiket megérje választani”.

Elv: **minden mesterségnek legyen folyamatosan fogyó terméke** (amit ugyanaz a vevő újra és újra megvesz), **legyen egyedi terméke**
(amit csak ő tud adni), és **legyen keresett minden tartalmi fázisban**. A kereszt-függőség előny, nem kényszer (D-023): minden
termékre van NPC-tartalék vagy kerülőút, csak rosszabb vagy drágább.

#### 4.7.1 Folyamatos kereslet mesterségenként, tartalmi fázisok szerint

Fázisok: **kezdő** (I–II. sáv, Mohaszél és a szomszéd régiók), **közép** (III. sáv), **endgame** (IV–V. sáv, raid, évad, céhház).
A „miért veszik újra” oszlop a fogyási mechanizmust adja meg: e nélkül a kereslet egyszeri lenne.

| Mesterség | Miért veszik újra és újra | Kezdő | Közép | Endgame |
|---|---|---|---|---|
| **Bányász** | a javítókészlet, a fluxus és a kő elfogy; minden sávváltás új ércet kér; az építkezés és a közösségi alapítvány tömegesen fogyaszt | vasérc a kezdő fegyverekhez és javítókészlethez | drágakő az ékszerekhez, kő a házakhoz | V. sávú mélyérc a Remek tárgyakhoz, raid-katalizátor ércek, céhház-bővítés, alapítványi anyagadomány (5.3) |
| **Erdész** | a gyanta a gyertyába és az olajba, a fa a bútorba és a műhely-szerszámzatba megy, ezek fogynak | fa az íjakhoz és botokhoz | gyanta (Alkimista), deszka a házakhoz | öreg fák szíve (botok, Remek íjak), céhház-faragványok, évadesemények építőanyaga |
| **Füvesember** | a bájital, az étel és a festék **fogyóeszköz**; ez a legstabilabb kereslet | gyógyfű a kezdő bájitalokhoz | rost (Szabó), pigmentnövény (festék) | ritka gomba és spóra a raid-bájitalokhoz, szezonális növények (évad), ereklye-láncok szertartási kellékei |
| **Kovács** | kopás (2.5): javítókészlet; a **gyűjtőszerszámok kopnak** (≈ 10 óra gyűjtés); sávváltás | kezdő fegyver, javítókészlet | Finom/Mesteri fegyver és páncél, gyűjtőszerszám | Remek fegyver/páncél (ágcsúcs), fegyver-képességmódosító receptek, műhely-szerszámzat (vas) |
| **Fafaragó** | a **műhely-szerszámzat** kopik (≈ 100 gyártás után megújítandó, különben a műhelybónusz csökken); bútor minden új házba; sávváltás | íj, bot, tegez | házbútor, stand-pult, szerszámnyél (részegység a Kovácsnak) | Remek bot/íj, céhház-műhely fejlesztése (pillér 5), évados díszletek |
| **Szabó** | a könnyű/közepes páncél kopik; **táskák** (az NPC csak az alaptáskát árulja); kozmetikai szettek és évados ruhák; ház-textil | kezdő bőrpáncél, első nagyobb táska | közepes páncél, köpeny, ház-textil, céhzászló | Remek könnyű páncél, Divatmester-szettek (játékbeli kozmetika, 6.5), évados eseményruha |
| **Alkimista** | **minden terméke fogy:** bájital, fegyverolaj, festék, áldozati gyertya (minden stílus-szertartás, D-028), fluxus | gyógyital, első festékek | fegyverolaj, gyertya, fókuszkő | raid-bájital, ritka festék, katalizátor-oldat, évados tűzijáték/lámpásolaj |
| **Ékszerész** | **jegyvésés** minden buildváltásnál és új jegy kipróbálásakor; a katalizátor finomítása minden Remek gyártáshoz; sávváltás | első gyűrű (Tanítvány jegy) | jegyvésés, fókuszkő | finomított katalizátor (Remek), jegy-szint emelése, presztízs-plakett és céhpecsét |

#### 4.7.2 Mesterség-mátrix: nincs holt szezon

Jelölés: ●●● fő keresleti forrás, ●● jelentős, ● kicsi, – nincs. Ellenőrzési szabály (a QA tesztelheti az adatból): **minden
mesterségnek legalább 3 oszlopban legalább ●● kell, és mindhárom tartalmi fázisban legalább egy ●●● terméke legyen.**

| Mesterség | Harc (felszerelés, fogyó) | Crafting-alapanyag másnak | Ház / céhház | Kozmetika | Gazdasági nyelő (a termék fogy) | Esemény, szertartás, ereklye-lánc |
|---|---|---|---|---|---|---|
| Bányász | ● | ●●● | ●●● | ● | ●● (javítókészlet, fluxus) | ●● (alapítvány) |
| Erdész | ● | ●●● | ●●● | ● | ●● (gyertya, olaj) | ●● (évados építés) |
| Füvesember | ●● (bájital-alap) | ●●● | ● | ●● (pigment) | ●●● | ●● (szertartási kellék) |
| Kovács | ●●● | ●● (szerszám, vasalás) | ●● (műhely-szerszámzat) | ● | ●●● (javítás, szerszámkopás) | ● |
| Fafaragó | ●●● | ●● (szerszámnyél) | ●●● | ●● (bútor, díszlet) | ●● (szerszámzat kopása) | ●● (évados díszlet) |
| Szabó | ●●● | ● | ●● (textil, zászló) | ●●● | ●● (páncélkopás) | ●● (eseményruha) |
| Alkimista | ●●● | ●● (festék, oldat) | ● | ●●● (festék) | ●●● | ●●● (gyertya, lámpásolaj) |
| Ékszerész | ●●● | ●● (katalizátor) | ● | ●● (plakett, céhpecsét) | ●● (jegyvésés) | ●● (presztízs) |

Kockázatos sorok: az **Ékszerész** (az ékszer ritkán cserélődik) és a **Fafaragó** (a fegyver ritkán cserélődik). Mindkettőnek a
holt szezont egy fogyó szolgáltatás tölti ki: a jegyvésés és a katalizátor-finomítás, illetve a műhely-szerszámzat és a házak.

#### 4.7.3 „Gyenge” mesterség elleni eszközök

**(a) Egyedi termék mesterségenként** (csak ebből a mesterségből érhető el; az NPC-tartalék gyengébb vagy hiányzik, de erő nem
függ tőle):

| Mesterség | Egyedi termék | NPC-tartalék / kerülőút |
|---|---|---|
| Bányász | magas sávú érc és **nyers drágakő** szintkötött lelőhelyről | alacsony sávú érc padlóár × 3 áron |
| Erdész | **öreg fa szíve**, ritka gyanta | – (a Remek bot/íj nélküle is Mesteri lehet) |
| Füvesember | **ritka gomba és spóra**, szezonális növények | alap gyógyfű NPC-áron |
| Kovács | **javítókészlet** és **gyűjtőszerszám** | NPC-javítás 100% díjjal; NPC-szerszám Rendes minőségben |
| Fafaragó | **műhely-szerszámzat** (a műhelybónusz 0/5/10, 4.5; (D-044 szerint frissítve, 2026-11-30) a házhoz kötése [J], `SOCIAL_HOUSING.md` 4.2 és 9.) és bútor | alap-szerszámzat NPC-től (+0 bónusz helyett +3) |
| Szabó | **táskák** az alaptáska felett, köpenyek, Divatmester-szettek | NPC-alaptáska; a nagyobb táska kényelmi, nem erő (és nem bolti, 6.3) |
| Alkimista | **áldozati gyertya**, festék, fegyverolaj | NPC-gyertya 3× áron (a stílus-szertartás sosem akad el, D-028) |
| Ékszerész | **jegyvésés**, **katalizátor-finomítás** | nincs jegyvésés NPC-nél; a nyers katalizátor finomítás nélkül is működik, de csak 1 jegy közül lehet választani 3 helyett |

**(b) Kereszt-függőségek** (részegység és alapanyag; mindegyikre van NPC-változat, ezért előny, nem kényszer):

```
 Bányász ──érc, kő──► Kovács ──szerszám──► minden gyűjtő
    │                   ▲  │
    └─drágakő─► Ékszerész  └─vasalás──► Fafaragó ──szerszámnyél, markolat──► Kovács
                   ▲                       │
 Erdész ──fa──────┼───────────────────────►┘──bútor, műhely-szerszámzat──► minden készítő
    └──gyanta──► Alkimista ──festék──► Szabó, Fafaragó (kozmetika)
                   ▲    └──katalizátor-oldat──► Ékszerész
 Füvesember ──fű, gomba──┘  └──rost──► Szabó
```

**(c) Dinamikus kereslet:**

| Eszköz | Működés (javaslat) | Gazdasági hatás |
|---|---|---|
| **Céhszövetségi megbízások** (NPC-megrendelések) | A városi táblán naponta 6–10 NPC-megrendelés jelenik meg („10 Finom gyógyital a mécsvári őrségnek”). A súlyozás a **kínálathiányos** mesterségek felé dől (4.7.4 mutatói alapján, adatból). Jutalom: főleg **Céhszövetség-hírnév-jelvény** (5.1), kevés arany | új aranyforrás, de kicsi: a küldetés-forrás része (5.2), realmszinten heti plafonnal. A termék kikerül a gazdaságból (tárgy-nyelő) |
| **Szezonális események** | Minden évad (`WORLD_LORE` 5.) más mesterségeket emel ki: pl. a Sóhajláp-évad Füvesembert és Alkimistát (égetés: lámpásolaj, gondozás: gombakultúra), egy ünnep Szabót és Fafaragót (díszlet, ruha) | a kereslet forog, egy mesterség sem „örökké második” |
| **Közösségi alapítvány anyagadománnyal** | az alapítványi projekt (5.3) aranyon kívül megnevezett craftolt anyagot is kér (kőtömb, gerenda, zászló) | tömeges tárgy-nyelő |
| **Ereklye-láncok kellékei** | a felfedezési és Visszhang-láncok egyes lépései craftolt vagy gyűjtött kelléket kérnek (pl. „dérrel kezelt gyertya”); aki nem tudja elkészíteni, piacon vagy NPC-nél drágábban veszi | a felfedezés és a crafting találkozik |

**(d) Mérés (QA, heti, mesterségenként és áganként):**

| Mutató | Számítás | Gyenge jel (4 hét egymás után) |
|---|---|---|
| Aktív mesteremberek | karakterek, akik ≥ 5 gyártást végeztek a héten, mesterségenként | < 10% az összes aktív mesteremberből (egyenletes eloszlásnál 20%) |
| Eladások | darabszám és aranyérték a piacon és a megrendeléstáblán | az összforgalom < 8%-a |
| Ár az NPC-árhoz képest | a termékek mediáni eladási ára / NPC-ár | < 1,1 (a játékos-termék nem ér többet az NPC-nél) |
| Megrendelési teljesítés | átlagos idő elvállalásig, lejárt megrendelések aránya | > 50% lejár (hiány) vagy 0 megrendelés (érdektelenség) |
| Választás és átképzés | új mesterfok-választások és átképzések iránya | nettó elvándorlás ≥ 3 héten át |

**(e) Hangolási beavatkozások** (mind adatból: `professions.json`, `recipes.json`, `economy.json`): a céhszövetségi megbízások
súlyának emelése; a fogyási ráta (tartósság, szerszámzat-kopás, bájital-hatásidő) hangolása; új recept vagy ágcsúcs-recept;
egy közelgő évad kiemelése; az NPC-tartalék árának emelése az adott termékre. **Nem** beavatkozás: egy mesterség termékét
kötelezővé tenni bármely tartalomhoz (D-023).

#### 4.7.4 Az új játékos választása és az átképzés összhangja

| Ha ezt szereted… | Mesterség | Mit ad a játékstílusodnak |
|---|---|---|
| bejárni a világot, egyedül, nyugodt tempóban | **Bányász, Erdész, Füvesember** (bármelyik, akár mind) | folyamatos bevétel, nyersanyag a saját craftodhoz; a ritka lelőhelyek felfedezés-jutalmak |
| frontvonal, pajzs, nehéz páncél | **Kovács** (Fegyver- vagy Páncélkovács ág) | a saját és a csapat felszerelése, olcsóbb javítás |
| íj, mágia, botok; ház és műhely | **Fafaragó** | fegyver a távolsági és mágus buildekhez, bútor és műhely a házadba |
| megjelenés, divat, könnyű páncél | **Szabó** | könnyű páncél, nagyobb táska, játékbeli kozmetika |
| gyógyítás, támogatás, stílusok kipróbálása | **Alkimista** | bájital, gyertya minden stílusváltáshoz, festék – mindig van vevő |
| buildek optimalizálása, theorycraft | **Ékszerész** | jegyek választása és cseréje: a builded finomhangolása |

- **Kóstolás kötelezettség nélkül:** az 1–5. szint minden mesterségben szabad (4.2), és a kezdő városban minden mester-NPC ad egy
  rövid **mesterség-kóstoló** feladatot (egy-egy termék elkészítése, 5–10 perc). A mesterfokot (6. szint) csak ≈ 10–15 óra után kell
  választani, amikor a játékos már ismeri a játékstílusát.
- **A választás nem végleges:** átképzés 14 naponta (4.2), a régi szint szunnyad. Javaslat: **a karakter első átképzése díjtalan**
  (csak a 14 napos cooldown érvényes), mert az első választás a legbizonytalanabb. Az ágváltás (30 nap) és a pecsét-áthelyezés
  (30 nap) ritkább, mert ezek a specializáció mélyebb rétegei.
- A választáskor a játék **megmutatja a 4.7.3 (d) mutatóiból** egy egyszerű jelzést („ezen a szerveren kevés Alkimista van –
  keresett mesterség”), így a játékos a közösség igényére is figyelhet.

## 5. Gazdaság

### 5.1 Pénznem [E]

Egyetlen kereskedhető pénz: **arany** (réz/ezüst/arany csak kijelzés). A csúcs-jutalmak **kötött hírnév-jelvényekben** (frakcióárusok)
jönnek, nem aranyban. Prémium valuta **soha** (D-033). Elvetve: csak egy pénz jelvények nélkül; prémium valuta.

### 5.2 Pénzforgalmi modell [J]

**Referencia-játékos:** III. sávban játszik, heti 10 óra aktív játék. Minden számot erre adunk meg aranyban, óránként. A többi sáv
szorzója az `economy.json`-ban: I: ×0,3, II: ×0,6, III: ×1, IV: ×1,6, V: ×2,5. A játékosok közötti csere **nem** beáramlás és nem
kivonás, csak áthelyezés (a ledgerben az összege 0).

**Beáramlás (faucet), referencia-játékos:**

| Forrás | Arany/óra | Arány | Megjegyzés |
|---|---|---|---|
| Küldetés-jutalom (a céhszövetségi megbízások aranya is, 4.7.3) | 24 | 40% | a legjobban irányítható forrás (a tartalom adja); a megbízások főleg jelvényt adnak |
| Eladás NPC-nek (szemét, padlóár) | 15 | 25% | a padlóár a piaci átlag ≈ 30%-a |
| Lényekből hulló arany | 8 | 13% | szándékosan kicsi; az érték főleg alapanyagban jön |
| Napi/heti feladatok | 10 | 17% | **fiókszinten** plafonos (6.6): több karakter nem ad több aranyat |
| Felfedezés, esemény | 3 | 5% | egyszeri jutalmak |
| **Összesen** | **60** | **100%** | |

**Kivonás (sink), referencia-játékos:**

| Nyelő | Arany/óra | A beáramlás %-a | Típus |
|---|---|---|---|
| Javítás | 13 | 22% | használatarányos, mindenkit érint |
| Piac: eladási adó + listázási díj + távoli vásárlás díja | 8 | 13% | forgalomarányos, a gazdagabbakat jobban |
| Ház, céhház, stand fenntartása | 10 | 17% | fix, a tulajdonosokat érinti (átlagolva) |
| NPC-alapanyag (fiola, kanóc, fluxus) és NPC-recept | 8 | 13% | craftarányos |
| Utazás (mécsesről mécsesre) | 4 | 7% | kényelmi, a gyaloglás ingyenes |
| NPC-társ bérlése | 3 | 5% | főleg az egyedül játszók; plafon: a saját bevételük ≤ 15%-a |
| Transzmog, festék, cím-plakett | 3 | 5% | önkéntes, kozmetikai |
| Presztízs (alapítvány, luxusfesték, céhház-dísz) | 5 | 8% | önkéntes, a gazdagokat éri el |
| Átképzés, ágváltás, pecsét-áthelyezés, átnevezés, posta, megrendelési díj | 2 | 3% | ritka, de nagy tételek |
| **Összesen** | **56** | **≈ 93%** | **cél: 90–100% hetente, realmszinten** |

A tárgy-nyelők (kopás, szétszedés, fogyóeszköz, jegyvésés) ezen felül vonják ki az **értéket** (5.10).

### 5.3 Konkrét nyelők [J]

Minden érték az `economy.json`-ban hangolható (a kulcs a táblázat végén); a sávszorzó (5.2) automatikusan érvényes, ahol „× sáv” áll.

| Nyelő | Érték (javaslat) | Indoklás | `economy.json` kulcs |
|---|---|---|---|
| **Javítás (NPC)** | díj = tárgy alapértéke × 0,15 × hiányzó tartósság/100; egy III. sávú teljes szett 0 → 100: ≈ 200 arany | ≈ 20 óra harc alatt fogy el, ez ≈ 10 arany/óra + halálok; érezhető, de nem fáj | `repair.rate`, `repair.player_kit_rate` |
| Javítás (mesterember, javítókészlettel) | a fenti 60–80%-a; a készlet NPC-fluxust és alapanyagot fogyaszt | a mesterember olcsóbb, a nyelő az NPC-összetevőben marad | `repair.player_kit_rate` |
| **Eladási adó** | 5% (céhház-városban 4%); dinamikus sáv 4–8% (5.5) | forgalomarányos, a gazdagokat jobban éri; a fő stabilizátor | `market.sale_tax`, `market.tax_band` |
| **Listázási díj** | 1% (min. 1 arany), nem jár vissza; 48 óránként megújítandó; ármódosítás = új listázás | a bot-árverseny („1 rézzel olcsóbb”) és a spamlistázás drága lesz | `market.listing_fee`, `market.listing_hours` |
| Távoli vásárlás (piactábla) | +5% a vevőnek | a városi standok értéke megmarad | `market.remote_fee` |
| Vételi megbízás | 1% feladási díj, a letét visszajár | | `market.buy_order_fee` |
| Megrendelés (4.3.5) | 1% feladás + 2% közvetítés | | `orders.post_fee`, `orders.broker_fee` |
| **Ház fenntartása** | (D-044 szerint frissítve, 2026-11-30) fiókonként 1 ház (D-044); Vándorkamra **0** (ingyenes, D-044), Kunyhó **120** [J], Ház 300 [J], Udvarház 600 [J] arany/hét. A T7 a Kunyhóra 60-at javasol (`SOCIAL_HOUSING.md` 3.5 és 9.) | a házak a pillér 5 tartós nyelői; az építési díj egyszeri (2 000–20 000) [J] | `housing.upkeep` |
| **Céhház fenntartása** | 800–3 000 arany/hét a mérettől és a műhelyektől függően | közös költség, a céh tagjai osztják | `guildhall.upkeep` |
| Fenntartás elmaradása | (D-044 szerint frissítve, 2026-11-30) **nincs adósság és tárgyvesztés; elhanyagolt és alvó állapot** (D-044). A részletek [J]: 2 hét után elhanyagolt, 8 hét után alvó; a ház legalább Vándorkamra-szinten használható marad (`SOCIAL_HOUSING.md` 3.4) | a nyelő ne legyen büntető veszteség | `housing.neglect_weeks` |
| Stand bérlése | 50 arany/hét (kisváros), 150 (Révhaza) | | `market.stall_rent` |
| **Utazás** | mécses-ugrás: 2 + 3 × sáv arany; régión belül 50% | kényelmi szolgáltatás aranyért; a gyaloglás mindig ingyenes. **Nem a boltban** (6.3) | `travel.base`, `travel.per_tier` |
| NPC-társ bérlése | 2 + sáv arany/óra/társ (III: 5) | az egyedül játszó bevételének legfeljebb ≈ 15%-a (D-023) | `companions.hourly` |
| Transzmog alkalmazása | 5 × sáv arany / slot | kicsi, de állandó | `cosmetic.transmog` |
| NPC-alapfesték | 20–80 arany; ritka festék crafttal | kozmetika aranyért is elérhető (6.5) | `cosmetic.dye_prices` |
| **Mesterség-átképzés** (4.2) | 14 nap + 300 × (a felébresztett mesterfokszint − 5) arany, legfeljebb 1 500; a karakter első átképzése díjtalan (4.7.4) | a váltás lehetséges, de átgondolt döntés | `professions.retrain_fee` |
| Ágváltás (4.3.3) | 30 nap + 800 arany | | `professions.branch_fee` |
| Pecsét-áthelyezés (4.3.3) | 30 nap + 1 000 arany | | `professions.seal_move_fee` |
| **Stílus-szertartás kellékei** (D-028) | áldozati gyertya (Alkimista-craft), benne NPC-kanóc 3 arany | **szándékosan olcsó**: a stílusok kipróbálását nem büntetjük | `rituals.wick_price` |
| Karakter-átnevezés | 1 000 arany, 30 napos cooldown; moderációs kényszer-átnevezés ingyenes | a D-033 miatt nem bolti szolgáltatás (6.6) | `services.rename_fee` |
| Posta | 2 arany/küldemény + 1/tárgy | | `mail.fee` |
| **Közösségi alapítvány** (presztízs) | városi projekt (pl. híd újjáépítése, D-031 évadesemény): aranyadomány, **karakterenként heti plafon 2 000**; jutalom: a város kozmetikai változása, krónika-bejegyzés a hozzájárulókról | önkéntes nagy nyelő a gazdagoknak; a plafon miatt a leggazdagabb nem dönti el egyedül | `foundation.weekly_cap` |
| Luxus-presztízs | krónikafesték, céhház-szobor, címplakett: 2 000–20 000 arany | a felhalmozott vagyon célpontja; erőt nem ad | `prestige.prices` |

### 5.4 Az infláció mérése [J]

A szerver a `ledger` okkódjaiból (`reason`) és a piaci tranzakciókból naponta számol; a heti jelentést a QA/üzemeltetés olvassa.

| # | Indikátor | Számítás | Zöld | Sárga | Piros |
|---|---|---|---|---|---|
| I1 | **Pénzmennyiség / aktív fő** | (pénztárcák + letétek + céhbankok) / az elmúlt 7 napban ≥ 1 órát játszó karakterek fiókjainak száma | heti növekedés ≤ 3% | 3–6% | > 6% két egymást követő héten |
| I2 | **Nyelő/forrás arány** | Σ kivonás / Σ beáramlás a héten (okkódonként is) | 0,90–1,00 | 0,80–0,90 vagy 1,00–1,10 | < 0,80 vagy > 1,10 |
| I3 | **Kosárindex** | rögzített kosár heti **mediáni tényleges eladási ára** (nem listaár): 50 vasérc, 50 gyógyfű, 1 III. sávú Finom kard, 10 gyógyital, 1 javítókészlet | havi változás ±5% | ±5–10% | > ±10% |
| I4 | Vagyonkoncentráció | a leggazdagabb 1% részesedése a pénzmennyiségből | < 25% | 25–40% | > 40% |
| I5 | Padlóár-közelség | az alapanyag-eladások hány %-a megy a padlóár 120%-a alatt | < 20% | 20–40% | > 40% (defláció / túlkínálat jele) |
| I6 | RMT-gyanú | új (< 7 napos) fiókok felé irányuló aranyáramlás aránya, aszimmetrikus cserék | – | riasztás | kézi vizsgálat |

Az I1 a fő indikátor, de egyedül félrevezető: az új szervereken minden játékos vagyona nő (megtakarít), ez nem infláció, amíg
az I3 stabil. A beavatkozást az **I1 és I3 együttes** jelzése indítja.

### 5.5 Beavatkozások [J]

| Lépcső | Mi | Ki dönt | Hogyan |
|---|---|---|---|
| 0. Automatikus stabilizátor | **Dinamikus eladási adó:** hetente `adó = 5% + 1 százalékpont`, ha I1 > 3%; `− 1 százalékpont`, ha I1 < 0%; sáv 4–8%. **Egy héttel előre bejelentve**, lore szerint a Céhszövetség rendeleteként | a szerver, a `market.tax_band` adatfájl szerint | automatikus, naplózott; kikapcsolható (9. pont, 5.) |
| 1. Adathangolás (patch) | beáramlás: küldetés-arany, lény-arany, padlóár; kivonás: javítás, utazás, fenntartás szorzói | CD-jóváhagyással a World Designer javaslata alapján | `economy.json` módosítása, kódváltozás nélkül; a QA balance_sim-mel előre lefuttatja |
| 2. Presztízs-esemény | ideiglenes közösségi alapítvány, luxus-kozmetika aranyért | World Designer + CD | adat + esemény-tartalom |
| 3. Incidens | exploitból származó pénz | üzemeltetés + CD | célzott, `ledger`-alapú javítás (`TECH_ARCHITECTURE` 5.5); **nem** globális visszagörgetés |

**Tiltott beavatkozások:** visszamenőleges vagyonelvonás, pénztárca-adó (vagyonadó a tárolt aranyra), a tárgyak értékének
egyoldalú csökkentése bejelentés nélkül, és bármilyen beavatkozás, amely a fizetős bolthoz kötné a megoldást.

**Defláció esetén** (I2 > 1,10, I5 piros): fordított irányban ugyanezek az eszközök (adó le 4%-ig, küldetés-arany fel, NPC-fluxus
olcsóbb).

### 5.6 Szimulációs vázlat [J]

Egy referencia-játékos pénzmennyisége napi lépésben (a QA a `balance_sim`-be tudja tenni):

```
M(d+1) = M(d) + h · (F − S(d))
  h    = 10/7 óra/nap (heti 10 óra)
  F    = 60 arany/óra (5.2)
  S(d) = S_egyéb + adó(d) · V      V = 100 arany/óra eladási forgalom; adó(0) = 5%
  adó  = hetente ±1 pp az I1 szerint, 4–8% között (5.5, 0. lépcső)
  Kosárindex ≈ (M / M0)^0,6       (feltevés: az árak a pénzmennyiséggel alulrugalmasan nőnek; felső becslés)
  M0   = 500 arany (a kezdő hetek után)
```

| Forgatókönyv | Nyelő/forrás | M/fő a 30. napon | M/fő a 90. napon | Kosárindex 30 / 90 nap | Értékelés |
|---|---|---|---|---|---|
| A: célsáv | 95% állandó | 629 | 886 | 1,15 / 1,41 | lassú, lineáris megtakarítás; elfogadható, ha az I3 tényleges mérése stabil |
| B: gyenge nyelők, beavatkozás nélkül | 80% állandó | 1 014 | 2 043 | 1,53 / 2,33 | **infláció**: az I1 már az 1. héten sárga, a 2. héten piros |
| C: mint B, de dinamikus adóval + a 28. napon adathangolás (javítás ×1,2, küldetés-arany −5%) | 80% → 91% | 926 | 1 384 | 1,45 / 1,84 | a stabilizátor egyedül kevés (+5 pp), a kézi hangolással együtt visszahozza a célsávba |
| D: túl erős nyelők | 105% állandó | 371 | 114 | 0,84 / 0,41 | **defláció**: a játékosok elszegényednek, a javítás fáj; fordított beavatkozás kell |

**Tanulság:** (1) a dinamikus adó finomhangoló, nem mentőöv: legfeljebb kb. 5 százalékpont nyelőt ad; a fő eszköz az
adathangolás. (2) Mindkét irányban mérni kell (B és D). (3) A modell egyszerűsít: nem számol az új játékosok hígító hatásával és
azzal, hogy a vagyonnal a presztízs-költés is nő; ezért a valós görbe valószínűleg laposabb, mint az A–C. A QA szimulációja
kohorszokkal (új, közép, veterán) és sávokkal pontosíthatja.

### 5.7 NPC-árusok [E]

Fix ár, korlátlan készlet, régiónként: Rendes felszerelés, alaprecept, alap-fogyóeszköz, NPC-alapanyag (nyelő), alapfesték, padlóáras
felvásárlás. Nem adnak jegyes, Nevezetes vagy Unique tárgyat. Árak az `economy.json`-ban (`vendors.json`), sávszorzóval.

### 5.8 Játékospiac: standok + szerverszintű piactábla [E]

- A stand a városban bérelhető (heti díj, 5.3), vagy a saját házban működik (pillér 5). Offline is árul (segéd-NPC).
- **Piactábla** minden városban: a szerver összes standjának kínálata kereshető. Vásárlás távolról +5% díjjal, személyesen díj nélkül.
- **Vételi megbízás** („vennék 50 vasércet 6 aranyért”) és **megrendeléstábla** (4.3.5).
- Díjak: 5.3. Elvetve: globális aukciósház, csak regionális piacok, csak standok.

### 5.9 Közvetlen kereskedelem [E]

Cserablak (mindkét fél jóváhagy, a végső állapotot újra mutatja), postai küldés (1–5 tárgy, díj: 5.3). Új fiók: az első 7 napban
napi aranyküldési plafon (RMT-futár ellen). Kötött tárgy nem cserélhető.

### 5.10 Tárgy-nyelők [E]

Tartósság, szétszedés (a tárgy → kevés alapanyag, a tárgy megszűnik), fogyóeszközök (bájital, étel, olaj, gyertya), jegyvésés (a
régi jegy elvész), plafonos sávok (a régi felszerelés nem lesz azonnal szemét).

### 5.11 Bot és RMT elleni alapelvek [E]

Szerver-autoritatív minden; vándorló, túlhasználatkor gyengülő lelőhelyek; csökkenő hozam az órák óta ismétlődő tevékenységért;
nincs prémium valuta és nincs kereskedhető fizetős tárgy, így nincs „legális” RMT-csatorna; gyanús cserék naplózása, új fiókok
kereskedési plafonja; a Unique nem kereskedhető.

## 6. Fizetős bolt (D-033)

### 6.1 A végleges szabály [E]

> **A fizetős boltban kizárólag kozmetikai tárgyak és karakterhelyek kaphatók.** Nincs fizetős erő, nincs játékbeli előny (kényelmi
> előny sem), és prémium valuta soha nem lesz. Minden vásárlás valódi pénzért, közvetlenül, ismert áron történik.
> (A kiegészítők mint önálló Buy-to-Play megvásárlások a T10 kérdése, nem a bolté.)

### 6.2 Ami a boltban lehet [J – a pontosítás]

| Kategória | Feltétel |
|---|---|
| Megjelenés (páncél, fegyver, köpeny) | fiókhoz kötött, nem kereskedhető; a fegyver-megjelenés csak azonos fegyvertípusra (2.7) |
| Effekt (lépésnyom, aura, emote) | nem utánozhat támadásjelzést, talajjelet vagy lény-effektet (PvP-olvashatóság) |
| Házdísz | csak díszítés: **műhelybónuszt, tárolóhelyet, funkciót nem ad** |
| Karakterhely | csak hely, gazdasági vagy fejlődési előny nélkül (D-040); a mellékhatásait a 6.6 kezeli |

### 6.3 Ami NEM lehet a boltban [E + J]

| Tiltott | Miért |
|---|---|
| XP-, mesteri XP- vagy mesterségi XP-gyorsító | idő pénzért = előny |
| Mesterség-gyorsítás, recept, pecsét, ágváltás vagy átképzés-cooldown törlése | gazdasági előny (4.3) |
| Extra táska-, bank- vagy házi tárolóhely, nagyobb táska | kényelmi előny (D-033) |
| Gyorsabb vagy olcsóbb utazás, hátas sebességgel, teleport | kényelmi előny; a sebesség a D-018 miatt amúgy sem módosítható |
| Fogyóeszköz, javítókészlet, ingyen javítás, halálvédelem | erő vagy kényelem |
| Arany, alapanyag, tárgy, kereskedhető bármi | RMT-csatorna, pénz → arany |
| **Fizetős loot-láda, rejtélyes csomag, gacha, „szerencse”-bónusz** | szerencsejáték-jelleg; a kozmetika sem lehet véletlenszerű (6.4) |
| Prémium valuta, pontok, „kristályok” | D-033 |
| Stílus, iskola, képességfa-csomópont, mentett build-hely | a fejlődés tartalma (D-024 – D-026) |
| NPC-társ, társ-erősítés | D-023 tartalma |
| Unique, ereklye-pihentetési nap, Unique-védelem | pillér 7 |
| Telek, házméret, műhely, stand-hely | pillér 5 gazdasága |
| Sorban állás átugrása, elsőbbség eseményen vagy belépéskor | előny |
| Fizetős „battle pass” játékbeli jutalommal | előny; ha valaha lesz pass, csak kozmetikát adhat, és ez is CD-döntés |
| Karakter-átnevezés, realm-átköltözés, megjelenés-átszabás mint fizetős szolgáltatás | a D-033 szó szerint csak kozmetikát és karakterhelyet enged; ezek játékon belül érhetők el (átnevezés: 5.3; a többi a T10-ben) |

### 6.4 Nincs véletlen

- Minden bolti tárgy **közvetlenül, ismert áron** vásárolható; csomagnál a teljes tartalom előre látszik.
- Nincs fizetős loot-láda, nincs „rejtélyes kozmetika”, nincs sorsolás valódi pénzért, és nincs olyan játékbeli láda, amelyet
  pénzért lehetne nyitni.
- Időszakos ajánlat lehet, de **visszatér** (a „most vagy soha” nyomás kerülendő); az árak nem személyre szabottak.

### 6.5 Játékkal szerezhető kozmetika

| Szabály (javaslat) | Érték |
|---|---|
| Presztízs-kozmetika (krónika, Unique-árnyékmásolat, felfedezés, elsőként-eredmények, mesterremek, Ágmester-dísz) | **csak játékból**, soha nem kerül a boltba |
| A megjelenés-gyűjtemény teljes készlete | legalább **60%** csak játékkal szerezhető (drop, craft, felfedezés, hírnév, esemény) |
| Bolti témák | minden bolti kollekcióhoz tartozik legalább egy játékkal (pl. évadeseményen) szerezhető darab ugyanabban a témában |
| Kozmetika aranyért | NPC-festék, transzmog, a Divatmester-ág szettjei (4.3.3): a kozmetika a játékbeli gazdaságnak is része |

### 6.6 A karakterhelyek mellékhatásai (javaslat)

(D-040 szerint frissítve, 2026-11-30) A CD döntése: a fizetős karakterhely **semmilyen gazdasági vagy fejlődési előnyt** nem
biztosíthat. Az alábbi ellenszerek ezt valósítják meg (irány, D-043; a számok javaslatok). Az ingyenes helyek száma (itt 6, a
`CHARACTER.md` 7.1-ben 4) nyitott, a T10 dönti el.

A karakterhely önmagában nem erő, de egy MMO-ban rejtett előnyt adhat. Ezeket a szabályok semlegesítik:

| Rejtett előny | Ellenszer |
|---|---|
| Több mesterfok több karakterrel | **Mesterpecsét:** fiókonként és realmenként 3 (4.3.3) |
| Több napi/heti arany több karakterrel | a napi/heti feladatok **aranyjutalma fiókszinten plafonos**; a tapasztalat és a történet karakterenként jár |
| Több tárolóhely („öszvér”-karakterek) | bőkezű, **ingyenes fiókszintű közös bank** realmenként, így az öszvérkarakternek nincs értelme |
| Több Unique | fiókonként és realmenként legfeljebb 2 (3.3.2) |
| Több piaci stand | standbérlés fiókonként legfeljebb 2 |
| Több ház, műhely vagy termelőhely több karakterrel | (D-044 szerint frissítve, 2026-11-30) **fiókonként 1 ház** (D-044), a fiók minden karaktere használja; a fejlett műhely a fiók mesterfokaihoz igazodik (legfeljebb 3, D-040); a házi termelés plafonja a fiók egy házához tartozik [J] (`SOCIAL_HOUSING.md` 2.5, 4.4, 4.6) |
| Kevés ingyenes hely kényszerítő hatása | bőkezű alapkeret (javaslat: realmenként 6 ingyenes hely; a pontos szám és ár a T10 témája) |

### 6.7 Bolti ellenőrzőlista (minden új bolti tárgyhoz)

1. Csak megjelenés vagy karakterhely? (statot, funkciót, tárolót, időt nem ad)
2. Fiókhoz kötött és nem kereskedhető?
3. Közvetlen vásárlás, véletlen nélkül?
4. PvP-ben olvasható? (fegyvertípus-sziluett, páncélsúly, támadásjelzés nem téveszthető össze)
5. Van-e a témában játékkal szerezhető darab, és nem presztízs-kozmetika-e?

A listát a World Designer és a QA ellenőrzi; ha bármelyik pont „nem”, a tárgy nem kerülhet a boltba.

## 7. Halál és tárgyak [E: H-A irány]

A D-014 (prototípus: nincs veszteség) érvényes, amíg a T4/T5 nem dönt. Gazdasági javaslat: **H-A alapnak** (PvE-halál: −10%
tartósság a viselt tárgyakon), a H-B (a táskában lévő alapanyag 30–50%-a kiesik) csak kijelölt, önkéntes PvP-zónákban, ha a T5 akar
nyílt PvP-t. (A D-035 szerint PvP-zóna nincs, ezért a H-B tárgytalan.) Teljes loot (H-C) nem javasolt (D-023). A Unique **soha** nem esik ki.

## 8. Adat (vázlat – a Lead Programmer pontosítja)

A meglévő `{"entries": [...]}` formában, `snake_case` azonosítókkal (`PROGRESSION_TECH` 1.1).

| Fájl | Tartalom |
|---|---|
| `game/data/items/weapons.json`, `armor.json`, `jewelry.json` | tárgydefiníciók: `tier`, `base_power`/`defense`/`life`, `weight`, `appearance`, `base_value` (javítási díjhoz) |
| `game/data/items/materials.json`, `consumables.json` | alapanyagok (`floor_price`, `source`), fogyóeszközök |
| `game/data/affixes.json` | jegyek a `PROGRESSION_TECH` 1.6 `Modifier`-formájában |
| `game/data/uniques.json` | Unique-definíció: `acquire`, `echo_search` (a Visszhang-keresés nyomkészlete és hossza), `modifiers[]`, `appearance`, `shadow_appearance`, krónika-sablonok |
| `game/data/recipes.json` | `profession`, `branch` (vagy `null`), `min_level`, `inputs[]`, `subcomponent_slots[]`, `output`, `max_quality_off_branch`, `discovery` |
| `game/data/professions.json` | mesterségek, ágak, XP-görbe, `masteries_per_character` (2), `seals_per_account` (3), cooldownok, hírnév-szabályok |
| `game/data/loot_tables.json`, `vendors.json` | drop-táblák; NPC-árusok kínálata, sávszorzó |
| `game/data/economy.json` | **minden** díj, adó, sávszorzó, fenntartás, Unique-időzítés és infláció-küszöb (lásd alább) |

`economy.json` vázlata (a számok az 5.3 és a 3.3 javaslatai):

```json
{"schema_version": 1,
 "tier_mult": [0.3, 0.6, 1.0, 1.6, 2.5],
 "repair": {"rate": 0.15, "player_kit_rate": [0.6, 0.8]},
 "market": {"sale_tax": 0.05, "tax_band": [0.04, 0.08], "tax_step": 0.01, "listing_fee": 0.01,
            "listing_hours": 48, "remote_fee": 0.05, "buy_order_fee": 0.01, "stall_rent": [50, 150]},
 "orders": {"post_fee": 0.01, "broker_fee": 0.02, "npc_fallback_hours": 72},
 "housing": {"upkeep": [120, 300, 600], "neglect_weeks": 2},
 "travel": {"base": 2, "per_tier": 3, "same_region_mult": 0.5},
 "unique": {"silent_days_return": 45, "warn_days": [30, 40, 44], "dormancy_hours": 72,
            "active_day_minutes": 30, "afk_minutes": 5, "neutral_day_outage_hours": 4,
            "rest": {"min_days": 7, "max_days": 60, "yearly_days": 60, "yearly_count": 2},
            "renounce_cooldown_hours": 24, "security_lock_hours": 72, "restore_window_days": 30,
            "echo_lockout_days": 14, "per_account": 2},
 "inflation": {"i1_weekly_green": 0.03, "i1_weekly_red": 0.06, "i2_band": [0.9, 1.0]}}
```

(D-044 szerint frissítve, 2026-11-30) A `housing.upkeep` értékei **[J]**: a Vándorkamra 0 (D-044), a Kunyhó 120 vagy 60 nyitott
(`SOCIAL_HOUSING.md` 3.5, 10. pont 5.); a `housing` kulcs további mezőit (az elhanyagolt és az alvó állapot küszöbe, a házanként értett heti
termelési keret) a T7 5.9 és a `TECH_ARCHITECTURE.md` 9.2 sorolja fel.

**Átadás a Lead Programmernek (új igények):** (1) `unique_item` állapotmezők + `unique_custody` napló + feltételes UPDATE a
Visszhang-keresésre (3.3.9); (2) `character_activity_day` összesítés és semleges-nap számítás; (3) letét-számla a ledgerben a
megrendelésekhez és vételi megbízásokhoz; (4) a tárgypéldányon `maker` (karakterazonosító + név-pillanatkép) és `co_maker`
mező; (5) fiókszintű számlálók: pecsét, Unique, napi aranyplafon, stand; (6) `economy.json` séma a validátorban; (7) gyűjtőszerszám- és műhely-szerszámzat-kopás, céhszövetségi megbízások
súlyozott generálása a mesterségenkénti mutatókból (4.7.3); (8) a feltételes
módosító (`condition`) és a stat-réteg (az 1. változatból, változatlanul).

## 9. Döntésre vár (CD)

Csak az új, valóban nyitott kérdések; minden más javaslat a CD vétójáig munkairányként használható.

| # | Kérdés | Lehetőségek | Javaslat | Állapot (2026-11-30) |
|---|---|---|---|---|
| 1 | Gazdasági specializáció modellje (4.3.2) | V1 fiókszintű mesterség / V2 karakterhez kötött hosszú út / **V3 Mesterpecsét + mesterágak** | **V3:** karakterenként 2, fiókonként 3 mesterfok, mesterségenként egy ág csúcsa, karakterhez kötött mesterhírnév. Vele együtt a „Minden mesterség megéri” csomag (4.7): új kopó termékek (gyűjtőszerszám, műhely-szerszámzat) és a **céhszövetségi megbízások** mint új, kicsi, plafonos jutalomforrás (főleg jelvény) | **Eldöntve: D-040** (karakterenként 2, fiókonként 3 mesterfok); a „Minden mesterség megéri” csomag irányként (D-043) |
| 2 | Unique-aktivitás: mi állítja meg a számlálót (3.3.2) | **csak a hordozó karakter** aktív napja / a fiók bármely karakterének aktív napja | **Csak a hordozó karakter** (alt-parkolás ellen); a figyelmeztetés minden karakteren megjelenik | Irányként elfogadva: D-043 |
| 3 | Örökségátadás: átadhatja-e a hordozó az ereklyét egy céhtársának? | nem / igen, szigorúan | **Igen, de csak** évente 1×, legalább 30 napja hordozott ereklyével, céhtársnak, akinek fiókja ≥ 30 napos és nincs Unique-ja; 72 órás várakozás, biztonsági zár, nyilvános krónika-bejegyzés. (Ha a CD nem kéri, az indulásnál kimaradhat.) | **Eldöntve: D-040 – nem:** a Unique nem adható át |
| 4 | E-mail értesítés az ereklye halványulásáról (3.3.3) | csak játékon belül / **opt-in e-mail EU-s levelezőszolgáltatóval** | **Opt-in e-mail**; ez új külső szolgáltatás (adatfeldolgozási szerződéssel), ezért CD-jóváhagyás kell | Nyitott: új külső szolgáltatás, külön CD-jóváhagyás kell (AGENT_RULES 3.) [ellenőrizendő] |
| 5 | Dinamikus eladási adó (5.5) | **automatikus heti lépés 4–8% között, előre bejelentve** / csak kézi hangolás | **Automatikus**, szűk sávban, kikapcsolható adatkapcsolóval | Irányként elfogadva: D-043 |
| 6 | (D-044 szerint frissítve, 2026-11-30) A ház gazdasági szabályai (T7) | – | a fenntartás összegei, a hordozható szerszámzat és a padbér, a Unique kiállítása | **Eldöntve: D-044** (fiókonként 1 ház, fokozatok, büntetés nélküli fenntartás, azonos városi alapfunkció) és **D-045** (D-045 szerint frissítve, 2026-11-30: realmenként 1 ház, nincs lakótárs, a Unique szellemváltozata kiállítható); a többi nyitott: `SOCIAL_HOUSING.md` 10. pont |

## 10. Új fogalmak (javaslat – a CD döntése után kerülnek a `WORLD.md` szójegyzékébe)

| Fogalom | Jelentés |
|---|---|
| Sáv (tier, I–V) | A tárgy régióhoz kötött erőszintje, plafonnal. |
| Minőség (Durva, Rendes, Finom, Mesteri, Remek) | 90–115%-os szorzó egy sávon belül. |
| Jegy | Tárgyon lévő kis tulajdonság (affix), 0–2 db. |
| Jeles, Nevezetes, Unique | Ritkasági jelek: jegyes; jegyes + képességmódosító; szerverenként egyetlen. |
| Képességmódosító | Egy képesség viselkedését változtató tárgytulajdonság (2.4). |
| Hordozó | Az a karakter, akinél egy ereklye (Unique) éppen van. |
| Halványulás | Az ereklye inaktivitás miatti visszatérésének figyelmeztető szakasza (30–45. csendes nap). |
| Csendes nap / aktív nap / semleges nap | A halványulás-számláló napjai: nincs érdemi játék / van / szerverkiesés miatt nem számít. |
| Ereklye-pihentetés | Bejelentett távollét az Örökmécsesnél; az ereklye addig az ereklyetartóban nyugszik. |
| Dér-csend | A Fonatba visszatért ereklye 72 órás nyugalmi ideje, amíg az előző hordozó visszahívhatja. |
| Visszhang-keresés | A Fonatba visszatért ereklye újbóli megszerzésének rövidebb, sorsolt nyomú lánca. |
| Árnyékmásolat | Az előző hordozó statok nélküli, áttetsző kozmetikai másolata az ereklyéről. |
| Mesterfok | A mesterség 6–10. szintje; karakterenként egyszerre 2 készítő mesterségben. |
| Mesterpecsét | Fiókszintű keret: realmenként legfeljebb 3 mesterfok a fiók összes karakterén. |
| Mesterág, ágcsúcs | Egy mesterség három iránya; a 9–10. szint (csúcs) egyszerre csak egy ágban. |
| Fegyverkovács, Páncélkovács, Szerszám- és javítómester, Íjász-mester, Botfaragó, Műhelyépítő, Bőrvarga, Posztós, Divatmester, Gyógyszerész, Fegyverolaj-mester, Festékmester, Gyűrűmíves, Jegyvéső, Kőcsiszoló | A javasolt mesterágak (4.3.3). |
| Mesterség-kóstoló | Rövid kezdő feladat minden mester-NPC-nél, hogy az új játékos kipróbálja a mesterséget. |
| Céhszövetségi megbízás | Napi NPC-megrendelés a városi táblán, a kínálathiányos mesterségek felé súlyozva (4.7.3). |
| Műhely-szerszámzat | A műhelybónuszt (0/5/10) adó, használattal kopó berendezés (Fafaragó, Kovács). (D-044 szerint frissítve, 2026-11-30) A házhoz kötése vagy hordozhatósága [J] (`SOCIAL_HOUSING.md` 4.2). |
| Mesterjel | A craftolt tárgyon látható „Készítette: …” felirat és a készítő jele. |
| Mesterhírnév, Ágmester | A készítő karakterhez kötött hírneve; az ág legjobb 3 mesterének címe realmenként. |
| Közös mű | Több mesterember részegységéből készült tárgy, mindegyikük jelével. |
| Megrendeléstábla | A piactábla gyártási megbízásokat kezelő része, letéttel. |
| Közösségi alapítvány | Városi projekt, amelyre aranyat lehet adományozni (presztízs-nyelő). |
| Kosárindex | Rögzített árukosár heti mediáni eladási ára (inflációs indikátor). |
| Bányász, Erdész, Füvesember, Kovács, Fafaragó, Szabó, Alkimista, Ékszerész | A mesterségek. |
| Piactábla | Szerverszintű, kereshető index a városi standok kínálatáról. |
| Áldozati gyertya | Olcsó, craftolt kellék a stílus-szertartáshoz (D-028). |
