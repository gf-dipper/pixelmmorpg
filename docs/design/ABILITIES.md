# Képességrendszer 2.0 – 8 elem, 8 fegyver, 8 kiegészítő (tervezési javaslat)

> **Tulajdonos:** World Designer. **Állapot:** tervezési javaslat a CD-nek. **Semmit nem rögzít**, a GDD-t nem módosítja. A CD dönt,
> a döntést a Technical Writer veszi fel a GDD-be.
> **Kiindulópont:** a koordinátor 2026-11-30-i vázlata, amelyre a CD azt mondta: „jól hangzik”. A CD kérése: „nézzék át és
> gondolják át, hogy lenne a legjobb”. Ez a dokumentum ezért **kritikusan átnézi** a vázlatot. Ahol jobb megoldást látok, azt
> javaslom, és jelölöm, mi változott.
> **Párhuzamosan:** a Lead Programmer (technika, balansz) és az Art Director (grafika, költség) ugyanezt a vázlatot nézi át. Ez a
> dokumentum a játéktervezői és a világépítési oldalt adja. **A Lead Programmer `ABILITIES_TECH.md`-jéhez (a munkaágon) igazítva**;
> az egyeztetés pontjai és az eltérések indoka: 10.1.
> **Keretek:** GDD 3. pont (pillérek, különösen az 1., 2., 3. és 11.), D-013, D-021, D-023 – D-030, D-035, D-037 – D-040, D-042;
> `PROGRESSION.md`, `WORLD_LORE.md` 3., `COMBAT_PVP.md` (4. státuszok, 6.3 R1–R8), `CHARACTER.md` 2., `ITEMS_ECONOMY.md` 2. és 4.
> **Utolsó frissítés:** 2026-11-30
>
> Jelölés: **[J]** = új név vagy kánonelem (javaslat). Ebben a dokumentumban **minden új képesség-, állapot-, reakció- és tárgynév
> [J]**, akkor is, ha a táblázatokban nem ismétlem a jelölést. **[V]** = a koordinátori vázlatból változatlanul átvéve,
> **[M]** = a vázlathoz képest módosítva. Minden szám (cooldown, sebzés, időtartam, sugár) **javaslat**: a végleges értékeket a QA
> balansztesztje után rögzítjük. 1 tile = 32 px. A cooldown (cd) másodpercben értendő.

## 1. Összefoglaló és alapelvek

**A modell egy mondatban:** a **fegyver a forma** (hogyan, hová, milyen tempóban üt), az **elem a tartalom** (milyen állapotot hagy,
mivel reagál, hogyan gyógyít), a **kiegészítő a második eszköztár**, a **végső képesség** pedig a harc csúcspontja. Egy build tehát
így áll össze: *fegyver + elemkő* · *kiegészítő + elemkő* · *1 végső a két elem egyikéből*.

**Képességsáv (a CD javaslata) [V]:** 2 fegyverképesség + 2 kiegészítő-képesség + 1 végső képesség, ehhez jön az alaptámadás és a
kitérés. A végső képesség harc közben töltődik (6. pont).

| # | Alapelv | Mit jelent a gyakorlatban |
|---|---|---|
| A1 | **Nincs kaszt** | A szerepet a fegyver, a kiegészítő és a két elem együtt adja. Harcon kívül minden bárhol cserélhető (D-024). |
| A2 | **Forma × tartalom** | A fegyver a telegraph alakját (kör, kúp, vonal, roham-csík) és a tempót adja. Az elem egyetlen szabállyal változtat minden képességen, és csak a kulcsképességek kapnak kézzel tervezett elemváltozatot. |
| A3 | **Semmi nem kötelező** | Egyik elem sem belépőjegy egyetlen régióba sem. Az ellenállás lényenként legfeljebb 15%, encounterenként átlagosan legfeljebb 10%, immunitás nincs (10. pont, 14.). Kő nélkül is lehet harcolni (8.5). |
| A4 | **Olvasható telegraph** | A telegraph **alakja** a fegyveré, a **kitöltése mindig a veszélyt** mutatja (`COMBAT_PVP.md` E2: sárga, narancs, lila, fehér). Az elemet egy 8×8-as **elemglifa** a telegraph közepén, a castoló VFX-e és a célpont jelikonja mutatja, sosem a kitöltés színe (ABILITIES_TECH 3.4). |
| A5 | **Minden elem gyógyít, de csak kiegészítőből** [V] | A gyógyítás csak a három támogató kiegészítőn van. Az elem a gyógyítás *jellegét* adja (2.6). Javasolt kivétel: a végső képesség (Q3). |
| A6 | **A felfedezés tudás, nem erő** | A reakciók, a rejtett képességek és a rejtett végsők oldalirányú lehetőségek, nem nagyobb számok (WORLD_LORE 9.1). |
| A7 | **Szélesség, nem nyers erő** | A mesteri szint új képességet, ágat és változatot nyit. A nyers erőt a felszerelés adja (D-025, D-037). |
| A8 | **Csapatban több, egyedül teljes** | A reakciók a társak állapotaival is működnek, de egyetlen build önmagában is kiválthat legalább egy reakciót (D-023). |

**Mit változtatnék a vázlaton (röviden):**

| # | Vázlat | Javaslat | Miért |
|---|---|---|---|
| 1 | Villám = Láng, Víz = Dér, a Dér–Fonat él üres | **[M] Villám = Láng + Dér** (a Fény párja), **Víz = Dér + Fonat** | Mindhárom erő pontosan 4 elemet érint. Kitölti a `WORLD_LORE.md` 3.3 két üres helyét. Élesebb lesz a Tűz–Villám és a Víz–Jég különbség (2.1). |
| 2 | Víz: lökés és húzás | **[M] Víz: befelé sodor** (PvE), PvP-ben lassít. **Levegő: kifelé szór** | A PvP-behúzást az R5 tiltja. Így a Víz és a Levegő ellentétes irányba mozgat. |
| 3 | 6 állapot, köztük a „fagyott” | **[M] 8 elemjel, célpontonként 1, mind puha.** A Levegő jele *Sodort*, a Fényé *Feltárt*. A fagyás nem jel, csak reakció vagy kulcsképesség eredménye | A fagyás kemény CC, nem lehet alapjel (LP); minden elemnek legyen jele és reakciószerepe (2.4). |
| 4 | Árnyék: „átok”, „átkozott” | **[M] az állapot neve: *Jelölt*.** A lore szerint „a Fonat megjegyezte” a célt | A D-030 és a W-006 szerint az erők semlegesek; az „átok” erkölcsi színezetet ad. |
| 5 | Kétkezes fegyverhez csak viselt kiegészítő | **[M] Három hordmód:** kézi / övön hordott / viselt | A vázlat szerint a Nagykard, a Lándzsa és a Bot mellé csak a két támogató kiegészítő mehetne (4.0). |
| 6 | Tegez (csak íjjal) | **[M] Vadásztáska** (csapdák, háló, csali; bármely fegyverrel). Az íj különleges nyilai az Íj saját listájába kerülnek | A 8 kiegészítő közül egy ne legyen egyetlen fegyveré (4.0). |
| 7 | Gyógyítás csak kiegészítőből | **[M] Kivétel: a végső képesség** (például Hajnal). Közös cooldownú főzetek | Egyedül is játszható legyen, és ne alakuljon ki kényszer-build (D-023, PROGRESSION A változat kockázata). |
| 8 | Elemváltozat csak a kulcsképességeken | **[M] Elemtöltet** (–/1/2/K) minden képességen + elemszabály szerepenként, **csak kísérőhatásként** (jel + puha hatás). Időzítést, területet és kemény CC-t csak a K-felülírás változtathat, a windup csak nőhet | Egy szabály, kiszámítható, adatvezérelt, nem ad végtelen CC-t (2.5, LP). |
| 9 | Végső: elemenként 2–3 | **[M] 2 nyílt + 1 rejtett** végső elemenként, közös **Lendület**-mérővel | A rejtett végső a rejtett specializáció egyik rétege (6., 7.). |
| 10 | Lények ellenállása legfeljebb ~25% | **[M] lényenként legfeljebb 15%** (vegyes elemre a fele), **encounterenként elemenként átlagosan legfeljebb 10%** | A `WORLD_LORE.md` 3.9 ±15%-ot javasolt; az encounter-átlag az LP javaslata (10. pont, 14.). |
| 11 | Rejtett stílus helyett reakciók | **[M] Reakciók + rejtett képességek + rejtett végsők.** A meglévő stílusláncok feloldó láncok lesznek | A CD: „a képességek nagyon fontosak lennének” (7.). |
| 12 | Az elemkövet a mesterember teszi a foglalatba | **[M] A követ az Ékszerész csiszolja, a foglalatot a fegyver készítője adja, a cserét a játékos maga végzi** harcon kívül | A „szabadon cserélhető” csak így igaz (8.5). |

**Mennyiség:** 8 fegyver × (alaptámadás + 6) = 56 · 8 kiegészítő × 5 = 40 · végső: 16 nyílt + 8 rejtett · rejtett fegyver- és
kiegészítő-képesség: 16. Összesen kb. **120 alapképesség**, és kb. **90–100 kézzel tervezett elemváltozat** a K jelű képességeken
(fegyverenként 2 × 3, a kiegészítőkön 2 × 3, a csapatgyógyításon 8). Ez nagyságrenddel kevesebb, mint a 880 kombináció. Ehhez jön
**8 elemszabály**, **8 elemjel** és **12 reakció**.

## 2. A 8 elem

### 2.1 Lore: az elemek és a Három Erő [M]

A D-030 kozmológiája változatlan: három erő van, egyik sem jó vagy gonosz. **Az elem az erő megnyilvánulása** [V]: egy erő vagy két
erő találkozása, ahogy a halandó kéz megragadja. A `WORLD_LORE.md` 3.3 háromszögében a csúcsok a tiszta erők, az élek a
találkozások. A javasolt felosztás **megtartja** a meglévő két él-hozzárendelést (Fény = Láng + Dér; a Természet Fonat + Láng helye),
és **kitölti a két üres helyet** (tiszta Fonat, Dér–Fonat él), amelyeket a 3.3 „bővítési tartaléknak” jelölt.

```
                              LÁNG
                             (Tűz)
                            /      \
         Fény · Villám     /        \      Levegő
          (Láng + Dér)    /          \   (Fonat + Láng)
                         /            \
                      DÉR ──────────── FONAT
                     (Jég)    Víz     (Föld · Árnyék)
                          (Dér + Fonat)
```

| Elem | Erő | Hely | Lore (egy mondat) | Jelírás (8.2) | Ellenálló család (tiszta: 15%, vegyes: 7%) |
|---|---|---|---|---|---|
| **Tűz** | Láng | csúcs | A Láng mint emésztő változás: ami ég, átalakul. | lámpásjel | Hamulények 15% |
| **Fény** | Láng + Dér | él | A megtartott Láng: a Dér csendje tartja égve, ezért világít és nem fogyaszt (az Örökmécses lángja). | lámpásjel, dérrúna | Hamulények, Fagyottak 7% |
| **Villám** | Láng + Dér | él | A kitörő Láng: a Dér visszatartja, a Láng egyszerre szakítja át. A villám a megfagyott ég kisülése. | lámpásjel, dérrúna | Hamulények, Fagyottak 7% |
| **Jég** | Dér | csúcs | A Dér mint megállítás: a jég nem öl, hanem megállítja az időt egy darab világban. | dérrúna | Fagyottak 15% |
| **Víz** | Dér + Fonat | él | A felengedett Dér, amely a Fonat útjain jár: körforgás, oldás, tükör. A víz mindenhová visszatér. | dérrúna, fonatjel | Fagyottak, Spóralények 7% |
| **Föld** | Fonat | csúcs | A Fonat teste: termőföld, gyökér, a kő alatti háló. Megtart, ami rajta áll. | fonatjel | Spóralények 15% |
| **Árnyék** | Fonat | csúcs | A Fonat álma: ami elmúlt, annak emléke. Nem gonosz, csak idegen és türelmes (W-006). | fonatjel | Spóralények 15% |
| **Levegő** | Fonat + Láng | él | A Fonat lélegzete: a Láng melege emeli, és ez viszi a spórákat és a magokat. | fonatjel, lámpásjel | Spóralények, Hamulények 7% |

- **Egyensúly:** a Láng a Tüzet, a Fényt, a Villámot és a Levegőt érinti; a Dér a Jeget, a Fényt, a Villámot és a Vizet; a Fonat a
  Földet, az Árnyékot, a Vizet és a Levegőt. Mindegyik erő 4 elemet érint. A Fonatnak két tiszta eleme van (test és álom), mert ő a
  világ legmélyebb ereje.
- **A Fény és a Villám ugyanazon az élen** ugyanannak a találkozásnak két iránya: a Fény a *megtartott*, a Villám a *kitörő* Láng.
  Ez lore-szinten is kimondja, miért nem két tűzfajta a Tűz és a Villám.
- **Mechanikai haszna:** az erőnek van következménye a játékban: a jelírások olvasása (WORLD_LORE 3.5) és a családi ellenállás
  (WORLD_LORE 3.8) az elem erői szerint megy. Így egy vegyes elem két írást olvas, de két családon részleges ellenállásba ütközik.
- **D-030-hatás:** a kozmológia (W-004) nem változik. Az iskola–erő megfeleltetés a `WORLD_LORE.md` 3.2–3.3-ban [J] volt, ezt váltaná
  fel. A Természet-iskola tartalma a Földre (gyökér, tövis, moha) és a Levegőre (Szélroham, Vadonjárás) oszlik szét. A `WORLD.md`
  szójegyzékének „a tűz- és a fényiskola forrása” típusú sorai a CD döntése után frissítendők (10. pont, 6.).
- **A koordinátori felosztás (A)** is működik (Villám = Láng, Víz = Dér, a Dér–Fonat él üres). Ott azonban a Láng 4, a Dér 3, a Fonat 4
  elemet érint, és a Tűz–Villám, valamint a Víz–Jég pár ugyanabból az erőből merít. Javaslat: **B** (Q1).

### 2.2 Mechanikai identitás

| Elem | Ige | Elemjel (2.4) | Erősség | Gyengeség, ár | PvP-ellenjáték |
|---|---|---|---|---|---|
| **Tűz** | égés, robbanás, terület | Tűzjel (Égő) | a legnagyobb tartós sebzés, terület-megtagadás | nincs kontroll; a sebzés késik; az égő spóralény spórafelhőt enged (WORLD_LORE 3.8) | kisétálni a talajtűzből; tisztítás |
| **Villám** | lánc, ritmus, megszakítás | Villámjel (Töltött) | csoportban ugráló sebzés, a fehér körvonalas castok megszakítása | két találat kell (feltöltés, kisütés); magányos célon gyenge | a Töltött ikonnál távolodni a társaktól |
| **Jég** | lassítás, fagyasztás (csak reakcióból és kulcsképességből), falak | Jégjel (Hűlő) | a legerősebb mozgáskontroll, utak elzárása | a legkisebb sebzés; a fagyasztást a következő találat feloldja | a Hűlő jel alatt kerülni a Víz- és a Villám-találatot; Tűz-gyógyítás leolvasztja |
| **Víz** | sodrás befelé, tisztítás, nedvesítés | Vízjel (Nedves) | a reakciók katalizátora (4 reakció), tisztítás, csoportosítás | önmagában kis sebzés | a Nedves állapot idejére kerülni a Villámot és a Jeget |
| **Föld** | védelem, gyökerezés, rengés | Földjel (Megingott) | önvédelem (Kőhéj), tempótörés, törésmérő | a leglassabb, kevés mozgásképesség | messziről harcolni; a Megingott alatt nem kezdeni nagy castot |
| **Levegő** | gyorsaság, szórás kifelé, lövedék-eltérítés | Széljel (Sodort) | mozgás, pozicionálás, a lövedékek elleni védelem | a legkisebb közvetlen sebzés | közelharc; a lökés legfeljebb 2 tile (R5) |
| **Fény** | feltárás, vakítás, társvédelem | Fényjel (Feltárt) | csapattámogatás (pajzs a társnak, sebzés a társnak), a lopakodás ellenszere | egyedül a legkisebb haszon | szétszóródni; a vakítás után 3 s immunitás |
| **Árnyék** | jelölés, áthelyezkedés, hátba támadás | Árnyékjel (Jelölt) | egyetlen cél gyors kivégzése hátulról, mozgás a jelöltek között | gyenge tömeg ellen; frontálisan átlagos | a hátat falnak vetni; Fénnyel kioltani a jelet |

### 2.3 A veszélyes párok szétválasztása

| Pár | Közös | Különbség (a döntő pont) |
|---|---|---|
| **Víz – Jég** | mindkettő Dér, mindkettő lassíthat | A Jég **megállít** (lassítás, falak, a kulcsképességeken fagyás). A Víz **mozgat és előkészít**: befelé sodor, tisztít, és Nedves állapotot ad, amely más elemekkel reagál. A Jég végpont, a Víz kiindulópont. |
| **Tűz – Villám** | mindkettő Láng, mindkettő sebez | A Tűz **időben** sebez (égés, talajtűz, terület). A Villám **térben** sebez: azonnali, célról célra ugrik, és kettes ritmusban működik (feltöltés, kisütés). A Tűz zónát tart, a Villám csoportot büntet és megszakít. |
| **Levegő – Villám** | mindkettő gyors | A Villám a **sebzést** viszi át célról célra (kisülés). A Levegő a **testet** mozgatja: hátralökés, saját gyorsaság, lövedék-eltérítés. A Villám tempót ad a képességeknek, a Levegő a karakternek. |
| **Levegő – Víz** | mindkettő mozgat | A Levegő **kifelé** szór, a Víz **befelé** gyűjt. A kettő együtt tudatos pozicionálás: összesodrás, majd szétszórás. |
| **Föld – Jég** | mindkettő kontroll | A Jég az ellenfél **mozgását** veszi el, a Föld a **tempóját** (Megingott: hosszabb windup), és téged véd. |
| **Fény – Árnyék** | ellentétes pólusok | A Fény **feltár és társat véd**, az Árnyék **jelöl és egyedül öl**. Egymás állapotát kioltják (Kioltás reakció). |

### 2.4 Elemjelek [M]

**Két réteg (az LP modellje, ABILITIES_TECH 2.1):** az **elemjel** a reakció bemenete. Mindig **puha** (lassítás, DoT vagy módosító,
sosem cselekvés- vagy mozgástiltás), és **célpontonként legfeljebb 1** van belőle. A **hatás** a `COMBAT_PVP.md` 4.1 listája
(lassítás, gyökerezés, fagyasztás, kábítás, vakítás…). Ha új jel érkezik: azonos elem esetén frissít; ha a pár szerepel a reakciók
között (5.2), reakció történik, és mindkét jel elfogy; különben az új jel felülírja a régit. Minden jel 4 s-ig tart, és csak
ellenséges célra kerülhet.

| Jel (állapot) | Elem | Hatás (PvE) | PvP-eltérés | Viszony a `COMBAT_PVP.md` 4.1-hez |
|---|---|---|---|---|
| **Tűzjel (Égő)** | Tűz | sebzés idővel | PvP-szorzóval | = Égés |
| **Villámjel (Töltött)** | Villám | a következő Villám-találat kisüti: kis extra sebzés, legfeljebb 3 ugrás a már megjelölt célokra (az ugrás nem jelöl) | legfeljebb 1 ugrás játékosra | új |
| **Jégjel (Hűlő)** | Jég | −20% mozgás (a kitérés hosszát nem csökkenti) | ugyanaz | = Lassítás. **A Fagyasztás nem jel**, csak reakció (Átfagyás) vagy kulcsképesség eredménye, közös DR-rel |
| **Vízjel (Nedves)** | Víz | −10% kapott Tűz-sebzés; a legtöbb reakció alapja | ugyanaz | új |
| **Földjel (Megingott)** | Föld | a cél következő windupja +0,2 s (lassabban kezd), a törésmérőt +50%-kal tölti | +0,15 s | új; *hosszabb* telegraphot okoz, ezért PvP-ben is tisztességes |
| **Széljel (Sodort)** | Levegő | a következő hátralökés rajta ×1,5 (PvP-ben összesen legfeljebb 2 tile) | ugyanaz | új (az LP javaslata) |
| **Fényjel (Feltárt)** | Fény | nem lehet láthatatlan; a következő, **más forrásból** érkező találat +15% | ugyanaz | a Sebezhetőséget váltja (csapat-szinergia, plafon +20%) |
| **Árnyékjel (Jelölt)** | Árnyék | hátulról +20% sebzés, −25% kapott gyógyítás | +10%, −25% | a Méreg gyógyításcsökkentését veszi át |

- **Olvashatóság (TV-008):** célpontonként 1 jelikon. A HP-sáv fölötti 3 ikonhely prioritása: kemény CC > elemjel > DoT > a többi.
- **A Fény jele szándékosan nem „hátulról +X%”** (az LP egyik ötlete), mert az az Árnyék identitása. A Feltárt a *társnak* ad előnyt.

### 2.5 Az elem szabálya a képességekre [M]

Minden képességnek van egy **elemtöltete** (adatmező, a séma az LP-é):
- **–:** nincs elemhatás;
- **1:** jel;
- **2:** jel és puha kísérőhatás;
- **K:** kulcsképesség. Kézzel tervezett felülírás, amely időzítést, területet és kemény CC-t is változtathat; a windup csak nőhet.

Az elemszabály **csak kísérőhatás**: a képesség időzítéséhez, területéhez és CC-jéhez nem nyúl. Csak az elsődleges találat jelöl. Az
ugrás, a fröccsenés, a talajfolt-tick és a reakciósebzés nem jelöl. A jelölésnek belső cooldownja van (forrás × cél × elem, 0,5 s).

| Elem | Töltet 1 | Töltet 2 (puha kísérő) | Terület, talaj | Mozgásképesség (dash) | Védekező képesség |
|---|---|---|---|---|---|
| **Tűz** | Tűzjel | + 1,5 s égő talajfolt a találat helyén (látható) | a terület 2 s-ig ég | égő nyom 1,5 s | a közelharci támadó Tűzjelet kap |
| **Villám** | Villámjel | ha már Villámjeles: kisülés (1 ugrás, 0,3×) | – | az áthaladt célok Villámjelesek | a blokkolt támadó Villámjelet kap |
| **Jég** | Jégjel | + 1,5 s csúszós talajfolt (−30% mozgás az ellenfélnek) | csúszós talaj | jégcsík | a támadó Jégjelet kap |
| **Víz** | Vízjel | + 1 tile sodrás a képesség középpontja felé (csak PvE; PvP: −25% mozgás 1 s) | pocsolya: aki belép, Nedves | pocsolya a kiindulási ponton | 1 negatív állapot lemosása rólad |
| **Föld** | Földjel | + Kőhéj rajtad (5% max HP elnyelés, 4 s) | repedések: aki belép, Megingott | érkezéskor r 1 Földjel | + Kőhéj (5% max HP) |
| **Levegő** | Széljel | + a meglévő hátralökés +1 tile (PvP: összesen ≤ 2) | szélmező: a lövedékek kitérnek a közepéről | +25% távolság | 1 s-ig az ellenséges lövedékek elkanyarodnak tőled |
| **Fény** | Fényjel | + a legközelebbi társad pajzsot kap (3% max HP) | a terület fényes: a lopakodók látszanak | a kiindulási ponton r 1 Fényjel | a legközelebbi társ is kap pajzsot |
| **Árnyék** | Árnyékjel | + 2 s-ig a cél nem lát 3 tile-nál messzebbre (lény: célpontvesztés, ha messzebb vagy) | árnyékfolt: benne a lények 3 tile-ra látnak | 0,5 s halványulás (PvE: a lények nem célozzák) | a támadó Árnyékjelet kap |

- **Az alaptámadás** kombójának csak az utolsó ütése visz 1-es töltetet. Így az elem nem „mindig be van kapcsolva”, és nincs jelspam.
- **A töltet nem sebzés:** az elemhatás értékkerete minden elemnél azonos (javaslat: a képesség értékének kb. 10–15%-a). A QA
  buildenként méri (TV-007 mintájára: egyik elempár sem > 30%-kal gyorsabb a mediánnál).
- **Azonos elem a fegyveren és a kiegészítőn:** nincs reakció, de a jel 5 s-ig tart, és a 2-es kísérők 25%-kal erősebbek. A „tiszta
  tűzmágus” így erősebb jeleket kap, a vegyes build pedig reakciókat. Ez oldalirányú választás.

### 2.6 Gyógyítás elemenként (csak a támogató kiegészítőn) [M]

A gyógyító képesség **formáját** a kiegészítő adja (Talizmán: önfenntartás; Lámpás: csapat; Totem: lerakott). A **jellegét** az elem
szabálya. A Lámpás kulcsgyógyítása (Mécsesláng) elemenként kézzel tervezett változatot kap. Ezek a vázlat példái [V], pontosítva.

| Elem | Gyógyítási szabály (minden gyógyító képességre) | Lámpás-kulcsváltozat | PvP-korlát |
|---|---|---|---|
| **Fény** | tiszta: +20% gyógyítás, nincs mellékhatás | **Mécsesfény:** a kör közepén állók +30% | – |
| **Víz** | áramló: a gyógyítás 40%-a átpattan a legsérültebb társra (legfeljebb 2 ugrás), és lemos 1 negatív állapotot | **Gyógyhullám:** a hullám előre halad, minden társon átmegy | ugrás csak 3v3-ban |
| **Föld** | megelőző: a túlgyógyítás Kőhéjjá válik (6 s) | **Kőbőr:** kisebb gyógyítás, de 6 s −25% kapott sebzés | Kőhéj legfeljebb 10% max HP |
| **Levegő** | mozgató: a gyógyított társ 1,5 s-ig +30% sebesség, a kitérése azonnal visszatöltődik | **Mentőszél:** a gyógyított társ következő kitérése +1 tile | a kitérés-visszatöltés 20 s-onként egyszer |
| **Tűz** | kiégető: a gyógyítás leégeti a negatív állapotokat, cserébe −30% gyógyítás | **Kiégetés:** minden negatív állapot leég, utána 3 s-ig a társ találatai Égőt raknak | – |
| **Villám** | tempó: −20% gyógyítás, de a gyógyított társ legrövidebb hátralevő cooldownja −1 s | **Életszikra:** megtöri a társ kemény CC-jét (célonként 20 s-onként egyszer) | a CC-törés PvP-ben 30 s |
| **Jég** | megőrző: a gyógyítás 6 s alatt jön (HoT), de +20% | **Jégsír:** a társ 2 s-ig mozdulatlan jégbe zárva: −80% kapott sebzés, közben gyógyul. Nem sebezhetetlenség (legfeljebb 0,5 s lehetne, ABILITIES_TECH 3.2) | 1,5 s; célonként 30 s-onként egyszer |
| **Árnyék** | szívó: a gyógyítás fele a közeli Jelölt ellenfelek életéből jön; Jelölt nélkül −40% | **Árnyékkötés:** 3 s-ig a társ nem eshet 1 HP alá, utána a felgyűlt sebzés 50%-a 4 s alatt lefolyik | célonként 60 s-onként egyszer |

**Önfenntartás gyógyító kiegészítő nélkül (D-023):** a harcon kívüli regeneráció (D-021), a főzetek közös cooldownnal (`CHARACTER.md`
4.2, 20 s), a védekező képességek (Hárítás, Pajzsfal, Kőhéj) és a végső képesség (Q3) adják. A QA-mérce: minden *fegyver + harci
kiegészítő* build egyedül, főzetekkel teljesíti a Spóraanya-harcot a D-020 sávjában (60–120 s). Ha nem, a kivételt bővíteni kell,
nem a Talizmánt kötelezővé tenni.

## 3. A 8 fegyver

**Közös szabályok:** a fegyver adja az alaptámadást és a 6 képességes listát, amelyből 2 kerül a sávba. Minden fegyvernek van
legalább egy mozgás- vagy védekezőképessége. A **K** jelű képességek elemváltozata a tárgy mesteri 4. szintjétől érhető el, bármely
elemmel (8.2). A nagy sebzésű képességek PvP-windupja ≥ 0,45 s (D-038). Nincs azonnali teleport: minden „mögé kerülés” átsuhanó
dash, ≥ 0,15 s (R3). Egyetlen képesség sem ad 0,5 s-nál hosszabb folyamatos sebezhetetlenséget, és az i-frame aránya 10 s alatt
legfeljebb 40% (ABILITIES_TECH 3.2). A láthatatlanság PvP-ben „homály” (vibráló körvonal 2 tile-on belül). Oszlopok: **Elem** =
elemtöltet (2.5).

### 3.1 Kard (egykezes) – párbajozó, hárítás, roham [V]

Alaptámadás: **Kardív**, háromütéses kombó (28×20 px-es ív, 0,35 s).

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| Pengeroham | 2,5 tile-os vetődés szúrással, az útvonalon sebez | 0,2 s guggolás; oldalra kitérhető | sebzés, mozgás | 6 | 1 |
| **Hárítás** | 0,4 s-os ablak: az elölről jövő találat elmarad; PvE-ben a támadó 1 s kábult, PvP-ben Megingott, és 0,5 s visszavágási ablak nyílik | nincs; reflexpróba | védekezés, kontroll | 10 | K |
| Forgóvágás | vágás 360°-ban, r 1,5 | 0,3 s pörgés-előkészítés | tömeg | 8 | 1 |
| **Megtörő csapás** | lassú, nehéz ütés, megszakítja a windupot | 0,6 s felemelt kard | kontroll, sebzés | 12 | K |
| Oldallépés | 1,5 tile oldalra lépés vágással | 0,15 s | mozgás, védekezés | 7 | 1 |
| Elemi penge | 5 s-ig a Kardív minden ütése 1-es töltetű | a penge felizzik | sebzés | 15 | – |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Hárítás | **Tűz – Parázshárítás:** a hárított támadó Égő, a következő Kardív robban · **Villám – Visszacsapás:** a kisülés 2 közeli ellenfélre ugrik · **Levegő – Széllépés:** siker után 2 tile-t hátraszökken, a támadó hátralökve |
| Megtörő csapás | **Föld – Földhasító:** 4 tile-os repedés előre, Megingott vonal · **Villám – Ítéletcsapás:** sikeres megszakításkor r 1 villámcsapás · **Árnyék – Kivégzés:** a 30% HP alatti Jelölt célra +50% |

### 3.2 Nagykard (kétkezes) – nagy ívek, tömeg [V]

Alaptámadás: **Széles suhintás**, kétütéses kombó, 180°-os ív (0,6 s).

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Félhold** | tartható töltés (0,4–1,2 s), 270°-os ív, r 2; a töltéssel nő | a töltés látszik, sárgából narancsba vált | tömeg, sebzés | 8 | K |
| Rohamvágás | 3 tile előre, a végén lefelé csap | 0,3 s; roham-csík | mozgás, sebzés | 9 | 1 |
| Pörgő penge | 2 s-ig forog, fél sebességgel mozog, r 1,5 | látható pörgés; kisétálható | tömeg | 14 | 1 (célonként egyszer) |
| Talpcsapás | a földbe vág: r 2 kör, 1 s lassítás | 0,5 s | kontroll | 12 | 2 |
| **Megingathatatlan** | 3 s-ig nem lökhető hátra, nem szakítható meg, −20% kapott sebzés | kőszürke körvonal | védekezés | 18 | K |
| Kivégző csapás | felülről sújt, +100% a 30% HP alatti célra | 0,8 s (PvP ≥ 0,45 s) | sebzés | 15 | 2 |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Félhold | **Tűz – Lángfélhold:** égő ív marad a földön 3 s · **Levegő – Szélfélhold:** az ív hulláma 4 tile-ra előre repül · **Jég – Dérfélhold:** az ív helyén 3 s jég (−30% mozgás) |
| Megingathatatlan | **Föld – Kőtartás:** −35% kapott sebzés · **Árnyék – Árnyékvért:** aki megüt, Jelölt · **Tűz – Izzó vért:** a közelharci támadók Égők |

### 3.3 Tőr (egykezes) – orvgyilkos [V]

Alaptámadás: **Szúrássorozat**, 4 gyors szúrás (0,25 s).

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Árnylépés** | 2,5 tile-os dash a célzás irányába i-frame-mel (≥ 0,15 s); átsuhan a lényeken, és ha átsuhant egy célon, a háta mögött áll meg (célpont-rögzítés nincs) | elhalványulás; a dash vonala | mozgás | 7 | K |
| **Hátbaszúrás** | 2× sebzés, ha hátulról érkezik. PvP-ben egy találat ≤ 8% max HP (R2), a hátszorzó és a krit nem halmozódik | 0,2 s | sebzés | 6 | K |
| Elempenge | 6 s-ig minden ütés 1-es töltetű (a régi Méregpenge helyett) | a penge csillog | sebzés | 14 | – |
| Füstbomba | 2 tile-os füst 2 s-ig: a lények elvesztik a célpontot; láthatatlan vagy, amíg nem támadsz (PvP: homály) | felhő (PvP-ben látszik) | védekezés | 18 | 1 |
| Ínmetszés | gyors vágás, 3 s −30% mozgás | 0,1 s | kontroll | 9 | 1 |
| Pengetánc | 3 rövid dash ugyanazon cél körül, mindegyik ütéssel (≥ 0,15 s), az utolsó hátulról | a tánc körvonala | sebzés | 16 | 1 / ütés |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Árnylépés | **Árnyék – Árnyékjárás** (a CD példája): 4 tile-os átsuhanó dash (windup 0,25 s), minden átsuhant ellenfél Jelölt, a végén az utolsó cél mögött állsz · **Villám – Szikraugrás:** a dash vonala Töltött · **Levegő – Szélfutás:** 2 töltés (az i-frame-plafon alatt) |
| Hátbaszúrás | **Árnyék – Árnyékdöfés** (a CD példája): Jelölt célt hátulról PvE-ben mindig kritikusan talál; PvP-ben krit helyett +25%, a windup 0,45 s · **Tűz – Belső parázs:** Égő 6 s, a cél halálakor r 1,5 robbanás · **Jég – Dérszúrás:** Hűlő célon 0,75 s Fagyott (DR; PvP: 50% lassítás) |

### 3.4 Lándzsa (kétkezes) – hatótáv, döfés, területtartás [V]

Alaptámadás: **Döfés**, 2 tile hosszú vonal (0,45 s); a kombó 3. ütése 180°-os söprés.

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Áttörő döfés** | 3,5 tile-os vonal, minden célon áthatol | 0,4 s; vonal | sebzés | 7 | K |
| Rúdugrás | 3 tile-os ugrás (nem i-frame), érkezéskor kis kör | 0,3 s | mozgás | 9 | 1 |
| Körsöprés | 270°-os söprés, 1 tile hátralökés | 0,35 s | kontroll | 8 | 1 |
| **Állásfoglalás** | a lándzsát leszúrja: 4 s-ig a hegye előtt 2 tile-os ív. Aki belép, megtorpan (a rohamozó lény megáll és Megingott; PvP: 0,5 s 60% lassítás) | látható ív | területtartás | 16 | K |
| Hajítás | a lándzsát 6 tile-ra dobja; újra megnyomva visszarepül, útjában sebez; addig rövidebb a döfés | 0,45 s | sebzés | 12 | 2 |
| Hármas döfés | 3 gyors döfés 0,6 s alatt | 0,2 s | sebzés | 6 | 1 |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Áttörő döfés | **Villám – Villámdárda:** a vonal végén r 1 villámcsapás, lánc · **Jég – Jégtüske:** a vonalon 2 s-ig jégtüskék (fal) · **Víz – Árdöfés:** az ár a vonal végére sodorja a lényeket (PvP: lassítás) |
| Állásfoglalás | **Föld – Kőfal-tartás:** a zóna kőfal, lövedéket fog · **Tűz – Lángsáv:** a zóna ég · **Levegő – Szélgát:** a zóna eltéríti a lövedékeket |

### 3.5 Buzogány (egykezes) – kábítás, páncéltörés, harcoló támogató [M]

A vázlatban „kábítás, páncéltörés, tank”. Ez erősen átfed a Kard + Pajzs párossal. Javaslat: a Buzogány a **csapatot erősítő
közelharcos** is legyen (a „paladin” helye), a tank-szerep pedig főleg a Pajzsból jöjjön.

Alaptámadás: **Csapás**, kétütéses kombó (0,45 s); a 2. ütés a törésmérőt is tölti.

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Fejbe kólintás** | 1 s kábítás (PvP 0,75 s, DR) | 0,35 s (PvP 0,45 s); lila | kontroll | 12 | K |
| Páncéltörés | a cél Védelme −30% 6 s-ig | 0,3 s | sebzés-előkészítés | 10 | 1 |
| Földcsapás | a talajra csap, r 2 | 0,5 s; kör | tömeg | 9 | 2 |
| **Csatakiáltás** | r 3: a társak +10% sebzés 5 s; a lények 3 s-ig rád figyelnek (PvP: a társak kitérés-cd −1 s) | nincs | támogatás, aggro | 20 | K |
| Ugró csapás | 3 tile-os ugrás, érkezéskor r 1,5 kör | 0,3 s; célkör | mozgás | 10 | 1 |
| Bosszúálló | 4 s-ig a kapott közelharci találatokra automatikusan visszacsap (legfeljebb 3) | narancs aura | védekezés | 16 | 1 |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Fejbe kólintás | **Föld – Rengető kólintás:** rövidebb kábítás, de r 1,5 Megingott · **Villám – Mennydörgés:** lánc 2 célra, Töltött · **Fény – Ítélet:** a kábított cél Feltárt, a társak +25% rajta |
| Csatakiáltás | **Fény – Lángszó:** a társak kis pajzsot kapnak · **Föld – Kőszó:** a társak −10% kapott sebzés · **Levegő – Szélszó:** a társak +20% sebesség 2 s |

### 3.6 Íj (kétkezes) – távolsági [V]

Alaptámadás: **Nyílvessző**, 8 tile; tartva 0,6 s felhúzás → 2× sebzés.

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| Hátraugrás-lövés | 2 tile-t hátraugrik, közben lő | nincs | mozgás, védekezés | 8 | 1 |
| **Nyílzápor** | 3×3 tile-os terület 4–6 tile-ra | talajjel 0,8 s | tömeg | 10 | K |
| **Átütő lövés** | egyenes lövés, minden célon áthatol | 0,4 s célzás, fénycsík | sebzés | 9 | K |
| Többes lövés | 5 nyíl legyezőben | 0,3 s | tömeg | 7 | 1 |
| Kiszorító lövés | 1,5 tile hátralökés | 0,25 s | kontroll | 10 | 1 |
| Különleges vessző | a következő 3 lövés 2-es töltetű (az egykori Tegez szerepe) | a vessző hegye izzik | sebzés | 14 | – |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Nyílzápor | **Tűz – Tűzeső:** a terület 3 s-ig ég · **Jég – Jégeső:** Hűlő, csúszós talaj · **Villám – Viharnyilak:** a terület Töltött céljai között villám ugrál |
| Átütő lövés | **Levegő – Szélnyíl:** az útjába eső lövedékeket eltéríti, a végén hátralök · **Fény – Napsugár-nyíl:** minden eltalált Feltárt, a vonal 2 s-ig világít · **Árnyék – Árnyvessző:** a Jelölt célról a következő Jelölt célra pattan |

### 3.7 Bot (kétkezes) – nagy területi varázslatok [V]

Alaptámadás: **Elemlövedék**, 7 tile, lassú; a kombó 3. lövedéke r 0,5 robbanás.

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Elemgömb** | lassú gömb, becsapódáskor r 1,5 robbanás | 0,45 s; lassú, kitérhető | tömeg | 6 | K |
| **Elemvihar** | 4×4 tile-os vihar 4–6 tile-ra, 4 s | talajjel 0,6 s | tömeg, kontroll | 16 | K (belépéskor 1; a tick nem jelöl) |
| Elemfal | 3 tile-os szilárd fal 4 s-ig, utat és lövedéket zár; aki hozzáér, 2-es töltetet kap | 0,3 s | védekezés, kontroll | 14 | 2 |
| Nóva | r 2 körülötted | 0,3 s | védekezés | 12 | 2 |
| Elemcsóva | 2,5 tile-os kúp, 1,2 s csatornázás, közben lassan mozogsz | látható kúp | sebzés | 10 | 1 (jelölési ICD) |
| Elemlépés | 3 tile-os dash, a nyomán elemfolt | nincs | mozgás | 10 | 1 |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Elemgömb | **Tűz – Tűzgolyó:** r 2, a helye ég · **Jég – Fagygömb:** becsapódáskor 6 irányba szilánkok · **Víz – Buborék:** a gömb 3 s-ig lebeg; aki belép, Nedves, és a közepe felé sodródik (PvP: lassul) |
| Elemvihar | **Jég – Hóvihar:** 40% lassítás és Hűlés · **Villám – Viharfelhő:** 0,5 s-onként villám a Töltött célokra · **Föld – Kőzápor:** hulló kövek, Megingott |

### 3.8 Pálca (egykezes) – gyors, mozgékony varázslás [V]

Alaptámadás: **Szikrasor**, gyors kis lövedékek (0,3 s, 6 tile); mozgás közben teljes sebességgel.

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| Kettős jel | 2 lövedék ívben a kurzor felé | 0,2 s | sebzés | 5 | 1 |
| **Suhanás** | 3 tile-os dash; utána 2 s-ig a következő képességed mozgás közben, lassítás nélkül castolható (a windup nem rövidül) | nincs | mozgás | 9 | K |
| Megszakító jel | gyors lövedék; megszakítja a fehér körvonalas castot | 0,15 s | kontroll | 12 | 1 |
| **Jelrobbantás** | 8 tile-on belül minden, a **te** elemjeledet viselő ellenfélen a jel felrobban: sebzés a hátralevő idő arányában, a jel elfogy | 0,3 s; a jelölt célok felvillannak | sebzés | 14 | K |
| Csapdarúna | lerakott rúna 6 s-ig (legfeljebb 2); aki rálép, 2-es töltetet kap | halvány rúna | kontroll | 10 | 2 |
| Tükörkép | hátrahagy egy képmást 2 s-ra (a lények azt támadják), te 1 tile-t ugrasz (PvP: a képmás áttetszőbb) | nincs | védekezés | 18 | – |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Suhanás | **Levegő – Szélsuhanás:** 2 töltés · **Villám – Villámsuhanás:** a dash vonala Töltött · **Árnyék – Árnysuhanás:** utána 1 s láthatatlanság (PvP: homály) |
| Jelrobbantás | **Tűz – Hamvasztás:** az Égő célok robbanása r 1-en továbbterjed · **Jég – Szilánkvihar:** a Hűlő célok 0,5 s-ra Fagyottak (DR; PvP: lassítás) · **Árnyék – Beteljesülés:** a Jelölt célokon +50%; ha egy cél meghal, a Jelrobbantás cd-je visszatöltődik |

### 3.9 Felesleges-e valamelyik fegyver, és mi hiányzik?

- **Egyik sem felesleges**, de két pár átfedésre hajlamos. **Kard – Buzogány:** a megoldás a 3.5 (a Buzogány harcoló támogató, a Kard
  párbajozó). **Bot – Pálca:** a Bot lassú és területi, a Pálca gyors és mozgó. Az eltérést a telegraph-tempó adja.
- **Hiányzó szerep:** nincs **egykezes, fizikai, távolsági** fegyver. Ezért nem lehet „pajzsos lövész” vagy „lámpásos vadász” buildet
  építeni. Erre a legjobb jelölt a **Kézi számszeríj** [J] (egykezes, lassú, erős lövés, újratöltés-ritmus).
- **További jelöltek a bővítésekhez:** **Harci kesztyű** [J] (ököl: a leggyorsabb közelharc, kombóláncok, nincs hatótáv) és **Kasza**
  [J] (íves, tömeg ellen, a Fonat-tematikához illik). **Az ostort nem javaslom:** a fő ígérete a behúzás, ezt pedig a PvP tiltja (R5).
- **Ha a CD pontosan 8 fegyvert akar, és a lefedettség a fő szempont,** a Pálca helyére a Kézi számszeríj is beférne. A Pálca + Lámpás
  azonban a legtisztább csapatgyógyító-páros, ezért a cserét nem javaslom. Inkább a számszeríj legyen az első bővítés (8.6).

## 4. A 8 kiegészítő

### 4.0 A kéz-szabály átgondolása [M]

**A vázlat szabálya** („egykezes mellé bármi, kétkezes mellé csak viselt: tegez, talizmán, totem”) **így nem működik jól.** A Tegez
csak íjjal használható, ezért a Nagykard, a Lándzsa és a Bot mellé csak a Talizmán és a Totem mehetne, vagyis mindkettő támogató
kiegészítő. A kétkezes közelharcos így sosem kaphatna harci kiegészítőt. Javaslat: **három hordmód**.

| Hordmód | Kiegészítők | Egykezes fegyverrel | Kétkezes fegyverrel |
|---|---|---|---|
| **Kézi** (a második kézben) | Pajzs, Varázskönyv, Lámpás | igen | nem |
| **Övön hordott** (a szabad kéz egy pillanatra elengedi a fegyvert) | Dobótőrök, Csáklya, Vadásztáska | igen | igen |
| **Viselt** (nyakban, háton) | Talizmán, Totem | igen | igen |

- **Az LP ugyanezt a hibát találta** (ABILITIES_TECH 5./2.), és a Csáklyát javasolta viseltnek (→ 40 pár). A hordmód-szabály ezt
  általánosítja: a Csáklya, a Dobótőrök és a Vadásztáska is övön hordott.
- **Eredmény:** az egykezes fegyverek mind a 8 kiegészítőt, a kétkezesek 5-öt vihetik (3 harci, 2 támogató). Ez 4 × 8 + 4 × 5 =
  **52 páros**, a vázlat 37-e helyett. Csapatgyógyító mindkét oldalon van: Pálca vagy Buzogány + Lámpás, illetve Bot + Totem.
- **Tegez → Vadásztáska [M]:** a Tegez csak az íjat szolgálná, így a 8 kiegészítőből egy egyetlen fegyveré lenne. A különleges nyilak
  az Íj saját listájába kerülnek (Különleges vessző, 3.6), a vadászeszközök (csapda, háló, csali) pedig bármely fegyverrel működő
  Vadásztáskába. Ha a CD ragaszkodik a Tegezhez, legyen ritka, Nevezetes íj-kiegészítő később (Q5).
- **Art-kérdés (Art Director):** az övön hordott kiegészítőnél a dobás egy rövid egykezes mozdulat a kétkezes fegyverrel is.
- **Kiegészítő-mesteri:** a kiegészítő 5 képességéből 2 kerül a sávba; a kis passzív (ITEMS_ECONOMY 2.1) a mesteri fában marad (8.2).

### 4.1 Pajzs (kézi, harci) – védelem

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| Pajzsfal | tartva elölről blokkol (lövedéket is), közben fél sebességgel mozogsz | a pajzs látszik | védekezés | – | 1 (a blokkolt támadóra) |
| **Pajzslökés** | rövid lökés előre: 1 tile hátralökés, 0,8 s kábítás (PvP 0,5 s) | 0,15 s; lila | kontroll | 9 | K |
| **Oltalomfal** | 3 tile széles energiafal maga előtt 4 s-ig; a mögötte állókat nem érik a lövedékek | 0,3 s | csapatvédelem | 18 | K |
| Védelmező ugrás | 3 tile-os dash a célzott irányban legközelebbi társhoz; a társ 3 s-ig −30% sebzést kap | nincs | támogatás | 15 | – |
| Visszaverés | 0,4 s-os ablak: a lövedéket visszaveri a lövőre | nincs | védekezés | 12 | 1 |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Pajzslökés | **Föld – Kőlökés:** kábítás helyett r 1,5 Megingott + Kőhéj · **Levegő – Szélroham:** 3 tile előre rohan, mindenkit félrelök · **Villám – Villámpajzs:** a lökés kisülése 2 célra ugrik |
| Oltalomfal | **Fény – Fénybástya:** a mögötte állók kis pajzsot kapnak · **Jég – Jégbástya:** a fal szilárd, utat is zár · **Árnyék – Árnyékfátyol:** a fal által elnyelt lövedékek lövője Jelölt |

### 4.2 Dobótőrök (övön, harci) – gyors távolsági kiegészítés

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Dobótőr** | gyors lövedék 5 tile-ra, egyszer átugrik a következő célra; 1 s lassítás | 0,1 s | sebzés, kontroll | 4 | K |
| **Tőrlegyező** | 5 tőr kúpban | 0,2 s | tömeg | 10 | K |
| Visszahívás | a földön vagy célokban lévő tőreidet visszahívod; útközben sebeznek | a tőrök felvillannak | sebzés | 8 | 1 |
| Tőrcsapda | 3 tőr a földbe; aki rálép, lassul | halvány csillogás | kontroll | 12 | 2 |
| Utolsó tőr | 2 tile-os hátraszökkenés és egy tőr | nincs | mozgás | 9 | 1 |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Dobótőr | **Villám – Szikratőr** (a CD példája): az elsődleges cél Töltött, a tőr 2 további célra ugrik át (az ugrás sebez, de nem jelöl) · **Árnyék – Árnytőr:** Jelöl, és a Jelölt cél felé az Árnylépés hatótávja +2 tile · **Jég – Jégtőr:** Hűlő, és a cél alatt 1,5 s csúszós folt |
| Tőrlegyező | **Villám – Villámlegyező** (a CD példája): minden windupot megszakít (PvP: csak a fehér castot) · **Tűz – Parázslegyező:** a tőrök a földbe állnak, és 2 s-ig égnek · **Levegő – Forgólegyező:** a tőrök visszatérnek, kétszer találnak |

### 4.3 Varázskönyv (kézi, harci) – ismétlés, védővarázs, tiltás

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Lapvihar** | 6 lap kering körülötted 4 s-ig; az ellenfélbe ütközve sebeznek | látható lapok | sebzés, védekezés | 12 | K |
| **Visszhang** | a következő képességed 1,5 s múlva 50%-kal megismétlődik | a könyv felragyog | sebzés | 18 | K |
| Rúnapajzs | 3 s-ig elnyeli az első lövedék vagy varázslat sebzését | rúnakör | védekezés | 15 | – |
| Pecsét | r 1,5 kör 4 s-ig: az ellenséges lövedékek benne 50%-kal lassulnak | talajkör | csapatvédelem | 16 | 1 |
| Tiltó szó | 3 tile-os kúp: megszakít; a lények 1,5 s-ig nem kezdhetnek különleges támadást (PvP: 0,75 s) | 0,3 s; lila | kontroll | 20 | 1 |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Lapvihar | **Tűz – Hamvadó lapok:** a lapok becsapódáskor felrobbannak · **Levegő – Szélzúgás:** a lapok kifelé szállnak, hátralöknek, Széljelet adnak · **Árnyék – Fekete lapok:** minden lap Jelöl |
| Visszhang | **Villám – Mennyhang:** azonnali ismétlés, Töltött · **Víz – Tükörhang:** az ismétlés a legközelebbi *másik* célra megy · **Levegő – Kettős hang:** az ismétlés az ellenkező irányba is |

### 4.4 Csáklya (övön, harci) – függőleges és vízszintes mozgás

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Kapaszkodás** | 6 tile-ra kilő; ha terepet vagy nagy lényt ér, odahúz téged (folyamatos mozgás, ≥ 0,15 s) | a kötél látszik | mozgás | 10 | K |
| Rántás | kis lényt maga felé ránt (csak PvE; PvP-ben helyette 1 s lassítás + Megingott, R5) | 0,3 s | kontroll | 12 | 1 |
| Lendítés | körbe lendíti a csáklyát r 2-n: sebzés, 1 tile hátralökés | 0,3 s | tömeg | 9 | 1 |
| **Kikötés** | a célt egy ponthoz köti 3 s-ig: nem távolodhat 3 tile-nál messzebb (PvP: lassul, ha távolodik) | a kötél látszik | kontroll | 16 | K |
| Elrugaszkodás | a célról 2 tile-t hátraugrik | nincs | mozgás | 8 | 1 |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Kapaszkodás | **Levegő – Szélkötél:** 2 töltés · **Villám – Villámkötél:** érkezéskor r 1 kisülés · **Árnyék – Árnykötél:** érkezéskor 1 s láthatatlanság (PvP: homály) |
| Kikötés | **Jég – Fagyott kötél:** a kötött cél Hűlő · **Villám – Vezető kötél:** a kötél 0,5 s-onként áramot vezet: Töltött · **Föld – Gyökérkötél:** a lejárat után 1 s gyökerezés |

### 4.5 Vadásztáska [J] (övön, harci) – csapdák és vadászeszközök [M]

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Kötélcsapda** | csapda a lábad elé (legfeljebb 2); aki rálép, 1,5 s gyökerezés (PvP 1 s) | PvP-ben halványan látszik | kontroll | 12 | K |
| Háló | 4 tile-os lövedék, 2 s 40% lassítás | 0,2 s | kontroll | 10 | 1 |
| Jelzőpor | kúpban a lények 6 s-ig láthatók, a csapdák sebzése rajtuk +30% | porfelhő | előkészítés | 14 | 1 |
| **Csali** | lerakott csali 4 s-ig: a nem boss lények felé fordulnak (PvP: a te alakodat mutatja) | a csali látszik | védekezés, aggro | 16 | K |
| Bozótjárás | 4 s +30% sebesség, átjutsz a lassító talajon | levélörvény | mozgás | 16 | – |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Kötélcsapda | **Föld – Kőcsapda:** gyökerezés + Megingott · **Jég – Fagycsapda:** 1 s Fagyott · **Villám – Szikracsapda:** Töltött, és a kisülés a másik csapdára is átugrik |
| Csali | **Tűz – Tűzcsali:** a végén felrobban · **Víz – Forráscsali:** körülötte pocsolya (Nedves) · **Árnyék – Árnycsali:** aki megüti, Jelölt |

### 4.6 Talizmán (viselt, támogató) – önfenntartás, tisztítás

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Életjel** | 6 s alatt 25% max HP, mozgás közben is | zöld fény rajtad | gyógyítás | 15 | K (gyógyítási szabály, 2.6) |
| Tisztítás | 1 negatív állapot le rólad, 1 s immunitás rá | villanás | védekezés | 12 | 1 |
| **Utolsó lehelet** | 4 s-ig: ha 10% HP alá esnél, helyette 20% HP-ra gyógyulsz (egyszer) | aura | túlélés | 45 | K |
| Védőjel | 4 s −25% kapott sebzés | rúna a talizmánon | védekezés | 16 | – |
| Lüktetés | r 1,5 hullám, 2-es töltet; ha legalább egy ellenfelet ér, 5% HP-t gyógyít | 0,2 s | önfenntartás | 10 | 2 |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Életjel | **Árnyék – Életszívó jel** (a vázlat példája): közvetlenül nem gyógyít; 6 s-ig a sebzésed 30%-a gyógyít · **Víz – Forrásjel:** a fele a közeli társra is átfolyik · **Föld – Kőjel:** a gyógyítás fele Kőhéj |
| Utolsó lehelet | **Jég – Jégsír** (a vázlat példája): helyette 2 s mozdulatlan jégsír: −80% kapott sebzés, közben gyógyulsz (PvP 1,5 s; a vázlat „sebezhetetlen” jégsírja sértené a 0,5 s-os plafont) · **Árnyék – Árnyékkötés** (a vázlat példája): 3 s-ig nem halhatsz meg, utána a felgyűlt sebzés 50%-a lassan lefolyik · **Fény – Feltámadó láng:** 30% HP és r 1,5 vakító villanás |

### 4.7 Lámpás (kézi, támogató) – csapatgyógyítás

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Mécsesláng** | 0,8 s állás után r 1,5 körben gyógyítás (te és a társak) | 0,8 s, közben mozdulatlan és sebezhető | csapatgyógyítás | 12 | K (mind a 8 elem, 2.6) |
| Vezérláng | 2 s-os csatornázott sugár a kurzorhoz legközelebbi társra (célpont-rögzítés nincs) | fénysugár | gyógyítás | 10 | 1 |
| Lámpáskör | 2×2 tile-os fénysziget 6 s-ig, benne lassú gyógyulás | látható kör | területi gyógyítás | 20 | 1 |
| Oltalom | 4 s-os pajzs a kurzorhoz legközelebbi társra 3 tile-on belül, ha nincs ilyen, rád | aranyburok | védekezés | 12 | – |
| Lámpásvillanás | 2,5 tile-os kúp: 2-es töltet és 1 s vakítás (a lények elvesztik a célpontot) | 0,2 s felvillanás | kontroll | 14 | 2 |

A Lámpás kulcsváltozatai a 2.6 táblázatban vannak (mind a 8 elem). A **Lámpásvillanás** adja a csapatgyógyító saját reakcióalapját:
például a Víz-Lámpás villanása Nedvessé teszi az ellenfelet, és egy társ Villáma Áramütést vált ki.

### 4.8 Totem (viselt, támogató) – lerakható tárgyak

A totemnek HP-ja van (támadható, a lények célba vehetik). Típusonként egyszerre 1 állhat.

| Képesség | Mit csinál | Telegraph | Szerep | cd | Elem |
|---|---|---|---|---|---|
| **Gyógytotem** | 8 s, r 2 körben 2% max HP / s gyógyítás | a totem és a köre látszik | gyógyítás | 20 | K (gyógyítási szabály) |
| **Őrtotem** | 6 s-ig 0,8 s-onként elemlövedéket lő a legközelebbi ellenfélre | látható célzócsík | sebzés | 16 | K |
| Kötőtotem | r 2: az ellenfelek 30% lassítás; aki kilép, 1-es töltetet kap | talajkör | kontroll | 16 | 1 |
| Erősítő totem | r 2: a társak +15% sebzés 6 s | aura | támogatás | 18 | – |
| Totemugrás | dash a totemedhez (legfeljebb 6 tile, ≥ 0,15 s); érkezéskor a totem azonnal pulzál | nincs | mozgás | 12 | – |

| Kulcsképesség | Elemváltozatok |
|---|---|
| Gyógytotem | **Víz – Forrástotem:** a gyógyítás a sérült társak között pattog · **Föld – Kőtotem:** gyógyítás helyett −20% kapott sebzés aura · **Fény – Mécsestotem:** a fény lassítja a spóralényeket |
| Őrtotem | **Villám – Villámrúd:** a Töltött célok között lánc · **Tűz – Parázstotem:** Égő lövedékek · **Jég – Dérőr:** Hűlés |

## 5. Reakciók [M]

### 5.1 Szabályok (az ABILITIES_TECH 2.3 motorjához igazítva)

- **Két elemjel találkozása:** a célon már van egy jel, és egy *másik* elem 1-es vagy erősebb töltetű elsődleges találata érkezik. A
  pár sorrendje mindegy. Ha a pár a 12 reakció egyike, a reakció lefut, és mindkét jel elfogy. A többi párnál az új jel felülírja a
  régit. Ezt a UI egy rövid „felülírva” villanással jelzi, így a játékos látja, hogy a pár nem reagál.
- **Mélység 1:** a reakció hatása nem tesz elemjelet, ezért reakcióból nem lehet új reakció. A reakció ugrása és fröccsenése sebez,
  de nem jelöl.
- **Csapatban is működik [V]:** a jel és a kiváltás két különböző játékostól is származhat. A reakció forrása a kiváltó. A
  Lendületből (6.1) a kiváltó 60%-ot, a jel gazdája 40%-ot kap.
- **Egyedül is működik:** a fegyver és a kiegészítő két eleme önmagában is kiválthat reakciót. Ez a build kifejezőereje.
- **Belső cooldown:** célpontonként másodpercenként legfeljebb 1 reakció.
- **Kemény CC:** a reakcióból eredő kemény CC a közös DR alá esik (`COMBAT_PVP.md` 4.2). Bosson a törésmérőt tölti.
- **PvP:** a reakció sebzése ×0,6, és egy reakció legfeljebb 8% max HP (R2: a reakciónak nincs saját telegraphja). A kemény CC-t
  adó reakció PvP-ben puha hatássá alakul.
- **Az I. fokozatban is működnek**, mert harci tudást tanítanak. A családi ellenállás ott 0 (WORLD_LORE 3.9/1).
- **A 28 elempárból 12 reagál.** Így a lista megtanulható, és a közösség teljesen feltérképezheti.

### 5.2 A 12 reakció

| # | Reakció | Elempár | Mi történik (PvE) | PvP | Felfedezési nyom (példa) |
|---|---|---|---|---|---|
| 1 | **Áramütés** | Víz + Villám | a kisülés legfeljebb 3, 3 tile-on belüli Nedves célra átugrik (a jelük elfogy): sebzés + 0,5 s kábítás | kábítás helyett a fehér cast megszakad; legfeljebb 1 ugrás | Révpart: a vihar után bénult zátonyrákok; halászmondás: „vizes kötélbe ne üss villámot” |
| 2 | **Átfagyás** | Víz + Jég | 1,5 s Fagyott (kemény CC, DR) | 1,5 s 50% lassítás | Dérbérc: a vízesés jéggé dermed, ha jég éri |
| 3 | **Gőz** | Tűz + Jég | r 2 gőzfelhő 3 s: forrázás-sebzés; a benne lévő lények elvesztik a célpontot, a lövedékek nem látnak át rajta | a felhőben 3 tile-os látókör | Hamuhegység gejzírjei |
| 4 | **Tűzvihar** | Tűz + Levegő | 2 s lángörvény a cél helyén, r 1,5: égéssebzés minden benne lévőnek (hatás, nem jel) | az örvény sebzése ×0,6 | Kalászföld: a szélben leégett tarló |
| 5 | **Sár** | Víz + Föld | 3×3 tile-os sárfolt 5 s: −40% mozgás, a gyökerezés benne +50% hosszú | −30%; a kitérés hossza nem csökken (E3) | Sóhajláp |
| 6 | **Kioltás** | Fény + Árnyék | nagy egyszeri sebzés; a cél egy pozitív hatása (erősítés, pajzs, gyógyító aura) eltűnik; a lény 1,5 s-ig nem kezdhet különleges támadást | a pozitív hatás eltűnik, némítás nincs | napfogyatkozás-relief Mécsvárban; lámpásőrző-tilalom |
| 7 | **Sötét kisülés** | Árnyék + Villám | sebzés; a 4 tile-on belüli legközelebbi ellenfél is sebződik (nem jelöl); a kiváltó mozgásképességének cd-je −50% | a cd-csökkentés −25% | Révpart: a Ködkéz legendája a „fekete villámú” orgyilkosról |
| 8 | **Jégtörés** | Jég + Föld, vagy Jég + Villám | a jég szétpattan: +60% sebzés a célon, a mögötte lévőkre kúpban szilánkok (50%) | szilánk nélkül | Dérbérc: a dérőrök tilalma: „jégbe zárt testre ne üss” |
| 9 | **Fénytörés** | Víz + Fény | a fény megtörik: 3 tile-os kúpban 1 s vakítás, a 3 legközelebbi társ (vagy te) pajzsot kap (5% max HP) | vakítás 0,5 s | szivárvány a vízeséseknél; Lámpásvölgy kútja |
| 10 | **Ledöntés** | Föld + Levegő | a cél elesik: 1 s kábítás; bosson törésmérő +40 | 1 tile hátralökés, kábítás nélkül | szakadékszéli hamufarkasok |
| 11 | **Lidércláng** | Árnyék + Tűz | kék láng 6 s-ig (erősebb égés, hatás); ha a cél meghal, a láng a legközelebbi ellenfélre ugrik (jel nélkül) | átugrás nincs | a láp kék fényei, lidércmolyok |
| 12 | **Túlterhelés** | Tűz + Villám | kis robbanás (r 1), 1 tile hátralökés kifelé | ×0,6 | villámsújtotta, kiégett fák a hágókon |

**Lefedettség:** a Tűz és a Villám négy, a Víz négy, a Jég, a Föld és az Árnyék három, a Levegő és a Fény két reakcióban szerepel. A Víz
katalizátor-szerepe így megmarad. A **Jégtörés** két párral is kiváltható. Ezzel az LP M3-javaslatának három reakciója (Tűz + Jég,
Jég + Villám, Tűz + Villám) a 12 között van (8.6). **Hármas reakciók** [J] a kiadás után jöhetnek, évadtartalomként (a
mélység-1 szabály miatt külön motorbővítés kell hozzájuk, LP).

### 5.3 Hogyan fedezi fel a játékos

1. **Nincs leírás előre.** A tooltip nem sorolja fel a reakciókat. Amikor egy reakció először megtörténik, a neve felirat, és a
   Vándornaplóba egy vázlatos oldal kerül (képpel, számok nélkül). Utána az érintett jelek tooltipje a már ismert reakciót mutatja.
2. **Három nyom minden reakcióhoz** (WORLD_LORE 9.1): környezet (pocsolya és vihar, gejzír), NPC-mondás vagy napló, és egy **lény, amely
   a reakciót a játékos ellen használja** (egy lápi lény Nedvesít, egy viharelit utána villámot vet; a lényreakció legfeljebb 8% max
   HP, ABILITIES_TECH 3.3). A játékos először elszenvedi, aztán ellesi.
3. **Környezeti jel:** a pocsolya Nedvessé tesz, az égő bozót Égővé, a hideg kripta Hűlővé. A reakciók így véletlenül is kiderülhetnek,
   már Mohaszélen.
4. **Szerverkrónika (pillér 8):** a szerveren elsőként kiváltott reakció a krónikába kerül. A teljes lista így néhány nap alatt
   közkinccsé válik. Ez rendben van: a mélység a kombinációk *használatában* van, nem a titokban.

## 6. Végső képességek

### 6.1 Töltődés: a Lendület [J]

| Szabály | Javaslat |
|---|---|
| Mérő | **Lendület**; tele állapotban a végső elsüthető, utána 0-ra áll. A pontos képletet az ABILITIES_TECH 4.1 adja |
| Forrás | a cél HP-jából ténylegesen levett sebzés és a nem túlgyógyított gyógyítás + elnyelt pajzs, a sáv referencia-DPS-éhez normálva; kiváltott reakció (60/40-es megosztással); tökéletes kitérés (kis bónusz). **Kapott sebzésből nincs töltés** |
| Tempó | a normál töltési idő kb. 50 s, ráta-plafonnal (a leggyorsabb kb. 25 s). Egy 60–120 s-os bossharcban 1–2 végső, buildtől függetlenül (D-020) [V] |
| Harc után | 10 s harcon kívül után gyorsan fogy; zóna- és instance-váltáskor 0. A szemétcsoportok között nem lehet „bankolni” |
| Választás | a sávba 1 végső kerül, a viselt két elem (fegyverkő, kiegészítő-kő) bármelyikéből |
| PvP | körönként 0-ról indul; minden végső windupja ≥ 0,45 s (D-038); legfeljebb 0,5 s sebezhetetlenség; egyetlen végső sem öl meg teli HP-ról; a „kész” állapot látszik az ellenfél keretén |
| Erőforrás-kérdés | a Lendület nem költség, hanem töltődő mérő. A Q-015 / TV-001 tesztjét viszont érinti (10. pont, 9.) |

### 6.2 Végsők elemenként (2 nyílt + 1 rejtett)

| Elem | Nyílt végső 1 | Nyílt végső 2 | Rejtett végső (feloldó lánc, 7.) |
|---|---|---|---|
| **Tűz** | **Meteor** [V]: 1,2 s talajjel (r 2,5), nagy sebzés, 4 s-ig égő kráter | **Lángkoszorú:** 8 s-ig minden képességed 2-es töltetű, a lépteid égő nyomot hagynak | **Parázsszív** (Parázstáncos-lánc): 6 s-ig a kitéréseid robbannak |
| **Villám** | **Villámléptek** [M]: 0,5 s windup, utána 3 irányzott, egyenként újracélozható dash-csapás (mindegyik ≥ 0,15 s, i-frame csak a dash alatt), mindegyik kisülés | **Viharszem:** r 3 vihar 6 s a helyeden, 0,5 s-onként villám a Villámjeles célokra, benne a társak gyorsabbak | **Égszakadás** (a hágói vihar-lánc) |
| **Jég** | **Jégkorszak** [V]: r 4 gyűrű 0,8 s jelzés után: 1,5 s Fagyott (DR; bosson törésmérő +60; PvP: 50% lassítás) | **Jégkatedrális:** 6 s-ig jégfalakból kör alakú erőd (r 3): lövedék nem jut át, bent −20% kapott sebzés | **Dérkép** (Dérvirrasztó-lánc): 3 s-ra megáll minden lövedék egy r 3 körben, a lények windupja +0,5 s |
| **Víz** | **Áradás** [V]: 6 tile széles hullám előre: Nedves, a hullám végéig sodor (PvP: 50% lassítás 2 s), a társakat tisztítja | **Esőhozó:** 8 s eső r 4-en: aki belép, Nedves; a társakról 2 s-onként lemosódik 1 negatív állapot | **Mélyár** (Révpart, ködparti lánc) |
| **Föld** | **Földindulás:** 1 s jelzés, 5 tile-os kúp: Megingott + 1 s gyökerezés, 6 s-ig fedezéknek jó sziklák emelkednek | **Kőbástya:** 6 s-ig kőforma: −50% kapott sebzés, nem lökhető, a lények rád figyelnek, a mögötted állók −20% | **Gyökérszív** (Spóraszavú-lánc) |
| **Levegő** | **Forgószél:** 4 s-ig előre haladó tornádó: a kis lényeket sodorja (PvP: 1 tile-os lökések), Széljelet ad | **Égi út:** 6 s-ig a kitérés cooldownja a felére csökken (az i-frame-arány a 40%-os plafon alatt marad), a lövedékek elkanyarodnak tőled | **Szélvadász** (Szürkevadászok-lánc, Liss) |
| **Fény** | **Hajnal** [V]: 1 s állás, r 4: a társak 40% max HP gyógyulás, minden negatív állapot leég, az ellenfelek Feltártak (a gyógyítási kivétel, Q3) | **Fényoszlop:** lerakott oszlop 5 s-ig (r 2): benne az ellenfelek vakítva (1 s, utána 3 s immunitás), a társak pajzsot kapnak | **Mécsesőrség** (Lámpásőrző-lánc): 10 s-ig aki a lámpás körében meghalna, 1 HP-n marad (egyszer) |
| **Árnyék** | **Ezer árny** [M]: 0,5 s windup (árnytócsa, telegraph), utána 3 irányzott dash-csapás (egyenként újracélozható, i-frame csak a dash alatt, összesen ≈ 0,45 s); a Jelölt célt hátulról érő csapás kritikus (PvP: +25%) | **Napfogyatkozás** [V]: r 4 sötétség 6 s: a lények elvesztik a 3 tile-nál messzebb lévő célt (PvP: 3 tile-os látókör) | **Emlékidézés** (Elnyelt Mélység, Fonatemlék): 6 s-ig egy elnyelt kor harcosainak árnyai melletted harcolnak |

A vázlat **Ezer árnya** (ugrálás 5–6 cél között, hosszú sebezhetetlenség) és **Villámléptei** célpont-rögzítést és teleport-sort
jelentenének (D-013, R3), és minden bossmechanikát kikerülnének. Az [M] változat az LP javaslata (ABILITIES_TECH 3.2): ugyanaz az
érzés, de a célzás tudás, nem rögzítés.

## 7. A rejtett specializáció pillér stílusok nélkül

**A helyzet:** a pillér 3 és a D-024 felfedezhető, fel- és letehető **stílusokat** ír, a D-028 szerint ezeket az Örökmécsesnél kell
cserélni. A CD most azt mondja: „szerintem ne legyenek rejtett, megnevezett stílusok, vagyis még ezt nagyon át akarom gondolni, a
képességek nagyon fontosak lennének”. **Ez nyitott kérdés, itt csak javaslat van.** Három változat:

| | **V1: Rejtett képességek** (javasolt) | V2: Névtelen összhang | V3: A stílusok maradnak, ritkábban |
|---|---|---|---|
| Lényeg | A rejtett réteg *képességekből* áll: **12 reakció** + **fegyverenként és kiegészítőnként 1 rejtett képesség** (16) + **elemenként 1 rejtett végső** (8). Mindegyiket egy felfedezési lánc nyitja. | Bizonyos *fegyver + elem + kiegészítő + elem* kombinációkhoz rejtett passzív „összhang” tartozik. A felfedezés után automatikusan bekapcsol, ha a kombinációt viseled. A játék nem nevezi meg, a játékosok adnak neki nevet. | A D-024 és a D-028 változatlan. Indulásra 3–5 megnevezett stílus (Lámpásőrző, Parázstáncos, Spóraszavú…), szertartással, árral. |
| Stílushely | nincs (a sáv 2 + 2 + 1) | nincs | van (a sávon felül) |
| Ár | nem kell: a rejtett képesség egy sávhelyet foglal el, ez a választás ára | kicsi, vagy nincs; a hatás oldalirányú | kell (a PROGRESSION 4. szerint) |
| „A képességek fontosak” (CD) | **teljesen** | részben | kevéssé |
| Közösségi felfedezés | erős: láncok, reakciók, krónika | erős, de nehéz kommunikálni | erős |
| Balansz-kockázat | alacsony: minden rejtett képesség egy a sok közül | közepes: „csak az összhangos kombó éri meg” meta | közepes |
| Költség | közepes (16 + 8 képesség, láncok) | alacsony–közepes | közepes |
| Érintett döntések | D-024 (stílus → rejtett képesség), D-026 (nincs stílushely), D-028 (tárgytalan), D-030 („a micélium csak stílus”) | ugyanazok | nincs |

**Javaslat: V1 az indulásra, a V2 később kiegészítő rétegként**, ha a playtest szerint a pillér még kevés. A V1 megtartja a
pillér lényegét (a közösség térképezi fel, rejtett, nem zár be), és oda teszi a titkot, ahová a CD szerint tartozik: a képességekbe.

**A meglévő stílusláncok újrahasznosítása (V1):** a lore és a helyszíni nyomok megmaradnak, csak a jutalom változik.

| Eredeti stílus | Lánc (változatlan nyomok) | Jutalom a V1-ben |
|---|---|---|
| Lámpásőrző (`hidden_lampwarden`, WORLD 7.) | Spórakripta-reliefek, Edra, a láng vitele sérülés nélkül | rejtett Lámpás-képesség: **Lámpásőrző-láng** (a spóralények lassulnak a lámpás körében; a kihunyt lámpásjelek újragyújthatók, rejtett utak) + a Fény rejtett végsője (Mécsesőrség) |
| Parázstáncos | égett fa, napló, „tánc” próbája | rejtett Tőr-képesség: **Parázstánc** (a kitérés égő nyomot hagy) + a Tűz rejtett végsője (Parázsszív) |
| Spóraszavú (D-030: „csak stílus”) | öreg fák, spóraszív | rejtett Talizmán-képesség: **Spóraszó** (10 s-ig a közönséges spóralények nem támadnak elsőként) + a micélium-emlékek párbeszédei a Vándornaplóban (felfedezési jutalom, nem erő) + a Föld rejtett végsője (Gyökérszív) |
| *Dérvirrasztó*, *Emlékőrző* (ötletek) | Dérbérc, Csendkolostor | a Jég rejtett végsője (Dérkép); rejtett Varázskönyv-képesség |
| *Szélvadász* (ötlet) | Partőrtorony, Szürkevadászok | rejtett Íj-képesség + a Levegő rejtett végsője |
| *Hamvasztó-penge*, *Ködjáró* (ötletek) | Hamuhegység, Ködkéz | rejtett Kard-, illetve Dobótőr-képesség |

## 8. Fejlődés

### 8.1 Mesteri pályák [M]

A D-025 hét iskolánkénti fája ebben a modellben nem értelmezhető, mert nincsenek iskolák. Mindegyik pálya 1–10 szintű, használatból nő
(valódi ellenfélen, nem edzőbábun; PROGRESSION 3.1), és **szélességet ad, nem nyers sebzést** (D-025).

| | **P-16: fegyver + kiegészítő** (javasolt, az LP-vel egyezően) | P-24: + elem-hangolódás (az első változatom) |
|---|---|---|
| Pályák | 8 fegyver + 8 kiegészítő | + 8 elem |
| Az elem | a kő **mindent azonnal ad**: szabály, jel, gyógyítási jelleg, mindkét nyílt végső | az elemváltozatok, a 2. végső és a jelírás szinthez kötve |
| Kőcsere | ingyenes, és nem veszít semmit | a gyakorlatban büntetné (új elem = újra grind), ez ütközik a D-024 könnyű váltásával |
| Balanszdimenzió | nincs új | +1 (az LP kifogása) |

**Javaslat: P-16.** Az LP érve meggyőzött: az elemkő harcon kívül szabadon cserélhető, ezért az elemhez nem szabad szintet kötni. Az
elemhez kapcsolódó szélesség a **tárgy** pályáján nyílik (a K-változatok a tárgy 4. szintjétől, bármely elemmel), a felfedezés pedig
a láncokban (7.). A fegyver használata a fegyverpályát, a kiegészítőé a kiegészítőpályát növeli; a reakció mindkét érintett pályát, a
végső a kettőt fele-fele arányban (ABILITIES_TECH 7.1).

### 8.2 Szintek (a PROGRESSION 3.1 mintájára)

| Szint | Fegyver | Kiegészítő |
|---|---|---|
| 1 | alaptámadás + 2 képesség | 2 képesség |
| 2 | +1 képesség | +1 képesség |
| 3 | +1 képesség; a viselt elemkő erőinek **jelírása** olvasható (2.1, WORLD_LORE 3.5) | +1 képesség; ugyanígy |
| 4 | a K-képességek elemváltozatai | ugyanígy |
| 5 | +2 képesség (mind a 6) | +1 képesség (mind az 5) |
| 6, 8 | ágválasztás egy képességen (két változat, bármikor átkapcsolható) | ugyanígy |
| 7 | kis passzív (csak aktív használatkor) | kis passzív (ITEMS_ECONOMY 2.1) |
| 9 | a rejtett képesség kapuja (a lánc is kell, 7.) | ugyanígy |
| 10 | cím, kozmetikai effekt | cím |

- **Jelírás:** a WORLD_LORE 3.5 „iskola ≥ 3” feltétele helyett: a tárgy pályája ≥ 3, és a tárgyban olyan elemkő van, amely az írás
  erejét érinti. A Fény-kő például a lámpásjelet és a dérrúnát is olvassa. A vegyes elem így két írást nyit.
- **Rejtett végső:** a lánc teljesítése után minden olyan karakter választhatja, aki az elemet viseli. Szintkapu nincs.
- Javasolt tempó: egy új fegyver 1–5. szintje (minden képesség) ≈ 1–2 óra aktív harc. Így a váltás olcsó marad (PROGRESSION C3).

### 8.3 Vándorrang 0–70 (D-037) [M]

A D-037 szövege: „a mesteri szintek összege, 7 iskola × 10 szint”. 16 pályával az összeg 0–160 lenne, ezért a képletet pontosítani kell.

| | **R1: a 7 legjobb pálya összege** (javasolt, az LP V-A változata) | R2: 4 fegyver + 3 kiegészítő | R3: minden pálya összege |
|---|---|---|---|
| Plafon | **70** (D-037 marad) | **70** | 160 (a D-037 módosítása) |
| Mit jutalmaz | szélességet 7 pályáig, kényszer nélkül | kiegyensúlyozott fegyver/kiegészítő profilt | mindent: rang-hajsza |
| Kockázat | – | merevebb, nehezebb elmagyarázni | ütközik a D-037-tel |

**Javaslat: R1.** A D-037 „7 × 10” szerkezete megmarad, csak a „7” a legjobb 7 pályát jelenti, nem 7 rögzített iskolát. A rang
származtatott érték, nem tároljuk.

### 8.4 Felzárkózás

- Ha egy pálya szintje alacsonyabb az **azonos típusú** pályáid legmagasabbikánál, 2× gyorsabban nő (PROGRESSION 3.1).
- **Szívterület:** a tárgy mesteri XP-je +25%, ha az elemköve a régió erejéhez tartozik (WORLD_LORE 3.7; a 2×-essel nem halmozódik).
  Javasolt otthonok: Tűz – Hamuhegység; Jég – Dérbérc; Föld – Sóhajláp; Árnyék – Elnyelt Mélység (és Sóhajláp); Víz – Révpart; Fény
  és Levegő – Kalászföld (Mécsvár, illetve a szélmalmos mezők); Villám – a Hamuhegység és Dérbérc közötti hágók [J helyszín, később].
- Mohaszél „küszöb”: minden elem kipróbálható. A kezdő elemkő szabadon választható a 8 közül (8.5).

### 8.5 Az elemkő és a mesterségek (D-040, ITEMS_ECONOMY) [M]

| Lépés | Ki | Mit |
|---|---|---|
| Nyersanyag | **Bányász** | nyers elemkristály, régiónként más elem (a szívterületek szerint), sávonként (I–V) |
| Kő | **Ékszerész – Kőcsiszoló ág** (ITEMS_ECONOMY 4.3.3) | **elemkő** [J], sáv és minőség szerint (Durva–Remek) |
| Foglalat | a tárgy készítője: **Kovács** (kard, tőr, buzogány, nagykard, lándzsa, pajzs, dobótőr, csáklya), **Fafaragó** (íj, bot, pálca, totem), **Szabó** (vadásztáska, varázskönyv-kötés), **Ékszerész** (talizmán, lámpás) | minden fegyveren és kiegészítőn 1 elemfoglalat |
| Csere | **a játékos maga**, harcon kívül, bárhol | a kő nem vész el, nem kopik, bármikor visszavehető [V] |
| Kipróbálás | **Alkimista** | **elemolaj** [J]: 30 percig kő nélkül is ad egy elemet (fogyóeszköz). Kísérletezéshez olcsó, kőnek drága |
| NPC-tartalék (D-023) | NPC-árus | Rendes minőségű elemkő minden sávban, fix áron |

- **Mit ad a kő:** az elemszabályt és az állapotok erejét (égés-tick, pajzs nagysága) a **kő sávja** szerint. Erőt (sebzésszorzót)
  nem ad: a nyers erő a fegyveré marad (ITEMS_ECONOMY 2.2). A sávváltásnál a követ is cserélni kell, ezért folyamatos a kereslet.
- **Kő nélkül: halandó forma [J].** A képességek elemtöltet nélkül működnek, cserébe +10% közvetlen sebzés. A WORLD_LORE halandó
  mesterség-hagyománya így megmarad, és senkit nem kényszerít elemválasztásra (A3). A számot a QA méri.
- **Gazdasági haszon:** az ITEMS_ECONOMY 4.7.2 kockázatos sorai (Ékszerész, Fafaragó) állandó keresletet kapnak: kő, foglalatos
  bot, pálca, totem. A mesterfok-korlát (D-040) nem változik. **Aréna (D-038):** a kő sávja is a kiegyenlített szintre áll.
- **Unique (pillér 7):** egy ereklyének lehet **kötött eleme** [J] (a foglalata nem cserélhető, a hatása egyedi). Ez a „más, nem több”
  elvnek megfelel (ITEMS_ECONOMY 2.4).

### 8.6 Indulási kör és M3

| | Indulás (javaslat) | Bővítés |
|---|---|---|
| Elem | **mind a 8** (a CD kérése; szabály + jel, viszonylag olcsó) | hármas reakciók |
| Fegyver | **6:** Kard, Nagykard, Tőr, Buzogány, Íj, Bot | Lándzsa, Pálca; új jelöltek: Kézi számszeríj, Harci kesztyű |
| Kiegészítő | **6:** Pajzs, Dobótőrök, Varázskönyv, Talizmán, Lámpás, Totem | Csáklya, Vadásztáska |
| Indoklás | a 6 + 6 lefedi a szerepeket: párbajozó, tömeg, orvgyilkos, harcoló támogató, távolsági, mágus; tank, gyógyító, önfenntartás. A kétkezes fegyverek így is 3 kiegészítőt vihetnek (Dobótőrök, Talizmán, Totem). | a bővítés így új *játékstílust* hoz, nem csak „még egy fegyvert” |

**M3-prototípus: egyetértek az LP javaslatával** (ABILITIES_TECH 8.1): Kard, Íj · Pajzs, Talizmán · Tűz, Jég, Villám · 3 reakció
(Gőz, Jégtörés, Túlterhelés; mindhárom a 12 között van, 5.2) · 2 végső (Meteor, Villámléptek). Az első változatom 5 elemet és
Lámpást kért. Az LP köre kisebb, és a három legkockázatosabb szabálytípust (DoT, CC és DR, ugrás) méri, ezért jobb első lépés.
**M3b-javaslat:** Víz és Fény, Lámpás, a Lámpásőrző-lánc rejtett Lámpás-képességgel (V1, a meglévő M1-helyszíneken), valamint az
Árnyék és az orvgyilkos-példa (9.1).

## 9. Mintabuildek

### 9.1 Orvgyilkos (a CD példája) [V]

**Árnyék-Tőr** (Árnylépés → Árnyékjárás, Hátbaszúrás → Árnyékdöfés) · **Villám-Dobótőrök** (Dobótőr → Szikratőr, Tőrlegyező →
Villámlegyező) · végső: **Ezer árny** · reakció: **Sötét kisülés**. Helyzet: Sóhajláp, egyedül; 3 spórás és egy gyökeres (támogató
lény, gyógyítja a spórásokat).

1. Árnyékjárás a spórás A-n és a gyökeresen át: mindkettő Jelölt, a játékos a gyökeres háta mögött áll meg.
2. Szikratőr a Jelölt spórás A-ra: **Sötét kisülés**. A kisülés a gyökerest is megsebzi (jel nélkül), az Árnylépés cd-je a felére csökken.
3. Árnyékdöfés a gyökeresre: a Jelölt célt hátulról kritikus találat éri, és a gyökeres meghal, mielőtt gyógyítana.
4. Két spórás windupba kezd (a támadási jegy miatt egyszerre legfeljebb kettő, D-039): kitérés, majd újra Árnyékjárás a kettőn át.
5. A Lendület megtelt: **Ezer árny**, három irányzott csapás a Jelölt spórásokra.
6. **Gyengeség:** nincs gyógyítás, csak főzet. Hosszabb harchoz a Dobótőröket Árnyék-Talizmánra cseréli (Életszívó jel).

### 9.2 Tank

**Föld-Buzogány** (Fejbe kólintás → Rengető kólintás, Csatakiáltás → Kőszó) · **Fény-Pajzs** (Pajzsfal, Oltalomfal → Fénybástya) ·
végső: **Kőbástya**. Helyzet: Hősi dungeon, A Pecsétőr (CONTENT 3.5) és add-hullámok, 4 fős csapat.

1. Csatakiáltás (Kőszó): a lények rá figyelnek, a társak −10% kapott sebzést kapnak.
2. Pajzsfal a Pecsétőr frontális csapása ellen. A blokkolt támadó Feltárt, a társak következő találata +15%.
3. Add-hullám: Rengető kólintás a csoportra. A Megingott add-ok lassabban kezdenek windupot, ez időt ad a gyógyítónak.
4. Egy Levegő-pálcás társ eltalálja a Megingott addot: **Ledöntés**.
5. A boss sortüze: Fénybástya; a mögötte állók pajzsot kapnak.
6. 3. fázis, sűrű terület-megtagadás: **Kőbástya**, a csapat mögé áll.

### 9.3 Csapatgyógyító

**Fény-Pálca** (Megszakító jel, Suhanás) · **Víz-Lámpás** (Mécsesláng → Gyógyhullám, Lámpásvillanás) · végső: **Hajnal**. Helyzet:
raid, sebzésmegosztó mechanika és két add-csoport.

1. Gyógyhullám a sebzésmegosztás után: a hullám végigmegy a csapaton, és mindenkiről lemos egy negatív állapotot.
2. Lámpásvillanás (Víz, 2-es töltet) mindkét add-csoportra: Nedvesek, 1 s vakítás.
3. A Szikrasor (Fény) az első csoportot találja: **Fénytörés**. A 3 legközelebbi társ pajzsot kap, az add-ok vakok.
4. Egy add fehér körvonalas gyógyító castba kezd: Megszakító jel.
5. Egy villámos társ a második (még Nedves) csoportra lő: **Áramütés**. A jel a gyógyítóé, a kiváltás a társé, mindketten kapnak Lendületet.
6. A boss nagy, mindenkit sebző képessége után: **Hajnal**.

### 9.4 Tűzmágus

**Tűz-Bot** (Elemgömb → Tűzgolyó, Elemfal) · **Levegő-Varázskönyv** (Lapvihar → Szélzúgás, Visszhang → Kettős hang) · végső:
**Meteor**. Helyzet: a Spórakripta 2 tile széles folyosója, 12 rajzó spórás.

1. Elemfal keresztben a folyosón: a rajzók megtorpannak, aki hozzáér, Égő.
2. Tűzgolyó a tömeg közepére, Kettős hanggal: a második robbanás a hátsó sorban.
3. Szélzúgás: a lapok kifelé repülnek, és eltalálják az Égő spórásokat: **Tűzvihar**, a lángörvények az egész csoportot égetik.
4. **Kockázat:** az égő spóralény spórafelhőt enged, amely a mágust is lassítja (WORLD_LORE 3.8). A Szélzúgás a felhőt is elfújja.
5. A maradékra: **Meteor**.
6. **Gyengeség:** közelharcban nincs menekülés; a Lapvihar csak részben véd.

### 9.5 Íjász

**Jég-Íj** (Nyílzápor → Jégeső, Átütő lövés) · **Föld-Vadásztáska** (Kötélcsapda → Kőcsapda, Háló) · végső: **Jégkorszak**. Helyzet:
Kalászföld, hamufarkas-falka (rohamozók) és egy „Társas” elitpár (COMBAT_PVP 3.2).

1. Két Kőcsapda a falka útjába.
2. Jégeső a rohamozók elé: Hűlő jel, csúszós talaj, a falka lelassul.
3. A Hűlő farkasok a Kőcsapdába futnak (Föld): **Jégtörés**, a szilánkok a mögöttük futókat is sebzik.
4. Átütő lövés a sorra: újra Hűlő jel a túlélőkön.
5. A Társas elitpárt egyszerre kell megölni: **Jégkorszak** mindkettőt megfogja, közben Háló és nyílvesszők.
6. **Gyengeség:** a Fagyottak (Dérbérc) a Jégnek 15%-kal ellenállnak; ott a Föld-Íj + Jég-Vadásztáska csere is működik.

### 9.6 Meglepő kombináció: „Viharpásztor” (informális név)

**Víz-Lándzsa** (Áttörő döfés → Árdöfés, Állásfoglalás) · **Villám-Totem** (Őrtotem → Villámrúd, Kötőtotem) · végső: **Áradás**.
A „támogató” Totem itt sebzőeszköz, a Lándzsa pedig terelő. Helyzet: világfőnök-esemény (nyílt), add-hullámok.

1. Villámrúd a csatatér közepére.
2. Árdöfés: az ár a lándzsa vonalának végére, a rúd felé sodorja a lényeket. Mind Nedves.
3. A Villámrúd lövése a Nedves csoportba: **Áramütés**, a kisülés legfeljebb 3 Nedves lényre átugrik.
4. Kötőtotem a rúd mellé: aki menekülne, lassul.
5. Az add-hullám csúcsán: **Áradás**. Minden lény Nedves, a hullám a rúdhoz sodorja őket, a rúd sorra kisüti őket.
6. **Csapatban:** a Viharpásztor Nedves jelét a társak Jég- (Átfagyás) és Föld- (Sár) képességei is kihasználják.

## 10. Ütközések a meglévő döntésekkel és dokumentumokkal

Itt csak jelölök, semmit nem írtam felül. A feloldás a CD döntése után a gazda agent feladata.

| # | Mi | Hol | Ütközés | Javasolt feloldás |
|---|---|---|---|---|
| 1 | Fő fegyver + kiegészítő + **szabad hely**; stílusok | D-024 | nincs szabad hely; a stílusok helyett V1 (7.) | D-024 szövegének pontosítása a CD döntése után |
| 2 | B változat: 2 szabad hely mágiaiskolából, 7 iskolai fa | D-025 | nincsenek iskolák; 16 mesteri pálya (8.1) | D-025 felváltása |
| 3 | 5 hely: 2 + 1 + 2, + stílus | D-026 | 2 + 2 + 1 végső; stílushely a V1-ben nincs | a CD javaslata, a D-026 módosítása (Q2) |
| 4 | Gyógyítás bármely képességből | D-027 | csak kiegészítőből (+ végső kivétel) | szűkítés (Q3) |
| 5 | Stílusváltás az Örökmécsesnél | D-028 | V1-ben tárgytalan | a CD döntése a 7. szerint |
| 6 | „A micélium csak stílus” (Spóraszavú); iskola–erő megfeleltetés | D-030, WORLD_LORE 3.2–3.3, 10.; `WORLD.md` 8. (Láng, Fonat, Dér sorai) | V1-ben a Spóraszavú lánc, nem stílus; az iskolák helyett elemek | a D-030 kozmológiája nem változik; a „csak stílus” értelmezése: „csak felfedezési lánc, frakció nélkül” |
| 7 | „7 iskola × 10” | D-037, CHARACTER 2. | 16 pálya | R1: a 7 legjobb pálya összege, 0–70 marad (8.3) |
| 8 | PvP-windup ≥ 0,45 s; aréna-statkiegyenlítés | D-038 | a végsők és a K-változatok is ez alá esnek; az elemkő sávja is kiegyenlítendő | a CI-validátor minden feloldott változatot ellenőriz (ABILITIES_TECH 3.1) |
| 9 | E-C: Fókusz „csak a varázslatokra” | D-042, Q-015, TV-001, CHARACTER 4. | nincs külön „varázslat”; a Lendület új, töltődő mérő | a TV-001 újraspecifikálása: E-A vs. E-C′ (Fókusz a kiegészítő-képességeken), ABILITIES_TECH 4.4 |
| 10 | 42 képesség, 7 iskola | PROGRESSION 3.2 | átdolgozás; a régi nevek egy része (Kardív, Pengeroham, Hárítás, Árnylépés, Hátbaszúrás, Nyílzápor, Pajzslökés, Mécsesfény, Oltalom) átkerült | a PROGRESSION 3.2 „felváltva” jelölést kap |
| 11 | Stílusok (Lámpásőrző, Parázstáncos, Spóraszavú) és a stílustérkép | PROGRESSION 4., WORLD_LORE 3.6, 9.3; `WORLD.md` 7. | V1-ben feloldó láncok | 7. táblázat |
| 12 | Jelírás-olvasás iskola szerint | WORLD_LORE 3.5 | a tárgy pályája ≥ 3 és a kő ereje szerint | 8.2 |
| 13 | Erőcímkék (`force_flame` stb.) iskolánként | WORLD_LORE 3.8 | elemenként, a vegyes elem két címkét kap | LP: séma |
| 14 | Ellenállás ±15%; az I. fokozatban 0 | WORLD_LORE 3.9 | a vázlat ~25%-ot írt; az LP lényenként ±25%-ot enged, encounterenként ≤ 10% átlaggal | lényenként ≤ 15%, encounterenként elemenként átlagosan ≤ 10%; a reakciók az I. fokozatban működnek, a családi ellenállás 0 (5.1) |
| 15 | Státuszlista (Méreg, Sebezhetőség); „erők kölcsönhatása (M4+, opcionális)” | COMBAT_PVP 4.1–4.2 | elemjelek; a reakció alaprendszer lesz | a Méreg a lényeké marad; 2.4 megfeleltetés |
| 16 | E2: a telegraph színe = veszély | COMBAT_PVP 1., ART_AUDIO 4.3 | a Villám, a Tűz, az Árnyék és a Fény kézenfekvő színe ütközik a telegraph-színekkel | A4: a kitöltés a veszély, az elem glifa és VFX (Art Director) |
| 17 | R3 (nincs teleport), R5 (nincs PvP-behúzás), D-013 (nincs célpont-rögzítés) | COMBAT_PVP 6.3 | a vázlat Árnylépése „a cél mögé”, Ezer árnya, a Víz „húzása”, a Csáklya rántása | átsuhanó dash; irányzott dash-csapások; a Víz PvP-ben lassít; a Rántás csak PvE |
| 18 | Kiegészítő: 1 hely + kis passzív; képességmódosító a „szabad helyek iskolai képességeire” | ITEMS_ECONOMY 2.1, 2.4 | 2 hely; nincs szabad hely; új az elemfoglalat | a nagy (Unique) módosító az elemszabályt is módosíthatja; foglalat a 8.5 szerint |
| 19 | Kezdő felszerelés: kard + pajzs · íj + tegez · lámpásbot + lámpás | CHARACTER 1.5 | nincs Tegez; a Bot kétkezes, a Lámpás kézi | kard + pajzs · íj + dobótőrök · pálca + lámpás (vagy bot + totem); + 1 szabadon választott elemkő |
| 20 | NPC-társak képességei (Mécsesfény, Pajzsfal, Kötélcsapda, Jelzőnyíl) | CONTENT 7.1, PROGRESSION 5. | átnevezés (a Jelzőnyíl helyett Jelzőpor) | a CONTENT frissítése a döntés után |
| 21 | Animációk: 4 fegyvercsalád × 2 támadás | COMBAT_PVP 2.2, ART_AUDIO | 8 fegyvercsalád; az effektek elemenként | Art Director: 1 alapeffekt + 8 elemi részecskekészlet, egyedi effekt csak a K-változatokon |
| 22 | A vázlat felosztása (Villám = Láng, Víz = Dér) | koordinátori vázlat | a javasolt B eltér | Q1 |
| 23 | A vázlat „Jégsír” (2 s sebezhetetlen) | koordinátori vázlat, ABILITIES_TECH 3.2 | a 0,5 s-os sebezhetetlenségi plafon | −80% kapott sebzés, nem sebezhetetlenség (2.6, 4.6) |

### 10.1 Egyeztetés a Lead Programmer `ABILITIES_TECH.md`-jével

| # | Az LP megállapítása | Álláspontom | Hol |
|---|---|---|---|
| 1 | Az elemszabály csak kísérőhatás, szerepenként, ICD-vel; időzítést, területet és kemény CC-t csak a K-felülírás változtat; a windup csak nőhet | **Elfogadva.** Kivettem a szabályból a robbanást, a terület- és mozgásmódosítást; a Pálca Suhanása nem rövidít windupot; az Elemfal mindig szilárd | 2.5, 3.7, 3.8 |
| 2 | A fagyás nem lehet alapjel; 1 puha jel célpontonként; reakció-mélység 1; a másodlagos találat nem jelöl; a Levegő és a Fény jele hiányzik | **Elfogadva.** Jégjel = Hűlő; új a Széljel (Sodort, az LP javaslata) és a Fényjel (Feltárt). A Levegő „terjesztő” szerepét, a Tűzvihar, a Lidércláng és a Sötét kisülés jelátvitelét elvetettem. A Zivatar helyett a **Túlterhelés** (Tűz + Villám) került be. **Eltérés:** a Fényjel nem „hátulról +X%” (az Árnyéké), hanem „a következő más forrásból jövő találat +15%” | 2.4, 5. |
| 3 | Kétkezes csapda; a Csáklya legyen viselt | **Elfogadva, kibővítve:** három hordmód, a Csáklya, a Dobótőrök és a Vadásztáska övön hordott (52 pár, nem 40) | 4.0 |
| 4 | Árnylépés és Ezer árny: rögzítés, teleport, bosskikerülés; ≤ 0,5 s sebezhetetlenség, i-frame ≤ 40% | **Elfogadva.** Átsuhanó dash, irányzott dash-csapások; a Villámléptek, az Égi út és a Jégsír is ehhez igazítva | 3.3, 6.2, 2.6, 4.6 |
| 5 | A Hátbaszúrás 5×-ös szorzója sérti az R2-t | **Elfogadva.** 2× alapszorzó, PvP-ben ≤ 8% max HP, a krit és a hátszorzó nem halmozódik | 3.3 |
| 6 | A telegraph kitöltése a veszély, az elem glifa és VFX | **Elfogadva** (az A4 már hasonló volt) | 1. A4 |
| 7 | Ellenállás: encounterenként elemenként átlagosan ≤ 10% | **Elfogadva**, de **lényenként 15% a plafon** (nem 25%), mert a `WORLD_LORE.md` 3.9 ezt javasolta, és a 15% is elég az identitáshoz. Az LP ötletét is javaslom: a boss elemidentitása inkább a jel időtartamán látsszon, ne a sebzésen | 1., 10./14. |
| 8 | Vándorrang: a legjobb 7 pálya; az LP 16 pályát javasol, elemet nem | **Elfogadva.** Az első változatom 24 pályát javasolt; az LP érve (a szabad kőcsere ne járjon grinddel) meggyőzött | 8.1–8.3 |
| 9 | M3: Kard, Íj, Pajzs, Talizmán; Tűz, Jég, Villám; 3 reakció; 2 végső | **Elfogadva.** A három reakció a 12 között van (Gőz, Jégtörés, Túlterhelés). Az én 5 elemes körömet M3b-nek javaslom | 8.6 |
| – | A végső csak akkor gyógyíthat, ha a támogató kiegészítő eleméből választott (ABILITIES_TECH 5./3.) | **Részben eltérek:** a D-023 miatt a gyógyító végsőt (Hajnal) bármelyik viselt elemből engedném, harconként legfeljebb 1–2-szer. Mindkét változat a CD elé kerül (Q3) | 2.6, Q3 |
| – | A Földjel: „+hátralökés, nincs megszakítás” | **Eltérek:** a Megingott a következő windupot hosszabbítja (+0,2 s), és a törésmérőt tölti. Puha, olvashatóbbá teszi a harcot, és a tank-identitást adja. A hátralökés a Levegőé | 2.4 |
| – | A kő minősége új balanszdimenzió [NY] | A kő sávja a jelek erejét adja, nyers erőt nem; az arénában kiegyenlítve. Ez gazdasági szabály, ezért CD-kérdés (Q9) | 8.5 |

## 11. Döntésre vár (CD)

| # | Kérdés | Javaslat |
|---|---|---|
| Q1 | **Elemek és erők:** a koordinátor felosztása (A), vagy a kiegyensúlyozott B (Villám = Láng + Dér, Víz = Dér + Fonat; mindhárom erő 4 elemet érint)? | **B** (2.1). A D-030 kozmológiája egyikben sem változik. |
| Q2 | **Képességsáv:** 2 fegyver + 2 kiegészítő + 1 végső (Lendület-mérővel), plusz alaptámadás és kitérés? A D-026 módosítása. | **Igen**, a CD javaslata szerint. |
| Q3 | **Gyógyítás:** csak kiegészítőből; és a gyógyító végső (Hajnal) (a) bármelyik viselt elemből választható, vagy (b) csak a támogató kiegészítő eleméből (LP)? | **(a)**, harconként legfeljebb 1–2-szer, közös cooldownú főzetekkel (D-023). |
| Q4 | **Kéz-szabály:** a vázlaté (kétkezeshez csak viselt), vagy három hordmód (kézi / övön / viselt)? | **Három hordmód** (4.0). |
| Q5 | **Tegez vagy Vadásztáska?** | **Vadásztáska**, a különleges nyilak az Íj saját listájába kerülnek. |
| Q6 | **Rejtett specializáció:** V1 (rejtett képességek, reakciók, rejtett végsők), V2 (névtelen összhang) vagy V3 (a stílusok maradnak)? | **V1 az indulásra**, a V2 később opcionális rétegként. A D-024, D-026 és D-028 ennek megfelelően módosul. |
| Q7 | **Mesteri és Vándorrang:** 16 pálya (8 fegyver, 8 kiegészítő; az elemnek nincs szintje), Vándorrang = a 7 legjobb pálya összege (0–70 marad)? | **Igen**, P-16 és R1 (8.1, 8.3); a WD és az LP egyetért. |
| Q8 | **Indulási kör:** mind a 8 + 8, vagy 8 elem + 6 fegyver + 6 kiegészítő, és a többi bővítésben? | **8 elem + 6 + 6** (8.6); az első bővítés: Lándzsa, Pálca, Csáklya, Vadásztáska, majd a Kézi számszeríj. |
| Q9 | **Elemkő:** az Ékszerész csiszolja, a foglalatot a tárgy készítője adja, a játékos maga cseréli; kő nélkül halandó forma; elemolaj a kipróbáláshoz? | **Igen** (8.5); gazdasági szabály, ezért CD-jóváhagyás kell. |
| Q10 | **Ellenállás:** lényenként legfeljebb 15%, encounterenként elemenként átlagosan legfeljebb 10%? (A vázlat ~25%-ot írt.) | **Igen**; immunitás nincs. |

## 12. Új fogalmak [J] (a CD döntése után kerülnek a `WORLD.md` szójegyzékébe)

| Fogalom (HU) | EN-javaslat | Jelentés |
|---|---|---|
| Elem | Element | az erő megnyilvánulása; 8 van (2.1) |
| Elemkő, elemfoglalat | Element Stone, Element Socket | a fegyverbe vagy kiegészítőbe tett kő, amely az elemet adja; harcon kívül cserélhető (8.5) |
| Elemtöltet | Element Charge | a képesség elemhatásának erőssége: –, 1, 2, K (2.5) |
| Elemjel | Element Mark | puha jel a célon, célpontonként 1; két különböző jel reakciót vált ki (2.4) |
| Tűzjel, Villámjel, Jégjel, Vízjel, Földjel, Széljel, Fényjel, Árnyékjel | Fire / Storm / Frost / Tide / Earth / Wind / Light / Shadow Mark | a 8 elemjel (2.4) |
| Égő, Töltött, Hűlő, Nedves, Megingott, Sodort, Feltárt, Jelölt | Burning, Charged, Chilled, Soaked, Staggered, Swept, Exposed, Marked | a jelek állapotneve a HUD-on (2.4) |
| Halandó forma | Mortal Form | kő nélküli harc, elemhatás nélkül (8.5) |
| Elemolaj | Element Oil | alkímiai fogyóeszköz, egy elem 30 percre (8.5) |
| Lendület | Momentum | a végső képesség töltődő mérője (6.1) |
| Végső képesség | Ultimate | a sáv 5. helye; elemenként 2 nyílt + 1 rejtett (6.2) |
| Hordmód: kézi, övön hordott, viselt | Carry: Off-hand, Belt, Worn | a kiegészítők és a fegyverek összeférése (4.0) |
| Vadásztáska | Hunter's Pouch | csapdás kiegészítő, a Tegez helyett (4.5) |
| Mesteri pálya | Mastery Track | fegyverenkénti vagy kiegészítőnkénti mesteri szint 1–10 (8.1) |
| Kőhéj | Stoneskin | a Föld sebzéselnyelő rétege (2.5) |
| Áramütés, Átfagyás, Gőz, Tűzvihar, Sár, Kioltás | Shock, Flash Freeze, Steam, Firestorm, Mire, Eclipse | reakciók (5.2) |
| Sötét kisülés, Jégtörés, Fénytörés, Ledöntés, Lidércláng, Túlterhelés | Dark Discharge, Shatter, Refraction, Topple, Wispfire, Overload | reakciók (5.2) |
| Rejtett képesség, rejtett végső | Hidden Ability, Hidden Ultimate | felfedezési lánccal nyíló képesség (7., V1) |
| Kézi számszeríj, Harci kesztyű, Kasza | Hand Crossbow, War Gauntlet, Scythe | bővítési fegyverjelöltek (3.9) |
| Kötött elem | Bound Element | az ereklye nem cserélhető, egyedi eleme (8.5) |
