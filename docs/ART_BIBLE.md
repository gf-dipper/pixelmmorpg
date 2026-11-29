# Art Bible

> **Tulajdonos:** Art Director. A „Rögzített döntések” csak CD-jóváhagyással módosíthatók.
> **Ellenőrzés:** `python3 tools/art/validate_assets.py` (szabályok: `tools/art/asset_rules.json`)
> **Utolsó frissítés:** 2026-11-29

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
| – | – | – | – | – |

### Paletta változásai
| Dátum | Változás | Indoklás |
|---|---|---|
| 2026-11-29 | Ideiglenes alappaletta létrehozása | M0 – a pipeline teszteléséhez |
