# Tartalom – tervezési javaslat (T6)

> **Tulajdonos:** World Designer. **Állapot:** tervezési javaslat a CD-nek. **Semmit nem rögzít.** Minden új név és kánonelem
> **„Javaslat – CD-jóváhagyásra vár” [J]**; az elfogadott kánon jele **[K]**.
> **Keretek:** GDD pillérek 2, 3, 7, 8, 10, 11; D-014, D-023 („a segítség előny, nem feltétel”), D-025 – D-034; `WORLD_LORE.md`
> (Elmora 7 régiója, fokozatok I–V, frakciók, évadok, rejtett felfedezések), `PROGRESSION.md` 5. (D-023 a gyakorlatban),
> `ITEMS_ECONOMY.md` (minőség + jegyek, Unique ereklyék, jelvények, K-C kötődés), `TECH_ARCHITECTURE.md` 3. (zóna, csatorna,
> instance, világfőnök-eseménycsatorna).
> **Párhuzamosan készül:** T4 (karakter, globális szint – Q-014), T5 (harc, PvP). Ezért a nehézséget itt **fokozatban (I–V)** adom meg,
> szintszám nélkül. Minden szám (perc, fő, óra, darab) **javaslat**; a QA mérése és a playtest után hangoljuk.
> **Utolsó frissítés:** 2026-11-30
> **CD-döntések (2026-11-30):** D-041 (5 régiós indulás, 6–10 fős rugalmas raid + fix 8 fős Krónika-fokozat, „Mélyülő 1–10”
> hivatalos név), a többi javaslat irányként (D-043). A fokozatok mellé a Vándorrang ajánlásként társul (D-037). A döntési tábla: 9. pont.

## 1. Tartalmi pillérek és a játékos ideje

### 1.1 Öt tartalmi elv

| # | Elv | Mit jelent a gyakorlatban | Forrás |
|---|---|---|---|
| T-1 | **A világ maga a küldetés** | A legjobb tartalom nem a naplóban van, hanem a térképen: nyomok, rejtett ösvények, stílusláncok, ereklyék. | pillér 2–3 |
| T-2 | **Egyedül végigjárható, együtt gazdagabb** | Történet, dungeonök (1–5 fő), stílusok egyedül is. A raid és a világfőnök bónusz, a csoport gyorsabb és jobb jutalmat kap, de nem kizárólagosat. | D-023 |
| T-3 | **Szélesebb, nem magasabb** | A plafon után új *lehetőségek* jönnek (iskolák, stílusok, ereklyék, fokozatok), a nyers erő a V. sáv Remek minőségénél megáll. | pillér 11, ITEMS 3. |
| T-4 | **A szerver emlékszik** | Elsőségek, évadok döntései, ereklye-hordozók a Szerverkrónikában; ami egyszer megtörtént, felfedezhető marad. | pillér 8, D-031 |
| T-5 | **Moduláris és adatvezérelt** | Minden tartalom adatfájlból (küldetés, dungeon-modul, esemény), újrahasználható szoba- és eseménykészletekből. Ez teszi gyárthatóvá egy kis stúdiónak. | AGENT_RULES 7 |

### 1.2 A játékos napja, hete, hónapja

Két profil: **alkalmi** (≈ 5–7 óra/hét, 45–90 perces ülések) és **elkötelezett** (≈ 15–25 óra/hét).

| Időtáv | Alkalmi – egyedül | Alkalmi – csoportban | Elkötelezett – egyedül | Elkötelezett – csoportban |
|---|---|---|---|---|
| **Egy ülés / nap** | 1 történet- vagy régiótörténet-fejezet, 2–3 munka a hirdetőtábláról, egy felfedezett nyom követése | ha épp fut: dinamikus régióesemény vagy világfőnök a mécsesi hirdetés alapján (nyílt, csapat nélkül is) | egy dungeon Hősi fokozaton NPC-társakkal, gyűjtés/crafting, stílus-próba | 2–3 dungeon csapattal, céhes gyártási megbízások, aréna |
| **Hét** | 2–3 dungeon, egy frakció hírnév-fokozata, a heti „első teljesítés” jutalmak egy része | egy világfőnök-ablak, egy céhes este | a heti első teljesítések, egy Mélyülő fokozat (6.), ereklye-lánc darabja | raid-este (flex 6–10 fő), világfőnök-rotáció, évadverseny-hozzájárulás |
| **Hónap** | egy régió történetének vége, egy új iskola 1–5. mesteri szintje, egy stílus felfedezése | évadesemény egy szakasza | mesteri 6–10 egy iskolában, mesterfok egy mesterségben, ház bővítése | raid teljesítése Krónika-fokozaton, szerverelsőség-kísérlet |
| **Évad (3–4 hó)** | hozzájárul a régió sorsához (bármilyen formában), megkapja az évad kozmetikáját | – | ugyanaz + a Vándornapló régiós teljessége | a döntő esemény vagy évadfőnök elsősége, céh neve a krónikában |

**Tervezési szabály:** egy alkalmi játékos se érezze, hogy „lemaradt”. A heti jutalmak **gyűjthetők** (2 hétig halmozódnak), a
napi feladatoknak nincs sorozat-büntetése (streak), és az évados jutalmak az évad végéig bármikor megszerezhetők.

## 2. Küldetések

### 2.1 Típusok

| Típus | Cél | Forma | Jelölés a térképen | Ismételhető? | Jutalom |
|---|---|---|---|---|---|
| **Fő történet** | a korszak kérdése: pecsétek, Szürke Fonat, a kötött vándorok eredete (WORLD_LORE 5.) | rendezett jelenetek, párbeszéd, egyedi helyszínek, néhány instance-olt szakasz | **területkör** (nem pontos tű) | nem; a jelenetek a Vándornaplóból újranézhetők | régióátjárás, kulcs-felszerelés (Rendes/Finom), lore |
| **Régiótörténet** | régiónként egy önálló ív (6–12 lépés), a régió fő gondja (üszög, kalózok, lidércek) | párbeszéd, választás, kis környezeti rejtvény | területkör | nem | frakció-hírnév, recepttekercs, régiós kozmetika |
| **Frakció-küldetés** | a 9 frakció [J] világnézete; ütköző érdekek (WORLD_LORE 4.2) | rangonként 1–2 küldetés, **választással**, amely más frakciónál ronthat | területkör | nem; a rang ismételhető munkákból is nő | hírnév-jelvények (kötött), cím, frakcióárus |
| **Munka** (ismételhető) | napi apró célok, pénz- és anyagforrás | **hirdetőtábla** szöveggel (mécsesnél, céhházban), sablonból generált | csak a régió neve | igen, napi plafonnal | arany (plafonos), jelvény, alapanyag |
| **Felfedezési lánc** | stílusok, ereklyék, rejtett helyek (WORLD_LORE 6.) | **nincs küldetésnapló-bejegyzés**; a Vándornapló csak rögzíti a talált nyomot | **semmi** | nem (karakterenként), az ereklye szerverenként egyszer | stílus, ereklye, lore, cím, rövidítés |

### 2.2 Megjelenítés – változatok

| | J-A: Klasszikus jelölők | **J-B: Hibrid** (javasolt) | J-C: Teljesen jelölő nélküli |
|---|---|---|---|
| Lényeg | felkiáltójel az NPC fölött, pontos célpont-tű | a történet és a régiótörténet **területkört** és szöveges útmutatást kap („a malom mögötti árokban”); a munka szöveges; a felfedezés semmit | minden szöveges, a térképre a játékos rajzol jegyzetet |
| Felfedezés-érzés (pillér 2) | gyenge | **jó** | nagyon jó |
| Alkalmi játékos | könnyű | **könnyű** (a kör kicsi, a szöveg pontos) | sokan elakadnak |
| Hozzáférhetőség | jó | jó (beállítás: „pontos jelölők” csak a fő történetre) | gyenge |

**J-B kiegészítés:** az NPC-k fölött nincs felkiáltójel. Akinek mondanivalója van, az **lámpásfényt** tart vagy int (vizuális
nyelv, Art Director), és a **hallott hírek** a Vándornaplóba kerülnek („Mécsvárban azt beszélik, hogy…”).

### 2.3 „Ne legyen fetch-quest-gyár” – szabályok

1. **Minden küldetésnek van egy „csavarja”:** választás, felfedezett hely, megváltozó NPC, vagy új mechanika. „Ölj meg 10-et” csak
   egy nagyobb küldetés *része* lehet.
2. **Gyűjtésnél 100% esés:** amit a küldetés kér, az a lényen látszik, és mindig leesik (nincs „a farkasoknak nincs bőrük” hiba).
3. **Legfeljebb 20%** a régiótörténet lépéseiből tiszta ölés/gyűjtés; a többi beszélgetés, nyomozás, kíséret, védelem, rejtvény.
4. **Nincs visszafutás üres kézzel:** a leadás sokszor a helyszínen történik (az NPC odamegy, levél, lámpásjel).
5. **A küldetés megváltoztatja a világot** (fázisolás nélkül, olcsón): új NPC a faluban, kigyulladó mécses, nyitott kapu. A
   közös zónában ez *személyes* díszletváltás (kliensoldali), a szerver állapotát az évadok változtatják (5.2).
6. **A munkák rövidek és őszinték:** a hirdetőtábla nyíltan „munka”, nem álcázott történet; 5–10 perc, napi plafonnal.

### 2.4 Mennyiség Elmora kiadásához

| Típus | Darab (javaslat) | Becsült játékidő | Megjegyzés |
|---|---|---|---|
| Fő történet | 7 fejezet × 5–7 lépés ≈ **40–45 lépés** | 20–25 óra | régiónként egy fejezet; a 7. az Elnyelt Mélység kapujáig |
| Régiótörténet | 7 × 8–12 ≈ **70** | 25–30 óra | a Mohaszéli ív az M1-lánc kiterjesztése (`story_spore_mother` [K]) |
| Frakció-küldetés | 9 frakció × 5 rang × 1–2 ≈ **60** | 15–20 óra | rangonként egy választós küldetés |
| Munkasablon | **40–60 sablon** (régiónként 6–8) | ismételhető | sablon + régiós változók (lény, hely, anyag) |
| Felfedezési lánc | **7–10 stílus**, **5–7 ereklye-lánc**, **≈ 60 kisebb titok** (régiónként 8–10) | 20+ óra, egyénenként eltér | a kisebb titok: rejtett terem, lore, kozmetika, rövidítés |

Összesen kb. **80–100 óra** „egyszeri” tartalom egy karakternek, plusz az ismételhető tartalom (dungeon, esemény, endgame).

## 3. Dungeonök

### 3.1 Méretosztályok

| Osztály | Méret | Hossz (egyedül / csapattal) | Szerkezet | Hol |
|---|---|---|---|---|
| **Rejtek** (mini) | 20×15 – 30×20 tile, 2–4 terem | 8–12 / 6–8 perc | 1 elit vagy kis boss | nyílt világba ágyazva, felfedezési jutalom |
| **Dungeon** (alap) | 40×30 – 60×45 tile, 6–10 terem (a Spórakripta [K]: 40×30, 8 terem) | 25–35 / 20–25 perc | 2 boss + 1 rejtett terem | régiónként 1–2 |
| **Mély dungeon** | 3 szárny, összesen 80×60 tile körül | 45–60 / 35–45 perc | 3–4 boss, ellenőrzőpontok, szárnyanként kiléphető | III–V fokozat |

**Pacing-szabály:** 5–8 perc harc után egy nyugodt pont (oltár, lore-terem, rövidítés kinyitása); egy boss előtt mindig mentőpont.

### 3.2 1–5 fős skálázás (D-023)

| Elem | Szabály (javaslat) |
|---|---|
| Lényszám | a csapatmérettel nő (1 fő ≈ 50%, 5 fő 100% a csomagokból); egyedül **kevesebb** lény, nem erősebb (PROGRESSION 5.) |
| Boss HP | `base × (0,45 + 0,55 × n/5)` körül; a QA hangolja a D-020 szerinti 60–120 s-os célhoz |
| Telegraph | ugyanaz a jel, egyedül **hosszabb** ablak (pl. +0,2 s); a hálózati alsó határ ≥ 0,35 s (A-015) |
| „Kétkezes” mechanika | **minden kétszemélyes mechanikának van egyszemélyes megoldása** (két kar → egy kar + időzítés; „álljon valaki a fényben” → a fénysziget magától kitart) |
| NPC-társ | legfeljebb 2 társ, a skálázásban **0,7 főnek** számít (a társ gyengébb egy jó játékosnál) |
| Jutalom | **személyes loot**, fejenként azonos esély; csapatban +10% jelvény bónusz („a segítség előny”) |
| Belépés | bejárat a világban (nincs „dungeon-kereső” teleport a kiadáskor; később opcionális csapatkereső) |

### 3.3 Nehézségi fokozatok

| Fokozat | Kinek | Mi változik | Jutalom |
|---|---|---|---|
| **Normál** | első végigjárás, történet | alap mechanikák, bőkezű ablakok | Rendes–Finom drop, recepttekercs-esély |
| **Hősi** | a régió kijárása után | +1 mechanika bossonként, gyorsabb lények, elitek | Finom–Mesteri, Nevezetes-esély (köt, K-C), heti első teljesítés: jelvény |
| **Mélyülő 1–10** (D-041: hivatalos név, angolul *Deepening*) (endgame, csak V. sávú tartalom) | horizontális endgame (6.) | fokozatonként 1–3 **fonatjegy** (módosító: „a halott spórák felrobbannak”, „sötét: csak a lámpás fénykörében látsz”), +HP/sebzés lépcsőnként; **időkorlát nincs** | ugyanaz a felszerelés-plafon, de kozmetika, cím, krónika-rangsor és több jelvény; nem nagyobb szám |

Az időkorlátot szándékosan kihagyom: rontaná az egyedüli és az NPC-társas játékot (D-023). A rangsor a teljesített fokozatot és a
halál nélküli teljesítést rögzíti, nem az időt.

### 3.4 Ismételhetőség és változatosság

- **Nincs zár (lockout)** a Normál és a Hősi fokozaton; a heti „első teljesítés” ad extra jelvényt és egy garantált Finom tárgyat.
- **Változó elemek** (moduláris tervezés, 8.): 1–2 terem 2–3 változatból sorsolódik, a mellékszárny bejárata váltakozik, a rejtett
  terem feltétele (mesteri szint jel, 6.1 WORLD_LORE) iskolánként más.
- **Mechanikai változatosság** dungeononként egy **„vezérmotívum”**, amely csak ott van (lásd 3.5). Egy motívum = egy új kérdés a
  játékosnak, nem egy új stat.

### 3.5 Kezdő lista Elmorához (régiónként 1–2)

| Régió (fok.) | Dungeon | Osztály | Vezérmotívum | Fő boss (vázlat) | Kapcsolat |
|---|---|---|---|---|---|
| Mohaszél (I) | **Spórakripta** [K] | dungeon | szűk folyosók, kitérés-iskola | Spóraanya [K] | M1, fő történet 1. |
| Mohaszél (I) | **Hársszurdok** [J – WORLD_LORE] | dungeon | lámpásjelek újragyújtása: a fény nyitja az utat | Gyökeres Pásztor [J] (gyökérlábú, idéz) | „kihunyt pecsétek” 2.; Lámpásőrző-lánc |
| Kalászföld (I–II) | **A Malom alatt** [J – WORLD_LORE] | dungeon | malomkerék-ritmus: forgó, időzített veszélyzónák | Üszögmolnár [J] | régiótörténet (üszög) |
| Kalászföld (II) | **Mécsvári Katakombák** [J] | mély dungeon | pecsétek: kioltod vagy újragyújtod (két útvonal, más boss) | A Pecsétőr [J] (élő szobor) | Lámpásőrzők titkos levéltára (stílus mélyebb fejezete) |
| Révpart (II) | **Zátonyvár** [J] | dungeon | apály–dagály: 2 percenként víz alá kerülő termek | Sósszakállú kapitány [J] | Ködkéz, tőrstílusok |
| Sóhajláp (II–III) | **Elsüllyedt Harangtorony** [J – WORLD_LORE] | dungeon | harangszó: a hang felébreszti a lidérceket, csendben lopakodni | A Harangozó Lidérc [J] | Spóraszavú 2. fejezet |
| Sóhajláp (III) | **Gyökérszív** [J] | mély dungeon | fonatjelek: a csapat „hallja” a falakat (Természet ≥ 3 rövidebb út) | A Szürke Fonat papnője [J] | fő történet 4. |
| Hamuhegység (III) | **A Hamvasztók Kohója** [J] | dungeon | hőség és láva-ritmus, a tűz a lényeket is sebzi | Kohómester Brand [J] | Hamvasztó-penge lánc |
| Hamuhegység (III–IV) | **Szalamandra-járatok** [J] | rejtek × 3 | felfedezős mellékjáratok | – (elitek) | bányász-lelőhelyek |
| Dérbérc (IV) | **A Fagyott Temető** [J] | mély dungeon | hideg: menedék és lámpás kell (környezeti veszély) | A Felkelt Jarl [J] | ereklye: a jégbe zárt korona (nyom) |
| Dérbérc (IV) | **Hallgatag Cellák** [J] | dungeon | csend: zajra (futás, robbanás) gyűlő lények | A Néma Apát [J] | Dérvirrasztó-ötlet |
| Elnyelt Mélység (V) | **A Spirálváros** [J] | mély dungeon (Mélyülő alap) | emlék-terek: a Negyedik Lángkor jelenetei közt harcolsz | Az Emlékező Lovag [J] | endgame, Mélyülő 1–10 |

**Összesen: 11 dungeon + 3 rejtek**, kb. 30 boss. Kiadási minimum: 8 dungeon (minden régióban legalább 1).

## 4. Raidek és világfőnökök

### 4.1 Raid-méret – változatok

(D-041 szerint frissítve, 2026-11-30: elfogadva az R-B, rugalmas 6–10 fő, és a fix 8 fős Krónika-fokozat, 4.2.)

| | R-A: Fix 10 fő | **R-B: Flex 6–10 fő** (javasolt) | R-C: Fix 8 fő |
|---|---|---|---|
| Kevés játékos (D-023) | gyenge: alfán/kis szerveren nehéz összeszedni | **jó**: 6 főtől indul, legfeljebb 2 NPC-társsal kiegészíthető (csak Normálon) | közepes |
| Tervezés | egyszerű | a mechanikák a résztvevőszámmal skálázódnak (HP, idézett lények, egyszerre jelölt célpontok) | egyszerű |
| Kihívás-érzés | erős | erős a felső fokozaton | erős |
| Szervertörténelem | egyértelmű | a **Krónika-fokozat** fix 8 fő, társ nélkül – az elsőség itt mérhető | egyértelmű |

### 4.2 Raid-fokozatok és kezdő lista

| Fokozat | Méret | NPC-társ | Jutalom |
|---|---|---|---|
| Normál | flex 6–10 | max. 2 | Mesteri-esély, raid-kozmetika, jelvény |
| Krónika [J] | fix 8 | nincs | Nevezetes tárgy képességmódosítóval, cím, **szerverelsőség** a krónikában |

| Raid | Régió (fok.) | Hossz | Bossok | Motívum |
|---|---|---|---|---|
| **A Szürke Fonat Gócja** [J] | Sóhajláp (III) | 60–75 perc | 4 | a csapat két részre válik (fent a láp, lent a gyökérjáratok), egymást segítik |
| **Az Ötödik Kapu** [J – WORLD_LORE] | Elnyelt Mélység (V) | 90–120 perc, 2 szárny | 6 | a korszak kérdése; a végén a Fonat szíve; ellenőrzőpontos, heti mentéssel |

A raid jutalma **nem erősebb** a Mélyülő 10 dungeonénál; más (raid-kozmetika, képességmódosító-típus, cím). Így a raid bónusz marad,
és az egyedül játszó sem esik ki a felszerelés-plafonról (D-023).

### 4.3 Világfőnök – nyílt esemény

| Elem | Javaslat |
|---|---|
| Részvétel | nyílt, „tag” nélkül; a hozzájárulás (sebzés, gyógyítás, kontroll, felélesztés) számít (PROGRESSION 5.) |
| Skálázás | `hp = base × f(n)` az utolsó 30 s aktív résztvevőiből, alsó határral (1 játékos + társ is legyőzheti, hosszan) – TECH 3.4 |
| Csatorna | eseménycsatorna (~150 fő), túlcsorduláskor saját példány, ugyanazzal a jutalommal (TECH 3.4) |
| Szakaszok | 3 fázis; a 2. fázisban **régiós feladat** (oltárt védeni, lényhullámot feltartani), így a gyengébb és a nem harcoló játékos is hozzájárul |
| Jutalom | személyes dobás küszöb felett; napi 1 teljes jutalom főnökönként, utána csak jelvény (farmolás ellen) |
| Ritkaság és időzítés | régiónként 1 főnök; **előre meghirdetett ablakok** (naponta 2–3, régiók között forgó, egy esti ablak garantált), 15 perccel előtte hirdetés minden mécsesnél és a csatornában |
| Kezdő lista | Mohaszél: **Az Öreg Mohaszarvas** [J] (I, bevezető, semleges lény, amelyet a micélium megszállt) · Kalászföld: **Üszögcsősz** [J] · Révpart: **Sósörvény** [J – WORLD_LORE] · Sóhajláp: **A Lápi Fonó** [J] · Hamuhegység: **Salakszív** [J] · Dérbérc: **A Hóvak Óriás** [J] · Mélység: **forgó Emlékóriás** [J] (az évad tartalmától függ) |

### 4.4 Szervertörténelem (pillér 8)

| Elsőség | Kategória | Ki kerül be |
|---|---|---|
| Raid Krónika-fokozat első teljesítése | **Csapat** | mind a 8 név + céh |
| Világfőnök első legyőzése | **Esemény** | a 10 legnagyobb hozzájáruló + „és még N vándor” |
| Dungeon Mélyülő 10 első teljesítése | **Csapat** / **Egyedül** / **NPC-társakkal** – **három külön kategória** (PROGRESSION 6/10) | a játékos(ok) neve; a társak neve is („Brenna, a novícia”) |
| Ereklye megszerzése, stílus első felfedezése, recept első felfedezése | **Felfedezés** | egy név |
| Évadesemény döntő pillanata | **Évad** | a döntő tett végrehajtója és a győztes frakció legnagyobb hozzájárulói |

Az ereklyék egy része (ITEMS 3.1) **első legyőzéshez** kötött: javaslat, hogy ez csak a raidek Krónika-fokozatához és az évad-főnökhöz
tartozzon, a sima világfőnökhöz ne (ott a résztvevők túl sokan vannak ahhoz, hogy egy embernek jusson).

## 5. Események

### 5.1 Dinamikus régióesemények

Kis, 5–15 perces, a zónában bárki által látható esemény, sablonból, fokozatonként skálázva. Régiónként 4–6 sablon.

| Sablon [J] | Példa | Siker | Kudarc (nem büntet, csak átalakít) |
|---|---|---|---|
| **Kihunyó mécses** | egy útmenti mécses kialszik, spórák özönlenek | az újragyújtás után a mécses 1 óráig gyógyít és rövidít | a környék 30 percig sötét, erősebb lények, jobb gyűjtőanyag |
| **Üszögfolt** | a mező szélén terjed a vész | égetés vagy gyökérzet kitépése | a folt megmarad, a következő esemény nagyobb |
| **Kalózportya** | partraszállás Révpartnál | visszaverés | a kalózok tábort vernek → mini-rejtek nyílik |
| **Lidércfény-csalogató** | hangok a lápból | a lidércek kísérése vagy szétkergetése | a csalogatott NPC-ért kis mentőküldetés |
| **Fagyott felkelés** | dérbérci temető ébred | visszafektetés lánggal vagy jéggel (frakciótól függően más jutalom) | – |
| **Vándorkaraván** | kereskedőkíséret két város között | a karaván árusa 1 óráig a régióban marad | – |

Láncolás: 3 sikeres esemény egy régióban 1 órán belül → **előhírnök**, amely a következő világfőnök-ablakot korábbra hozza.

### 5.2 Évadok, szerverdöntések és a „visszhang” (D-031)

| Szakasz | Hossz | Mi történik |
|---|---|---|
| 1. Ébredés | 2 hét | a régió megváltozik (új esemény-sablonok, évadfőnök bejelentése), a 3 frakcióút megnyílik |
| 2. Verseny | 8–10 hét | hozzájárulás: küldetések, anyagok, események, főnök-sebzés; heti állás a mécseseknél |
| 3. Döntő esemény | 1 hét | nyílt, többfázisú esemény (raidszintű, de nyílt); a győztes kimenet eldől |
| 4. Átalakulás | állandó | a régió új állapota (max. 3 előre tervezett, WORLD_LORE 5.3) + krónika-bejegyzés |

**„Visszhang” – a D-031 megvalósítása [J]:** a Fonat emlékszik (kánonhű magyarázat). A régió elveszett állapotai **visszhangként**
maradnak meg:

| Forma | Mit ad | Költség |
|---|---|---|
| **Visszhang-instance** | a régió korábbi állapotának egy darabja (pl. az égetés előtti láp) instance-ként, egy mécsesnél vagy spóraszívnél belépve; a korábbi évad küldetései, gyűjtőanyagai és kozmetikája itt elérhető | alacsony: ugyanaz a térkép, az előző állapot tile- és propkészletével |
| **Krónikatárlat** | a mécsvári levéltárban az évad története, a döntő tett jelenete visszajátszva | nagyon alacsony |
| **Emlékszilánk** | a nem nyert frakcióutak jutalmai később is megszerezhetők, lassabban (az évad „vigaszútja”) | alacsony |

Így senki nem marad le véglegesen (D-031), és a későn érkező játékos is bejárhatja a szerver múltját.

### 5.3 Ünnepek és szezonális események

| Ünnep [J] | Időszak | Lore | Tartalom |
|---|---|---|---|
| **Lánggyújtás** | tél (év vége) | az Ötödik Gyújtás emléke | mécsesutak kivilágítása, lámpásfutás (kitérés-próba, PROGRESSION 4.1 mintájára) |
| **Aratóláng** | ősz | Kalászföld aratóünnepe | vásár Mécsváron, főzőverseny, madárijesztő-mini-főnök |
| **Fonalnap** | késő ősz | a fonathallgatók halottak napja | emlék-ösvény: a játékos saját elhunyt NPC-ismerőseinek visszhangja |
| **Dérpihenő** | tavasz eleje | a dérőrök csendnapja | csend-kihívás, jégszobrászat (ház-dekoráció) |

**Jutalmak:** a D-033 csak a **boltra** vonatkozik; a játékbeli jutalom szabad, de a T-3 elv miatt javaslom: **kozmetika, cím,
ház-dekoráció, kozmetikai recept, rövid ideig tartó, csak az eseményen belüli buff**. Erő (stat, képességmódosító) nem. Az ünnepek
évente visszatérnek, és a korábbi évek jutalma újra megszerezhető (FOMO ellen); csak az „első év” címe egyedi.

## 6. Endgame és horizontális fejlődés (pillér 11)

A „vég” a fő történet utolsó fejezete és az V. fokozat elérése. Utána a nyers erő **lapos** (V. sáv Remek = Unique), a fejlődés
**széles**.

| Pálya | Mit csinál a játékos | Miért nem „nagyobb szám” | Egyedül? |
|---|---|---|---|
| **Mesteri szint 6–10** (7 iskola) | új iskolák tanulása, ágválasztások, mesteri cím | új eszközök és ág-változatok, sebzés nincs (D-025) | igen |
| **Stílusok** (7–10 indulásra) | felfedezés, szertartás, stílusok kipróbálása | oldalirányú szabály + ár | igen |
| **Ereklyék** (Unique) | ereklye-láncok, hordozás, visszatérő keresés (ITEMS 3.2) | más, nem több; krónika és személyes emlék | igen (a felfedezési láncok) |
| **Krónika és címek** | elsőségek, gyűjtemények, Vándornapló-teljesség régiónként | hírnév, megjelenés | igen |
| **Crafting-mesterfok** | 2 mesterfokú mesterség, legendás receptek, kísérletezés | gazdasági szerep, név a tárgyon | igen |
| **Ház és céhház** (T7) | műhely, dekoráció, trófeák (főnökfejek, ereklye-árnyékmásolat) | kényelem és büszkeség | igen |
| **Frakció-hírnév** | 9 frakció rangjai, egymást kizáró döntések | új küldetések, árusok, kozmetika, nem erő | igen |
| **Mélyülő dungeonök 1–10** | fonatjegyek kombinációi, build-kísérlet | a nehézség nő, a felszerelés-plafon nem | igen (társakkal is) |
| **Raidek Krónika-fokozaton** | csoportos csúcs | cím, kozmetika, módosító-típus | nem (bónusz) |
| **PvP** (T5) | aréna, rangsor | normalizált értékek az arénában (ITEMS 3.3) | igen (1v1) |
| **Elnyelt Mélység felfedezése** | a Negyedik Lángkor romvárosa: rétegenként nyíló spirál, emlék-jelenetek, a 2.C-réteg darabkái (WORLD_LORE 2.D) | a világ titka a jutalom | igen |
| **Évadok** | szerverdöntés, visszhangok | a világ változik, nem a karakter | igen |

**Endgame-szabály:** új tartalom (évad, kiegészítő) **nem emeli** az előző felszerelés-plafont 5–10%-nál többel, és csak új
kontinenssel (új sáv) emel. Így a régi tartalom és a Unique ereklye nem avul el egy frissítéssel.

## 7. NPC-társak (D-023)

### 7.1 Szerepek

| Társ [J kivéve a PROGRESSION 5. hármát] | Szerep | Képességek (készletből) | Elérhető |
|---|---|---|---|
| **Lámpásnovícia** | gyógyító | Mécsesfény, Oltalom | Lámpásvölgy (I) |
| **Falusi őr** | védő (magára vonja a lényeket) | Pajzsfal, Pajzslökés | Lámpásvölgy (I) |
| **Felderítő** (Liss tanítványa) | távolsági, kontroll | Kötélcsapda, Jelzőnyíl | Partőrtorony (I) |
| **Kardcsarnoki kadét** | közelharci sebző | Pengeroham, Forgószél | Mécsvár (II) |
| **Fonathallgató** | kontroll, lassú gyógyítás | Gyökérfonat, Mohaburok | Fonókert (II–III) |
| **Dérőr novícius** | kontroll, védelem | Jégfal, Fagynóva | Csendkolostor (IV) |

### 7.2 Szabályok

| Elem | Javaslat |
|---|---|
| Bérlés | a mécsesnél, aranyért (pénznyelő, ITEMS 5.2); **1 óra játékidőre** vagy egy dungeon-teljesítésre; a frakció-hírnév olcsóbbá teszi |
| Létszám | egyedül max. 2; dungeonban a csapat + társ ≤ 5; raidben max. 2 társ, csak Normálon (4.2); ha egy játékos belép, egy társ automatikusan távozik |
| Erő | a tartalom fokozatához igazodik, Rendes felszereléssel; **gyengébb egy átlagos játékosnál** (~70%) |
| AI-szint | követ; kitér a talajjelekből (a telegraph-ból, ugyanazzal a reakcióidővel, mint egy lassú játékos); a szerepét játssza (gyógyít 50% HP alatt, a védő a legközelebbi lényt vonja magára); egyszerű parancs: „támadj / tartsd / gyere” (1 gomb) |
| Mit nem csinál | lootot nem vesz el, nem gyűjt, nem craftol, nem PvP-zik; Krónika-fokozatú raidbe és arénába nem jön; Mélyülő 7+ felett csak 1 társ |
| Fejlődés | nincs erő-fejlődés; **hűség** (kozmetikai): sok közös harc után saját név, megjelenés-változat, egy-egy párbeszéd |
| Szervertörténelem | **külön kategória** („NPC-társakkal”, 4.4); a társ neve is a bejegyzésbe kerül |

Lore [J]: a társ is a lánghoz kötött, de nem vándor: ha elesik, a mécsesnél „pihen”, és a bérlet hátralévő részében nem tér vissza.

## 8. Tartalom-gyártási ütem

### 8.1 Mennyi tartalom kell (játékidő, egy karakternek)

| Fázis | Régiók | Egyszeri tartalom | Ismételhető | Csoportos |
|---|---|---|---|---|
| **Alfa** (50 CCU, TECH 1.2) | Mohaszél teljes + Kalászföld fele (I–II) | **10–15 óra** | 3 dungeon, 1 világfőnök, 4 esemény-sablon | – |
| **Béta** | + Kalászföld, Révpart, Sóhajláp (I–III) | **40–50 óra** | 6–7 dungeon Hősivel, 3 világfőnök, 15 esemény-sablon | 1 raid (Gócja) |
| **Kiadás** | mind a 7 (I–V) | **80–100 óra** (2.4) | 11 dungeon + 3 rejtek, Mélyülő 1–10, 7 világfőnök | 2 raid, 1. évad |
| **Évadonként** | 1 régió átalakul | +5–8 óra | +1 évadfőnök, +4–6 esemény-sablon, visszhang | döntő esemény |

### 8.2 Mi gyártható hatékonyan

| Tartalomtípus | Egységköltség (becslés) | AI-stúdió | PixelLab / art | Szűk keresztmetszet |
|---|---|---|---|---|
| Küldetés-szöveg, párbeszéd, lore | gyors (óra/ív) | **nagyon jó** (WD), adatfájlba | – | CD-olvasás és hangnem-ellenőrzés |
| Munkasablonok, esemény-sablonok | gyors | **nagyon jó** (adat + kis kód) | kevés prop | QA-balansz |
| **Moduláris dungeon** | közepes | jó: a WD rács-vázlatot ír (mint a Spórakripta) | biomonként **egy szobakészlet**: 10–14 terem-modul + 3 boss-aréna, 1 tileset | tileset-minőség, átmenetek |
| Szobagenerálás (pl. PixelLab `create_room`) | gyors, ha beválik | a WD adja a pontos leírást | **csak a T9 próbája után** számolok vele; validátoron (paletta, rács) át kell mennie | konzisztencia a stílushorgonnyal (D-002, D-016) |
| Új lény (4/8 irány, 5–6 animáció) | **drága** | – | 1 lény ≈ 100–300 képkocka (Q-013) | **a fő szűk keresztmetszet** |
| Boss-mechanika | drága | LP kód + WD terv, QA-szimuláció | effekt-sprite-ok | QA mérés (D-020) |
| Régió-tileset és props | drága | – | biomonként 1 készlet; az évadállapotok **tile-csere** (WORLD_LORE 5.3) | AD-idő |

**Hatékonysági szabályok:**
1. **Lény-újrahasznosítás:** régiónként 4–6 alaplény, mindegyikből 2–3 változat (szín, méret, jegy, paletta-csere a D-016 szerint)
   → kb. **30 alaplény + 50 változat** a kiadásra, nem 100 egyedi lény.
2. **Szobakészlet-elv:** egy dungeon = modulok + 1 egyedi boss-aréna. 7 biomkészletből (erdő-kripta, malom/pince, zátony, láp,
   vulkáni, jég, gombaváros) mind a 11 dungeon felépíthető.
3. **Mechanika-könyvtár:** a vezérmotívumok (forgó veszély, víz szintje, zaj, sötétség, hő/hideg) általános rendszerek, utána
   adatból paraméterezhetők (dungeonok, események, Mélyülő-jegyek egyaránt használják).
4. **Reális becslés:** a kiadási mennyiség (7 régió, 11 dungeon, 2 raid) a jelenlegi stúdióval csak **több év** (≈ 2–3 év) alatt
   készül el, főleg az art miatt. Javaslat: a kiadás minimuma **5 régió** (I–IV + a Mélység első rétege) legyen, a Dérbérc és a
   teljes Mélység évadtartalomként jöjjön. Ezt a T11 (ütemterv) pontosítja. (D-041 szerint frissítve, 2026-11-30: az 5 régiós
   indulás elfogadva; a pontos régiólista nyitott, mert az „I–IV + a Mélység első rétege” és a 7 régió fokozatai nem adnak
   egyértelműen 5 régiót – T11.)

## 9. Döntésre vár (CD)

| # | Kérdés | Lehetőségek | Javaslat | Állapot (2026-11-30) |
|---|---|---|---|---|
| 1 | Küldetésjelölés | J-A klasszikus / **J-B hibrid** / J-C jelölő nélkül | **J-B:** területkör a történetnek, szöveg a munkának, semmi a felfedezésnek; „pontos jelölő” beállítás csak a fő történetre | Irányként elfogadva: D-043 |
| 2 | Raid-méret | fix 10 / **flex 6–10** / fix 8 | **Flex 6–10** (Normál, max. 2 társ) + **Krónika-fokozat fix 8**, társ nélkül | **Eldöntve: D-041** |
| 3 | Dungeon-fokozatok | Normál + Hősi / **+ Mélyülő 1–10** endgame-létra | **Normál, Hősi, Mélyülő 1–10**, időkorlát nélkül | **Eldöntve: D-041** (a hivatalos név: Mélyülő 1–10) |
| 4 | Világfőnök időzítése | véletlen / **meghirdetett ablakok** / folyamatos | **Meghirdetett ablakok** (napi 2–3, egy esti garantált), napi 1 teljes jutalom | Irányként elfogadva: D-043 |
| 5 | A D-031 formája | **visszhang-instance + krónikatárlat + emlékszilánk** / csak krónika | **Mindhárom** („a Fonat emlékszik”) | Irányként (D-043); a `WORLD_LORE.md` 12. pont 3. formáival össze kell hangolni (nyitott) |
| 6 | Ünnepi jutalmak | csak kozmetika / **kozmetika + cím + dekoráció + kozmetikai recept** / erő is | a középső; évente visszatér, a régi jutalom újra megszerezhető | Irányként elfogadva: D-043 |
| 7 | NPC-társak | a PROGRESSION 3 szerepe / **6 szerep, régiónként nyíló** | **6 szerep**, hűség (kozmetika), szervertörténelemben külön kategória | Irányként elfogadva: D-043 |
| 8 | Kiadási terjedelem | 7 régió / **5 régió + évadok** | **5 régió** a kiadásra (≈ 60–70 óra), a Dérbérc és a teljes Mélység évadokban – a T11 pontosítja | **Eldöntve: D-041** (5 régiós indulás; a pontos lista a T11-ben) |

## 10. Új fogalmak (javaslat – a CD döntése után kerülnek a `WORLD.md` szójegyzékébe)

| Fogalom (HU) | EN-javaslat | Jelentés |
|---|---|---|
| Munka, hirdetőtábla | Job, Notice Board | Ismételhető, napi plafonos feladat (2.1) |
| Hallott hír | Rumour | A Vándornaplóba kerülő küldetés-horog (2.2) |
| Rejtek | Hideaway | Mini-dungeon a nyílt világban (3.1) |
| Hősi, Mélyülő fokozat, fonatjegy | Heroic, Deepening tier, weave-mark | Dungeon-nehézségek és endgame-módosítók (3.3) |
| Krónika-fokozat | Chronicle tier | Fix 8 fős raidnehézség szerverelsőséggel (4.2) |
| Vezérmotívum | Signature mechanic | Egy dungeon egyedi mechanikája (3.4) |
| Visszhang, visszhang-instance, krónikatárlat, emlékszilánk | Echo, Echo instance, Chronicle Hall, Memory Shard | A D-031 tartalmi formái (5.2) |
| Előhírnök | Harbinger | Eseményláncból előrehozott világfőnök-jel (5.1) |
| Lánggyújtás, Aratóláng, Fonalnap, Dérpihenő | Kindling, Harvestflame, Threadday, Rimerest | Ünnepek (5.3) |
| Hűség | Bond | NPC-társ kozmetikai fejlődése (7.2) |
| Dungeon-, raid- és főnöknevek (3.5, 4.2, 4.3) | – | a „[J]” jelölésűek mind javaslatok |
