# M1 – Grafikai és technikai vertical slice: fejlesztési beszámoló

> **Címzett:** Creative Director · **Készítette:** Technical Writer (TASK-M1-T1) · **Dátum:** 2026-11-29
> **Állapot:** a `4bba546` commitig (munkaág `ccr-83025543-yol91q`). A végső CI-eredményt lásd a koordinátori beszámolóban.
> **Források:** `git log`, `docs/qa/reports/2026-11-29-m1-e2e.md` (a továbbiakban: QA-jelentés), `docs/qa/bugs/`,
> `docs/ARCHITECTURE.md` 9. pont, `docs/ART_BIBLE.md` 6–9. pont, `docs/WORLD.md`, a koordinátor átadási összefoglalói.

## 1. Összefoglaló

- **A vertical slice elejétől a végéig játszható:** Lámpásvölgy (város) → Suttogó Rengeteg (erdő) → Spórakripta (dungeon) →
  Micéliumszentély (Spóraanya, boss) → győzelmi portál → vissza a városba. Egy csak bemenetet használó bot 71,6 s játékidő alatt
  végigjátssza, determinisztikusan (x8, x16, x32 gyorsításon tick-azonos eredmény). Szándékos halállal is végigmegy: az újraéledés
  pontosan 90 tick (1,5 s) után történik a városban, büntetés nélkül (D-014).
- **Minden M1-rendszer elkészült:** 4 irányú mozgás, valós idejű akcióharc (D-013: irányított támadás külön hitboxszal, kitérés
  i-frame-mel, cooldownok, sebzésszámok), ellenség-AI (2 lénytípus), boss 2 támadási mintával, 4 adatvezérelt helyszín ASCII-térképekből,
  3 NPC párbeszéddel, halál és újraéledés, HUD.
- **A grafika teljes egészében saját, determinisztikus generátorokból készül**, és minden asset átmegy a validátoron (rács, bináris alfa,
  paletta). A játék cellára pontosan ugyanazt a tile-t teszi le, mint az Art Director referenciaképe (automatizált teszt).
- **Pixel-perfect megjelenítés igazolva:** 8 jelenet × 2 felbontás (1280×720 és 1920×1080) = 16 képernyőkép, mindegyiken 0 nem egyszínű blokk.
- **Tesztek:** `run_all_checks.sh` → `ALL CHECKS PASSED`, ebből 218/218 Godot-teszt (a BUG-0006 javítása után); `run_e2e.sh` → `ALL PLAYTHROUGHS PASSED`.
- **Hibák:** a QA 6 hibajegyet nyitott, ebből 5 javítva és QA által lezárva. A **BUG-0006 (S3)** javítva (`7096c1a`,
  TASK-M1-P6; a QA reprója `FIXED`), a QA független ellenőrzése és a jegy lezárása még hátravan. Nyitott S1/S2 hiba nincs.
- **QA-javaslat az M1 lezárására: jelenleg NEM elfogadható.** Nem hiba miatt, hanem mert (1) a boss-harc és a spórás balansza a
  céltartományon kívül van, ehhez CD-döntés kell, és (2) a manuális P1-ellenőrzések (emberi végigjátszási jegyzőkönyv, GFX-011, ANI-007)
  hiányoznak. Részletek: 9. és 10. pont.
- **Az agentek együttműködése működik:** öt agent és a koordinátor, legalább négy párhuzamos munkaszakasz, írásos interfész-szerződés,
  izolált worktree-k és integrációs kapu. Egy integrációs hibát a koordinátor talált meg és javított (7. pont).

## 2. Mi készült el – rendszerenként

Technikai részletek: `docs/ARCHITECTURE.md` 9. pont. Játéktervezői leírások: [`docs/systems/`](../../systems/).

| Rendszer | Mi készült el | Hangolás (adatfájl) | Commit |
|---|---|---|---|
| **Mozgás** | 4 irány, átló nélkül; a legutóbb lenyomott irány nyer; 120 px/s (60 Hz-en pontosan 2 px/tick); 14×8 px-es lábütköző; pixel-perfect kamera (a sprite és a kamera ugyanarra az egész pixelre kerekít) | `game/data/player.json` → `move_speed` | `a2a66b1` |
| **Harc** | Irányított normál támadás (10 sebzés, 0,1 s felkészülés, 0,12 s aktív hitbox, 0,35 s cooldown), külön hitbox és hurtbox, kitérés (0,25 s, i-frame a teljes idő alatt, 0,8 s cooldown), sérülés: fehér villanás, hátralökés, sebzésszám, 0,4 s sérthetetlenség | `player.json` → `attack`, `dodge`, `hurt` | `ddee308` |
| **Ellenség-AI** | Járőrözés a spawn körül → üldözés → telegraph (windup) → támadás → visszaállás; visszatérés a spawnhoz (leash). Spórás: öklelés. Kriptaspórás (elit): öklelés + roham, utána 1,0 s kábulás (ütési ablak) | `game/data/world/creatures.json` | `ddee308` |
| **Boss (Spóraanya)** | Alvó állapot → az arénába lépve felébred. 2 minta: Kalapcsapás (64 px-es kör, 1,0 s telegraph talajgyűrűvel) közelről, Spóra-sortűz (3 lövedék, 30°-os legyező) távolról. Halálakor aktiválódik a győzelmi portál | `creatures.json` → `spore_mother` | `ddee308`, `409429c` |
| **Világ, helyszínek** | 4 helyszín futásidőben épül az ASCII-térképekből (`TileMapLayer`, ütközés a nem járható cellákon), helyszínváltás a kijárat-zónákon, lények spawnja jelölők szerint | `game/data/world/locations.json`, `legend.json`, `maps/*.txt` | `be56f0d`, `409429c`, `ef8eb0a` |
| **NPC, párbeszéd** | 3 NPC Lámpásvölgyben (Edra, Halvard, Liss), `E` gombra soronként léptetett párbeszéd; párbeszéd alatt a játékos nem mozog | `game/data/world/npcs.json` | `be56f0d`, `409429c` |
| **Halál, újraéledés** | Halál után 1,5 s (90 tick) → Lámpásvölgy, az Örökmécses előtti `P` pont, teljes HP. Nincs tárgy- vagy XP-veszteség (D-014). A legyőzött boss és az aktív portál megmarad; az élő boss teljes HP-val visszaáll | `GameFlow` (`RESPAWN_DELAY`), `locations.json` → `respawn_point` | `409429c`, `9d59589` |
| **HUD** | Játékos HP-sáv bal felül, boss HP-sáv és név alul középen (csak boss-harcban), emelkedő sebzésszámok, „Győzelem!” felirat a képernyő felső harmadában; minden egész pixelen, élsimítás nélkül | – | `ddee308`, `9d59589` |

### 2.1 Grafika

Minden asset az alappalettából (`art/palettes/studio_base.hex`, 71 szín) készül; a mikológiai lények és a spóragömb az `ext_mycelium`
kiegészítő palettát is használják (11 szín, D-016 szerint). Részletek: `docs/ART_BIBLE.md` 6–7. és 9. pont.

| Csoport | Assetek | Commit |
|---|---|---|
| **Játékos** (64×64, pivot 32,60, 4 irány) | `idle` 4, `walk` 6, `attack` 4, `dodge` 4, `hurt` 2, `death` 5 kocka. A figura 49 px magas, nem chibi arányú | `c582263`, `fd64b4c` |
| **Lények** | Spórás (64×64, 6 animáció, 4 irány), Kriptaspórás (64×64, 9 animáció, 4 irány), Spóraanya (128×128, 8 animáció, csak `down`; **a vászonméret CD-jóváhagyásra vár**) | `fd64b4c` |
| **Effektek** | Kardív (`slash`, 64×64, 4 irány × 4 kocka, a karaktervásznon kívül, külön effektként), spóragömb (`spore_orb`, 16×16, 4 kocka) | `fd64b4c` |
| **Tilesetek** (32×32) | `village`, `forest`, `crypt`, `crypt_sanctum`; 9-slice szomszédszabály kiterjesztett kulcsokkal és variánsokkal | `e603a72` |
| **Propok** | Örökmécses (64×64 + 4 kockás láng-animáció), győzelmi portál (inaktív/aktív, 2 × 32×32) | `e603a72` |
| **NPC-k** | Edra, Halvard, Liss (64×64, `idle` 2 kocka, `down`) | `e603a72` |

Áttekintő lapok a CD-nek (nem játékassetek): `art/review/player_proto_review.png`, `combat_player_review.png`, `creatures_review.png`,
`environment_review.png`, `npcs_review.png`.

## 3. A vertical slice elfogadási kritériumai (ROADMAP M1)

Jelölések: ✅ teljesült (ellenőrzött) · 🔄 elkészült, de ellenőrzés vagy döntés hiányzik · ⏳ nincs meg.

| # | Kritérium | Állapot | Bizonyíték / megjegyzés |
|---|---|---|---|
| M1.A1–A2, A4 | CD-döntések: harcmodell, felbontás, renderelő, halálbüntetés, paletta | ✅ | D-013 – D-016, A-008, A-009 (`6fe7f80`) |
| M1.A5 | QA shell-korlátozás (4 réteg), biztonságos `settings.json` | ✅ | `6fe7f80`, AGENT_RULES 2.1 |
| M1.A3 | A helyszínek nevei és leírása | 🔄 | A World Designer javaslata kész (`be56f0d`, `docs/world/`), a CD-döntés hiányzik |
| M1.B1 | 64×64-es prototípus-karakter, `idle` + `walk`, 4 irány, validátoron átmegy | ✅ | `c582263`; `validate_assets.py` és `sprite_metrics.py` OK |
| M1.B2 | A 64×64-es vászon CD-validálása (D-007) | ⏳ | Döntésre vár (10. pont, 1.) |
| M1.B3 | Játszható karakter: 4 irányú mozgás, irányhelyes animáció, pixel-perfect | 🔄 | Mozgás és pixel-perfect megjelenítés igazolva (MOV-001–006, 16/16 képernyőkép). Az animációváltás csak részben tesztelt (ANI-001–004 részben), a manuális ANI-007 hiányzik |
| M1.B4 | Automatizált mozgásteszt (sebesség, irány, ütközés) | ✅ | Unit tesztek + a bot ≈ 4300 tick a 4 valódi térképen elakadás nélkül; MOV-008 (képfrissítés-függetlenség) nincs külön tesztelve |
| M1.C1 | Támadás külön hitboxszal, kitérés, cooldown, sebzés és visszajelzés, HP, halál, újraéledés a városban, adatvezérelten | ✅ | `ddee308`, `9d59589`; CMB 8/8, DMG 5/5, DTH 3/3 P1 átment; DOD 3 átment, 1 részben, 1 nincs (DOD-006: kitérés falnak) |
| M1.C2 | 1–2 alap ellenség AI-val (járőrözés, üldözés, támadás) | ✅ | Spórás, Kriptaspórás; ENM-001–006 átment |
| M1.C3 | Harcanimációk (`attack`, `hurt`, `death`) | ✅ | `fd64b4c`; validátor és `sprite_metrics.py` OK. Az Art Bible szerinti manuális ellenőrzés: M1.E2 |
| M1.C4 | Harc-unit tesztek és balansz-szimuláció (TTK) | ✅ | `balance_sim.py`, `test_balance_m1.gd`. A szimuláció kész; az eredmény két ponton a célon kívül van → döntés (10. pont, 7.) |
| M1.D1 | Tilesetek: város, erdő, dungeon (32×32, moduláris) | ✅ | `e603a72` (+ `crypt_sanctum`); cellapontos egyezés a referenciával (`test_tileset_reference.gd`) |
| M1.D2 | Kisváros: 2–3 NPC, újraéledési pont | ✅ | 3 NPC, Örökmécses; DTH-001: újraéledés a `P`-n |
| M1.D3 | Erdő: alap ellenségek | ✅ | 8 spórás (4 csoport); E2E-ben 3 legyőzve az útvonalon |
| M1.D4 | Dungeon: szűk terek, erősebb ellenségek | ✅ | 2 tile széles folyosók, 8 spórás + 4 kriptaspórás |
| M1.D5 | Boss: ≥ 2 támadási minta, győzelmi állapot | ✅ | BOS-001, 003, 004, 006 átment; a harc hossza a célon kívül (BAL-003, döntés) |
| M1.D6 | Helyszínváltás (város ↔ erdő ↔ dungeon) | ✅ | LOC-001–007 átment. Szélsőeset: BUG-0006 (S3) javítva (`7096c1a`), QA-lezárásra vár |
| M1.E1 | Teljes végigjátszás hibajegy-mentesen (nincs nyitott S1/S2) | ✅ | Automatizált E2E kétszer egymás után PASS, S1: 0, S2: 0. Az emberi jegyzőkönyv hiányzik (10. pont, 9.) |
| M1.E2 | Grafikai ellenőrzés az Art Bible alapján | ⏳ | GFX-011 (manuális, QA + Art Director) nincs elvégezve |
| M1.E3 | Rendszerleírások és utólagos értékelés | ✅ | `docs/systems/` (4 leírás) és ez a beszámoló (7–9. pont) – TASK-M1-T1 |
| M1.E4 | Megjelenítés 1280×720 és 1920×1080 felbontáson | ✅ | 16/16 kép, 0 hibás blokk (`screenshot_check.py`) |
| M1.E5 | Játszható prototípus, képernyőképek, teszteredmények, beszámoló | ✅ | Ez a dokumentum. A végső CI-eredményt lásd a koordinátori beszámolóban |
| M1.E6 | CD-elfogadás | ⏳ | A 10. pont döntései után |

## 4. Képernyőképek

Készítés: `bash tools/ci/capture_m1_screens.sh <célmappa>` – a valódi játékot Xvfb alatt (szoftveres OpenGL, Compatibility renderelő)
szkriptelt bemenettel futtatja, és minden ablakképet a `tools/qa/screenshot_check.py`-jal ellenőriz. A képek a `9d59589` javítás után
újra lettek felvéve (`9b10514`). Az alábbiak az 1280×720-as (2×) változatok; a 1920×1080-as (3×) párjuk ugyanilyen néven,
`1920x1080_` előtaggal a [`screenshots/`](screenshots/) mappában van.

| | |
|---|---|
| ![Lámpásvölgy](screenshots/1280x720_01_lantern_hollow.png) **1. Lámpásvölgy** – az Örökmécses, Edra és Halvard, HP-sáv bal felül. [1080p](screenshots/1920x1080_01_lantern_hollow.png) | ![Párbeszéd](screenshots/1280x720_02_lantern_hollow_dialogue.png) **2. Párbeszéd** Edrával. [1080p](screenshots/1920x1080_02_lantern_hollow_dialogue.png) |
| ![Suttogó Rengeteg](screenshots/1280x720_03_whispering_wilds.png) **3. Suttogó Rengeteg** – erdei tileset. [1080p](screenshots/1920x1080_03_whispering_wilds.png) | ![Harc](screenshots/1280x720_04_combat_attack.png) **4. Harc** – támadás kardívvel, sebzésszám, spórások. [1080p](screenshots/1920x1080_04_combat_attack.png) |
| ![Spórakripta](screenshots/1280x720_05_spore_crypt.png) **5. Spórakripta** – szűk folyosók. [1080p](screenshots/1920x1080_05_spore_crypt.png) | ![Boss-aréna](screenshots/1280x720_06_boss_arena.png) **6. Boss-aréna** – a Spóraanya, boss HP-sáv alul. [1080p](screenshots/1920x1080_06_boss_arena.png) |
| ![Győzelmi portál](screenshots/1280x720_07_victory_portal.png) **7. Győzelmi portál** (aktív lámpásoltár). [1080p](screenshots/1920x1080_07_victory_portal.png) | ![Győzelem](screenshots/1280x720_08_victory_screen.png) **8. Győzelem** – vissza Lámpásvölgyben, felirat a felső harmadban. [1080p](screenshots/1920x1080_08_victory_screen.png) |

**Pixel-perfect ellenőrzés:** mind a 16 képen `non-uniform blocks: 0/230400` (2×2-es blokkok 1280×720-on, 3×3-asak 1920×1080-on),
vagyis minden belső pixel pontosan egész szorzóval, élsimítás nélkül jelenik meg (D-015).

## 5. Teszteredmények

| Parancs | Eredmény | Forrás |
|---|---|---|
| `bash tools/ci/run_all_checks.sh` | `ALL CHECKS PASSED`: stúdióellenőrzés, 33 eszközteszt, 55 QA-eszközteszt, asset- és adatvalidálás, `sprite_metrics.py` (minden karakterre 0 hiba, csak figyelmeztetések), **218/218 Godot-teszt** (2452 assertion) a `bca227b`-n (koordinátor); előtte 212/212 a `4bba546`-on | QA-jelentés 10.1; koordinátori újrafuttatás |
| `bash tools/qa/run_e2e.sh` | `E2E: ALL PLAYTHROUGHS PASSED` (2 normál + 1 halálos végigjátszás + hibareprodukciók), kétszer egymás után | QA-jelentés 10.1 |
| Normál végigjátszás | 71,55 s játékidő (4293 tick), 0 kapott sebzés, 7 lény + boss, tick-azonos x16/x32-n | QA-jelentés 3.1 |
| Halálos végigjátszás | 138,03 s, 1 halál, újraéledés pontosan **90 tick**, győzelem; a CI-ben is fut (`test_e2e_death_playthrough.gd`) | QA-jelentés 10.1, 10.3 |
| `python3 tools/qa/screenshot_check.py` (16 kép) | 16/16: 0 hibás blokk | QA-jelentés 10.1 |
| `python3 tools/qa/balance_sim.py` | Spórás TTK 3 találat ✅, Kriptaspórás 7 ✅; spórás passzív túlélés **13** találat ❌ (cél 6–10); boss-harc **22,7 s** optimális / **37,9 s** átlagos ❌ (cél 60–120 s) | QA-jelentés 5., 10.1 |

A Godot-tesztek száma az M1 alatt: 7 (M0) → 178 (TASK-M1-Q3) → 212 (TASK-M1-Q4). A tesztterv 106 esetéből a 79 P1-esetből 59 átment,
2 lefutott CD által még el nem fogadott eltéréssel, 14 részben, 4 nincs lefedve (QA-jelentés 11.3).

**CI (GitHub Actions):** M0: [#1](https://github.com/gf-dipper/pixelmmorpg/actions/runs/46209560551) success. Az M1 alatt
a #8–#10 futás elbukott: a `sprite_metrics.py` magasságszabálya álló humanoidra volt hangolva, és a lényeken, valamint a fekvő
halálpózon jelzett. A QA ezt adatvezérelt szabályfájllal javította (TASK-M1-Q2). Azóta **a #11–#18 futás mind success**;
a #18 ennek a beszámolónak az első változata ([run](https://github.com/gf-dipper/pixelmmorpg/actions/runs/46269825492)).
A BUG-0006 javítása utáni futásokat lásd a koordinátori beszámolóban.

## 6. Hibák és javításuk

| Jegy | Súly | Tünet | Javítás | Állapot |
|---|---|---|---|---|
| Integráció (koordinátor) | – | A `GameFlow` a HUD-ot a Player jelenetfába kerülése előtt kötötte → `SCRIPT ERROR` induláskor | Lusta modell-inicializálás a Playerben + regressziós teszt (`test_integration_player_hud.gd`), `92fa2e7` | Javítva |
| CI #8–#10 | – | A `sprite_metrics.py` humanoid magasságszabálya elbuktatta a lényeket és a fekvő halálpózt | Adatvezérelt magasságszabályok (alapértelmezés, azonosítónként, kockánkénti kivétel), `d01f664` | Javítva |
| [BUG-0001](../../qa/bugs/BUG-0001-hud-boss-bar-stale-after-death.md) | S2 | A boss HP-sávja halál/kilépés után beragadt, újabb harcnál `SCRIPT ERROR` | `9d59589` | Lezárva (QA) |
| [BUG-0002](../../qa/bugs/BUG-0002-knockback-pushes-player-through-exit.md) | S3 | A hátralökés a kijárat-zónába tolta a játékost → akaratlan helyszínváltás | Helyszínváltás csak szándékos mozgásra, `9d59589` | Lezárva (QA) |
| [BUG-0003](../../qa/bugs/BUG-0003-gameflow-overrides-external-input.md) | S4 | Újraéledés és párbeszéd vége felülírta a külső vezérlést | `9d59589` | Lezárva (QA) |
| [BUG-0004](../../qa/bugs/BUG-0004-tileset-extension-keys-warnings.md) | S4 | A motor nem ismerte az Art Bible kiterjesztett 9-slice kulcsait | `ef8eb0a` (TASK-M1-P4) | Lezárva (QA) |
| [BUG-0005](../../qa/bugs/BUG-0005-respawn-timer-not-tick-based.md) | S4 | Az újraéledési idő képkocka-alapú volt (83–90 tick) | Tickalapú időzítés (pontosan 90 tick), `9d59589` | Lezárva (QA) |
| [BUG-0006](../../qa/bugs/BUG-0006-knocked-into-exit-zone-any-step-leaves.md) | S3 | A zónába lökött játékos bármely irányú első lépése helyszínt vált | Javaslat: csak a kijárat felé tett lépés váltson | **Nyitott – javítás folyamatban** (Lead Programmer, TASK-M1-P6) |

Minden javított hibához regressziós teszt tartozik (`test_bugfix_0001…0005_*.gd`, 17 teszt). A QA mutációs ellenőrzéssel igazolta,
hogy ezek a javítás előtti kódon elbuknak (QA-jelentés 10.1/5).

## 7. Az agentek együttműködése

Az M1 egyik kimondott célja az volt, hogy bizonyítsuk: az AI-stúdió agentjei párhuzamosan, egymás munkáját nem felülírva tudnak
dolgozni, és az eredmény integrálható. Az alábbi idővonal a commitok időbélyegéből készült (2026-11-29, UTC). Az időpont az integrálás (commit) ideje, nem a munka kezdete. Az 1. és a 2. szakasz párhuzamosságát a
koordinátor átadásai és az interfész-szerződés igazolják; a 3. szakaszét a commitidőkből következtettem [ellenőrizendő].

| Szakasz | Idő | Ki | Mit | Commit |
|---|---|---|---|---|
| Előkészítés | 11:36 | Koordinátor | CD-döntések rögzítése, QA-korlátozás 4 rétegben, `settings.json` | `6fe7f80` |
| **1. párhuzamos szakasz** (4 agent) | 11:47–11:55 | World Designer | 4 helyszín, ASCII-térképek, lények, NPC-k | `be56f0d` |
| | | QA Engineer | M1 tesztterv (106 eset), `sprite_metrics.py`, `screenshot_check.py` | `4429f61` |
| | | Lead Programmer (TASK-M1-P1) | 4 irányú mozgás, Player, sprite-betöltő, tesztszoba | `a2a66b1` |
| | | Art Director (M1.B1) | 64×64-es játékosprototípus, `idle` + `walk` | `c582263`, `7608a95` |
| Szerződés | 11:57–11:58 | Koordinátor | Interfész-szerződés a következő szakaszhoz (`docs/specs/M1_INTERFACES.md`), QA-eszközök a CI-ben | `06589a9`, `f924b9c` |
| **2. párhuzamos szakasz** (4 munkafolyam, a szerződés „3. fázisa”) | 12:17–12:27 | Lead Programmer – LP-W (TASK-M1-P3) | Pályaépítés, átjárók, spawn, NPC, játékfolyam | `409429c` |
| | | Art Director – ART-C | Harcanimációk, effektek, lények, boss | `fd64b4c` |
| | | Lead Programmer – LP-C (TASK-M1-P2) | Harc, AI, boss, HUD | `ddee308` |
| | | Art Director – ART-E | Tilesetek, propok, NPC-k | `e603a72` |
| Integráció | 12:27 | Koordinátor | Integrációs hiba javítása (lásd lent) | `92fa2e7` |
| **3. párhuzamos szakasz** | 12:30–12:42 | QA (TASK-M1-Q2) | Adatvezérelt magasságszabályok (a CI #8–#10 javítása) | `d01f664` |
| | | Lead Programmer (TASK-M1-P4) | Tile-kirakás a referenciával cellapontosan | `ef8eb0a` |
| | | Koordinátor | Reprodukálható képernyőkép-felvétel | `b12ce87` |
| QA-kör | 13:14 | QA (TASK-M1-Q3) | E2E-bot, halál/újraéledés-tesztek, balanszelemzés, 5 hibajegy | `0453f96` |
| Javítás | 13:23–13:27 | Lead Programmer (TASK-M1-P5), koordinátor | BUG-0001–0005 javítása, képernyőképek újrafelvétele | `9d59589`, `4796b00`, `9b10514` |
| Utóellenőrzés | 13:44 | QA (TASK-M1-Q4) | Független ellenőrzés, mutációs teszt, BUG-0006, kilépési döntés | `4bba546` |
| **4. párhuzamos szakasz** | kész | Technical Writer (TASK-M1-T1) és Lead Programmer (TASK-M1-P6) | Dokumentáció lezárása, ill. a BUG-0006 javítása | ez a commit, ill. [ellenőrizendő] |

**Ami bevált:**
- **Írásos interfész-szerződés** (`M1_INTERFACES.md`): fájltulajdon, sprite- és tileset-konvenció, harc ↔ világ API. Négy munkafolyam
  dolgozott egyszerre úgy, hogy egymás fájljaihoz nem nyúltak; az egyetlen integrációs hiba egy időzítési feltevésből adódott, nem fájlütközésből.
- **Hiányzó asset nem blokkol:** a motor placeholdert mutat (kódból rajzolt sprite, palettás tile), így a programozók az art előtt is dolgozhattak.
- **Duck-typing a határokon:** a világ (LP-W) `has_method`/`has_signal` alapján hívja a harcot (LP-C), ezért harc nélkül is futott és tesztelhető volt.
- **Referencia-implementáció + fixtúra:** az Art Director kirakási szabályát (Python) a játék (GDScript) cellára pontosan követi, és ezt teszt őrzi.
- **QA-kapu:** a QA négy integrálása (`4429f61`, `d01f664`, `0453f96`, `4bba546`) mind a `qa_integration_gate.py`-n ment át
  (8 + 4 + 26 + 15 engedélyezett fájl, 0 elutasítva).
- **Független QA-ellenőrzés:** a QA a javítások után mutációs teszttel igazolta, hogy a regressziós tesztek a régi kódon elbuknak.

**Integrációs tanulságok:**
1. **Életciklus-feltevés a határon:** a `GameFlow` (LP-W) a HUD-ot (LP-C) a Player `add_child` előtt kötötte, a Player harcmodellje viszont
   csak a `_ready()`-ben jött létre → `SCRIPT ERROR`. A koordinátor az integráláskor találta meg; javítás: lusta inicializálás és
   regressziós teszt (`92fa2e7`). Tanulság: a szerződésben rögzíteni kell, hogy az API a jelenetfába kerülés előtt is hívható-e.
2. **QA-izoláció:** az első QA-futásnál az agent frontmatterében megadott `isolation: worktree` nem érvényesült, a QA a fő checkoutban futott.
   Csak engedélyezett fájlokat írt, és az integrációs kapu ezt ellenőrizte (8 engedélyezett, 0 elutasított). Azóta a koordinátor a QA-t
   mindig explicit worktree-vel indítja (`CLAUDE.md`, `4429f61`).
3. **Humanoidra hangolt QA-szabály:** a `sprite_metrics.py` magasságszabálya a lényeken elbukott (CI #8–#10). A szabály adatvezérelt lett;
   tanulság: a QA-eszközök szabályait az asset-típusokhoz kell paraméterezni.
4. **Szerződés és referencia eltérése:** a motor az Art Bible kiterjesztett tileset-kulcsait eleinte nem ismerte (BUG-0004). A megoldás a
   referencia-implementáció bitre azonos átvétele lett, fixtúra-teszttel.

## 8. A grafikai pipeline bizonyítása

| Állítás | Bizonyíték |
|---|---|
| **Reprodukálható:** minden asset forrásból, szkripttel készül | Forrás: `art/source/`; generátorok: `tools/art/build_character.py`, `character_combat.py`, `build_creature.py`, `creature_boss.py`, `build_effects.py`, `build_tilesets.py`, `build_props.py`, `build_npc.py` (ART_BIBLE 6.2, 6.5, 7.5) |
| **Determinisztikus:** ugyanabból a forrásból bájtra azonos PNG | ART_BIBLE 6.2, 6.5, 7.5 (az Art Director átadása szerint) |
| **Validált:** rács, bináris alfa, paletta (alap + mappánkénti kiegészítő) | `tools/art/validate_assets.py` a CI-ben, minden asset OK |
| **Mérhető:** talppont, magasság, üres kocka, lapméret | `tools/qa/sprite_metrics.py` a CI-ben: minden karakterre 0 hiba (a figyelmeztetések a fegyver, a sebességvonalak és a fekvő pózok miatti bbox-ugrások) |
| **Áttekinthető:** CD-review lapok | `art/review/*.png` (5 lap) |
| **Cellapontos tile-egyezés:** a játék ugyanazt rakja ki, mint a referencia-kép | `tools/ci/gen_tileset_fixtures.py` a referencia `render_map`-jéből fixtúrát ír; a `test_tileset_reference.gd` mind a 4 helyszín minden celláját összeveti (ARCHITECTURE 9.6) |
| **Pixel-perfect a képernyőn** | 16/16 képernyőkép, 0 hibás blokk |

## 9. Ismert hiányosságok és kockázatok

- **Balansz a célon kívül** (BAL-002, BAL-003): a boss-harc túl rövid, a spórás túl kíméletes. A hangolás adatmódosítás (World Designer),
  de előbb CD-döntés kell (10. pont, 7.).
- **Manuális ellenőrzések hiányoznak:** emberi végigjátszási jegyzőkönyv (E2E-001/002), Art Bible-ellenőrzőlista (GFX-011, M1.E2),
  animáció-ellenőrzés (ANI-007), a boss-telegraph vizuális felismerhetősége (BOS-002).
- **Nincs gyógyulás:** a HP a helyszínek között megmarad, és csak a halál tölti vissza; így a „meghalok és teljes HP-val újrakezdem” a
  legjobb stratégia (QA-jelentés 6.).
- **BUG-0006 (S3)** javítva (`7096c1a`), a QA reprója `FIXED`. A QA független ellenőrzése és a jegy lezárása hátravan.
- **A bot „tökéletes” játékos** (0 sebzés): az átlagos játékos élményét modell becsli (60 % kihasználtság), nem mérés.
- **A lefedettségi besorolás** a Lead Programmer tesztjeinél név- és tartalomalapú, nem tételes audit (QA-jelentés 12.).
- **CI-idő:** a Godot-tesztek ideje 17,3 s-ról ~52 s-ra nőtt (a 300 s-os korláton belül).
- **Nevek és világ-keret** csak javaslatok; a szövegek cseréje nem érinti az adatszerkezetet (WORLD 2.1).
- **Node 20 elavulás** a GitHub Actionsben (az M0 óta ismert figyelmeztetés), az actionök frissítése később esedékes.

## 10. CD-döntésre váró kérdések

| # | Kérdés | Javaslat (ki javasolja) | Hivatkozás |
|---|---|---|---|
| 1 | **64×64-es karaktervászon** elfogadása (D-007, M1.B2) | Maradjon az alap; a kardív külön effekt-sprite, nem nagyobb vászon (Art Director) | ART_BIBLE 9. „Karakterprototípus-validálás” |
| 2 | **Boss 128×128-as vászna** a D-007 alóli kivételként | Elfogadás (a boss 4×4 tile-os) – jelenleg ideiglenesen használjuk | M1_INTERFACES 2., ART_BIBLE 6.5 |
| 3 | **Billentyűkiosztás**: WASD/nyilak, J/bal egérgomb = támadás, K/Shift = kitérés, E = interakció; a Space szabad | Elfogadás; a Space később kitérés vagy interakció lehet (Lead Programmer) | ARCHITECTURE 7. |
| 4 | **Mozgási sebesség 120 px/s** (a QA célja 80–100 px/s) | 120 px/s marad: 60 Hz-en pontosan 2 px/tick, egyenletes pixellépés (Lead Programmer) | ARCHITECTURE 9.1, QA-jelentés 5.4 |
| 5 | **Nevek és világ-keret**: Aldmor, Mohaszél, a 4 helyszín, a 3 lény és a 3 NPC neve, a „fény kontra micélium” keret | Elfogadás vagy csere (World Designer) | WORLD 2.1, 3–5. |
| 6 | **Győzelmi feltétel**: a boss halála után a lámpásoltár (portál) visszavisz a faluba, „Győzelem!” felirat | Elfogadás az M1-re | WORLD 6., ARCHITECTURE 9.6 |
| 7 | **Boss-balansz és spórás sebzés** (BAL-002/003) | Spóraanya HP 450 → 1000–1100 (vagy 800 HP + 1,4 s cooldown); spórás sebzés 8 → 11–12; vagy az eltérés tudatos elfogadása az M1-re (QA) | QA-jelentés 6., 11.4 |
| 8 | **Gyógyulás az M1-ben** | Az Örökmécses gyógyítson, vagy legyen harcon kívüli regeneráció (QA) | QA-jelentés 6. |
| 9 | **Manuális P1-ellenőrzések** (emberi E2E-jegyzőkönyv, GFX-011, ANI-007) | Elvégzés (a CD vagy a QA + Art Director), vagy CD által elfogadott elhagyás az M1-ben (QA) | QA-jelentés 11.4 |
| 10 | Végleges cím (Q-003) | – | GDD 6. |

A teljes lista a `docs/PROJECT_STATUS.md` „Döntésre vár” szakaszában és a `docs/GDD.md` 6. pontjában is szerepel.

## 11. Javasolt következő lépések

1. **CD-döntések** a 10. pont 1–9. kérdéseiről.
2. **M1 lezárása:** a BUG-0006 QA-ellenőrzése és lezárása; a balansz hangolása (World Designer) és a QA újramérése (`balance_sim.py`,
   `test_balance_m1.gd`), vagy az eltérés elfogadása; a manuális P1-ellenőrzések elvégzése vagy elengedése; a GitHub Actions zöld
   futásának ellenőrzése; CD-elfogadás (M1.E6).
3. **M2 – multiplayer prototípus:** dedikált szerver, 2+ kliens, szinkronizált mozgás és harc. Előtte CD-döntés kell a hálózatról
   (ARCHITECTURE P-003: Godot high-level multiplayer, ENet, headless szerver) és a backendről (P-004). Az M1 erre építhet: a logika a
   bemenettől elválasztott és tickalapú (A-006), a Player külső szándékkal is vezérelhető (`input_enabled = false`, `external_*`), és a teljes
   szimuláció determinisztikus.
