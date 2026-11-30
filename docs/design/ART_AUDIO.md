# Művészeti irány 2.0 és hang – tervezési javaslat (T9)

> **Tulajdonos:** Art Director. **Állapot:** tervezési javaslat a CD-nek. **Semmit nem rögzít**, assetet nem gyárt. A CD döntéseit
> a Technical Writer veszi fel a GDD-be (D-xxx), az Art Bible „Rögzített döntések” szakasza csak CD-jóváhagyással változik.
> **Keretek:** D-002 – D-009, D-015 – D-017 (B+), D-029 (egeres célzás), D-030 (Három Erő, semleges micélium), D-032/D-033
> (transzmog, csak kozmetikai bolt), D-035; **a CD 2026-11-30-i döntése: a 8 irányú mozgás és a 8 irányú játékoskarakter a
> végleges cél (a D-008 módosul), M3-ban a 4 irányú sprite átmenetként elfogadható; a „Mélyülő 1–10” a hivatalos név.**
> **Kapcsolódó:** `ART_BIBLE.md`, `CHARACTER.md` (1.2, 6.), `COMBAT_PVP.md` (1., 2.), `CONTENT.md` (8.), `WORLD_LORE.md` (3.7, 3.8,
> 4.5, 5.4), `ITEMS_ECONOMY.md` (2.1, 2.7). **Forrás a PixelLab-adatokhoz:** a PixelLab MCP-dokumentáció helyi másolata
> (2026-11-30) és a PixelLab ÁSZF (letöltve 2026-11-30). Az árak generálásban („gen”) értendők, és változhatnak.
> **Utolsó frissítés:** 2026-11-30

Jelölés: **[J]** = javaslat · **[E]** = ellenőrizendő a próbán vagy a szolgáltatónál · minden szám becslés.

## 0. Összefoglaló

| Téma | Javaslat |
|---|---|
| Pipeline | PixelLab → **nyers export (a forrás része)** → determinisztikus import-szkript (talppont, vászon, paletta, alfa, sheet, JSON) → `validate_assets` + `sprite_metrics` + rétegillesztés-ellenőrzés → review-lap → Aseprite-finomítás → CD-jóváhagyás |
| Stílushorgony | **Hibrid (H-3):** PixelLab-feltárás 3 irányban, a CD választ, egy ember (pixel artist vagy a CD Aseprite-ban) „aranystandarddá” polírozza; ez lesz minden későbbi hívás `style_image`-e |
| Irányok | **8 irány a játékosnak** (5 egyedi + 3 tükrözött), lények 4 irányban; a pipeline már most 8 irányra készül, M3-ban 3 irány generálódik, a 2 átló utólag adható hozzá |
| Paper doll | **B: horgonyos hibrid** – animált réteg csak a test, az öltözet és a köpeny; fej, haj, sisak irány-sprite fej-horgonnyal; fegyver 16 szögű sprite kéz-horgonnyal; kesztyű, csizma, festés palettacsatornán. Előtte **P1-próba** |
| Felső test / láb | **Nincs szétválasztás** az indulásra (előre-hátra lejátszott járás), a 8 irányú mozgásteszt dönti el |
| Telegraph | **Szín = veszély** (COMBAT E2), **perem és textúra = Erő**; ditheres kitöltés, a telegraph-színek a környezetben tiltottak |
| Hang | Hibrid: főtéma és régiótémák **ember zeneszerzőtől**, tömeg-SFX és ambient PixelLab/AI-ból, **telegraph- és UI-hangok saját szintézissel** (determinisztikus) |
| Költség (5 régiós kiadás) | B-vel, 8 iránnyal, 2 testalkattal **≈ 40 000 gen (≈ 8 hónap Artisan)** hang nélkül, ≈ 44 000 gen hanggal; **a szűk keresztmetszet a kézi utómunka: ≈ 1 500 óra** |

## 1. A PixelLab-pipeline

### 1.1 A lánc a prompttól a Godot-assetig

| # | Lépés | Ki / mi | Kimenet | Kapu |
|---|---|---|---|---|
| G0 | **Asset-kártya**: id, típus, vászon, nézet (`low top-down`), irányok, animációlista (kocka, fps), paletta-készlet, stílushorgony-id, B+ méret | AD (agent), a WD briefje alapján | `art/source/pixellab/<id>/brief.json` | a kártya teljes, a méret a B+ sávban |
| G1 | **Generálás** MCP-n: `create_character` / `animate_character` / `create_object_pro_flash` / `create_topdown_tileset` (pro) stb., mindig a horgonnyal és a palettával, ahol az eszköz elfogadja | AD (agent) | job-id, ár, prompt, seed a `manifest.json`-ba | a költség a havi keretben (`get_balance`) |
| G2 | **Nyers export megőrzése**: a letöltött ZIP/PNG változatlanul | agent | `art/source/pixellab/<id>/raw/` | – |
| G3 | **Import-konverzió** (új eszköz, [J] `tools/art/pixellab_import.py`): irányok átnevezése, kivágás, talppont, alfa, palettára vetítés, sheet, JSON | agent, determinisztikus | `game/assets/...` + JSON | a konverzió bájtra azonos újrafuttatáskor |
| G4 | **Automata ellenőrzés**: `validate_assets.py`, `sprite_metrics.py`, [J] palettahiba-jelentés, [J] réteg- és horgonyillesztés, [J] „árva pixel” és körvonalrés-lint | agent | jelentés | 0 kemény hiba |
| G5 | **Review-lap**: 1×/2×/4× nagyítás, a horgony-asset mellett, B+ jelenet-mock 640×360-on | agent (`make_*_review.py` mintájára) | `art/review/<id>_review.png` | AD-önellenőrzés az Art Bible szerint |
| G6 | **Kézi finomítás** Aseprite-ban (CD gépe vagy szabadúszó): arc, kéz, fegyversziluett, varratok, tükrözési hibák | ember | `art/source/pixellab/<id>/<id>.aseprite` → G3–G5 újra | – |
| G7 | **CD-jóváhagyás** a review-lap alapján; állapot az Asset-nyilvántartásban | CD | „Jóváhagyva” | – |
| G8 | **Godot-import** (nearest, mipmap nélkül) és játékbeli képernyőkép-ellenőrzés | LP + QA (`screenshot_check.py`) | jelenet | pixel-perfect 2× és 3× skálán |

**Reprodukálhatóság (Art Bible 8.1 kiterjesztése [J]):** az AI-generálás nem determinisztikus (a `create_character`-nek nincs is
seedje), ezért **a nyers PixelLab-export és az Aseprite-fájl a forrás**, a konverzió pedig szkript. A szabály így marad: ugyanabból
a forrásból bájtra azonos PNG készül.

### 1.2 Konverzió a mi formátumunkra

| Elem | PixelLab-kimenet | Mi kell (Art Bible) | Konverziós szabály [J] |
|---|---|---|---|
| Irányok | `south, south-east, east, north-east, north, north-west, west, south-west` | `down, left, right, up` (+ átlók) | átnevezés; **sorrend 8 iránynál: `down, left, right, up, down_left, down_right, up_left, up_right`** – az első 4 sor a mai sheetekkel kompatibilis |
| Vászon | v3: a megadott méret; pro: a figura kisebb a vászonnál; standard: ~40%-kal nagyobb vászon | 64×64, a figura ~44–52 px | a generálási méretet a próba állítja be úgy, hogy a figura ~49 px legyen; **átméretezés tilos**, csak kivágás és margó (`set_canvas_size` ingyenes, vagy a saját szkript) |
| Talppont | a sheet pivotja `cell-center` | (32, 60), a talp az 59. sorban | a legalsó fedett sor és a talp-oszlop középpontja alapján eltolás; animáción belül egy közös eltolás (nincs kockánkénti ugrálás) |
| Alfa | lehet félig átlátszó | bináris | küszöb 50%-on, majd jelentés az érintett pixelekről |
| Paletta | `palette` paraméter: 2–256 szín, a `create_character`-nél csak `mode="pro"`-ban | `studio_base.hex` (71) + a mappa `ext_*` palettái | **mindig utólagos vetítés** a saját szkripttel (OKLab-távolság), a > 6 ΔE-s pixeleket a jelentés jelöli; ahol lehet, a `palette` paraméterrel is generálunk |
| Sheet | `/spritesheet` ZIP: soronként animáció×irány, a cellák a legnagyobb kockához igazítva | sor = irány, oszlop = kocka, animációnként 1 PNG | újravágás a mi elrendezésünkre, JSON (`frame_size`, `pivot`, `directions`, `animations`) |
| Tükrözés | `mirror_animation` ingyenes | `left` = `right` tükre (Art Bible 6.1) | a tükrözést a saját szkript végzi (pontos tengely), a PixelLabban nem fizetünk a 3 tükrözött irányért |
| Tileset | Wang (sarokalapú) 16/25 tile, `?layout=godot` | 9-slice + kiterjesztett kulcsok (7.1) | **átadás az LP-nek:** új biomoknál a Godot terrain „Match Corners” módja; a régi 9-slice a M1-biomokon marad |
| Prop | PNG, `foot` (szobáknál) | pivot, `collision`, 16 többszöröse (7.6.1) | a pivot a legalsó fedett sorból, a méret 16-ra kerekítve margóval, a collision a kártyából |

### 1.3 Mi automatizálható, és mi marad kézi

| Automatizálható (agent) | Kézi (ember) |
|---|---|
| asset-kártyák a WD briefjeiből; MCP-hívások sorba állítása; költségnapló | a stílushorgony kiválasztása és polírozása |
| letöltés, nyers export archiválása, import-konverzió | arcok, kezek, ujjak, fegyversziluettek javítása |
| palettavetítés, alfa, árva pixelek, sel-out körvonal újrarajzolása (a meglévő `envlib` logikával) | animációs ívek (súly, ütemezés) ellenőrzése, ha a generált mozgás „úszik” |
| talppont- és bob-mérés (`sprite_metrics`), fej- és kéz-horgony kinyerése, rétegillesztési diff | tileset-varratok, amelyeket a szkript nem tud elsimítani |
| review-lapok, jelenet-mockok, előtte–utána összevetés | a review-lap megítélése és a CD-jóváhagyás |
| változatok palettacserével (lény-, festék-, ritkaságváltozat) | zene kiválasztása, telegraph-hangok végső hangolása |

**Előfeltételek (nem az AD hatásköre):** a PixelLab MCP-szerver felvétele a `.claude` beállításaiba (koordinátor/CD), az API-token
titokként kezelve (soha nem kerül commitba); a hangfájlok a `backblaze.pixellab.ai` CDN-ről jönnek, ennek elérhetőségét a
sandboxból ellenőrizni kell [E].

### 1.4 Minőségkapuk (számszerűen)

| Kapu | Feltétel |
|---|---|
| Technikai (G4) | 0 validátorhiba; talp minden kockán az 58–59. sorban; bob ≤ 1 px; palettán kívüli pixel 0 (a vetítés után) |
| Illesztés (paper doll) | a fej- és kéz-horgony a kockák ≥ 95%-ában ±1 px-en belül; rétegek között 0 „lyuk” (átlátszó rés a test és az öltözet között) |
| Stílus (G5) | a horgony mellett: azonos körvonal-logika (sel-out), fény balról-felülről, a B+ méretsávban, nem chibi (fej 1/5–1/6) |
| Olvashatóság | 640×360-on, 1× nagyításban a sziluett, a fegyvertípus és a páncélsúly felismerhető (ITEMS G8) |
| Kézi idő | célérték **≤ 1,5 perc / kocka** átlagosan az öltözet-lapokon (a P1-próba méri) |

## 2. Stílushorgony

### 2.1 A kezdő referenciakészlet

| Elem | Tartalom | Miért |
|---|---|---|
| Főkarakter | alap-testalkat semleges ruhában: 8 irányú rotáció + `idle` és `walk` (`down`, `right`) | a paper doll alapja, az arányok és az arc mércéje |
| 1 lény | a Spórás újrarajzolva (4 irány, `idle` + `attack`) | a micélium-nyelv (4.5) és a lények részletessége |
| 1 tileset | Mohaszél: fű ↔ földút, fű ↔ patak, erdőtalaj | a talaj kontrasztszabálya (Art Bible 7.2) |
| 1 prop | `tree_oak` (80×96) + az Örökmécses | a B+ méretrend és a fényforrások |

### 2.2 Változatok

| | H-1: ember pixel artist rajzolja | H-2: csak PixelLab-iteráció | **H-3: hibrid** (javasolt) |
|---|---|---|---|
| Minőség | a legjobb, egyedi | változó; a „PixelLab-ízt” nehéz elkerülni | jó: emberi döntés a kulcspontokon |
| Költség | szabadúszó-díj, piaci becslés ~1 500–4 000 € a 4 elemre [E] | ~300–600 gen | ~600 gen + 1–2 hét polírozás (CD vagy szabadúszó, ~500–1 500 € [E]) |
| Illeszkedés a PixelLabhoz | a generált anyagnak kell igazodnia hozzá; az eltérés nagyobb lehet | a legjobb | jó: a horgony PixelLab-alapú, ember javította |
| Jogi oldal | tiszta szerzői jog | a tisztán gépi kimenet védelme bizonytalan (7.3) | a kézi munka növeli a védhetőséget |

**Javaslat: H-3.** 1. hét: 3 stílusirány × 4 elem PixelLabbal (például „klasszikus 16 bites RPG”, „részletes anime”, „puha,
festői”), a CD választ. 2–3. hét: a kiválasztott irány polírozása Aseprite-ban. A kész horgony lesz a `style_image` / `style_character_id`
/ `style_images` / `style_room_id` minden későbbi hívásban.

### 2.3 A mostani prototípus-art sorsa

- **Helykitöltő marad** a játékban, amíg régiónként le nem cseréljük. Az M1-es lánc így mindvégig játszható.
- **Mérce marad:** a B+ méretrend, a 64×64-es vászon, a talppont és a paletta-szabályok az M1-assetekből jöttek, a generált anyag ezekhez igazodik.
- **Nem stílushorgony:** a procedurális M1-figura egyszerűbb, mint a cél. A próbán viszont `style_image`-ként is kipróbáljuk (összevetésnek).
- **A generátorok megmaradnak** (`tools/art/`): a telegraph-alakzatok, a szögkvantált effektek (4.4) és a házgenerátor továbbra is hasznos. A
  lecserélt assetek „legacy” jelölést kapnak, törlés csak a csere után, egyenként.

## 3. Karakterek

### 3.1 Nyolc irány (CD-döntés, 2026-11-30)

- **Irányok:** 5 egyedi (`down, down_right, right, up_right, up`), 3 tükrözött (`left, down_left, up_left`). A tükrözött oldalon a
  fegyveres kéz felcserélődik. Ez a pixel-RPG-kben elfogadott, és a B paper dollnál (3.4) a fegyver külön réteg, ezért kevésbé zavar.
- **Szabály az öltözetekre [J]:** a test-öltözet közel szimmetrikus. Az aszimmetrikus részlet (egy vállvért) a horgonyos rétegekre kerül.
- **M3-átmenet:** a `create_character` v3 referencia nélkül mindig 8 rotációt ad; az animációkat M3-ban csak `down, right, up` irányban
  generáljuk, az átlók később ugyanabba az animációcsoportba kerülnek (`animation_group_id`), újrakezdés nélkül.
- **Lények:** 4 irány (3 egyedi). Kivétel: emberszabású elitek és bossok, egyedileg (COMBAT 2.2).
- **Átadás LP:** 8 soros sheet-sorrend (1.2) és a `directions` mező; a kvantált nézési irány (45°) a célzásból.

### 3.2 Költség: 8 vs. 4 irány (egy teljes animált réteg)

Feltételezett animációkészlet (COMBAT 2.2 + gyűjtés): 6 általános (`idle` 4, `walk` 6, `dodge` 4, `cast` 6, `hurt` 2, `death` 5) +
4 fegyvercsalád × 2 támadás (átlag 5 kocka) + `gather` 6 + `interact` 4 = **16 animáció, 77 kocka irányonként**.
PixelLab-ár 64×64-en: animáció irányonként ≈ **1 gen** (v3 ≤ 8 kocka, pixminimax 4/8 kocka, template ≤ 92 px), karakter v3-mal 2 gen,
állapot (`create_character_state`) 10 gen, `transfer_outfit` 10 gen / 15 kocka.

| | 4 irány (3 egyedi) | **8 irány (5 egyedi)** | Arány |
|---|---|---|---|
| Animáció × irány (első kör) | 48 gen | 80 gen | 1,67× |
| Alap-test iterációval (×3) | ~150 gen | ~250 gen | |
| Kocka / réteg (ennyit kell ellenőrizni) | 231 | **385** | 1,67× |
| Öltözet-lap (`transfer_outfit`, +30% újra) | ~210 gen | ~340 gen | 1,67× |
| Fej/haj/sisak irány-sprite (3 póz × irány) | 12 sprite | 24 sprite | 2× (kicsi) |
| Fegyver (16 szög) | 16 sprite | 16 sprite | 1× |

**Következtetés:** a 8 irány generálásban olcsó (egy karakter ~+100 gen), a költség a **rétegek számával szorzódik** (3.4), és a kézi
ellenőrzés 1,67×-os. Ezért a rétegarchitektúra fontosabb döntés, mint az irányszám.

### 3.3 Felső test és láb a célzáshoz

| | **F-0: nincs szétválasztás** (javasolt) | F-1: oldalazó járás (+2 animáció) | F-2: felső test + láb külön lap |
|---|---|---|---|
| Működés | harcban a test a kurzor felé néz; ha a mozgás > 90°-kal eltér, a `walk` visszafelé játszódik | mint F-0, plusz `strafe_left/right` a 90°-os esetre | a láb a mozgás, a törzs a célzás irányába; 8×8 kombináció futásidőben |
| Art-költség | 0 | +2 anim × 5 irány × minden animált réteg (~+12%) | minden animált réteg kétszer (~+45–60%), derékillesztés minden öltözeten |
| Kockázat | 45°-os átmeneteknél enyhe „csúszás” | kicsi | a derékvonal minden öltözeten varrat-forrás; a PixelLab nem így generál |

**Javaslat: F-0 az induláshoz**; ha a 8 irányú mozgásteszt „holdjárást” mutat, első lépésként F-1. Az F-2 csak akkor, ha a teszt
egyértelműen igazolja (döntési kérdés: 9. pont 4.).

### 3.4 Paper doll vagy sült sprite

A CHARACTER 1.2 és az ITEMS 2.1/2.7 szerint látható felszerelés kell (6 kozmetikai slot, fegyvertípus-olvashatóság, transzmog).

| | A: teljes paper doll | **B: horgonyos hibrid** (javasolt) | C: sült sprite |
|---|---|---|---|
| Lényeg | minden slot (fej, haj, test, kéz, láb, köpeny, fegyver, kiegészítő) teljes animált réteg | animált réteg csak: **test, öltözet (test+láb+kéz), köpeny**; fej/haj/sisak: irány-sprite a **fej-horgonyon**; fegyver: 16 szögű sprite a **kéz-horgonyon**; kesztyű, csizma, festés, ritkaság: **palettacsatorna** | kultúra × testalkat × páncélsúly kész lapjai |
| Látható felszerelés | minden slot | minden slot (a kesztyű és a csizma színként, nem formaként) | csak a páncélsúly |
| Gen (8 irány, 2 testalkat, kiadás) | ~76 000 | **~17 400** | ~10 200 (de transzmog nincs) |
| Kocka kézi ellenőrzésre | ~86 000 | ~18 000 + 1 600 sprite | ~11 500 |
| PixelLab-illeszkedés | gyenge: a rétegeket diffel kell kivágni | jó: az öltözet a `transfer_outfit`-tal **a test kockáira** készül (a póz marad), a horgonyok mérhetők | jó |
| Ütközés | gazdaságilag kivitelezhetetlen | – | ütközik az ITEMS 2.7-tel és a G8-cal |

**Miért működik a B:** a `transfer_outfit` egy meglévő animáció pózát tartja meg, így minden öltözet-lap kockára pontosan illeszkedik
az alap-testhez; a fej és a fegyver nem animált réteg, hanem a test kockáiból mért horgonypontra helyezett kis sprite (a klasszikus
2D MMO-technika). A sisak elrejti a hajat (`hides_hair`). A színeket egy index-paletta shader cseréli (bőr 8, haj 10, festék, ritkaság).

### 3.5 A B rétegei

| Réteg | Technika | Darab az indulásra [J] | Testalkatonként? |
|---|---|---|---|
| Alap-test (bőr-csatornával) | animált, 16 anim × 5 irány | 1 | igen |
| Öltözet (test + láb + kéz) | animált, `transfer_outfit` az alap-test kockáin (tartalék: `create_character_state` + azonos skeleton-v3 pózok) | 18 (3 súly × 4 szint + 5 kulturális kezdő + 1 újonc) | igen |
| Köpeny | animált, az öltözet mögé/fölé (irányfüggő sorrend) | 4 | igen |
| Fej (arc) | 3 póz (normál, sérült, fekvő) × 8 irány a fej-horgonyon | 10 (5 kultúra × 2) | nem (azonos fejméret) |
| Haj | mint a fej, palettacserés | 10 forma × 10 szín | nem |
| Sisak, csuklya | mint a fej | 12 | nem |
| Fegyver, kiegészítő | 16 szög a kéz-horgonyon + szögindex kockánként; az íjnak 2 állapota; a suhintás külön effekt (Art Bible 6.4) | 35 fegyver + 10 kiegészítő | nem |
| Kesztyű, csizma, festék, ritkaság | palettacsatorna az öltözet-lapon (fenntartott rámpák) | – | – |

**Átadás LP:** index-paletta shader, rétegsorrend irányonként (köpeny, hátsó kar, fegyver), horgony-táblák betöltése
(`anchors.json`: kockánként fej- és kéz-pont + fegyverszög-index). **NPC-k:** az emberi NPC-k a paper dollból állnak össze (0 gen).

### 3.6 A P1-próba (az előfizetés első hónapjában)

| Tartalom | Mérés | Siker |
|---|---|---|
| 1 alap-test (8 irány), `idle`, `walk`, 1 támadás; 1 öltözet kétféleképpen (`transfer_outfit` vs. állapot + skeleton); 2 haj, 1 sisak; 1 kard 16 szögben | ténylegesen elköltött gen; kézi perc/kocka; horgonyhiba; palettahiba; CD-ítélet a review-lapon | horgony ±1 px ≥ 95%; ≤ 1,5 perc/kocka; a CD elfogadja a stílust |

Keret: ~400–600 gen, 2 hét. Ha a B megbukik: tartalék a kevesebb öltözet (12) + 1 testalkat, vagy a C kezdő lapjai egy későbbi B-vel.

## 4. Lények, környezet, effektek

### 4.1 Lények

| Típus | Technika | Megjegyzés |
|---|---|---|
| Alaplény (humanoid) | `create_character` v3 (2 gen) + animációk 3 irányban | 6–8 animáció (`idle, walk, windup, attack, hurt, death` + 1–2 extra) |
| Alaplény (négylábú, egyedi test) | `create_character_pro_flash` `template_id` (6 gen) vagy `custom` (csak v3/pixminimax animáció) | gomba-, gyökér-, kristálylényeknél `custom` |
| Változat (CONTENT 8.2: 2–3 / alaplény) | **~60% palettacsere** (0 gen, `ext_*` paletta), ~40% `create_character_state` (10 gen) + újraanimálás | elit-aura (COMBAT 3.2) shaderrel, nem új sprite |
| Boss | 128×128 (Q-005), v3 3 gen + animációk irányonként 2 gen | csak az emberszabásúak kapnak 8 irányt |
| NPC-portré | `create_portrait_character` (10 gen) a sprite-ból | csak a kulcs-NPC-knek |

### 4.2 Környezet biomonként

| Elem | PixelLab-eszköz | Darab / biom | Megjegyzés |
|---|---|---|---|
| Talaj-átmenetek | `create_topdown_tileset` **pro** (15 gen, `view: low top-down`, `style_image`) | ~6 | lánc a `base_tile_id`-vel; a talaj `outline_mode: segmentation` (nincs rácsvonal) |
| Díszítő tile-ok | `create_tiles_pro` (10 gen / 16 tile, `tile_view: top-down`) | 2–3 hívás | virág, avar, kavics, csont |
| Falak, padló | `create_building_kit` (`square_topdown`, `materials`, 10 gen) | 2 | a 2 tile magas falarc (Art Bible 7.6.5) innen jöhet |
| Belső terek, dungeon-modulok | `create_room` (20 gen, 7×6 cella × 32 px – pont a mi rácsunk), `style_room_id` | ~10 | a CONTENT szobakészlet-elve; a `get_room` ajtó-horgonyai és `walkable` téglalapjai a WD-nek |
| Propok | `create_object_pro_flash` 1 irány (5 gen ≤ 96 px, 6 gen ≤ 208 px) | ~40 + 6 épület | B+ méretek a kártyán; animált prop: `animate_object` (1–2 gen/irány) |

**Szobakészletek (CONTENT 8.2) az 5 régiós kiadásra:** erdő-falu (Mohaszél), kripta-katakomba, mező-város (Kalászföld, Mécsvár), part-kikötő
(Révpart, Zátonyvár), láp-cölöpfalu (Sóhajláp), vulkáni kohó (Hamuhegység), gombaváros-rom (a Mélység első rétege). A `create_room` és a
`create_building_kit` **csak a P2-próba után** kerül a gyártásba (egy kripta-modul: validátor, rács, illeszkedés a horgonyhoz).

### 4.3 A telegraph vizuális nyelve

A COMBAT E2 szabálya marad: **szín = veszély**, **forma = alak**. Az Erő egy második, alárendelt csatornán látszik, így a lore magyaráz,
de az olvasást sosem zavarja.

| Csatorna | Jelentés | Kódolás |
|---|---|---|
| Kitöltés színe | veszély | sárga = kitérhető · narancs = nagy sebzés · lila = CC · fehér körvonal = megszakítható · fehér zóna = biztonságos |
| Forma | alak | kör, kúp, vonal, roham-csík (a hitbox egy adatból) |
| Perem és textúra | Erő | **Láng:** cakkos, lobogó perem, felfelé szálló szikrák · **Fonat:** befelé növő fonalak, spórapöttyök · **Dér:** kristályos, szögletes perem, hatszögminta · **halandó:** sima, szaggatott perem |
| Idő | a windup hátralévő része | a kitöltés a peremtől befelé telik; az utolsó 0,15 s-ban villan |
| Színvak-tartalék | – | a narancs dupla peremet, a lila befelé mutató chevronokat kap |

Szabályok [J]: (1) a kitöltés **2×2-es dither** (bináris alfa, a talaj látszik), a perem tömör; (2) a telegraph-színek telített árnyalatai
**fenntartottak**: környezet, kozmetika és elit-aura nem használhatja őket (ITEMS G8); (3) a micélium mályvája tompa és sötét marad, hogy ne
keveredjen a CC-lilával; (4) a telegraphot a motor rajzolja (mint ma a `SlamTelegraph`), a sprite csak a windup-pózt adja.

### 4.4 Varázslat-effektek

| Effekt-típus | Eszköz | Miért |
|---|---|---|
| Irányított (lövedék, ív, sugár, kúp) | **saját determinisztikus generátor** (`build_effects.py` utódja): vektoros alak, 16 szögben pixelre raszterezve | a COMBAT 2.3 szerint nem forgatunk pixel artot; 16 szögnél a generátor pontos |
| Forgásfüggetlen (robbanás, aura, gyógyulás, státusz, időjárás) | **`vfx_workbench`** (előfizetőknek ingyenes), `--game-pack` export, majd G3 | gyors, gazdag, paletta utólag vetítve |
| Erőnkénti családok | kiegészítő paletták: `ext_fx_flame`, `ext_fx_rime`, a Fonathoz a meglévő `ext_mycelium` | az Erők vizuális jegyei (5.2) |

A Mélyülő 1–10 „sötét” fonatjegye („csak a lámpás fénykörében látsz”) fénymaszkot kér (LP). Normál-térképes 2D-fény
(`create_normal_map`, 0,1 gen) **nem induló cél**: a festett fény és a fénysprite-ok elég; később próba.

### 4.5 A semleges micélium vizuális iránya (WORLD_LORE 4.5)

| Állapot | Látvány |
|---|---|
| Nyugvó (erdő, lápi kert) | biolumineszcens zöld (`ext_mycelium`), krémfehér fonalak, lassú (2–3 s) lüktetés; a lápon virágszerű gombák |
| Felriasztott góc | sűrűbb fonalak, gyorsabb lüktetés, több spóra; **nem rothadó, nem véres**, nincs beteg lila-fekete |
| Megnyugodott (legyőzött góc után) | a gombák maradnak, a lüktetés lassul, a fény tompul: „elcsendesül”, nem „megtisztul” |
| Lények | fenségesek és idegenek; a Spóraanya maszkarca lehet szomorú |

Az M1-es sprite-ok ennek megfelelnek, változtatás nem kell.

## 5. Régiónkénti vizuális nyelv

### 5.1 A 7 régió színhangulata és kiegészítő palettái (D-016: ≤ 24 szín / paletta)

| Régió (fok.) | Színhangulat | Kiegészítő paletta [J] | Fény | Erő-jegy |
|---|---|---|---|---|
| Mohaszél (I) | meleg lámpássárga a hűvös zöld félhomályban | – (alap) + `ext_mycelium` | késő délután | küszöb: mindhárom, halkan |
| Kalászföld (I–II) | arany mezők, piros tetők, a mezőszélen szürke üszögfoltok | `ext_kalasz` (búzaarany, téglavörös, üszögszürke) | déli nap | Láng (Mécsvár, Nagy Láng) |
| Révpart (II) | kék-fehér, kötélzet, sós fa, világítótorony-fény | `ext_revpart` (tengerkék, habfehér, kátrány) | szeles, éles | halandó (tőr) |
| Sóhajláp (II–III) | olívazöld, ködszürke, lidérc-cián, termőfényű kertek | `ext_lap` (+ `ext_mycelium`) | párás, szórt | Fonat (élő határ) |
| Hamuhegység (III) | fekete bazalt, narancs izzás, hamueső | `ext_hamu` (salak, parázs, lávanarancs) | alulról izzó | Láng (szív) |
| Dérbérc (IV) | fehér, halványkék, ezüst; nagyon kevés szín | `ext_der` (jégkék, ezüst, hókék árnyék) | hideg, szórt | Dér (szív) |
| Elnyelt Mélység (V) | ősi kő, gombaerdő, emlékalakok halvány fénye | `ext_melyseg` (régi kő + mély zöld) | biolumineszcens | Fonat (szív) |

A kontrasztszabály (Art Bible 7.2) minden régióban érvényes: a talaj közép–sötét tartományban, a legvilágosabb színek a karaktereké, a
fényforrásoké és a telegraphoké.

### 5.2 Az Erők vizuális jegyei

| Erő | Szín | Forma | Mozgás | Hol jelenik meg |
|---|---|---|---|---|
| **Láng** | meleg arany → narancs, fehér mag | kerek lámpásformák, felfelé törő lángnyelv | lobogás, felszálló szikra | mécsesek, lámpásjel, tűz- és fényképességek |
| **Fonat** | biolumineszcens zöld, krémfehér | szerves ívek, hálók, pöttyök | lassú lüktetés, növekedés | micélium, fonatjel, természet-képességek |
| **Dér** | halványkék, ezüst, fehér | szögletes kristály, hatszög, rúna | mozdulatlanság, lassú csillanás | dérrúna, jégképességek, Dérbérc |
| **halandó** | acél, bőr, fa – izzás nélkül | vésett jel, egyenes vonal | csak a test mozdulata | fegyveres képességek, vésett jelek |

## 6. UI-stílus röviden (a T8 részletezi)

| Elem | Javaslat |
|---|---|
| Ablakok | sötét tintakék alap (`1c1826`/`2e2a3d`), bronz keret, lámpásarany kiemelés; 9-slice. `create_ui_asset` (10 gen ≤ 256×256, `palette` + `style_image_base64`), majd `update_ui_asset` 9-slice és `create_ui_states` (hover, pressed, disabled) |
| Ikonok | 16×16 (állapot, 8×8 a COMBAT szerint), 24×24 (hotbar, tárgy); a ritkaság a keret színe; képességikon az Erő színével. Tömeggyártás: `create_1_direction_object` több leírással egy hívásban [E] |
| Betűtípus | **A `create_font` nem elég**: az atlasza 80 ASCII-glifa, ékezet és szóköz nélkül (á, é, ő, ű hiányzik). Javaslat: OFL-licencű pixelfont Latin Extended-A lefedettséggel, vagy saját rajz; szöveg 640×360-on min. 7 px-es nagybetű, 11–12 px-es sormagasság (a kettős ékezetnek hely kell) [E: T8] |

## 7. Hang és zene

### 7.1 Zene

| Kategória | Darab (5 régiós kiadás) [J] | Megjegyzés |
|---|---|---|
| Főtéma + menü | 2 | a **„mécses-motívum”** vezérdallam, amely minden régiótémában visszatér |
| Régió: felfedezés | 6 (5 régió + Mélység) | a Dérbérc később; ott szándékosan kevés zene (WORLD_LORE 5.4) |
| Falu / város | 5 | Lámpásvölgy, Mécsvár, Révhaza, Fonókert, Üllőkő |
| Harc | 6 | **ugyanannak a dallamnak** harci változata (dinamikus váltás) |
| Dungeon + boss | 9 + 6 | a bossok közös boss-témát és 5 egyedi témát kapnak |
| Raid, világfőnök, esemény, ünnep | ~8 | |

**Dinamikus rétegek [J]:** a `create_music` nem ad sávokat (stemeket), ezért a felfedezés ↔ harc váltás **szinkron keresztáttűnés** két
azonos tempójú, azonos hosszú változat között (`restyle_song_id`: ugyanaz a dallam, más hangszerelés; `bpm` és `length_s` rögzítve).
Ütemhatáron vált, 1–2 s alatt. Valódi stemek csak ember zeneszerzőtől jönnek.

### 7.2 Hangeffektek

| Csoport | Tartalom | Megjegyzés |
|---|---|---|
| **Telegraph** (az olvashatóság része!) | veszélyosztályonként egy hang: sárga = rövid emelkedő pattanás, narancs = mély, duzzadó zúgás, lila = üveges csengés, megszakítható = tiszta harangütés; Erőnként finom színezés | a windup elején szól, ≤ 200 ms felfutással; térbeli (a forrás irányából); **egységes minden lénynél**; a QA a reakcióidős botteszthez is használja |
| Harc | suhintás fegyvercsaládonként, találat anyagonként (hús, gomba, kő, fém, jég), kitérés, képességek Erőnként | |
| UI | kattintás, ablak, hiba, zsákmány ritkaság szerint | rövid, halk, nem fárasztó |
| Környezet | biomonkénti ambient loop (10–30 s), lépések talajonként, mécseszúgás, micélium-suttogás lüktetésre | a lüktetés ritmusa a vizuális lüktetéssel egyezik |

### 7.3 Eszközök: minőség, licenc, költség

| | PixelLab (`create_music`, `create_sound_effect`) | Suno | ElevenLabs (SFX, Music) | Ember (zeneszerző, hangtervező) | Saját szintézis (Python) |
|---|---|---|---|---|---|
| Minőség | zene: 2 változat hívásonként, MP3 48 kHz; SFX: WAV 44,1 kHz | jó dalok, a játékzenei loopolás kézi munka | jó SFX, a zene újabb termék | a legjobb, stemekkel | egyszerű, de pontosan kontrollált (telegraph, UI) |
| Licenc | **ÁSZF (2026-11-30): a kimenet a felhasználóé, kereskedelmi célra is szabadon használható**; tilos vele más modellt tanítani; Open RAIL-M feltételek | emlékezetből: kereskedelmi jog csak fizetős csomaggal készült dalra; a lemezkiadókkal folyt perek és megállapodások miatt a feltételek változtak **[E – a sandboxból nem volt elérhető]** | emlékezetből: fizetős csomaggal kereskedelmi használat **[E – nem volt elérhető]** | szerződés szerint, tiszta szerzői jog | saját |
| Költség | zene 10 gen / 2 változat, loop +4 gen; SFX 1 gen ≤ 1,6 s (0,614 gen/s); **Tier 2-től** [E: az Artisan szintje] | havidíj | havidíj / kredit | piaci becslés ~150–600 € / perc kész zene [E] | 0 |
| Kockázat | a tisztán gépi kimenet szerzői jogi védelme bizonytalan (EU, magyar Szjt.: emberi alkotás kell) → mások is felhasználhatják | mint balra, plusz jogviták | mint balra | ár, határidő | korlátozott hangkép |

### 7.4 Javaslat

1. **Főtéma, mécses-motívum, 5–6 régiótéma: ember zeneszerző** (a játék „hangja” legyen védhető és egyedi). A PixelLab-zene ehhez prototípus és referencia.
2. **Tömeg-SFX, ambient, mellékzenék: PixelLab** (ha az Artisan Tier 2 [E]), különben ElevenLabs; minden hang egységes hangerő-normalizáláson megy át (QA-szabály javaslat: −16 LUFS zene, csúcs ≤ −1 dBTP).
3. **Telegraph- és UI-hangok: saját, determinisztikus szintézis** (`tools/audio/` [J], ugyanaz az elv, mint a pixel artnál), ember hangolja.
   Ez a harci olvashatóság része, ezért nem bízzuk véletlenre.
4. A hangfeladat gazdája később egy hangtervező (szabadúszó) vagy az AD; az M3-ig helykitöltő hangok elegendők.

## 8. Gyártási költségbecslés (5 régiós kiadás, CONTENT 8.2 és 9. pont 8. kérdés)

### 8.1 Feltevések

- Terjedelem: Mohaszél, Kalászföld, Révpart, Sóhajláp, Hamuhegység + a Mélység első rétege; 9 dungeon; 1 raid (A Szürke Fonat Gócja); 5 világfőnök.
- Iterációs szorzó: alap-test ×3, öltözet ×1,3, lény ×2, környezet ×2, hang ×3 (a próba pontosítja). Tartalék: +15%.
- Kézi idő: alap-test 6 perc/kocka, öltözet és köpeny 1,5 perc/kocka (automata javítás után), lény 2 perc/kocka, sprite 3 perc/db.

### 8.2 A játékos-vizuál (paper doll) – a CD kérésére részletesen

Képlet: **lap = (testalkat) × (animált réteg-darab)**; **egy lap = 16 animáció × 77 kocka / irány × egyedi irányok**
(8 iránynál 385 kocka, ~340 gen); horgonyos sprite: 3 póz × 8 irány; fegyver: 16 szög.

| Változat | Animált lapok | Gen | Artisan-hónap | Kézi ellenőrzés |
|---|---|---|---|---|
| Naiv szorzat: 5 kultúra × 2 testalkat × 112 darab mind animált réteg, 8 irány | 1 120 | ~380 000 | ~76 | kivitelezhetetlen |
| A: teljes paper doll (kultúra = fej/haj/ruha, nem külön test), 2 testalkat, 8 irány | 224 | ~76 000 | ~15 | ~86 000 kocka, ~2 200 óra |
| A, 4 irány | 224 | ~47 000 | ~9,4 | ~52 000 kocka |
| **B: horgonyos hibrid, 2 testalkat, 8 irány** (javasolt) | 2 test + 36 öltözet + 8 köpeny | **~17 400** | **~3,5** | ~17 700 kocka + 1 600 sprite, **~580 óra** |
| B, 2 testalkat, 4 irány (M3-átmenet, ha végleges lenne) | 46 | ~11 000 | ~2,2 | ~360 óra |
| B, 1 testalkat, 8 irány | 1 + 18 + 4 | ~9 700 | ~1,9 | ~320 óra |
| C: sült (5 kultúra × 2 test × 3 súly) | 30 | ~10 200 | ~2 | ~300 óra – de nincs transzmog |

A B bontása (2 testalkat, 8 irány): alap-test 2 × 250 = 500 · öltözet 36 × 340 = 12 240 · köpeny 8 × 340 = 2 720 ·
fej/haj/sisak 32 darab × 30 = 960 · fegyver és kiegészítő 45 × 20 + íj-állapotok ≈ 1 000 → **≈ 17 400 gen**. A második testalkat
≈ 7 700 gen-be és ≈ 260 óra kézi munkába kerül.

### 8.3 A teljes kiadás (B, 8 irány, 2 testalkat)

| Terület | Gen | Kézi óra |
|---|---|---|
| Játékos-vizuál (8.2) | 17 400 | 580 |
| Lények: 22 alaplény (~54 gen), 36 változat (22 palettacsere, 14 állapot ~47 gen), 27 boss (~100 gen), 20 egyedi NPC, 30 portré | 5 400 | 280 |
| Környezet: 7 biomkészlet (~1 170 gen: tileset 180, díszítő 60, építőkészlet 40, szoba 300, prop 440, épület 110, animált prop 40) + 2 város (~500) | 9 200 | 355 |
| UI és ikonok (25 panel, ~600 ikon) | 1 400 | 100 |
| Effektek (`vfx_workbench` ingyenes + saját generátor) | 0 | 120 |
| Stílushorgony, P1/P2-próbák | 1 500 | 60 |
| **Részösszeg (hang nélkül)** | **34 900** | **≈ 1 500** |
| + 15% tartalék | **≈ 40 100 → ≈ 8 hónap Artisan** | |
| Hang PixelLabbal (45 zene × 34 gen, 15 harci változat, ~300 SFX, 20 ambient) | +3 500 | +80 (válogatás) |
| **Összesen hanggal, tartalékkal** | **≈ 44 100 → ≈ 8,8 hónap** | |

Összevetés: ugyanez 4 iránnyal ≈ 32 800 gen (≈ 6,6 hónap); az A paper doll-lal ≈ 107 000 gen (≈ 21 hónap).

### 8.4 Belefér-e az Artisan 5000/hó keretbe?

- **Generálásban igen:** ≈ 8–9 hónapnyi teljes keret, ami egy 18–24 hónapos fejlesztésben elosztva havi ~2 000–2 500 gen (a többi
  iterációra és évadtartalomra marad). A sorrend [J]: 1. hónap horgony + P1/P2 (≤ 1 500), 2–4. Mohaszél újragyártása (alfa), utána régiónként ~1,5 hónap.
- **A szűk keresztmetszet a kézi munka: ≈ 1 500 óra** (≈ 9 emberhónap). Heti 10 óra CD-idővel ez ~3 év, ezért kell vagy egy részidős
  szabadúszó takarító-pixelartist (a béta előtt), vagy kisebb terjedelem (1 testalkat, 12 öltözet: −~350 óra). A P1-próba perc/kocka
  mérése után a becslést újraszámolom.
- **Nyitott pontok [E]:** az Artisan tierje (Tier 2 kell a hanghoz), a ki nem használt generálások átvihetők-e, és a havidíj.

## 9. Döntésre vár (CD)

| # | Kérdés | Lehetőségek | Javaslat |
|---|---|---|---|
| 1 | Stílushorgony | H-1 ember / H-2 csak PixelLab / **H-3 hibrid** | **H-3:** 3 irány PixelLabbal (~600 gen), a CD választ, utána emberi polírozás (CD vagy szabadúszó) |
| 2 | Paper-doll architektúra | A teljes / **B horgonyos hibrid** / C sült | **B**, a P1-próba (400–600 gen, 2 hét) sikere után véglegesítve |
| 3 | Testalkatok száma | 1 / **2** | **2**, ha a P1 ≤ 1,5 perc/kocka; különben 1 az alfára (−7 700 gen, −260 óra) |
| 4 | Felső test és láb szétválasztása (a mozgásteszt függvénye) | **F-0 nincs** / F-1 oldalazó járás / F-2 külön lapok | **F-0**; ha a 8 irányú mozgás- és célzásteszt zavaró csúszást mutat, F-1 (+~12%); F-2 csak igazolt igény esetén (+45–60%) |
| 5 | Prototípus-art | azonnali csere / **helykitöltő régiónkénti cserével** | **helykitöltő**, a generátorok megmaradnak (effekt, telegraph) |
| 6 | Telegraph-nyelv | szín = Erő / **szín = veszély, perem = Erő** | **szín = veszély** (COMBAT E2), az Erő a peremen és a textúrán; ditheres kitöltés |
| 7 | Hang és zene | csak AI / **hibrid** / csak ember | **hibrid:** ember a főtémára és a régiótémákra, PixelLab/AI a tömeg-SFX-re, saját szintézis a telegraph- és UI-hangokra |
| 8 | Előfizetés és kézi kapacitás | Artisan most / Artisan a T-dokumentumok után + szabadúszó | **Artisan a tervezés lezárása után**, 8–9 hónapnyi kerettel számolva; a béta előtt részidős takarító-pixelartist |

## 10. Képességrendszer 2.0: fegyverek, kiegészítők, elemek

> **Állapot:** tervezési javaslat (2026-11-30) a CD kérésére (8 elem × 8 fegyver × 8 kiegészítő). **Semmit nem rögzít, assetet nem
> gyárt.** A tartalmi terv a World Designeré (`docs/design/ABILITIES.md`, még nem volt elérhető), a technikai terv a Lead Programmeré
> (`docs/design/ABILITIES_TECH.md`, `d29e84d`, a továbbiakban: TECH). A TECH grafikát érintő pontjait átvettem: a telegraph kitöltése
> mindig a veszélyt jelzi, az elemet a VFX és egy 8×8-as glifa mutatja (3.4); célpontonként legfeljebb 1 elemjel van (2.1); a felépítés
> alap-VFX + elemátfedés (1.3–1.4); a Csáklya viselt kiegészítő; az Árnylépés és az Ezer árny dash, legfeljebb 0,5 s sebezhetetlenséggel
> (3.2); az M3-szelet Kard, Íj, Pajzs, Talizmán, illetve Tűz, Jég, Villám (8.1). A többi szám a CD vázlatából jön (fegyverenként 5–6,
> kiegészítőnként ~5 képesség, ~110 alapképesség, elemenként 2–3 végső, 10–12 reakció). A korábbi 10. szakasz száma 11-re változott.

### 10.0 Röviden

| Téma | Javaslat |
|---|---|
| Alapelv | **Az art-költség összeadódik, nem szorzódik:** 8 + 8 + 8 egység, nem 8 × 8 × 8. Három szabály kell hozzá: (1) a fegyverek közös **mozdulatcsaládokat** használnak; (2) az elem **csak bőr** (paletta, élforma, részecske); (3) az egyedi VFX-ek száma korlátos. Ha bármelyik kiesik, a költség a többszörösére nő (10.6). |
| Testanimáció | 25 animáció, **105 kocka irányonként** (8.2: 16 animáció, 77 kocka): 7 általános és 18 harci mozdulat, ezeken mind a 16 fegyver és kiegészítő osztozik. Fegyverenként 0–2 saját mozdulat. |
| Effektek | **12 alapforma × 8 elembőr** (a TECH szavával: alap-VFX + elemátfedés), szkriptből és `vfx_workbench`-ből, 0 gen. Elemenként 5 kis kézi elem. |
| Telegraph | **A kitöltés a veszély**, a perem az Erőé (4.3), az elemet a középső 8×8-as glifa mutatja. A Fény, a Villám és az Árnyék színe eltolódik (10.3). |
| Költség | 8+8: **≈ 45 600 gen (≈ 9,1 Artisan-hónap) hang nélkül, ≈ 1 850 kézi óra** (8.3: 40 100 gen, 1 500 óra). A 6+6 (≈ 45 000 gen, 1 815 óra) **csak 1–2%-kal olcsóbb**. |
| Javaslat | A 8+8 maradhat; szűkíteni testalkatból vagy öltözetből érdemes, nem fegyverből. Induláskor elemenként 1 végső képesség. A P1-próba az M3-szeletre épülő képesség-szelettel bővül (P1-E, +~200 gen). |

### 10.1 Karakteranimációk: mozdulatcsaládok 8 irányban

**A probléma:** ha minden fegyver minden képessége saját mozdulatot kapna, irányonként ~335 kocka kellene. Minden animált réteg (alap-test,
36 öltözet, 8 köpeny) minden kockát megkap, így ez csak az öltözeteken ≈ 52 000 gen lenne. **A megoldás:** a test csak a *mozdulatot*
hordozza, a fegyver külön sprite a kéz-horgonyon (B, 3.4). A fegyvereket a sprite, a szögsáv, a suhintás-ív, az időzítés és a hang különbözteti meg.

**Mozdulatkönyvtár** (testréteg; 5 egyedi + 3 tükrözött irány; M3-ban csak `down, right, up`, a költség 60%-a):

| Család | Animációk (kocka) | Ki használja |
|---|---|---|
| Egykezes közelharc | `swing_1h` (5), `chop_1h` (5), `thrust_1h` (4) | kard, buzogány, tőr |
| Kétkezes közelharc | `swing_2h` (6), `chop_2h` (6), `thrust_2h` (5) | nagykard, lándzsa, bot |
| Íj | `bow_draw` (4, az utolsó kocka tartható), `bow_release` (2) | íj; a tegezből a nyílvétel ennek része |
| Varázslás | `cast_forward` (4), `cast_overhead` (5), `channel` (4, loop) | pálca, bot, könyv; talizmán és totem kétkezes fegyverrel; kard (elemhullám); végső képesség |
| Mozgás és dobás | `lunge` (4), `throw` (4), `pull` (3) | minden közelharci fegyver; dobótőrök, lándzsa (gerely), csáklya (kétkezes fegyver mellett is) |
| Kiegészítő | `block` (3), `raise_offhand` (4), `place` (4) | pajzs, kard (hárítás); lámpás, talizmán, könyv, totem; totem, íj (csapda) |
| Állapot | `stunned` (2, loop) | kábítás (COMBAT 4.1) |
| **Összesen** | **18 harci animáció, 74 kocka** + általános: `idle` 4, `walk` 6, `dodge` 4, `hurt` 2, `death` 5, `gather` 6, `interact` 4 = 31 | **105 kocka, 25 animáció.** Opcionális `ult_invoke` (+6 kocka, ~+5% öltözet-költség); induláskor a `cast_overhead` tartott kockája elég |

**Új kocka nélküli megoldások [J]:** *pörgés* = a `swing` utolsó kockája végigléptetve a 8 irányon; *ugrócsapás* = `lunge` + `chop_2h`, az ívet a
motor y-eltolása adja, az árnyék a talajon marad; *a kombó 2. ütése* = tükrözött szögsáv és ív; *nehéz változat* = 0,8×-os fps, nagyobb ív;
**D-038 (≥ 0,45 s PvP-windup)** = a felkészülő kocka tartva, fegyver-perem (10.2) és 1 px-es motoros remegés; **Árnylépés, Ezer árny**
(dash, TECH 3.2) = `lunge`/`dodge` + F2 dash-csík Árnyék-bőrrel, eltűnő-felbukkanó effekt nélkül; a ≤ 0,5 s-os sebezhetetlenséget a COMBAT
4.2 fehér körvonala jelzi (ugyanaz, mint az immunitásé), így PvP-ben is látszik.

| Fegyver | Fogás | Alaptámadás | A képességek mozdulatai | Csak ez használja |
|---|---|---|---|---|
| Kard | 1K | `swing_1h` → `chop_1h` | `thrust_1h`, `lunge`, `block`, `cast_forward`, pörgés | – |
| Buzogány | 1K | `chop_1h` → `swing_1h`, 0,8× fps | `chop_1h` (rengés), `lunge`, pörgés, `block` (pajzzsal) | – |
| Tőr | 1K | `thrust_1h` ×2, 1,3× fps | `swing_1h`, `lunge` (árnylépés), `throw` | – |
| Nagykard | 2K | `swing_2h` → `chop_2h` | `thrust_2h`, `lunge`, pörgés, ugrócsapás | – |
| Lándzsa | 2K | `thrust_2h` ×2 | `swing_2h`, `lunge` (roham), `throw` (gerely), ugrócsapás | – |
| Íj | íj | `bow_draw` → `bow_release` | tartott lövés, legyező és nyílzápor (csak effekt), `place` (csapda), hátraugrás (`dodge`) | `bow_draw`, `bow_release` |
| Bot | 2K | `swing_2h` vagy `cast_forward` | `cast_overhead`, `channel`, `chop_2h` (földcsapás), `place` | – |
| Pálca | 1K | `cast_forward`, 1,3× fps | `cast_overhead`, `channel`, `raise_offhand` | – |

| Kiegészítő | Hely (horgony) | Mozdulat | Sprite / modell | Megjegyzés |
|---|---|---|---|---|
| Pajzs | `hand_off` | `block`; pajzsütés = `lunge` | 5 irány × 3 póz = 15 | **irány-sprite**, nem 16 szögű; a címer tükrözésbiztos |
| Dobótőrök | öv (`hip_off`) + lövedék | `throw` | övtartó 5 + forgó tőr 4 kocka | a pörgő lövedék forgásfüggetlen, nem kell 16 szög |
| Tegez (íj) | `back` | a `bow_draw` része | 5 | nincs új mozdulat |
| Varázskönyv | nyitva **a `hand_off` fölött lebeg**, zárva az övön | `raise_offhand`, `cast_forward`, `channel` | 5 × 2 + 3 lapozó kocka | a lebegés olcsóbb, mint egy könyvtartó kézpóz [J] |
| Csáklya (viselt) | `hip_off` + kampó + kötél | `throw`, `pull` | övtartó 5 + kampó 16 szög + kötél (F11) | **a legdrágább kiegészítő**, de a kétkezes fegyverek egyetlen harci kiegészítője (TECH 5/2.). Kétkezes fegyvernél a dobás alatt a fegyver a `hand_off`-ra kerül, nyugvó szögben (0 új kocka [E: P1-E]). PvP-ben csak önmagát húzza (R5) |
| Talizmán | `chest` | 1K: `raise_offhand`, 2K: `cast_overhead` | 5 (6–8 px) | a hatást az effekt mutatja; `up` irányban nem látszik |
| Lámpás (1K) | `hand_off`, mindig függőleges | `raise_offhand` | 2 + 4 kockás láng | **a legolcsóbb és legjobban olvasható elemjel:** a láng az elem színében ég |
| Totem | `back`; lerakva prop | `place` | viselve 5 + lerakva 4 kockás loop | a lerakott totem a talajzóna (F7) közepe |

**Illeszkedés a B-be [J]:** új, kockánkénti horgonyok: `hand_main` és `hand_off` (szögindexszel), `back`, `chest`, `hip_main`, `hip_off`; az
alap-testen mérjük, az öltözetek öröklik, a szögsávok adatok. **Az egykezes mozdulatokban a másik kar „őrállásban” marad**, így a pajzs, a
lámpás és a könyv minden egykezes mozdulathoz illeszkedik. **A kétkezes fegyver** járás és `idle` közben egy kézben, nyugvó szögben van, a
`throw`/`pull` alatt a másik kézben, a `place` alatt a háton (kockánkénti jelző); fogásonkénti járásanimáció nem kell. A `back` tárgyak
`down` irányban a test mögött, `up` irányban előtte; a `hand_off` tárgy a tükrözött irányokban kezet cserél. A hosszú fegyverek (lándzsa
~30 px) 64×64-es szögvásznat kapnak, a test vászna nem nő (Art Bible 6.3 (b)). **Darabszám [feltevés]:** 40 fegyvermodell (8 × 5) 16
szögben + 5 íj × 2 feszítési állapot, 24 kiegészítő-modell; mindegyiken **elemkő-foglalat** (10.2).

### 10.2 Elem-effektek

**12 alapforma** (a „bőr” alatti, elemfüggetlen alak). **16 szögben, saját generátorral** (a `build_effects.py` utódja): F1 suhintás-ív
(4 altípus), F2 döfés- és dash-csík, F3 lövedék (16 szögű farok, forgásfüggetlen mag), F4 sugár (eleje, ismételhető közép, vége), F5 kúp és
hullám, F11 lánc és kötél (szegmensekből). **Forgásfüggetlenül, `vfx_workbench`-ből:** F6 becsapódás (S 32, M 64, L 128), F8 test-aura (elülső
és hátsó réteg), F9 gyógyítás és burok, F12 égi csapás. **Generátorral:** F7 talajzóna (sugárparaméteres loop), F10 idézett akadály (fal 4 irányban).

**Az elembőr** elemenként egyszer készül, minden formára ráhúzható: (1) **6 színű rámpa** a formák index-csatornáira (palettacsere, 0 gen);
(2) **élmódosító** a generátorban (Tűz: felfelé tolt zaj, Víz: lekerekítés, Föld: négyzetes kvantálás, Levegő: vonalakra bontás, Villám:
cikcakk, Jég: hatszög, Fény: sugárcsíkok, Árnyék: füstszerű foszlás); (3) 4 részecske (2–8 px); (4) 1 becsapódás-nyom (talajmatrica);
(5) **1 elemglifa** 8×8-ban és 5×5-ben. Így 96 lap készül generálva, **kézzel elemenként 5, összesen 40 kis elem.**

**Kulcsképesség-felülírások** (TECH 1.3: induláskor ~64, fegyverenként 1 × 8 elem): a VFX **elemmodulokból** áll össze (elemenként *nyom*,
pl. `fire_trail`; *ív/lánc*, pl. `chain_arc`; *folt*, F7), ~0,5 kézi óra darabonként. **Valóban egyedi VFX** (pl. `shadow_rush`) induláskor
legfeljebb **16** lehet; minden további ~3 óra, és megtöri az összeadódó költséget.

**A fegyver elem-izzása [J]: palettacsatorna és állapotfüggő perem, nem állandó overlay.**

| Állapot | Mit látni | Technika, költség |
|---|---|---|
| nyugalmi, harci | az elemkő (2–4 px) és a vésett rúna 1 px-es vonala elemszínű; harcban 2 kockás lüktetés | 3 fenntartott index, index-paletta shader (3.4); 0 gen, 0 új sprite |
| windup, aktív | + **1 px-es külső perem** (a sziluett kiterjesztése, 2×2 dither, 2 kockás villódzás) + legfeljebb 4 részecske/s | szkript a 16 szögből; 0 gen, ~4 óra |
| suhintás | az ív (F1) az elem rámpájával | palettacsere, 0 |

Az állandó perem 64×64-en megduplázná egy 1–2 px-es penge vastagságát (rossz fegyvertípus-olvasás, ITEMS G8), zajos, és összemosódik a
ritkasággal. Így a perem **akkor látszik, amikor számít:** az ellenfél windupja alatt. A ritkaság az anyag és a díszítés, sosem az izzás.

**Állapotjelzések** (lényen és játékoson ugyanaz; M ≤ 64 px, L = 128 px-es boss). A TECH 2.1 szerint két réteg van: **elemjel**
(célpontonként legfeljebb 1, mindig puha) és **hatás** (COMBAT 4.1). A vázlat „fagyott” állapota hatás (Víz + Jég reakció), nem a Jég jele.

| Elemjel | A testen (4 kockás loop) | Körvonal (shader) | Glifa 8×8 |
|---|---|---|---|
| Tűzjel (égő) | 2–3 lángnyelv a vállon és a lábnál, parázs | tickenként vörös villanás | láng |
| Vízjel (nedves) | 2–3 csepp, a rámpa 1 fokkal sötétebb | – | csepp |
| Jégjel (hűtött) | dérpöttyök a vállon, felszálló pára | jégkék | hatszög |
| Villámjel (töltött) | 2 kis szikraív körbe | 0,5 s-onként kékesfehér villanás | villám |
| Földjel (megingott) | porpamacs és kőszilánkok a lábnál, 1 px-es motoros billegés | – | repedt kő |
| Árnyékjel (átkozott) | tintakék rúna a fej fölött, füst a lábnál | 1 fokkal sötétebb | félhold-szem |
| Levegő-, Fényjel (TECH-javaslat: „sodort”, „megvilágított”) | szélkör a lábnál · hajnalfény-pöttyök | – | spirál · csillag |

Hatás-overlayt csak az erős hatások kapnak: fagyasztás (jégtömb a test előtt, ditherrel; bossnál nincs), kábítás (`stunned` + 3 **ezüst**
csillag, mert az arany a telegraph sárgája), gyökerezés, vakítás, méreg; a lassítás és a sebezhetőség csak ikon. **Szabály:** egyszerre
legfeljebb **1 elemjel- és 1 hatás-overlay**, a többi ikon a HP-sáv fölött (TECH 2.2 prioritás). Az „1 jel/célpont” szabály grafikailag
is nagy könnyítés: 8 + 5 = 13 overlay, két méretben, szkriptből és `vfx_workbench`-ből.

**Reakciók (10–12)** – egy pillanat, nem új effektcsalád: a célpont körvonala 2 kockára kifehéredik (shader); **reakció-kitörés** az F6-ból
**két bőrrel** (belül az egyik, kívül a másik elem); 1 saját részecske; **8×8-as reakció-glifa** 0,6 s-ig a célpont fölött (szöveg nélkül,
színvak módban is olvasható); tartós reakciónál F7 kettős bőrrel. ~12 kitörés + ~5 zóna, ~28 óra. **A gőz- és füstfelhő a telegraph-réteg
alatt** rajzolódik (UI 2.7), legfeljebb 50%-os ditherrel; ez az M3 gőz-reakciójánál (vakító felhő, TECH 8.1) már számít.

**Végső képességek** – 4 archetípus, elemenként saját nagy sprite-tal: **U1 égi csapás** (Meteor, Villámvihar, Fényoszlop: F12 + L-es
becsapódás + talajnyom); **U2 mezőátalakítás** (Jégkorszak, Földrengés, Árhullám: terjedő F7 + L-es talajmatrica + 1–2 px-es képrázás);
**U3 hangulatváltás** (Napfogyatkozás, Árnyékfátyol: **paletta-LUT a képre**, legfeljebb 1 rámpafok sötétítés, ≤ 1,5 s); **U4 idézett
örvény** (Tornádó, Tűzmadár, Vízörvény: 96–128 px-es mozgó loop-sprite).

**Olvashatóság [J]:** a telegraph-réteg, a karakterek körvonala és a HUD kimarad a képhatásból; a teljes képernyős csúcs ≤ 0,5 s; arénában
az U3 csak a hatósugáron belül hat; „mások effektjei csökkentve” (UI 2.8) mellett csak a talajnyom és a becsapódás látszik; PvP-ben a végső
is ≥ 0,45 s-os telegraphot kap (D-038). **Költség:** darabonként ~8 óra és ~40 gen; **8 végső ≈ 64 óra, 24 ≈ 190 óra.**

### 10.3 Telegraph és 8 elemszín: az ütközés és a megoldás

**Az ütközés:** a telegraph színe a veszély (4.3: sárga, narancs, lila, fehér). A kézenfekvő elemszínek közül a **Tűz narancs, a Fény sárga
és fehér, a Villám sárga vagy lila, az Árnyék lila**, a Levegő fehér. Ha az elem a telegraph színét kapná, egy lassító tűz-telegraph is „nagy
sebzést” jelezne, és megtörne a harc olvashatósága (COMBAT E2). **Megoldás: három réteg, egy-egy szabállyal [J]** (egyezik a TECH 3.4-gyel):

| Réteg | Feladat | Szabály |
|---|---|---|
| **Telegraph** (csak arra, ami *téged* fenyeget) | veszély | kitöltés = veszélyszín (2×2 dither); a perem formája az **Erőé** (4.3), a színe a veszélyszín sötét árnyalata; középen **8×8-as elemglifa** (elemszínű, 1 px sötét körvonal, telegraph-szín nélkül) és legfeljebb 6 részecske |
| **Effekt** (a varázslat maga) | elem | elemrámpa a levegőben és a testeken; **soha nem** zárt gyűrű és nem ditheres talajkitöltés |
| **Tartós talajfolt** | terep | az elem textúrája közép–sötét értékekben (Art Bible 7.2); ha téged sebez, vékony, szaggatott veszélyperemet kap, különben semmilyet |

A játékos szabálya: **„Ami kitöltött és meleg színű vagy lila, az téged talál el. Minden más csak látvány.”** A saját előnézet cián, pontozott
körvonal marad (UI 2.4). **Színeltolások:** Fény = „hajnalfény” (barack, krém, rózsaarany; fehér csak 1 px-es csillanás, így a gyógyító kör nem
téveszthető össze a sárga fallal vagy a fehér biztonságos zónával); Villám = kékesfehér mag, indigó, rózsaszín szikra, közepes lila nélkül;
Árnyék = tintakék és pala, holdezüst peremmel, nem lila-fekete (CC-lila, WORLD_LORE 4.5); Tűz = a vörös felé tolva, lapos narancs nélkül;
a Jég nem használja a `3fd1c4` ciánt (saját előnézet).

**Miért nem 8 elemperem:** első vázlatomban a perem formája mutatta volna az elemet. A TECH 3.4-nek igaza van: 8 változat egy 2 px-es peremen
640×360-on nem különböztethető meg biztosan. A perem 3 Erő + halandó marad (a WD elem–Erő táblája szerint), az elem formanyelve az effektek
élmódosítójába kerül, a telegraphon a glifa viszi.

**Színvak mód [J]:** a veszély színtől függetlenül is olvasható (sárga = egyszeres tömör perem, narancs = dupla perem, lila = befelé mutató
chevronok, fehér = pontozott perem; a 4.3 kiegészítése); az elem az élmódosítóból és a glifából olvasható (8×8 a telegraphon és a jelikonon,
5×5 a képességikon sarkában, a tooltipben és opcionálisan az ellenfél cast-sávján). 3 előbeállítás (deuter/protan, tritan, nagy kontraszt)
a shader palettacseréjével, új sprite nélkül. Ellenőrzés: `tools/art/cvd_check.py` [J] 3 CVD-szimulációval (Machado 2009) ΔE-küszöböt mér
a telegraph-osztályok és az elemrámpák között a review-lapokon.

### 10.4 Elempaletták (D-016)

Egy közös kiegészítő paletta: **`ext_fx_elements.hex` (≤ 24 szín)** a `game/assets/effects/**`, az ikonok és a fegyver-izzás csatornája
számára. A rámpák zöme az alappalettából jön, új szín ≈ 12 [J].

| Elem | Rámpa (sötét → mag) | Új szín [J] | Forma, mozgás | Ütközés → megoldás |
|---|---|---|---|---|
| Tűz | `3a0f1d` `70182b` `b0283a` `e0513e` · `fff0a8` | `f0662a`, `ffb04a` (csak a mag körül) | cakkos nyelv, parázs; 8–10 fps | telegraph-narancs → vörösebb · Hamuhegység: a láva csak közép–sötét izzás |
| Víz | `0c1c3a` `14386b` `1f61a3` `3a93d1` `78c6ee` · `c4ecfa` | – | csepp, hullámív, buborék | Révpart tengerén habfehér perem |
| Föld | `2b1d17` `4d3324` `75523a` `a07a55` `c9a77c` + `848d93` | okker `d8b45e` | tömb, repedés, porfelhő | **földúton és Kalászföldön alig látszik** → világos okkerperem és porfelhő kötelező |
| Levegő | `6e6a85` `9d99b0` `cfcbdc` · `f4f1f8` | `cfeee0`, `9fd6c4` | ív, spirál, levél; 12–16 fps | **vizuálisan a leggyengébb** → csak vonalrajz, sosem kitöltés |
| Villám | `1f1d45` `35408a` `4f74c4` `b9dcf7` · `ffffff` + `ff9ec7` | `a6b8ff` | cikcakk, elágazás; 1–2 kockás villanás | kékesfehér (a TECH „ciánfehér” helyett, mert a `3fd1c4` a saját előnézeté); a Jégtől a kontraszt és a villódzás választja el |
| Jég | `3e4458` `66708a` `9aa6bd` `d3dbe8` `c4ecfa` · `ffffff` | `e6f6ff` | hatszög, szilánk; mozdulatlan csillanás | a Víznél világosabb és szögletes; Dérbérc havában (nem induló régió) sötét acélperem |
| Fény | `d68f72` `f0b896` `fde0c8` + `ff9ec7` · `ffffff` | `ffd9b8`, `e8a0a0` | sugár, glóriaív, lebegő pöttyök | hajnalfény |
| Árnyék | `0d0b14` `1c1826` `2e2a3d` + `cfcbdc` | `1a2a3a`, `2f4a5c`, `8fb3c8` | füstinda, félhold; gomolygás | tintakék; a kripta sötétjében kötelező 1 px-es holdezüst perem |

**Régiók (5.1):** a régiópaletták nem használhatják az elemrámpák mag- és akcentus-fokait (a 7.2 kontrasztszabály kiterjesztése). A 4.3 nem
adott hexet a telegraph-színeknek: javaslat a fenntartott `ext_telegraph.hex`, amelyet a validátor máshol tilt (AD saját eszköze).

### 10.5 Ikonok (a UI_UX 7.2 frissítése)

**Változatok:** I-1 egyedi ikon minden képesség × elem párra (≈ 880 db, ~2 640 gen; 24×24-en nem 8 rajz lesz, csak drága átszínezés) ·
**I-2 hibrid, javasolt** (≈ 125 motívum, ~375 gen + 30 tárgyikon; a motívum a képességet, a szín és a glifa az elemet mutatja) · I-3 csak
keret és elemszín (≈ 60 db, ~180 gen; a képességek összemosódnak).

**I-2:** semleges anyagú motívum (acél, tinta, pergamen) + **elemcsatorna** (3 index, mint a fegyveren) + 5×5-ös glifa a sarokban. Egyedi
ikont kap a végső képesség (8), az egyedi VFX (≤ 16) és az elemkő (8). Induláskor (8+8): 44 fegyver- + 40 kiegészítő-képesség + 8
alaptámadás + 8 végső + 16 egyedi + 8 elemkő ≈ **125** (a UI 7.2-ben 60): +~200 gen, +~12 óra; a tárgyikonok +19-cel nőnek (64 modell a 45 helyett).
8×8-as glifák (8 elem, 8 jel, ~12 reakció): szkript + kézi munka. **A UI_UX 2.3 elavul:** a sáv 2 fegyver + 2 kiegészítő + 1 végső +
alaptámadás + kitérés (± stílus); a következő UI_UX-frissítés igazítja (AD). A végső képesség töltöttsége csak a HUD-on látszik.

### 10.6 A költség újraszámolása (a 8.2 B változatára építve)

**Képlet:** egy animált lap 105 kocka × 5 irány = **525 kocka** (8.2: 385). Öltözet-lap `transfer_outfit`-tal (10 gen / 15 kocka, +30%)
≈ **460 gen** (8.2: 340). Alap-test 25 × 5 × ~1 gen × 3 iteráció ≈ 385 gen. **Köpeny K-2 [J]:** az általános animációk + 6 köpenypóz
(előre-, hátradőlés, karemelés, guggolás, csavarás két irányba), a harci kockák ezekre képeződnek le: 185 kocka, ≈ 170 gen (teljes lap: 460) [E].

| Játékos-vizuál (B, 2 testalkat, 8 irány) | 8.2 | **8+8** | 6+6 |
|---|---|---|---|
| Alap-test (2) · öltözet (36) · köpeny (8) | 500 · 12 240 · 2 720 | 770 · 16 560 · 1 360 | 770 · 16 560 · 1 360 |
| Fej, haj, sisak | 960 | 960 | 960 |
| Fegyver (16 szög) + íj-állapotok · kiegészítő | ~1 000 együtt | 1 080 (40) · 530 (24) | 860 (30) · 410 (18) |
| **Összesen (gen)** | **17 400** | **21 260** | **20 920** |
| Kézi ellenőrzés | 17 700 kocka + 1 600 sprite, ~580 óra | 21 400 + 1 800, **~715 óra** | 21 400 + 1 600, ~705 óra |

**A 6+6 feltevése:** buzogány, pálca, dobótőrök és varázskönyv nélkül; a Csáklya marad (a kétkezes fegyverek egyetlen harci kiegészítője).
**A mozdulatkönyvtárból így semmi nem esik ki**, a 6+6 csak modelleken, ikonokon és felülírásokon spórol.

| Teljes kiadás (8.3 frissítése) | 8.3: gen / óra | **8+8: gen / óra** | 6+6: gen / óra |
|---|---|---|---|
| Játékos-vizuál | 17 400 / 580 | 21 260 / 715 | 20 920 / 705 |
| Lények · környezet (változatlan) | 14 600 / 635 | 14 600 / 635 | 14 600 / 635 |
| UI és ikonok | 1 400 / 100 | 1 650 / 112 | 1 520 / 108 |
| Effektek (formák, bőrök, 13 overlay, reakciók, 64 (48) felülírás, ≤ 16 egyedi, 8 végső) | 0 / 120 | 400 / 310 | 380 / 295 |
| Stílushorgony, próbák (+ P1-E) | 1 500 / 60 | 1 700 / 75 | 1 700 / 75 |
| **Részösszeg** | 34 900 / ~1 500 | **39 610 / ~1 850** | **39 120 / ~1 815** |
| **+15% → Artisan-hónap** | 40 100 → 8,0 | **45 550 → 9,1** | **44 990 → 9,0** |
| Hanggal (+500 gen elemrétegekre: 8 × 6 SFX, 12 reakció, 16 végső; +15%) | 44 100 → 8,8 | 50 150 → 10,0 | 49 590 → 9,9 |

**A legnagyobb költségtényezők:** (1) **az öltözet-lapok: 16 560 gen (a részösszeg 42%-a), ~470 óra** – minden új testkocka 36-szor
fizetendő, ezért a mozdulatkönyvtár bővítése a legdrágább döntés; (2) **a kézi munka, ~1 850 óra** (≈ 11–12 emberhónap) – a szűk
keresztmetszet továbbra is az ember, nem a generálás; (3) **effekt-kézimunka ~310 óra**, ebből a végső képességek 64 (24-gyel ~190), a
felülírások ~32; (4) **a naiv változat** (fegyverenként egyedi mozdulatok, ~335 kocka/irány, ~1 450 gen/öltözet-lap) **+35 000 gen és
+1 000 óra fölött** lenne: a mozdulatcsalád-elv nem lehetőség, hanem feltétel.

| # | Csökkentés | Megtakarítás | Ára |
|---|---|---|---|
| L1 | Induláskor 1 testalkat | ≈ −10 700 gen, −305 óra | kisebb választék |
| L2 | Testalkatonként 12 öltözet 18 helyett | ≈ −6 350 gen, −160 óra | kevesebb látható fejlődés |
| L3 | Köpeny K-2 (már benne) | −2 300 gen, −70 óra | erős mozdulatnál elcsúszhat [E] |
| L4 | Harci mozdulatok 4 kockán, tartott kockákkal | ≈ −1 250 gen, −40 óra | kevésbé gördülékeny |
| L5 | 8 végső induláskor 16–24 helyett (már benne) | −130 – −190 óra | – |
| L6 | ≤ 16 egyedi VFX, felülírás elemmodulokból | minden további egyedi +3 óra | – |
| L7 | 6+6 | −560 gen, −35 óra (1–2%) | a költség **a mozdulatoktól és a rétegektől** függ, nem a fegyverek számától |

### 10.7 Javaslat

1. **A 8+8 indulhat**, ha a három szabály teljesül: mozdulatcsaládok (25 animáció, 105 kocka), az elem csak bőr (12 × 8), ≤ 16 egyedi VFX.
   A 8.3-hoz képest ez +14% generálás és +23% kézi idő.
2. **Ha a keret szűk, ne fegyverből vágj:** az L1 vagy az L2 10–20-szor annyit spórol, mint a 6+6.
3. **Induláskor elemenként 1 végső képesség** (8, a 4 archetípusból); a 2. és a 3. évadtartalom.
4. **Telegraph a 10.3 szerint** (kitöltés = veszély, perem = Erő, elem = glifa; Fény, Villám, Árnyék eltolva); **fegyver-izzás:**
   palettacsatorna + windup-perem.
5. Ha mégis 6+6: a buzogány és a pálca a legkevésbé egyedi (a kard, illetve a bot mozdulatait használja), a dobótőrök és a könyv mozdulatai
   közösek – ezek kihagyása a legkisebb vizuális veszteség. A Csáklya maradjon (TECH 5/2.). A döntés a WD tartalmi tervétől is függ.
6. **Az M3-szelet** (TECH 8.1) 9 animációt kér a könyvtárból (`swing_1h`, `chop_1h`, `thrust_1h`, `lunge`, `bow_draw`, `bow_release`,
   `block`, `raise_offhand`, `cast_overhead`) 3 irányban, 3 elembőrt, 3 reakciót és 2 végső képességet; ezt a P1-E készíti elő.

### 10.8 PixelLab-próba: a P1-E képesség-szelet (az F-002 bővítése)

A kockázatokat az első hónapban mérjük, nem a gyártásban. A tartalom az M3-szeletre épül (az anyag az M3-ban tovább használható), plusz
a kétkezes közelharc és a kétkezes csáklyadobás, mert ezt az M3 nem fedi le.

| Tartalom | Mit validál | Siker |
|---|---|---|
| A P1 alap-testén 5 irányban: `swing_1h`, `thrust_1h`, `lunge` (kard), `bow_draw`/`bow_release`, `block` (pajzs), `raise_offhand` és `cast_overhead` (talizmán 1K/2K), `thrust_2h` (lándzsa), `throw` lándzsával a kézben (csáklya); mindegyikre `transfer_outfit` 1 öltözettel; köpeny K-2 | fogások, `hand_off`-horgony, íj-állapotok, hosszú fegyver, kézváltás; perc/kocka; a 6 köpenypóz | horgony ±1 px a kockák ≥ 95%-ában (a `hand_off` is); ≤ 1,5 perc/kocka; nincs látható köpenyhiba |
| Kard 16 szögben elemkő- és rúna-indexekkel, 8 bőrrel és windup-peremmel | izzás-csatorna, fegyvertípus-olvasás | 1×-en mind a 8 elem és a fegyvertípus felismerhető |
| F2, F3, F7 × 8 bőr (a mockon mind a 8, mert a bőr 0 gen); 3 veszélyosztály × 3 Erő-perem × 8 glifa 640×360-on, 3 CVD-szimulációval; Pengeroham × Tűz, Villám, Árnyék elemmodulokból (TECH 1.4) | a telegraph-ütközés megoldása, a glifa, a felülírás-modell | 1 s-os pillantásteszt (CD, QA): veszélyosztály ≥ 95%, elem a glifáról ≥ 90%; a ΔE-küszöb CVD-ben is teljesül |
| Tűz-, Jég-, Villámjel, gőz és túlterhelés reakció a Spóráson és a játékoson | overlay-korlát, reakció-glifa, gőzfelhő a telegraph alatt | a jel és a telegraph a felhőben is olvasható |
| 1 végső képesség (Meteor, U1) · 6 ikon × 8 elemcsatorna | a nagy effekt kézi ideje · az I-2 ikonmodell | ≤ 10 óra, a telegraph a csúcson is látszik · a 6 motívum 24×24-en elkülönül |

**Keret:** +~200 gen (a P1 400–600 gen-je fölött), +1 hét. Ha elbukik: kevesebb mozdulat (pl. az 1K/2K szúrás összevonása) vagy teljes köpeny-lap.

### 10.9 Elavult pontok és átadások

**Elavult** (a szövegük nem változott, ez a pont javaslatként felülírja őket): **3.2, 8.2–8.3** (16 animáció / 77 kocka és a költségszámok →
10.1, 10.6); **3.5** (35 fegyver + 10 kiegészítő → 40 + 24, új horgonyok); **4.3** (a perem marad, középre elemglifa; a kábítás csillagai
ezüstök); **4.4** (`ext_fx_flame`, `ext_fx_rime` → `ext_fx_elements.hex`; az `ext_mycelium` marad); **6.** (képességikon → elemcsatorna +
glifa); **9/6** (→ 10.10/2); a **UI_UX 2.3 és 7.2** (képességsáv, ikondarab) a következő UI_UX-frissítésben (AD).

**Átadások:**
- **Lead Programmer:** index-paletta shader 3 elemcsatornával (fegyver, ikon, effekt) és színvak-előbeállításokkal; horgonyok (`hand_off`,
  `back`, `chest`, `hip_*`), kockánkénti szögsáv és a kétkezes fegyver átkapcsolása (`hand_off`, `back`); elemglifa a telegraph közepén,
  reakció-glifa, overlay-prioritás (1 jel + 1 hatás); paletta-LUT az U3-hoz a telegraph és a HUD kivételével; effekt-LOD mások effektjeire;
  az `elements.json` palettája és glifája a 10.4 szerint (TECH 1.2 „+AD: szín”).
- **World Designer:** elem–Erő hozzárendelés (WORLD_LORE 2–3: a 3 Erő és a „halandó” fegyvernemek viszonya a 8 elemhez és az izzó
  fegyverhez); az Árnyék lore-ja a 4.5 szerint (nem „fertőzés”); a Levegő- és a Fényjel (TECH 2.1); ≤ 16 egyedi VFX, a többi felülírás
  elemmodulokból; végső képességek archetípus szerint.
- **QA:** pillantásteszt-protokoll és CVD-ΔE mérés a P1-E-ben; a `sprite_metrics` mérje a `hand_off` horgonyt is.

### 10.10 Döntésre vár (CD)

| # | Kérdés | Lehetőségek | Javaslat |
|---|---|---|---|
| 1 | Mozdulatcsalád-elv | **közös könyvtár (25 animáció)** / fegyverenként egyedi alaptámadás (+~30% öltözet-költség) / minden mozdulat egyedi (kivitelezhetetlen) | **közös könyvtár**; a fegyver identitását a sprite, az ív, az időzítés és a hang adja |
| 2 | Telegraph és elemszín | **kitöltés = veszély, perem = Erő, elem = középső glifa** / a szín az elem | **a szín a veszély** (egyezik a TECH 3.4-gyel); Fény = hajnalfény, Villám = kékesfehér, Árnyék = tintakék és holdezüst |
| 3 | Végső képességek induláskor | **8 (elemenként 1)** / 16 / 24 | **8**, 4 archetípusból; a többi évadtartalom (−130 – −190 kézi óra) |
| 4 | Indulási terjedelem | **8+8** / 6+6 | **8+8**, ha az 1–3. teljesül (a 6+6 csak 1–2%); szűkíteni előbb L1-gyel vagy L2-vel |
| 5 | P1-E próba | **a P1 bővítése az M3-ra épülő képesség-szelettel** / külön próba később | **bővítés:** +~200 gen, +1 hét; a gyártás előtt méri a telegraph és a glifa olvashatóságát és a horgonyokat |

## 11. Átadások és ütközések

**Átadások:**
- Lead Programmer – 8 irányú sheet-sorrend és `directions` (1.2), index-paletta shader és rétegsorrend (3.5), `anchors.json` betöltése, Godot terrain „Match Corners” a PixelLab-tilesetekhez (1.2), telegraph-dither és fénymaszk (4.3, 4.4).
- QA Engineer – `sprite_metrics` bővítése horgony- és rétegillesztés-méréssel (javaslat, a QA saját eszköze), hangerő-szabály (7.4).
- World Designer – asset-kártyák (G0) a régiók és szobakészletek briefjeihez; a `get_room` ajtó-horgonyainak felhasználása.
- Koordinátor / CD – a PixelLab MCP beállítása (`.claude`), az API-token titokkezelése.

**Ütközések, jelzések:**
- **D-008:** a CD 2026-11-30-i döntése módosítja (8 irány); az Art Bible 2. pont „Irányok” sora a GDD-bejegyzés után frissítendő (CD-jóváhagyott, AD végzi).
- **Art Bible 8.1 (reprodukálhatóság):** a generált assetnél a nyers export a forrás (1.1) – kiegészítés, nem ütközés; a CD hagyja jóvá.
- **Paletta:** a `create_character` csak `pro` módban fogad palettát, a `max_colors` legfeljebb 64 (a mi alappalettánk 71) → az utólagos vetítés kötelező lépés.
- **Nézet:** a PixelLab „low top-down” (~20°) a mi „valódi top-down, klasszikus 2D RPG” nézetünknek felel meg; a standard tileset mindig „high top-down”, ezért csak a pro módot használjuk.
- **Tileset-formátum:** a PixelLab Wang-sarokrendszere eltér a 9-slice szerződésünktől (Art Bible 7.1) → LP-döntés (átadás fent).
- **COMBAT_PVP (0., 3.5, 8. pont):** a nehézségi fokozat hivatalos neve **Mélyülő 1–10** (CD, 2026-11-30); a COMBAT_PVP régi nevét a dokumentum gazdája frissítse.
