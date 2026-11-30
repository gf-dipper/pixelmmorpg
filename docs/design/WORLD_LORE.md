# Világ és lore – tervezési dokumentum (T1, 2. változat)

> **Tulajdonos:** World Designer. **Állapot:** a CD döntései (GDD **D-030**, **D-031**, 2026-11-30) rögzítve, az új részletek
> **javaslatok**. A rögzített pilléreket a `docs/WORLD.md` 1. pontja (W-004 – W-008) tartalmazza, ez a dokumentum kidolgozza őket.
> **Keretek:** GDD pillérek 1–12, D-014 (újraéledés), D-019 (Aldmor, Mohaszél, „fény kontra micélium”), D-023 (egyedül is
> teljesíthető), D-024 – D-029 (felszerelés-alapú fejlődés, 7 iskola, stílusok, stílusváltás az Örökmécsesnél), D-030 (a Három Erő
> és a világ pillérei), D-031 (a szerverdöntések nem zárnak ki tartalmat), D-032 (tárgy- és gazdasági irány).
> **Kapcsolódó:** `docs/design/PROGRESSION.md` (iskolák, stílusok), `docs/design/ITEMS_ECONOMY.md` (Unique), `docs/world/*.md` (az M1
> helyszínei).
> **Utolsó frissítés:** 2026-11-30
> **CD-döntések (2026-11-30):** D-037 (Vándorrang: régiót nem zár, a régiók fokozatot kapnak, 5.3), a 12. pont javaslatai
> irányként (D-043).

Jelölés: **[K]** = elfogadott kánon (W-001 – W-008, D-019, D-030, D-031) · **[I]** = irányként elfogadva, munkaverzió (D-030) ·
**[J]** = új javaslat (CD-jóváhagyásra vagy későbbi pontosításra vár) · Fokozat: **I–V** (nehézség; lásd 5.3).

**A CD pontosításai (2026-11-30), amelyekhez a dokumentum minden szakasza igazodik:**
1. A szerverek közösségi döntései alakítják a régiók történetét, de **véglegesen nem zárnak ki teljes tartalmat**. A korábbi
   régióállapotok más módon továbbra is felfedezhetők (→ 8. pont).
2. A Három Erő és a hét képességiskola kapcsolatát pontosan ki kell dolgozni (→ 3. pont).
3. A micélium **erkölcsileg semleges, titokzatos erő** marad, nem egyszerűen gonosz fertőzés (→ 4. pont).

**Változások az 1. változathoz képest:** a 2.A kozmológia rögzítve, a B és a C a függelékbe került. Új szakaszok: 3. (a Három Erő és
a hét iskola), 4. (a micélium semlegessége), 8. (szerverdöntések és a régiók emlékezete). A frakciók, a régiók és a Q-016 szövege a
semleges micéliumhoz igazodik. A stílusok térképe a 3.6 pontba került.

## 1. Összefoglaló

**Aldmor [K]** egy körforgásban élő világ, amelyet **három őserő [K]** alakít: a **Láng** gyújt, a **Fonat** visszavesz és emlékezik,
a **Dér** megőriz és csendet hoz. Egyik sem jó vagy gonosz. Minden korszakot egy láng gyújt meg, és minden korszakot a Fonat nyel el.
Ennek a Fonatnak a teste a föld alatti **micélium [K]**: nem ellenség, hanem a világ emlékezete és lebontó, visszaforgató szerve.
Ami elpusztul, azt a fonal megőrzi: a holtak emlékei a gombahálóban élnek tovább.

A mostani, **Ötödik Lángkor** öregszik. A szent lángok halványulnak, a régi pecsétek kihunynak, és a háló ott is mozgolódni kezd, ahol
eddig aludt. Ebben a világban jelennek meg a **kötött vándorok [K]** (a játékosok): emberek, akiket a lángok a halálból is
visszahívnak. Nem választott hősök, hanem *sokan vannak*, és senki sem tudja, miért éppen most. Ők térképezik fel a világot, és az ő
döntéseik írják a korszak fejezeteit. Ezek a döntések szerverenként mások, és a **Szerverkrónika [K]** őrzi őket (pillér 8). Egy
döntés megváltoztatja a régió jelenét, de semmit nem töröl el véglegesen: amit a Fonat egyszer látott, arra emlékszik (D-031).
A szerver legritkább kincsei, a Unique tárgyak, az **Elnyelt Korok ereklyéi [K]**: négy elmúlt civilizáció emlékei.

**Hangulat (5 kulcsszó):** lámpásfényes · elmúló · titokzatos · élő vadon · reményteli.

A kontraszt a hangulat lényege: meleg, emberi fény a nagy, öreg, lassan lélegző sötétben. A sötét nem gonosz, csak idegen és
türelmes. A világ nem a „jó a gonosz ellen” története, hanem az, hogy „mit őrzünk meg, és mit engedünk el”.

## 2. Kozmológia: a Három Erő [K – D-030, W-004]

### 2.1 Az erők

| Erő | EN | Lényege | Ami a világban jelöli | Amit a félelem mond róla | Amit a tisztelet mond róla |
|---|---|---|---|---|---|
| **Láng** | the Flame | keletkezés, változás, akarat | tűz, fény, szent lángok, a vér melege, a szándék | „mindent felemészt” | „életet gyújt, és visszahív” |
| **Fonat** | the Weave | bomlás, emlékezet, visszaforgatás | a micélium, a gomba, a korhadás, a termőföld, az álom | „elnyeli a holtakat” | „semmit nem felejt, és mindent visszaad” |
| **Dér** | the Rime | csend, megőrzés, szünet | jég, hideg, kő, a mozdulatlanság, a korszakok közötti csend | „megfagyasztja az életet” | „megóvja azt, ami múlandó” |

- **Egyik erő sem jó vagy gonosz [K].** Mindegyik nélkülözhetetlen, és mindegyik túlsúlya baj: a Láng Fonat nélkül felperzsel (nincs
  visszaforgatás), a Fonat Láng nélkül mindent elnyel (nincs új kezdet), a Dér a kettő nélkül mozdulatlan, halott csend.
- **Istenek nincsenek, csak erők és ereklyék [K].** A kultúrák megszemélyesítik őket (a falvakban „Anya-Láng”, a lápon „a Nagy Fonó”,
  Dérbércen „a Hallgatag”), de a játék sosem mondja ki, kinek van igaza.
- **Nyelvezet:** a játékban senki nem beszél „három erőről” vagy „rendszerről”. A népek a lángról, a fonalról és a dérről beszélnek,
  a saját hitük szavaival. A szerkezetet a játékosok rakják össze (a jelírásokból, a reliefekből és a mesteri szintekből, 3. pont).

### 2.2 A körforgás [K]

```
        ┌─────────────► LÁNG gyújt ────────────────┐
        │          (egy korszak születik:          │
        │           élet, városok, akarat)         ▼
   DÉR csendje                                FONAT visszavesz
   (szünet a korszakok                        (ami elhal, azt lebontja,
    között; ami fontos,                        és emlékként megőrzi)
    megőrződik)                                    │
        ▲                                          │
        └──────── ELNYELÉS: a láng elfogy, ◄───────┘
                  a Fonat az egész korszakot
                  „hazaviszi”
```

Aldmor most az **Ötödik Lángkorban [K]** él. A négy korábbi korszak (az **Elnyelt Korok [K]**) civilizációi a Fonatban élnek
tovább emlékként, a Dér által megőrzött romokban és az **ereklyékben** (9.4).

### 2.3 A kötött vándorok helye a kozmológiában [K – W-005]

A kötött vándor a szent lángokhoz kötött ember. Ha meghal, a láng visszahívja (D-014). A kötés kettős: **a Láng visszahívja, a Fonat
ismeri.** Minden halál nyomot hagy a hálóban, ezért a vándorok olyasmire is képesek, amire más halandó nem: beléphetnek a Fonat
emlékeibe (Fonatemlék, 8.2). Hogy a lángok miért kötnek most egyszerre ennyi idegent, az a fő történet első nagy rejtélye (7.2).

### 2.4 A „fény kontra micélium” helye (W-003 értelmezése) [K]

A W-003 „fény kontra micélium” kerete érvényes, de **helyi, emberi nézőpont**: Mohaszél falvai így élik meg a Láng és a Fonat
határán zajló súrlódást. A világ alaptörvénye a Három Erő egyensúlya. A játékos Mohaszélen a falu szemével látja a micéliumot
(veszély a kripta mélyén), később egyre több nézőpontot ismer meg (lápiak, dérőrök, Spóraszavú-stílus). A slice története így
változatlanul igaz marad, csak a világ nagyobb lesz körülötte (4.3).

### 2.5 Nyitott réteg: a lángok és az emlékek [J – nyitott kérdés, 12. pont]

Az elvetett C kozmológiából (A. függelék) egyetlen elem lehet még releváns: az a rejtett, endgame-szintű felfedezés, hogy **a szent
lángok emlékkel is táplálhatók**. Az Örökmécses háromszáz éves égése mögött talán az áll, hogy a lámpásőrzők a holtak emlékeiből
is „olajat” vontak ki a Fonattól. Ez nem a teljes igazság, és nem teszi a fényt gonosszá: kérdést vet fel (ki kitől vesz, és mit
ad vissza?), amelyről a játékosok vitatkozhatnak. A semleges micélium (W-006) ezt a réteget erősíti, mert a Fonat így nem áldozat és
nem gonosz, hanem egy alku másik fele. Ha a CD megtartja, csak az V. fokozatban, töredékesen bukkanjon fel. Ha elveti, a Lámpásőrzők
titka (6.2) egy másik rejtéllyel pótolható (például az Ötödik Gyújtás valódi körülményeivel).

## 3. A Három Erő és a hét iskola [J – a CD kérésére kidolgozva]

### 3.1 Alapelv

- **A négy mágiaiskola egy-egy erőből merít.** A mágus nem birtokolja az erőt, hanem *kölcsönveszi*: a bot és a fókusz hangolja rá.
- **A három fegyvernem (penge, tőr, íj) halandó mesterség.** Erőt nem használ: a test, a kéz és a hagyomány tudása. Ezért bárki
  forgathatja, és ezért köti össze az erőket a stílusokban.
- **Egy iskola nem az erő „jó” vagy „rossz” oldala**, hanem az erő egy *módja*. A tűz és a fény ugyanannak a Lángnak két arca: az
  egyik a változást, a másik a megtartó akaratot hangsúlyozza.
- **Árnyalat:** két iskola a fő erején kívül egy második erő árnyalatát is hordozza. Ez magyarázza, miért gyógyít a fény és a
  természet, és kitölti a Három Erő háromszögét (3.3).

### 3.2 Az iskolák és az erők

| Iskola | ID (javaslat) | Forrás | Árnyalat | A lore magyarázata (mi az iskola lényege) | Hogyan magyarázza a képességeket (PROGRESSION 3.2) |
|---|---|---|---|---|---|
| **Tűz** | `fire` | **Láng** | – (tiszta) | A Láng mint **emésztő változás**: ami ég, átalakul. A legrégebbi és legvadabb mágia. | Robbanás (Tűzgolyó), égés (Gyújtás), terjedés (Parázsnyom, Lángcsóva): a változás nem áll meg. A Lánggyűrű az akarat határa: „ne gyere közelebb”. |
| **Fény** | `light` | **Láng** | **Dér** | A Láng mint **megtartott akarat**: a láng, amely nem fogyaszt, hanem világít és visszahív. A Dér árnyalata „megőrzi” a lángot: ezért ég az Örökmécses háromszáz éve. | Gyógyítás (Mécsesfény, Fénysziget): a Láng újrakezdése a sebben. Védelem (Oltalom): a Dér megtartó csendje. Vakítás (Vakító villanás): az akarat egy pillanatra elnémítja a másikét. |
| **Jég** (dérmágia) | `frost` | **Dér** | – (tiszta) | A Dér mint **megállítás és megőrzés**: a jég nem öl, hanem megállítja az időt egy darab világban. | Lassítás, fagyás (Fagynóva, Hóvihar), falak (Jégfal), páncél (Jégpáncél): mind a mozgás és a változás megtagadása. A Jégcsúszás a mozdulatlan felszínen való suhanás. |
| **Természet** | `nature` | **Fonat** | **Láng** | A Fonat mint **visszaforgatás**: amit a bomlás felszabadít, abból a Láng szikrája új életet hajt. Gyökér, moha, tövis: a háló élő, napfényes felszíne. | Gyökerezés (Gyökérfonat): a háló megtartja, ami rajta jár. Lassú gyógyulás (Mohaburok): a Fonat visszaadja, amit elvett. Tövis és szél (Tövisbokor, Szélroham): a vadon önvédelme. |
| **Penge** | `blade` | halandó | – | A kardcsarnokok hagyománya: fegyelem, frontvonal, a társ védelme. | Nincs erő: a hárítás, a roham és a forgás betanult mozdulatrend. |
| **Tőr** | `dagger` | halandó | – | Az utcák és a titkok tudása: gyorsaság, észrevétlenség, a gyenge pont. | Nincs erő: a hátbaszúrás és az árnylépés ügyesség, a méreg és a füst mesterség (alkímia, nem mágia). |
| **Íj** | `bow` | halandó | – | A vadászok és felderítők tudása: türelem, távolság, a terep ismerete. | Nincs erő: a csapda, a jelzőnyíl és a nyílzápor terepismeret és kitartás. |

**Botok és fókuszok (lore):** a tűzbot parázsló keményfa, a lámpásbot lámpást tartó bot, a dérbot jégbe zárt kő, a gyökérbot élő,
micéliummal átszőtt gyökér. A fókusz (parázskő, lámpás, dérkristály, magtok) az erő egy darabja, amelyet a viselője magánál tart.

### 3.3 Az erőháromszög

```
                         LÁNG
                        (Tűz)
                        /    \
            Fény       /      \      Természet
      (Láng + Dér)    /        \    (Fonat + Láng)
                     /          \
                  DÉR ────────── FONAT
                 (Jég)    ???    (– még nincs tiszta iskola)
                        (Dér + Fonat:
                        még nincs iskola)

          A középen, erő nélkül: PENGE · TŐR · ÍJ (halandó mesterség)
```

- A háromszög **csúcsai** a tiszta erők, az **élei** a kevert iskolák. Négy hely foglalt, kettő üres: a **tiszta Fonat** (bomlás és
  emlékezet mint mágia) és a **Dér–Fonat** él (megőrzött emlék). Ez **bővítési tartalék, nem javaslat**: egy későbbi kiegészítő
  (például az Éjföld, 5.1) itt nyithat új iskolát, a meglévő hét iskola átírása nélkül. Addig ezeket a réseket a stílusok érintik
  (Spóraszavú: a Fonat mélye; *Emlékőrző* ötlet: Dér + Fonat, 3.6).
- **Miért nem kötelező semmi:** a háromszög nem kő-papír-olló. Egyik erő sem „üti” a másikat, csak *másképp hat* rá (3.8).

### 3.4 A mesteri szintek a lore-ban

A mesteri szint (D-025: használatból nő, szélességet ad, nem nyers sebzést) a világban **hangolódás**:

| Szint (PROGRESSION 3.1) | Mágiaiskolánál | Fegyvernemnél |
|---|---|---|
| 1–3 | **Hallás:** a mágus érzi az erőt maga körül. A 3. szinten olvassa az erő jelírását (3.5). | **Alapállás:** a mozdulatrend alapjai. A 3. szinten olvassa a mesterség vésett jeleit. |
| 4–6 | **Beszéd:** az erő többféleképpen felel. Ágválasztás = ugyanaz az erő két formában. | **Iskola:** két hagyomány közül választ (ágválasztás), például a mécsvári vagy a révhazai vívóiskola. |
| 7–9 | **Áramlás:** a kis passzív. Az erő magától is segít, amíg a mágus használja. | **Kézemlék:** a test magától reagál (passzív). |
| 10 | **Egység:** cím és látható aura. Az erő elfogadta a viselőjét; ez a stílusok kapuja. | **Mester:** cím; a mozdulatot már taníthatná. |

**Miért nem ad nyers sebzést a mesteri szint (lore):** „a mesterség nem erősebb láng, hanem több út a lánghoz”. Az erő mindenkinek
ugyanannyi, a mester csak többféleképpen hívja. A nyers erőt a felszerelés hordozza (a bot, a penge minősége, az ereklyék).

### 3.5 Jelírások: melyik iskola melyik írást olvassa

| Jelírás | Erő | Hogyan jelenik meg | Ki olvassa (mesteri szint ≥ 3) | Mélyebb réteg | Kerülőút (D-023: előny, nem feltétel) |
|---|---|---|---|---|---|
| **Lámpásjel [K]** | Láng | fényből „írt” jel kövön, kihunyva halvány karc | **Fény** vagy **Tűz** | Fény ≥ 5: újragyújtható (a Lámpásőrző-stílus rejtett útjai); Tűz ≥ 5: a jel égés nyomából a *régi* írás is kiolvasható | másolás a Vándornaplóba, és egy lámpásőrző (Edra, Mécsvár) megfejti |
| **Fonatjel [J]** | Fonat | gombanövésből, mohából, gyökérből kirajzolódó minta, amely lassan változik | **Természet** | Természet ≥ 5 (vagy Spóraszavú): a jel „suttog”, és micélium-emléket idéz | egy fonathallgató (Fonókert) meghallgatja helyetted |
| **Dérrúna [J]** | Dér | jégbe, zúzmarába, hideg kőbe zárt jel; csak hidegben látható | **Jég** | Jég ≥ 5: a rúna mögé zárt pillanat (dérkép) megtekinthető | egy dérőr (Csendkolostor) leolvassa; vagy fagyasztott tárgy segítségével (lásd lent) |
| **Vésett jel [J]** | – (halandó) | kőbe, fába vésett céh- és vadászjel | **Penge** (kardcsarnoki jelek), **Tőr** (ködkézjelek), **Íj** (vadászjelek) | ≥ 5: a jel a rejtett raktárakhoz, rövidítésekhez vezet | a céh vagy a frakció NPC-je (a hírnévtől függően) |

- **Csoportban** a jelet bárki olvashatja, aki rendelkezik a szükséges szinttel, és a csoport minden tagja megkapja a nyomot
  (a Vándornaplóba kerül). Így a különböző buildek kiegészítik egymást.
- **Egyetlen titok sem áll csak jelírásból.** A 9.1 elv szerint minden titoknak legalább három nyoma van, legalább két
  különböző típusban. A jelírás a gyorsabb út, nem a kötelező.
- **Kerülőtárgyak [J]:** a „hideg vas” vagy a „parázsolaj” (fogyóeszköz, crafting) egyetlen jelet ideiglenesen láthatóvá tesz. Ez a
  mesterségeknek ad értéket (pillér 4), de lassabb és drágább, mint a mesteri szint.

### 3.6 Kombinációk: a stílusok mint találkozások

Egy stílus (D-024, PROGRESSION 4.) a lore-ban **két hatalom találkozása** egy ember testében. Háromféle találkozás van:

| Típus | Jelentés | Példa |
|---|---|---|
| **Mélység** | egyetlen iskola, a végletekig | Lámpásőrző (fény), Spóraszavú (természet) |
| **Két erő** | két erő ugyanabban a mozdulatban | *Dérvirrasztó* (jég + fény) |
| **Kéz és erő** | egy halandó mesterség, amely egy erőt hordoz | Parázstáncos (tőr + tűz) |

**Stílusok térképe** [J – a meglévő három a PROGRESSION 4. pontjából, a többi ötlet]:

| Stílus | Iskolák | Találkozás | Erők | Első lánc | Mélyebb fejezet | Ár (irány) |
|---|---|---|---|---|---|---|
| **Lámpásőrző** | fény | mélység | Láng (+ Dér) | Mohaszél (reliefek, Edra) | Mécsvár: a rend titkos levéltára | nincs tűz, kötelező lámpás |
| **Parázstáncos** | tőr + tűz | kéz és erő | halandó + Láng | Mohaszél (égett fa, napló) | Hamuhegység: a vadász sírja | −HP, nincs pajzs |
| **Spóraszavú** | természet | mélység | Fonat (+ Láng) | Mohaszél (öreg fák, spóraszív) | Sóhajláp, Fonókert | nincs fény, a falusiak gyanakodnak |
| *Dérvirrasztó* (ötlet) | jég + fény | két erő | Dér + Láng | Dérbérc | „A fagyott lámpás”: a holtak megőrzése fénnyel | nincs tűz, lassabb mozgás |
| *Emlékőrző* (ötlet) | jég + természet | két erő | Dér + Fonat | Dérbérc ↔ Sóhajláp | a dérőrök és a fonathallgatók közös titka: emlékek megőrzése jégben | nincs tűz és nincs fény |
| *Szélvadász* (ötlet) | íj + természet | kéz és erő | halandó + Fonat | Mohaszél / Partőrtorony | Szürkevadászok | nincs nehézpáncél |
| *Hamvasztó-penge* (ötlet) | penge + tűz | kéz és erő | halandó + Láng | Hamuhegység | a Hamvasztók beavatása | nagy társadalmi ár: a lápiak és a fonathallgatók elutasítják |
| *Ködjáró* (ötlet) | tőr + jég | kéz és erő | halandó + Dér | Révpart, Ködkéz | Ködszigetek (kiegészítő) | nincs gyógyítás |

Elv: **egy stílus = egy találkozás + egy régió + egy szertartás + egy ár**. Az ár a stílus *világnézete*, nem büntetés: a Lámpásőrző
lángja nem pusztít, a Spóraszavú nem gyújt fényt a háló közelében. A *Hamvasztó-penge* ára emberi (a frakciók viszonya), nem az, hogy
a Láng „torzult” volna: az erő semleges, a Hamvasztók szándéka szélsőséges.

### 3.7 A régiók „szívterületei”

Minden erőnek van egy szívterülete, ahol a világban a legsűrűbb. A halandó mesterségeknek nincs szívterületük, nekik
**otthonuk** van (az a régió, ahol a hagyományuk született).

| Régió | Erő / otthon | Mit jelent a világban | Mesterek és tanítók |
|---|---|---|---|
| **Mohaszél** (I) [K] | **Küszöb:** mindhárom erő, gyengén | a Láng (mécsesek) és a Fonat (Rengeteg) határa, a kripták hidegében egy kis Dér. Ezért jó kezdőhely: minden iskola kipróbálható | íj: Szürkevadászok, Partőrtorony (Liss) · fény: Edra (kezdő) |
| **Kalászföld** (I–II) | otthon: **penge** · a Láng emberi központja (Mécsvár, Nagy Láng) | a mezők és a Korona földje | penge: Mécsvári Kardcsarnok · fény: a lámpásőrzők székháza |
| **Révpart** (II) | otthon: **tőr** | a kereskedelem és a titkok partja | tőr: Ködkéz, Révhaza |
| **Sóhajláp** (II–III) | **Fonat** (élő határ) | a Fonat legsűrűbb *lakott* vidéke: itt él együtt a háló az emberekkel | természet: Fonókert (fonathallgatók) |
| **Hamuhegység** (III) | **Láng** szívterülete | a föld maga is ég, a micélium alig él meg | tűz: Üllőkő lángkovácsai |
| **Dérbérc** (IV) | **Dér** szívterülete | a holtak nem bomlanak el, a Fonat nem éri el őket | jég: Csendkolostor (dérőrök) |
| **Elnyelt Mélység** (V) | **Fonat** szíve | az elnyelt Negyedik Kor, a háló legmélyebb emlékezete | – (endgame, minden iskola) |

**A szívterület mechanikai jelentése [J]:**
1. **Nincs régiós sebzésbónusz vagy -büntetés** az iskolákra. Egy jégmágus a Hamuhegységben ugyanakkorát üt, mint otthon.
2. Ami változik: **az erő jelírásai sűrűbbek**, a **környezeti reakciói** (3.8) gyakoribbak és látványosabbak, itt vannak a
   **mestertanítók** (a mesteri szint felzárkózó gyorsítása, ha a régióban gyakorolsz [J]: +25%, a PROGRESSION 3.1-es felzárkózással
   nem halmozódik) és a stílusláncok **mélyebb fejezetei**. A régió *jutalom* annak, aki odamegy, nem feltétel.
3. A **környezeti veszélyek** (Dérbérc hidege, a Hamuhegység hősége) ellen mindig van **iskolafüggetlen** megoldás (lámpás, meleg
   étel, menedék, hőálló köpeny, crafting), és több iskolás is (tűz, fény, egy Dér-páncél a hőségben). Egy iskola sem a belépőjegy.

### 3.8 Mechanika: címkék, környezeti reakciók, ellenfélcsaládok [J]

**Erőcímkék.** Minden képesség az iskolája alapján kap egy **erőcímkét** (a meglévő `school` és `tags` mezőkre építve, lásd
`PROGRESSION_TECH.md`). Javasolt értékek (a végleges sémát a Lead Programmer adja):

| Címke | Iskolák | Mire jó |
|---|---|---|
| `force_flame` | tűz, fény | környezeti reakció, jelírás, stílus- és ereklye-módosítók („a Láng-képességeid…”) |
| `force_weave` | természet | ugyanígy |
| `force_rime` | jég | ugyanígy |
| `mortal` | penge, tőr, íj | ugyanígy; a „kéz és erő” stílusok ezzel kötik össze a fegyvert és az erőt |
| `shade_rime`, `shade_flame` | fény (Dér-árnyalat), természet (Láng-árnyalat) | csak ritka esetekben (például egy dérrúna a fény ≥ 7 Oltalmára is felel). Elhagyható, ha túl bonyolult |

**Környezeti reakciók (erőnként, minden régióban):** a reakció *utat, lehetőséget* nyit, nem kötelező kulcs. Minden reakciónak van
erő nélküli megoldása is (kötél, fejsze, kerülőút).

| Erő | Reakció | Példa |
|---|---|---|
| Láng | meggyújt, megolvaszt, megvilágít | száraz bozót leég (rövidítés), jégfal megolvad, sötét terem kivilágosodik |
| Fonat | megnöveszt, összeköt, emlékeztet | gyökérhíd nő a szakadék fölé, moha elfedi a csapdát, egy öreg fa emléket mutat |
| Dér | befagyaszt, megállít, megőriz | a láp vize befagy (új út), a lezúduló víz megáll, a romló nyom megőrződik |
| halandó | vág, mászik, olvas | kötél, fejsze, vésett jel |

**Ellenfélcsaládok.** Egyik erő sem jó vagy gonosz, ezért a gyengeségek **nem erkölcsiek**: senki nem „gyenge a fényre, mert
sötét”. Az erő *másképp* hat a teremtményre, és ez taktikai ablakot nyit.

| Család | Erő | Fő régiók | Ellenállás (II. fokozattól) | Láng | Fonat | Dér | Halandó mesterség |
|---|---|---|---|---|---|---|---|
| **Spóralények** (őrspórák, 4.2) | Fonat | Mohaszél, Sóhajláp, Kalászföld (üszög) | természet −15% | **égés**, de a kalap kipattan: spórafelhő, amely mindenkit lassít a közelben (a játékost is) – kockázat és jutalom; fény: megzavarja a háló érzékelését, a lény 1 s-ig elveszti a célpontot | a gyökér tovább tart rajtuk; a lény nem hív segítséget (a háló „rokonnak” érzi a mozdulatot) | a spóraérés lelassul: a lövedékes minták windupja hosszabb | penge: a windup alatt a kalapra mért ütés megszakít; íj: felhúzott lövés a kalap alá; tőr: hátulról a tönk a gyenge pont |
| **Fagyottak** (Dérbérc holtjai) | Dér | Dérbérc | jég −15% | olvadás: gyorsabb lesz, de a jégpáncélja lehull (kockázat és jutalom); fény: a benne őrzött emlék „felriad”, rövid tétovázás | a bomlás elindul: lassú, tartós sebzés, és a holt „megnyugszik” (lore-jutalom) | a lassítás rövidebb | penge (Megtörő csapás) és íj (felhúzott lövés): a páncél megreped |
| **Hamulények** (elementálok, szalamandrák) | Láng | Hamuhegység | tűz −15% | – (a saját erejük); fény: a hamuhéj átlátszik, a gyenge pont látszik | a hamu termőfölddé válik: a lény nem regenerál | kéreg képződik rajtuk: lassabbak, de a következő ütés nem szakítja meg őket | tőr: a hűlő kéreg repedései; íj: a lángmag távolról |
| **Emlékalakok** (az elnyelt korok emlékei gombából) | Fonat + emlék | Elnyelt Mélység | nincs | felismerik a lángot: egy pillanatra megállnak (régi életük emléke) | a Spóraszavú beszélhet velük | a Dér egy pillanatra „visszaállítja” az eredeti alakjukat: ebben a formában máshol sebezhetők | a régi korok fegyveres mozdulatait viszonozzák: a hárítás és a kitérés kiemelten jutalmazott |
| **Halandók és vadak** (útonállók, kalózok, Hamvasztók, farkasok, rákok) | – | mindenhol | nincs | – | – | – | a képességek *szerepe* számít (kontroll, sebzés, védekezés), nem az erő |

### 3.9 Balanszkorlátok: egyik iskola sem kötelező [J]

A PROGRESSION ismert kockázata: „a tűziskola kötelezővé válhat Mohaszélen”. Ellenszerek:

1. **Az I. fokozatban nincs erőfüggő sebzésmódosító.** Mohaszélen (és minden I. fokozatú tartalomban) a családi ellenállás és a
   reakciók *sebzésszorzója* 0. Csak a semleges taktikai reakciók élnek (például a fény 1 s-os célpontvesztése), és ezek mind a
   négy erőből és a fegyvernemekből is elérhetők. Így a kezdő játékos semmit nem „választ rosszul”.
2. **A II. fokozattól** a sebzésmódosító legfeljebb **±15%**, és csak **a saját erő ellenállása** létezik. Erőfüggő sebezhetőségi
   szorzó nincs. A reakciók mindig cserealkuk (például a tűz égetése spórafelhőt szabadít fel).
3. **Immunitás nincs** az alaptartalomban. Raidben egy-egy boss *fázisa* kérhet „más erőt” (például a hamuóriás páncélját valami
   lehűti), de mindig legalább két különböző erő vagy egy erő és egy mesterség felel rá, és van környezeti megoldás is (például egy
   aktiválható gejzír).
4. **Mérés:** a PROGRESSION 7. pontjának mércéje régiós szinten is: egy régió tipikus tartalmán egyik iskolapárosítás sem lehet
   30%-nál gyorsabb a mediánnál (QA-szimuláció).
5. **Lore-ban sincs kötelező iskola:** a Mohaszélen élők a *lángot* tisztelik (mécses, lámpás), nem a tűzmágiát. A falusiak a
   tűzmágust inkább gyanakvással nézik („aki erdőt gyújt, az a Hamvasztók útján jár”). A PROGRESSION tűziskolai lore-sora („a spórák
   égnek, ezért Mohaszélen kedvelt”) ennek megfelelően átírandó (4.4).

## 4. A micélium semlegessége [K – D-030, W-006; a részletek javaslatok]

### 4.1 Mi a micélium

A micélium a **Fonat teste**: az élő gombafonal-hálózat Aldmor talajában, a romokban és a holtakban. Három dolgot tesz, és mindhárom
szükséges a világ körforgásához:

| A Fonat lényege | Amit a micélium tesz | Amit az ember lát belőle |
|---|---|---|
| **Bomlás** | lebontja, ami elhalt: holtat, fát, romot, kimerült földet | „elnyeli a holtakat”, gombák a sírokon |
| **Emlékezet** | amit lebont, annak emlékét megőrzi a hálóban | suttogás az erdőben, visszhangok, alakok a sötétben |
| **Visszaforgatás** | a lebontottból termőföld, új élet, új lény lesz | dús erdő, gyógyító moha, de spóralények is |

**Nincs szándéka, de vannak reflexei.** A háló nem gyűlöl és nem hódít. Érzékel (rezgést, meleget, sérülést), emlékezik, és ha
megsebzik vagy felriasztják, *véd*. Úgy működik, mint egy hatalmas, öreg élőlény immunrendszere. Ezért lehet egyszerre életadó (a
lápiak kertjei, a Mohaburok) és veszélyes (a felriasztott kripta).

**Miért fél tőle az ember:** mert a Fonat visszaveszi, amit az ember a magáénak hisz: a halottait, a földjét, a régi városait. És mert
a háló *emlékezik*: a suttogásban a holtak hangja szól. Ez félelmetes, de nem gonosz.

**Fény és micélium:** a régi tanítás („a láng visszatartja a spórákat”) igaz, csak másképp, mint gondolják. A háló a sötétben és
a hűvösben érlel. A fény megzavarja az érzékelését, ezért a háló *kerüli* a lángot, nem *fél* tőle. A mécsesek határt húznak: a
Láng azt mondja a Fonatnak, hogy „itt még élet van, várj”.

### 4.2 Miért támadnak a spóralények

A spóralények a háló teremtményei, de nem katonák. Három okból válnak veszélyessé, és mindhárom magyarázható:

| Ok | Mi történik | Viselkedés a játékban | Példa |
|---|---|---|---|
| **1. Immunválasz** | ahol a hálót sérülés éri (kihunyt pecsét, égetés, sírrablás, erőszakos ásás), a háló **őrspórákat** növeszt | **területvédő:** járőrözik, a meleget és a mozgást támadja a seb közelében, és nem követ messzire | Spórás: 64 px-es járőrözés, 128 px-es észlelés, 288 px után visszatér (ez pontosan a meglévő AI) |
| **2. Felriasztott emlékek** | egy hirtelen felébredt helyen a háló a holtak emlékeiből formál testet; a lény a régi ember szokásait ismétli | **ismétlődő, régies minták:** őrjárat, roham, kapuőrzés | Kriptaspórás: a kalapján csontdarabok, a régi kriptaőrök emlékét viseli, ezért őrzi a kaput és rohamoz, ahogy ők |
| **3. Góc és anyalény** | ahol nagyon sok emlék gyűlt össze (kripta, csatatér, elnyelt város), és a csomópont (**góc**) hirtelen felébred, a háló **anyalényt** formál, amely a gócot védi és „megemészti” | **helyhez kötött őrző:** nem hagyja el a gócot, mindenkit támad, aki behatol | Spóraanya: nem hagyja el az arénát; a maszkszerű arc a háló kísérlete arra, hogy emberi arcot formáljon az alapítók emlékeiből |

**Ami a háló nem:** nem hadsereg, nem tervez, nem „terjeszkedik” akaratból. Ahol a lángok halványulnak, oda természetes módon
visszanő, ahogy az erdő a felhagyott szántóra. A veszély ott keletkezik, ahol ez a visszanövés hirtelen vagy erőszakos (kihunyt
pecsét, felgyújtott erdő, a Szürke Fonat beavatkozása, 6.2).

**A Spóraszavú-stílus ennek a következménye:** aki a háló ritmusát megtanulja, azt a közönséges őrspórák nem érzik betolakodónak, ezért
nem támadják meg elsőként (PROGRESSION 4.3). Az anyalények és az elitek viszont gócot védenek, ők mindenkit megtámadnak.

### 4.3 Az M1-tartalom újraolvasva (nincs ellentmondás)

| Elem (elfogadott, D-019) | Eddigi olvasat | Semleges olvasat | Ellentmondás? |
|---|---|---|---|
| Micélium (WORLD 2.1: „elnyeli a holtakat és a fénytelen helyeket, spórákból új lényeket formál”) | fenyegető erő | a Fonat bomlása és visszaforgatása | nincs, a szöveg semleges |
| Kihunyt pecsétek (lámpásjelek) | börtön a gonosznak | **határjel**: a Láng nyelvén „itt még élet van, várj”. Kihunyva a háló egyszerre ébredt fel a háromszáz év halottjain | nincs |
| Spórakripta („a micélium fészke”) | a gonosz fészke | **góc**: az alapítók emlékeinek csomópontja | nincs; a szójegyzék szövege pontosítva (WORLD 8.) |
| Spórás | ellenség | őrspóra, immunválasz (4.2/1) | nincs; a meglévő AI (járőr, visszatérés) pont ezt mutatja |
| Kriptaspórás | elit ellenség | felriasztott emlék (4.2/2) | nincs; a vizuális brief csontdarabjai alátámasztják |
| Spóraanya | a gonosz anyalény | a góc anyalénye (4.2/3) | nincs; „a mélyben megszületett” (WORLD 2.1) változatlanul igaz |
| Suttogó Rengeteg („a suttogás a spórák nesze”) | baljós nesz | a háló „beszéde”: a holtak emlékeinek visszhangja | nincs |
| Micéliumszentély („baljós · lüktető · fenséges”) | gonosz trónterem | a góc szíve; a hangulat a játékos (falu) nézőpontja | nincs |
| Győzelem: a lámpásoltár újragyullad | a gonosz legyőzve | **új határ**: a góc elcsendesedik, a háló visszaalszik, az Örökmécses és a kripta között újra áll a Láng jele | nincs |
| „A kihunyt pecsétek” (`story_spore_mother`) | szörnyirtás | a falu megvédése és a határ megújítása | nincs |
| Edra: „A spórák félnek a fénytől.” | igazság | népi mondás, félig igaz (kerülik, nem félnek) | nincs; a szereplő hite, nem a narrátoré |

### 4.4 Szövegek, amelyeket érdemes átírni (most nem módosítva)

A kánonnal egyik sem ellentétes. A finomítás a semleges hangot erősíti. A `game/data/` fájljaihoz most nem nyúltam (a feladat
szerint), a többi dokumentumot a feladat szerint nem módosítottam.

| Fájl | Hely | Most | Javaslat | Sürgősség |
|---|---|---|---|---|
| `game/data/world/npcs.json` | `keeper_edra.dialogue[2]` | „A spórák félnek a fénytől. Ezért ég ez a láng már háromszáz éve.” | Maradhat (népi hang). Ha finomítjuk: „A spórák kerülik a fényt. Ezért ég ez a láng már háromszáz éve.” | alacsony |
| `game/data/world/npcs.json` | `elder_halvard`, új sor (győzelem után) | – | Javasolt epilógus-sor (a dialógusrendszer állapotfüggő sorai után): „A kripta elcsendesedett. Az ősök újra alszanak… remélem, most már békében.” | alacsony (M3+) |
| `game/data/world/creatures.json` | `sporeling.visual_brief` | „slightly comical but hostile” | „slightly comical but territorial” (Art Director-brief, a viselkedés változatlan) | alacsony |
| `docs/world/spore_crypt.md` | Leírás | „a kripta mélyén formálódott meg a Spóraanya” | kiegészítés: „…a háló, amely a halottak emlékeit őrzi, a pecsétek kihunytával egyszerre ébredt fel” | alacsony |
| `docs/design/PROGRESSION.md` | 3.2, Tűz lore-sor (227. sor) | „a spórák égnek, ezért Mohaszélen kedvelt. Erre vigyázni kell” | „A Láng emésztő változása. Mohaszélen a falusiak gyanakodva nézik, mert az erdőtüzet a Hamvasztókhoz kötik (WORLD_LORE 3.9).” | közepes (a kockázat lezárása) |
| `docs/design/PROGRESSION.md` | 3.2, Fény (251. sor) | „Gyógyítás, védelem, a micélium ellen.” | „Gyógyítás, védelem, megvilágítás. A Láng megtartó arca, Dér-árnyalattal (WORLD_LORE 3.2).” | közepes |
| `docs/design/PROGRESSION.md` | 3.2, Jég (239–240. sor) | „Hogy honnan ered a hagyomány, … eldöntésére vár.” | „A Dér iskolája; otthona Dérbérc (WORLD_LORE 3.2, 3.7).” | alacsony |
| `docs/design/PROGRESSION.md` | 4.3 Spóraszavú, lore és „Miért kánon-kérdés” | „a micélium nemcsak pusztít…”, „kánon-kérdés” | „A micélium nem pusztít, hanem visszavesz és emlékszik (W-006)”; a kánon-kérdés eldöntve (D-030: stílus, frakció nélkül) | közepes |

### 4.5 Irányelvek íróknak és az Art Directornak

- **Szóhasználat:** a narrátor (UI, leírások) semleges szavakat használ: *visszavesz, emlékszik, felriad, őriz*. A *fertőzés,
  romlás, gonosz* csak szereplők szájában hangozhat el (Hamvasztók, rémült falusiak), és ott is jellemez, nem igazságot mond ki.
- **A micélium legyen szép is:** biolumineszcens zöld, krémfehér fonalak, lassú lüktetés, a lápi kertekben virágszerű gombák. A
  veszélyes helyeken (góc) sűrű, lüktető, de nem rothadó-véres. A beteg lila-fekete „fertőzés” vizuális nyelvét kerüljük.
- **A Spóraanya és társai** fenségesek és idegenek, nem undorítóak. A maszkszerű arc szomorú is lehet, nem csak fenyegető.
- A legyőzött góc után a terület **megnyugszik**, nem „megtisztul”: a gombák maradnak, csak elcsendesednek (vizuálisan: a lüktetés
  és a fény lassul).

→ Átadás: Art Director – a fenti vizuális irány felvétele a micélium-elemekre (a meglévő sprite-ok nem igényelnek változtatást).

## 5. Földrajz [I – D-030: Elmora 7 régióval, munkaverzió]

### 5.1 Aldmor nagy képe

Az ismert világ egy nagy kontinens és a körülötte lévő tengerek. A kiadáskor egy kontinens játszható, a többi kiegészítőkben nyílik.

| Kontinens | Szerep | Rövid kép |
|---|---|---|
| **Elmora** [I] (kezdő) | Kiadás | Mérsékelt égövi, emberlakta föld, a közepén az előző korszak elnyelt szívével. Ezen fekszik Mohaszél. |
| **Ködszigetek** [J] | 1. kiegészítő | Szigetvilág, ahol a Fonat a tengerben nő (korallszerű micéliumzátonyok, világító apály). Hajózás, kalózok, víz alatti romok. |
| **Éjföld** [J] | 2. kiegészítő | Kontinens, ahol az előző korszakban a Láng kialudt, és sosem gyulladt újra. Népe a micéliummal együtt él: a Fonat nézőpontja, frakcióválasztás nélkül (D-030, 10. pont). Az erőháromszög üres helyeinek (3.3) lehetséges otthona. |
| **Fehér Csend** [J] | Késői kiegészítő / endgame | Déli jégkontinens, a Dér birodalma. Az előző korszakok romjai ide fagytak be, épen. A ciklus végső titkai. |

### 5.2 Elmora térképvázlata [I]

```
                                   ÉSZAK
            ┌──────────────────── Dérbérc (IV) ───────────────────────┐
            │   gleccserek · Csendkolostor · fagyott holtak           │
  Nyugati   │                                                         │
  tenger ~~ │ Mohaszél (I) ──► Mélyerdő ──► ELNYELT      Hamuhegység   │
            │ Lámpásvölgy      peremén     MÉLYSÉG (V)   (III) · Üllőkő │
            │      │                      (a kontinens                 │
            │      ▼                       közepe)                     │
            │ Kalászföld (I–II) ── Mécsvár (főváros) ──────┐           │
            │      │                                       │           │
            │ Sóhajláp (II–III)                  Révpart (II) · Révhaza │
            └──────────────────────────── DÉL ─── tenger ~~ ► Ködszigetek
```

Elmora kb. a Mélység körüli gyűrű. Minél közelebb jársz a közepéhez, annál sűrűbb a micélium, annál öregebb a világ, és annál
nehezebb a tartalom. **Mohaszél neve így szó szerint értelmezhető:** a „moha széle”, ahol a Mélység felől visszanövő zöld határ eléri
az emberlakta nyugati partvidéket. A kánon (WORLD 2.1) szerint Mohaszél a kontinens peremén van, ez a vázlat ezt megtartja.

### 5.3 Nehézségi fokozatok

(D-037 szerint frissítve, 2026-11-30) A Q-014 eldőlt: klasszikus karakterszint nincs, a 0–70-es **Vándorrang** a mesteri szintek
összege, statbónuszt nem ad, és **régiót nem zár el**. A régiók ezért **fokozatot** kapnak; a táblázat rangja csak tájékoztató
ajánlás (`CHARACTER.md` 2.2), nem belépési feltétel. (A korábbi, 1–50-es szintsáv érvényét vesztette.)

| Fokozat | Jelentés | Ajánlott Vándorrang (csak tájékoztat) | Tipikus tartalom |
|---|---|---|---|
| I | Bevezető, egyedül könnyű; **erőfüggő sebzésmódosító nélkül** (3.9) | 0–10 | 1–2 dungeon, telegraph-iskola |
| II | Nyílt világ, csoport jól jön | 10–20 | elit csoportok, első világfőnök |
| III | Komoly kihívás, összetett mechanikák | 20–30 | 3–4 dungeon, első raid |
| IV | Kemény, környezeti veszélyek (hideg, hőség) | 30–40 | nehéz dungeonök, világfőnök |
| V | Endgame, horizontális fejlődés (pillér 11) | 40+ | raidek, ereklyék, évadesemények |

Az alacsonyabb fokozatú régiók sem válnak haszontalanná: rejtett titkaik, gyűjtőanyagaik, stílusláncaik és emlékeik (8. pont) mindvégig
értékesek.

### 5.4 Elmora régiói (7) [I – Mohaszél: K]

| Régió | Biom | Hangulat | Fő veszély | Fok. | Erő / otthon (3.7) | Kulcshelyszín |
|---|---|---|---|---|---|---|
| **Mohaszél** [K] | lombos erdő, dombok, patakok | meleg · nyugtalan · suttogó | felriasztott gócok, őrspórák | I | küszöb (mindhárom) · íj | Lámpásvölgy, Suttogó Rengeteg, Spórakripta [K] |
| **Kalászföld** | búzamezők, folyóvölgy, szélmalmok | napos · szorgos · feszült | üszög, útonállók, hamufarkasok | I–II | penge · a Láng emberi központja | **Mécsvár**, a főváros a Nagy Lánggal |
| **Révpart** | sziklás tengerpart, kikötők, világítótornyok | nyüzsgő · sós · ravasz | kalózok, csempészek, zátonyrákok | II | tőr | **Révhaza**, a céhek kikötővárosa |
| **Sóhajláp** | mocsár, gyökérerdő, cölöpfalvak | ködös · párás · kétértelmű | lidércfények, a Szürke Fonat, felriasztott lápi gócok | II–III | Fonat (élő határ) | **Fonókert**, cölöpváros a fonathallgatók szentélyével |
| **Hamuhegység** | vulkáni fennsík, salakmezők, hőforrások | izzó · kemény · harsány | hamuelementálok, szalamandrák, a Hamvasztók | III | Láng (szív) | **Üllőkő**, a kovácsváros a hegy gyomrában |
| **Dérbérc** | hegycsúcsok, gleccserek, jégbarlangok | csendes · tiszta · magányos | fagyottak, hóviharok, jégférgek | IV | Dér (szív) | **Csendkolostor**, a dérőrök rendháza |
| **Elnyelt Mélység** | óriási beszakadt kráter, gombaerdők, az előző korszak romjai | fenséges · lüktető · ősi | a Fonat szíve, emlékalakok | V | Fonat (szív) | **Az Ötödik Kapu**, raid a kráter fenekén |

**Régiónkénti jegyzetek** (részletes `docs/world/<régió>.md` csak a CD döntése után készül):

- **Mohaszél (I) [K + J]:** a meglévő M1-lánc (Lámpásvölgy → Suttogó Rengeteg → Spórakripta → Micéliumszentély) a régió *első
  negyede*. Bővítés [J]: **Égettfa-irtás** (a Parázstáncos legendás vadászának égett erdőrésze), **Partőrtorony** (Liss felderítőinek
  bázisa a nyugati parton), **Hársszurdok** (második dungeon, „A kihunyt pecsétek” 2. fejezete: kiderül, hogy a pecsétek egyikét
  valaki szándékosan oltotta ki – a Szürke Fonat első nyoma). Új lények: mohaszarvas (semleges), gyökeres (gyökérlábú őrspóra),
  lidércmoly. Paletta: meleg sárga lámpásfény a hideg zöld félhomályban.
- **Kalászföld (I–II):** a kontinens éléskamrája és a politikai központ. **Mécsvár** a Nagy Láng köré épült, fallal kerített város:
  céhcsarnokok, piac, aréna (PvP, pillér 9), a lámpásőrzők hanyatló székháza, és a **Krónikacsarnok** (8.2). A fő gond az **üszög**:
  a háló ott veszi vissza a földet, ahol a Korona adója miatt pihentetés nélkül, évről évre kizsigerelik. A pihentetett, ugaron
  hagyott földeket nem bántja. Az üszög tehát nem támadás, hanem jel, de ezt a Korona nem akarja hallani. Vizuális irány: arany mezők,
  piros tetők, szélmalmok, a mezők szélén szürke foltok. Dungeon: **A Malom alatt**.
- **Révpart (II):** a játékospiac és a hajózás kapuja (pillér 6), a Ködszigetek felé induló hajók kikötője. Itt van a **Ködkéz**
  (tolvajcéh) rejtett székháza a tőrös stílusokhoz. Lények: zátonyrák, sirályraj, kalóz-kapitányok (elitek). Világfőnök [J]:
  **Sósörvény**, hullámokból formálódó tengeri lény, nyílt esemény (D-023). Vizuális irány: kék-fehér, kötélzet, lámpás világítótornyok.
- **Sóhajláp (II–III):** a Fonat legsűrűbb lakott vidéke, ahol a háló és az ember együtt él. A lápiak nem égetnek lángot a halottaik
  mellett, hanem „a fonalnak adják” őket, és a háló cserébe gyógyító mohát, termést ad. A Spóraszavú-stílus második, mélyebb fejezete
  itt van. Veszély: lidércfények, amelyek a holtak hangján csalogatnak (felriasztott emlékek), és a **Szürke Fonat** szekta, amely a
  lápi gócokat szándékosan ébreszti fel (6.2). Dungeon: **Elsüllyedt Harangtorony**. Az évados szerverdöntés példája (8.3).
- **Hamuhegység (III):** a Láng szívterülete: itt a föld maga is ég, a micélium alig él meg. Kovácsok és bányászok földje (T2:
  crafting-központ). A **Hamvasztók** innen indulnak, hogy mindent felégessenek, amit a Fonat megérintett. A Parázstáncos második
  fejezete, valamint a tűziskola mesterei (Üllőkő). Vizuális irány: fekete kő, narancs izzás, hamueső.
- **Dérbérc (IV):** a Dér szívterülete. A jégben a holtak nem bomlanak el, a Fonat nem éri el őket: a **dérőrök** szándékosan ide
  temetik a halottakat, hogy megőrizzék őket. A régi temetők fagyottai néha felkelnek: a jégbe zárt emlék nem tud a hálóba
  „hazatérni”, és nyugtalanná válik. A jégiskola itt született. Környezeti veszély [J]: hideg (meleg nélkül lassan fogy a HP); ellene
  lámpás, meleg étel, menedék, tűz- vagy fénykészség egyaránt jó (3.7). Vizuális irány: fehér, halványkék, ezüst, nagyon kevés szín:
  a világ legcsendesebb helye, kevés zenével.
- **Elnyelt Mélység (V):** az előző, Negyedik Lángkor fővárosa, amelyet a Fonat egészben elnyelt. Óriási kráter, a falain lefelé
  spirálozó romváros, a fenekén a **Fonat szíve**. Itt a lények az elnyelt korszak emlékei: lovagok, polgárok, állatok gombából
  formálva, akik még a régi életüket élik (emlékalakok, 3.8). Nem ellenségesek, amíg a játékos nem zavarja meg az emléküket.
  Raid: **Az Ötödik Kapu**. A ciklus nagy kérdése itt dől el (7.3).

## 6. Népek és frakciók

### 6.1 Népek [I – D-030: csak ember, 5 kultúra]

Csak ember, 5 regionális kultúrával: **mohaszéli, kalászföldi, révparti, lápi, hegyi** (dérbérci és hamuhegyi ágon). A kultúra a
megjelenésben (haj, bőrszín, arc), a kezdő ruhában és a nyelvezetben látszik, statot nem ad. A B változat két „érintett” népe
(**hamvérűek**, Üllőkő; **fonatszülöttek**, Fonókert) NPC-kultúraként jelenhet meg [J], és egy későbbi kiegészítő játszható néppé
teheti, ha a rétegezett sprite-pipeline beválik.
→ Átadás (később): Art Director + Lead Programmer – rétegezett (paper doll) felszerelés-sprite megvalósíthatósága (T4/T9).

### 6.2 Frakciók [J – irány; a semleges micéliumhoz igazítva]

| Frakció | Típus | Erő / iskola | Székhely | Cél | Játékos szerepe |
|---|---|---|---|---|---|
| **Lámpásőrzők** [K] | régi rend, hanyatló | Láng · fény | Mécsvár, falvak mécsesei | A lángok gondozása, a határok (pecsétek) megújítása | Fő történeti szövetséges, a Lámpásőrző-stílus, az újraéledés „gazdái” |
| **Kalászkorona** | világi hatalom (királyság) | – · penge | Mécsvár | Rend és adó. A lámpásolajat a Korona adóztatja, a rendet lassan kiszorítja | Küldetések, hírnév, aréna, kardcsarnok |
| **Céhszövetség** | kereskedők, mesteremberek | – · minden | Révhaza | Kereskedelem, hajózás, mesterségek | Crafting és piac (T2), céhek (T7) |
| **Szürkevadászok** | vadonjárók, felderítők | – · íj, természet | Partőrtorony | A vadon egyensúlya, utak és határok | Felfedező-küldetések, Liss köre |
| **Ködkéz** | tolvaj- és orgyilkoscéh | – · tőr | Révhaza alatt | Titkok, csempészet, információ | Rejtett küldetések, tőrstílusok |
| **Hamvasztók** | szélsőséges lángkultusz | Láng · tűz | Hamuhegység | „Égjen el minden, amit a Fonat megérintett”: erdők, temetők, lápok | Ellenfél és kísértés: a tűz ereje, nagy árral |
| **Dérőrök** | szerzetesrend | Dér · jég | Csendkolostor | A holtak megőrzése a jégben, a Fonat és a Láng nélkül | Semleges „harmadik út”, a jégiskola |
| **Fonathallgatók** | lápi hitközösség | Fonat · természet | Fonókert | A háló emlékeinek meghallgatása, a holtak „fonalnak adása” | Spóraszavú-stílus, lore-felfedezés |
| **Szürke Fonat** | titkos emberi szekta | Fonat (szélsőséges tanítás) | rejtve, a Mélység peremén | Siettetni az Elnyelést: a korszak „hazatérése” a hálóba | A fő ellenséges frakció. **A háló nem szolgálja őket:** a pecsétek kioltásával és a gócok felriasztásával a háló immunreflexeit fordítják az emberek ellen |

**Kapcsolatok (vázlat):**

```
 Lámpásőrzők ──szövetség, de feszült──► Kalászkorona ──kereskedik──► Céhszövetség
      │  ▲                                    │                            │
 gyanakszik │ a „harmadik út” tisztelete     bérenceket fogad          fedőcég
      ▼  │                                    ▼                            ▼
 Fonathallgatók ◄──eretneknek tartja── Hamvasztók ──nyílt háború──► Szürke Fonat
      │                                                                    ▲
      └──── elhatárolódik: „a hálót hallgatni kell, nem sürgetni” ──────────┘
 Dérőrök: mindenkivel semleges · Szürkevadászok: a Lámpásőrzők barátai · Ködkéz: mindenkinek dolgozik
```

A tervezési elv: **minden frakciónak van igaza valamiben**, és egyik sem tökéletes. A Lámpásőrzők mentik az embereket, de a lángjaik
fogynak, és a titkaikat eltitkolják (2.5). A Hamvasztók valóban megállítják a háló visszanövését, csak az árat nem nézik: a felégetett
föld sem a Lángé, sem a Fonaté, csak üres. A fonathallgatók a holtak emlékeit őrzik, de a tanításuk szélsőséges olvasata vezet a Szürke
Fonathoz. **A gonoszság, ha van, mindig emberi döntés, nem erő.**

## 7. Történelem és a fő konfliktus

### 7.1 Idővonal [K: a korszakok szerkezete (D-030) · J: a részletek]

| # | Korszak | Mikor (a jelenhez képest) | Mi történt | Nyoma a játékban |
|---|---|---|---|---|
| 1 | **Az Első Csend** | a korszakok előtt | Csak a Dér volt. | Dérrúnák a Fehér Csend jegében (késői tartalom) |
| 2 | **Az Elnyelt Korok** (I–IV. Lángkor) [K] | több tízezer év | Négy civilizáció született és nyelődött el. Mindegyikből maradtak ereklyék és sok emlék a Fonatban. | Romok, fosszíliák, ereklyék (Unique, 9.4), micélium-emlékek |
| 3 | **A Hosszú Éj** (a IV. Lángkor vége) | kb. 1200 éve | A Negyedik Korszak fővárosa beszakadt: az Elnyelt Mélység. Évtizedekig sötét és hideg. | Az Elnyelt Mélység, a fagyott temetők Dérbércen |
| 4 | **Az Ötödik Gyújtás** | kb. 1000 éve | Egy ismeretlen (a legendákban „a Lámpásvivő”) új lángot gyújtott a Mélység peremén. Ebből a lángból ered minden szent láng. | Az Első Mécses helye: endgame-rejtély |
| 5 | **A Mécsesek Kora** | kb. 900–400 éve | A lámpásőrzők szétvitték a lángot. A falvak a mécsesek köré épültek, megszületett Mécsvár és a Kalászkorona. | Lámpásvölgy, Mécsvár, mécsesutak |
| 6 | **A Pecsétek Kora** | kb. 400–250 éve | A rend a csúcson. Lámpásjelekkel jelölték meg a kripták és a gócok határát. Lámpásvölgy Örökmécsese kb. 300 éve ég [K, Edra]. | Lámpásjel-reliefek, pecsétek [K] |
| 7 | **A Hamvadás** | kb. 150 éve – ma | A Korona átveszi a hatalmat, a rend elszegényedik, a lángok és a pecsétek halványulnak. Megalakulnak a Hamvasztók és a Szürke Fonat. | Kihunyt pecsétek [K], romos mécsesek |
| 8 | **A Visszatérő Suttogás** (jelen) | most | A háló több helyen egyszerre felriad (Spóraanya [K]). A lángok egyszerre sok idegent kezdenek „megkötni”: megjelennek a kötött vándorok [K]. | A játék kezdete |

### 7.2 A jelen fő feszültsége

**A kérdés: véget ér-e az Ötödik Lángkor, és ha igen, mi jön utána?**
- A lángok fogynak. A rend tudja (vagy sejti), hogy egy új gyújtás nélkül a korszak elnyelődik.
- Minden frakció mást akar: **őrizni** (Lámpásőrzők), **égetni** (Hamvasztók), **fagyasztani** (Dérőrök), **meghallgatni**
  (Fonathallgatók), **siettetni** (Szürke Fonat), **kihasználni** (Korona, Céhek).
- A **kötött vándorok** a mérleg nyelve. Hogy miért ébreszt most ennyi vándort a láng, az a fő történet első nagy rejtélye.
  Javasolt válasz [J]: a lángok érzik a korszak végét, és „segítséget hívnak”, de nem mindegyik ugyanazt akarja.

### 7.3 Hosszú távú történet [K: Szerverkrónika és szerverdöntések (W-007) · J: a szerkezet]

| Szint | Hossz | Tartalom |
|---|---|---|
| **Fő történet** (kiadás) | a kiadáskor | Mohaszéltől az Elnyelt Mélység kapujáig: a pecsétek, a Szürke Fonat felfedése, a vándorok eredete. Egyedül végigjátszható (D-023). |
| **Évad** | 3–4 hónap | Egy régió „felébred”: új esemény, világfőnök, frakcióverseny. A végén a **szerver közössége dönt** a régió jelenéről (8. pont). |
| **Kiegészítő** | 1–2 év | Új kontinens (Ködszigetek → Éjföld → Fehér Csend), új iskola vagy stílus, a ciklus egy újabb rétege. |

**Hosszú ív (javaslat):** a kiegészítők a ciklus kérdése felé tartanak. A végső kérdés (**„Gyújtunk-e Hatodik Lángot, vagy hagyjuk,
hogy a korszak hazatérjen?”**) egy sok évvel későbbi, szerverenkénti döntés lehet, amely után a szerver „új korszakba” lép
(kozmetikai és tartalmi új kezdet, a karakterek megmaradnak). A D-031 itt is érvényes: az Ötödik Lángkor nem tűnik el, hanem a
Fonat emlékévé válik, és Fonatemlékként bejárható marad.

## 8. Szerverdöntések és a régiók emlékezete [K – D-031, W-007; a megoldás javaslat]

### 8.1 Alapelv: a történelem kizárólagos, a tartalom nem

| Ami a szerver döntése után **kizárólagos** marad (pillér 8) | Ami **soha nem vész el** (D-031) |
|---|---|
| a régió **jelen** állapota a nyílt világban | a korábbi állapotok helyszínei, küldetései, bossai |
| a Szerverkrónika bejegyzései, nevek, „elsőként” eredmények | a nem választott kimenetek egyedi tartalma (bossok, küldetések, receptek) |
| szervertörténelmi címek (például „a döntő lángot gyújtotta”) | az évad fő történetfejezete |
| a valódi állapot kozmetikumainak „eredeti” változata | stílusláncok, ereklye-láncok, mesteri tanítók |

### 8.2 A három út: minden erő őriz valamit [J]

A D-031 megoldása a kozmológiából következik: **a Fonat emlékszik arra, ami volt, a Láng álmodik arról, ami lehetett volna, a Dér
megőrzi a pillanatot.**

| Út | Erő | Mit mutat | Hol érhető el | Mit ad | Mit nem ad |
|---|---|---|---|---|---|
| **Fonatemlék** | Fonat | a régió **korábbi** állapotait, ahogy valóban voltak (például a Sóhajláp a felégetés előtt) | a régió **emlékkútjánál**: a háló egy csomója, ahol a régió múltja él | a korábbi állapot teljes tartalmát (küldetések, dungeon, boss) instance-ként, a résztvevőkhöz igazítva (D-023); normál fejlődési jutalom | szervertörténelmi címet, krónikabejegyzést |
| **Parázsálom** | Láng | a **nem választott** kimeneteket: „mi lett volna, ha…” (például a pecsételt vagy a gondozott láp) | a régió szent lángjánál (mécses): a láng álmát a kötött vándor beléphetően látja | a nem választott állapot egyedi tartalmát, instance-ként; normál fejlődési jutalom; az állapotfüggő kozmetikum **„álom” változatát** (eltérő árnyalat) [J] | szervertörténelmi címet, az „eredeti” kozmetikumot |
| **Dérkép / Krónikacsarnok** | Dér | a szerver **döntő pillanatait** befagyasztva: jégszobor-jelenetek, a hozzájárulók nevei | **Krónikacsarnok** Mécsvárban + egy-egy dérkép a régióban, ahol a döntés történt | látványt, történetet, a Szerverkrónika olvasását a világban (és a játékon kívül, ha a Lead Programmer exportot készít) | játékmeneti jutalmat (lore-jutalom: Vándornapló-bejegyzés) |

**Kiegészítő elemek [J]:**
- **Évadfejezet mint egyéni történet:** minden évad fő történetfejezete az évad után is végigjátszható egyéni (vagy csoportos,
  skálázott) story-instance-ként. A záró jelenet a szerver *tényleges* kimenetelét mutatja (a krónikából olvasva), a többi kimenetel a
  Parázsálomban érhető el.
- **Visszhangok:** a lezárt évadok világeseményei (világfőnök, eseményküldetések) rövidített formában visszatérnek a nyílt világba
  (például évente egy „Visszhanghét” a régi évadok forgásában). Ez a később érkezőknek közösségi élményt ad: a világfőnök nyílt esemény
  marad (D-023).
- **Állapotfüggetlen láncok:** a stílusláncok és az ereklye-láncok egy-egy nyoma minden régióállapotban megtalálható (más formában:
  égett láp → elszenesedett relief; gondozott láp → fonatjel a kertben). Ha egy nyom csak egy korábbi állapotban létezett, a
  Fonatemlékben ott van.

### 8.3 Példa: „A Sóhajláp sorsa” (évad) – D-031 szerint átdolgozva

1. **Az évad alatt** a játékosok három frakció egyikének gyűjtenek hozzájárulást: **égetés** (Hamvasztók), **lepecsételés**
   (Lámpásőrzők), **gondozás** (Fonathallgatók). Hozzájárulás: küldetések, gyűjtött anyagok, események, világfőnök-sebzés.
2. **Az évad végén** a győztes kimenet átalakítja a régió *jelenét* azon a szerveren: égett láp hamuval és új bányákkal; pecsételt láp
   lámpásokkal és biztonságos utakkal; gondozott láp világító kertekkel és barátságos lápi lényekkel. Egyik sem „jó” vagy „rossz”
   vég: mindegyiknek van ára (az égett lápon nincs gyógyító moha, a pecsételt lápon a fonathallgatók elköltöznek, a gondozott lápon a
   Hamvasztók portyáznak).
3. **A Szerverkrónika** rögzíti: „A Sóhajlápot 2027 telén a Hamvasztók égették fel, a döntő lángot X gyújtotta.” A pillanat dérképként
   a Krónikacsarnokba kerül.
4. **Ami megmarad:** a Fonatemlékben az *eredeti* láp (az évad előtti állapot és az évad fő eseményei); a Parázsálomban a pecsételt és a
   gondozott láp egyedi tartalma; az évadfejezet egyéni story-instance-ként; a világfőnök a Visszhanghéten.
5. **Egy fél évvel később érkező játékos** a felégetett lápot látja, a Krónikacsarnokban megtudja, mi történt, az emlékkútnál bejárja a
   régi lápot, a mécsesnél „megálmodja” a másik két utat, és mindhárom állapot bossát legyőzheti. Ami nem jár neki: a „döntő láng”
   címe és az eredeti, „valódi” égett-lápi kozmetikum, mert az történelem, nem tartalom.

**Költségkorlát (változatlan):** régiónként és évadonként legfeljebb **3 előre megtervezett állapot**, ugyanazon a térképen tile-,
prop- és NPC-cserével. A D-031 ezért alig drágább: a három állapot úgyis elkészül, a Fonatemlék és a Parázsálom ugyanazt a térképet
tölti be egy állapotkulccsal, instance-ként. Új költség: a belépési pont (emlékkút, mécses), a csoportméret-skálázás és a
jutalomtábla.
→ Átadás: Lead Programmer – állapotkulccsal betölthető zóna-instance (ugyanaz a térkép több állapotban), a T3 szerverarchitektúra
részeként; a Szerverkrónika olvasható exportja.

### 8.4 Változatok (röviden)

| | **A – Három út** (javasolt) | B – Csak krónika + visszhang | C – Forgó állapotok |
|---|---|---|---|
| Lényeg | Fonatemlék + Parázsálom + Krónikacsarnok, évadfejezet, Visszhanghét | a nyílt világ egy állapotban marad, a többi csak a krónikában és rövid visszhang-eseményekben él | a régió évadonként végigforog az állapotain; a közösség csak a sorrendet és az időtartamot dönti el |
| D-031 | ✅ minden tartalom játszható marad | ⚠️ a nem választott állapotok egyedi tartalma elvész – a D-031-et sérti | ✅ minden állapot visszatér |
| A döntés súlya | ✅ nagy: a *jelen* és a történelem a közösségé | ✅ nagy | ❌ kicsi: „úgyis visszajön” |
| Költség | közepes (instance-belépés, skálázás) | alacsony | alacsony–közepes (élő állapotváltás) |
| Lore | ✅ a Három Erőből következik | semleges | ⚠️ magyarázatra szorul |

**Javaslat: A.** A B olcsóbb, de a D-031-gyel ütközik. A C megtartja a tartalmat, de elveszi a döntés súlyát, ami a pillér 8
lényege.

## 9. Rejtett felfedezések rendszere

### 9.1 Elvek
1. **Minden titoknak legalább három nyoma van**, legalább két különböző helyen és típusban (például relief + NPC-mondat + napló). Senkinek
   ne kelljen wikit olvasnia, de a közösség gyorsabb legyen.
2. **A nyom a világban van**, nem küldetésnaplóban. A **Vándornapló** [J] rögzíti, amit láttál (szöveg, kép), de nem fejti meg.
3. **A felfedezés jutalom, nem erő** (pillér 2): stílus, lore, rövidítés, kozmetika, cím. A nyers erő a felszerelésből jön.
4. **Az iskolák látni engednek** (3.5): egyes jelek csak a megfelelő mesteri szinttel olvashatók. Így a különböző buildek különböző
   titkokat találnak, ezért érdemes beszélgetni és csapatban felfedezni. Mindig van lassabb, iskola nélküli kerülőút (D-023).
5. **Nincs elveszett titok** (D-031): ha egy nyom egy régióállapottal együtt eltűnne, a Fonatemlékben megtalálható (8.2).

### 9.2 A nyomok típusai [J]

| Típus | Példa | Kapcsolat |
|---|---|---|
| **Lore-töredék** | napló, sírfelirat, levél, NPC harmadik sora | Edra: „háromszáz éve” [K]; a Parázstáncos elszenesedett naplója |
| **Jelírás** (4 írás) | lámpásjel, fonatjel, dérrúna, vésett jel | 3.5 |
| **Relief / tárgy** | érinthető falkép, oltár, szobor, öreg fa | Spórakripta reliefjei [K] (Lámpásőrző), öreg fák (Spóraszavú) |
| **Szertartás** | adott helyen, adott feltétellel végzett cselekvés | mozdulatlan állás fény nélkül; láng vitele sérülés nélkül; teliholdkor kioltott tűz |
| **Környezeti rejtvény** | eltérő növényzet, hiányzó fa a sorban, rossz irányba eső árnyék; erőreakció (3.8) | rejtett ösvény, rejtett terem |
| **Micélium-emlék** | a holtak „visszhangja”: rövid jelenet egy elnyelt korból | Spóraszavú és fonathallgatók; a 2.5-réteg darabkái (ha a CD megtartja) |
| **Közösségi rejtvény** | több régióba szórt darabok, időzített jel (évszak, napszak) | ereklyék (9.4), szervertörténelmi „elsőként” |

### 9.3 Stílusok

A stílusok térképe a 3.6 pontban van (a Három Erő találkozásai szerint).

### 9.4 Unique tárgyak: az Elnyelt Korok ereklyéi [K – W-008; a részletek javaslatok]

- A szerverenként egyetlen példányban létező Unique tárgyak (pillér 7) az előző négy korszak **ereklyéi**: egy hős, egy mester vagy egy
  uralkodó emléke, amelyet a Fonat megőrzött vagy a Dér befagyasztott. Példák [J]: **A Lámpásvivő mécsese** (Ötödik Gyújtás), **a
  Negyedik Korszak királyának jégbe zárt koronája**, **az Első Kovács üllőkalapácsa**.
- **Erő és ereklye [J]:** minden ereklye egy erőhöz vagy a halandó mesterséghez kötődik, és az ehhez tartozó címkéjű képességeket
  módosítja (3.8; ITEMS_ECONOMY 2.4: a Unique **más**, nem **több**). Például *Parázsél*: a Láng-címkéjű képességek a pengére égnek.
- **Megszerzés:** hosszú felfedezési lánc (9.2 minden típusa), a végén egy próba. A lánc darabjai közös tudásként terjedhetnek, de a
  tárgyat csak egy játékos kapja meg, és a Szerverkrónika rögzíti.
- **Személyes emlék:** mindegyik ereklyéhez tartozik egy rövid micélium-emlék, amelyet csak a tulajdonos láthat.
- **D-031 és az ereklyék [J]:** az ereklye-lánc nem kötődhet egyetlen régióállapothoz. Ha egy szerverdöntés megváltoztatja a régiót, a
  lánc nyomai az új állapotban más formában is megvannak, vagy a Fonatemlékben elérhetők.
- **Gazdasági szabályok:** a T2 (`ITEMS_ECONOMY.md` 3.) és a D-032 pontosítandó tételei (a visszatérés biztonsági szabályai,
  tulajdonosi figyelmeztetés) szerint. Lore-keret [J]: ha a tulajdonos sokáig inaktív, az ereklye „visszatér a Fonatba”, és új lánc
  nyílik meg érte; a krónika a korábbi hordozókat megőrzi.

## 10. Q-016 – Spóraszavú [K – D-030: csak stílus, frakció nélkül]

A micélium nem játszható frakció, a Spóraszavú **egy stílus** (PROGRESSION 4.3), amely megérti a hálót, de nem szolgálja. A
fonathallgatók semleges/kétes frakció, a Szürke Fonat emberi szekta és a fő ellenséges frakció. A semleges micélium (W-006) mellett a
Spóraszavú nem „áruló”: egy nézőpont, amelyet a falusiak gyanúval néznek (társadalmi ár, PROGRESSION 4.3). Az Éjföld-kiegészítő (5.1)
később megnyithatja a micéliummal együtt élő nép *lore-oldalát*, de frakcióválasztás és frakció-PvP nélkül: a karakter továbbra is
szabadon felveheti és leteheti a stílust (D-024, D-028).

## 11. Névadás és lokalizáció [K – D-030: magyar forrás + átköltött angol, kulcsalapú lokalizáció]

1. **Nagy tulajdonnevek** (világ, kontinensek, régi korok személyei): kitalált, mindkét nyelven kiejthető szavak, **ékezet nélkül**,
   és nem fordítjuk őket: *Aldmor*, *Elmora*.
2. **Helynevek és fogalmak**: beszélő magyar összetételek, átköltött angol párral (nem szó szerinti fordítás): Lámpásvölgy →
   *Lanternhollow*, Mohaszél → *Mossmarch*, Örökmécses → *Everflame*, kötött vándor → *Flamebound*, Láng/Fonat/Dér → *the Flame / the
   Weave / the Rime*. Az M1 azonosítói (`lantern_hollow`, `whispering_wilds`) már ezt a rendet követik.
3. **Személynevek**: rövidek, nemzetközileg kiejthetők, nem fordítjuk őket (*Edra, Halvard, Liss*). A ragadványnév fordítható
   („Edra, a mécsesőr” → *Edra the Lampkeeper*). Kultúránként hangzásrend: mohaszéli (rövid, puha), kalászföldi (régies, -vard,
   -mund), lápi (lágy, hosszú magánhangzók), hegyi (kemény mássalhangzók).
4. **Kódazonosítók** angol `snake_case`.
5. **Szójegyzék két nyelven** (`WORLD.md` 8.). A szövegek kulcsalapú lokalizációs fájlba kerülnek (Lead Programmer, T3/T8). Új nevet
   csak mindkét alakkal veszünk fel.
6. Kerülendő: valódi földrajzi nevekhez túl közeli nevek, más játékok védjegyes fogalmai, a csak ékezettel értelmes tulajdonnév.

## 12. Döntésre vár (CD) – csak az új, nyitott kérdések

| # | Kérdés | Lehetőségek | Javaslat | Állapot (2026-11-30) |
|---|---|---|---|---|
| 1 | Az iskolák és az erők kapcsolata (3.2–3.3): tűz = Láng, fény = Láng + Dér-árnyalat, jég = Dér, természet = Fonat + Láng-árnyalat; penge, tőr, íj = erő nélküli halandó mesterség; a háromszög két üres helye bővítési tartalék | elfogad / módosít | **Elfogadás** | Irányként elfogadva: D-043 |
| 2 | Ellenfél-ellenállási szabály (3.8–3.9): az I. fokozatban nincs erőfüggő sebzésmódosító; a II. fokozattól legfeljebb ±15%, csak a saját erő ellenállása, sebezhetőségi szorzó és immunitás nincs, a többi hatás cserealkus reakció | elfogad / szigorúbb (soha nincs módosító) / lazább (gyengeségek is) | **Elfogadás** (a számok a QA mérése után) | Irányként (D-043); a mérés: GDD 6.1 TV-007 |
| 3 | A D-031 megoldása (8.): **A** – Fonatemlék + Parázsálom + Krónikacsarnok, évadfejezet story-instance-ként, Visszhanghét / B – csak krónika + visszhang / C – forgó állapotok | A / B / C | **A** | Irányként (D-043); a `CONTENT.md` 5.2 formáival össze kell hangolni (nyitott) |
| 4 | Jutalom a nem választott kimenetekből (8.2): a Parázsálom teljes fejlődési jutalmat ad, az állapotfüggő kozmetikumot csak „álom” változatban; szervertörténelmi cím csak a valódi eseményből | elfogad / az álom-változat se / teljes egyenlőség | **Elfogadás** (gazdasági szabály, a T2-vel összehangolva) | Irányként elfogadva: D-043 |
| 5 | A C-réteg (2.5): maradjon-e rejtett endgame-felfedezés, hogy „a szent lángok emlékkel is táplálhatók” | igen, töredékesen, csak V. fokozatban / elvetés | **Igen, töredékesen**; a semleges micéliummal ez alku, nem bűn | Irányként elfogadva: D-043 |

## 13. Fogalmak

### 13.1 Elfogadott fogalmak (felvéve a `WORLD.md` 8. pontjába)

Három Erő, Láng, Fonat, Dér, Lángkor, Ötödik Lángkor, Elnyelés, Elnyelt Korok, kötött vándor, Szerverkrónika, ereklye, Elmora és a
7 régió (munkaverzió), a 7 iskola (D-025). A pontos HU–EN pár a `WORLD.md` szójegyzékében van.

### 13.2 Új javaslatok (a CD döntése vagy a tartalom elfogadása után kerülnek a szójegyzékbe)

| Fogalom (HU) | EN-javaslat | Jelentés |
|---|---|---|
| Árnyalat | shade | Egy iskola második erejének nyoma (fény: Dér, természet: Láng) (3.1) |
| Halandó mesterség | mortal craft | Erő nélküli fegyvernem: penge, tőr, íj (3.1) |
| Hangolódás | attunement | A mesteri szint lore-neve mágiaiskoláknál (3.4) |
| Szívterület | heartland | Egy erő legsűrűbb régiója (3.7) |
| Küszöb | the Threshold | Mohaszél szerepe: mindhárom erő gyenge találkozása (3.7) |
| Fonatjel, dérrúna, vésett jel | weave-sign, rime-rune, carved mark | Jelírások (3.5) |
| Őrspóra | warden spore | Az immunválaszként növesztett spóralény (4.2) |
| Góc | knot | Az emlékek csomópontja a hálóban (4.2) |
| Anyalény | mother-bloom | A gócot védő nagy spóralény, például a Spóraanya (4.2) |
| Emlékalak | memory-shape | Gombából formált emlék az elnyelt korokból (3.8) |
| Fonatemlék | Weave-memory | Instance egy régió korábbi állapotáról (8.2) |
| Emlékkút | Memory Well | A Fonatemlék belépési pontja (8.2) |
| Parázsálom | Emberdream | Instance a nem választott kimenetekről (8.2) |
| Dérkép, Krónikacsarnok | rime-image, Hall of Chronicles | A szervertörténelem befagyasztott pillanatai és kiállítóhelye Mécsvárban (8.2) |
| Visszhanghét | Echo Week | A lezárt évadok eseményeinek időszakos visszatérése (8.2) |
| Kalászkorona, Céhszövetség, Szürkevadászok, Ködkéz | Sheaf Crown, Guild Concord, the Grey Rangers, the Mist Hand | Frakciók (6.2) |
| Hamvasztók, Dérőrök, Fonathallgatók, Szürke Fonat | Ashbringers, Rimewardens, Weavelisteners, the Grey Weave | Frakciók (6.2) |
| Mécsvár, Révhaza, Fonókert, Üllőkő, Csendkolostor | Wickhold, Havenhome, Weaver's Garden, Anvilstone, the Hushed Cloister | Városok és rendházak (5.4) |
| Ködszigetek, Éjföld, Fehér Csend | Mist Isles, Nightland, the White Hush | Későbbi kontinensek (5.1) |
| Üszög | the Blight | A háló visszanövése a kizsigerelt földeken Kalászföldön (5.4) |
| Vándornapló | Wanderer's Journal | A talált nyomokat rögzítő napló (9.1) |
| Lámpásvivő | the Lanternbearer | Az Ötödik Gyújtás legendás alakja (7.1) |

## A. függelék: elvetett kozmológiák (D-030 előtti változatok, röviden)

A CD a D-030-ban az **A** változatot (a Három Erő) választotta. A másik kettő csak dokumentációs célból marad itt.

- **B – „A Hamvadó Isten”:** Aldmor egy halott fényisten teste, a szent lángok a szívének parázsszilánkjai, a micélium a sírásó.
  Elvetve, mert a fényt „jóvá”, a micéliumot „rosszá” tette volna (ellentétes a W-006-tal), és egyetlen csúcspontra („feltámasztjuk az
  istent”) épült, amelyet évadokon át nehéz fenntartani.
- **C – „Az Álmodó Háló”:** a micélium Aldmor elméje, a fény emberi találmány, a szent lángok a hálóból kivont emlékből égnek.
  Elvetve mint alapkozmológia, mert a meleg, lámpásfényes hangulatot és Edrát utólag gyanússá tette volna. **Egy eleme nyitott
  kérdésként él tovább:** a „lángok emlékkel is táplálhatók” rejtett endgame-réteg (2.5, 12. pont 5. kérdés).
