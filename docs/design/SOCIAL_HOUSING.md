# Közösség és házak – tervezési javaslat (T7)

> **Tulajdonos:** World Designer (a technikai részt – 5.8 – a Lead Programmer pontosítja). **Állapot:** tervezési javaslat a CD-nek,
> **semmit nem rögzít**. A CD a változatok közül választ, a döntést a Technical Writer veszi fel a GDD-be (D-xxx).
> **Keretek:** pillér 4–6, 8, 12; D-017 (B+ méretrend), D-023 (segítség előny, nem feltétel), D-028 (stílus csak az Örökmécsesnél),
> D-030 – D-035 (különösen D-033: a bolt csak kozmetika + karakterhely; D-035: nincs PvP-zóna és céhháború).
> **A CD 2026-11-30-i pontosításai, amelyekhez a dokumentum igazodik:** (1) a Unique nem adható át (D-040). *Javaslat – CD-jóváhagyásra vár:* házban és céhházban
> **csak kiállítható**, nem kölcsönözhető; (2) a fizetős karakterhely semmilyen gazdasági vagy fejlődési előnyt nem adhat: **több karakter
> nem jelent több házat, műhelyt vagy termelőhelyet**; (3) mesterfok: karakterenként 2, fiókonként 3; (4) a Vándorrang 0–70, nem ad
> statot, és nem zárhat el tartalmat; **a ház fejlesztése sem kötődik hozzá**; (5) a dungeon-létra neve „Mélyülő 1–10”; (6) a raid
> rugalmas 6–10 fős, a Krónika-fokozat fix 8 fős.
> **Párdokumentumok:** `ITEMS_ECONOMY.md` (T2: mesterségek, mesterágak, mesterjel, nyelők, 6. bolt), `WORLD_LORE.md` (T1),
> `CONTENT.md` (T6), `TECH_ARCHITECTURE.md` (T3: instance, `house` tábla, csatornák), `CHARACTER.md` (T4), `ART_BIBLE.md` (7.6).
> **Utolsó frissítés:** 2026-11-30
>
> Jelölés: **[E]** = elfogadott irány (D-xxx) · **[K]** = kánon · **[J]** = új javaslat, CD-jóváhagyásra vár. Minden szám **javaslat**;
> a végleges értékeket a QA balansztesztje után rögzítjük.

**A CD kérése (2026-11-30, saját szavai):** „a saját házakat hogy lehetne a legjobban megoldani? a saját mesterségeket mindig lehessen
a saját házban is művelni és legyen is látványa, saját házat is minél jobban lehessen szerkeszteni”. Ebből három követelmény lett:
**(K1)** minden mesterség művelhető a saját házban, **(K2)** látványosan, **(K3)** a ház a lehető legszabadabban szerkeszthető.

## 0. Összefoglaló

| Téma | Javaslat röviden | Fejezet |
|---|---|---|
| Elhelyezés | **Hibrid:** régiónként egy lakónegyed, élő, közös „utcával” és homlokzatokkal; a belső tér instance. A negyed példányokra oszlik, így nincs telekhiány, és kevés játékosnál sem üres | 2. |
| Tulajdon | **Fiókonként és realmenként 1 ház** (CD 2); minden karakter használja, a karakter saját szobát kaphat benne | 2.4 |
| Fokozatok | Vándorkamra (ingyenes) → Kunyhó → Ház → Udvarház, modulokkal (szoba, emelet, pince, műhelyszárny, kert, méhes, gombapince…) | 3. |
| Mesterség otthon | Mind a 8 mesterség művelhető **már a Vándorkamrában is**; a nagyobb házban saját, animált, a mesterfokkal **látványosan bővülő** munkaállomások. A gazdasági érték **ugyanaz**, mint a városi műhelyben (D-023) | 4. |
| Szerkesztés | **Rács + finom eltolás:** 32 px-es rács, ±16 px-es pixel-eltolás, 4 irány + tükrözés, 8 réteg, szabadon húzható belső falak, festés, fény, kert, sablonok, visszavonás | 5. |
| Bolt (D-033) | Csak díszbútor-témák; **a ház, a telek, a munkaállomás, a mesterfok-megjelenés és a trófea soha** | 5.7 |
| Trófeák | Ereklye-kiállítás (csak a hordozóé, csak kiállítás), árnyékmásolat, raid- és krónika-trófeák, címfal: a ház a karakter életrajza | 6. |
| Céhház | Ugyanez közösségi léptékben: közös műhely, kaláka-projektek, trófeaterem, jogosultságok; versengés harc nélkül (D-035) | 7. |
| Közösség | Csapat, céh (3 főtől), barátok, alkalmazkodó chat, hírnév és címek, krónika | 8. |

## 1. Alapelvek

| # | Elv | Mit jelent |
|---|---|---|
| H-1 | **Otthon, nem kötelesség** (D-023) | Ami a házban gazdaságilag számít (recept, minőség, műhelybónusz), az a városban is elérhető ugyanazon az értéken. A ház kényelem, látvány és identitás |
| H-2 | **Látszik a munka** (K2, pillér 8) | A műhely a mesterfokkal nő, a homlokzat elárulja a mesterséget, a falon a karakter története van |
| H-3 | **Szabad, de reális szerkesztés** (K3) | Rácsra épülő, pixelpontos rendszer; amit a motor és az art-pipeline elbír |
| H-4 | **Nincs fizetős erő** (D-033, CD 2) | A ház, a méret és a funkció nem vásárolható pénzért, és több karakterhely sem ad több házat vagy termelőhelyet |
| H-5 | **A fenntartás nyelő, nem büntetés** (T2 5.3) | Elhanyagolt házból semmi nem vész el: se bútor, se tárgy, se a telek |
| H-6 | **Kevés és sok játékos** | A negyed mindig élőnek látszik, és sosincs telekhiány |
| H-7 | **Gyárthatóság** | Moduláris készletek, PixelLab-eszközök, adatvezérelt bútor- és állomásdefiníciók |

**Lore-keret [J]:** minden ház szíve a **tűzhelyláng**, amelyet a lámpásőrzők a legközelebbi szent lángról gyújtanak meg a
„házszentelés” kis szertartásán. A kötött vándor ezzel nem köti magát a házhoz: az újraéledés helye és a stílusváltás (D-028) marad a
mécseseknél. A ház a Három Erő kicsiben: a Láng a tűzhely és a kohó, a Fonat a kert és a gombapince, a Dér a pince, a jégverem és a
kőfal. A berendezés így a világ nyelvén beszél.

## 2. Saját ház – elhelyezés

### 2.1 Változatok

| | **E-A: Teljes instance** | **E-B: Nyílt világú telkek** | **E-C: Hibrid – közös utca + instance-belső** (javasolt) |
|---|---|---|---|
| Működés | A ház egy ajtó a városban; belépéskor saját instance-ba kerülsz (telek + ház + kert) | A telkek egy valódi zónában vannak, mindenki házai egymás mellett állnak, véges számban | Régiónként egy **lakónegyed** (zóna); a negyed **negyed-példányokra** oszlik (16 telek/példány). Az utcán a homlokzatok és az előkertek látszanak, a belső tér (és a hátsó kert) instance |
| Kevés játékos | ✅ nincs üres utca, mert nincs utca | ❌ üres telkek, „szellemváros” | ✅ az üres telkeken NPC-háztartások élnek (kertész, mosónő, gyerekek), egy példány mindig megtelik |
| Sok játékos | ✅ korlátlan | ❌ telekhiány, spekuláció, telekvadászat | ✅ új negyed-példány nyílik (mint egy csatorna, TECH 3.3), korlátlan |
| Szomszédság, közösség | ❌ nincs | ✅ erős | ✅ erős: a barátok és a céh egy példányt választhatnak |
| Látvány kívülről (K2) | ❌ csak belül | ✅ | ✅ cégér, kémény, udvar, kert az utcáról is látszik |
| Szerkesztési szabadság | ✅ teljes | ⚠️ a külső kötött (térképkorlát) | ✅ belül teljes, a homlokzat sablonból, korlátozott |
| Technika | egyszerű (TECH 3.5) | nehéz: sok egyedi objektum egy élő zónában, interest management | közepes: az utca zóna, a homlokzatok adatból töltődnek; a belső a meglévő instance-host |
| Art-költség | belső készlet | belső + külső készlet | belső + **régiónként 1 homlokzat-készlet** |

**Javaslat: E-C.** Megtartja a szomszédság élményét, kiküszöböli a telekhiányt, és a ház mesterség-látványa az utcáról is látszik.
Az E-A az olcsó tartalék: ha az M-fázisban az utca-zóna drága, a negyed-példány ideiglenesen „csak kapu” lehet.

### 2.2 A lakónegyedek [J]

Az indulásnál 5 negyed (a CONTENT 8.2 javaslata szerint 5 régió indul), mindegyik a régió kultúrájának építészetével (5 építőkészlet).

| Negyed [J] | Város / régió | Építészet (homlokzat-készlet) | Hangulat |
|---|---|---|---|
| **Mohaporta** | Lámpásvölgy széle, Mohaszél | gerendaváz, szalmatető, mohos kő (a meglévő `village` stílus) | patak, lámpások, erdőszél |
| **Lámpássor** | Mécsvár, Kalászföld | vakolt fal, piros cseréptető, lámpáskarok | városi, nyüzsgő, a Nagy Láng fénye |
| **Hullámsor** | Révhaza, Révpart | kő és kötél, kék-fehér ablakkeret, móló | sirályok, kikötő, kereskedők |
| **Cölöpkert** | Fonókert, Sóhajláp | cölöpház, nádtető, függőhidak, világító moha | köd, lassú víz, gombakertek |
| **Parázsudvar** | Üllőkő, Hamuhegység | fekete kő, kovácsoltvas, hőforrás | izzás, hamu, kalapácsszó |

A választott negyed csak **megjelenés és hangulat**; funkcióban egyformák. Költözés: az első ingyenes, utána díj (nyelő, 3.4). A berendezés
költözéskor megmarad (a belső tér független a negyedtől).

### 2.3 Látogatás és szomszédság

| Elem | Szabály (javaslat) |
|---|---|
| Belépés | a negyed kapujánál kereső (név, céh, barát), vagy közvetlenül a barátlistáról és a céhlistáról (utazás a negyed kapujáig a szokásos mécses-díjjal) |
| Jogosultság | tulajdonosonként: **zárt / barátok / céh / nyitott**; a belső és a műhely külön állítható |
| Offline látogatás | a ház a tulajdonos távollétében is látogatható (az instance adatbázisból töltődik) |
| „Nyitott kapuk” | a mécsesi hirdetőtáblán és a negyed kapujánál napi lista a nyitott házakról |
| Lámpás a kapuban | a látogató egy kis lámpást gyújthat a ház előtt (heti egy házanként): ez a „tetszik”, a Házak tablójára kerül (8.5) |
| Vendégkönyv | a látogató egy sort írhat (moderálható, a tulajdonos törölheti) |
| Kevés játékosnál | egy negyed-példány 16 telek; az üres telkeken NPC-háztartás, „Kiadó” táblával. Új példány csak akkor nyílik, ha a meglévők megteltek |
| Sok játékosnál | a negyed-példányok számozottak („Lámpássor 3.”); a barátok és a céh közös példányt kérhetnek (meghívó) |
| Látogatói létszám | instance-onként 40 fő (házibuli), a céhházban 80 (mérés után) |

### 2.4 Tulajdon: fiókszintű ház (CD 2)

- **Fiókonként és realmenként egy ház.** A fiók minden karaktere belép, használja a műhelyt és a tárolót. Így a fizetős karakterhely
  nem ad több házat, műhelyt, kertet vagy termelőhelyet. A kert és a termelőmodulok hozama **fiókszintű** (4.4).
- **Karakterszoba:** minden karakter kijelölhet egy szobát (vagy sarkot) „a sajátjának”: ott az ő trófeái, címei és ereklye-kiállítása
  látszik (6.), mert ezek karakterhez kötöttek.
- **Közös ház (lakótárs) [J]:** két fiók összeköltözhet (egy ház, két tulajdonos, közös fenntartás). Ettől **egyik sem kap** több
  termelőhelyet: a lakótárs a saját házát adja fel (az alvó állapotba kerül, 3.4).

## 3. Méretek és fejlesztés

### 3.1 Fokozatok

A szoba-modul **7×6 cella** (32 px-es rács), mert a PixelLab `create_room` is ilyen szobát ad (5.7). A belső méretek ebből épülnek.

| Fokozat | Belső alapterület | Szintek | Telek (utca + hátsó kert) | Berendezési keret | Munkaállomás-hely | Fenntartás / hét (T2) | Megszerzés |
|---|---|---|---|---|---|---|---|
| **0. Vándorkamra** | 1 szoba (7×6) | – | nincs (a fogadó emeletén) | 60 tárgy | 1 átalakítható munkapad + virágláda | **0** | „Az első tűzhely” kis küldetés a kezdő régióban |
| **1. Kunyhó** | 2 szoba (≈ 14×6) | földszint | 10×8 cella, előkert + kis kert | 200 | munkapad + 3 önálló állomás | 120 (lásd 3.5) | telekár 2 000 + építőanyag |
| **2. Ház** | 4–5 szoba (≈ 21×12) | + pince **vagy** padlás | 14×10, kert 8×6 | 450 | + műhelyszárny: 6 állomás | 300 | +6 000 + építőanyag |
| **3. Udvarház** | 8–10 szoba (≈ 28×18) | + emelet + pince | 20×14, udvar, kert 12×8 | 900 | + második szárny: mind a 8 mesterség önálló állomása + kiegészítők | 600 | +12 000 + építőanyag |

- **Nincs Vándorrang- vagy szintkapu** (CD 4). A fokozatot arany és építőanyag nyitja, plusz egy-egy rövid „építési” küldetés
  (a házszentelés, az ácsmesterrel való alku), amely egyedül is teljesíthető.
- **A bolt nem ad** házat, telket, fokozatot, modult, állomást vagy berendezési keretet (T2 6.3, D-033).
- **Az anyag máshonnan is beszerezhető:** az építőanyag (kőtömb, gerenda, deszka, cserép, textil) játékostól vagy drágábban az
  ácsmester NPC-től is megvehető (D-023). Így az építkezés tartós kereslet a Bányásznak, az Erdésznek, a Fafaragónak és a Szabónak (T2 4.7).

### 3.2 Modulok (a fokozat keretén belül)

| Modul | Legkisebb fokozat | Mit ad | Költség (javaslat) |
|---|---|---|---|
| Plusz szoba (7×6) | Kunyhó | alapterület a keretig | 800 + 40 deszka + 20 kőtömb |
| Pince | Ház | sötét, hűvös szint: gombapince, jégverem, kőfal-telér (4.4) | 2 500 + 60 kőtömb |
| Padlás | Ház | szárítópadlás, tároló, hálósarok | 1 500 + 60 deszka |
| Emelet | Udvarház | második szint, lépcsővel (a helye szabad) | 4 000 + gerenda, cserép |
| Műhelyszárny | Ház | 3 önálló munkaállomás-hely + kémény | 2 000 + vasalás (Kovács) + deszka |
| Kert-bővítés | Kunyhó | +4×4 ágyás-cella | 600 + kerítéselem |
| Méhes, halastó, üvegház, szénboksa | Ház | gyűjtő- és hobbimodul (4.4) | 1 000–3 000 + anyag |
| Házi stand | Kunyhó | árusítás az előkertből (T2 5.8); beleszámít a fiókonkénti 2 standba | 500 |
| Trófeaterem | Ház | külön fali- és talapzat-keret (+60) a 6. fejezethez | 2 000 |

### 3.3 Kaláka: közös építés [J]

Az építőanyagot **más játékosok is behordhatják**. Ha egy fokozatot vagy modult legalább 3 másik fiók anyaga segített felépíteni, a ház
**kalákakövet** kap a segítők nevével (kozmetika, a kertbe tehető). Ez nem olcsóbb és nem gyorsabb, csak közösebb (D-023: előny, nem
feltétel). Az építés azonnali, ha az anyag megvan: valós idejű várakozás nincs.

### 3.4 Fenntartás és elhanyagolás (T2 5.3, nem büntető)

| Állapot | Mikor | Mi történik | Mi NEM történik |
|---|---|---|---|
| Aktív | a fenntartás fizetve (előre legfeljebb 12 hétre a **házpénztárba**) | minden működik | – |
| Elhanyagolt | 2 hét elmaradás (T2) | a házi műhelyben a szerszámzat-bónusz szünetel (a városi pad továbbra is adja, 4.2), a kert nem terem, a munkaállomások „hideg” állapotba kerülnek (látvány!) | bútor, tárgy, trófea, telek nem vész el, a ház belülről használható |
| Alvó | 8 hét elmaradás | a homlokzat „lakatlan, de gondozott” NPC-házként látszik, a telek a negyed-példányban fennmarad | **nincs felhalmozott adósság**; az újraélesztés egyhetes díj |

Elhanyagolt vagy alvó házban az ereklye-kiállítás automatikusan a hordozó bankjába kerül, hogy az ereklye kezelése (T2 3.3) ne
függjön a háztól.

### 3.5 Jelzés a T2 számaihoz

A T2 kunyhó-fenntartása (120 arany/hét) a III. sávú referencia-játékos heti bevételének (≈ 600) kb. 20%-a, egy II. sávú alkalmi
játékosénak viszont 50% fölött van. Javaslat: **kunyhó 60**, ház 300, udvarház 600, és QA-szabály: a kunyhó fenntartása a II. sávú
alkalmi játékos heti bevételének legfeljebb 25%-a. Ezt a T2-ben nem írtam át, csak jelzem (9. pont).

## 4. Mesterség a házban (K1, K2)

### 4.1 Garancia: minden mesterség, minden fokozatban

- **Átalakítható munkapad [J]** (minden ház alapja, a Vándorkamrában is): egyetlen pad, amely mind az 5 készítő mesterség receptjeit
  kezeli. A látványa a választott mesterséghez alakul (állapot: üllő-, gyalu-, varró-, lepárló-, ékszerész-állapot; PixelLab
  `create_object_state`). Így a kezdő játékos is otthon dolgozhat, és rögtön látja a mesterségét.
- **Önálló munkaállomások** (Kunyhótól): mesterségenként saját, nagyobb, animált berendezés, amely a mesterfokkal bővül (4.3).
- **Gyűjtő mesterségek otthon:** feldolgozás és kis termelőmodulok (4.4). A ritka alapanyag a világban marad (pillér 2).

### 4.2 Városi műhely, házi műhely, céhház-műhely: azonos alapfunkció (D-023)

A T2 4.5 minőségképletében a „műhely (0/5/10)” tag a **műhely-szerszámzatból** jön, és a T2 szövege a házhoz és a céhházhoz köti.
Ha ez így maradna, a ház gazdaságilag kötelező lenne. Javaslat: **a szerszámzat hordozható tárgy**, amely bármely padra felszerelhető.

| Funkció | Városi műhely (Céhszövetség-csarnok) | Saját házi műhely | Céhház-műhely |
|---|---|---|---|
| Receptek, kísérletezés | mind | mind | mind |
| Szerszámzat-bónusz (0/5/10) | ✅ a saját szerszámzattal, **padbérrel** (kis óradíj, nyelő) | ✅ padbér nélkül, aktív háznál | ✅ |
| Céh-bónusz (+3, ha ≥ 3 különböző ágcsúcs, T2 4.3.4) | – | – | ✅ (T2 javaslata) |
| Tárolóhoz közvetlen hozzáférés | bank | házi tároló | céhbank (jogosultsággal) |
| Megrendeléstábla | ✅ | ✅ postaláda | ✅ |
| Látvány, kiállítás, hírnév | – | ✅ (4.3, 6.) | ✅ |

A házi műhely előnye tehát a **kényelem, a látvány és a büszkeség**, nem a jobb termék. A padbér és a házfenntartás egy rendszeresen
otthon dolgozó játékosnál nagyjából kiegyenlíti egymást.

### 4.3 Munkaállomások: látvány, állapotok, fokozatok

**Állapotok (minden állomáson):** **tétlen** (lassú ambient hurok: parázs, csöpögés) · **dolgozik** (teljes animáció, részecske,
fény, hang; a karakter munka-animációja) · **kész** (rövid záróeffekt, a termék az állomáson marad, amíg el nem veszed: kard gőzölög a
vályúban, fiola világít) · **hideg** (elhanyagolt ház vagy 14 nap használat nélkül; statikus, szürke).
**Fokozatok:** **F1 Inas** (szint 1–5) · **F2 Mester** (mesterfok, 6–8) · **F3 Ágcsúcs** (9–10, ág-specifikus kiegészítő) ·
**F4 Hírnév** (Nagymester/Ágmester, presztízs-díszítés). Az F2–F3 kinézetét a mesterfok **nyitja**, az elemeket a Műhelyépítő ág
(Fafaragó) vagy drágábban az NPC készíti. A fokozat **csak látvány**: a gazdasági bónusz a szerszámzaté (4.2).

| Mesterség | Munkaállomás (lenyomat, cella) | Dolgozik (animáció) | Részecske, fény, hang | F2 Mester | F3 Ágcsúcs-kiegészítő | F4 Hírnév |
|---|---|---|---|---|---|---|
| **Kovács** | kovácstűz fújtatóval (2×2), üllő (1×1), edzővályú (1×1) | a fújtató pumpál, a tűz fellobban, a vas fehérre izzik | szikra minden ütésre, narancs pulzáló fény, gőz a vályúból; kalapácsritmus | köszörűkő, szerszámfal | Fegyverkovács: fegyverállvány + edzőkemence · Páncélkovács: páncélbábu + szegecselőpad · Szerszám- és javítómester: javítópad (a látogató itt kérhet javítást) | aranyveretes üllő, krónikazászló |
| **Fafaragó** | gyalupad (2×1), lábhajtós eszterga (1×1) | a gyalu siklik, az eszterga forog | forgács hull és megmarad a padlón (eltakarítható dísz), porszem a fénycsíkban | faragóbak, deszkaállvány | Íjász-mester: íjhajlító sablon + íjfal · Botfaragó: botfaragó állvány, fókuszfa-csemete · Műhelyépítő: tervezőasztal makettekkel | faragott címer a kapu fölé |
| **Szabó** | szövőszék (2×1), varróasztal (2×1), próbababa (1×1) | a vetélő ide-oda fut, a szövet nő | fonalpihe, lengő anyag, gyertyafény; a szövőszék kattogása | festőkád, vég-állvány | Bőrvarga: cserzőkeret · Posztós: nagy szövőszék · Divatmester: kirakat-próbababák (divatbemutató) | hímzett céhzászló |
| **Alkimista** | lepárló (1×2), üst a tűz felett (1×1), fiolapolc (fali) | buborékol, színes gőz száll, a csőben csöpög | a folyadék színe a recepté (zöld, kék, borostyán), lágy színes fény, bugyogás | keverőasztal, szárított növénykoszorúk | Gyógyszerész: világító fiolasor · Fegyverolaj-mester: olajprés · Festékmester: színes festékkádak | színváltó üvegkupola |
| **Ékszerész** | ékszerészasztal nagyítóval (1×1), lábhajtós csiszolókorong (1×1) | a korong forog, a kő csillan | szikra a korongon, fehér fókuszlámpa, csillanás a kész ékszeren | olvasztótégely, bársonyvitrin | Gyűrűmíves: forgó gyűrűvitrin · Jegyvéső: vésőpad rúnafénnyel (a jegy színe) · Kőcsiszoló: kristálycsiszoló, katalizátor-tégely | kristálycsillár a műhely fölött |
| **Füvesember** | ágyások (1×1 cellák), szárítópadlás-keret | ültetés, öntözés, betakarítás | a növény nő (3–4 állapot), pillangók, harmat reggel | üvegház (télen is terem) | méhes (viasz az Alkimistának) · gombapince (a fonathallgatók tanítják) | virágzó lugas |
| **Erdész** | facsemete-liget (fák: csemete → fiatal → kifejlett, B+ méret), faszárító szín (2×2) | gyantacsapolás, deszkarakás | lombhullás, fűrészpor, gyantacsepp | szénboksa (faszén a Kovácsnak; füst) | öreg fa a kertben (kizárólag dísz, C-méret) | faragott kapu a kertbe |
| **Bányász** | ércválogató asztal + mosóvályú (2×1) | érc mosása és válogatása | víz csobog, csillanó ércszemcse | zúzómalom vízikerékkel (udvar) | dérkő-telér a pincefalban (4.4) | kristálydrúza-kiállítás |

**Hobbik** (T2 4.1, korlát nélkül): konyha kemencével (égő/kialudt állapot), halastó, hangszerek. Ugyanaz a rendszer, kevesebb fokozattal.

**A karakter munka-animációja.** A karakter mindig az állomás **oldalán** áll vagy ül (a „munkahely-cellán”), ezért elég **egy irány
(oldalnézet) + tükrözés**. Öt alapmozdulat fedi le mind a 8 mesterséget: **kalapál** (Kovács, Bányász), **húz-tol** (gyalu, fűrész,
vetélő), **ülő kézimunka** (varrás, csiszolás, vésés), **kever-önt** (Alkimista, konyha), **térdel-kapál** (kert, liget). Az eszköz
külön paper-doll réteg (T4 1.2), így az öt mozdulat 6–8 kockával, testalkatonként kb. 40 képkocka.

**A ház tükrözi a mesterséget – az utcáról is (E-C):**

| Jel | Példa |
|---|---|
| Cégér | a fő mesterség jele, a keret a fokozattal nő (F1 fa, F2 vas, F3 ág-embléma, F4 aranyozott) |
| Kémény | Kovács: szikrás sötét füst · Alkimista: a legutóbbi főzet színes füstje · Fafaragó: vékony fehér füst |
| Udvar | Erdész: farakás · Bányász: érckupac · Szabó: száradó vásznak · Füvesember: kert |
| Ablakfény | a dolgozó állomás fénye kiszűrődik (narancs, zöld, fehér) |

**Házi inas [J]:** az F2 fokozattól egy kozmetikai NPC-inas járja a műhelyt, és a tulajdonos távollétében „dolgozik” (animációk, nem
termel). A látogató így élő műhelyt lát. Csak játékból szerezhető, nem a boltban.

### 4.4 Gyűjtőmodulok és a gazdasági egyensúly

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

- **Plafon:** a házi termelés fiókonként (CD 2) legfeljebb a gyűjtő mesterség heti mennyiségének **15–20%-a** (aktív gyűjtéssel mérve,
  QA). A kert „csepegtet”, nem helyettesíti a világot.
- **Nincs napi kötelesség:** a növény nem hal el, ha nem öntözöd (az öntözés csak +1 hozamot ad), a betakarítatlan termés megvárja a
  tulajdonost.
- **A feldolgozás nem házkiváltság:** a dúsítás, az érlelés és a szárítás a városi műhelyben is elérhető padbérrel (4.2).

### 4.5 Kész termékek kiállítása

- **Kiállítók:** fegyverállvány, páncélbábu, polc, vitrin, „Mesterművek fala”. A kiállított tárgy tooltipje mutatja a **mesterjelet**,
  a minőséget és a „Közös mű” jelet (T2 4.3.3).
- **Valódi tárgy vagy mintadarab:** valódi tárgy bármikor levehető; a **mintadarab** a készítő által bármely korábban elkészített
  receptből gyártható, stat nélküli másolat (kis díj, nyelő), hogy ne kelljen értéket lekötni.
- **„Rendelj tőlem”:** a látogató a kiállított tárgyon egy gombbal **célzott megrendelést** adhat fel a megrendeléstáblán (T2 4.3.5).
  A ház így a mesterember bemutatóterme, a hírnév (T2 mesterhírnév) itt válik láthatóvá.

## 5. Szerkesztés (K3)

### 5.1 Változatok

| | SZ-A: Szigorú rács | SZ-B: Szabad pixel-elhelyezés | **SZ-C: Rács + finom eltolás** (javasolt) |
|---|---|---|---|
| Elhelyezés | 32 px-es cellákra | bárhová, pixelre | a **lenyomat** (ütközés) cellára kerül, a **sprite** ±16 px-ig pixelenként eltolható |
| Forgatás | 4 irány | szabad szög (pixel artban torzít) | 4 irány (irányos bútor) vagy tükrözés (szimmetrikus) |
| Ütközés, útkeresés | egyszerű | nehéz (szabad sokszögek) | egyszerű (rács) |
| Kifejezőerő | merev | maximális | **majdnem maximális**: aszimmetrikus, „élő” elrendezés |
| Pixel-perfect (D-009) | ✅ | ⚠️ forgatásnál ❌ | ✅ csak egész pixel, forgatás nincs, csak előre rajzolt irányok |
| Szerverellenőrzés | könnyű | nehéz | könnyű |

**Javaslat: SZ-C.** Szabadnak érződik, de a szerver rácson ellenőriz, és minden pixel-perfect marad.

### 5.2 Rétegek

| # | Réteg | Mi kerül rá | Szabály |
|---|---|---|---|
| 1 | Padló | deszka, kő, csempe, föld (tile, 32 px) | cellánként, festhető (5.4) |
| 2 | Fal | külső fal (fix), **belső falak a cellahatárokon**, ajtó, boltív, ablak | él-alapú, automatikus csatlakozás (building kit) |
| 3 | Padlódísz | szőnyeg, folt, forgács | nem ütközik, a padló fölött |
| 4 | Bútor | asztal, ágy, szekrény, munkaállomás | y-sort, ütközés-lenyomat a rácson |
| 5 | Felület | tárgy az asztalon, polcon, pulton | a bútor **foglalataiba** (socket) kerül |
| 6 | Fali | kép, trófea, polc, fáklya, cégér | a fal foglalataiba |
| 7 | Mennyezeti | csillár, lelógó növény, gerenda, szárítókoszorú | felső réteg; ha a karakter alatta áll, nem takarja |
| 8 | Kültéri | növény, ösvény, kerítés, kút, pad, szobor, tó | a kertben és az előkertben (a homlokzat-előkert korlátozott készletből) |

**Falak és nézet (B+, D-017):** a belső falak 2 cella magasak (64 px). A top-down belső tér olvashatósága miatt a **hátsó falak teljes
magasságúak, az elülső és az oldalsó falak alacsony szegélyként** látszanak (cutaway), a tető belül nem látszik. → Átadás: Art
Director + Lead Programmer.

### 5.3 Szobák alakítása

- A fokozat **alapterülete** a keret (3.1); ezen belül a belső falak szabadon húzhatók, bonthatók, ajtó és boltív tehető bele.
- A külső fal és a fő tartófal fix (a homlokzat-sablon miatt).
- A szintek (pince, földszint, emelet, padlás) külön rácsok, a lépcső helye szabad (két szint közös cellája).
- A műhelyszárny is szabadon tagolható: egy nagy műhelycsarnok vagy mesterségenként külön kis műhelyek.

### 5.4 Festés, fény, napszak

| Elem | Lehetőség |
|---|---|
| Fal- és padlófestés | anyagváltozat (vakolat, gerenda, tapéta, csempe) + szín a palettán belül (D-016; a festék Alkimista-termék vagy NPC-alapfesték, T2 5.3) |
| Ablak | a napszak szerinti beeső fénycsík; éjjel a belső fény kiszűrődik az utcára |
| Fényforrás | gyertya, lámpás, kandalló, csillár **és minden dolgozó munkaállomás**; sugár, szín, pislákolás az adatban |
| Hangulat-preset | reggel / délután / este / éjjel előnézete a szerkesztőben |
| Évszak | a kert évszakonként vált (hó, lombhullás) – tile- és prop-állapot |

### 5.5 Kert és udvar

Ösvény (autotile), kerítés (összekapcsolódó), ágyás, kút, pad, szobor, tó, lugas, fák (növekedési állapotokkal), virágok. Az előkert az
utcáról látszik, ezért ott a készlet korlátozott (nincs óriási szobor az utca közepén), a hátsó kert szabad.

### 5.6 Interaktív bútorok, sablonok, visszavonás, látogatói mód

| Elem | Működés |
|---|---|
| Ülés, fekvés | szék, pad, ágy: a karakter leül/lefekszik (2 új testtartás, 4 irány) |
| Ajtó | nyit/zár (állapot), jogosultsághoz köthető (pl. „csak céh” a műhelyajtón) |
| Kandalló, kemence | begyújtható (égő/kialudt állapot) |
| Hangszer, zenélő doboz | a háznak saját zenéje lehet a feloldott dallamokból |
| Könyvespolc, térképasztal | a Vándornapló-bejegyzések és a felfedezett világ (fiókszintű tudás, T4 7.2) |
| Tükör | transzmog otthon is (a szokásos díjjal, T2 5.3) |
| Tároló | házi tároló a fokozat szerint; **bolti bővítés nincs** (T2 6.3) |
| Sablonok | házanként 5 mentett elrendezés; **megosztható elrendezés-kód**: aki importálja, „bevásárlólistát” kap a hiányzó bútorokról (kereslet a Fafaragónak és a piacnak) |
| Visszavonás | 50 lépéses visszavonás/újra; „vázlat” mód: a változás csak mentéskor élesedik |
| Látogatói mód | a tulajdonos megnézi, mit lát egy idegen a beállított jogosultságokkal |
| Kész berendezés | minden új szoba választható témakészlettel indul (konyha, háló, műhely, könyvtár), ha nincs kedved nulláról kezdeni |

### 5.7 A bútorkészlet gyártása PixelLab-bal

| PixelLab-eszköz | Mire használjuk | Indulási cél |
|---|---|---|
| `create_building_kit` | padló, összekapcsolható falak, ajtók, ablakok, oszlop, lépcső – régiónként egy készlet | 5 készlet × ≈ 24 elem |
| `create_room` + `cut_out_room_furniture` | 7×6-os téma-szobák (konyha, háló, műhely, könyvtár, kocsma-sarok, kert-szoba); a bútorok kivágva a katalógusba kerülnek | 5 régió × 6 téma = 30 szoba → ≈ 150 nyers bútor, ebből ≈ 90 válogatott |
| `create_map_object` / `create_1_direction_object` | szimmetrikus díszek, növények, edények, kerti elemek (tükrözhető) | ≈ 80 |
| `create_8_direction_object` | irányos bútor (szék, ágy, pad, munkaállomás); 4 irányt használunk | ≈ 30 |
| `create_object_state` | állapotok: égő/kialudt, nyitott/zárt, üres/teli állvány, növekedési fázis, havas, F1–F4 állomás-fokozat, munkapad-mesterségállapot | ≈ 120 állapot |
| `animate_object` | munkaállomás-hurkok (tétlen, dolgozik, kész), kandalló, vízikerék, méhes | 8 állomás × 3 hurok + ≈ 15 egyéb |

**Darabszám-cél az induláshoz:** ≈ 200 bútor és dísz + 5 építőkészlet + 8 mesterség munkaállomásai 4 fokozattal. Minden darab a
validátoron megy át (paletta, bináris alfa, 16 többszörös méret, B+ méretrend: szék ~30–40 px, szekrény ~64–72 px, kovácstűz ~80 px
kéménnyel). A CONTENT 8.2 szerint a PixelLab-gyártással **csak a T9 próbája után** számolunk. → Átadás: Art Director.

**Forrás szerinti megoszlás (T2 6.5, D-033):**

| Forrás | Részarány | Mi tartozik ide |
|---|---|---|
| Játékos-craft (Fafaragó, Szabó, Kovács, Alkimista, Ékszerész) | ≈ 45% | alapbútor, textil, vasalás, festék, csillár, plakett |
| NPC-asztalos (aranyért) | ≈ 15% | alapkészlet, drágábban (D-023 tartalék) |
| Felfedezés, esemény, hírnév, krónika | ≈ 20% | ritka dísz, évados, frakció-dísz, minden trófea |
| Fizetős bolt | **legfeljebb 20–40%** a díszkatalógusból | **csak dísz-témák**; a T2 60%-os szabálya szerint legalább 60% csak játékból |

**Soha nem a boltban:** munkaállomás, átalakítható munkapad, szerszámzat, tároló, termelőmodul, a mesterfok-fokozat kinézete (F2–F4),
cégérkeret, trófea, kalákakő, házi inas, berendezési keret. A bolti téma minden kollekciójához tartozik egy játékból szerezhető darab.

### 5.8 Technika (vázlat – a Lead Programmer pontosítja)

| Elem | Javaslat |
|---|---|
| Instance | a belső tér és a hátsó kert az instance-hoston fut (TECH 3.5); üresen 5 perc után leáll. Az utca egy zóna, amelynek negyed-példányai csatornaként működnek (TECH 3.3); a homlokzatok adatból töltődnek |
| Bútor = tárgy | minden elhelyezett bútor `item_instance` (`owner_kind = house`); levéve visszakerül a tárolóba, **soha nem vész el** |
| Szerkesztés | a kliens műveleteket küld (`place`, `move`, `remove`, `wall_set`, `paint`), a szerver ellenőriz (tulajdon, lenyomat, keret, falszabály, jogosultság), és `layout_version`-nel ment |
| Mentés | minden művelet tranzakció (a bútor mozgatása tárgymozgás, TECH 4.3); a vázlat mód kliensoldali, csak a mentés megy a szerverre |
| Teljesítmény | a berendezési keret (3.1) a kliens- és a szerverterhelést is korlátozza; a statikus réteg egy batchelt TileMap/canvas, csak az interaktív elemek külön node-ok |

```json
{"house": {"id": "uuid", "realm_id": 1, "owner_kind": "account", "owner_id": "uuid", "tier": 2,
  "district": "lamplight_row", "district_instance": 3, "plot": 7, "state": "active", "upkeep_paid_until": "2027-01-11",
  "permissions": {"interior": "friends", "workshop": "guild", "garden": "owner"}, "layout_version": 41},
 "house_level": {"house_id": "uuid", "level": "ground", "walls": [[3,0,3,6,"door_at",4]], "floor": {"paint": "oak_dark"},
  "placements": [{"item_id": "uuid", "def": "forge_bellows", "cell": [2,1], "offset": [0,-3], "dir": "down", "flip": false,
                  "layer": "furniture", "socket_of": null, "state": "idle"}]}}
```

Adatfájlok (a meglévő `{"entries": [...]}` formában): `game/data/housing/furniture.json` (kategória, lenyomat, rétegek, irányok,
foglalatok, interakció, állapotok, fény, részecske, forrás, `shop_allowed`), `workstations.json` (mesterség, F1–F4 kinézet, állapotok,
munkahely-cella, animáció-mozdulat), `house_tiers.json`, `districts.json`, `garden.json` (növények, növekedés, hozam, plafon).
A számok a `economy.json` `housing` kulcsa alatt (T2 8.).

## 6. Trófeák és emlékek: a ház mint a karakter története

| Trófea | Honnan | Hol | Szabály |
|---|---|---|---|
| **Ereklye-kiállítás** | a hordozó saját Unique-ja | ereklyeoltár a karakterszobában vagy a céhházban | **csak kiállítás** (javaslat; a nem átadhatóság a D-040): nem kölcsönözhető, nem adható át, csak a hordozó teheti fel és veheti le; kiállítás közben nem viselhető; a figyelmeztetési lánc és a visszatérés (T2 3.3) ugyanúgy fut, visszatéréskor az oltár üres lesz, a krónikalap marad |
| **Árnyékmásolat** | előző hordozó (T2 3.3.7) | ugyanott, áttetsző fénnyel | stat nélküli, kötött |
| **Főnöktrófea** | raid- és Mélyülő-főnökök első karakterenkénti legyőzése | fali vagy talapzat | kötött; **Krónika-fokozaton** aranykeretes változat |
| **Krónikalap** | minden saját Szerverkrónika-bejegyzés | bekeretezett lap a falon | a szöveg a krónikából generálódik („Az első, aki…”) |
| **Dérkép-miniatúra** | évados döntő esemény hozzájárulói (T1 8.2) | talapzat | jégszobor kicsiben |
| **Címfal** | címek (pillér 8), címplakett (T2 presztízs, Ékszerész) | fal | a megszerzett címek gyűjteménye |
| **Mesterművek** | mesterremek, első recept-felfedezés oklevele | kiállító (4.5) | mesterjellel |
| **Stílusjel** | stílus első felvétele (D-028) | kis fali jel | a felfedezés emléke |
| **Aréna-címer** | szezonális aréna-rangsor (D-035: önkéntes aréna) | fal | kozmetika |
| **Hűséges társ** | NPC-társ hűsége (T6 7.) | a vendégszobában időnként megjelenik | kozmetika |

Minden trófea **kötött, stat nélküli, és csak játékból** szerezhető (T2 6.5 presztízs-kozmetika). A **Krónikafal** [J] a karakter
krónikabejegyzéseit és trófeáit automatikusan idővonalba rendezi: a látogató egy pillantással látja, ki lakik itt.

## 7. Céhház

| Elem | Javaslat |
|---|---|
| Elhelyezés | ugyanaz a hibrid (E-C): **Céhsor** [J] Mécsváron és Révhazán (a Céhszövetség városai), utca-homlokzat + instance-belső |
| Fokozatok | **Céhterem** (bérelt terem a Céhszövetség-csarnokban, 3 főtől, 7×6 × 2, fenntartás 0) → **Céhház** (800/hét) → **Céhudvar** (1 500–3 000/hét a modulok szerint, T2) |
| Közös műhely | mind a 8 mesterség önálló állomása; a T2 +3-as céh-bónusza, ha a céhben ≥ 3 különböző ágcsúcs van. Minden állomás mutatja, ki dolgozott rajta utoljára |
| Közös projektek | **céh-kaláka**: fokozat, modul és **céh-mesterremek** [J] (óriáslámpás, harang, kőkert, kovácsolt kapu) hetekig tartó, anyagigényes építése; a hozzájárulók neve a projekt tábláján, a kész projekt krónika-bejegyzést kap |
| Trófeaterem | raid-elsőségek (Krónika-fokozat, fix 8 fő), Mélyülő-elsőségek, évados hozzájárulás, céhzászló (Szabó), céhpecsét (Ékszerész), a tagok kiállított ereklyéi (csak a hordozó teheti fel, CD 1) |
| Céhbank | rekeszek rangonkénti jogokkal, napi kivételi limittel, teljes naplóval |
| Fenntartás | a céhbankból; tagi hozzájárulás önkéntes. Elhanyagolás: mint a háznál (3.4), semmi nem vész el; a céh megszűnésekor a tárgyak a betevőkhöz kerülnek vissza postán |
| Nyelők | fenntartás, céh-mesterremek, alapítványi adomány (T2 5.3) – a céhek a gazdaság nagy, önkéntes nyelői |

**Jogosultságok (rangonként állítható, alapértelmezés):**

| Jog | Céhmester | Tiszt | Mester (céhrang) | Tag | Újonc |
|---|---|---|---|---|---|
| Fokozat, modul, projekt indítása | ✅ | ✅ | – | – | – |
| Bútor, fal, festés szerkesztése | ✅ | ✅ | ✅ (kijelölt szobákban) | – | – |
| Közös műhely használata | ✅ | ✅ | ✅ | ✅ | ✅ |
| Céhbank kivétel | korlátlan | napi limit | napi limit | kis limit | – |
| Anyag- és arany-hozzájárulás | ✅ | ✅ | ✅ | ✅ | ✅ |
| Kiállítás a trófeateremben | ✅ | ✅ | ✅ | ✅ (saját ereklye) | – |
| Meghívás, rangkezelés | ✅ | ✅ (Tagig) | – | – | – |

## 8. Közösségi rendszerek röviden

### 8.1 Csapat
1–5 fő a dungeonökhöz (D-023: skálázva, NPC-társsal kitölthető), raid **rugalmasan 6–10 fő**, **Krónika-fokozat fix 8 fő** (CD 6).
Személyes loot, nincs „kill-steal”. **Csapatkereső:** a mécsesi hirdetőtábla és egy UI-lista, csatornákon át; jelölhető szerep és
„tanulós” címke a kezdőknek.

### 8.2 Céh
| Elem | Javaslat |
|---|---|
| Alapítás | **3 fő** (kis szervereken is életképes), kis díj; a Céhterem azonnal jár |
| Méret | 100 fő (mérés után 200) |
| Rangok | 5 alaprang, átnevezhető (7. táblázat) |
| Eszközök | céhtábla, naptár (raid-este), céhen belüli megrendelés (T2 4.3.5, díj nélkül), céhbank |
| Inaktív céhmester | 30 nap után a legrégebbi aktív tiszt kapja meg (értesítéssel) |
| Szövetség | két-öt céh közös csatornát és közös raid-naptárt nyithat (kis szervereken a raidhez) |

### 8.3 Barátok
Fiókszintű barátlista realmon belül (Nakama `user_edge`). A játékos dönti el, hogy a barátai lássák-e, melyik karakterével játszik.
A listáról: üzenet, csapatmeghívás, **házlátogatás**.

### 8.4 Chat
| Csatorna | Megjegyzés |
|---|---|
| Közeli, zóna, csapat, raid, céh, tiszti, suttogás | alapcsatornák |
| Kereskedés, csapatkereső | szerverszintű, lassú mód (1 üzenet / 30 s) |
| **Vándortűz** [J] | kezdő- és segítőcsatorna önkéntes mentorokkal (8.5 „Vándorkísérő” cím) |
| Alkalmazkodó összevonás | kevés játékosnál (pl. < 100 CCU) a zóna- és régiócsatornák egyetlen „Elmora” csatornává olvadnak, hogy a chat ne legyen néma |

**Moderáció:** választható trágárságszűrő, némítás, letiltás, bejelentés az üzenet környezetével, új fiók: linkek és kereskedelmi
csatorna csak 24 óra után; a chatnapló megőrzése a GDPR szerint (TECH 6.4). A moderátori eszközöket a T10 (üzemeltetés) pontosítja.

### 8.5 Hírnév, címek, krónika (pillér 8)
| Fajta | Mit mér | Mit ad |
|---|---|---|
| Frakció-hírnév | 9 frakció rangjai (T6) | küldetés, árus, kozmetika, cím |
| Mesterhírnév | T2 4.3.3 | mesterjel-ikon, cím, cégér, Ágmester-tábla |
| Vándorrang | 0–70, a mesteri szintek összege (CD 4) | cím, névkeret; **nem zár el tartalmat, és a házat sem** |
| Vendégszeretet [J] | a kapuban gyújtott lámpások (2.3) | a **Házak tablója** (heti, negyedenként), „Vendégszerető” cím |
| Mentorálás [J] | segített kezdők (csapatban teljesített első dungeon) | „Vándorkísérő” cím |

A címek közül egy aktív a név alatt; a **szervertörténelmi címek** egyediek (csak egy ember vagy csapat kapja). Krónika-bejegyzés jár:
céh alapításáért, Céhudvar elkészültéért, céh-mesterremekért, raid- és Mélyülő-elsőségért. A ház és a céhház a krónika **kiállítóhelye**
(6., 7.), a Krónikacsarnok (T1 8.2) pedig a szerveré.

### 8.6 Céhek versengése harc nélkül (D-035)
Nincs céhháború, ostrom és PvP-zóna. Helyette:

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

## 9. Eltérések és jelzések (nem írtam felül semmit)

| # | Mi | Hol | Teendő |
|---|---|---|---|
| 1 | A T2 a Unique-ot „nem tehető házba”-ként írja; a T7 javaslata szerint házban és céhházban **kiállítható** (csak a hordozó, csak kiállítás; a CD csak a nem átadhatóságot döntötte el, D-040) – CD-jóváhagyásra vár | `ITEMS_ECONOMY.md` 3.3.5 | WD: a T2 pontosításakor átírni |
| 2 | A szerszámzat-bónusz (0/5/10) a T2-ben házhoz/céhházhoz kötött; itt hordozható, városi padbérrel (4.2) | `ITEMS_ECONOMY.md` 4.5, 4.7.3 | CD-döntés (10/3.), utána WD |
| 3 | Kunyhó-fenntartás 120 helyett 60 (3.5) | `ITEMS_ECONOMY.md` 5.3 | CD-döntés (10/6.), QA-szimuláció |
| 4 | A T5 még céhháborút és ostromot említ; a D-035 ezt elvetette | `COMBAT_PVP.md` 5.1–5.3, 9. | TW: „felváltva: D-035” jelölés |
| 5 | A T4 7.2 „Ház: a T7 dönti el” – itt: fiókszintű, realmenként 1 | `CHARACTER.md` 7.2 | a CD döntése után hivatkozni |
| 6 | A `house` tábla a T3-ban vázlat; itt bővítve (5.8) | `TECH_ARCHITECTURE.md` 4.2 | LP |

## 10. Döntésre vár (CD)

| # | Kérdés | Lehetőségek | Javaslat |
|---|---|---|---|
| 1 | A ház elhelyezése | E-A instance / E-B nyílt telkek / **E-C hibrid** | **E-C:** régiónként egy lakónegyed, 16 telkes negyed-példányok, közös utca, instance-belső |
| 2 | Fokozatok | 3 fokozat / **ingyenes Vándorkamra + 3 fokozat** | **Vándorkamra + Kunyhó, Ház, Udvarház**, fiókonként 1 ház, Vándorrang-kapu nélkül |
| 3 | Házi műhely és gazdaság | a szerszámzat-bónusz csak házban (T2 mostani szövege) / **hordozható szerszámzat, városi padbérrel** | **hordozható:** a ház kényelem és látvány, nem gazdasági kényszer (D-023) |
| 4 | Ad-e a ház játékmeneti bónuszt (pl. „pihent” mesterség-XP)? | semmit / csak olyat, ami a fogadóban is jár / házkiváltságot | **semmit, ami csak a házban jár**; ha lesz pihenés-bónusz, a fogadó is adja |
| 5 | Szerkesztés | rács / szabad / **rács + finom eltolás** | **SZ-C:** ±16 px eltolás, 4 irány + tükrözés, 8 réteg, szabad belső falak, sablonok, 50 lépéses visszavonás |
| 6 | Fenntartás | T2: 120/300/600 / **60/300/600** | **60/300/600**, adósság nélküli alvó állapot 8 hét után |
| 7 | Bolt és ház | **csak dísz-témák** (legfeljebb 40%, a T2 60%-os szabálya szerint) / semmi házas | **csak dísz-témák**; munkaállomás, mesterfok-kinézet, trófea, tároló, modul soha |
| 8 | Céhek | **3 fős alapítás, 100 fő, nem harci versengés-csomag (8.6)** / nagyobb küszöb | **a javaslat**: 3 fő, Céhterem ingyen, versengés raid-elsőséggel, Mélyülővel, építéssel, adománnyal, mesterséggel |

## 11. Átadások (a CD döntése után)

- **Lead Programmer:** `house`, `house_level`, elhelyezési műveletek és szerveroldali ellenőrzés (5.8); negyed-példány mint csatorna;
  hordozható szerszámzat és padbér; fiókszintű termelési plafon; ereklye-kiállítás állapota a `unique_item` mellett; adatséma a
  `game/data/housing/` fájlokhoz és a validátorhoz.
- **Art Director:** cutaway belső falak; 5 regionális építőkészlet; 8 mesterség munkaállomásai 4 fokozattal és 3 animált állapottal;
  5 munka-mozdulat oldalnézetben (paper doll eszközréteggel); ülő és fekvő póz; PixelLab-próba a `create_room` és a
  `create_object_state` eszközzel (T9).
- **QA:** kert- és modulhozam a 15–20%-os plafonhoz; fenntartás a bevétel arányában (3.5); a padbér és a házfenntartás egyenértéke (4.2).
- **Technical Writer:** a CD döntései után GDD-bejegyzés; a 9. pont jelölései.

## 12. Új fogalmak (javaslat – a CD döntése után kerülnek a `WORLD.md` szójegyzékébe)

| Fogalom (HU) | EN-javaslat | Jelentés |
|---|---|---|
| Lakónegyed, negyed-példány | Quarter, quarter instance | Közös utca a homlokzatokkal; 16 telkes párhuzamos példányok (2.) |
| Mohaporta, Lámpássor, Hullámsor, Cölöpkert, Parázsudvar, Céhsor | Mossgate, Lamplight Row, Wave Row, Stiltgarden, Embercourt, Guild Row | A lakónegyedek és a céhnegyed (2.2, 7.) |
| Tűzhelyláng, házszentelés | Hearthflame, hearth-blessing | A ház szíve, a lámpásőrzők szertartásával meggyújtva (1.) |
| Vándorkamra, Kunyhó, Ház, Udvarház | Wayfarer's Room, Cottage, House, Manor | Házfokozatok (3.1) |
| Céhterem, Céhház, Céhudvar | Guild Room, Guildhall, Guild Court | Céhház-fokozatok (7.) |
| Kaláka, kalákakő | Kaláka (barn-raising), raising stone | Közös építés és emlékköve (3.3) |
| Átalakítható munkapad | Adaptable workbench | Minden mesterséget kezelő alapállomás (4.1) |
| Padbér | Bench rent | A városi műhely óradíja a saját szerszámzattal (4.2) |
| Házi inas | Workshop apprentice | Kozmetikai NPC, aki a műhelyben „dolgozik” (4.3) |
| Dérkő-telér, gombapince, szénboksa | Rimestone vein, mushroom cellar, charcoal clamp | Házi gyűjtőmodulok (4.4) |
| Mintadarab | Display replica | Stat nélküli kiállítási másolat (4.5) |
| Krónikalap, Krónikafal, ereklyeoltár | Chronicle page, Chronicle wall, relic altar | Trófeák és kiállítóhelyek (6.) |
| Céh-mesterremek | Guild masterwork | Közös, hetekig épülő kozmetikai projekt (7.) |
| Házak tablója, Vendégszeretet | House Board, Hospitality | Látogatói lámpások alapján heti lista és hírnév (8.5) |
| Vándortűz, Vándorkísérő | Wayfire, Wayguide | Kezdő chatcsatorna és mentorcím (8.4–8.5) |
