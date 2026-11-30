# Közösség és házak – tervdokumentum (T7, 3. változat)

> **Tulajdonos:** World Designer. A technikai terv forrása a `TECH_ARCHITECTURE.md` 9. szakasza (Lead Programmer); az 5.9 csak a
> tervezési követelményeket és a hivatkozásokat sorolja fel. **Állapot:** a CD 2026-11-30-i
> housing-döntéseinek (**D-044**, a GDD-be a Technical Writer veszi fel) kidolgozása. A dokumentum **külön jelöli** a végleges
> döntéseket, a javaslatokat és a nyitott kérdéseket. **Teljes housing-implementáció most nem készül** (CD): előbb a design és a
> technikai architektúra (T3) legyen konzisztens.
> **Keretek:** pillér 4–6, 8, 12; D-017 (B+ méretrend), D-023 (segítség előny, nem feltétel), D-028 (stílus csak az Örökmécsesnél),
> D-033 (a bolt csak kozmetika + karakterhely), D-034 (T3: a ház instance), D-035 (nincs PvP-zóna és céhháború), D-037 (Vándorrang),
> D-040 (2/3 mesterfok, a Unique nem adható át, a karakterhely semleges), D-043.
> **Párdokumentumok:** `ITEMS_ECONOMY.md` (T2: mesterségek, mesterágak, mesterjel, nyelők, bolt), `TECH_ARCHITECTURE.md` (T3: 3.5
> instance, 4.2 `house` tábla), `ART_AUDIO.md` (T9: PixelLab-pipeline 1., F-002 próba), `WORLD_LORE.md` (T1), `CONTENT.md` (T6),
> `CHARACTER.md` (T4), `ART_BIBLE.md` (7.6).
> **Utolsó frissítés:** 2026-11-30 (3. változat: D-044, a CD módosításával: fiókonként 1 ház; D-045 szerint frissítve, 2026-11-30:
> realmenként 1 ház, nincs lakótárs, a Unique szellemváltozata kiállítható)
>
> **Jelölés (az egész dokumentumban):**
> **[D]** = végleges döntés. Jelölés nélkül a **D-044**-re utal (a CD 2026-11-30-i housing-szövege); a korábbi döntéseknél az
> azonosító is ott áll (pl. [D · D-033]). Csak CD-döntéssel változhat.
> **[J]** = javaslat, CD-jóváhagyásra vár. Munkairányként használható, de nem rögzített.
> **[NY]** = nyitott kérdés: a CD még nem döntött, és a tervek nem tekintik eldöntöttnek (10. pont).
> **[E]** = ellenőrizendő adat (pl. a PixelLab-eszköz neve vagy ára; az Art Director ellenőrzi az MCP-dokumentáción).
> Minden szám **javaslat** akkor is, ha a sor [D]: a végleges értékeket a QA balansztesztje után rögzítjük.

## A CD döntése (2026-11-30, szó szerint)

> „1. Tulajdonjog és fejlődés – Elfogadom a következő fejlődési sort: Vándorkamra → Kunyhó → Ház → Udvarház. Minden játékos ingyenes
> Vándorkamrát kap. Karakterenként egyetlen főotthon lehet. A ház előre meghatározott méretkategóriák között fejleszthető. A ház
> fenntartásának elmaradása ne okozzon adósságot vagy tárgyvesztést. Az elhanyagolt és alvó állapotot elfogadom.
> 2. Házak elhelyezése – A korábbi döntésem változatlan: A házak különálló instanciákban működnek. A játékvilágban látogatható kapuk és
> bejáratok vezetnek hozzájuk. A közös lakónegyedek és NPC-háztartások ötletét megtarthatjátok a világ felépítéséhez. A ház
> homlokzata, neve és címere a külvilágban is megjelenhet. Ne alakítsátok át a rendszert kizárólag közös utcás, fizikai házakká.
> 3. Mesterségek – Elfogadom, hogy mind a nyolc mesterség már az ingyenes Vándorkamrában gyakorolható legyen. Minden mesterségnek
> legyen saját, interaktív munkaállomása. A két mesterfokra fejlesztett mesterség kapjon fejlettebb és személyre szabható műhelyt.
> A többi mesterség is teljes értékűen használható maradjon. A városi műhely ugyanazokat az alapfunkciókat biztosítsa. A
> munkaállomások négy állapotát elfogadom: tétlen, dolgozik, kész, hideg.
> 4. Építkezés – Elfogadom: 32 px-es alap rács. Finom pixeleltolás. Forgatás és tükrözés. Rétegezett dekoráció. Festés, fény és
> napszak. Kert. Interaktív bútorok. Megosztható építési sablonok. 50 lépéses visszavonás. A ház mérete maradjon előre meghatározott
> kategóriákhoz kötve. A belső elrendezésen belül viszont legyen komoly szabadság.
> 5. Grafikai tartalom – A 200 bútor és 5 regionális építőkészlet jó cél a teljes induló tartalomhoz. Előtte készítsetek egy 30–40
> bútoros mintacsomagot, egy teljes házzal, mind a nyolc mesterség munkaállomásával és egy kerttel. Ezt validáljuk PixelLab MCP és
> Godot segítségével, mielőtt nagyobb mennyiségű asset készül.
> 6. Közösség – A céhház maradjon különálló rendszer a személyes otthontól. A közös építés, céhes rangsorok, vendégjogosultságok és
> trófeatermek ötleteit tartsátok meg a T7 tervezéshez is.
> 7. Unique tárgyak – A Unique tárgyak házban történő kiállítása továbbra is nyitott kérdés. Egyelőre ne kezeljétek elfogadott
> döntésként.”

**A CD módosítása (2026-11-30, a koordinátoron keresztül):** **fiókonként 1 ház legyen, ne karakterenként.** Ez felülírja az
1. pont „Karakterenként egyetlen főotthon lehet” mondatát. Következmények, amelyeket a dokumentum végig alkalmaz:
az ingyenes Vándorkamra is fiókonként jár; a fiók minden karaktere beléphet a házba és használhatja a munkaállomásokat; a
fejlett műhely a **fiók** mesterfokaihoz igazodik (D-040: fiókonként legfeljebb 3); a D-040-nel való ütközés megszűnt.

**A CD döntése a nyitott kérdésekről (2026-11-30, szó szerint; GDD D-045):** „Q-017 – a Unique tárgyak kiállítása a házban: … ki
lehessen a szellemváltozatot, a tényleg közben nálad maradhat / Q-018 – fiókonként összesen 1 ház, vagy szerverenként 1?
szerverenként / lakótárs – ne legyen lakótárs”. Vagyis: a Unique **szellemváltozata** kiállítható, a valódi tárgy a hordozónál
marad (6.); **realmenként 1 ház** (2.5); **nincs lakótárs** (2.5). (D-045 szerint frissítve, 2026-11-30)

**A CD eredeti kérése (2026-11-30), amelyből a T7 indult:** „a saját házakat hogy lehetne a legjobban megoldani? a saját
mesterségeket mindig lehessen a saját házban is művelni és legyen is látványa, saját házat is minél jobban lehessen szerkeszteni”.
Ebből lett a három követelmény: **(K1)** minden mesterség művelhető a saját házban, **(K2)** látványosan, **(K3)** a ház a lehető
legszabadabban szerkeszthető.

## 0. Összesítő: döntés, javaslat, nyitott kérdés

| Téma | [D] Végleges (D-044, ha nincs más jelölve) | [J] Javaslat | [NY] Nyitott | Fejezet |
|---|---|---|---|---|
| Elhelyezés | A ház **különálló instance**; a világban látogatható **kapuk és bejáratok** vezetnek hozzá; a **homlokzat, a név és a címer** kívül is megjelenhet; nem lesz kizárólag közös utcás, fizikai házrendszer | lakónegyedek mint kapuhelyek és hangulat, NPC-háztartásokkal; néző szerinti homlokzat-helyek; Vándorkamra-ajtó minden fogadóban | – | 2.1–2.4 |
| Tulajdon | **Fiókonként 1 ház**; a fiók minden karaktere belép és használja a munkaállomásokat; **realmenként 1 ház, nincs lakótárs** [D · D-045] (D-045 szerint frissítve, 2026-11-30) | minden saját karakter tulajdonosi joggal; a név és a címer a házé, mellette opcionális képviselő karakter; csak a kijelölt karakterek trófeái látszanak; a házban nincs harc | – | 2.5 |
| Fokozatok | **Vándorkamra → Kunyhó → Ház → Udvarház**; az ingyenes Vándorkamra (fiókonként); előre meghatározott **méretkategóriák** | belső méretek, keretek, modulok a fokozaton belül, kaláka, megszerzés | – | 3.1–3.3 |
| Fenntartás | elmaradása **nem okoz adósságot és tárgyvesztést**; **elhanyagolt** és **alvó** állapot | 2 és 8 hét; „az alvó ház sosem rosszabb a Vándorkamránál”; összegek 60/300/600 | a fenntartás összegei (10/5.) | 3.4–3.5 |
| Mesterség otthon | **mind a 8 mesterség a Vándorkamrában**; mindegyiknek **saját interaktív munkaállomása**; a **városi műhely azonos alapfunkciót** ad; **4 állapot**: tétlen, dolgozik, kész, hideg | állapot-kiváltók, kompakt Vándorkamra-állomások, gyűjtő mesterségek otthon, hozamplafon | hordozható szerszámzat és padbér (10/6.); saját házbónusz (10/7., javaslat: nincs) | 4.1–4.3, 4.5–4.7 |
| Fejlett műhely | a **mesterfokú mesterség fejlettebb, személyre szabható műhelyt** kap, a többi teljes értékű marad; a fiókszintű ház miatt a fiók mesterfokaihoz igazodik, **legfeljebb 3** (D-040 + D-044) | mesterségenként egy műhely, műhelygazda-karakter, variánsok, díszítés, mesterjel, bővülő látvány; gazdasági előny nélkül | a fejlett műhely pontos tartalma (10/4.) | 4.4 |
| Szerkesztés | **32 px-es rács, finom pixeleltolás, forgatás és tükrözés, rétegezett dekoráció, festés, fény és napszak, kert, interaktív bútorok, megosztható sablonok, 50 lépéses visszavonás**; a méret kategóriához kötött, a belső elrendezés szabad | ±16 px alapérték (a tartomány adat), 8 réteg, szabad belső falak a kategória keretén belül, szerveroldali vázlat egy tranzakciós mentéssel, látogatói mód | a „forgatás” értelmezése: 90°-os, előre rajzolt irányok (10/9.) | 5.1–5.6 |
| Grafika | cél: **200 bútor és 5 regionális építőkészlet**; előtte **mintacsomag**: 30–40 bútor, 1 teljes ház, mind a 8 munkaállomás, 1 kert, PixelLab MCP + Godot validálással | a mintacsomag tételes listája, sorrendje és elfogadási feltételei; gyártás a PixelLab-előfizetés után | bolti díszítő témák aránya (10/8.) | 5.7–5.8 |
| Trófeák | a Unique **szellemváltozata** kiállítható, a valódi tárgy a hordozónál marad [D · D-045] (D-045 szerint frissítve, 2026-11-30) | karakterhez kötött trófeák a fiók házában, karakterfalakon; a szellemváltozat sorsa a Unique visszatérésekor; egységes elnevezés | – | 6. |
| Céhház | a céhház a személyes otthontól **különálló rendszer** | közös építés, céhes rangsorok, vendégjogosultságok, trófeatermek; instance kapukkal a Céhsoron | céhméret és versengés (10/10.) | 7. |
| Közösség | [D · D-035] nincs céhháború és PvP-zóna | csapat, céh, barátok, chat, hírnév, versengés harc nélkül | – | 8. |

## 1. Alapelvek

| # | Elv | Mit jelent | Jelölés |
|---|---|---|---|
| H-1 | **Otthon, nem kötelesség** | Ami a házban gazdaságilag számít (recept, minőség), az a városban is elérhető ugyanazon az értéken. A ház kényelem, látvány és identitás | [D · D-023]; a városi műhely azonos alapfunkciója [D] |
| H-2 | **Látszik a munka** (K2, pillér 8) | a munkaállomások élnek (4 állapot), a mesterfokú műhely fejlettebb, a homlokzat, a név és a címer kívül is látszik | [D] |
| H-3 | **Szabad, de reális szerkesztés** (K3) | rács + finom eltolás, kötött méretkategóriák, a belső elrendezés szabad; pixel-perfect (D-009) | [D] |
| H-4 | **Nincs fizetős erő** | a ház, a méret, a funkció és a munkaállomás nem vásárolható pénzért; több karakterhely nem ad több házat | [D · D-033, D-040] + fiókonként 1 ház [D] |
| H-5 | **A fenntartás nyelő, nem büntetés** | elmaradás esetén nincs adósság és tárgyvesztés | [D] |
| H-6 | **Kevés és sok játékos** | instance-ok: nincs telekhiány és nincs üres utca; a lakónegyed NPC-háztartásokkal mindig élő | [D] instance; [J] negyedek |
| H-7 | **Gyárthatóság** | moduláris készletek, PixelLab-eszközök, adatvezérelt bútor- és állomásdefiníciók; **előbb mintacsomag, utána tömeggyártás** | [D] mintacsomag; [J] a többi |

**Lore-keret [J]:** minden ház szíve a **tűzhelyláng**, amelyet a lámpásőrzők a legközelebbi szent lángról gyújtanak meg a
„házszentelés” kis szertartásán. A kötött vándor ezzel nem köti magát a házhoz: az újraéledés helye és a stílusváltás (D-028) marad a
mécseseknél. A ház a Három Erő kicsiben: a Láng a tűzhely és a kohó, a Fonat a kert és a gombapince, a Dér a pince, a jégverem és a
kőfal. A berendezés így a világ nyelvén beszél.

## 2. Saját ház – elhelyezés

### 2.1 A fő modell: instance-olt ház kapukkal [D]

- **[D]** A ház **különálló instance** (TECH 3.1, 3.5; D-034). A telek, az udvar, a kert és a belső tér a ház példányában van;
  nincs telekhiány, és nincs üres utca.
- **[D]** A játékvilágban **látogatható kapuk és bejáratok** vezetnek a házakhoz.
- **[D]** A ház **homlokzata, neve és címere a külvilágban is megjelenhet**.
- **[D]** A rendszer **nem** alakul át kizárólag közös utcás, fizikai házakká: a ház maga nem a világzónában áll.
- **[D]** A közös lakónegyedek és az NPC-háztartások **világépítő elemként** megmaradnak.
- **[J]** A ház instance-a két részből áll: **udvar** (előkert, kert, a ház külseje a homlokzattal) és **belső tér** (szintek, 3.1).
  A világban látható homlokzat ugyanaz a homlokzat, amely az udvarban áll: a tulajdonos a házában szerkeszti, a világ ezt mutatja.
- **[J]** **A házból mindig oda lépsz ki, ahol beléptél.** A ház tehát nem teleport, és nem kerüli meg az utazás díját (T2 5.3).
- **[J]** **A házban és a céhházban nincs harc:** nincs sebzés, párbaj és lény-AI (TECH 9.1.1). A ház menedék és műhely, nem aréna.

### 2.2 Kapuk és bejáratok a világban [J]

| Bejárat | Hol | Kit visz hová | Megjegyzés |
|---|---|---|---|
| **Kamraajtó** | minden város és nagyobb falu fogadójában | a belépőt a **saját** házába (bármely fokozat) | a Vándorkamra itt kezdődik, ezért minden fogadóból elérhető (3.1) |
| **Negyedkapu** | a lakónegyed bejáratánál (2.3) | kereső: ház neve, tulajdonos-karakter, céh, barát; a barát- és céhlistáról közvetlenül is | a látogatás fő helye |
| **Homlokzat-hely** | a lakónegyed utcáján, fix ajtókkal | a homlokzat házába, jogosultság szerint | lásd lent: néző szerinti megjelenítés |
| **Címerfal** | a negyedkapu mellett | a felsorolt házakba | a **Házak tablója** (8.5) és a „Nyitott kapuk” napi listája |
| **Céhsor-kapu** | Mécsvár és Révhaza | céhházak (7.) | a céhház külön rendszer [D] |

**Homlokzat-helyek (néző szerinti megjelenítés) [J]:** a lakónegyed utcáján fix számú ajtós „házhely” áll (javaslat: 8–12 /
negyed). A helyek egy része **állandó NPC-háztartás**. A többi hely azt mutatja, amit az adott néző kliense kap a szervertől, ebben
a sorrendben: (1) a néző **saját háza** (mindig ugyanazon a helyen, ha ebben a negyedben van), (2) barátok és céhtársak házai,
(3) a Házak tablójának legjobbjai, (4) véletlen nyitott házak. A hely a homlokzatot, a nevet, a címert, a cégért és az ablakfényt
mutatja; az ajtón át a ház instance-ába lehet belépni. A ház tehát **nem áll** a világban: a hely csak a kapuja és a kirakata. A helyek lenyomata és ütközője rögzített zónaadat,
minden nézőnél azonos; csak a kép változik (technika: TECH 9.1.4–9.1.5, homlokzat-kártya). Ez a sorrend a World Designer válasza
a TECH 9.1.5 és 9.9/4. kérdésére [J].

**Tartalék [J]:** ha a néző szerinti megjelenítés az M-fázisban drága, a negyed csak **negyedkaput** és **címerfalat** kap (név,
címer, kis homlokzat-kép a listában); a homlokzat-helyeken ilyenkor NPC-házak állnak.

### 2.3 A lakónegyedek mint világépítő elem [J]

A negyed a város része (zóna vagy zónarész, csatornákkal, TECH 3.3), nem saját instance. Szerepe: **kapuk és bejáratok helye,
homlokzatok kirakata, hangulat**. Az indulásnál 5 negyed (a D-041 öt régiója szerint), mindegyik a régió építőkészletével.

| Negyed [J] | Város / régió | Építészet (homlokzat-készlet) | NPC-háztartások, hangulat |
|---|---|---|---|
| **Mohaporta** | Lámpásvölgy széle, Mohaszél | gerendaváz, szalmatető, mohos kő (a meglévő `village` stílus) | kertész, mosónő, gyerekek; patak, lámpások, erdőszél |
| **Lámpássor** | Mécsvár, Kalászföld | vakolt fal, piros cseréptető, lámpáskarok | lámpagyújtogató, pékség; városi nyüzsgés, a Nagy Láng fénye |
| **Hullámsor** | Révhaza, Révpart | kő és kötél, kék-fehér ablakkeret, móló | hálófoltozó, matrózanya; sirályok, kikötő |
| **Cölöpkert** | Fonókert, Sóhajláp | cölöpház, nádtető, függőhidak, világító moha | gombaszedő, csónakos; köd, lassú víz |
| **Parázsudvar** | Üllőkő, Hamuhegység | fekete kő, kovácsoltvas, hőforrás | inaskovács, fürdősné; izzás, hamu, kalapácsszó |

- A választott negyed csak **a kapu helye és a homlokzat stílusa**; funkcióban a negyedek egyformák. A homlokzat-készlet a
  negyedtől független is lehet (a Mohaporta-negyedben is állhat cölöpházas homlokzat), ha a játékos megszerezte a készletet.
- Költözés (a kapu áthelyezése másik negyedbe): az első ingyenes, utána díj (nyelő). A ház instance-a és berendezése változatlan.
- Az NPC-háztartások kis küldetéseket, kertészkedési tippeket és pletykát adnak; a Vándorkamra-ajtó és az első tűzhely küldetése
  (3.1) is innen indulhat.

### 2.4 Látogatás és jogosultság [J]

| Elem | Szabály (javaslat) |
|---|---|
| Belépés | negyedkapu (kereső), homlokzat-hely, barát- és céhlista (utazás a negyedkapuig a szokásos mécses-díjjal) |
| Jogosultsági szintek | **zárt / barátok / céh / nyitott**, a belső tér, a műhely és a kert külön állítható. A **tárolóhoz vendég soha** nem fér hozzá; a műhelyben a vendég a saját alapanyagával és tudásával dolgozik (TECH 9.1.3) |
| Saját karakterek | a fiók minden karaktere **tulajdonosi joggal** lép be (2.5) |
| Céh-jogosultság | a fiókszintű ház miatt: a tulajdonos kiválasztja, **melyik saját karakterének céhére** vonatkozik (alapértelmezés: mindegyikére) |
| Offline látogatás | a ház a tulajdonos távollétében is látogatható (az instance adatbázisból töltődik, TECH 3.5) |
| „Nyitott kapuk” | a mécsesi hirdetőtáblán és a címerfalon napi lista a nyitott házakról |
| Lámpás a kapuban | a látogató egy kis lámpást gyújthat a ház homlokzata előtt (heti egy házanként és fiókonként): ez a „tetszik”, a Házak tablójára kerül (8.5) |
| Vendégkönyv | a látogató egy sort írhat (moderálható, a tulajdonos törölheti) |
| Látogatói létszám | házanként 40 fő (házibuli), a céhházban 80 (mérés után) |

### 2.5 Tulajdon: fiókonként egy ház [D]

- **[D] Fiókonként egy ház** (a CD módosítása, 2026-11-30; felülírja a „karakterenként egyetlen főotthon” mondatot). Az ingyenes
  Vándorkamra is fiókonként jár, és ugyanennek a háznak az első fokozata.
- **[D]** A fiók **minden karaktere beléphet** a házba, és **használhatja a munkaállomásokat**.
- **[D · D-040]** A fizetős karakterhely nem ad gazdasági vagy fejlődési előnyt: több karakter **nem** jelent több házat, műhelyt,
  kertet vagy termelőhelyet. A D-040-nel való korábbi ütközés (karakterenkénti ház) ezzel **megszűnt**.
- **[D · D-045] Realmenként (szerverenként) egy ház** (D-045 szerint frissítve, 2026-11-30). A realm saját gazdasággal,
  Unique-kal és Mesterpecséttel él (TECH 3.1, D-040), és egy realm karaktere nem léphet be egy másik realm zónáiba. Ha a fióknak két
  realmon vannak karakterei, mindkét realmon egy-egy háza lehet. Kulcs: `UNIQUE (realm_id, account_id)` (TECH 9.2.1).
- **[J] Jogok a saját karakterek között:** minden saját karakter tulajdonosi jogú (szerkesztés, fenntartás, tároló, munkaállomás).
  Külön „ki mit szerkeszthet” beállítás nincs, mert ugyanaz a játékos.
- **[J] Név és címer: a házé, azaz fiókszintű.** A ház nevét és címerét a tulajdonos választja; a címer adatelemekből áll
  (mező, címerkép, 2 szín a palettáról, feltöltött kép nincs, TECH 9.1.5), és nem azonos egyik karakter címével sem. A homlokzaton
  a ház neve és címere látszik, mellette **opcionálisan egy képviselő karakter** neve és krónikajele. A homlokzat **soha nem
  listázza a fiók összes karakterét**, és nem árulja el, melyik fiókhoz tartozik a ház. Így megmarad a 8.3 szabálya: a játékos
  dönti el, kiderül-e, melyik karakterével játszik.
- **[J] Karakterfalak, csak kijelölt karakterekkel:** a trófeák, a címek és a krónikalapok **karakterhez kötöttek** (6.). A
  tulajdonos **kijelöli**, mely saját karakterei jelenhetnek meg a házban (alapértelmezés: csak a képviselő karakter). A vendég
  csak a kijelölt karakterek falait és trófeáit látja; a többi karakter fala csak a fiók saját karaktereinek látszik.
- **[J] Mesterjel a házban:** a fejlett műhelyen a **műhelygazda** karakter mesterjele látszik (4.4).
- **[D · D-045] Nincs lakótárs** (D-045 szerint frissítve, 2026-11-30): két fiók nem költözhet egy házba; a ház egyetlen fióké.
  A korábbi „közös otthon” javaslat elvetve (2.6).

### 2.6 A korábbi változatok (történeti kontextus)

A döntés előtti javaslatok, hogy követhető legyen, mi lett belőlük. Egyik sem érvényes a fenti formában.

| Korábbi javaslat | Mi volt | Állapot |
|---|---|---|
| E-A: teljes instance | a ház egy ajtó a városban, belépéskor saját instance | **Átalakítva → 2.1 [D]:** ez lett az alap, kapukkal, bejáratokkal és kívül látható homlokzattal kiegészítve |
| E-B: nyílt világú telkek | a házak egy valódi zónában, véges telken | **Elvetve:** telekhiány, szellemváros; a CD kizárta („ne alakítsátok át … fizikai házakká”) |
| E-C: hibrid – közös utca + instance-belső | régiónként egy lakónegyed-zóna, a homlokzat és az előkert az utcán állt, csak a belső volt instance | **Átalakítva → 2.2–2.3 [J]:** a negyed megmaradt világépítő elemnek (kapu, homlokzat-helyek, hangulat), de a ház nem áll az utcán; az előkert és a kert az instance része |
| 16 telkes negyed-példány | a lakónegyed csatornaszerű példányokra oszlott, példányonként 16 telekkel és NPC-háztartással a „Kiadó” telkeken | **Elvetve:** telek és negyed-példány nincs; helyette néző szerinti homlokzat-helyek (2.2) |
| Fiókszintű ház (T7 1. változat) | fiókonként és realmenként 1 ház, karakterszobákkal | **Visszatért → 2.5 [D]:** a CD végül ezt választotta; a realmenkénti értelmezés is [D · D-045] (D-045 szerint frissítve, 2026-11-30) |
| Közös otthon (lakótárs, T7 3. változat) | két fiók egy házban, a lakótárs saját háza alvó (a TECH 9.8/23. szerint `parked`, „fiókonként egy aktív lakhely”) | **Elvetve (D-045):** „ne legyen lakótárs” (D-045 szerint frissítve, 2026-11-30) |
| Karakterenkénti főotthon (D-044 első szövege) | karakterenként egyetlen főotthon, a D-040 miatt ellensúllyal | **Felülírva:** a CD módosítása szerint fiókonként 1 ház |
| Átalakítható munkapad | egyetlen pad, amely mind az 5 készítő mesterséget kezeli, állapotváltással | **Elvetve:** a D-044 szerint minden mesterségnek saját munkaállomása van |

## 3. Méretek és fejlesztés

### 3.1 Fokozatok

**[D]** A fejlődési sor: **Vándorkamra → Kunyhó → Ház → Udvarház**. A Vándorkamra **ingyenes** (fiókonként). A ház **előre
meghatározott méretkategóriák** között fejleszthető; a kategórián belül a belső elrendezés szabad (5.3).

**[J]** A szoba-modul **7×6 cella** (32 px-es rács), mert a PixelLab `create_room` is ilyen szobát ad (5.7). Az alábbi méretek és
keretek javaslatok.

| Fokozat [D] | Belső alapterület [J] | Szintek [J] | Udvar és kert az instance-ban [J] | Berendezési keret [J] | Munkaállomások | Fenntartás / hét | Megszerzés [J] |
|---|---|---|---|---|---|---|---|
| **0. Vándorkamra** | 1 szoba (7×6) | – | nincs; ablakpárkányos virágláda | 60 tárgy | [D] **mind a 8 alapállomás** (kompakt változat, 4.3); [J] a mesterfokú mesterségek „mestersarka” (4.4) | **[D] ingyenes** | „Az első tűzhely” kis küldetés a kezdő régióban; bejárat: a kamraajtó minden fogadóban |
| **1. Kunyhó** | 2 szoba (≈ 14×6), plusz szoba modullal | földszint | udvar 10×8, kis kert | 200 | 8 alapállomás + legfeljebb 3 fejlett műhely (4.4) | [J] 60 (T2: 120, 3.5) | építési díj 2 000 + építőanyag |
| **2. Ház** | 4–5 szoba (≈ 21×12) | + pince **vagy** padlás | udvar 14×10, kert 8×6 | 450 | + műhelyszárny | [J] 300 | +6 000 + építőanyag |
| **3. Udvarház** | 8–10 szoba (≈ 28×18) | + emelet + pince | udvar 20×14, kert 12×8 | 900 | + második szárny | [J] 600 | +12 000 + építőanyag |

- **[D · D-037]** **Nincs Vándorrang- vagy szintkapu.** [J] A fokozatot arany és építőanyag nyitja, plusz egy-egy rövid,
  egyedül is teljesíthető „építési” küldetés (a házszentelés, az ácsmesterrel való alku).
- **[D · D-033]** **A bolt nem ad** házat, fokozatot, modult, munkaállomást, tárolót vagy berendezési keretet (T2 6.3).
- **[J] Az építőanyag máshonnan is beszerezhető:** kőtömb, gerenda, deszka, cserép és textil játékostól vagy drágábban az ácsmester
  NPC-től (D-023). Így az építkezés tartós kereslet a Bányásznak, az Erdésznek, a Fafaragónak és a Szabónak (T2 4.7).
- **[J] Visszalépés nincs, csak alvás:** a fokozatot nem lehet elveszíteni (3.4).

### 3.2 Modulok a fokozat keretén belül [J]

A modul a fokozat méretkategóriáján **belül** marad: a belső alapterületet a fokozat kerete adja, a modul csak kitölti.

| Modul | Legkisebb fokozat | Mit ad | Költség (javaslat) |
|---|---|---|---|
| Plusz szoba (7×6) | Kunyhó | alapterület a fokozat keretéig | 800 + 40 deszka + 20 kőtömb |
| Pince | Ház | sötét, hűvös szint: gombapince, jégverem, kőfal-telér (4.6) | 2 500 + 60 kőtömb |
| Padlás | Ház | szárítópadlás, tároló-sarok, hálósarok | 1 500 + 60 deszka |
| Emelet | Udvarház | második szint, lépcsővel (a helye szabad) | 4 000 + gerenda, cserép |
| Műhelyszárny | Ház | nagyobb, elkülönített műhelytér (a fejlett műhelyek teljes kiépítéséhez) + kémény | 2 000 + vasalás (Kovács) + deszka |
| Kert-bővítés | Kunyhó | +4×4 ágyás-cella | 600 + kerítéselem |
| Méhes, halastó, üvegház, szénboksa | Ház | gyűjtő- és hobbimodul (4.6) | 1 000–3 000 + anyag |
| Házi stand | Kunyhó | árusítás az udvarból (T2 5.8); beleszámít a fiókonkénti 2 standba | 500 |
| Trófeaterem | Ház | külön fali- és talapzat-keret (+60) a 6. fejezethez | 2 000 |

### 3.3 Kaláka: közös építés [J]

Az építőanyagot **más játékosok is behordhatják**. Ha egy fokozatot vagy modult legalább 3 másik fiók anyaga segített felépíteni, a
ház **kalákakövet** kap a segítők nevével (kozmetika, a kertbe tehető). Ez nem olcsóbb és nem gyorsabb, csak közösebb (D-023: előny,
nem feltétel). Az építés azonnali, ha az anyag megvan: valós idejű várakozás nincs. (A CD 6. pontja a közös építés ötletét a
céhházhoz is megtartja, 7.)

### 3.4 Fenntartás és elhanyagolás

**[D]** A fenntartás elmaradása **nem okoz adósságot és tárgyvesztést**. Az **elhanyagolt** és az **alvó** állapot elfogadott.
**[J]** Az időtartamok, a következmények és az újraélesztés módja:

| Állapot | Mikor [J] | Mi történik [J] | Mi NEM történik [D] |
|---|---|---|---|
| Aktív | a fenntartás fizetve (előre legfeljebb 12 hétre a **házpénztárba**) | minden működik | – |
| Elhanyagolt | 2 hét elmaradás (T2 5.3) | a kert és a termelőmodulok nem teremnek; a homlokzaton „elhanyagolt” állapot (gaz, lehullott cégér); bővíteni nem lehet. **A munkaállomások működnek**, de használaton kívül „hideg” állapotban állnak, és használatkor felizzanak (4.3). A szerszámzat-bónusz: ha a szerszámzat hordozható (4.2, [J]), az elhanyagolt házban is **ugyanannyi**, mert a bónusz a szerszámzaté, nem a házé; különben a ház gazdasági előnyt adna (D-023). **[NY]** → 10/6. | nincs adósság, nem vész el bútor, tárgy, trófea, fokozat; a ház belülről használható |
| Alvó | 8 hét elmaradás | a homlokzat „lakatlan, de gondozott” állapotot mutat, és kikerül a látogatói listákról; vendég nem léphet be. **A fiók karakterei beléphetnek, és a ház legalább Vándorkamra-szinten működik:** mind a 8 alapállomás használható, a tároló és a bútor elérhető | **nincs felhalmozott adósság**; az újraélesztés egyhetes díj, a ház pontosan úgy ébred, ahogy elaludt |

**Szabály [J]: az alvó ház sosem rosszabb a Vándorkamránál.** A D-044 szerint mind a 8 mesterség gyakorolható az ingyenes
Vándorkamrában, ezért a fizetős fokozat elmaradt fenntartása sem veheti el ezt a minimumot.

(A Unique elhanyagolt vagy alvó házban: a házban csak a **szellemváltozata** állhat, a valódi tárgy a hordozónál van [D · D-045],
ezért a fenntartási állapot az ereklyét nem érinti; a szellemváltozat a többi trófeához hasonlóan a helyén marad, 6. – D-045 szerint
frissítve, 2026-11-30.)

### 3.5 Jelzés a T2 számaihoz [J]

A T2 kunyhó-fenntartása (120 arany/hét) a III. sávú referencia-játékos heti bevételének (≈ 600) kb. 20%-a, egy II. sávú alkalmi
játékosénak viszont 50% fölött van. Javaslat: **Vándorkamra 0 [D], Kunyhó 60, Ház 300, Udvarház 600 [J]**, és QA-szabály: a kunyhó
fenntartása a II. sávú alkalmi játékos heti bevételének legfeljebb 25%-a. A T2 5.3 és 8. pontja a 120-at [J]-ként jelöli, ide
hivatkozva (9. pont). A fiókszintű ház miatt a fenntartás fiókonként egyszer fizetendő.

## 4. Mesterség a házban (K1, K2)

### 4.1 Garancia: minden mesterség, minden fokozatban [D]

- **[D]** **Mind a 8 mesterség** (Bányász, Erdész, Füvesember, Kovács, Fafaragó, Szabó, Alkimista, Ékszerész) gyakorolható **már
  az ingyenes Vándorkamrában**.
- **[D]** **Minden mesterségnek saját, interaktív munkaállomása** van (alapállomás, 4.3). Az átalakítható munkapad ötlete ezzel
  elvetve (2.6).
- **[D]** A **mesterfokú mesterség fejlettebb és személyre szabható műhelyt** kap (4.4), **a többi mesterség teljes értékűen
  használható marad**: az alapállomáson minden recept, minden minőség és a kísérletezés elérhető.
- **[J]** A gyűjtő mesterségek otthon feldolgozást és kis termelőmodulokat kapnak (4.5–4.6); a ritka alapanyag a világban marad (pillér 2).

### 4.2 Városi műhely, házi műhely, céhház-műhely

**[D]** A városi műhely **ugyanazokat az alapfunkciókat** biztosítja, mint a házi. **[D · D-023]** A ház nem lehet gazdasági feltétel.
Technikailag a városi, a házi és a céhházi állomást egy közös `CraftingService` szolgálja ki, paritásteszttel (TECH 9.4.2) [J].

| Funkció | Városi műhely (Céhszövetség-csarnok) | Saját házi műhely | Céhház-műhely | Jelölés |
|---|---|---|---|---|
| Receptek, kísérletezés, minden minőségi fok | mind | mind | mind | [D] |
| Mind a 8 mesterség munkaállomása, 4 állapottal | ✅ | ✅ | ✅ | [D] |
| Szerszámzat-bónusz (0/5/10, T2 4.5) | ✅ a saját szerszámzattal, **padbérrel** (kis óradíj, nyelő) | ✅ padbér nélkül | ✅ | **[J]**, **[NY]** → 10/6. |
| Céh-bónusz (+3, ha ≥ 3 különböző ágcsúcs, T2 4.3.4) | – | – | ✅ (T2 javaslata) | [J] (T2) |
| Tárolóhoz közvetlen hozzáférés | bank | házi tároló (a fiók bankja, 4.7) | céhbank (jogosultsággal) | [J] |
| Megrendeléstábla | ✅ | ✅ postaláda | ✅ | [J] |
| Látvány, fejlett műhely, kiállítás, hírnév | – | ✅ (4.4, 4.7, 6.) | ✅ | [D] fejlett műhely; [J] a többi |

**[J] Hordozható szerszámzat.** A T2 4.5 minőségképletében a „műhely (0/5/10)” tag a **műhely-szerszámzatból** jön, és a T2 szövege
a házhoz és a céhházhoz köti. Ha ez így maradna, a ház gazdaságilag kötelező lenne, és a városi műhely nem adná „ugyanazokat az
alapfunkciókat”. Javaslat: **a szerszámzat hordozható tárgy**, amely bármely padra felszerelhető; a városban kis padbér a nyelő. A
házi műhely előnye így a **kényelem, a látvány és a büszkeség**, nem a jobb termék. A padbér és a házfenntartás egy rendszeresen otthon
dolgozó játékosnál nagyjából kiegyenlíti egymást. **[NY]** → 10/6.

### 4.3 Munkaállomások: alapállomás és a négy állapot

**[D] Négy állapot minden állomáson:** **tétlen**, **dolgozik**, **kész**, **hideg**. A megjelenés és a kiváltók [J]; az állapot
időbélyegekből számolódik, futó időzítő nélkül, így a ház offline is „halad” (TECH 9.4.1):

| Állapot [D] | Megjelenés [J] | Kiváltó [J] |
|---|---|---|
| **Tétlen** | lassú ambient hurok: parázs, csöpögés, ringó fonal | az állomás használható, senki nem dolgozik rajta |
| **Dolgozik** | teljes animáció, részecske, fény, hang; a karakter munka-animációja | egy karakter éppen gyárt vagy feldolgoz rajta |
| **Kész** | rövid záróeffekt, a termék az állomáson marad, amíg el nem veszik (kard gőzölög a vályúban, fiola világít) | a gyártás véget ért, a termék nincs elvéve |
| **Hideg** | statikus, szürkébb, fény és részecske nélkül | 14 napja nem használták, **vagy** a ház elhanyagolt/alvó és senki nem dolgozik rajta. **Használatkor azonnal felizzik** (rövid átmenet): a hideg állapot csak látvány, funkciót nem vesz el |

**Alapállomások [D: létezésük; J: kinézet és méret].** Minden fokozatban megvannak. A Vándorkamrában a **kompakt változat** áll, hogy
mind a 8 elférjen egy 7×6-os szobában ágy, láda és asztal mellett (ezt a mintacsomag ellenőrzi, 5.8, P-6). Ha a 2×1-es
kompakt változatokkal nem fér el kényelmesen, a 2×1-esek 1×1-es változatot kapnak (WD + AD). A Vándorkamra kerete ezért legalább
8 állomás-helyet ad.

| Mesterség | Alapállomás (kompakt lenyomat, cella) [J] | Dolgozik (animáció) [J] | Részecske, fény, hang [J] |
|---|---|---|---|
| **Kovács** | kamra-kovácstűzhely üllővel (2×1) | a tűz fellobban, a vas izzik, kalapácsütés | szikra minden ütésre, narancs pulzáló fény; kalapácsritmus |
| **Fafaragó** | gyalupad (2×1) | a gyalu siklik | forgács hull és megmarad a padlón (eltakarítható dísz), porszem a fénycsíkban |
| **Szabó** | varróasztal kis szövőkerettel (2×1) | a tű és a vetélő jár, a szövet nő | fonalpihe, gyertyafény; a keret kattogása |
| **Alkimista** | lepárló üsttel (1×1, magas sprite) | buborékol, színes gőz száll, a csőben csöpög | a folyadék színe a recepté, lágy színes fény, bugyogás |
| **Ékszerész** | ékszerészasztal nagyítóval és kis csiszolókoronggal (1×1) | a korong forog, a kő csillan | szikra, fehér fókuszlámpa |
| **Füvesember** | ültetőasztal cserepekkel (1×1) | ültetés, öntözés, válogatás | harmat, pillangó, földszag-részecske |
| **Erdész** | hasítótönk faszárító állvánnyal (1×1) | fahasítás, kéregfosztás | forgács, gyantacsepp |
| **Bányász** | ércválogató asztal mosótállal (2×1) | érc mosása és válogatása | víz csobog, csillanó ércszemcse |

Nagyobb fokozatban az alapállomás teljes méretű változata is választható (pl. kovácstűz fújtatóval 2×2, szövőszék 2×1,
facsemete-liget, mosóvályú); a funkció ugyanaz.

**Hobbik** (T2 4.1, korlát nélkül) [J]: konyha kemencével (égő/kialudt), halastó, hangszerek. Ugyanaz a rendszer, a négy állapottal.

**A karakter munka-animációja [J].** A karakter mindig az állomás **oldalán** áll vagy ül (a „munkahely-cellán”), ezért elég **egy
irány (oldalnézet) + tükrözés**. Öt alapmozdulat fedi le mind a 8 mesterséget: **kalapál** (Kovács, Bányász), **húz-tol** (gyalu,
fűrész, vetélő), **ülő kézimunka** (varrás, csiszolás, vésés), **kever-önt** (Alkimista, konyha), **térdel-kapál** (kert, liget).
Az eszköz külön paper-doll réteg (T4 1.2), így az öt mozdulat 6–8 kockával, testalkatonként kb. 40 képkocka. (A D-036 8 irányú
karaktere ezt nem érinti: a munkahely-cella rögzíti a nézési irányt.)

### 4.4 A fejlett, személyre szabható műhely (mesterműhely)

**[D] (D-044, a CD módosításával és a D-040-nel együtt):**
- A **mesterfokra fejlesztett** mesterség **fejlettebb és személyre szabható műhelyt** kap; a többi mesterség teljes értékűen
  használható marad.
- A ház fiókszintű, ezért a fejlett műhely a **fiók mesterfokaihoz** igazodik. A fiókban legfeljebb **3 mesterfok** lehet (D-040,
  Mesterpecsét), így a házban **legfeljebb 3 fejlett műhely** állhat.

**[J] A szabályok részletei:**

| Kérdés | Javaslat [J] |
|---|---|
| Hány műhely? | **Mesterségenként egy.** Ha két saját karakter ugyanabban a mesterségben mesterfokú (két pecsétet használ), egy műhely áll, **mindkét ág kiegészítőjével**. Így a fejlett műhelyek száma = a fiók mesterfokú mesterségeinek száma (legfeljebb 3) |
| Kié a műhely? | Mindegyik saját karakteré (2.5). A **műhelygazda** az a saját karakter, akinek a mesterjele, a hírneve és a cégére a műhelyen és a homlokzaton látszik; a tulajdonos választja ki a mesterfokú karakterek közül |
| Ki dolgozhat rajta? | a fiók bármely karaktere és a jogosult vendég. Mesterfok nélkül alapállomásként működik: ugyanaz a recept, ugyanaz a minőség (nincs gazdasági különbség, lásd lent) |
| Mesterfok-változás | ha a pecsét másik mesterséghez kerül (T2 4.3.3: 30 nap + díj), a régi műhely **szunnyad**: a díszítése és a kiegészítői a bútorraktárba kerülnek, a helyén az alapállomás marad. Semmi nem vész el; a mesterfok visszatértével a műhely egy kattintással újraépül |
| Vándorkamrában | **mestersarok:** az alapállomás mester-kinézetet és 1–2 díszhelyet kap; a több elemből álló teljes műhely a Kunyhótól fér el (méretkategória) |

**[J] Mit jelent a „fejlettebb és személyre szabható”** (ez a 10/4. kérdés tartalma):

| Elem | Tartalom [J] |
|---|---|
| **Kiterjesztett műhely** | az alapállomás helyett több elemből álló műhely: fő elem + 2–4 kiegészítő, **szabadon elrendezhető** (pl. Kovács: nagy kovácstűz fújtatóval, üllő, edzővályú, köszörűkő, szerszámfal) |
| **Műhely-variánsok** | mesterségenként 3 stílusváltozat az 5 regionális építőkészletből (pl. mohaszéli gerendás, mécsvári vakolt, hamuhegységi kovácsoltvas) |
| **Díszítés** | foglalatok a műhelyen (szerszámfal, zászló, trófea-kampó, polc), anyag- és színváltozat a palettán belül (D-016), festés (5.4) |
| **Mesterjel** | a műhelygazda mesterjele (T2 4.3.3) a fő elemen, a cégéren és a homlokzaton |
| **Bővülő látvány** | **Mester** (mesterfok, 6–8. szint) → **Ágcsúcs** (9–10., ág-specifikus kiegészítő) → **Hírnév** (Nagymester/Ágmester, presztízs-dísz). Az alapállomás a korábbi „F1 Inas” szint; a korábbi négyfokozatú (F1–F4) munkaállomás-ötlet így alakult át: **F1 = alapállomás minden mesterségnek, F2–F4 = a fejlett műhely szintjei, csak a mesterfokú mesterségeknek** |
| **Munkadarab-állvány** | a műhelyben a legutóbbi mesterremek vagy mintadarab látszik (4.7) |

**[D · D-023, D-033] Korlátok – a fejlett műhely nem ad gazdasági előnyt:**
- **nincs** jobb minőség, gyorsabb gyártás, plusz hozam, kizárólagos recept vagy olcsóbb gyártás a fejlett műhelyen;
- a ház **nem** válik kötelezővé: ugyanez a recept és minőség az alapállomáson és a városi műhelyben is elérhető;
- a kiegészítők **csak játékból** szerezhetők (a Fafaragó Műhelyépítő ága készíti, drágábban az NPC-asztalos is, D-023), **soha nem a
  boltban**; így a Műhelyépítőnek sincs monopóliuma.

| Mesterség | Mester-kiegészítők (F2) [J] | Ágcsúcs-kiegészítő (F3) [J] | Hírnév-dísz (F4) [J] |
|---|---|---|---|
| **Kovács** | nagy kovácstűz fújtatóval (2×2), edzővályú (1×1), köszörűkő, szerszámfal | Fegyverkovács: fegyverállvány + edzőkemence · Páncélkovács: páncélbábu + szegecselőpad · Szerszám- és javítómester: javítópad | aranyveretes üllő, krónikazászló |
| **Fafaragó** | lábhajtós eszterga, faragóbak, deszkaállvány | Íjász-mester: íjhajlító sablon + íjfal · Botfaragó: botfaragó állvány, fókuszfa-csemete · Műhelyépítő: tervezőasztal makettekkel | faragott címer a kapu fölé |
| **Szabó** | nagy szövőszék, próbababa, festőkád, vég-állvány | Bőrvarga: cserzőkeret · Posztós: nagy szövőszék · Divatmester: kirakat-próbababák | hímzett céhzászló |
| **Alkimista** | keverőasztal, fiolapolc (fali), szárított növénykoszorúk | Gyógyszerész: világító fiolasor · Fegyverolaj-mester: olajprés · Festékmester: színes festékkádak | színváltó üvegkupola |
| **Ékszerész** | olvasztótégely, bársonyvitrin, nagy csiszolókorong | Gyűrűmíves: forgó gyűrűvitrin · Jegyvéső: vésőpad rúnafénnyel · Kőcsiszoló: kristálycsiszoló, katalizátor-tégely | kristálycsillár a műhely fölött |

**[J] Ami a látványon túl megy (szociális, nem gazdasági):** a **„Rendelj tőlem”** gomb a kiállított tárgyon (4.7); a Szerszám- és
javítómester **javítópadja**, ahol a látogató javítást kérhet (ugyanazon a díjon, mint a mesterember standjánál); a **házi inas**:
kozmetikai NPC, aki a műhelyben a tulajdonos távollétében „dolgozik” (animáció, nem termel; csak játékból szerezhető).

### 4.5 Gyűjtő mesterségek otthon [J]

A T2 szerint mesterfok csak az 5 készítő mesterségben van; a Bányász, az Erdész és a Füvesember gyűjtése korlátlan. Ezért a fejlett
műhely (4.4) rájuk nem vonatkozik. A látványuk a **házmodulokból** (kert, liget, pince, 4.6) és a **leletpolcból** jön: a karakter
legritkább érce, fája és növénye kiállítva (kozmetika). Az alapállomásuk (4.3) mindig teljes értékű.

**A ház tükrözi a mesterséget – a homlokzaton is [J]:**

| Jel | Példa |
|---|---|
| Cégér | a műhelygazda fő mesterségének jele, a keret a fejlett műhely szintjével nő (fa, vas, ág-embléma, aranyozott) |
| Kémény | Kovács: szikrás sötét füst · Alkimista: a legutóbbi főzet színes füstje · Fafaragó: vékony fehér füst |
| Udvar | Erdész: farakás · Bányász: érckupac · Szabó: száradó vásznak · Füvesember: kert |
| Ablakfény | a dolgozó állomás fénye kiszűrődik (narancs, zöld, fehér) |

### 4.6 Gyűjtőmodulok és a gazdasági egyensúly [J]

| Modul | Erő | Mesterség-feltétel | Hozam (javaslat) | Ami a világban marad |
|---|---|---|---|---|
| Kert, üvegház | Fonat + Láng | Füvesember (a mag sávja a szinthez kötött) | közönséges és közepes növények „kerti” változata, Rendes minőség | ritka gomba, spóra, szezonális vad növény |
| Gombapince | Fonat | Füvesember 4+ | gomba, kis mennyiségű spóra | a ritka spórák |
| Méhes | Láng + Fonat | Füvesember 3+ | viasz (gyertya), méz (főzés) | – |
| Facsemete-liget | Fonat | Erdész | gyanta, gyümölcs, kevés fa | öreg fák szíve, ritka gyanta |
| Faszárító szín, szénboksa | Láng | Erdész | feldolgozás: nyers fa → érlelt deszka; faszén | – |
| Mosóvályú, zúzómalom | Dér | Bányász | feldolgozás: dúsítás (alapanyag-minőség +1 esély) | magas sávú érc, nyers drágakő |
| Dérkő-telér (pince) | Dér | Bányász 4+ | heti néhány kő és vasérc | minden más érc |
| Jégverem (pince) | Dér | – | a főzés hobbi ételei tovább tartanak | – |

- **Heti keret (balanszszám, házanként):** a házi termelés legfeljebb a gyűjtő mesterség heti mennyiségének **15–20%-a** (aktív
  gyűjtéssel mérve, QA). Külön fiókszintű plafon nem kell: fiókonként egy ház van, ezért a D-040 e nélkül is teljesül (TECH 9.4.4,
  `house_yield`). A mesterség-feltételt a fiók bármely karaktere teljesítheti. A kert „csepegtet”, nem helyettesíti a világot.
- **Nincs napi kötelesség:** a növény nem hal el, ha nem öntözöd (az öntözés csak +1 hozamot ad), a betakarítatlan termés megvárja a
  tulajdonost.
- **A feldolgozás nem házkiváltság:** a dúsítás, az érlelés és a szárítás a városi műhelyben is elérhető (4.2).

### 4.7 Tároló és kiállítás [J]

- **Házi tároló:** a házból a **fiók közös bankja** és a belépő karakter saját bankja érhető el (T4 7.2), plusz egy **bútorraktár** a
  le nem rakott bútoroknak. Általános plusz tárhelyet a ház nem ad, így a fokozat nem „tárhelyvásárlás”.
- **Kiállítók:** fegyverállvány, páncélbábu, polc, vitrin, „Mesterművek fala”. A kiállított tárgy tooltipje mutatja a **mesterjelet**,
  a minőséget és a „Közös mű” jelet (T2 4.3.3).
- **Valódi tárgy vagy mintadarab:** valódi tárgy bármikor levehető; a **mintadarab** a készítő által bármely korábban elkészített
  receptből gyártható, stat nélküli másolat (kis díj, nyelő), hogy ne kelljen értéket lekötni.
- **„Rendelj tőlem”:** a látogató a kiállított tárgyon egy gombbal **célzott megrendelést** adhat fel a megrendeléstáblán (T2 4.3.5).

## 5. Szerkesztés (K3)

### 5.1 Az elfogadott eszközkészlet [D] és a megvalósítás [J]

| [D] (D-044, 4. pont) | Megvalósítás [J] |
|---|---|
| **32 px-es alap rács** | a bútor **lenyomata** (ütközés) cellára kerül |
| **Finom pixeleltolás** | a **sprite** a lenyomathoz képest egész pixelenként eltolható; a tartomány **adat**, az alapérték **±16 px** (a CD számot nem döntött el, TECH 9.3.5); az ütközés a rácson marad |
| **Forgatás és tükrözés** | 4 irány (90°-onként, **előre rajzolt** irány-sprite-okkal) + vízszintes tükrözés. Szabad szögű forgatás nincs, mert a pixel art torzulna (D-009). **[NY]** → 10/9., ha a CD mást értett |
| **Rétegezett dekoráció** | 8 réteg (5.2), foglalatok (socket) a bútorokon és a falakon |
| **Festés, fény és napszak** | 5.4 |
| **Kert** | 5.5 |
| **Interaktív bútorok** | 5.6 |
| **Megosztható építési sablonok** | 5.6 |
| **50 lépéses visszavonás** | visszavonás/újra + vázlat mód (5.6) |
| **A ház mérete kategóriához kötött** | a fokozat (3.1) adja a külső keretet, a modul csak kitölti (3.2) |
| **A belső elrendezésen belül komoly szabadság** | szabadon húzható belső falak, szintek, lépcső, szobaszám a keretig (5.3) |

A korábbi szerkesztési változatok közül (SZ-A szigorú rács, SZ-B szabad pixel-elhelyezés, SZ-C rács + finom eltolás) a **D-044 az
SZ-C-t** fogadta el; az SZ-A és az SZ-B **elvetve**.

### 5.2 Rétegek [J]

| # | Réteg | Mi kerül rá | Szabály |
|---|---|---|---|
| 1 | Padló | deszka, kő, csempe, föld (tile, 32 px) | cellánként, festhető (5.4) |
| 2 | Fal | külső fal (fix), **belső falak a cellahatárokon**, ajtó, boltív, ablak | él-alapú, automatikus csatlakozás (building kit) |
| 3 | Padlódísz | szőnyeg, folt, forgács | nem ütközik, a padló fölött |
| 4 | Bútor | asztal, ágy, szekrény, munkaállomás | y-sort, ütközés-lenyomat a rácson |
| 5 | Felület | tárgy az asztalon, polcon, pulton | a bútor **foglalataiba** (socket) kerül |
| 6 | Fali | kép, trófea, polc, fáklya, cégér | a fal foglalataiba |
| 7 | Mennyezeti | csillár, lelógó növény, gerenda, szárítókoszorú | felső réteg; ha a karakter alatta áll, nem takarja |
| 8 | Kültéri | növény, ösvény, kerítés, kút, pad, szobor, tó | az udvarban és a kertben; az előkert a homlokzat-helyen is látszik, ezért ott a készlet korlátozott |

**Falak és nézet (B+, D-017) [J]:** a belső falak 2 cella magasak (64 px). A top-down belső tér olvashatósága miatt a **hátsó falak
teljes magasságúak, az elülső és az oldalsó falak alacsony szegélyként** látszanak (cutaway), a tető belül nem látszik.
→ Átadás: Art Director + Lead Programmer.

### 5.3 Szobák alakítása a kategória keretén belül

- **[D]** A fokozat méretkategóriája a külső keret; ezen belül komoly szabadság van.
- **[J]** A belső falak a kategória **alapterületén belül** szabadon húzhatók, bonthatók, ajtó és boltív tehető beléjük. A külső fal
  és a homlokzat fix (a homlokzat-sablon és a világbeli megjelenítés miatt). **Ütközés nincs:** a szabad belső fal nem növeli az
  alapterületet, csak tagolja; a D-044 „kategóriához kötött méret” szabálya így teljesül.
- **[J]** A belső fal, az ajtó és a boltív **felületadat, nem tárgy**, és nem fogyaszt anyagot: a szabad átrendezés ne kerüljön
  pénzbe (válasz a TECH 9.2.1 kérdésére). Az építőanyagot a fokozat és a modul fogyasztja (3.1–3.2), a festést a festék (5.4).
- **[J]** A szintek (pince, földszint, emelet, padlás) külön rácsok, a lépcső helye szabad (két szint közös cellája).
- **[J]** A műhelyszárny is szabadon tagolható: egy nagy műhelycsarnok vagy mesterségenként külön kis műhelyek.

### 5.4 Festés, fény, napszak

| Elem | Lehetőség [J] |
|---|---|
| Fal- és padlófestés | anyagváltozat (vakolat, gerenda, tapéta, csempe) + szín a palettán belül (D-016; a festék Alkimista-termék vagy NPC-alapfesték, T2 5.3) |
| Ablak | a napszak szerinti beeső fénycsík; éjjel a belső fény a homlokzaton is kiszűrődik |
| Fényforrás | gyertya, lámpás, kandalló, csillár **és minden dolgozó munkaállomás**; sugár, szín, pislákolás az adatban |
| Hangulat-preset | reggel / délután / este / éjjel előnézete a szerkesztőben |
| Évszak | a kert évszakonként vált (hó, lombhullás): tile- és prop-állapot |

### 5.5 Kert és udvar

**[D]** Kert van. **[J]** Ösvény (autotile), kerítés (összekapcsolódó), ágyás, kút, pad, szobor, tó, lugas, fák (növekedési
állapotokkal), virágok. Az udvar és a kert az instance része (2.1). Az előkert a homlokzat-helyen is látszik (2.2), ezért ott a készlet
korlátozott (nincs óriási szobor), a hátsó kert szabad.

### 5.6 Interaktív bútorok, sablonok, visszavonás, látogatói mód

| Elem | Működés | Jelölés |
|---|---|---|
| Ülés, fekvés | szék, pad, ágy: a karakter leül/lefekszik (2 új testtartás) | [D] interaktív bútor; [J] részletek |
| Ajtó | nyit/zár (állapot), jogosultsághoz köthető (pl. „csak céh” a műhelyajtón) | [J] |
| Kandalló, kemence | begyújtható (égő/kialudt állapot) | [J] |
| Hangszer, zenélő doboz | a háznak saját zenéje lehet a feloldott dallamokból | [J] |
| Könyvespolc, térképasztal | a Vándornapló-bejegyzések és a felfedezett világ (fiókszintű tudás, T4 7.2) | [J] |
| Tükör | transzmog otthon is (a szokásos díjjal, T2 5.3) | [J] |
| Tároló | a fiók bankja + bútorraktár (4.7); **bolti bővítés nincs** (T2 6.3) | [J]; a bolti tilalom [D · D-033] |
| **Sablonok** | **megosztható elrendezés-kód**; két szint: **szoba-sablon** (7×6-os szoba, bármely fokozatba importálható) és **ház-sablon** (kisebb fokozatba importálva a keretre vágódik, a kimaradó elemeket a jelentés felsorolja; TECH 9.3.4). Az import
soha nem hoz létre tárgyat, csak a vázlatba kerül. Aki importálja, „bevásárlólistát” kap a hiányzó bútorokról (kereslet a Fafaragónak és a piacnak). Házanként 5 mentett elrendezés | [D] megosztható sablon; [J] a két szint és a számok |
| **Visszavonás** | **50 lépéses** visszavonás/újra (kliensoldali inverz parancsok, a szerver mindet ellenőrzi); **vázlat mód:** a vázlat a ház instance-ában, szerveroldalon él, csak a szerkesztő látja, és a mentés **egyetlen tranzakció**; kapcsolatbontáskor a nem mentett vázlat elvész, a mentett állapot és az utolsó 5 mentés visszaállítható (TECH 9.3.2–9.3.3) | [D] 50 lépés; [J] a vázlat és a mentés |
| Látogatói mód | a tulajdonos megnézi, mit lát egy idegen a beállított jogosultságokkal | [J] |
| Kész berendezés | minden új szoba választható témakészlettel indul (konyha, háló, műhely, könyvtár) | [J] |

### 5.7 Grafikai tartalom: a teljes induló cél [D] és a gyártás [J]

**[D] Cél a teljes induló tartalomhoz:** **200 bútor és dísz + 5 regionális építőkészlet**. **[D]** Előtte a **mintacsomag** (5.8)
készül el és megy át a validáláson; **nagyobb mennyiségű asset csak ezután** készül.
**[J]** A gyártás a **PixelLab-előfizetés után** indul (ART_AUDIO 9/8.: Artisan a tervezés lezárása után), és a T9 pipeline-ján megy
(ART_AUDIO 1.1, G0–G8). A szoba- és építőkészlet-eszközök az ART_AUDIO 4.2 szerint a **P2-próba** (F-002) után kerülnek gyártásba;
a mintacsomag 1. lépése a P2-vel összevonható (5.8).

| PixelLab-eszköz [J] | Mire használjuk | Cél a 200-as készletben |
|---|---|---|
| `create_building_kit` | padló, összekapcsolható falak, ajtók, ablakok, oszlop, lépcső – régiónként egy készlet | 5 készlet × ≈ 24 elem |
| `create_room` + `cut_out_room_furniture` (+ `get_room` horgonyok) | 7×6-os téma-szobák (konyha, háló, műhely, könyvtár, kocsma-sarok, kert-szoba); a bútorok kivágva a katalógusba | 5 régió × 6 téma = 30 szoba → ≈ 150 nyers bútor, ebből ≈ 90 válogatott |
| `create_object_pro_flash` (1 irány) | szimmetrikus díszek, növények, edények, kerti elemek, munkaállomások (tükrözhető) | ≈ 80 + állomások |
| irányos objektum-eszköz (az AD a MCP-dokumentáció alapján választja, [E]) | irányos bútor (szék, ágy, pad); 4 irányt használunk | ≈ 30 |
| `create_object_state` | állapotok: égő/kialudt, nyitott/zárt, üres/teli állvány, növekedési fázis, havas, **hideg** állomás, fejlett műhely szintjei | ≈ 120 állapot |
| `animate_object` | a munkaállomások **tétlen, dolgozik, kész** hurkai, kandalló, vízikerék, méhes | 8 alapállomás × 3 hurok + fejlett műhelyek + ≈ 15 egyéb |
| `create_tiles_pro` / `create_topdown_tileset` (pro) | padló- és kerttalaj, ösvény, ágyás | régiónként 1–2 hívás |

Minden darab a validátoron megy át (paletta, bináris alfa, 16 többszörös méret, B+ méretrend: szék ~30–40 px, szekrény ~64–72 px,
kovácstűz ~80 px kéménnyel, ART_BIBLE 7.6). → Átadás: Art Director.

**Forrás szerinti megoszlás [J] (T2 6.5, D-033):**

| Forrás | Részarány | Mi tartozik ide |
|---|---|---|
| Játékos-craft (Fafaragó, Szabó, Kovács, Alkimista, Ékszerész) | ≈ 45% | alapbútor, textil, vasalás, festék, csillár, plakett, fejlett műhely kiegészítői |
| NPC-asztalos (aranyért) | ≈ 15% | alapkészlet, drágábban (D-023 tartalék) |
| Felfedezés, esemény, hírnév, krónika | ≈ 20% | ritka dísz, évados, frakció-dísz, minden trófea |
| Fizetős bolt | **legfeljebb 20–40%** a díszkatalógusból | **csak dísz-témák**; a T2 60%-os szabálya szerint legalább 60% csak játékból. **[NY]** → 10/8. |

**Soha nem a boltban [D · D-033]:** munkaállomás, fejlett műhely és kiegészítői, szerszámzat, tároló, termelőmodul, a fejlett műhely
szintjeinek kinézete, cégérkeret, trófea, kalákakő, házi inas, berendezési keret, fokozat, modul. [J] A bolti téma minden
kollekciójához tartozik egy játékból szerezhető darab.

### 5.8 Mintacsomag (pilot) [D]

**[D]** A tömeggyártás előtt: **30–40 bútor, egy teljes ház, mind a 8 mesterség munkaállomása és egy kert**, validálva **PixelLab
MCP-től a Godotig**, a mi pipeline-unkon (ART_AUDIO 1.1: G0 asset-kártya → G1 generálás → G2 nyers export → G3 import-konverzió →
G4 automata ellenőrzés → G5 review-lap → G6 kézi finomítás → G7 CD-jóváhagyás → G8 Godot-import).
**[D]** A nagyobb mennyiség csak a sikeres validálás után készül. **[J]** A gyártás a PixelLab-előfizetés után indul.

**A tételes lista [J]** (asset-kártya szinten; a G0 kártyákat az Art Director ebből tölti ki, `art/source/pixellab/<id>/brief.json`).
A mintacsomag **33 bútor és dísz** (a CD 30–40-es sávjában) **+ 8 alapállomás + 1 építőkészlet + a ház héja és homlokzata + a kert
talaja**. A választott ház: **Mohaporta-kunyhó** (Mohaszél-stílus, illeszkedik a meglévő `village` arthoz és a T9 horgonyához),
3 szoba: lakókonyha, háló, műhely, plusz udvar és kert.

Rövidítések: *1D* = egy irány, tükrözhető · *4D* = 4 irány · lenyomat cellában (32 px), a sprite-méret px-ben a B+ szerint ·
rétegek az 5.2 számozásával. A gen-becslések az ART_AUDIO 4.2 áraiból (az AD ellenőrzi [E]).

**A) Építőkészlet és ház**

| # | id | Név | Kategória | Méret | Réteg | Állapotok / animáció | PixelLab-eszköz |
|---|---|---|---|---|---|---|---|
| A1 | `kit_mossmarch` | Mohaszéli építőkészlet (≈ 16 elem: 3 padló, külső és belső fal egyenes/sarok/T/vég, ajtó, ablak, boltív, oszlop, küszöb) | építőkészlet | 32×32-es elemek, falarc 64 px (2 tile) | 1, 2 | ajtó nyitott/zárt; ablak nappal/éjjel (fény) | `create_building_kit` (`square_topdown`, `materials`) |
| A2 | `room_mossmarch_kitchen`, `_bedroom`, `_workshop` | 3 téma-szoba (lakókonyha, háló, műhely) | szoba | 3 × 7×6 cella | 1–4 | – (forrás a kivágott bútorokhoz és a `walkable`/ajtó-horgonyokhoz) | `create_room` (`style_room_id` az elsőről), `cut_out_room_furniture`, `get_room` |
| A3 | `facade_cottage_mossmarch` | Kunyhó-homlokzat cégér- és címerfoglalattal | homlokzat | blokk 6×4 → 192×160 px (ART_BIBLE 7.6.3: w·32 × h·32+32) | külső | aktív (kéményfüst-hurok), éjjel (ablakfény), elhanyagolt, alvó | `create_object_pro_flash` (≤ 208 px) + `create_object_state` + `animate_object` (füst) |
| A4 | `crest_plate_example` | Címertábla 1 példacímerrel + névtábla | homlokzat-dísz | 1×1, 32×32 | 6 | – | `create_object_pro_flash` |

**B) Alapállomások – mind a 8 mesterség** (mindegyik a 4 állapottal: tétlen, dolgozik, kész = `animate_object` hurok, hideg =
`create_object_state`; az alap `create_object_pro_flash`, 1D, tükrözhető; mindegyiknek van munkahely-cellája)

| # | id | Név | Lenyomat (cella) | Sprite (px) | Réteg | Különlegesség |
|---|---|---|---|---|---|---|
| B1 | `ws_smith_basic` | Kamra-kovácstűzhely üllővel | 2×1 | 64×96 (kéménnyel) | 4 | fényforrás (narancs), szikra-részecske |
| B2 | `ws_carver_basic` | Gyalupad | 2×1 | 64×48 | 4 | a forgács padlódísz-maradvány (3. réteg) |
| B3 | `ws_tailor_basic` | Varróasztal szövőkerettel | 2×1 | 64×64 | 4 | – |
| B4 | `ws_alchemist_basic` | Lepárló üsttel | 1×1 | 32×64 | 4 | **a folyadék színe palettacsatorna** (receptenként), színes fény |
| B5 | `ws_jeweler_basic` | Ékszerészasztal nagyítóval | 1×1 | 32×48 | 4 | fehér fókuszlámpa |
| B6 | `ws_herbalist_basic` | Ültetőasztal cserepekkel | 1×1 | 32×48 | 4 | – |
| B7 | `ws_forester_basic` | Hasítótönk faszárító állvánnyal | 1×1 | 32×64 | 4 | – |
| B8 | `ws_miner_basic` | Ércválogató asztal mosótállal | 2×1 | 64×48 | 4 | vízcsobogás-hurok |

**C) A fejlett műhely mintája – 2 mesterség** (a 4.4 ellenőrzésére: többelemes elrendezés, díszváltozat, szintek)

| # | id | Név | Kategória | Méret | Réteg | Állapotok / animáció | PixelLab-eszköz |
|---|---|---|---|---|---|---|---|
| C1 | `mw_smith_forge_large` | Nagy kovácstűz fújtatóval | fejlett műhely, fő elem | 2×2, 64×96 | 4 | 4 állapot; a fújtató pumpál; 2 díszváltozat (palettacsere) | `create_object_pro_flash` + `animate_object` + `create_object_state` |
| C2 | `mw_smith_quench_trough` | Edzővályú | fejlett műhely | 1×1, 32×32 | 4 | tétlen / gőzölög (kész) | `create_object_pro_flash` + `animate_object` |
| C3 | `mw_smith_grindstone` | Köszörűkő | fejlett műhely | 1×1, 32×48 | 4 | áll / forog (dolgozik) | `create_object_pro_flash` + `animate_object` |
| C4 | `mw_smith_tool_wall` | Szerszámfal | fejlett műhely, fali | 2×1, 64×64 | 6 | üres / teli (foglalat-teszt) | `create_object_pro_flash` + `create_object_state` |
| C5 | `mw_alch_mixing_table` | Alkimista keverőasztal | fejlett műhely | 2×1, 64×48 | 4 | 4 állapot; a folyadékszín palettacsatorna | `create_object_pro_flash` + `animate_object` + `create_object_state` |
| C6 | `mw_master_sign` | Mesterjel-cégér | fejlett műhely, fali / homlokzat | 1×1, 32×32 | 6 | 3 keretszint: Mester, Ágcsúcs, Hírnév | `create_object_pro_flash` + `create_object_state` |

**D) Lakóbútor és dísz**

| # | id | Név | Méret (cella, px) | Irány | Réteg | Állapotok / interakció | PixelLab-eszköz |
|---|---|---|---|---|---|---|---|
| D1 | `bed_wood` | Faágy | 1×2, 32×64 | 4D | 4 | fekvés | irányos objektum-eszköz [E] vagy `cut_out_room_furniture` |
| D2 | `table_wood` | Asztal | 2×1, 64×48 | 1D | 4 | 2 felület-foglalat | `cut_out_room_furniture` / `create_object_pro_flash` |
| D3 | `chair_wood` | Szék | 1×1, 32×48 (alak ~30–40 px) | 4D | 4 | ülés | irányos objektum-eszköz [E] |
| D4 | `bench_wood` | Pad | 2×1, 64×32 | 4D (2 + tükör) | 4 | ülés | irányos objektum-eszköz [E] |
| D5 | `chest_wood` | Láda | 1×1, 32×32 | 1D | 4 | nyitott/zárt; tároló-hozzáférés | `create_object_pro_flash` + `create_object_state` |
| D6 | `wardrobe_wood` | Szekrény | 1×1, 32×80 (~64–72 px) | 1D | 4 | nyitott/zárt | `create_object_pro_flash` + `create_object_state` |
| D7 | `shelf_wall` | Fali polc | 2×1, 64×32 | 1D | 6 | 3 foglalat | `create_object_pro_flash` |
| D8 | `hearth_stone` | Kandalló-kemence | 2×1, 64×80 | 1D | 4 | égő/kialudt, lánghurok, fényforrás; főzés hobbi | `create_object_pro_flash` + `create_object_state` + `animate_object` |
| D9 | `candle_holder` | Gyertyatartó | felület, 16×32 | 1D | 5 | égő/kialudt, fény | `create_object_pro_flash` + `create_object_state` |
| D10 | `lantern_wall` | Fali lámpás | fali, 32×32 | 1D | 6 | égő/kialudt, fény | `create_object_pro_flash` + `create_object_state` |
| D11 | `chandelier_wood` | Fa csillár | mennyezeti, 64×48 | 1D | 7 | égő/kialudt, fény | `create_object_pro_flash` + `create_object_state` |
| D12 | `rug_woven` | Szőttes szőnyeg | 2×3, 64×96 | 1D | 3 | 3 színváltozat palettacserével | `create_object_pro_flash` |
| D13 | `herb_wreath` | Szárítókoszorú | mennyezeti, 32×32 | 1D | 7 | – | `create_object_pro_flash` |
| D14 | `painting_landscape` | Tájkép | fali, 32×32 | 1D | 6 | – | `create_object_pro_flash` |
| D15 | `potted_plant` | Cserepes növény | 1×1, 32×48 | 1D | 4 | – | `create_object_pro_flash` |
| D16 | `mirror_standing` | Álló tükör | 1×1, 32×64 | 1D | 4 | transzmog-interakció | `create_object_pro_flash` |
| D17 | `bookshelf` | Könyvespolc | 1×1, 32×80 | 1D | 4 | Vándornapló-interakció | `create_object_pro_flash` |
| D18 | `mailbox_board` | Postaláda és megrendeléstábla | fali, 32×48 | 1D | 6 | üres / új levél | `create_object_pro_flash` + `create_object_state` |
| D19 | `display_rack` | Fegyverállvány (kiállító) | 2×1, 64×64 | 1D | 4 | üres / teli; kiállítás (4.7) | `create_object_pro_flash` + `create_object_state` |

**E) Kert**

| # | id | Név | Méret | Réteg | Állapotok / animáció | PixelLab-eszköz |
|---|---|---|---|---|---|---|
| E1 | `garden_soil_bed` | Ágyás-talaj (autotile) | 32×32 tile-ok | 1 (kültér) | száraz / öntözött | `create_tiles_pro` vagy `create_topdown_tileset` (pro) |
| E2 | `garden_path` | Kerti ösvény (autotile) | 32×32 tile-ok | 1 | – | `create_tiles_pro` |
| E3 | `fence_wood` | Fakerítés (egyenes, sarok, T, kapu) | 1×1 elemek, 32×48 | 8 | kapu nyitott/zárt | `create_object_pro_flash` + `create_object_state` |
| E4 | `well_stone` | Kőkút | 1×1, 48×64 | 8 | tétlen / vödör jár | `create_object_pro_flash` + `animate_object` |
| E5 | `fruit_tree` | Gyümölcsfa | 1×1 lenyomat, 80×96 (B+ ~2–3 tile) | 8 | csemete → fiatal → kifejlett → termő; + 1 havas állapot (évszakpróba) | `create_object_pro_flash` + `create_object_state` |
| E6 | `plant_herb` | Gyógyfű | 1×1, 32×32 | 8 | 4 növekedési állapot | `create_object_state` |
| E7 | `plant_dye_flower` | Festővirág | 1×1, 32×32 | 8 | 4 növekedési állapot | `create_object_state` |
| E8 | `garden_arbor` | Lugas | 2×1, 64×96 | 8 | nyári / őszi | `create_object_pro_flash` + `create_object_state` |

Összesen: C 6 + D 19 + E 8 = **33 bútor és dísz** (E1–E2 talaj, ezeket a kerthez soroljuk) + **8 alapállomás** + A1–A4.

**Becsült költség [J, E]:** ≈ 800–1 000 gen iterációval (építőkészlet és szobák ≈ 150, homlokzat ≈ 30, 41 tárgy × 5–6 gen × 2
iteráció ≈ 450, animációk ≈ 80, állapotok ≈ 150, talaj ≈ 20). Ez egy Artisan-hónap (5 000 gen) kb. 20%-a; a kézi utómunka
becslése a mintacsomag után készül.

**Sorrend [J]:**

| Lépés | Tartalom | Kapu, mielőtt a következő indul |
|---|---|---|
| 1 | A1 építőkészlet + A2 első szobája (a T9 stílushorgonyával; összevonható az ART_AUDIO P2-próbájával) | 0 validátorhiba; a 7×6-os rács pontosan illeszkedik; cutaway falak olvashatók 640×360-on |
| 2 | **B1 Kovács-alapállomás végig a teljes láncon (G0–G8)** – a legnehezebb: tűz, szikra, fény, 4 állapot | Godot-jelenetben mind a 4 állapot váltható, a fény működik, a G4 tiszta |
| 3 | B2–B8 alapállomások + a **Vándorkamra-próba** (lent) | mind a 8 elfér egy 7×6-os szobában |
| 4 | D lakóbútor (a `cut_out_room_furniture` és a `create_object_pro_flash` összevetésével: melyik ad jobb, olcsóbb bútort) | választott módszer a 200-as gyártáshoz |
| 5 | E kert, növekedési és évszak-állapotok | állapotváltás varrat nélkül |
| 6 | C fejlett műhely (Kovács, Alkimista), díszváltozat, 3 cégérszint | a többelemes elrendezés és a palettacsatorna működik |
| 7 | A3–A4 homlokzat, címer, és a megjelenítés egy negyedkapu-mockon (2.2) | a homlokzat az udvarban és a világban ugyanaz az asset |
| 8 | **Összeállítás Godotban:** a teljes Mohaporta-kunyhó (3 szoba + udvar + kert) és egy Vándorkamra-elrendezés, képernyőképpel | az elfogadási feltételek (lent) |

**Elfogadási feltételek [J]** (az AD és az LP validálja, a CD hagyja jóvá):

| # | Terület | Feltétel |
|---|---|---|
| P-1 | Technikai (G4) | 0 validátorhiba: paletta (vetítés után 0 palettán kívüli pixel), bináris alfa, 16 többszörös méret; pivot és ütközés a kártya szerint (ART_BIBLE 7.6.1) |
| P-2 | Méretrend (D-017) | B+ sávban: szék ~30–40 px, szekrény ~64–72 px, kovácstűz ~80 px kéménnyel, gyümölcsfa ~2–3 tile; a 64×64-es karakter mellett a review-lapon ellenőrizve |
| P-3 | Rács és eltolás | minden lenyomat 32 px-es cellára illik; ±16 px eltolás után sincs fél pixel vagy elmosódás 2× és 3× skálán (`screenshot_check.py`) |
| P-4 | Irány és tükrözés | a 4D bútorok mind a 4 iránya és a tükrözött 1D tárgyak hibátlanok (nincs fordított fény: a fény balról-felülről marad, vagy a tükrözés szabályát az AD rögzíti) |
| P-5 | **Négy állapot** | mind a 8 alapállomáson megvan a tétlen, dolgozik, kész és hideg állapot; 640×360-on, 1× nagyításban a **hideg és a tétlen** egyértelműen megkülönböztethető; a hurkok varrat nélküliek |
| P-6 | **Vándorkamra-próba** | a 8 kompakt alapállomás + ágy + láda + asztal elfér egy 7×6-os szobában, minden munkahely-cella elérhető (útkeresés a rácson), és a szoba nem zsúfolt a CD szerint |
| P-7 | Rétegek és y-sort | a karakter helyesen kerül a bútor elé vagy mögé; a mennyezeti réteg nem takarja; a foglalatokba tett tárgyak a helyükön maradnak |
| P-8 | Fény és napszak | a dolgozó állomás, a gyertya, a kandalló és a csillár fényforrásként működik; a 4 napszak-preset és az ablakfény a homlokzaton látszik |
| P-9 | Fejlett műhely | a többelemes Kovács-műhely szabadon elrendezhető; a díszváltozat palettacserével készül (0 gen); a 3 cégérszint olvasható |
| P-10 | Kert | a növekedési állapotok és a havas állapot váltása működik; az autotile ösvény és ágyás varrat nélküli |
| P-11 | Godot (G8) | nearest, mipmap nélkül importálva; a technikai mérések a TECH 9.7.1 **V1–V10** pontjai szerint (import, asset-szabályok, metrika, y-sort, rács és eltolás, 4 állapot, fény és napszak, teljesítmény, headless, kert) |
| P-12 | Stílus (G5, G7) | a T9 stílushorgonyához és a meglévő Mohaszél-arthoz illik; **CD-jóváhagyás** a review-lapon |
| P-13 | Költség és idő | mért gen-fogyás és kézi perc/tárgy; ebből az AD újraszámolja a 200 bútor + 5 készlet becslését. Ha a kézi idő több mint kétszerese a becsültnek (ART_AUDIO 8.1: 3 perc/sprite), a 200-as terv módszere (pl. több `cut_out_room_furniture`) újratervezendő |

**Döntési szabály [J]:** ha P-1 – P-12 teljesül, és a P-13 belefér a keretbe, indulhat a 200 bútor és az 5 építőkészlet
gyártása, régiónként. Ha nem, a hibás terület ismétlése jön (nem a teljes csomagé).

### 5.9 Technika: tervezési követelmények és hivatkozások [J]

A technikai terv forrása a **`TECH_ARCHITECTURE.md` 9. szakasza** (Lead Programmer, 2026-11-30). Itt csak a tervezési oldal
követelményei állnak, a TECH megfelelő pontjával. Adatsémát és JSON-példát ez a dokumentum nem tart fenn, hogy ne legyen két
igazságforrás.

| Tervezési követelmény (T7) | TECH 9. |
|---|---|
| A ház instance, üresen leáll; a házban nincs harc (2.1) | 9.1.1 |
| Kapuk és bejáratok, kilépés a belépés helyén (2.1–2.2) | 9.1.4 |
| Néző szerinti homlokzat-helyek, homlokzat-kártya (név, címer, képviselő karakter, állapot, cégér, ablakfény) (2.2, 2.5) | 9.1.5 |
| A lakónegyed és az NPC-háztartás csak zónatartalom; nincs telek és negyed-példány (2.3) | 9.1.6 |
| **Fiókonként és realmenként egy ház:** `UNIQUE (realm_id, account_id)` [D · D-045]; nincs lakótárs (D-045 szerint frissítve, 2026-11-30) | 9.2.1, 9.9/1. |
| A bútor tárgy, levéve soha nem vész el; a kötött tárgyat csak az elhelyező karakter veheti le | 9.2.2 |
| Fenntartási állapot időbélyegből; nincs adósság (3.4) | 9.2.2 |
| Szerveroldali vázlat, egytranzakciós mentés, 50 lépéses visszavonás inverz parancsokkal (5.6) | 9.3.2–9.3.3 |
| Megosztható sablonok, bevásárlólista, az import nem hoz létre tárgyat (5.6) | 9.3.4 |
| Szerveroldali ellenőrzés: jogosultság, tulajdon, réteg, kategóriahatár, ütközés, elérhetőség, keret, pixelszabály (5.1–5.3) | 9.3.5 |
| A négy állapot időbélyegekből (4.3) | 9.4.1 |
| Közös `CraftingService` a városi, a házi és a céhházi állomáshoz (4.2) | 9.4.2 |
| A fejlett műhely a fiók mesterfokait követi (≤ 3), csak látványmezőkkel (4.4) | 9.4.3 |
| A heti termelési keret házanként (`house_yield`); a D-040 a fiók egy házával teljesül (4.6) | 9.4.4 |
| A céhház külön entitás (7.) | 9.5 |
| Bútordefiníció, y-sort, munkaállomás-animációk, festés, fény, napszak (5.2, 5.4, 5.7) | 9.6 |
| A mintacsomag technikai validálása (5.8) | 9.7 |
| A Unique **szellemváltozatának** kiállítása: csak a `unique_item`-re hivatkozik, a tárgyat nem mozgatja [D · D-045]; a megvalósítás [J] (6.) (D-045 szerint frissítve, 2026-11-30) | 9.2.6 |

**Adatfájlok (tartalom: World Designer, séma: Lead Programmer):** `game/data/housing/furniture.json`, `workstations.json`
(alap- és kompakt kinézet, 4 állapot, munkahely-cella, munka-mozdulat, a fejlett műhely elemei és szintjei, csak látványmezők),
`house_tiers.json` (méretek, keretek, állomás-helyek, fenntartás, az elhanyagolt és az alvó állapot küszöbe), `garden.json`; a kapuk
és a homlokzat-helyek a `locations.json`-ban (TECH 9.1.4). A számok az `economy.json` `housing` kulcsa alatt (T2 8.).

## 6. Trófeák és emlékek: a ház mint a fiók karaktereinek története [J]

A trófeák **karakterhez kötöttek**; a fiók háza a karakterfalakon (2.5) mutatja őket. A vendég csak a tulajdonos által **kijelölt**
karakterek trófeáit látja, hogy az alt karakterek ne lepleződjenek le (TECH 9.1.5).

| Trófea | Honnan | Hol | Szabály |
|---|---|---|---|
| **Ereklye-kiállítás: a Unique szellemváltozata** (D-045 szerint frissítve, 2026-11-30) | a hordozó saját Unique-ja | karakterfal vagy kiállító (vitrin, talapzat), a hordozó karakteréhez kötve | **[D · D-045]** A házban a Unique **szellemváltozata** állítható ki: statok nélküli, nem használható, nem átadható kiállítási másolat. **A valódi tárgy közben a hordozónál marad**, ugyanúgy viselhető és használható; a tárgy nem kerül a házba, a figyelmeztetési lánc és a visszatérés (T2 3.3) változatlanul fut. A Unique nem adható át (D-040). A láthatóság a kijelölt karakterek szabályát követi (2.5, TECH 9.2.5). **[D · D-046]** Ha a Unique visszatér a világba (T2 3.3.7), a kiállított szellemváltozat az **egykori hordozó árnyékmásolataként** marad a helyén, egy krónikalappal („a(z) {ereklye} egykori hordozója”) |
| **Árnyékmásolat** | előző hordozó (T2 3.3.7) | karakterfal, áttetsző fénnyel | stat nélküli, kötött kozmetika; nem maga a Unique. **[J]** Elnevezés: lásd 12. (szellemváltozat) (D-045 szerint frissítve, 2026-11-30) |
| **Főnöktrófea** | raid- és Mélyülő-főnökök első karakterenkénti legyőzése | fali vagy talapzat | kötött; **Krónika-fokozaton** aranykeretes változat |
| **Krónikalap** | minden saját Szerverkrónika-bejegyzés | bekeretezett lap a falon | a szöveg a krónikából generálódik („Az első, aki…”) |
| **Dérkép-miniatúra** | évados döntő esemény hozzájárulói (T1 8.2) | talapzat | jégszobor kicsiben |
| **Címfal** | címek (pillér 8), címplakett (T2 presztízs, Ékszerész) | fal | a megszerzett címek gyűjteménye |
| **Mesterművek** | mesterremek, első recept-felfedezés oklevele | kiállító (4.7) | mesterjellel |
| **Stílusjel** | stílus első felvétele (D-028) | kis fali jel | a felfedezés emléke |
| **Aréna-címer** | szezonális aréna-rangsor (D-035: önkéntes aréna) | fal | kozmetika |
| **Hűséges társ** | NPC-társ hűsége (T6 7.) | a vendégszobában időnként megjelenik | kozmetika |

Minden trófea **kötött, stat nélküli, és csak játékból** szerezhető (T2 6.5 presztízs-kozmetika). A **Krónikafal** a karakter
krónikabejegyzéseit és trófeáit automatikusan idővonalba rendezi; a fiók házában karakterenként egy-egy idővonal, a nem kijelölt
karaktereké csak a fiók saját karaktereinek látszik (2.5).

## 7. Céhház

**[D]** A céhház a személyes otthontól **különálló rendszer**: saját instance, saját fokozatok, saját jogosultságok és fenntartás.
Nem számít bele a fiókonkénti egy házba, és nem lehet senkinek a háza. **[D]** A **közös építés**, a **céhes rangsorok**, a
**vendégjogosultságok** és a **trófeatermek** ötlete megmarad a T7 tervezésében; a részletek alább [J].

| Elem | Javaslat [J] |
|---|---|
| Elhelyezés | instance (mint a ház, 2.1), **Céhsor-kapukkal** Mécsváron és Révhazán (a Céhszövetség városai): a céhsoron néző szerinti homlokzat-helyek, a saját céh homlokzata mindig látszik (2.2 mintájára) |
| Fokozatok | **Céhterem** (bérelt terem a Céhszövetség-csarnokban, 3 főtől, 7×6 × 2, fenntartás 0) → **Céhház** (800/hét) → **Céhudvar** (1 500–3 000/hét a modulok szerint, T2) |
| Közös műhely | mind a 8 mesterség munkaállomása, a 4 állapottal; a T2 +3-as céh-bónusza, ha a céhben ≥ 3 különböző ágcsúcs van. Minden állomás mutatja, ki dolgozott rajta utoljára |
| **Közös építés** | **céh-kaláka**: fokozat, modul és **céh-mesterremek** (óriáslámpás, harang, kőkert, kovácsolt kapu) hetekig tartó, anyagigényes építése; a hozzájárulók neve a projekt tábláján, a kész projekt krónika-bejegyzést kap |
| **Trófeaterem** | raid-elsőségek (Krónika-fokozat, fix 8 fő), Mélyülő-elsőségek, évados hozzájárulás, céhzászló (Szabó), céhpecsét (Ékszerész), a tagok trófeái. A tagok ereklyéinek kiállítása: a D-045 a házról szól; a céhházra **[D · D-046]** ugyanez a szabály (csak a szellemváltozat, a valódi tárgy a hordozónál) (D-046 szerint frissítve, 2026-11-30) |
| **Vendégjogosultságok** | vendégszintek a céhen kívülieknek: **látogató** (csak a nyitott termek), **vendégmester** (a közös műhely használata a céh meghívására, pl. szövetséges céh mesterembere), **szövetséges** (a szövetség tagjai, 8.2); időkorlátos meghívó, napló |
| Céhbank | rekeszek rangonkénti jogokkal, napi kivételi limittel, teljes naplóval |
| Fenntartás | a céhbankból; a tagi hozzájárulás önkéntes. Elhanyagolás: mint a háznál (3.4), semmi nem vész el; a céh megszűnésekor a tárgyak a betevőkhöz kerülnek vissza postán |
| Nyelők | fenntartás, céh-mesterremek, alapítványi adomány (T2 5.3): a céhek a gazdaság nagy, önkéntes nyelői |
| **Céhes rangsorok** | 8.6 |

**Jogosultságok (rangonként állítható, alapértelmezés) [J]:**

| Jog | Céhmester | Tiszt | Mester (céhrang) | Tag | Újonc | Vendégmester |
|---|---|---|---|---|---|---|
| Fokozat, modul, projekt indítása | ✅ | ✅ | – | – | – | – |
| Bútor, fal, festés szerkesztése | ✅ | ✅ | ✅ (kijelölt szobákban) | – | – | – |
| Közös műhely használata | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ (meghívás idejére) |
| Céhbank kivétel | korlátlan | napi limit | napi limit | kis limit | – | – |
| Anyag- és arany-hozzájárulás | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ (céh-kalákához) |
| Kiállítás a trófeateremben | ✅ | ✅ | ✅ | ✅ (saját trófea) | – | – |
| Meghívás, rangkezelés | ✅ | ✅ (Tagig) | – | – | – | – |

## 8. Közösségi rendszerek röviden [J]

### 8.1 Csapat
1–5 fő a dungeonökhöz (D-023: skálázva, NPC-társsal kitölthető), raid **rugalmasan 6–10 fő**, **Krónika-fokozat fix 8 fő**
[D · D-041]. Személyes loot, nincs „kill-steal”. **Csapatkereső:** a mécsesi hirdetőtábla és egy UI-lista, csatornákon át;
jelölhető szerep és „tanulós” címke a kezdőknek.

### 8.2 Céh
| Elem | Javaslat |
|---|---|
| Alapítás | **3 fő** (kis szervereken is életképes), kis díj; a Céhterem azonnal jár |
| Méret | 100 fő (mérés után 200) **[NY]** → 10/10. |
| Rangok | 5 alaprang, átnevezhető (7. táblázat) |
| Eszközök | céhtábla, naptár (raid-este), céhen belüli megrendelés (T2 4.3.5, díj nélkül), céhbank |
| Inaktív céhmester | 30 nap után a legrégebbi aktív tiszt kapja meg (értesítéssel) |
| Szövetség | két-öt céh közös csatornát és közös raid-naptárt nyithat (kis szervereken a raidhez) |

### 8.3 Barátok
Fiókszintű barátlista realmon belül (Nakama `user_edge`). A játékos dönti el, hogy a barátai lássák-e, melyik karakterével játszik.
A listáról: üzenet, csapatmeghívás, **házlátogatás** (a fiók házába, 2.4).

### 8.4 Chat
| Csatorna | Megjegyzés |
|---|---|
| Közeli, zóna, csapat, raid, céh, tiszti, suttogás | alapcsatornák |
| Kereskedés, csapatkereső | szerverszintű, lassú mód (1 üzenet / 30 s) |
| **Vándortűz** | kezdő- és segítőcsatorna önkéntes mentorokkal (8.5 „Vándorkísérő” cím) |
| Alkalmazkodó összevonás | kevés játékosnál (pl. < 100 CCU) a zóna- és régiócsatornák egyetlen „Elmora” csatornává olvadnak, hogy a chat ne legyen néma |

**Moderáció:** választható trágárságszűrő, némítás, letiltás, bejelentés az üzenet környezetével; új fiók: linkek és kereskedelmi
csatorna csak 24 óra után; a chatnapló megőrzése a GDPR szerint (TECH 6.4). A ház neve, címere és vendégkönyve is moderálható
(bejelentés, kényszer-átnevezés). A moderátori eszközöket a T10 (üzemeltetés) pontosítja.

### 8.5 Hírnév, címek, krónika (pillér 8)
| Fajta | Mit mér | Mit ad |
|---|---|---|
| Frakció-hírnév | 9 frakció rangjai (T6) | küldetés, árus, kozmetika, cím |
| Mesterhírnév | T2 4.3.3 | mesterjel-ikon, cím, cégér, Ágmester-tábla |
| Vándorrang | [D · D-037] 0–70, a mesteri szintek összege | cím, névkeret; **nem zár el tartalmat, és a házat sem** |
| Vendégszeretet | a kapuban gyújtott lámpások (2.4) | a **Házak tablója** (heti, negyedenként), „Vendégszerető” cím (a ház képviselő karakterének) |
| Mentorálás | segített kezdők (csapatban teljesített első dungeon) | „Vándorkísérő” cím |

A címek közül egy aktív a név alatt; a **szervertörténelmi címek** egyediek (csak egy ember vagy csapat kapja). Krónika-bejegyzés
jár: céh alapításáért, Céhudvar elkészültéért, céh-mesterremekért, raid- és Mélyülő-elsőségért. A ház és a céhház a krónika
**kiállítóhelye** (6., 7.), a Krónikacsarnok (T1 8.2) pedig a szerveré.

### 8.6 Céhek versengése harc nélkül – céhes rangsorok
**[D · D-035]** Nincs céhháború, ostrom és PvP-zóna. **[D]** A céhes rangsorok ötlete megmarad (CD 6.). A formák [J]:

| Forma | Mérés | Jutalom |
|---|---|---|
| Raid-elsőség | Krónika-fokozat (fix 8 fő) első teljesítése | krónika, céh-trófea, cím |
| Mélyülő-létra | a Mélyülő 1–10 legmagasabb fokozata, legjobb idő nélkül (T6) | rangsor, céhzászló-szegély |
| Évados hozzájárulás | a frakcióutakba adott hozzájárulás céhenként (T1 8.3) | krónika, évados céh-dísz |
| Alapítványi adomány | városi projektek (T2 5.3, karakterenkénti heti plafonnal) | név a projekt emléktábláján |
| Mesterség-rangsor | a tagok mesterhírneve és a teljesített megrendelések | Céhszövetség-tábla |
| Felfedezés | a tagok Vándornapló-százaléka, stílus- és recept-elsőségek | cím, kozmetika |
| Céh-mesterremek, Céhházak tablója | látogatói lámpások, évadonkénti közösségi szavazás | kozmetikai díj, krónika |
| Csapataréna (3v3) | önkéntes aréna (D-035) | szezonális címer |

## 9. Eltérések és jelzések (nem írtam felül csendben semmit)

| # | Mi | Hol | Teendő |
|---|---|---|---|
| 1 | A Unique házban való kiállítása **[NY]** (CD 7.). A T2 3.3.5 eddig „nem tehető házba”-ként írta, a T7 korábban kiállítást javasolt | `ITEMS_ECONOMY.md` 3.3.5 | **Kész (2026-11-30):** a T2 szövege [NY]-ként, a 10/11. pontra hivatkozva. **Eldöntve: D-045** – a T2 3.3.5 a szellemváltozatra hivatkozik (D-045 szerint frissítve, 2026-11-30) |
| 2 | A szerszámzat-bónusz (0/5/10) a T2-ben házhoz/céhházhoz kötött; itt hordozható, városi padbérrel (4.2). A D-044 („a városi műhely ugyanazokat az alapfunkciókat”) a hordozhatóság irányába mutat, de a bónusz sorsa nyitott | `ITEMS_ECONOMY.md` 4.5, 4.7.3, 10. | **Kész:** a T2-ben [J]-ként jelölve; CD-döntés: 10/6. |
| 3 | Kunyhó-fenntartás 120 helyett 60 (3.5) | `ITEMS_ECONOMY.md` 5.3, 8. | **Kész:** a T2-ben [J]-ként jelölve; CD-döntés: 10/5., QA-szimuláció |
| 4 | A T2 „kis ház / közepes / nagy” elnevezése a D-044 fokozataira cserélve; a Vándorkamra ingyenes | `ITEMS_ECONOMY.md` 5.3 | **Kész** |
| 5 | A T5 még céhháborút és ostromot említ; a D-035 ezt elvetette | `COMBAT_PVP.md` 5.1–5.3, 9. | TW/LP: „felváltva: D-035” jelölés (PROJECT_STATUS A-9) |
| 6 | A T4 7.2 „Ház: a T7 dönti el” | `CHARACTER.md` 7.2 | **Kész:** „fiók, realmenként 1 (D-044, D-045)” (D-045 szerint frissítve, 2026-11-30) |
| 7 | A T3 4.2 `house` táblájában `owner_kind` (karakter/céh) állt; a D-044 szerint a ház a fióké, a céhház külön | `TECH_ARCHITECTURE.md` 3.5, 4.2 | **Kész (LP, 50e9869):** javítva, a részletek a TECH 9.-ben |
| 8 | A „forgatás” (D-044, 4. pont) itt 90°-os, előre rajzolt irányokként értelmezve, mert a szabad szögű forgatás a D-009 (pixel-perfect) ellen menne | 5.1 | CD-megerősítés: 10/9. |
| 9 | A fejlécben korábban CD-pontosításként szereplő „több karakter nem jelent több házat” a D-044 első szövegével (karakterenkénti főotthon) ütközött; a CD módosítása (fiókonként 1 ház) ezt feloldotta | 2.5 | nincs teendő |
| 10 | Az új negyed-, fokozat- és tárgynevek közül csak a D-044 négy fokozatneve elfogadott; a többi [J] | 12. | WD: a D-044 GDD-bejegyzése után a `WORLD.md` szójegyzéke (a négy fokozatnév felvéve) |
| 11 | Az LP 9.8-as eltéréslistája (1–10) a T7 2. változatához képest: utcamodell és telek, kliensoldali vázlat, kulcs, fiókszintű plafon, átalakítható munkapad, a fejlett műhely és a fiók mesterfokai, szerszámzat elhanyagolt házban, Unique, ±16 px, alt-adatvédelem | `TECH_ARCHITECTURE.md` 9.8 | **Kész:** ez a változat mind a tízet átvette (2., 3.4, 4.3, 4.4, 4.6, 5.1, 5.6, 5.9, 6.) |
| 12 | A TECH 9.4.1 állapotfüggvénye szerint az elhanyagolt vagy alvó ház állomása **mindig** „hideg”; a T7 3.4 és 4.3 szerint a munkaállomás ott is működik, és **használat közben** „dolgozik”/„kész”, csak tétlenül hideg | `TECH_ARCHITECTURE.md` 9.4.1 | **LP:** a „hideg” ág csak akkor érvényes, ha nincs nyitott munka (a sorrend: dolgozik → kész → hideg → tétlen) |
| 13 | A T8 két kérdése: (8) melyik karakter mesterfoka határozza meg a fejlett műhelyt; (9) a házszerkesztő a régi E-C szövegre hivatkozik | `UI_UX.md` (a nyitott kérdések 8–9. sora, 4. szakasz) | **Válasz:** (8) a **fiók összes mesterfoka**, legfeljebb 3 (4.4 [D]); (9) a szakaszhivatkozások most már ehhez a változathoz igazíthatók. A `UI_UX.md` gazdája (AD + LP) frissítse |
| 14 | A TECH 9.4.1 [NY]: időigényes-e a gyártás. A ház mindkét esetben működik; a döntés a T2-é | `ITEMS_ECONOMY.md` 4. | WD (T2), később |

## 10. Döntésre vár (CD)

**Eldöntött kérdések (a 2. változat táblájából):**

| # | Kérdés | Állapot |
|---|---|---|
| E1 | A ház elhelyezése (E-A / E-B / E-C) | **Eldöntve: D-044** – instance-olt ház világbeli kapukkal és bejáratokkal, kívül látható homlokzattal, névvel és címerrel; az E-C közös utcája és negyed-példányai elvetve, a lakónegyed világépítő elem (2.) |
| E2 | Fokozatok és tulajdon | **Eldöntve: D-044** – Vándorkamra → Kunyhó → Ház → Udvarház, ingyenes Vándorkamra, méretkategóriák, **fiókonként 1 ház** (a CD módosítása), Vándorrang-kapu nélkül (D-037) |
| E3 | Szerkesztés (SZ-A / SZ-B / SZ-C) | **Eldöntve: D-044** – rács + finom eltolás, forgatás és tükrözés, rétegek, festés, fény, napszak, kert, interaktív bútorok, megosztható sablonok, 50 lépéses visszavonás; a méret kategóriához kötött |
| E4 | Fenntartás elmaradása | **Eldöntve: D-044** – nincs adósság és tárgyvesztés; elhanyagolt és alvó állapot (az összegek nyitottak: 5.) |
| E5 | Mesterség a házban | **Eldöntve: D-044** – mind a 8 a Vándorkamrában, saját interaktív állomás, a városi műhely azonos alapfunkciója, 4 állapot, a mesterfokú mesterség fejlett műhelye (fiókonként legfeljebb 3, D-040) |
| E6 | Grafikai cél | **Eldöntve: D-044** – 200 bútor + 5 regionális építőkészlet; előtte mintacsomag PixelLab MCP + Godot validálással |
| E7 | Céhház | **Eldöntve: D-044** – különálló rendszer; a közös építés, a rangsorok, a vendégjogosultságok és a trófeatermek ötlete a T7-ben marad |

**Nyitott kérdések és javaslatok:**

| # | Kérdés | Lehetőségek | Javaslat [J] |
|---|---|---|---|
| 1 | ~~A D-040 ütközésének ellensúlya (karakterenkénti ház, több karakter = több termelőhely)~~ | – | **Tárgytalan:** a CD módosítása szerint fiókonként 1 ház; a hozam a fiók egy házához tartozik (4.6) |
| 2 | ~~**Az 1 ház realmenként vagy fiókonként összesen értendő?** (2.5)~~ | realmenként 1 / fiókonként összesen 1, a többi realmon csak Vándorkamra | **Eldöntve: D-045** – realmenként (szerverenként) 1, `UNIQUE (realm_id, account_id)` (TECH 9.9/1.) (D-045 szerint frissítve, 2026-11-30) |
| 3 | ~~Lakótárs: összeköltözhet-e két fiók egy házba? (2.5)~~ | nem / igen, a termelőhely és a fejlett műhely összevonásával | **Eldöntve: D-045** – nincs lakótárs; a javaslat („igen”) elvetve (D-045 szerint frissítve, 2026-11-30) |
| 4 | **A fejlett műhely tartalma** (4.4) | csak látvány / **látvány + szociális funkciók** / gazdasági bónusz | **látvány + szociális funkciók:** többelemes, szabadon elrendezhető műhely, 3 variáns, díszítés, mesterjel, Mester → Ágcsúcs → Hírnév szintek, munkadarab-állvány; „Rendelj tőlem”, javítópad, házi inas. **Gazdasági bónusz nincs** (D-023) |
| 5 | **A fenntartás összegei** (3.5) | T2: 120/300/600 / **60/300/600** | **Vándorkamra 0, Kunyhó 60, Ház 300, Udvarház 600**; QA-szabály: a kunyhó a II. sávú alkalmi játékos heti bevételének ≤ 25%-a; elhanyagolt 2 hét, alvó 8 hét után |
| 6 | **Hordozható szerszámzat és padbér** (4.2) | a szerszámzat-bónusz csak házban (T2 mostani szövege) / **hordozható szerszámzat, városi padbérrel** / a műhely-tag megszűnik | **hordozható, padbérrel:** a ház kényelem és látvány, nem gazdasági kényszer (D-023), és így teljesül a D-044 „azonos alapfunkció” szabálya |
| 7 | **Ad-e a ház saját bónuszt** (pl. „pihent” mesterség-XP)? | semmit / csak olyat, ami a fogadóban is jár / házkiváltságot | **semmit, ami csak a házban jár**; ha lesz pihenés-bónusz, a fogadó is adja |
| 8 | **Bolti díszítő témák** (5.7) | **csak dísz-témák, a díszkatalógus legfeljebb 20–40%-a** / semmi házas a boltban | **csak dísz-témák**, legalább 60% csak játékból (T2 6.5), minden bolti kollekcióhoz játékból szerezhető darab; munkaállomás, fejlett műhely, trófea, tároló, modul, fokozat soha (D-033) |
| 9 | A „forgatás” értelmezése (5.1) | **90°-os, előre rajzolt irányok + tükrözés** / szabad szögű forgatás | **90°-os irányok**: a szabad szög a pixel-perfect renderelést (D-009) sértené |
| 10 | **Céhméret és versengés** (7., 8.2, 8.6) | **3 fős alapítás, 100 fő (mérés után 200), nem harci versengés-csomag** / nagyobb küszöb, kisebb méret | **a javaslat:** 3 fő, Céhterem ingyen, versengés raid-elsőséggel, Mélyülővel, építéssel, adománnyal, mesterséggel (D-035) |
| 11 | ~~**A Unique tárgy kiállítása a házban és a céhházban** (6., CD 7.)~~ | (a) nem tehető házba (T2 3.3.5) / (b) csak a hordozó, csak kiállításként, kölcsönzés nélkül | **Eldöntve: D-045** – a házban a Unique **szellemváltozata** állítható ki, a valódi tárgy közben a hordozónál marad, ugyanúgy használható (6.). A céhház trófeaterme: ugyanez, **D-046** (7.); visszatéréskor az egykori hordozó emlékeként marad (D-046) (D-046 szerint frissítve, 2026-11-30) |

## 11. Átadások

- **Lead Programmer** (a TECH 9. a T7 3. változatával már egyezik; a maradék kis igazítások):
  - **állapotfüggvény (9. pont 12.):** elhanyagolt vagy alvó házban is „dolgozik”/„kész”, ha van nyitott munka; „hideg” csak tétlenül;
  - **kijelölt karakterek:** a képviselő karakter (TECH 9.2.1) mellett egy lista azokról a saját karakterekről, akiknek a
    karakterfala és trófeái a vendégnek látszanak (2.5, 6.);
  - **homlokzat-helyek kiválasztási sorrendje** (a TECH 9.1.5 [NY]-ra a WD javaslata): saját ház → barátok és céhtársak →
    Házak tablója → véletlen nyitott házak (2.2);
  - **falak és padló:** felületadat, anyagfogyasztás nélkül; a festés a festéket fogyasztja (5.3, 5.4);
  - **szerszámzat:** a minőségképlet műhely-tagja a szerszámzatból jön (TECH 9.4.2) – ez egyezik a T7 [J] javaslatával, a CD
    döntéséig (10/6.) nyitott;
  - **`house_tiers.json` adatai a WD-től:** fokozatok, keretek, állomás-helyek (Vándorkamra ≥ 8), fenntartás, az elhanyagolt (2 hét)
    és az alvó (8 hét) küszöb, a „hideg” küszöb (14 nap), az eltolás tartománya (±16) – mind [J].
- **Art Director:** a mintacsomag asset-kártyái (5.8: A–E), a sorrend és a P-1 – P-13 elfogadási feltételek; cutaway belső falak;
  a 4 állapot vizuális nyelve (a hideg és a tétlen megkülönböztetése); kompakt alapállomások; 5 munka-mozdulat oldalnézetben
  (paper doll eszközréteggel); ülő és fekvő póz; a mintacsomag 1. lépésének összevonása a P2-próbával (ART_AUDIO 4.2, F-002); az
  irányos objektum-eszköz kiválasztása a PixelLab MCP-dokumentáció alapján [E]. **A gyártás a PixelLab-előfizetés után indul.**
- **QA:** kert- és modulhozam a 15–20%-os plafonhoz; a fenntartás a bevétel arányában (3.5); a padbér és a házfenntartás egyenértéke
  (4.2); a mintacsomag P-3, P-5, P-6 mérései (képernyőkép, útkeresés).
- **Technical Writer:** D-044 rögzítése a GDD-ben (a CD szövege + a módosítás: fiókonként 1 ház); a `PROJECT_STATUS.md`
  „Döntésre vár” listájába a 10. pont nyitott kérdései (2–11).

## 12. Új fogalmak

A D-044 által elfogadott nevek bekerültek a `WORLD.md` szójegyzékébe; a többi javaslat, a CD döntése után kerül oda.

| Fogalom (HU) | EN-javaslat | Jelentés | Állapot |
|---|---|---|---|
| Vándorkamra, Kunyhó, Ház, Udvarház | Wayfarer's Room, Cottage, House, Manor | Házfokozatok (3.1) | **[D] D-044** |
| Lakónegyed, negyedkapu, homlokzat-hely, címerfal | Quarter, quarter gate, facade slot, crest wall | A házak világbeli kapui és kirakata (2.2–2.3) | [J] |
| Kamraajtó | Room door | Fogadóbeli bejárat a saját házba (2.2) | [J] |
| Mohaporta, Lámpássor, Hullámsor, Cölöpkert, Parázsudvar, Céhsor | Mossgate, Lamplight Row, Wave Row, Stiltgarden, Embercourt, Guild Row | A lakónegyedek és a céhnegyed (2.3, 7.) | [J] |
| Tűzhelyláng, házszentelés | Hearthflame, hearth-blessing | A ház szíve, a lámpásőrzők szertartásával meggyújtva (1.) | [J] |
| Alapállomás, mestersarok, mesterműhely, műhelygazda | Basic workstation, master's corner, master workshop, workshop master | Munkaállomás-fajták és a fejlett műhely gazdája (4.3–4.4) | [J] (a fejlett műhely léte: [D]) |
| Céhterem, Céhház, Céhudvar | Guild Room, Guildhall, Guild Court | Céhház-fokozatok (7.) | [J] |
| Vendégmester | Guest master | Céhen kívüli mesterember a közös műhelyben (7.) | [J] |
| Kaláka, kalákakő | Kaláka (barn-raising), raising stone | Közös építés és emlékköve (3.3) | [J] |
| Padbér | Bench rent | A városi műhely óradíja a saját szerszámzattal (4.2) | [J] |
| Házi inas | Workshop apprentice | Kozmetikai NPC, aki a műhelyben „dolgozik” (4.4) | [J] |
| Leletpolc | Find shelf | A gyűjtő mesterségek ritka leleteinek kiállítója (4.5) | [J] |
| Bútorraktár | Furniture store | A le nem rakott bútorok tárolója (4.7) | [J] |
| Dérkő-telér, gombapince, szénboksa | Rimestone vein, mushroom cellar, charcoal clamp | Házi gyűjtőmodulok (4.6) | [J] |
| Mintadarab | Display replica | Stat nélküli kiállítási másolat (4.7) | [J] |
| Krónikalap, Krónikafal, karakterfal | Chronicle page, Chronicle wall, character wall | Trófeák és kiállítóhelyek (6.) | [J] |
| Szellemváltozat | Ghost replica [J] | A Unique statok nélküli, nem használható, nem átadható kiállítási másolata a házban; a valódi tárgy a hordozónál marad (6.). **[J] Egységes elnevezés:** a T2 3.3.7 „árnyékmásolata” (az egykori hordozó stat nélküli másolata) ugyanennek a másolatnak az „egykori hordozó” állapota; javaslat, hogy minden dokumentum a CD szavát, a **szellemváltozatot** használja, az „árnyékmásolat” pedig ennek a régi neve legyen (a T2 gazdája nevezze át) (D-045 szerint frissítve, 2026-11-30) | **[D] D-045** (a fogalom); az elnevezés egységesítése [J] |
| Céh-mesterremek | Guild masterwork | Közös, hetekig épülő kozmetikai projekt (7.) | [J] |
| Házak tablója, Vendégszeretet | House Board, Hospitality | Látogatói lámpások alapján heti lista és hírnév (8.5) | [J] |
| Vándortűz, Vándorkísérő | Wayfire, Wayguide | Kezdő chatcsatorna és mentorcím (8.4–8.5) | [J] |
