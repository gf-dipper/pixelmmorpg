# Karakterfejlődés – játéktervezői javaslat (TASK-D1)

> **Tulajdonos:** World Designer. **Állapot:** tervezési javaslat a CD-nek. **Semmit nem rögzít.** A CD a változatok közül választ, és a
> döntését a Technical Writer veszi fel a GDD-be.
> **Keretek:** GDD pillérek 1–12, D-013 (valós idejű akcióharc, tab-target nélkül), D-021 (gyógyulás), D-023 („a segítség előny,
> nem feltétel”), D-024 (felszerelés-alapú képességek, váltás harcon kívül, horizontális fejlődés, felfedezhető stílusok).
> **Technikai párdokumentum:** `docs/design/PROGRESSION_TECH.md` (Lead Programmer). Ez a dokumentum csak a játéktervezői oldalt írja le.
> **Utolsó frissítés:** 2026-11-30
>
> Minden szám (cooldown, sebzés, sugár, szintek) **javaslat**. A végleges értékeket a QA balansztesztje után rögzítjük.

## 1. Összefoglaló és tervezési célok

Nincs kaszt. A karakter abból áll, amit éppen visel és használ: a fegyver, a kiegészítő és néhány szabadon választott képesség adja
a harci eszköztárat. Minden fegyvernemben és mágiaiskolában külön mesteri szinted van. Ez használatból nő, és sosem vész el, ezért
a váltás harcon kívül pillanatok alatt megy, és nem jár büntetéssel. A különleges játékstílusokat (**stílusokat**) a világban kell
felfedezni: kombinációkból és titkokból nyílnak, és fel-le tehetők. A dokumentum **négy változatot** hasonlít össze (A–D). A **B**
változatot javaslom, a mesteri szinteket iskolánkénti kis fákként megjelenítve (a D változat erősségeiből átvéve).

**Tervezési célok** (a CD szavaiból és a pillérekből):

| # | Cél | Forrás |
|---|---|---|
| C1 | Ne egy kezdeti kasztválasztás döntsön el mindent. A karaktert a játékstílusodhoz építed. | CD, pillér 1 |
| C2 | Szabadon keverhető: közelharc + egy kedvenc varázslat, orvgyilkos + öngyógyítás harc közben. | CD |
| C3 | Ha megunod, könnyen változtatsz, és nem kell elölről kezdened. | CD, D-024 |
| C4 | Legyen felfedeznivaló: titkos stílusok, amelyeket a közösség térképez fel. | pillér 2, 3 |
| C5 | Egyedül is játszható. A csoport előny, nem feltétel. | CD, D-023 |
| C6 | Illeszkedjen a valós idejű harchoz: irányított képességek, telegraph, kitérés, pozicionálás. | D-013 |
| C7 | A maximális szint után szélesebb lehetőségeket adjon, ne csak nagyobb számokat. | pillér 11 |
| C8 | A felszerelés és a loot maradjon izgalmas, a kereskedelem pedig értelmes. | pillér 6, 7 |

## 2. A változatok

Közös alap minden változatban: **alaptámadás** (a mostani irányított támadás, J / bal egérgomb) + **kitérés** (K / Shift, i-frame) +
néhány aktív képesség + 1 **stílushely**. A képességek a nézési irányba hatnak (4 irány, D-008; módosítva: D-036), vagy a karakter körül. Célpont-rögzítés
nincs (D-013). A billentyűkiosztást a Lead Programmer javasolja.

### A változat – „A fegyver a kaszt” (rögzített fegyverkészletek)

- **Képességek:** a fő fegyver **3 rögzített** képességet ad, a kiegészítő **1**-et. Ezeken felül **1 szabad hely** van: ide gyógyító,
  mozgás- vagy segédképesség kerül bármelyik megtanult iskolából. Összesen **5 aktív** képesség.
- **Fejlődés:** fegyvernemenkénti mesteri szint (1–10), használatból. Új képességet nem ad, a meglévők *változatait* nyitja meg
  (például a Forgószél nagyobb sugárral vagy rövidebb cooldownnal).
- **Váltás:** fegyvercsere harcon kívül, bárhol. A szint megmarad.
- **Stílusok:** egy fegyver és egy iskola kombinációjához kötött passzív szabály, plusz egy képesség átalakítása.
- **Előnyök:** a legegyszerűbb tanulni és balanszolni. PvP-ben jól olvasható: látod a fegyvert, tudod, mire számíts.
- **Hátrányok:** a CD példái közül az „orvgyilkos tűzvarázslattal” csak 1 tűzképességet kap, a keverés szűk. A „fegyver a kaszt” érzés
  visszahozza azt, amit a CD nem akar.
- **Kockázat:** fegyvernemenként kialakul egy legerősebb fegyver, a többi kihal.
- **Harc / D-023:** jól illik. Az egyedüli játékhoz szükséges önfenntartás csak a szabad helyből jöhet, ezért az kötelezően gyógyítás
  lesz („kényszer-build”).

### B változat – „Fegyver + szabad helyek” (**javasolt**)

- **Képességek:**
  - **Fő fegyver:** megadja az alaptámadást és **2 helyet**, amelyekbe a fegyver saját képességlistájából (5–6 képesség) választasz.
  - **Kiegészítő** (pajzs, második tőr, tegez, mágikus fókusz): **1 hely** a saját listájából és egy kis passzív.
  - **Szabad helyek:** **2 hely**. Ide bármelyik *mágiaiskola* megtanult képessége kerülhet, fegyvertől függetlenül. Fegyverképesség
    nem, mert ahhoz kell a fegyver.
  - Összesen **5 aktív** képesség, plusz alaptámadás, kitérés és stílus.
- A mágusnak is van fegyvere: az iskola **botja** (tűzbot, dérbot, lámpásbot, gyökérbot). A bot alaptámadása elemi lövedék, és a bot
  2 helyére az iskola képességei kerülnek. A „tiszta mágus” így 5 helyből 5-öt tölthet meg egyetlen iskolával.
- **Fejlődés:** minden fegyvernemnek és iskolának saját mesteri szintje van (1–10), csak használatból: valódi, harcoló ellenfélen
  elért találat, gyógyítás vagy kontroll. Edzőbábun és megtámadhatatlan célponton nem nő (makrózás ellen). A szint **szélességet**
  ad, nem nyers sebzést (lásd 3.1).
- **Váltás:** harcon kívül bárhol (D-024). **Mentett összeállítások:** 3 profil (fegyver + kiegészítő + 5 hely + stílus), egy
  gombnyomással betölthetők. Semmi nem vész el: a mesteri szintek, a megtanult képességek és a felfedezett stílusok a karakterhez
  tartoznak. A stílus cseréjének helye kérdés a CD-nek (6. pont).
- **Stílusok:** külön stílushely. Feltétel: két mesteri szint kombinációja **és** egy világban elrejtett titok. Hatás: egy passzív
  szabály + 1–2 képesség átalakítása + egy látható aura/cím. **Minden stílusnak van ára** (egy tiltás vagy gyengítés), így oldalirányú
  választás, nem egyszerű erősödés.
- **Előnyök:** a CD mind a négy példája megépíthető (3.3). A fegyver és a loot értékes marad, mert a fegyver dönti el, *hogyan*
  harcolsz. A választás kezelhető (2 + 1 + 2 hely), a váltás olcsó.
- **Hátrányok:** a szabad helyek miatt egy-egy erős mágikus képesség mindenhol felbukkanhat (például „mindenki Mécsesfényt visz”).
- **Kockázatok és ellenszerük:**
  - *Egy legerősebb build:* a képességek szerepe eltér (sebzés, kontroll, védekezés, gyógyítás), az ellenfelek különböző dolgokat
    büntetnek (rohamozó, lövedékes, tömeg), a stílusoknak ára van. A balanszot rendszeresen mérjük (QA-szimuláció buildenként).
  - *Túl sok választás:* az új játékos egy karddal és 1 nyitott szabad hellyel kezd. A többi hely az első órában nyílik meg (Liss
    tanítja meg a kitérés után).
  - *MMO-közösség:* a buildek megoszthatók (build-kód), a stílusok felfedezése közösségi esemény. Egy „gyógyító kell a csapatba”
    kényszer nem alakul ki, mert a gyógyítás bárkinél ott lehet egy szabad helyen.
- **Harc / D-023:** minden fegyvernek van mozgás- vagy védekezőképessége, a 2 szabad hely pedig önfenntartást ad. Így egyedül is
  teljes értékű a karakter, csoportban pedig a szerepek kiegészítik egymást.

### C változat – „Nagy közös képességfa” (a fegyver csak bónusz) – *a CD kérésére*

> **D-024-eltérés:** a D-024 szerint „a felszerelés határozza meg a képességeket”. Ebben a változatban a fa határozza meg őket,
> ezért a D-024 módosítását igényelné.

- **Képességek:** egyetlen nagy, közös fa (Path of Exile-szerű háló). Hét iskolaág ered egy közös középpontból, a szomszédos ágak
  átmeneti csomópontokkal kapcsolódnak (például a tőr és a tűz között a „Parázspenge”). A csomópontok kétfélék: **aktív képesség**
  (ritkább, nagy csomópont) és **passzív** (kis csomópont: +sebzés egy címkére, cooldown, sugár). A pontokat a karakter fejlődése
  adja. Aktív helyből **6**-ot javaslok, mert itt nincs fegyverkötés.
- **A fegyver szerepe:** csak bónusz a képességek *címkéire* (tags). Például: tőr +20% a „közelharc” és „orvtámadás” címkére, bot +20%
  „varázslat”, pajzs +15% „védekezés”, íj +hatótáv a „lövedék” címkére. Bármit használhatsz bármivel, csak gyengébben.
- **Fejlődés:** karakterszint vagy tapasztalat → fapontok. Az iskolánkénti mesteri szint itt fölösleges, a fa maga a mesteri szint.
- **Könnyű váltás (D-024 szelleme):** a fa átrendezése (respec) harcon kívül **ingyenes**, és van **3 mentett fa-profil**. Ha a
  respec pénzbe vagy időbe kerül, a C3 cél sérül, és a játékosok internetes „optimális fák” alapján építkeznek, kísérletezés nélkül.
- **Áttekinthetőség:** ez a fő gyengesége. Egy 200 csomópontos fa új játékosnak döntésbénulás. Ellenszer: indulás után csak a
  kezdőkör (≈ 20 csomópont) látható, a többi felfedezés közben nyílik, és a kezdő szakaszban előre ajánlott útvonalak vannak
  („Harcos”, „Vadász”, „Mágus” ajánlás). Ez viszont visszacsempészi a kasztérzést.
- **Stílusok:** **rejtett csomópontok** a fában. Rejtve maradnak (vagy köd takarja őket), amíg a világban meg nem találod a titkot.
  Jól illik a felfedezéshez, de a fa-kalkulátorok (adatbányászás) gyorsan nyilvánossá teszik. Ellenszer: a csomópont *hatása* csak a
  felfedezés után kerül a kliensbe (szerveroldalon tartva).
- **Felszerelés és loot:** ha a fegyver csak +%, akkor egy új fegyver csak nagyobb szám. Ez gyengíti a pillér 6–7-et (kereskedelem,
  Unique tárgyak). Ellenszer: a fegyverek *egyedi passzívokat* vagy fa-csomópontot is adhatnak („+1 a Fagynóva csomópontra”,
  „a Tűzgolyó két részre válik”). Így a loot újra izgalmas lesz, de ez már a D változat felé mutat.
- **Előnyök:** a legnagyobb szabadság. Mély elméleti építkezés (theorycraft), hosszú távú célok, erős közösségi tartalom.
- **Hátrányok és kockázatok:** a legnehezebb balanszolni, mert a csomópontok kombinációi szorzódnak, és az ismert „egyetlen jó fa”
  minta (meta-útvonal) könnyen kialakul. Új játékosnak riasztó. PvP-ben rosszul olvasható: a fegyverből nem látszik, mit tud az ellenfél.
- **Harc / D-023:** a harcmodellel összefér (a képességek ugyanazok). Az egyedüli játékhoz az kell, hogy a kezdőkörben legyen
  önfenntartás.

### D változat – Hibrid: „a fa adja a képességet, a fegyver a formáját”

> **D-024-eltérés (részleges):** a képesség megszerzése a fából jön, a felszerelés a képesség *viselkedését* határozza meg.
> Pontosítani kellene a D-024 szövegét.

- **Képességek:** a fából (iskolánkénti ágak, nem közös háló) tanulsz **képesség-magokat**, például „Tűzcsapás”. A fegyver dönti el a
  formát:
  - **bot:** lövedék, amely becsapódáskor robban;
  - **tőr:** a következő 3 ütés égő pengével;
  - **íj:** tűznyíl, égő foltot hagy;
  - **kard:** ívben égő vágás.

  A kiegészítő *módosítót* ad: a fókusz +1 lövedéket, a pajzs a képesség után 1 s blokkot. **5 aktív** hely.
- **Fejlődés:** iskolánkénti ágak pontokkal, használatból. A fegyvernem mesteri szintje a *formák* változatait nyitja meg.
- **Váltás:** fegyvercsere bárhol harcon kívül, és **a képességeid megmaradnak, csak más formában**. Ez a legkönnyebb váltás mind
  közül. A fa átrendezése ingyenes, 3 profil.
- **Stílusok:** egy mag és egy forma ritka kombinációja nyitja őket („tűzmag tőrformában 100 ellenfélen + titok”), és a fa rejtett
  csomópontjaként jelennek meg.
- **Felszerelés és loot:** izgalmas marad: egy új fegyver új *formát* adhat a meglévő képességeidnek, egy Unique fegyver pedig teljesen
  egyedi formát.
- **Előnyök:** elegáns, sokféle kombináció, erős „én építettem” érzés. A CD példái természetesen megvalósulnak.
- **Hátrányok és kockázatok:** **a legdrágább.** Képesség × forma kombinációk: 7 iskola × 5 mag × 5 fegyverforma ≈ 175 viselkedés,
  mindegyiknek effekt, animáció, telegraph és balansz kell. Az art- és QA-terhelés többszöröse a B-nek. Nehezen olvasható is: ugyanaz
  a „Fagynóva” öt különböző dolgot jelenthet.
- **Harc / D-023:** jól illik, de a sok forma miatt az ellenfelek telegraph-olvasása (PvP) nehezebb.

### Összehasonlítás

| Szempont | A: fegyver = kaszt | **B: fegyver + szabad hely** | C: nagy fa, fegyver = bónusz | D: fa + fegyverforma |
|---|---|---|---|---|
| Szabadság (C1, C2) | alacsony | **magas** | nagyon magas | nagyon magas |
| Könnyű váltás (C3) | jó | **jó** (profilok) | jó, ha a respec ingyenes | **nagyon jó** |
| Áttekinthetőség új játékosnak | nagyon jó | **jó** | gyenge | közepes |
| Balansz-kockázat | alacsony | **közepes** | nagyon magas | magas |
| Felszerelés és loot értéke (C8) | magas | **magas** | alacsony (ellenszer kell) | magas |
| PvP-olvashatóság | nagyon jó | **jó** | gyenge | közepes |
| Fejlesztési költség (art, kód, QA) | alacsony | **közepes** | közepes (UI-nehéz) | nagyon magas |
| Illeszkedés a D-024-hez | igen | **igen** | **nem** (módosítani kellene) | részben |
| Stílusok helye | kombináció | **külön stílushely** | rejtett fa-csomópont | rejtett csomópont + forma |

**Javaslat: B**, két átvett elemmel:
1. A C/D változatból: a mesteri szintet **iskolánkénti kis fa** mutassa (5–8 csomópont, 3.1). Ezzel megvan az „építkezés a fában”
   érzés, de egy fa csak egy iskolát fed le, ezért nem bénít meg.
2. A D változatból később: egy-egy ritka vagy Unique fegyver **módosíthatja** a szabad helyek képességeit („ezzel a tőrrel a tűz
   képességek a pengére égnek”). Ez loot-izgalom a D költsége nélkül, az M3 után.

**Indoklás:** a B teljesíti a CD mind a négy példáját, megfelel a D-024-nek, közepes költségű, és a loot értékes marad. A C a CD
kérdésére adott őszinte válasz: a legnagyobb szabadságot adja, de a D-024 módosítását, nagy balanszkockázatot és nehéz belépést hoz.
Ha a CD-nek a „hatalmas fa” élménye a legfontosabb, a **D** a jobb út a C-nél, mert ott a fegyver értéke megmarad. Ennek az ára a
legnagyobb tartalomköltség.

## 3. Kezdő tartalom a B változathoz

### 3.1 Mesteri szint (iskolánkénti kis fa)

| Szint | Mit ad | Példa (Penge) |
|---|---|---|
| 1 | Az iskola első 2 képessége (a fegyverhez: az alaptámadás + 1 képesség) | Kardív, Pengeroham |
| 2, 3, 5 | Egy-egy új képesség a listába | Hárítás, Forgószél, Megtörő csapás |
| 4, 6, 8 | **Ágválasztás** egy képességre (két változat, bármikor átkapcsolható) | Pengeroham: hosszabb táv *vagy* a végén kábít |
| 7 | Az iskola kis passzívja (csak aktív használatkor) | a Hárítás sikere után 1 s-ig gyorsabb ütés |
| 10 | Cím, kozmetikai effekt; stílus-előfeltétel | „A Penge mestere” (pillér 8) |

- Nyers sebzést a mesteri szint **nem** ad. Egy új iskola ezért nem gyengébb, csak kevesebb opciója van, és ez teszi könnyűvé a váltást.
- **Felzárkózás:** ha egy iskola mesteri szintje alacsonyabb a legmagasabb szintednél, 2× gyorsabban nő. A második build így
  gyorsabban felhúzható.
- Javasolt tempó: a 1–5. szint iskolánként együttvéve ≈ 2–3 óra, a 6–10. szint lassú, hosszú távú cél.
- A nyers erő a felszerelésből jön (a fegyver minősége, crafting, Unique tárgyak). Kérdés a CD-nek, legyen-e globális karakterszint
  (6. pont). Eldöntve: D-037 (Vándorrang, nyers erő nélkül, `CHARACTER.md` 2.).

### 3.2 Fegyvernemek és iskolák (7: 3 fegyvernem + 4 mágiaiskola)

A feladat 4–6 iskolát kért. A CD négy példájához hét kell, ezért itt hét szerepel; az M3-ban csak 3 kerül játékba (7. pont).

Jelölések: **Hely** = F (fő fegyver), K (kiegészítő), Sz (szabad hely, csak mágiaiskola). **Telegraph** = mi jelzi a képességet az
ellenfélnek (PvP), és kitérhető-e. Cooldown (cd) másodpercben, javaslat. A képességek a nézési irányba hatnak.
Tile = 32 px.

**Penge** – egykezes kard; kiegészítő: **pajzs**. Közelharci frontvonal, reflexes hárítás.

| Képesség | Hely | Mit csinál | Telegraph / kitérhetőség | Szerep | cd |
|---|---|---|---|---|---|
| Kardív | F alap | A mostani irányított vágás (28×20 px) | 0,1 s; rövid, nehéz kitérni | sebzés | 0,35 |
| Pengeroham | F | 2 tile-os előrevetődés szúrással, az útvonalon sebez | 0,2 s guggolás; oldalra kitérhető | sebzés, mozgás | 6 |
| Forgószél | F | Vágás 360°-ban, r = 1,5 tile | 0,3 s pörgés-előkészítés; kisétálható | sebzés (tömeg) | 8 |
| Hárítás | F | 0,4 s-os ablak: az elölről jövő találat elmarad, a támadó 1 s-ig kábult | nincs; reflexpróba az ellenfél telegraph-jára | védekezés, kontroll | 10 |
| Megtörő csapás | F | Lassú, nehéz ütés, megszakítja az ellenfél windupját | 0,6 s felemelt kard; jól látható | kontroll | 12 |
| Pajzsfal | K | Tartva elölről blokkol (lövedéket is), közben fél sebességgel mozogsz | a pajzs látszik; oldalról, hátulról támadható | védekezés | – |
| Pajzslökés | K | Rövid lökés előre: hátralök, 0,8 s kábítás | 0,15 s; kitérhető | kontroll | 9 |

**Tőr** – tőr; kiegészítő: **második tőr** (dobótőrök). Orvgyilkos: hátba támadás, ki-be mozgás.

| Képesség | Hely | Mit csinál | Telegraph / kitérhetőség | Szerep | cd |
|---|---|---|---|---|---|
| Szúrássorozat | F alap | Gyors, rövid hatótávú szúrások | szinte nincs | sebzés | 0,25 |
| Árnylépés | F | 2,5 tile-os kitérés (i-frame-mel). Utána 2 s-ig a következő ütés hátulról 2× sebez | elhalványulás; nincs | mozgás, sebzés | 7 |
| Hátbaszúrás | F | Erős szúrás, 2,5× sebzés, ha az ellenfél háta mögül érkezik | 0,15 s | sebzés | 6 |
| Méregpenge | F | 6 s-ig a találatok mérget raknak (3 s, sebzés idővel) | zöld csillogás a pengén | sebzés | 14 |
| Füstbomba | F | 2 tile-os füst, 2 s-ig a lények elvesztik a célpontot; te láthatatlan vagy, amíg nem támadsz | felhő; PvP-ben a felhő látszik | védekezés | 18 |
| Dobótőr | K | Gyors lövedék, 5 tile, 1 s lassítás | 0,1 s; oldalra kitérhető | sebzés, kontroll | 4 |

**Íj** – íj; kiegészítő: **tegez**. Távolsági, kiting és területzárás.

| Képesség | Hely | Mit csinál | Telegraph / kitérhetőség | Szerep | cd |
|---|---|---|---|---|---|
| Nyílvessző | F alap | Lövedék, 8 tile. Tartva felhúzod: 0,6 s → 2× sebzés | íjhúzás; a vessző kitérhető | sebzés | 0,5 |
| Hátraugrás-lövés | F | 2 tile-t hátraugrasz, és közben lősz | nincs | mozgás, védekezés | 8 |
| Nyílzápor | F | 3×3 tile-os terület 4 tile-ra előtted, 0,8 s után nyílzápor | **talajjel 0,8 s**; kisétálható | sebzés (tömeg) | 10 |
| Átütő lövés | F | Egyenes lövés, minden ellenfélen áthatol | 0,4 s célzás, fénycsík | sebzés | 9 |
| Kötélcsapda | K | Csapda a lábad elé (max. 2). Aki rálép, 1,5 s-ig gyökerezik | PvP-ben halványan látszik | kontroll | 12 |
| Jelzőnyíl | K | A találat 6 s-ig megjelöli a célt: +15% sebzés minden forrásból (csapatszinergia) | jelölés a célon | támogatás | 15 |

**Tűz** – tűzbot; fókusz: **parázskő**. Robbanékony sebzés, területégetés. *Lore:* a spórák égnek, ezért Mohaszélen kedvelt. Erre
vigyázni kell (lásd a kockázatoknál).

| Képesség | Hely | Mit csinál | Telegraph / kitérhetőség | Szerep | cd |
|---|---|---|---|---|---|
| Szikra | bot alap | Lövedék, 7 tile | kitérhető | sebzés | 0,45 |
| Tűzgolyó | F/Sz | Lassú lövedék, becsapódáskor 1 tile sugarú robbanás | 0,4 s felkészülés; lassú, kitérhető | sebzés (tömeg) | 6 |
| Lángcsóva | F/Sz | Kúp előre 2 tile-on, 1 s-ig (közben lassan mozogsz) | látható kúp; kilépni belőle | sebzés | 10 |
| Parázsnyom | F/Sz | 4 s-ig a mozgásod és a kitérésed égő nyomot hagy | égő csík; ne lépj bele | sebzés, terület | 14 |
| Gyújtás | F/Sz | Érintésre meggyújt (4 s égés); ha a cél közben meghal, robban | 0,2 s; közelharci | sebzés | 8 |
| Lánggyűrű | K/Sz | Gyűrű körülötted, hátralök | 0,3 s izzás; kitérhető | védekezés, kontroll | 12 |

**Jég** (dérmágia) – dérbot; fókusz: **dérkristály**. Lassítás, fagyasztás, falak. (Hogy honnan ered a hagyomány, az a kontinens és a
kozmológia eldöntésére vár. Most csak iskola.)

| Képesség | Hely | Mit csinál | Telegraph / kitérhetőség | Szerep | cd |
|---|---|---|---|---|---|
| Jégszilánk | bot alap | Lövedék, 7 tile, 0,5 s lassítás | kitérhető | sebzés | 0,45 |
| Fagynóva | F/Sz | Körülötted r = 2 tile: sebzés és 1,5 s fagyás (a lény áll, ütési ablak) | 0,3 s dér a talajon; kitérhető | kontroll | 12 |
| Hóvihar | F/Sz | 4×4 tile-os vihar 4 tile-ra előtted, 4 s-ig sebez és 40%-kal lassít | **talajjel 0,6 s**; ki lehet menni | sebzés, kontroll | 16 |
| Jégfal | K/Sz | 3 tile széles fal előtted 4 s-ig, utat és lövedéket zár (a Spóra-sortűz ellen!) | 0,3 s; a fal látszik | védekezés, kontroll | 14 |
| Jégpáncél | F/Sz | 3 s-ig −50% sebzés, de −30% mozgás | látható jégréteg | védekezés | 18 |
| Jégcsúszás | F/Sz | 3 tile-os csúszás egyenesen, jeget hagy, amely lassítja az ellenfelet | nincs | mozgás | 9 |

**Fény** – lámpásbot; fókusz: **lámpás**. Gyógyítás, védelem, a micélium ellen. A lámpásőrzők hagyománya (WORLD 2.1).

| Képesség | Hely | Mit csinál | Telegraph / kitérhetőség | Szerep | cd |
|---|---|---|---|---|---|
| Fénynyaláb | bot alap | Rövid sugár 4 tile-ig | fénycsík; kitérhető | sebzés | 0,5 |
| Mécsesfény | F/Sz | 0,8 s állás után r = 1,5 tile körben 25 HP gyógyulás (neked és a társaknak) | **0,8 s, közben mozdulatlan, sebezhető**; PvP-ben megszakítható a Megtörő csapással | gyógyítás | 12 |
| Fénysziget | F/Sz | 2×2 tile-os lámpásfény 6 s-ig: benne 3 HP/s gyógyulás, a spóralények kerülik | látható fénykör | gyógyítás, terület | 20 |
| Vakító villanás | F/Sz | Kúp előre: 1 s vakítás, az ellenfél windupja félbeszakad | 0,2 s felvillanás | kontroll | 14 |
| Oltalom | K/Sz | 4 s-os pajzs (20 HP elnyelés) a nézési irányban 3 tile-on belül legközelebbi társra; ha nincs ilyen, rád. Nem célpont-rögzítés | aranyburok | védekezés | 12 |

**Természet** – gyökérbot; fókusz: **magtok**. Gyökerek, tövisek, lassú gyógyulás. *Lore-feszültség:* az erdő élő oldala, amelyen a
micélium is él (a 4. rejtett stílus horga).

| Képesség | Hely | Mit csinál | Telegraph / kitérhetőség | Szerep | cd |
|---|---|---|---|---|---|
| Tüskemag | bot alap | Lövedék, 6 tile | kitérhető | sebzés | 0,45 |
| Gyökérfonat | F/Sz | Repedés egyenesen előre (5 tile): az első ellenfél 1,5 s-ig gyökerezik | **0,4 s repedő talaj**; oldalra kitérhető | kontroll | 10 |
| Mohaburok | F/Sz | 6 s alatt 30 HP gyógyulás (csak magadon), mozgás közben is | zöld moha | gyógyítás | 15 |
| Tövisbokor | F/Sz | Lerakott bokor 8 s-ig: sebzi és lassítja az áthaladókat | látható | terület, kontroll | 14 |
| Szélroham | K/Sz | Széllökés kúpban: hátralök, lövedékeket térít el | 0,2 s; kitérhető | védekezés, kontroll | 11 |
| Vadonjárás | F/Sz | 4 s-ig +30% sebesség, átjutsz a bokrokon és lassító talajon | levélörvény | mozgás | 16 |

**Gyógyítás harc közben:** a D-021 3. pontja szerint („harc közben nincs gyógyulás”) ez az M1-ben tilos. A CD most kifejezetten kéri
(„healelni magad csata közben”). Javaslat: a passzív regeneráció maradjon harcon kívüli, az **aktív képességből jövő** gyógyítás harc
közben is működjön. Ez a D-021 kiegészítése, ezért CD-döntés (6. pont). A boss-hossz célja (D-020: 60–120 s) a gyógyítással együtt
mérendő.

### 3.3 Példa-összeállítások (a CD példái)

| Build | F (fő fegyver: alap + 2) | K (1) | Sz (2) | Hogyan játszik |
|---|---|---|---|---|
| **Kardos harcos gyógyítással** | Kard: Kardív · Pengeroham · Hárítás | Pajzs: Pajzslökés | Mécsesfény · Oltalom | Elöl áll, a telegraphra Hárítással felel, a kábított ellenfelet üti. A Spóraanya 1,2 s-os visszaállási ablakában vagy a Pajzslökés kábítása alatt áll meg Mécsesfényre. Csoportban az Oltalommal védi a társat. |
| **Orvgyilkos tűzvarázslattal** | Tőr: Szúrássorozat · Árnylépés · Hátbaszúrás | Második tőr: Dobótőr | Parázsnyom · Gyújtás | Árnylépéssel a lény mögé kerül, Hátbaszúrás. Kitérés közben Parázsnyomot húz, a Gyújtott cél halála robban (tömegre jó). Öngyógyítás nélkül: ha kell, a Gyújtást Mohaburokra cseréli. |
| **Tiszta mágus: jég nova + blizzard** | Dérbot: Jégszilánk · Fagynóva · Hóvihar | Dérkristály: Jégfal | Jégpáncél · Jégcsúszás | Távolról lassít; ha közel jönnek, Fagynóva és Jégcsúszással kifarol. A Hóvihart a folyosóra teszi (Spórakripta, 2 tile széles folyosók!). A Jégfal elnyeli a Spóra-sortüzet. Egyedül játszva a Jégcsúszás helyére Mécsesfény is kerülhet. |
| **Íjász természetmágiával** | Íj: Nyílvessző · Hátraugrás-lövés · Nyílzápor | Tegez: Kötélcsapda | Gyökérfonat · Mohaburok | Klasszikus kiting: Gyökérfonattal megállítja a rohamozót (Kriptaspórás), csapdát tesz a folyosóba, hátraugrik és lő. A Mohaburok mozgás közben gyógyít, ezért nem kell megállnia. |
| *(csoport)* Lámpás gyógyító | Lámpásbot: Fénynyaláb · Mécsesfény · Fénysziget | Lámpás: Oltalom | Vakító villanás · Jégfal | Tiszta támogató, de egyedül is boldogul: a Fénysziget tartós gyógyulás, a Vakító villanás megszakítja a támadást. |

## 4. Rejtett stílusok (vázlat)

> Bizalmas tervezési információ: a játékosnak nem kommunikáljuk. A stílusok neve és a feltételek javaslatok. Végleges felvételük a
> `WORLD.md` 7. pontjába a CD választása után történik.

A stílus felvétele egy szertartás, a levétele bármikor (a helye: 6. pont). A felfedezés karakterhez kötött és végleges. **Egyszerre
1 stílus** javasolt. Mindegyiknek van ára.

### 4.1 Lámpásőrző (`hidden_lampwarden`)
- **Lore:** a régi lámpásőrzők lámpásjelekkel pecsételték le a kriptát (WORLD 2.1). A rend tudása elveszett, csak Edra őrzi a
  lángot (a harmadik párbeszédsora: „ezért ég ez a láng már háromszáz éve”).
- **Felfedezés (Mohaszél):**
  1. Fény mesteri szint ≥ 4.
  2. A Spórakripta 4 lámpásjel-reliefjét (ma díszlet) fénnyel kell megérinteni: Fénynyaláb vagy Mécsesfény mellettük. Mindegyik egy
     sornyi régi fogadalmat mutat.
  3. A fogadalom után Edra új sort mond, és lángot ad egy kézilámpásba.
  4. A lángot az Örökmécsestől a Micéliumszentély kihunyt lámpásoltáráig kell vinni úgy, hogy **nem ér találat**: ha megsebződsz, a
     láng kialszik, és újra kell kezdeni. Ez a kitérés-tudás próbája.
  5. Az oltár újragyújtása után Edra a mécsesnél felveszi a rendbe.
- **Hatás:**
  - kiegészítőként csak lámpás viselhető, ez lesz a „hordozható mécses”;
  - 1,5 tile-os aura: a spóralények lassabbak benne, és nem gyógyulnak;
  - a Fénysziget a micéliumlényeket 0,5 s-ra kábítja, amikor belépnek;
  - a kihunyt lámpásjelek a világban újragyújthatók, és rejtett utakat nyitnak (felfedezési jutalom, nem erő).
- **Ár:** a tűziskola képességei nem használhatók („a lámpásőrző lángja nem pusztít”), és a lámpás kiegészítő kötelező.

### 4.2 Parázstáncos
- **Lore:** egy legendás vadász, aki égő tőrökkel tisztította meg a Rengeteg egy részét. A Suttogó Rengeteg egyik öreg fája
  (`tree_old`) feketére égett, a tövében egy elszenesedett napló van.
- **Felfedezés:** Tőr ≥ 4 és Tűz ≥ 4. A napló megtalálása után 30 spóralényt kell megölni úgy, hogy a halálos ütés előtti 2 s-ban
  kitérést használtál (a „tánc” próbája). Utána a napló utolsó oldala elárulja a mozdulatot.
- **Hatás:** a kitérés minden esetben rövid parázsnyomot hagy. Az Árnylépés utáni első ütés meggyújt. A Parázsnyomban állva a kitérés
  cooldownja −25%.
- **Ár:** −15% maximális HP, és pajzs nem viselhető.

### 4.3 Spóraszavú (kánon-kérdés, CD-döntés kell)
- **Lore:** a „fény kontra micélium” másik oldala. A micélium nemcsak pusztít, hanem *emlékszik*: a holtakat elnyelve az emlékeiket is
  őrzi. Aki meghallja a suttogást, beszélhet vele.
- **Felfedezés:** Természet ≥ 5.
  1. A Suttogó Rengeteg 3 öreg fája mellett 10 s-ig mozdulatlanul, fényképesség nélkül kell állni (a „suttogás” meghallgatása).
  2. A Spóraanya legyőzése után a Micéliumszentély spóraszívét megérinteni, fény nélkül.
- **Hatás:**
  - a közönséges spóralények nem támadnak meg elsőként (a bossok és az elitek igen);
  - a Természet-képességekkel megölt ellenfélből spórafelhő száll fel, amely a közelieket sebzi;
  - különleges párbeszédek a micélium „emlékeivel” (lore-felfedezés).
- **Ár:** fényképességek nem használhatók. Az Örökmécses nem gyógyít, amíg a stílust viseled (a falusiak gyanakodnak, Edra elfordul).
  Az újraéledés megmarad (D-014).
- **Miért kánon-kérdés:** azt állítja, hogy a micélium nem csupán ellenség. Ez a W-003 („fény kontra micélium”) értelmezését bővíti.

## 5. D-023 a gyakorlatban

| Elem | Javaslat |
|---|---|
| **Egyedül játszható alapok** | Minden fegyvernemnek van mozgás- vagy védekezőképessége, és minden mágiaiskolában van önfenntartás vagy kontroll (Mohaburok, Mécsesfény, Jégpáncél, Lánggyűrű). Történet, mesteri szintek és stílusok: mind egyedül megszerezhetők. Egyik stílus sem kér csoportos feltételt. |
| **Alkalmazkodó dungeonök** | A lények HP-ja és a csoportméret együtt skálázódik (1–5 fő). Egyedül *kevesebb* lény jön, nem erősebb egy. A bossmechanikák egyszemélyes változata ugyanazt a telegraphot tartja meg, de több időt hagy rá (például a Spóraanya csapása egyedül 1,0 s, csoportban 0,8 s). A jutalom egy főre számolva azonos. |
| **Nyílt világfőnök-esemény** | Nincs „tag” (aki először üt, nem viszi el). Aki részt vesz (sebzés, gyógyítás, kontroll, feléleszti a társat), az hozzájárulás arányában kap jutalmat. A főnök HP-ja a jelenlévők számához igazodik. Hirdetés a régió minden mécsesénél, így kevés játékos is összetalál. |
| **Bérelhető NPC-társak** | A falu mécsesénél bérelhetők, aranyért. **Egyedül max. 2 társ**, valódi játékos belépésekor egy társ távozik. **Szerepek:** *Lámpásnovícia* (gyógyító kísérő: Mécsesfény, Oltalom), *Falusi őr* (pajzsos védő: magára vonja a lényeket, Pajzsfal), *Felderítő* (íjász: Kötélcsapda, Jelzőnyíl; Liss tanítványa). Egyszerű AI: követ, kitér a talajjelekből, a saját szerepét játssza. Lootot nem vesz el. Gyengébbek egy jó játékosnál, de a dungeon teljesíthető velük. Kérdés a CD-nek, hogy NPC-társakkal elért eredmény számíthat-e szervertörténelmi „elsőként”-nek (6. pont). |
| **Crafting: értékes, de nem kötelező** | Az NPC-kovács és -árus fix áron, alapminőségű felszerelést ad: ezzel minden tartalom teljesíthető. A játékos-mesterember *jobb minőséget* (felső minőségsáv), *ritkább árut* (stílusokhoz illő fegyvertípusok, kozmetika) és *javítást/fejlesztést* ad, kedvezőbb áron. A specializáció korlátozott (például 2 fő mesterség mesterfokon), ezért a játékosok egymásra utalnak, de nincsenek rákényszerítve. (A konkrét gazdasági szabály CD-jóváhagyást igényel, ez itt csak irány.) |

## 6. Döntésre vár (CD)

| # | Kérdés | Lehetőségek | Javaslat |
|---|---|---|---|
| 1 | Melyik változat? | A / B / C (nagy fa) / D (fa + forma) | **B**, iskolánkénti kis fákkal |
| 2 | Hány aktív képességhely? | 4 (2+1+1) / **5 (2+1+2)** / 6 | 5 |
| 3 | Gyógyíthat-e a képesség harc közben? (a D-021 kiegészítése) | igen, csak képességből / nem | **igen**; a passzív regeneráció marad harcon kívüli |
| 4 | Hol cserélhető a *stílus*? (fegyver és képesség: bárhol harcon kívül, D-024) | bárhol harcon kívül / **csak mécsesnél** | mécsesnél (lore-szertartás, kevesebb „minden harc előtt stílust cserélek”) |
| 5 | Hány stílus lehet aktív egyszerre? | **1** / 2 | 1 |
| 6 | Legyen-e globális karakterszint? | nincs, csak mesteri szint + felszerelés / alacsony plafonú szint (például 20) | **nincs** (a pillér 11 és a könnyű váltás miatt); a régiók nehézségét a felszerelés minősége jelzi. **Felváltva: D-037** (Vándorrang, `CHARACTER.md` 2.) |
| 7 | Képesség-erőforrás | **csak cooldown** / mana vagy energia | M3-ban csak cooldown, az erőforrást később döntjük el |
| 8 | Célzás | **nézési irány, 4 irány** (mint ma) / egérrel szabad irány | M3-ban 4 irány; az egeres célzást a PvP-prototípus előtt újra kell tárgyalni (Lead Programmer) |
| 9 | Spóraszavú-stílus: lehet-e a micélium „játszható oldal”? | igen / nem | igen, de a CD kánon-döntése kell (W-003 értelmezése) |
| 10 | NPC-társakkal elért „elsőként legyőzte” számít-e a szervertörténelemben? | igen / külön kategória / nem | **külön kategória** |

## 7. Az M3-hoz javasolt prototípus-kör (legkisebb játszható szelet)

**Tartalom:** **Penge** (+ pajzs) és **Íj** (+ tegez) fegyvernem, **Fény** iskola, **Lámpásőrző** stílus. Ez lefedi a „kardos harcos
gyógyítással” buildet és egy távolsági buildet. A lámpásőrző felfedezése a már meglévő M1-helyszínekre épül (reliefek, Edra,
Örökmécses, szentélyoltár). Új helyszín nem kell.

| Mit kell bizonyítani | Hogyan |
|---|---|
| Szabad építés | 2 fegyver × 5 Penge/Íj-képesség, 2 szabad hely 5 Fény-képességből. Legalább 3 eltérő build játszható. |
| Könnyű váltás | Harcon kívüli csere bárhol, 3 mentett profil, semmi nem vész el. |
| Fejlődés használatból | Mesteri szint 1–5 (a 6–10 később), egy ágválasztás (4. szint). |
| Felfedezés | A Lámpásőrző teljes lánca (4.1), a reliefek interakcióval. |
| Harc | Játékos-lövedék (íj), irányított talajjel (Nyílzápor), gyógyítás harcban, kábítás és blokk a lényeken. |
| Balansz | QA: a Spóraanya-harc minden buildnél egyedül 60–120 s (D-020). Egyik build sem lehet 30%-nál gyorsabb a mediánnál. |

**Kívül marad:** a további 4 iskola, a többi stílus, az NPC-társak, a crafting és a multiplayer (M2). Az NPC-társ lehet egy
**M3b**-kör, ha a CD a D-023 bizonyítását korán kéri.

## 8. Új fogalmak (javaslat – a CD döntése után kerülnek a `WORLD.md` szójegyzékébe)

| Fogalom | Jelentés |
|---|---|
| Stílus | Felfedezhető, fel-le tehető rejtett specializáció (D-024). |
| Mesteri szint | Fegyvernemenkénti vagy iskolánkénti, használatból növő szint (1–10). |
| Penge, Tőr, Íj / Tűz, Jég (dérmágia), Fény, Természet | A javasolt kezdő fegyvernemek és mágiaiskolák. |
| Tűzbot, dérbot, lámpásbot, gyökérbot | Az iskolák fő fegyverei. |
| Parázskő, dérkristály, lámpás, magtok | Az iskolák kiegészítő fókuszai. |
| Lámpásőrző (stílus) | A fény őreinek rejtett stílusa (`hidden_lampwarden`). |
| Parázstáncos | Tőr + tűz rejtett stílus, a Suttogó Rengeteg égett fájához kötve. |
| Spóraszavú | A micéliummal „beszélő” rejtett stílus (kánon-kérdés). |
| Lámpásnovícia, Falusi őr, Felderítő | Bérelhető NPC-társak szerepei. |
| Spóraszív | A Micéliumszentély érinthető központja (a Spóraszavú-stílus feltétele). |
