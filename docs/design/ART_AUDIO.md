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

## 10. Átadások és ütközések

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
