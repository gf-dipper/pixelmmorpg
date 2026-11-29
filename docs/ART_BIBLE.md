# Art Bible

> **Tulajdonos:** Art Director. A „Rögzített döntések” csak CD-jóváhagyással módosíthatók.
> **Ellenőrzés:** `python3 tools/art/validate_assets.py` (szabályok: `tools/art/asset_rules.json`)
> **Utolsó frissítés:** 2026-11-29 (M1.B1 karakterprototípus)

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

## 7. Környezet és tilesetek

- Tile: 32×32. Tileset-lapok: `game/assets/tiles/<biom>/<nev>.png`, a méretük 32 többszöröse.
- Autotile: a Godot TileSet terrain rendszeréhez igazodó elrendezés (a részletes sablont az M1-ben dolgozzuk ki).
- Propok (fák, házak, ládák): `game/assets/props/`, a méretük **16 többszöröse** (rugalmasabb, mint a 32, de rácsra illeszkedik).
- Rétegek: talaj → talajdekoráció → objektumok (y-sort) → felső réteg (lombkorona, tetők).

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
