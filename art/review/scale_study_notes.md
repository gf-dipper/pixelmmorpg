# Méretarány-tanulmány (TASK-M1-A4) – Art Director jegyzet a CD-nek

> Ez tanulmány, nem döntés. A `game/assets/` változatlan. Az ART_BIBLE-be a döntés a CD válasza után kerül.
> Képek: `art/review/scale_study.png` (összefoglaló lap), változatonként `art/review/scale_study_<A|B|C|D>_<village|forest>.png`
> (640×360, 1×) és `..._2x.png` (1280×720).
> Újragenerálás: `python3 tools/art/scale_study_measure.py` (mérés), majd `python3 tools/art/scale_study_build.py` (assetek, jelenetek, lap).
> Mindkettő determinisztikus.

## 1. Mérés: a jelenlegi M1-arányok (a valódi assetekből)

A játékos magassága 49 px (a felálló tinccsel 50). A tile-on belüli tárgyakat a valódi generátorfüggvények rajzolták újra
sík `N0` talajon, a sprite-okat az átlátszatlan pixeleik alapján mértem. A forrásadat:
`art/source/scale_study/measurements_current.json`.

| Elem | Szél. (px) | Mag. (px) | Mag. / játékos | Tile-magasság |
|---|---|---|---|---|
| Játékos (idle, down) | 22 | 49–50 | 1,00 | 1,56 |
| NPC: Edra / Liss | 20 / 23 | 48 | 0,98 | 1,50 |
| NPC: Halvard (bottal) | 26 | 54 | 1,10 | 1,69 |
| Spórás | 28 | 28 | 0,57 | 0,88 |
| Kriptaspórás | 38 | 41 | 0,84 | 1,28 |
| Spóraanya (boss) | 116 | 88 | 1,80 | 2,75 |
| **Fa (falu / erdő)** | 31 | **31** | **0,63** | 0,97 |
| Fenyő (erdő) | 28 | 28 | 0,57 | 0,88 |
| **Ajtó (lap + keret)** | 13 | **21** | **0,43** | 0,66 |
| **Házfal (eresztől a lábazatig)** | – | **26** | **0,53** | 0,81 |
| Ház, 3 soros (tető 2 + fal 1) | 160 | 93 | 1,90 | 2,91 |
| Ház, 4 soros (tető 3 + fal 1) | 192 | 125 | 2,55 | 3,91 |
| Hordó | 18 | 23 | 0,47 | 0,72 |
| Ládarakás | 24 | 24 | 0,49 | 0,75 |
| Szénakazal | 24 | 23 | 0,47 | 0,72 |
| **Lámpásoszlop** | 10 | **29** | **0,59** | 0,91 |
| Piaci láda | 26 | 17 | 0,35 | 0,53 |
| Örökmécses | 56 | 64 | 1,31 | 2,00 |

**A koordinátori diagnózis igaz, sőt az ajtónál rosszabb a helyzet.** Az ajtó 21 px magas: kevesebb, mint a karakter fele
(a becslés 32 px volt). A fal 26 px magas, vagyis a karakter térdéig-derekáig ér. A fa és a lámpa a karakter vállánál
alacsonyabb. Emiatt hat „babaháznak”: minden, ami építmény vagy növény, a karakterhez képest gyerekjáték méretű.
Ugyanez a probléma, mérés nélkül is látszik: a kripta és az erdei sziklafal 24 px-es falfelülete alacsonyabb a karakternél.

## 2. A változatok

| | Karakter | Fa | Ajtó | Ház (fal + tető) | Lámpa | Hordó | Örökmécses |
|---|---|---|---|---|---|---|---|
| **A** – jelenlegi | 49 | 31 (1 tile) | 21 | fal 26, egész 93–125 | 29 | 23 | 64 |
| **B** – a környezet nő, a karakter marad | 49 | 78–95 (64×96, 64×88, 64×80, fenyő 48×96) | 52 (30×50) | fal 64 (2 tile) + tető 76 + kémény = 151 | 58 | 34 | 95 (96×96) |
| **C** – erős túlméretezés | 49 | 110–127 (96×128, 96×120, 80×112, fenyő 64×128) | 64 (36×62) | fal 88 + tető 100 + kémény = 199 | 74 | 42 | 127 (128×128) |
| **D** – kisebb karakter + mérsékelt nagyítás | **40** (kézzel újrarajzolva) | 69–79 (64×80, 48×72, fenyő 48×80) | 44 (24×42) | fal 56 + tető 64 + kémény = 131 | 48 | 30 | 79 (80×80) |

Arányok a karakterhez képest: fa A 0,63 → B 1,9 → C 2,6 → D 1,9. Ajtó A 0,43 → B 1,06 → C 1,3 → D 1,1.
Fal A 0,53 → B 1,3 → C 1,8 → D 1,4.

A kompozíció minden változatban azonos: a talppontok és a fal alapvonala ugyanott van, a nagyobb elemek felfelé és oldalra nőnek.
A talaj a valódi M1-tileset (fű, út, 9-slice szabály). A B/C/D propok vázlatminőségűek, de a méretük pontos, és a stílusuk
egyezik: alappaletta, bináris alfa, rétegenként 1 px-es sel-out körvonal, fény balról-felülről, 1 px-es textúrasűrűség
(semmi sincs felnagyítva).

**D részletei:** a játékos `down` idle póza kézzel újrarajzolva 40 px-re (`art/source/scale_study/player_small_parts.txt`,
ugyanaz a legenda és ugyanazok a rámpák, a fej 9 px). Az NPC-k ennek **átszínezett vázlatai**, Halvard szakállal és bottal.
A spórás változatlan (28 px), ezért D-ben arányaiban nagyobbnak hat.

## 3. Szakmai javaslat

**Ajánlás: B, „B+” kiegészítéssel.** Az alap a B méretrendje, de a kiemelt pontok (Örökmécses, a falu főépülete,
1-2 „öreg fa”, később a kriptabejárat és a boss-terem) C-méretet kaphatnak.

Indoklás:
- **B megoldja a fő problémát**, és nem bántja azt, ami már jó. Az ajtó végre a karakter magasságú, a falak 2 tile-osak, a fák
  a karakter fölé nőnek, a propok derék- és vállmagasságúak. A 640×360-as képen így is marad hely a játéknak:
  az erdőszél a kép felső harmadát foglalja el, a ház a bal felső negyedét.
- **A karakterek maradnak** (64×64, 49 px). A legtöbb munka a karakterekben van: játékos 6 animációval, harcpózok, 3 NPC, lények.
  D-007 változatlanul elfogadható, az Art Bible „Arányok” sora nem változik. A 8 px széles arc kifejező marad.
- **C túl sok minden helyre.** 640×360-on egy ház a kép szélességének csaknem a felét, a magasságának több mint a felét
  foglalja el, az erdőszél pedig elnyeli a képernyő harmadát. A városban így 2-3 épület fér egy képernyőre, ami MMO-nál szűk
  (kevés áttekintés, sok takarás). Kiemelt helyeken viszont pont ez adja a „mesés, monumentális” élményt, ezért B+.
- **D jó alternatíva, ha a CD több látható világot akar.** A 40 px-es karakter körül több hely marad, és a környezet kisebb
  nagyítással is arányos. Az ára: minden karakter- és harcanimáció újrarajzolása, az Art Bible rögzített „Arányok” sorának
  módosítása (44–52 px → kb. 38–42 px), és a 6 px-es arcon már nehezebb a kifejező anime szem. A 64×64-es vásznat D-ben is
  megtartanám (csak a figura kisebb), így a kódnak és a kardív-effektnek nem kell változnia.

## 4. Mit jelent az átállás (B vagy B+ esetén)

**Változó assetek (Art Director):**
- Fák (falu 3, erdő 4) → többtile-os propok: `game/assets/props/trees/`, 64×96 / 64×88 / 64×80, fenyő 48×96. A talppont a törzs töve.
- Ház → moduláris, 2 tile magas fal (gerendaváz, ablak, ajtó 32×48-ban) + tető-tile-ok (tetőmélység 2–2,5 tile) + kémény.
  Vagy 9-slice tile-kit kétsoros fallal, vagy házanként egy prop (javaslat: tile-kit, mert a házak mérete változó).
- Ajtó 32×48 (a fal része), lámpásoszlop 16×64, hordó 32×48-as vászon (34 px), ládák 32–48 px, szénakazal ~40 px, piaci láda 48×32.
- Kerítés: oszlop ~28–32 px (most ~16). Hídkorlát arányosan.
- Erdei sziklafal és kripta-/szentélyfal: a 24 px-es falfelület → 48–64 px (2 tile). Kriptaoszlop, urna, gombás oszlop magasabb.
- Örökmécses 96×96 (B+ esetén 128×128), győzelmi portál (lámpásoltár) 32×32 → ~48×64.
- A talaj-tile-ok (fű, út, víz, kőpadló) **nem változnak**. A tile-méret (D-006) marad 32.
- A karakterek, a lények, a boss és az effektek nem változnak (B). A boss 128×128-as vászna (Q-005) továbbra is kell.
- Az `asset_rules.json` propszabálya (16-os rács) már most is engedi a többtile-os propokat.

**Kódváltozás (Átadás a Lead Programmernek):**
1. **Többtile-os propok y-sorttal:** a fák, házak, lámpák, hordók és ládák nem 1 tile-os world-layer tile-ok, hanem
   talpponttal rendelkező Sprite2D-k (vagy TileMapLayer `y_sort_enabled` + tile-onkénti `texture_origin`/y-sort origin), a
   karakterekkel közös y-sort szülő alatt. A lombkorona és a tető a karakter elé kerül, ha a karakter a talppont fölött áll.
2. **Ütközés csak a talpnál:** fa = a törzs (kb. 12–16 × 8–10 px a talppontnál, legfeljebb 1 tile), lámpa és hordó = a talp
   (kb. 1/2 tile). A lombkorona alá be lehet sétálni (opcionális: a korona a motorban áttetszővé válik, ha a játékos mögötte áll,
   ez motoroldali modulate, az asset alfája bináris marad).
3. **Ház:** az ütközés a teljes alapterület (fal + tetőfelület = az épület talaj-lenyomata). Az ajtó egy tile széles
   interakciós és ütköző zóna a fal tövében.
4. **WorldBuilder:** most a `T` cellát 1 tile-os fa-tile-ként rakja ki. Kell egy elhelyezési szabály a sűrű `T` tömbökre
   (például 2×2 cellánként egy fa determinisztikus hash-jitterrel, plusz a tömb belsejében sötét „erdőtalaj” tile), és a `H`/`D`
   blokkokból ház-prop vagy kétsoros ház-tile-kit legyen. A `S` (Örökmécses) lenyomata 2×2 → 3×2 tile.
5. Képernyőkép- és E2E-tesztek frissítése (a térképek bejárhatósága a talp-ütközés miatt változhat).

**World Designer:** a térképeken a házak lenyomata nagyobb lesz (a 2 tile-os fal + a tetőmélység legalább 4 sor),
a fasorok ritkábbak (egy fa vizuálisan 2×3 tile), az utak és terek mérete ehhez igazodik.

**CD-döntés kell:** (1) melyik változat (A/B/B+/C/D); (2) D esetén az Art Bible „Arányok” sora és a karakterek újrarajzolása;
(3) B/C esetén nem kell rögzített paramétert módosítani (a 32-es tile és a 64×64-es vászon marad), csak a 7. pont propméreteit
kell újraírni.
