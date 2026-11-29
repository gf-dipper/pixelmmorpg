# M1 tesztterv – Grafikai és technikai vertical slice

> **Tulajdonos:** QA Engineer. **Feladat:** TASK-M1-Q1. **Utolsó frissítés:** 2026-11-29 (TASK-M1-Q6: E2E-001, BAL-002, BOS-002, GFX-011, ANI-007)
> **Források:** `docs/ROADMAP.md` (M1), `docs/GDD.md` (5., 5.1, D-008, D-009, D-013 – D-015), `docs/ART_BIBLE.md` (2., 3., 6., 8.),
> `docs/ARCHITECTURE.md` (A-004 – A-009, 4.).
> **Állapot:** élő dokumentum. Az M1 rendszereinek megérkezésével a „Jövőbeli” tesztesetek konkrét tesztfájlokká válnak.

## 1. Cél és hatókör

A terv az M1 elfogadási kritériumainak ellenőrzését írja le: **M1.B4** (mozgásteszt), **M1.C4** (harc-unit tesztek, balansz),
**M1.E1** (végigjátszás S1/S2 nélkül), **M1.E2** (grafikai ellenőrzés), **M1.E4** (megjelenítés 1280×720 és 1920×1080 felbontáson).
A többi M1-elemet (B1, B3, C1–C3, D1–D6) is lefedi, mert a lezáráshoz ezek működése kell.

Nincs a hatókörben: multiplayer, perzisztencia, fejlődés, crafting (M2+).

## 2. Tesztszintek és jelölések

| Jel | Automatizálás | Eszköz | Hol fut |
|---|---|---|---|
| **U** | GDScript unit teszt | `game/tests/unit/test_*.gd` (saját keretrendszer) | `tools/ci/run_godot_tests.sh`, CI |
| **S** | Headless szimuláció (fix lépésközű, determinisztikus) | GDScript unit teszt, amely a logikát `_physics_process` nélkül, kézi `step(delta)` hívással lépteti | CI |
| **P** | Python eszköz (asset- vagy képelemzés) | `tools/qa/sprite_metrics.py`, `tools/qa/screenshot_check.py`, `tools/art/validate_assets.py` | helyben, javasolt CI-bekötés (8. pont) |
| **K** | Képernyőkép-alapú | Godot képernyőkép (nem headless, Compatibility renderer) + `screenshot_check.py` | helyben vagy xvfb-vel |
| **M** | Manuális | QA végigjátszás, ellenőrzőlista | helyben |

Prioritás: **P1** = M1-elfogadás feltétele · **P2** = fontos, de hiánya nem blokkol · **P3** = kényelmi, polírozás.

Állapot: **Kész** = már automatizálva és zölden fut · **Jövőbeli** = a tesztelt kód még nem létezik, a váz a 7. pontban.

## 3. Belépési és kilépési kritériumok

### 3.1 Belépés (egy funkció tesztelésének megkezdése)
1. A funkció kódja/assetje a munkaágon (`ccr-83025543-yol91q`) van, és a `tools/ci/run_all_checks.sh` zöld.
2. A funkció értékei adatfájlban vannak (`game/data/`, A-005, GDD 5.1), és a séma ismert.
3. A logika a megjelenítéstől elválasztva, kézzel léptethető (A-006). Ha nem az, a QA tesztelhetőségi átadási kérést küld.
4. A karakter-assetekhez metadata JSON tartozik (`game/assets/characters/<nev>/<nev>.json`, lásd 6.1).

### 3.2 Kilépés (M1 QA-jóváhagyás, M1.E1/E2/E4)
1. **Nincs nyitott S1 vagy S2 hibajegy** (`docs/qa/bugs/`). S3 legfeljebb 5 nyitott, mindegyikhez felelős és terv. S4 nem blokkol.
2. Minden **P1** teszteset lefutott, eredménye „átment”, vagy a CD által elfogadott eltéréssel dokumentált.
3. `tools/ci/run_all_checks.sh` zöld a munkaágon és a GitHub Actionsben.
4. `python3 tools/qa/sprite_metrics.py` minden karakterre exit 0 (kemény szabálysértés nincs).
5. `python3 tools/qa/screenshot_check.py` 0% blokkhibát mutat minden M1.E4 képernyőképen (1280×720 @2×, 1920×1080 @3×).
6. A teljes végigjátszás (E2E-001) kétszer egymás után hibajegy nélkül lefut.
7. A balansz-szimuláció (BAL-*) eredményei a 5. pont céltartományán belül vannak, vagy a CD eltérést fogadott el.
8. Minden javított hibához regressziós teszt tartozik.

### 3.3 Felfüggesztés
A tesztelés felfüggesztendő, ha a fő jelenet nem indul (S1), vagy a CI piros egy nem tesztelt okból. Folytatás a javítás után.

## 4. Tesztesetek

Oszlopok: **ID** · **Cél** · **Előfeltétel** · **Lépések** · **Elvárt eredmény** · **Aut.** · **Prio** · **Állapot**.
A számértékeket (sebesség, cooldown stb.) mindig az adatfájlból olvassa a teszt, nem beégetve (a „<adat>” jelölés erre utal).

### 4.1 Megjelenítés és render (RND) – M1.B3, M1.E4

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| RND-001 | Belső felbontás 640×360 (A-008) | – | `ProjectSettings` olvasása | `viewport_width=640`, `viewport_height=360` | U | P1 | **Kész** (`test_qa_m1_display_input.gd`) |
| RND-002 | Alapablak 1280×720, egész 2× | – | override-ok olvasása | 1280×720, mindkét tengelyen azonos egész szorzó | U | P1 | **Kész** |
| RND-003 | 1280×720 és 1920×1080 pontos egész skála | – | szorzók számítása | 2× és 3×, letterbox nélkül | U | P1 | **Kész** |
| RND-004 | Compatibility renderer (A-009) | – | renderer + `config/features` | `gl_compatibility` asztalon és mobilon, „GL Compatibility” feature | U | P1 | **Kész** |
| RND-005 | Nearest szűrő, integer stretch, pixelsnap (A-004) | – | beállítások | filter=0, `viewport`/`integer`, mindkét snap be | U | P1 | **Kész** (`test_project_settings.gd`) |
| RND-006 | Pixel-perfect képernyőkép 1280×720 | a játék fut, karakter mozog a városban | 1) ablak 1280×720; 2) karakter mozgatása; 3) képernyőkép álló és mozgó karakterrel; 4) `screenshot_check.py shot.png --scale 2 --expect-size 1280x720 --base-size 640x360` | 0 nem egyszínű 2×2 blokk, exit 0 | K | P1 | Kész (`tools/ci/capture_m1_screens.sh`, 8 kép, `docs/reports/M1/screenshots/1280x720_*`: 0 hibás blokk; QA-újrafelvétel a `4796b00`-n is 0) |
| RND-007 | Pixel-perfect képernyőkép 1920×1080 | mint fent | mint fent, `--scale 3 --expect-size 1920x1080` | 0 nem egyszínű 3×3 blokk | K | P1 | Kész (mint RND-006, 8 kép `1920x1080_*`: 0 hibás blokk) |
| RND-008 | Nem egész ablakméret (pl. 1366×768) | – | ablak átméretezése, képernyőkép | a kép 2×-es, középre igazított letterboxszal; `--offset X Y`-nal 0% hiba | K | P2 | Jövőbeli |
| RND-009 | Kamera követés pixelsnap | karakter mozog átlósan és lassan | 10 egymást követő képkocka rögzítése | minden képkockán 0% blokkhiba (nincs sub-pixel elmosás) | K | P1 | Jövőbeli |
| RND-010 | 2560×1440 (4×) | – | képernyőkép | 0% blokkhiba `--scale 4` | K | P3 | Jövőbeli |
| RND-011 | Stabil képkockasebesség | városban 10 ellenféllel (dungeon) | 60 s játék, FPS mérés | átlag ≥ 60 FPS, 1%-os minimum ≥ 50 a referenciagépen | M | P2 | Jövőbeli |

### 4.2 Bemenet (INP)

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| INP-001 | `move_*` akciók konzisztensek | – | ha van `move_*` akció: mind a 4 irány létezik, mindegyiknek van eseménye, egy gomb nem vezérel két irányt | nincs hiány, nincs ütközés | U | P1 | **Kész** (előre kompatibilis, önteszttel) |
| INP-002 | Támadás és kitérés akció létezik | a harc akcióinak neve rögzítve (LP) | InputMap ellenőrzése | `attack`, `dodge` (vagy a rögzített név) létezik, eseménnyel, nem ütközik mozgással | U | P1 | Jövőbeli |
| INP-003 | Bemenet csak szándék (A-006) | mozgásrendszer | szándék beállítása bemenet nélkül, `step()` | a mozgás a szándékból számolódik, `Input` singleton nélkül tesztelhető | S | P1 | Jövőbeli |

### 4.3 Mozgás (MOV) – M1.B3, M1.B4

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| MOV-001 | Sebesség megfelel az adatnak | mozgás-logika, `<adat> move_speed` | jobbra szándék, 60 lépés × 1/60 s | elmozdulás = `move_speed` × 1 s ± 1 px | S | P1 | Jövőbeli |
| MOV-002 | Négy irány helyes előjellel | – | 4 irányra külön-külön 0,5 s | up: y csökken, down: y nő, left: x csökken, right: x nő; a másik tengely nem változik | S | P1 | Jövőbeli |
| MOV-003 | Átlós bemenet kezelése | – | up+right egyszerre, 1 s | a sebesség nagysága ≤ `move_speed` (normalizált, nincs √2-szeres gyorsulás); a nézési irány a rögzített szabály szerint (pl. utolsó lenyomott) | S | P1 | Jövőbeli |
| MOV-004 | Megállás | mozgó karakter | szándék nullázása | a következő lépésben sebesség 0 (vagy az adat szerinti lassulás) | S | P1 | Jövőbeli |
| MOV-005 | Nézési irány megmarad álláskor | – | balra mozgás, majd elengedés | facing = left, idle animáció left sora | S | P1 | Jövőbeli |
| MOV-006 | Ütközés fallal | teszt-jelenet egy statikus fallal | a fal felé mozgás 2 s | a karakter nem halad át, a fal előtt megáll, nincs remegés (pozíció ±0 px az utolsó 30 lépésben) | S | P1 | Jövőbeli |
| MOV-007 | Csúszás fal mentén | fal + átlós bemenet | átlósan a fal felé | a falra merőleges komponens 0, a párhuzamos folytatódik | S | P2 | Jövőbeli |
| MOV-008 | Képkockafüggetlenség | – | 1 s szimuláció 30, 60 és 144 Hz lépésközzel | a megtett út azonos ± 1 px | S | P1 | Jövőbeli |
| MOV-009 | Pozíció pixelre igazítva megjelenítéskor | – | mozgás tört sebességgel | a sprite globális pozíciója a megjelenítéskor egész (snap) | S/K | P2 | Jövőbeli |
| MOV-010 | Nem lehet a pálya szélén kimenni | helyszín jelenet | a térkép szélére futás mind a 4 irányban | a karakter a pályán belül marad | S | P1 | Jövőbeli |

### 4.4 Animáció (ANI) – M1.B1, M1.B3, M1.C3

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| ANI-001 | Irányhelyes animáció | mozgás + animáció | 4 irányban mozgás | `walk_<irány>` (vagy a megfelelő sor) fut, álláskor `idle_<irány>` | S | P1 | Jövőbeli |
| ANI-002 | Képkockaszám és sorrend a metadata szerint | `player.json` | SpriteFrames/AnimationPlayer és a JSON összevetése | idle: 4 kocka, walk: 6 kocka, sorok: down, left, right, up | U | P1 | Jövőbeli |
| ANI-003 | Pivot (32,60) | a karakter jelenet | a Sprite offset/centered beállítás ellenőrzése | a node pozíciója = a talppont (a kocka (32,60) pontja) | U | P1 | Jövőbeli |
| ANI-004 | Harcanimációk | M1.C3 | attack/hurt/death lejátszása | ART_BIBLE 6.: attack 4–6, hurt 2, death 4–6 kocka, 4 irány | U+P | P1 | Jövőbeli |
| ANI-005 | Támadásanimáció és hitbox szinkron | harc | attack indítása | a hitbox aktív ablaka az animáció „ütés” kockáira esik (adat szerint) | S | P2 | Jövőbeli |
| ANI-006 | Death animáció nem ismétlődik | – | halál | az utolsó kockán megáll, nem loopol | S | P2 | Jövőbeli |
| ANI-007 | Vizuális olvashatóság | – | 1×, 2×, 3× nézet, felnagyított előnézet (`tools/art/preview.py`) | az irány egyértelmű, a sziluett olvasható; nem chibi arányok | M | P1 | **Átment (QA, TASK-M1-Q6)** – review-lapok 4×-en + játékbeli képek 2×/3×-on: irányhelyesség, folytonosság (talpsor 0 px ugrás, bob ≤ 1 px), sziluett, arány (50 px, fej ~1/5); QA-jelentés 14.4. Az Art Director aláírása nincs meg |

### 4.5 Grafika és assetek (GFX) – M1.B1, M1.B2, M1.D1, M1.E2

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| GFX-001 | Asset-validátor | assetek | `python3 tools/art/validate_assets.py` | exit 0 (rács, bináris alfa, paletta) | P | P1 | **Kész** (CI, jelenleg 0 asset) |
| GFX-002 | Sheet mérete = JSON | `player.json` | `python3 tools/qa/sprite_metrics.py game/assets/characters/player/player.json` | nincs „metadata implies” hiba (idle 256×256, walk 384×256) | P | P1 | Eszköz kész, asset jövőbeli |
| GFX-003 | Nincs üres kocka | mint fent | mint fent | nincs „empty frame” | P | P1 | Eszköz kész |
| GFX-004 | Talppont a pivoton | mint fent | mint fent | minden kockán \|legalsó opaque sor − 60\| ≤ 2 px | P | P1 | Eszköz kész |
| GFX-005 | Karaktermagasság | mint fent | mint fent | humanoid: 40–56 px (kemény), cél 44–52 px (ART_BIBLE 2.); lények és fekvő/guggoló pózok: a `tools/qa/sprite_metrics_rules.json` szerinti tartomány (6.1) | P | P1 | Eszköz kész |
| GFX-006 | Vízszintes középre igazítás | mint fent | mint fent | befoglaló doboz közepe − 32 ≤ 4 px (figyelmeztetés) | P | P2 | Eszköz kész |
| GFX-007 | Jitter egy animáción belül | mint fent | mint fent, jitter-táblázat | a talpsor ugrálása ≤ 1 px; a többi él ≤ 3 px (figyelmeztetés; a walk ciklus fej-bobja megengedett) | P | P2 | Eszköz kész |
| GFX-008 | left ↔ right tükrözés | mint fent | mint fent, mirror sor | jelentés: azonos kockák aránya, pixelegyezés. Nem hiba; ha a `left` nem tükör, ellenőrizni, hogy szándékos aszimmetria-e (ART_BIBLE 2.) | P | P3 | Eszköz kész |
| GFX-009 | Tileset-rács | tilesetek | validátor + felnagyított előnézet | 32×32 rács, varratmentes illeszkedés (2×2 és 3×3 ismétlés előnézeten) | P+M | P1 | Jövőbeli |
| GFX-010 | Import: lossless, mipmap nélkül | importált PNG-k | `.png.import` fájlok olvasása | `compress/mode=0`, `mipmaps/generate=false` | U | P1 | **Kész** (előre kompatibilis, önteszttel) |
| GFX-011 | Art Bible megfelelés | minden M1 asset | ellenőrzőlista: fényirány bal-fent, színes sötét körvonal, talajárnyék egységes, nem chibi, fej = magasság 1/5–1/6 | minden pont teljesül, vagy AD-jóváhagyott eltérés | M | P1 | **Lefutott (QA, TASK-M1-Q6), 1 eltérés:** a karakterek/lények talajárnyéka (és a boss-gyűrű) nem látszik – [BUG-0007](bugs/BUG-0007-ground-visuals-below-tilemap.md) (S3); a többi pont teljesül (QA-jelentés 14.4) |
| GFX-012 | Rétegsorrend és y-sort | helyszín jelenet | karakter elhalad fa/ház előtt és mögött | helyes takarás, a lombkorona/tető a karakter fölött | K+M | P1 | Jövőbeli |

### 4.6 Harc – támadás, hitbox, cooldown (CMB) – M1.C1, M1.C4

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| CMB-001 | Támadás iránya = nézési irány | harc-logika | facing = 4 irány, támadás | a hitbox a karakter előtt jön létre a megfelelő irányban (down: +y, up: −y, left: −x, right: +x) | S | P1 | Jövőbeli |
| CMB-002 | Hitbox ≠ hurtbox | – | a karakter jelenet/osztály vizsgálata | külön Area2D/alakzat a támadásra és a sebezhetőségre, eltérő collision layer/mask | U | P1 | Jövőbeli |
| CMB-003 | Hitbox csak rövid ideig aktív | `<adat> attack_active_time` | támadás, lépésenként monitorozás | a hitbox pontosan az aktív ablakban aktív (± 1 lépés), előtte és utána nem | S | P1 | Jövőbeli |
| CMB-004 | Találat az előtte álló ellenfélre | ellenfél a hitboxban | támadás | 1 találat, HP −`<adat> damage` | S | P1 | Jövőbeli |
| CMB-005 | Nincs találat mögötte/oldalt | ellenfél a karakter mögött | támadás | 0 találat | S | P1 | Jövőbeli |
| CMB-006 | Egy támadás = legfeljebb egy találat célpontonként | ellenfél a hitboxban az egész aktív ablakban | támadás | pontosan 1 sebzés (nincs több tick-sebzés) | S | P1 | Jövőbeli |
| CMB-007 | Több célpont | 2 ellenfél a hitboxban | támadás | mindkettő sebződik (vagy az adat szerinti szabály, pl. max célpont) | S | P2 | Jövőbeli |
| CMB-008 | Támadási cooldown | `<adat> attack_cooldown` | támadás, majd folyamatos támadás-bemenet | a 2. támadás legkorábban `attack_cooldown` után indul; a közben érkező bemenet nem indít támadást (vagy pufferelt, ha így rögzítik) | S | P1 | Jövőbeli |
| CMB-009 | Cooldown-határ | – | támadás `cooldown − 1 lépés`, majd `cooldown` után | előbbi elutasítva, utóbbi elfogadva | S | P1 | Jövőbeli |
| CMB-010 | Mozgás támadás közben | – | támadás közben mozgásbemenet | a rögzített szabály szerint (pl. nincs mozgás/lassítás); a nézési irány a támadás alatt nem fordul | S | P2 | Jövőbeli |

### 4.7 Harc – kitérés és sérthetetlenség (DOD)

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| DOD-001 | Kitérés a mozgás irányába | `<adat> dodge_distance`, `dodge_time` | jobbra mozgás + dodge | elmozdulás jobbra = `dodge_distance` ± 1 px, `dodge_time` alatt | S | P1 | Jövőbeli |
| DOD-002 | Kitérés álló helyzetből | – | álló karakter + dodge | a rögzített szabály szerint (nézési irányba vagy nincs kitérés) – dokumentálandó | S | P2 | Jövőbeli |
| DOD-003 | Sérthetetlenség (i-frame) | `<adat> dodge_iframe_time` | dodge, közben ellenséges hitbox | az i-frame ablakban 0 sebzés | S | P1 | Jövőbeli |
| DOD-004 | I-frame vége | – | sebzés közvetlenül az i-frame után | a sebzés érvényesül | S | P1 | Jövőbeli |
| DOD-005 | Kitérési cooldown | `<adat> dodge_cooldown` | két dodge egymás után | a második csak a cooldown után indul | S | P1 | Jövőbeli |
| DOD-006 | Kitérés fallal | fal 16 px-re | dodge a fal felé | megáll a falnál, nem megy át rajta (nincs „tunneling” nagy sebességnél) | S | P1 | Jövőbeli |
| DOD-007 | Kitérés és támadás kölcsönhatása | – | dodge közben támadás-bemenet | a rögzített szabály szerint (tiltva vagy pufferelt) | S | P3 | Jövőbeli |

### 4.8 Harc – sebzés, HP, visszajelzés (DMG)

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| DMG-001 | HP csökken a sebzéssel | – | `damage` alkalmazása | HP = előző − sebzés, alsó határ 0 | U | P1 | Jövőbeli |
| DMG-002 | Halál HP = 0-nál, egyszer | – | túlsebzés, majd további találatok | `died` jel pontosan egyszer, HP nem negatív | U | P1 | Jövőbeli |
| DMG-003 | Sérülési villanás | – | találat | a sprite modulate/shader villanás `<adat>` ideig, utána visszaáll | S | P1 | Jövőbeli |
| DMG-004 | Hátralökés | `<adat> knockback` | találat jobbról | a célpont balra mozdul `knockback` px ± 1, fal nem áttörhető | S | P1 | Jövőbeli |
| DMG-005 | Sebzésszám | – | találat | sebzésszám jelenik meg a célpont fölött, a sebzés értékével, majd eltűnik | S/K | P2 | Jövőbeli |
| DMG-006 | Sérülés utáni rövid sérthetetlenség | ha a terv ilyet rögzít | gyors egymás utáni találatok | a rögzített szabály szerint | S | P2 | Jövőbeli |
| DMG-007 | Értékek adatfájlból (A-005) | `game/data/` | az adat módosítása tesztben | a viselkedés követi az adatot, nincs beégetett szám a kódban (kódáttekintés) | U+M | P1 | Jövőbeli |

### 4.9 Ellenség-AI (ENM) – M1.C2, M1.D3, M1.D4

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| ENM-001 | Járőrözés | ellenfél, játékos messze | 10 s szimuláció | a járőrútvonalon/területen marad, nem akad el | S | P1 | Jövőbeli |
| ENM-002 | Észlelés és üldözés | játékos az észlelési sugáron belül | szimuláció | állapot: patrol → chase, a távolság csökken | S | P1 | Jövőbeli |
| ENM-003 | Üldözés feladása | játékos elhagyja a sugarat (`<adat> leash`) | szimuláció | visszatér a járőrözéshez | S | P1 | Jövőbeli |
| ENM-004 | Támadás hatótávon belül, jelzéssel | játékos közel | szimuláció | támadás előtt felismerhető előjelzés (telegraph) ≥ 0,3 s, majd hitbox | S | P1 | Jövőbeli |
| ENM-005 | Ellenfél-cooldown | – | folyamatos közelség | támadások között ≥ `<adat>` idő | S | P1 | Jövőbeli |
| ENM-006 | Ellenfél sebezhető, meghal | – | annyi találat, amennyi a HP | halál, eltűnik/death animáció, nem sebez tovább | S | P1 | Jövőbeli |
| ENM-007 | Nem megy át falon, nem akad be | dungeon szűk folyosó | üldözés kanyaron át | nem halad át falon; elakadás esetén 3 s-on belül feloldódik | S+M | P1 | Jövőbeli |
| ENM-008 | Halott játékost nem üldöz | játékos meghal | szimuláció | az ellenfél visszatér a járőrözéshez | S | P2 | Jövőbeli |
| ENM-009 | Determinizmus | rögzített RNG-mag | ugyanaz a szimuláció kétszer | azonos pályák és események | S | P2 | Kész (`test_e2e_playthrough.gd` – a teljes harc-szimuláció tick-azonos x16 és x32 sebességen) |

### 4.10 Boss (BOS) – M1.D5

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| BOS-001 | Legalább 2 támadási minta | boss | 120 s szimuláció passzív játékossal | ≥ 2 különböző minta előfordul | S | P1 | Kész (`test_e2e_playthrough.gd`: mindkét minta a valódi harcban) |
| BOS-002 | Minták előjelzése | – | minden minta | előjelzés ≥ 0,5 s (javaslat), vizuálisan felismerhető | S+M | P1 | **Átment** (S: a windup 1,0 / 0,7 s az adatból, `balance_sim.py`; M: a sprite-telegraph – emelkedés, fehérre izzó pöttyök, nyitott száj, felfúvódó kalap – felismerhető, a CD szerint is; **de** a motor rajzolta 64 px-es talajgyűrű nem látszik: BUG-0007, S3) |
| BOS-003 | Minták kitérhetők | – | minden mintára optimális dodge időzítés szimulációban | létezik 0 sebzéses kitérés (a minta nem „garantált találat”) | S | P1 | Kész (`test_balance_m1.gd` slam/volley, `test_e2e_playthrough.gd`: 0 sebzés a bosstól) |
| BOS-004 | Győzelmi állapot | boss HP → 0 | szimuláció | győzelem jel/képernyő, a boss nem támad tovább, a játék nem fagy le | S+M | P1 | Kész (`test_e2e_playthrough.gd`: boss halála → portál → város, győzelem) |
| BOS-005 | Boss-terem kilépés/visszatérés | – | kilépés harc közben, majd vissza | a rögzített szabály szerint (reset vagy megmaradó állapot) – dokumentálandó, nem omlik össze | M | P2 | Részben (kilépéskor a boss resetel; a HUD-sáv kilépéskor eltűnik, újbóli belépéskor az új bosshoz kötődik: `test_bugfix_0001_hud_boss.gd` – BUG-0001 lezárva; a manuális rész hiányzik) |
| BOS-006 | Halál a bossnál | – | a játékos meghal | újraéledés a városban (DTH-001), a boss resetel | S+M | P1 | Kész (`test_e2e_death_respawn.gd`; `test_e2e_death_playthrough.gd` – halálos végigjátszás a CI-ben, HUD-ellenőrzéssel; BUG-0001 lezárva) |

### 4.11 Halál és újraéledés (DTH) – M1.C1, D-014

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| DTH-001 | Újraéledés a városban | játékos az erdőben/dungeonban | HP → 0 | a játékos a város újraéledési pontján jelenik meg, teljes HP-val | S | P1 | Kész (`test_e2e_death_respawn.gd`: valódi lény öli meg, pontosan 90 tick után P, teljes HP – BUG-0005 lezárva) |
| DTH-002 | Nincs tárgyveszteség (D-014) | a játékosnak van (teszt)tárgya | halál, újraéledés | a leltár halál előtti és utáni pillanatképe azonos | S | P1 | Kész M1-re (nincs leltár: a játékos-állapot és a futás-állapot változatlan) |
| DTH-003 | Nincs XP-veszteség (D-014) | XP > 0 | halál | XP (és szint) változatlan | S | P1 | Kész M1-re (nincs XP: lásd DTH-002) |
| DTH-004 | Halál alatti bemenet | – | bemenet a death animáció alatt | nincs mozgás/támadás, nem dupláz halált | S | P2 | Kész (`test_e2e_death_respawn.gd`) |
| DTH-005 | Ismételt halál | – | 10 egymás utáni halál | minden alkalommal helyes újraéledés, nincs memóriaszivárgás (node-szám állandó) | S | P2 | Kész (`test_e2e_death_respawn.gd`: 10 halál, node-szám állandó) |
| DTH-006 | Újraéledés utáni állapot | – | újraéledés | cooldownok, i-frame, státuszok alaphelyzetben; az ellenfelek nem „táborozzák” az újraéledési pontot | S | P2 | Kész (`test_e2e_death_respawn.gd`) |

### 4.12 Helyszínek és helyszínváltás (LOC) – M1.D2 – M1.D6

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| LOC-001 | Minden helyszín jelenete betölt | 4 helyszín | minden jelenet `load` + `instantiate` headless | hiba nélkül, nincs `SCRIPT ERROR` | U | P1 | Jövőbeli (a smoke teszt a scripteket már fedi) |
| LOC-002 | Város → erdő → dungeon → boss | átmenetek | átmenet-trigger aktiválása sorban | a cél jelenet töltődik be, a játékos a cél belépési pontján, a helyes nézési iránnyal | S | P1 | Kész (`test_game_flow.gd`; `test_e2e_playthrough.gd` valódi bejárással) – BUG-0002 lezárva, szélsőesete BUG-0006 (S3) nyitott |
| LOC-003 | Visszafelé (boss → … → város) | – | fordított sorrend | mint fent | S | P1 | Jövőbeli |
| LOC-004 | Állapot megmarad váltáskor | – | HP/tárgy/XP váltás előtt és után | azonos (A-006 állapot nem a jelenetben él) | S | P1 | Kész (`test_e2e_death_respawn.gd`: sétált helyszínváltás után HP 70/100 és ugyanaz a Player; M1-ben nincs tárgy/XP) |
| LOC-005 | Nincs „ping-pong” | a belépési pont nem esik a visszavezető triggerre | belépés | nem vált azonnal vissza | S | P1 | Jövőbeli |
| LOC-006 | Belépési pontok érvényesek | `game/data/` helyszínadat | adatvalidálás | minden átmenet céljelenete és belépési pontja létezik | U | P1 | Jövőbeli |
| LOC-007 | Város: 2–3 NPC, újraéledési pont | város | jelenet vizsgálata | 2–3 NPC, pontosan 1 újraéledési pont | U | P1 | Jövőbeli |
| LOC-008 | Erdő: alap ellenségek; dungeon: erősebbek | – | adat összevetése | a dungeon ellenfelei erősebbek (HP vagy sebzés) az erdeiekénél | U | P2 | Jövőbeli |
| LOC-009 | Ütközés a tilemapen | minden helyszín | körbejárás a pálya szélén és tárgyak mentén | nincs átjárható fal, nincs beragadási pont | M | P1 | Jövőbeli |
| LOC-010 | Váltás ideje | – | átmenet időmérése | ≤ 1 s a referenciagépen | M | P3 | Jövőbeli |

### 4.13 Végigjátszás (E2E) – M1.E1

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| E2E-001 | Teljes végigjátszás | M1 összes eleme | város → erdő (≥ 3 ellenfél legyőzése) → dungeon → boss legyőzése; közben ≥ 1 szándékos halál és újraéledés | győzelem, S1/S2 hiba nélkül; jegyzőkönyv és képernyőképek a `docs/qa/reports/`-ba | M | P1 | Automatizált rész kész a CI-ben (`test_e2e_playthrough.gd` normál, `test_e2e_death_playthrough.gd` szándékos halállal) és a `tools/qa/run_e2e.sh`-ban; képernyőképek: `docs/reports/M1/screenshots/`. **Manuális rész: átment** – a CD kézi végigjátszásai (böngészős build, több futás, 0 halál), jegyzőkönyv: QA-jelentés 14.1 (TASK-M1-Q6). Nem fedi le: szándékos emberi halál, 1920×1080, mért időtartamok (14.1) |
| E2E-002 | Végigjátszás 1920×1080-on | – | E2E-001 3×-os ablakban | mint fent, RND-007 képernyőképekkel | M+K | P1 | Jövőbeli |
| E2E-003 | Szkriptelt füstteszt | szkriptelhető bemenet (S) | a fő jelenet 600 fizikai lépése headless, véletlen (rögzített magú) bemenettel | nincs hiba a naplóban, nincs összeomlás | S | P2 | Részben (a bot 4300 tickes determinisztikus futása; véletlen bemenetes füstteszt nincs) |

### 4.14 Balansz (BAL) – M1.C4

| ID | Cél | Előfeltétel | Lépések | Elvárt eredmény | Aut. | Prio | Állapot |
|---|---|---|---|---|---|---|---|
| BAL-001 | Alap ellenfél time-to-kill | harcadat | `tools/qa/` szimuláció (Python, az adatfájlból) + headless ellenőrzés | 3–5 találat (5. pont) | P+S | P1 | Kész (`balance_sim.py`, `test_balance_m1.gd`) |
| BAL-002 | Játékos túlélése alap ellenféllel szemben | – | passzív játékos vs. 1 ellenfél | a játékos 6–10 találatot bír ki | P+S | P1 | Kész – **teljesül** a D-022 után (spórás sebzés 12): 9 találat / 25,05 s (valódi szimuláció), gyógyulással és anélkül azonos (`test_qa_m1_healing_edges.gd`); QA-jelentés 14.2. Korábban (8 sebzés): 13 |
| BAL-003 | Boss harc időtartama | – | optimális DPS (minden cooldown után támad) és „átlagos” (60% kihasználtság) | 60–120 s átlagos játékossal | P+S | P1 | Kész – **teljesül** a D-020 hangolás után (1000 HP): ~51 s optimális / ~85 s átlagos (bot: 47,5 s). Korábban 450 HP: ~23 / ~38 s. Lásd QA-jelentés 13. |
| BAL-004 | DPS-tábla | – | játékos és minden ellenfél DPS, cooldown-figyelembevétellel | jelentés számokkal | P | P2 | Kész (`balance_sim.py`) |
| BAL-005 | Kitérés hasznossága | – | i-frame / ellenfél-előjelzés arány | az i-frame ≥ a boss leggyorsabb aktív hitboxának hossza | P | P2 | Kész (`test_balance_m1.gd`, `balance_sim.py`) |

## 5. Balansz-célértékek (QA-javaslat, nem rögzített döntés)

> Ezek **javaslatok** a hangoláshoz (GDD 5.1: „a QA balanszszimulációja alapján hangoljuk”). A végleges érték
> játékmeneti döntés, a CD hagyja jóvá. Az értékek 640×360 belső felbontásra és 32 px-es tile-ra vonatkoznak.

| Paraméter | Javasolt tartomány | Indoklás |
|---|---|---|
| Játékos mozgási sebesség | 80–100 px/s (2,5–3 tile/s) | 640 px szélességet 6–8 s alatt szel át; olvasható, nem csúszkál |
| Alap ellenfél time-to-kill | **3–5 találat** | a feladat elvárása; rövid, de nem együtéses |
| Játékos túlélése alap ellenféllel szemben | 6–10 találat | hibázási tér a reflexalapú harchoz |
| Erősebb (dungeon) ellenfél TTK | 5–8 találat | erősebb, de nem szivacs |
| Támadási cooldown | 0,35–0,50 s | 2–3 támadás/s alatt, gombnyomkodás ellen |
| Hitbox aktív ideje | 0,10–0,15 s (6–9 képkocka 60 FPS-en) | rövid, pozicionálást igényel |
| Kitérési távolság / idő | 48–64 px / 0,18–0,25 s | 1,5–2 tile, gyors, de követhető |
| Kitérési i-frame | 0,15–0,25 s | ≤ a kitérés ideje; a boss aktív hitboxánál ne legyen rövidebb |
| Kitérési cooldown | 0,8–1,2 s | nem lehet folyamatosan kitérni |
| Hátralökés | 8–16 px | látható, de nem dobja ki a hitboxból a következő ütésre |
| Sérülési villanás | 0,10–0,20 s | olvasható visszajelzés |
| Ellenfél támadás-előjelzés | ≥ 0,3 s (alap), ≥ 0,5 s (boss) | reakcióidő + kitérés |
| Boss harc időtartama | **60–120 s** | a feladat elvárása; ≥ 2 minta legalább kétszer előfordul |
| Újraéledés ideje | ≤ 3 s a haláltól | büntetés nélküli halál (D-014): ne legyen hosszú várakozás |

## 6. Eszközök

### 6.1 `tools/qa/sprite_metrics.py` (GFX-002 – GFX-008)

```
python3 tools/qa/sprite_metrics.py game/assets/characters/player/player.json   # táblázat
python3 tools/qa/sprite_metrics.py game/assets/characters/player/player.json --json
python3 tools/qa/sprite_metrics.py                                              # minden game/assets/characters/*/*.json
```
- Kemény szabály (exit 1): sheet-méret ≠ JSON, hiányzó/olvashatatlan sheet, üres kocka, |talppont − pivot y| > 2 px,
  magasság a kockára érvényes tartományon kívül (lásd a szabályfájlt lent). Figyelmeztetés: középeltérés > 4 px, talpsor-jitter > 1 px, egyéb él-jitter > 3 px.
  A left ↔ right tükrözés csak jelentés. Exit 2: hibás metadata. Ha nincs metadata, exit 0 („nothing to check”).
- **Mérési definíciók:** opaque = alfa > 0. Talppont = a legalsó opaque sor indexe (0-tól); eltérés = ez − pivot y.
  Középeltérés = (bal + jobb + 1) / 2 − pivot x. Ha a talajárnyék a sprite része (ART_BIBLE 5.), a legalsó sor az árnyék alja.
- **Elfogadott metadata (az Art Director végleges sémájához igazítható):** `frame_size` (vagy `frame_width`/`frame_height`),
  `pivot` (`[32,60]` vagy `{x,y}`), `directions` (alapértelmezés: down, left, right, up), `animations` (objektum vagy lista;
  kulcsok: `file`/`sheet`/`path`/`texture`/`image` és `frames`/`frame_count`/`columns`). Útvonal: a JSON-hoz relatív,
  a repó gyökeréhez relatív, vagy `res://`.
- **Magasság-szabályfájl (TASK-M1-Q2):** `tools/qa/sprite_metrics_rules.json` (más fájl: `--rules <útvonal>`). Csak a
  magasság-tartomány konfigurálható; a talppont-, üreskocka- és lapméret-ellenőrzés mindenre kemény marad. Sorrend kockánként:
  explicit kivétel (`exceptions`: `id` + `animation` + `frames` indexlista, helyettesítő karakter nincs) > azonosítónkénti
  felülírás (`ids`) > alapértelmezés (`default`, humanoid 40–56 px). Az azonosító a metadata `id` kulcsa, ennek híján a
  fájlnév (`player.json` → `player`). Felülírás nélküli id-re (pl. a később érkező `npc_*`) az alapértelmezés vonatkozik;
  a `player` álló animációi is ezt kapják, egyetlen kivétele a `death[4]` (fekvés). Minden felülíráshoz és kivételhez kötelező
  a `reason`. A kivételek tartománya a mért min–max ±2 px, az id-felülírásoké az ART_BIBLE 6.5 briefje kis ráhagyással
  (`sporeling` 26–34, `crypt_sporeling` 39–48, `spore_mother` 85–93). A jelentés minden kockánál kiírja az érvényes
  tartományt és a szabály címkéjét (`default`, `id:<id>`, `exc:<id>/<anim>[i,…]`; `--json`: `height_rule`, `height_range`).
  Nem létező animációra/kockára mutató kivétel figyelmeztetést ad. Hibás szabályfájl (szintaxis, ismeretlen kulcs, hiányzó
  `reason`, min > max, átfedő kivétel, hiányzó fájl) → exit 2. Az argumentum nélküli futás csak a
  `game/assets/characters/*/*.json` fájlokat vizsgálja, az effekteket (`game/assets/effects/`) nem.
  Új lénynél vagy pózváltozásnál: `--json` mérés, majd a szabályfájl bővítése indoklással, QA-review-val.

### 6.2 `tools/qa/screenshot_check.py` (RND-006 – RND-010)

```
python3 tools/qa/screenshot_check.py shot_720.png  --scale 2 --expect-size 1280x720  --base-size 640x360
python3 tools/qa/screenshot_check.py shot_1080.png --scale 3 --expect-size 1920x1080 --base-size 640x360
python3 tools/qa/screenshot_check.py shot.png --scale auto            # a legnagyobb átmenő 4/3/2
python3 tools/qa/screenshot_check.py shot.png --scale 2 --offset 43 24 # letterbox eltolás
```
- Minden N×N blokk (az origótól igazítva) egyszínű kell legyen. Kimenet: blokkszám, hibás blokkok, hibaarány, az első 10 hibás
  blokk pixelkoordinátája, színszám. Exit 1, ha a hibaarány > `--max-error-ratio` (alapértelmezés 0). Az egyszínű kép
  figyelmeztetést kap (triviálisan átmenne). Csak veszteségmentes (PNG) képernyőkép használható.
- **Képernyőkép készítése:** headless módban a Compatibility renderer nem renderel; a képernyőképhez ablakos futás kell
  (helyben vagy CI-ben `xvfb-run` + Mesa llvmpipe). Javaslat a Lead Programmernek: egy debug-only `--qa-screenshot <path>` kapcsoló,
  amely N képkocka után `get_viewport().get_texture().get_image().save_png()`-t hív és kilép (a QA nem írja meg, mert fejlesztői kód).

### 6.3 Meglévő automatizált tesztek (GDScript)

| Fájl | Lefedett ID-k |
|---|---|
| `game/tests/unit/test_project_settings.gd` | RND-005, A-001 (motorverzió) |
| `game/tests/unit/test_smoke.gd` | LOC-001 részben (fő jelenet, minden script fordul) |
| `game/tests/unit/test_qa_m1_display_input.gd` | RND-001 – RND-004, INP-001 (+ öntesztje), GFX-010 (+ öntesztje), ARCH 5. (untyped warning) |
| `game/tests/unit/test_e2e_playthrough.gd` + `game/tests/e2e/e2e_bot.gd` | E2E-001 (automatizált rész), LOC-002, BOS-001, BOS-003, BOS-004, ENM-009 |
| `game/tests/unit/test_e2e_death_respawn.gd` | DTH-001 – DTH-006, LOC-004, BOS-006, D-014 |
| `game/tests/unit/test_balance_m1.gd` | BAL-001 – BAL-005, BOS-003 (valódi szimuláció) |
| `tools/qa/balance_sim.py` (+ `tools/qa/tests/test_balance_sim.py`) | BAL-001 – BAL-005 (adatmodell, célérték-összevetés) |
| `game/tests/unit/test_e2e_death_playthrough.gd` | E2E-001 (szándékos halál + újraéledés + győzelem), BOS-006, DTH-001 (pontosan 90 tick), BUG-0001 és BUG-0005 regresszió a valódi játékhurokban |
| `game/tests/unit/test_bugfix_000{1..5}_*.gd` | a BUG-0001 – BUG-0005 regressziós tesztjei (Lead Programmer) |
| `game/tests/unit/test_qa_m1_healing_edges.gd` (QA, TASK-M1-Q6) | D-021 gyógyulás szélső esetei valódi jelenetekkel: regen a valódi spórás leash-e után (+390 tick), újra-aggro megállítja, ölés után az utolsó támadástól +390 tick; Örökmécses 8 irányból (r − 1 / r + 1 px) és minden közeli járható cellán; halott nem gyógyul (mécses, regen); nincs túlgyógyítás; BAL-002 regennel = regen nélkül; boss-harc (bot) alatt a regen-időzítő 0 |
| `game/tests/repro/repro_bug_0007_ground_visuals_below_tilemap.gd` (nem CI) | BUG-0007 (GFX-011, BOS-002 vizuális rész) |
| `tools/qa/run_e2e.sh` (`game/tests/e2e/run_playthrough.gd`) | E2E-001 teljes futás szándékos halállal, determinizmus, hibareprodukciók (`game/tests/repro/`) |

## 7. Jövőbeli tesztek váza

A vázak **nem kerülnek** a `game/tests/unit/` mappába, amíg a tesztelt osztályok nem léteznek (egy nem létező osztályra
hivatkozó teszt parse error miatt az egész futást elbuktatná). Az osztály- és metódusnevek **feltételezések**; a Lead Programmer
végleges API-jához igazítjuk őket.

### 7.1 Tesztelhetőségi elvárások (átadási kérés a Lead Programmernek)
1. **Kézi léptetés:** a mozgás, a harc és az AI logikája hívható legyen `step(delta: float)` jellegű függvénnyel, jelenetfa és
   `Input` nélkül (A-006). Így a teszt determinisztikus, fix 1/60 s lépésközzel fut.
2. **Szándék-objektum:** a bemenet egy egyszerű adat (pl. `move: Vector2`, `attack: bool`, `dodge: bool`), amelyet a teszt állít be.
3. **Adat betöltése útvonalról:** a harcértékek betölthetők legyenek egy teszt-adatfájlból vagy szótárból.
4. **Megfigyelhető állapot:** `hp`, `facing`, `state`, `is_invulnerable()`, `attack_hitbox_active()`, `cooldown_remaining()`; jelek: `damaged`, `died`, `respawned`.
5. **RNG-mag:** az AI véletlenszerű döntései rögzíthető magú `RandomNumberGenerator`-ral.
6. **Képernyőkép-kapcsoló:** lásd 6.2.

### 7.2 Vázak (GDScript, feltételezett API)

```gdscript
# game/tests/unit/test_movement.gd  (MOV-001, MOV-002, MOV-003, MOV-008)
extends "res://tests/framework/test_case.gd"
const Movement := preload("res://scripts/systems/movement.gd")  # feltételezett útvonal
const DT: float = 1.0 / 60.0

func _run(m: Object, dir: Vector2, seconds: float, dt: float = DT) -> void:
	m.set_intent(dir)
	for i: int in int(round(seconds / dt)):
		m.step(dt)

func test_speed_matches_data() -> void:
	var m: Object = Movement.new()
	var speed: float = m.move_speed            # az adatfájlból töltve
	_run(m, Vector2.RIGHT, 1.0)
	assert_true(absf(m.position.x - speed) <= 1.0, "1 s alatt move_speed px")

func test_diagonal_is_normalised() -> void:
	var m: Object = Movement.new()
	_run(m, Vector2(1, -1), 1.0)
	assert_true(m.position.length() <= m.move_speed + 1.0, "nincs sqrt(2)-es gyorsulás")

func test_frame_rate_independent() -> void:
	var results: Array[float] = []
	for hz: int in [30, 60, 144]:
		var m: Object = Movement.new()
		_run(m, Vector2.RIGHT, 1.0, 1.0 / hz)
		results.append(m.position.x)
	assert_true(results.max() - results.min() <= 1.0, "30/60/144 Hz azonos út")
```

```gdscript
# game/tests/unit/test_combat.gd  (CMB-001, CMB-003, CMB-008, DOD-003, DMG-002)
extends "res://tests/framework/test_case.gd"
const Combat := preload("res://scripts/systems/combat.gd")  # feltételezett útvonal

func test_attack_hitbox_in_facing_direction() -> void:
	for dir: Vector2 in [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.UP]:
		var c: Object = Combat.new()
		c.facing = dir
		c.request_attack()
		c.step(1.0 / 60.0)
		assert_true(c.hitbox_center().normalized().is_equal_approx(dir), "hitbox %s irányban" % dir)

func test_attack_cooldown_boundary() -> void:
	var c: Object = Combat.new()
	c.request_attack()
	var steps: int = int(ceil(c.attack_cooldown * 60.0))
	for i: int in steps - 1:
		c.step(1.0 / 60.0)
	assert_false(c.request_attack(), "cooldown előtt elutasítva")
	c.step(1.0 / 60.0)
	assert_true(c.request_attack(), "cooldown után elfogadva")

func test_dodge_iframes_block_damage() -> void:
	var c: Object = Combat.new()
	var hp: int = c.hp
	c.request_dodge(Vector2.RIGHT)
	c.step(1.0 / 60.0)
	c.apply_hit(10)
	assert_eq(c.hp, hp, "i-frame alatt nincs sebzés")

func test_death_emitted_once() -> void:
	var c: Object = Combat.new()
	var count: Array[int] = [0]
	c.died.connect(func() -> void: count[0] += 1)
	c.apply_hit(c.hp + 100)
	c.apply_hit(10)
	assert_eq(count[0], 1, "died pontosan egyszer")
	assert_eq(c.hp, 0, "HP nem negatív")
```

```gdscript
# game/tests/unit/test_respawn.gd  (DTH-001 – DTH-003)
# A játékosállapot (HP, leltár, XP) pillanatképe halál előtt és után: a leltár és az XP azonos,
# a HP teljes, a pozíció a város újraéledési pontja (a pont az adatfájlból/jelenetből).
```

### 7.3 Balansz-szimuláció (`tools/qa/combat_sim.py`, tervezett)
Az adatfájl (`game/data/…`) megérkezése után: TTK, DPS, túlélés és bossidő számítása a cooldownok, az aktív hitbox-ablak és
a kitérési arány figyelembevételével; kimenet táblázat + `--json`, exit 1, ha egy érték az 5. pont tartományán kívül van
(kapcsolóval csak jelentés). Unit teszt futásidőben generált adatokkal, a `tools/qa/tests/` mappában.

## 8. Futtatás és CI

| Parancs | Mit fed |
|---|---|
| `bash tools/ci/run_all_checks.sh` | stúdió, eszköztesztek, asset- és adatvalidálás, Godot-tesztek |
| `python3 -m unittest discover -s tools/qa/tests` | a QA-eszközök unit tesztjei (a `run_all_checks.sh` futtatja) |
| `python3 tools/qa/sprite_metrics.py` | minden karakter metadata (GFX-002 – GFX-008) (a `run_all_checks.sh` futtatja, szabályfájl: `tools/qa/sprite_metrics_rules.json`) |

**Javaslat (Lead Programmer, `tools/ci/run_all_checks.sh`):**
```bash
run "QA tool unit tests" python3 -m unittest discover -s tools/qa/tests -q
run "Sprite metrics"     python3 tools/qa/sprite_metrics.py
```
A `sprite_metrics.py` metadata nélkül exit 0-val tér vissza, így a bekötés az assetek megérkezése előtt is zöld.

## 9. Kockázatok és nyitott kérdések

| # | Téma | Hatás | Javaslat |
|---|---|---|---|
| R-1 | A pivot (32,60) értelmezése: a talp a 60. sor (opaque) vagy a 60. sor fölött (59. az utolsó opaque)? | GFX-004 ± 1 px | Az eszköz a legalsó opaque sort veti össze 60-nal, ±2 px tűréssel; mindkét értelmezés átmegy. Az AD rögzítse az ART_BIBLE-ben. |
| R-2 | Talajárnyék a sprite része vagy külön réteg (ART_BIBLE 5.) | magasság- és talpmérés | Ha a sprite része, a magasság az árnyékot is tartalmazza; az AD jelezze a metadata JSON-ban (pl. `"shadow_in_sprite": true`). |
| R-3 | A képernyőképekhez ablakos renderelés kell; a CI headless | RND-006 – RND-010 csak helyben | xvfb + llvmpipe a CI-ben, vagy helyi futtatás és a képek csatolása a jelentéshez. |
| R-4 | Nem 16:9-es vagy nem egész szorzós ablak (pl. 1366×768) | letterbox, `aspect` beállítás nincs rögzítve | LP rögzítse a `display/window/stretch/aspect` értékét (javaslat: `keep`). |
| R-5 | A Godot import a CI-ben `.import`/`.uid` fájlokat hozhat létre a `game/assets/` alatt | a QA változásaudit fejlesztői mappában lévő fájlt jelezhet | Az AD commitolja a `.import` fájlokat az assetekkel együtt. |
| R-6 | A mozgás/harc API még nem ismert | a 7.2 vázak módosulnak | 7.1 tesztelhetőségi elvárások átadása az LP-nek. |
