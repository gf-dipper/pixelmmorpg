# Art Bible

> **Tulajdonos:** Art Director. A „Rögzített döntések” csak CD-jóváhagyással módosíthatók.
> **Ellenőrzés:** `python3 tools/art/validate_assets.py` (szabályok: `tools/art/asset_rules.json`)
> **Utolsó frissítés:** 2026-11-29 (M1.C3 harci grafika: játékos-harcanimációk, kardív, lények, boss)

## 1. Stílus röviden

**Detailed anime-style pixel art**, valódi top-down nézetben. Gondolj egy klasszikus 2D RPG-re, csak nagyobb részletességgel:
kifejező anime arcok és frizurák, de felnőttes, **nem chibi** arányok. A környezet részletgazdag, moduláris elemekből épül,
hogy a hatalmas világ ismétlődés nélkül, gazdaságosan felépíthető legyen.

## 2. Rögzített döntések

| Paraméter | Érték |
|---|---|
| Perspektíva | Valódi top-down (klasszikus 2D RPG). A tárgyak elölnézetet kapnak, „magas” függőleges felületek nincsenek. Izometria nincs. |
| Tile méret | **32×32 px** |
| Karaktervászon | **64×64 px** képkockánként (kiinduló érték, a prototípus validálja) |
| Irányok | 4: `down`, `up`, `left`, `right` (a `left` lehet a `right` tükrözése, ha az aszimmetria nem zavaró) |
| Arányok | Anime, nem chibi. Irányérték: a karakter kb. 44–52 px magas a 64 px-es vásznon, a fej a teljes magasság 1/5–1/6 része. |
| Renderelés | Pixel-perfect, nearest-neighbor, egész számú skálázás, pixelsnap |
| Alfa | Bináris: minden pixel teljesen átlátszó (0) vagy teljesen fedett (255). Félig átlátszó pixel nincs. |
| Antialiasing | Nincs (sem a forrásban, sem a renderelésben) |
| Környezet méretrendje | **B+** (GDD D-017, CD 2026-11-29): fa ~78–95 px (kiemelt öreg fa ~110–127 px), ajtó ~48–52 px, házfal ~64 px + tető (főépület C-méret), lámpa ~56–60 px, hordó/láda ~30–40 px, Örökmécses ~95 px (C: ~127 px). Mérce: `art/review/scale_study.png` B és C sora. |

## 3. Jóváhagyott technikai paraméterek (CD, 2026-11-29)

| Paraméter | Érték | Megjegyzés |
|---|---|---|
| Belső felbontás | **640×360** | 20×11 tile látszik. Egész számú skálázás 1280×720 (2×), 1920×1080 (3×) és 2560×1440 (4×) felbontásra. |
| Renderelő | Godot Compatibility | |
| Alappaletta | `art/palettes/studio_base.hex` (71 szín) | **Kezdeti standard, nem végleges korlát** (lásd 4. pont) |

## 4. Paletta

- A forrás: `art/palettes/studio_base.hex` (soronként egy `RRGGBB`).
- Az alappaletta színrámpákból áll (bőr, haj, fém, lomb, kő, fa, víz, textil, effektek). A CD ezt fogadta el kezdeti standardként.
- **Kiegészítő paletták:** egy biom, egy mágikus effektcsalád vagy egy egyedi környezet saját kiegészítő palettát kaphat
  (`art/palettes/ext_<nev>.hex`), amely csak az adott mappára érvényes. Szabályai:
  1. Az alappaletta mindenhol használható. A kiegészítő színek csak a hozzájuk rendelt asset-mappákban (`tools/art/asset_rules.json` → `extra_palettes`).
  2. A kiegészítő színek a meglévő rámpák logikáját követik (sötét = hideg, fény = meleg), kontrasztban és telítettségben az alappalettához igazodva.
  3. Egy kiegészítő paletta legfeljebb 24 szín. Új kiegészítő palettát az Art Director önállóan hozhat létre, de bejegyzi a 9. pontba.
  4. Az alappaletta módosítása továbbra is CD-döntés.
- Árnyékolás: rámpán belül, a sötétebb árnyalatok enyhén hideg (kék-lila), a fények enyhén meleg irányba tolódnak.
- Fekete körvonal helyett **színes, sötét körvonal** (sel-out jellegű): a körvonal a kitöltés legsötétebb árnyalata.
- Új szín felvétele a palettába: az Art Director önállóan dönthet róla, de bejegyzi a 9. pont „Paletta változásai” táblázatába.

## 5. Fényirány és árnyék

- A fény **balról felülről** érkezik (a képernyő bal felső sarka felől).
- A karakterek és a propok alá egyszerű, palettából vett, 1–2 árnyalatú talajárnyék kerül (külön rétegként vagy a sprite részeként, egységesen).

## 6. Karakterek

- Vászon: 64×64. A láb (talppont) a vászon alsó középpontjától **4 px-re** van (y = 60), vízszintesen középen (x = 32).
  Godotban ez a sprite pivotja.
- Animációk (a vertical slice-ban): `idle` (2–4 kocka), `walk` (6 kocka), `attack` (4–6 kocka), `hurt` (2 kocka), `death` (4–6 kocka).
- Sprite sheet elrendezése: **sorok = animáció és irány**, **oszlopok = képkockák**. A sorrend: `down`, `left`, `right`, `up`.
- Fájlnév: `game/assets/characters/<nev>/<nev>_<animacio>.png`, például `player_walk.png` (4 sor × N oszlop, 64×64-es kockák).
- Metaadat: `game/assets/characters/<nev>/<nev>.json` (`frame_size`, `pivot`, `directions`, `animations` → `file`, `frames`, `fps`, `loop`).
  A Lead Programmer ebből építi fel az animációkat.

### 6.1 Animáció-időzítés (javaslat, a prototípuson kipróbálva)

| Animáció | Kockák | FPS | Loop | Megjegyzés |
|---|---|---|---|---|
| `idle` | 4 | 4 | igen | Légzés: 0 → mellkas és fej +1 px fel → a vállak (karok) is +1 px → vissza. |
| `walk` | 6 | 10 | igen | Fázisok: érintés, ráhelyezkedés, átlendülés (1 px emelkedés), majd a másik láb. Egy ciklus 0,6 s = két lépés. |

- **Bob:** walk közben legfeljebb 1 px (csak az átlendülő kockákon, 2. és 5.). A talp minden kockán a 59. sorban végződik, a figura nem ugrál.
- **Oldalnézet és a `left` irány:** a `left` a `right` tükrözése (testrészenként), de **a kard külön réteg**: a kard a bal csípőn lóg,
  ezért `right` irányban a test mögött (távoli oldal, egy árnyalattal sötétebb), `left` irányban a test előtt (közeli oldal) rajzoljuk.
  Így a tükrözés nem viszi át a kardot a másik csípőre. A tükrözés miatt `left` nézetben a fény jobbról-felülről esik.
  Ezt elfogadjuk, mert az oldalnézeti árnyékolás főleg függőleges (felülről világos). Ha később zavaró, a `left` saját árnyékolást kaphat.
- **Távoli végtagok** (oldalnézet): a ramp egy fokkal sötétebb árnyalatát kapják (a generátor `darken` lépése).

### 6.2 Karakter-pipeline

- Forrás: `art/source/characters/<nev>/<nev>_parts.txt` (kézzel rajzolt pixeltérképek: fej és törzs irányonként, kard; minden betű
  egy palettaszín) és `<nev>_rig.json` (végtagok sávokként: `y0-y1:x0-x1:sáv`, a sáv bal, közép és jobb pixelének színével).
- Generátor: `python3 tools/art/build_character.py <nev> [--preview]`. A rétegeket hátulról előre rakja össze. **Minden réteg saját,
  1 px-es sel-out körvonalat kap** (4-szomszédság, a ramp legsötétebb árnyalata), így az egymást takaró testrészek is elválnak.
  Determinisztikus: ugyanabból a forrásból bájtra azonos PNG készül.
- CD-áttekintő lap: `python3 tools/art/make_character_review.py <nev>` → `art/review/<nev>_proto_review.png`.
- Harci pózok: a `build_character.py` a `tools/art/character_combat.py` modullal építi az `attack`, `dodge`, `hurt` és `death` lapokat
  (6.3). Harci áttekintő lapok: `python3 tools/art/make_combat_review.py`.

### 6.3 Harci animációk – játékos (M1.C3)

A test a 64×64-es vásznon marad, a kardív külön effekt (6.4; a B1-es javaslat (b) változata, lásd `docs/specs/M1_INTERFACES.md` 2. pont).

| Animáció | Kockák | FPS | Loop | Tartalom |
|---|---|---|---|---|
| `attack` | 4 | 18 | nem | 0: felhúzás (kard a jobb váll fölött/mögött) · 1: suhintás · 2: átlendülés (ez illik az aktív hitboxhoz) · 3: visszatérés. 4 kocka 18 fps-sel = 0,22 s (0,1 s felkészülés + 0,12 s aktív). |
| `dodge` | 4 | 16 | nem | Guggolásos dash: 0 elrugaszkodás, 1–2 dash (törzsdőlés, sebességvonalak a mozgás mögött), 3 felállás. 4 kocka 16 fps-sel = 0,25 s (az i-frame ideje). |
| `hurt` | 2 | 8 | nem | Hátrahőkölés és oldalra billenő felsőtest, összeszorított szem (`down`), kitárt karok. A fehér villanást a motor adja. |
| `death` | 5 | 8 | **nem** | 0 megtántorodás · 1 megrogyó térd · 2 térdelés, csukott szem · 3 eldőlés · 4 fekvés (a teljes figura 90°-kal elforgatva, veszteségmentesen). |

- **Kard:** a jobb kézben (`down`: a képernyő bal oldali karja, `up`: a jobb oldali, oldalnézet: a közeli kar). A `left` a `right` tükre,
  így ott a kard a közeli (bal) kézben van; a tükrözés elfogadott (6.1). Támadás közben a hüvely üres (külön `*_sheath` alkatrész).
- **Póz-szerkezet:** a fej/törzs és a lábak a meglévő, kézzel rajzolt alkatrészek. Csak a szabadon mozgó részek generáltak: a karok
  vállból induló, 3 px széles törött vonalak a rig sávjaival (a fény felőli oldal világos), a kard „tiszta” pixelmeredekségű (0, 1:2, 1:1,
  2:1) Bresenham-vonal markolattal, keresztvassal és 2 px-es pengével, a dőlés nyírás (shear), a térdhajlítás sor-összenyomás.
  A `idle` és `walk` lapok bájtra változatlanok maradtak.
- **Mérések** (`tools/qa/sprite_metrics.py`): a talp minden kockán az 58–59. sorban van, a magasság 40–56 px között marad (a fej fölé
  emelt kard és a sebességvonalak is a vásznon belül maradnak, y ≥ 4). **Kivétel:** `death[4]` (fekvés) 19–22 px magas. A QA-szabály
  álló figurára vonatkozik, ez a hiba várható. A fegyver és a sebességvonalak miatt a bbox széle és közepe ugrál (csak figyelmeztetés).

### 6.4 Harci effektek (`game/assets/effects/`)

| Effekt | Vászon | Pivot | Sorok × kockák | FPS / loop | Megjegyzés |
|---|---|---|---|---|---|
| `slash` (kardív) | 64×64 | (32,32) = a hitbox közepe | 4 irány (down, left, right, up) × 4 | 18 / nem | 0 csík · 1 suhintás · 2 teljes ív (= aktív hitbox) · 3 foszló vég. Az ív egy, a pivot mögött 21 px-re lévő középpontú gyűrű része, így a nézési irányba domborodik. Színek: fehér él → `a8fff2` → `3fd1c4` → `4f74c4` belső perem, a farok hűlő acél (`d3dbe8`, `9aa6bd`). A sepregetés iránya követi a testanimációt (`down`: balról jobbra, `up`: jobbról balra, oldalt: fentről lefelé). Animációnév: `slash`. |
| `spore_orb` (boss-lövedék) | 16×16 | (8,8) | 1 (`down`) × 4 | 10 / igen | Pulzáló, izzó gömb (r ≈ 4–5 px, a hitbox r = 6) két keringő spórával. Csak az `ext_mycelium` zöldjeit használja. Animációnév: `fly`. |

- **Elhelyezési javaslat (LP-C):** a `slash` pivotja a hitbox közepe (talppont + 20 px a nézési irányba). A review-mock ezen felül
  **18 px-rel feljebb** rajzolja, hogy az ív kardmagasságban legyen, ne a talajon. Ez csak rajzolási eltolás, a hitbox marad.
  Az `attack` n. kockájához a `slash` n. kockája tartozik (azonos 18 fps).
- Szabály: `game/assets/effects` 16-os rács, alappaletta; `effects/spore_orb`: alappaletta + `ext_mycelium`.
- Generátor: `python3 tools/art/build_effects.py [--preview]`.

### 6.5 Lények (M1)

| `<id>` | Vászon / pivot | Magasság | Animációk (kockák @ fps, ✔ = loop, ✗ = nem loopol) |
|---|---|---|---|
| `sporeling` (Spórás) | 64×64 / (32,60) | **28–29 px** (brief: 28–32) | `idle` 4@4 ✔ · `walk` 4@8 ✔ · `windup` 2@4 ✔ · `attack` 3@12 ✗ · `hurt` 2@8 ✗ · `death` 4@8 ✗ |
| `crypt_sporeling` (Kriptaspórás) | 64×64 / (32,60) | **41 px** (brief: 40–44) | mint a `sporeling` (de `windup` 2@5), plusz `charge_windup` 2@5 ✔ *(extra)* · `charge` 2@10 ✔ · `stunned` 2@4 ✔ |
| `spore_mother` (Spóraanya, boss) | **128×128** / (64,120), csak `down` | **88 px** (idle), 103 px a `slam_windup` csúcsán | `idle` 4@4 ✔ · `move` 4@6 ✔ *(extra)* · `slam_windup` 3@3 ✗ · `slam` 3@12 ✗ · `volley_windup` 3@4 ✗ · `volley` 2@8 ✗ · `hurt` 2@8 ✗ · `death` 6@6 ✗ |

- **A boss 128×128-as vászna a D-007 alóli kivétel: CD-jóváhagyásra vár, ideiglenesen ezzel dolgozunk** (`M1_INTERFACES.md` 2. pont).
- A nem loopoló animációk az utolsó kockán állnak meg (a windupok így a csúcspózt tartják a windup végéig).
- **Telegraphok** (GDD 5.1 – jól olvasható jelzés):
  - `sporeling.windup`: lekuporodás (a tönk 3–4 px-rel rövidebb, a kalap szélesebb), és a kalap felvillan: a 0. kocka rózsaszínes, az 1.
    kocka fehér kalap fehér pöttyökkel és 4 szikrával. 2 kocka 4 fps-sel = 0,5 s; loopol, így hosszabb windupnál pulzál.
  - `crypt_sporeling.charge_windup`: beássa a gyökérlábait (szétterpesztve), hátradől, a lemezei zölden felizzanak (`7fea8e` → `c6ffc8`),
    és por száll a lábainál. Az irányt jelző porcsíkot a motor rajzolja (iránytól függ). A `charge` 2 kockás futás előredőléssel és
    sebességvonalakkal, a `stunned` kábult imbolygás x-szemekkel és keringő arany csillagokkal (jól látszik az ütési ablak).
  - `spore_mother.slam_windup`: 4/9/13 px-rel felemelkedik a gyökértömegén, a pöttyök zöldről fehérre izzanak, a kalap kivilágosodik,
    a maszk szája kinyílik. A becsapódás (`slam`) széles, lapos kalap porfelhővel és talajrepedésekkel. **A 64 px-es talajgyűrűt a motor
    rajzolja** (a hitboxhoz igazítva), nem a sprite.
  - `spore_mother.volley_windup`: a kalap felfúvódik, és három gömb nő a peremén (bal, korona, jobb), a 3. kockán a `spore_orb`
    méretével. A `volley` 0. kockája zöld kitörés ugyanott: ekkor kell a lövedékeket indítani.
- **Lény-pipeline:** `python3 tools/art/build_creature.py <id> [--preview]`. Forrás: `art/source/characters/<id>/<id>_parts.txt`
  (legend, rámpák és a kézzel rajzolt részletek: szemek, gyökérlábak, csontszilánkok, a boss maszkarca 4 változatban, mini-spórások,
  részecskék) és `<id>_rig.json` (a parametrikus gomba méretei, a pöttyök és repedések elrendezése, gyökerek, animációlista).
  A kalap (árnyalt kupola + perem + lemezek + pöttyök), a tönk és a boss gyökerei/törzse kockánként generálódnak, így ugyanaz a dizájn
  nyúlhat, lapulhat, dőlhet és villanhat. Minden réteg ugyanazt az 1 px-es sel-out körvonalat kapja, mint a játékos. A `left` a `right`
  tükre. A boss rajzolója: `tools/art/creature_boss.py`. Determinisztikus (bájtra azonos PNG-k).
- **QA-mérés:** a `sprite_metrics.py` magasság-szabálya (40–56 px) humanoidokra van hangolva. Ezért a `sporeling` minden kockája
  (28–29 px), a `crypt_sporeling` guggoló- és halálkockái, valamint a boss minden kockája „height” hibát ad. **Ez várható, a QA-eszköz
  nem módosul.** Más kemény hiba (talppont, üres kocka, lapméret) nincs.

### 6.6 Kiegészítő paletta: `ext_mycelium` (11 szín)

| Csoport | Színek | Használat |
|---|---|---|
| Biolumineszcens zöld | `0f2a22` `1b4a38` `2a7a4e` `46b866` `7fea8e` `c6ffc8` | Kriptaspórás lemezei, szemei, spórái; Spóraanya pöttyei, maszk-szemei, micéliumszálai; `spore_orb` |
| Poros mályva | `2a1a33` `47304f` `6b4a6e` `91708f` `b897b0` | A Spóraanya kalapja (az alappaletta semleges és lila rámpája között) |

Hozzárendelve (`tools/art/asset_rules.json` → `extra_palettes`): `game/assets/characters/crypt_sporeling`,
`game/assets/characters/spore_mother`, `game/assets/effects/spore_orb`. A sötét árnyalatok hidegek (kékeszöld, lila), a fények melegek (sárgászöld).

## 7. Környezet és tilesetek

- Tile: 32×32. Tileset-lapok: `game/assets/tiles/<biom>/<nev>.png`, a méretük 32 többszöröse.
- Autotile: a Godot TileSet terrain rendszeréhez igazodó elrendezés (a részletes sablont az M1-ben dolgozzuk ki).
- Propok (fák, házak, ládák): `game/assets/props/`, a méretük **16 többszöröse** (rugalmasabb, mint a 32, de rácsra illeszkedik).
- Rétegek: talaj → talajdekoráció → objektumok (y-sort) → felső réteg (lombkorona, tetők).
- Az M1 tileset-sablonja (a szerződés: `docs/specs/M1_INTERFACES.md` 3. pont) a 7.1–7.5 alpontokban van.

### 7.1 Tileset-felépítés és a 9-slice szomszédszabály (M1, ART-E)

**Fájlok:** biomonként egy lap és egy leíró: `game/assets/tiles/<biom>/<biom>_tiles.png` (32×32-es rács, 16 oszlop) és
`<biom>_tiles.json`. Minden tile **teljesen fedett** (a talaj is benne van), így a motornak nem kell alá külön talajréteget
tennie. A lap végén maradó üres cellák átlátszók, ezekre nem hivatkozik semmi. Az azonos tile-ok egyszer szerepelnek a lapon,
és a kulcsaik ugyanarra a cellára mutatnak.

**Értéktípusok a `tiles` alatt:**
- **lista** `[[x,y], …]`: egyenrangú variánsok. A motor a tile-koordináta hash-e alapján választ közülük (determinisztikusan).
- **9-slice objektum**: szomszédfüggő darabok. A 9 szerződéses kulcs (`tl t tr l c r bl b br`) mindig megvan.
  Az általános tereptípusok (út, víz, fal, híd) **kiterjesztett kulcsokat** is kapnak. Ezek opcionálisak: ha a motor nem
  ismeri őket, a szerződés szerint `c` kerül oda.

**Kulcsválasztás (referencia-implementáció: `tools/art/envlib.py` → `nine_key`, használja a `build_environment_review.py`):**
1. Egy szomszéd akkor „azonos”, ha a szemantikus neve ugyanaz, **vagy** szerepel a JSON `connects_with[<név>]` listájában.
   **A térképen kívüli szomszéd azonosnak számít** (így a pálya szélén nem keletkezik hamis perem).
2. A nyitott oldalak (N/E/S/W) halmazából a kulcs:

| Nyitott oldalak | Kulcs | | Nyitott oldalak | Kulcs |
|---|---|---|---|---|
| – | `c` | | W+E | `v` (1 tile széles függőleges sáv) * |
| N | `t` | | N+S | `h` (1 tile széles vízszintes sáv) * |
| S | `b` | | N+W+E | `v_t` (függőleges sáv felső vége) * |
| W | `l` | | S+W+E | `v_b` * |
| E | `r` | | N+S+W | `h_l` (vízszintes sáv bal vége) * |
| N+W / N+E | `tl` / `tr` | | N+S+E | `h_r` * |
| S+W / S+E | `bl` / `br` | | mind a 4 | `single` * |

   \* kiterjesztett kulcs. Ha mind a 4 oldal azonos, de **pontosan egy átló** nem, akkor belső sarok: `in_tl`, `in_tr`,
   `in_bl`, `in_br` * (különben `c`).
3. Ha a kulcs hiányzik a JSON-ból, `c`.
4. `nine_slice_variants[<név>][<kulcs>]` (opcionális): a kulcs további variánsai (az első elem maga a 9-slice cella).
   A motor hash alapján választ közülük. Jelenleg: út, víz és tető `c`, falfelület `b` (gyökér, kihunyt lámpás, lámpásjel-relief),
   sziklateteje `c`.

**`connects_with` (a jelenlegi M1 lapokon):** `house ↔ house_door` (az ajtó a ház része, a mellette lévő falrész nem kap peremet),
`water → bridge` (a híd alatt víz folyik, a víz nem kap partot a híd felé), `path → bridge` (az út folytatódik a hídon).

**Jelölők és `S`:** a jelölők (`P E L B N < > W`) alatt talaj van. A `P` alatt út, a többi alatt akkor út, ha legalább 2
oldalszomszédja út (vagy a pálya szélén áll, és a befelé eső szomszédja út). Az `S` (Örökmécses) alatt út, ha legalább 1 szomszédja út.
A referencia-mock ezt a szabályt használja. A motor saját szabálya ettől eltérhet (Lead Programmer, LP-W).

**Varratmentesség:** a 9-slice darabokat egyetlen folytonos „mélységmezőből” vágja a generátor (a nyitott oldalaktól mért távolság
± sima peremzaj, amely a tile sarkainál 0). Ezért bármely két darab, amelyet a fenti szabály egymás mellé tesz, varrat nélkül illeszkedik.

### 7.2 Biomok színhangulata

| Biom | Talaj (visszafogott) | Hangsúlyok | Hangulat |
|---|---|---|---|
| `village` | fű: `2f6633` alap, `1d4027` árnyék, `4f8f3c` fűszál; földút `75523a`/`4d3324` | mézszínű szalmatető (`b88a2e`/`7a4f1c`), krémes vakolat (`c9a77c`), meleg ablak- és lámpásfény (`e6c25a`, `fff0a8`) | késő délután, meleg |
| `forest` | moha: `1d4027` alap, `0f2419` árnyék; ösvény `75523a` lombavarral | sötét lombkorona (`0f2419`–`4f8f3c`), sötét patak (`14386b`), cián gombák (`3fd1c4`) | zöld félhomály, hűvös |
| `crypt` | kőlap `383e44`, fuga `2e2a3d`, a peremek ditherrel világosodnak | fal teteje sötét üresség (`1c1826`), kékes téglafelület (`3e4458`), cián biolumineszcencia | hideg, klausztrofób |
| `crypt_sanctum` | sötétebb kőlap `2e2a3d`/`232633`, ibolyásszürke micéliumfonalak (`4a4560`, `6e6a85`) | fehér fonalak a falon (`9d99b0`, `cfcbdc`), ritka cián pontok | nyomasztó; a telegraph-ok (meleg narancs-vörös) mindig a legerősebb kontrasztot adják |

- **Kontrasztszabály:** a talaj a biom rámpájának közép–sötét tartományában marad, a fénylépés legfeljebb 1–2 rámpafok, és az
  egyedi pixelzaj kis foltokban jelenik meg (nincs nagy, ismétlődő minta). A legvilágosabb színek (`f4f1f8`, `fff0a8`, `ffffff`) a
  karaktereknek, fényforrásoknak és effekteknek vannak fenntartva. Ezért a karakterek és a telegraph-ok kiemelkednek.
- **Fény:** balról felülről. Az utak és a vizek északi/nyugati peremén árnyék, a déli/keleti peremen fénylő perem, illetve
  habvonal van. A falak déli oldalán függőleges falfelület látszik (kripta, szentély, erdei szikla: 24 px), az északi/oldalsó
  peremen 3 px-es kőperem.
- **Kiegészítő paletta nincs.** Minden M1-es környezeti asset csak a `studio_base.hex` színeit használja.

### 7.3 Biomonkénti tartalom (M1)

| Biom | Szemantikus nevek | Megjegyzés |
|---|---|---|
| `village` | `ground` (4), `ground_decor` (4: fehér/meleg virág, lóhere, avar), `path`, `water` (nádas part), `wall` = alacsony fakerítés, `tree` (3), `house` (szalmatető + gerendavázas fal, ablakos/merevítős/sima falvariáns, mohos/új szalmás tetővariáns), `house_door`, `bridge` (deszkahíd korláttal), `prop_obstacle` (5: hordó, ládák, szénakazal, lámpásoszlop, terményes láda) | A kerítés kapcsolódásalapú: a `c` tartalék egy egyenes vízszintes kerítés. `house_door`: `b` = elülső ajtó lámpással, `t` = hátsó ajtó (2 ház ajtaja a felső soron van), lépcsővel a tetőperemnél. |
| `forest` | `ground` (4), `ground_decor` (5: páfrány, avar, gombák, gyökér, fényfolt), `path`, `water` (sötét patak, kavicsos part), `wall` = mohos sziklafal, `tree` (4, köztük egy fenyő), `bridge` (rönkhíd), `prop_obstacle` (5: mohos szikla, kövek, tuskó, tövisbokor, világító gombás tuskó) | A fák 32×32-ben, a lombkorona a tile széléig ér, és a tile alja árnyékban van: sűrű tömbben zárt erdőszegélyként olvasható, magányosan puha árnyékudvarú fa. |
| `crypt` | `ground` (5 kőlap-elrendezés: repedt, mohos), `ground_decor` (4: csontok koponyával, törmelék, világító gombák, micélium), `wall` (+3 falfelület-variáns), `prop_obstacle` (5: oszlop, urna, ledőlt kőtömb, csontkupac, gombás oszlop) | |
| `crypt_sanctum` | `ground` (4), `ground_decor` (4: micéliumcsomó, csontok, gombák, spórák), `wall` (lekerekített külső sarkok, lelógó fonalak), `prop_obstacle` (2 micéliummal körbefont oszlop) | A középre erősödő zöld fény M1-ben nem tile-ból jön (listás tile nem tud pozíciófüggő lenni). Javaslat: a motor egy fényréteggel oldja meg. |

### 7.4 Propok és NPC-k (M1)

- `game/assets/props/respawn_shrine/respawn_shrine.png` (64×64): **Örökmécses** – kerek kődobogó bronz berakással, kőoszlop,
  bronz tűzkosár meleg lánggal, ditheres fényudvar a dobogón (bináris alfa). Opcionális animáció:
  `respawn_shrine_anim.png` (256×64, 4 lángkocka, az 1. kocka azonos a statikus képpel).
- `game/assets/props/victory_portal/victory_portal.png` (64×32 = 2 kocka × 32×32): 0 = kihunyt lámpásoltár (micéliumfonalakkal),
  1 = aktív (arany láng, rúnakör a padlón, fénysugarak).
- NPC-k: `game/assets/characters/npc_<id>/npc_<id>.json` + `npc_<id>_idle.png` (2 kocka, 2 fps, csak `down`, pivot (32,60)).
  Forrás: `art/source/characters/npc_<id>/npc_<id>_parts.txt`, generátor: `python3 tools/art/build_npc.py <id> [--preview]`
  (a `build_character.py` NPC-testvére: kézzel rajzolt rétegek + „span” sávok, rétegenként sel-out körvonal).

### 7.5 Környezeti pipeline

| Lépés | Parancs |
|---|---|
| Tilesetek (mind a 4 biom) | `python3 tools/art/build_tilesets.py [biom …] [--preview]` |
| Egyedi propok | `python3 tools/art/build_props.py [--preview]` |
| NPC-k | `python3 tools/art/build_npc.py keeper_edra elder_halvard scout_liss` |
| Lefedettség-ellenőrzés (minden térképen előforduló név megvan-e) | `python3 tools/art/build_environment_review.py --check` |
| Review-lapok | `python3 tools/art/build_environment_review.py` → `art/review/environment_review.png`; `python3 tools/art/make_npc_review.py` → `art/review/npcs_review.png` |

Mindegyik determinisztikus: ugyanabból a forrásból bájtra azonos PNG készül. Közös segédkönyvtár: `tools/art/envlib.py`
(paletta, zaj, dither, sel-out réteg, 9-slice kulcslogika).

## 8. Asset pipeline

1. **Forrás:** `art/source/` (generáló Python-szkript vagy szerkeszthető forrás). Minden asset reprodukálható legyen.
2. **Export:** PNG a `game/assets/` mappába, a fenti mappa- és névkonvenciók szerint.
3. **Validálás:** `python3 tools/art/validate_assets.py` – méret, rács, bináris alfa, paletta.
4. **Godot import:** a projekt alapértelmezett szűrője nearest (`ARCHITECTURE.md`), mipmap nélkül.
5. **Előnézet:** felnagyított (4×, nearest) PNG a `build/previews/` mappába (nem kerül commitba), vizuális ellenőrzésre.

## 9. Nyilvántartás

### Asset-nyilvántartás
| Asset | Útvonal | Állapot | Készítette | Dátum |
|---|---|---|---|---|
| Játékos-prototípus – idle (4 irány × 4 kocka) | `game/assets/characters/player/player_idle.png` | Prototípus, CD-validálásra vár (M1.B1/B2) | Art Director | 2026-11-29 |
| Játékos-prototípus – walk (4 irány × 6 kocka) | `game/assets/characters/player/player_walk.png` | Prototípus, CD-validálásra vár (M1.B1/B2) | Art Director | 2026-11-29 |
| Játékos animáció-metaadat | `game/assets/characters/player/player.json` | Kész | Art Director | 2026-11-29 |
| Játékos forrás (pixeltérképek, rig) | `art/source/characters/player/` | Kész | Art Director | 2026-11-29 |
| CD-áttekintő lap (nem játékasset) | `art/review/player_proto_review.png` | Kész | Art Director | 2026-11-29 |
| Játékos – attack (4 irány × 4 kocka, 18 fps) | `game/assets/characters/player/player_attack.png` | Kész (M1.C3), CD-áttekintésre | Art Director | 2026-11-29 |
| Játékos – dodge (4 × 4, 16 fps) | `game/assets/characters/player/player_dodge.png` | Kész (M1.C3) | Art Director | 2026-11-29 |
| Játékos – hurt (4 × 2, 8 fps) | `game/assets/characters/player/player_hurt.png` | Kész (M1.C3) | Art Director | 2026-11-29 |
| Játékos – death (4 × 5, 8 fps, loop nélkül) | `game/assets/characters/player/player_death.png` | Kész (M1.C3) | Art Director | 2026-11-29 |
| Kardív-effekt (4 × 4, 64×64, pivot 32,32) | `game/assets/effects/slash/slash.png`, `slash.json` | Kész | Art Director | 2026-11-29 |
| Spóragömb-lövedék (1 × 4, 16×16) | `game/assets/effects/spore_orb/spore_orb.png`, `spore_orb.json` | Kész | Art Director | 2026-11-29 |
| Spórás (6 animáció, 4 irány) | `game/assets/characters/sporeling/` | Kész | Art Director | 2026-11-29 |
| Kriptaspórás (9 animáció, 4 irány) | `game/assets/characters/crypt_sporeling/` | Kész | Art Director | 2026-11-29 |
| Spóraanya – boss (8 animáció, csak `down`, 128×128) | `game/assets/characters/spore_mother/` | Kész; **a vászonméret CD-jóváhagyásra vár** | Art Director | 2026-11-29 |
| Lény-források (pixeltérképek, rigek) | `art/source/characters/{sporeling,crypt_sporeling,spore_mother}/` | Kész | Art Director | 2026-11-29 |
| Generátorok | `tools/art/character_combat.py`, `build_creature.py`, `creature_boss.py`, `build_effects.py`, `make_combat_review.py` | Kész | Art Director | 2026-11-29 |
| CD-áttekintő lapok (nem játékasset) | `art/review/combat_player_review.png`, `art/review/creatures_review.png` | Kész | Art Director | 2026-11-29 |
| Tileset – `village` (Lámpásvölgy) | `game/assets/tiles/village/village_tiles.png` + `.json` | M1 – kész, CD-review-ra vár | Art Director (ART-E) | 2026-11-29 |
| Tileset – `forest` (Suttogó Rengeteg) | `game/assets/tiles/forest/forest_tiles.png` + `.json` | M1 – kész, CD-review-ra vár | Art Director (ART-E) | 2026-11-29 |
| Tileset – `crypt` (Spórakripta) | `game/assets/tiles/crypt/crypt_tiles.png` + `.json` | M1 – kész, CD-review-ra vár | Art Director (ART-E) | 2026-11-29 |
| Tileset – `crypt_sanctum` (Micéliumszentély) | `game/assets/tiles/crypt_sanctum/crypt_sanctum_tiles.png` + `.json` | M1 – kész, CD-review-ra vár | Art Director (ART-E) | 2026-11-29 |
| Örökmécses (respawn shrine) + 4 kockás lánganimáció | `game/assets/props/respawn_shrine/respawn_shrine.png`, `respawn_shrine_anim.png` | M1 – kész | Art Director (ART-E) | 2026-11-29 |
| Győzelmi portál (inaktív, aktív) | `game/assets/props/victory_portal/victory_portal.png` | M1 – kész | Art Director (ART-E) | 2026-11-29 |
| NPC – Edra (`keeper_edra`), idle 2 kocka, down | `game/assets/characters/npc_keeper_edra/` | M1 – kész | Art Director (ART-E) | 2026-11-29 |
| NPC – Halvard (`elder_halvard`), idle 2 kocka, down | `game/assets/characters/npc_elder_halvard/` | M1 – kész | Art Director (ART-E) | 2026-11-29 |
| NPC – Liss (`scout_liss`), idle 2 kocka, down | `game/assets/characters/npc_scout_liss/` | M1 – kész | Art Director (ART-E) | 2026-11-29 |
| NPC-források (pixeltérképek, sávok) | `art/source/characters/npc_*/` | Kész | Art Director (ART-E) | 2026-11-29 |
| Környezeti generátorok | `tools/art/envlib.py`, `build_tilesets.py`, `build_props.py`, `build_npc.py`, `build_environment_review.py`, `make_npc_review.py` | Kész | Art Director (ART-E) | 2026-11-29 |
| CD-áttekintő lapok (nem játékasset) | `art/review/environment_review.png`, `art/review/npcs_review.png` | Kész | Art Director (ART-E) | 2026-11-29 |
| Méretarány-tanulmány (nem játékasset, A/B/C/D változat, TASK-M1-A4) | `art/review/scale_study*.png`, `art/review/scale_study_notes.md`, `art/source/scale_study/`, `tools/art/scale_study_*.py` | Tanulmány, CD-döntésre vár (a végleges arányokat nem rögzíti) | Art Director | 2026-11-29 |

### Karakterprototípus-validálás (M1.B1, 2026-11-29)

**A karakter:** fiatal felnőtt kalandor. Kék, tüskés anime frizura (a hideg haj-rámpából, egy felálló tinccsel), piros tunika
puffos ujjal, barna bőrmellény fűzéssel, alkarvédő, sötét nadrág, magas csizma, arany csatos öv, a bal csípőn rövid kard hüvelyben.
Paletta: csak `studio_base.hex` (32 szín a 71-ből), bináris alfa, színes sel-out körvonal, fény balról-felülről.

**Mért adatok** (`idle`, `down`, 0. kocka):

| Mérőszám | Érték | Cél (2. pont) |
|---|---|---|
| Karaktermagasság | **49 px** (a hajtetőtől a talpig), a felálló tinccsel 50 px | 44–52 px ✔ |
| Fej (hajtető–áll) | 10 px → **≈ 1/4,9** testmagasság | 1/5–1/6 (a sáv alsó szélén) |
| Szélesség | 22 px (a puffos ujjakkal és a kardhüvellyel) | – |
| Vászon kihasználtsága | magasság 78% (y = 10…59), szélesség 34% (x = 21…42) | – |
| Szabad hely | felül 9–10 px, oldalt kb. 21 px mindkét oldalon | – |
| Képernyő (640×360) | a karakter ≈ 1,5 tile magas; függőlegesen ~7 karakternyi látszik | – |
| Stabilitás | a talp minden kockán a 59. sorban végződik; bob: max. 1 px; a tükrözött `left` is x = 32 körül marad | ✔ |

**Iterációk:**
1. Első változat: sisakszerű, kerek haj, téglalap törzs, 2 px vastag (buzogányszerű) kardhüvely, túl keskeny oldalnézeti törzs.
2. Javítás: tüskés anime frizura felálló tinccsel és oldaltincsekkel, keskenyebb derék, puffos ujj, 1 px-es hüvely (kardként olvasható),
   szélesebb oldalnézeti törzs és új profil (orr, fül, előreeső frufru, tarkótüskék).
3. Javítás: a hátulnézeti haj „pöttyös” zaját folytonos tincsvonalakra cseréltem. A szemek 3 px-es szempilla-vonalat és 2 px-es kék
   íriszt kaptak csillanással (a fehér pixel alatta „álmos” hatást keltett). Oldalnézeti idle-ben a távoli kart elrejtettem (piros folt volt).

**Javaslat a CD-nek (D-007, M1.B2): a 64×64-es vászon megfelelő, és maradjon az alap** a mozgás- és állapotanimációkhoz
(`idle`, `walk`, `hurt`, `death`). Indoklás:
- A 49 px-es, nem chibi arányú figura kényelmesen elfér, és marad hely a frizurának, a bobnak és a sapkáknak/sisakoknak (felül ~10 px).
- 32×32-es tile mellett a karakter 1,5 tile magas: jól olvasható, és nem takar ki túl sokat a 640×360-as képből.
- Az arc 8 px széles. Ennyi elég a kifejező anime szemekhez és a frizurához, de kevesebb már nem lenne.
- **Korlát – támadásanimáció:** a kard 18 px (markolat 5 + penge 13), a kar kb. 13 px. Oldalra lendített karddal a hatótáv a
  vállból ~30 px, ami a 64 px-es vászon szélét (vállból 22–25 px) **túllépi**. A fej fölötti ív a vászon tetejét is elérné.
  Két lehetőség: (a) az `attack` animáció **96×96-os kockákat** kap ugyanazzal a talpponttal (pivot 48, 92), vagy (b) a test a 64×64-es
  vásznon marad, a kardívet (smear) pedig **külön effekt-sprite** rajzolja. **Javaslat: (b)**. Így minden testanimáció azonos
  vásznon marad, az effekt újrahasznosítható (más fegyverekhez is), és a hitboxhoz is jól illeszthető. Ehhez a döntéshez a CD jóváhagyása kell
  (karaktervászon-paraméter), és a Lead Programmerrel egyeztetni kell.
- Nyitott (5. pont): a talajárnyék. Javaslat: a motor rajzolja külön rétegként (félig átlátszó ellipszis modulate-tel), mert a sprite
  alfája bináris. A review-mockban 50%-os dither-árnyék látszik helyette.

### Paletta változásai
| Dátum | Változás | Indoklás |
|---|---|---|
| 2026-11-29 | Ideiglenes alappaletta létrehozása | M0 – a pipeline teszteléséhez |
| 2026-11-29 | Új kiegészítő paletta: `art/palettes/ext_mycelium.hex` (11 szín: 6 biolumineszcens zöld, 5 poros mályva), csak a Kriptaspórás, a Spóraanya és a `spore_orb` mappájában | A spóra-izzáshoz és a micélium-fényhez az alappalettában nincs megfelelő zöld izzás és mályva kalapszín (6.6) |
