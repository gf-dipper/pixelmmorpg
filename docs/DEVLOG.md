# Fejlesztési napló

> **Tulajdonos:** Technical Writer. A legújabb bejegyzés kerül felülre.
> Formátum: `## YYYY-MM-DD – <cím>`, utána: ki, mit, melyik commitban, milyen ellenőrzéssel.

## 2026-11-30 – D-045: a Unique szellemváltozata, realmenként 1 ház, nincs lakótárs

**Végezte:** Technical Writer (rögzítés és átvezetés a koordinátor felhatalmazásával, a CD 2026-11-30-i szövege alapján; az alap:
`3ad0a0b`; a commit hash-e a git logban).

- **D-045:** (1) Q-017: a házban a Unique **szellemváltozata** állítható ki (statok nélkül, nem használható, nem átadható), a valódi
  tárgy a hordozónál marad, ugyanúgy használható (D-040 változatlan); (2) Q-018: **realmenként (szerverenként) 1 ház**,
  `UNIQUE (realm_id, account_id)`; (3) **nincs lakótárs**: a T7 2.5 javaslata, a TECH 9.8/23. és a „fiókonként egy aktív lakhely” /
  `parked` változat elvetve.
- Javaslat maradt [J]: a szellemváltozat sorsa a Unique visszatérésekor (az egykori hordozó árnyékmásolataként, krónikalappal), az
  egységes elnevezés (szellemváltozat), a TECH 9.2.6 adatvázlata, és a céhház trófeaterme [ellenőrizendő].
- Dokumentáció: `GDD.md` (D-045, a D-044 (7) jelölése, Q-017 – Q-020, változásnapló), `PROJECT_STATUS.md`, `SOCIAL_HOUSING.md`,
  `TECH_ARCHITECTURE.md` 9., `ITEMS_ECONOMY.md`, `UI_UX.md`, `CHARACTER.md` 7.2; minden tervdokumentumbeli módosítás
  „(D-045 szerint frissítve, 2026-11-30)” jelölést kapott.
- Ellenőrzés: `bash tools/ci/run_all_checks.sh`.

## 2026-11-30 – Tervezés: T7 3. változat és D-044 (saját ház), a házak technikai terve, T8 és T9 kész

**Végezte:** World Designer (`SOCIAL_HOUSING.md` 3. változat, `70cb422`), Lead Programmer (`TECH_ARCHITECTURE.md` 9., `50e9869`),
Art Director + Lead Programmer (T8 `UI_UX.md`, `cd50205`), Art Director (T9 `ART_AUDIO.md`, `0246e72`), Technical Writer (rögzítés a koordinátor felhatalmazásával,
a CD 2026-11-30-i szövege alapján; korábbi állapotfrissítések: `3cf545b`, `7623d07`).

- **D-044 – saját ház:** Vándorkamra → Kunyhó → Ház → Udvarház, ingyenes Vándorkamra, **fiókonként 1 ház** (a CD ugyanaznapi
  módosítása a „karakterenként egyetlen főotthon” helyett), méretkategóriák, adósság és tárgyvesztés nélküli fenntartás (elhanyagolt,
  alvó). Különálló instance-ok világbeli kapukkal, kívül látható homlokzattal, névvel és címerrel. Mind a 8 mesterség saját,
  4 állapotú (tétlen, dolgozik, kész, hideg) munkaállomással a Vándorkamrában; a városi műhely azonos alapfunkciót ad; a fejlett műhely
  a fiók mesterfokait követi (legfeljebb 3, D-040). Építkezés: 32 px-es rács, finom eltolás, forgatás és tükrözés, rétegek, festés,
  fény, napszak, kert, sablonok, 50 lépéses visszavonás. Cél: 200 bútor + 5 építőkészlet, előtte 30–40 bútoros mintacsomag (F-003).
  A céhház külön rendszer. **A Unique kiállítása nyitott (Q-017).** A teljes housing-implementáció még nem indul.
- **T7 3. változat (WD):** a dokumentum [D]/[J]/[NY] jelöléssel választja szét a döntést, a javaslatot és a nyitott kérdést; a
  mintacsomag tételes listája (33 bútor és dísz + 8 alapállomás + építőkészlet + Mohaporta-kunyhó + kert), sorrendje és elfogadási
  feltételei (P-1 – P-13); nyitott kérdések: 10/2–10/11.
- **TECH 9. (LP):** a házak technikai terve: instance-életciklus, `house`/`guild_hall` adatmodell, szerveroldali vázlat egy
  tranzakciós mentéssel, állapotok időbélyegből, közös `CraftingService`, a D-040 védelme a fiók egyetlen házával, mintacsomag-mérés
  (V1 – V10), szűk prototípus terve (csak külön CD-jóváhagyással). Core architektúra (A-xxx) nem változik. Kérdések: 9.9.
- **T8 (AD + LP):** UI/UX javaslat (640×360-as „UI = játékpixel”, harci zóna, 8 helyes képességsáv, KB-A kiosztás, saját pixelfont);
  8 CD-kérdés (`UI_UX.md` 10.). **T9 (AD):** PixelLab-pipeline, H-3 stílushorgony, B horgonyos paper doll, hang hibrid modellje,
  költségbecslés (F-001 kész); 8 CD-kérdés (`ART_AUDIO.md` 9.).
- Dokumentáció: `GDD.md` D-044, Q-017 – Q-020, 6.1 TV-010 – TV-012 és F-003, változásnapló; `PROJECT_STATUS.md` „Döntésre vár”
  témánként (korábbi, T7 házak, T7 technika, T8, T9), A-11 – A-14 és a feloldott tételek; `DESIGN_PLAN.md` T7 ✅. A `WORLD.md`
  szójegyzéke (a négy fokozatnév) egyezik a D-044-gyel.
- Ellenőrzés: `python3 tools/ci/check_studio.py`.

## 2026-11-30 – Tervezés: a T4, T5, T6 elfogadása, D-036 – D-043, tesztelésre váró kérdések

**Végezte:** Technical Writer (a koordinátor felhatalmazásával, a CD 2026-11-30-i szövege alapján). Forrás-commitok: `9826e31` (T1),
`96e64ca` (T2), `2dfb252` (T4), `db846bc` (T5), `e99d0f8` (T6). A tervezési fázis korábbi lépései (D-023 – D-035) a `GDD.md`
7. változásnaplójában és a git historyban követhetők.

- A CD átnézte az öt tervdokumentumot és a 34 döntési kérdést; az irány elfogadva. Új döntések: D-036 (8 irányú mozgás és
  karakter végleges célként, a D-008 módosítva, az M3-ban a 4 irányú sprite átmeneti), D-037 (0–70-es Vándorrang statbónusz és
  tartalomzár nélkül), D-038 (fokozatos PvP-bevezetés, aréna-statkiegyenlítés, ≥ 0,45 s PvP-előrejelzés), D-039 (legfeljebb 2
  egyszerre támadó ellenfél, a rajzók kivételével), D-040 (2/3-as mesterfok-korlát, a Unique nem adható át, semleges fizetős
  karakterhely), D-041 (5 régiós indulás, 6–10 fős rugalmas raid + fix 8 fős Krónika-fokozat, „Mélyülő 1–10”), D-042 (tesztelési
  elvek), D-043 (a többi javaslat irányként, nem végleges számként).
- `GDD.md` 6.1: új „Tesztelésre váró kérdések” tábla (TV-001 – TV-009) és függő munkák (F-001 – F-002). A Q-015 tesztelésre vár.
- A tervdokumentumok döntési tábláiba állapotoszlop került; a „Mítikus” név kivezetve; az ismert ellentmondások helyén
  „(D-0xx szerint frissítve, 2026-11-30)” jelölés. A fel nem oldott ellentmondások: `PROJECT_STATUS.md` → „Nyitott
  összehangolási feladatok” (A-1 – A-10).
- Ellenőrzés: `python3 tools/ci/check_studio.py`.


## 2026-11-29 – M1 lezárása: boss-hangolás, gyógyulás, erősebb spórás, BUG-0007

**Végezte:** World Designer (TASK-M1-W3, W4), Lead Programmer (TASK-M1-P8), QA (TASK-M1-Q5, Q6), koordinátor (integrálás, BUG-0007)

- CD-döntések: D-018 (120 px/s), D-019 (nevek és világ-keret elfogadva), D-020 (hosszabb boss-harc), D-021 (gyógyulás –
  a CD felhatalmazásával a koordinátor döntötte el), D-022 (spórás 12 sebzés). A CD többször végigjátszotta a játékot,
  egyszer sem halt meg, a támadások jelzéseit könnyen kiismerhetőnek találta (QA E2E-001 jegyzőkönyv).
- Spóraanya 450 → 1000 HP: a bot 47,5 s alatt győz, az átlagos játékos modellje ~85 s (BAL-003 teljesül, `final`).
- Gyógyulás: harcon kívül 6 s után 2 HP/s; harcnak számít az üldöző/támadó lény és az aktív boss; az Örökmécses 97 px-en
  belül azonnal teljes HP-t ad (zöld „+N”). A QA 10 független szélső esettel igazolta.
- Spórás 8 → 12 sebzés: a passzív játékos 9 találatot bír ki (BAL-002 teljesül, `final`).
- BUG-0007 (QA): a boss-gyűrű, a lény-telegraph és az árnyékok a talaj-réteg alatt voltak. Javítva: a `Ground` és `World`
  réteg z_index −10. A QA reprója FIXED, az xvfb-képen a gyűrű látszik.
- Eredmény: 280/280 Godot-teszt, `run_e2e.sh` ALL PLAYTHROUGHS PASSED, 16+1 pixel-perfect képernyőkép, a böngészős
  változat frissítve. QA-javaslat: **az M1 elfogadható**.

## 2026-11-29 – B+ méretrend (D-017): a környezet a karakterhez igazítva

**Végezte:** World Designer (TASK-M1-W2), Art Director (TASK-M1-A4 tanulmány, TASK-M1-A5), Lead Programmer (TASK-M1-P7), koordinátor (integrálás)

- A CD visszajelzése a böngészős build után: „minden kicsi a karakterhez képest”. A méretarány-tanulmány ezt megerősítette:
  49 px-es karakter mellett 21 px-es ajtó, 26 px-es fal és 31 px-es fa. A CD négy változat közül a **B+**-t választotta (GDD D-017).
- **World Designer:** a Lámpásvölgyben 4 nagyobb épület van, köztük a 9×6-os Gyűlésház (C-méret), az Örökmécses 3×2-es,
  a fák ritkábbak. A Rengeteg 3 öreg fát és egy kriptakaput kapott. A kezdőpont, a kijáratok és a pályaméretek nem változtak.
- **Art Director:** 15 végleges B+ prop (tölgy, fenyő, öreg fa, lámpa, hordó, láda, kő, kripta-elemek, Örökmécses, portál,
  kriptakapu) és egy ház-generátor, amely a térképek blokkjaiból ajtóoszloponként külön ház-spriteot készít.
- **Lead Programmer:** több tile-os, y-sortolt prop-rendszer (`PropDef`, `PropLibrary`, `PropPlacer`). A karakter elmegy
  a lomb és a tető mögött, csak a törzs és a házalap ütközik, hiányzó assetnél arányos placeholder jelenik meg.
- **Integrálás:** ütközés nélkül összefésülve. A házakat és a tileset-fixtúrákat a végleges térképekre generáltam újra.
  Eredmény: 242/242 Godot-teszt, `run_e2e.sh` ALL PLAYTHROUGHS PASSED (a bot az új térképeken is végigér), és 16/16
  pixel-perfect képernyőkép. A böngészős változat ugyanazon a linken frissült (Chromiumban ellenőrizve, konzolhiba nincs).
- Később: a 2 tile magas fal-arc (kripta- és erdőfal) még nem készült el.

## 2026-11-29 – M1: dokumentáció lezárása és fejlesztési beszámoló

**Végezte:** Technical Writer (TASK-M1-T1). Ezzel párhuzamosan: Lead Programmer – BUG-0006 javítása (TASK-M1-P6, `7096c1a` + `bca227b`; a QA reprója `FIXED`, 218/218 Godot-teszt).

- Részletes M1-beszámoló a CD-nek: `docs/reports/M1/M1_REPORT.md` (rendszerek, kritériumok, képernyőképek, tesztek, hibák, együttműködés, döntések).
- Rendszerleírások: `docs/systems/movement.md`, `combat.md`, `world.md`, `pipeline.md`.
- `PROJECT_STATUS.md`, `ROADMAP.md` (M1-kritériumok állapota), `GDD.md` 6. pont (Q-004 – Q-012 nyitott kérdések), `README.md` („Játék futtatása”).
- Ellenőrzés: `bash tools/ci/run_all_checks.sh` → `ALL CHECKS PASSED` (212/212 Godot-teszt).

## 2026-11-29 – M1: QA-utóellenőrzés és kilépési döntés (`4bba546`)

**Végezte:** QA Engineer (TASK-M1-Q4), integrálta a koordinátor (`qa_integration_gate`: 15 engedélyezett, 0 elutasított fájl).

- A BUG-0001 – BUG-0005 javításait függetlenül ellenőrizte, mutációs teszttel is (a javítás előtti `0453f96` fáján a tesztek elbuknak). Mind az 5 jegy lezárva.
- A halálos végigjátszás bekerült a CI-be (`test_e2e_death_playthrough.gd`, 4,6 s); az újraéledés pontosan 90 tick.
- Új hibajegy: **BUG-0006 (S3)** – a kijárat-zónába lökött játékos bármely lépése helyszínt vált.
- M1 kilépési döntés: nincs nyitott S1/S2, a CI zöld, a megjelenítés pixel-perfect, de a balansz (BAL-002/003) CD-döntésre vár, és
  a manuális P1-ellenőrzések hiányoznak → **jelenleg nem elfogadható** (`docs/qa/reports/2026-11-29-m1-e2e.md` 11.).
- Ellenőrzés: `run_all_checks.sh` → `ALL CHECKS PASSED`, 212/212 Godot-teszt (51,6 s); `run_e2e.sh` 2× → `ALL PLAYTHROUGHS PASSED`.

## 2026-11-29 – M1: hibajavítások és új képernyőképek (`9d59589`, `4796b00`, `9b10514`)

**Végezte:** Lead Programmer (TASK-M1-P5); a jegyek állapota és a képernyőképek: koordinátor.

- BUG-0001 (S2): a boss HP-sávja nem ragad be halál vagy kilépés után. BUG-0002 (S3): helyszínváltás csak szándékos mozgásra.
  BUG-0003 (S4): a párbeszéd és az újraéledés nem írja felül a külső vezérlést. BUG-0005 (S4): tickalapú újraéledés (90 tick).
- A „Győzelem!” felirat a képernyő felső harmadába került. Regressziós tesztek: `test_bugfix_*.gd`.
- A 16 képernyőkép újra felvéve a javítás után, mind pixel-perfect.

## 2026-11-29 – M1: végigjátszó bot, balanszelemzés, 5 hibajegy (`0453f96`)

**Végezte:** QA Engineer (TASK-M1-Q3), integrálta a koordinátor (26 engedélyezett, 0 elutasított fájl).

- Csak bemenetet használó E2E-bot: a teljes út 71,6 s játékidő alatt, 0 sebzéssel, különböző gyorsításon tick-azonosan.
- Halál/újraéledés-tesztek (DTH), `tools/qa/balance_sim.py` és valódi szimulációs balansz-teszt.
- Balansz: a TTK a célon belül; a boss-harc túl rövid (~22,7 s optimális / ~37,9 s átlagos vs. 60–120 s), a spórás túl kíméletes (13 találat vs. 6–10).
- Hibajegyek: BUG-0001 (S2), BUG-0002 (S3), BUG-0003 – BUG-0005 (S4).

## 2026-11-29 – M1: képernyőképek, tile-egyezés, sprite-szabályok (`d01f664`, `ef8eb0a`, `b12ce87`)

**Végezte:** QA Engineer (TASK-M1-Q2), Lead Programmer (TASK-M1-P4), koordinátor – párhuzamosan.

- QA: adatvezérelt magasságszabályok a `sprite_metrics.py`-ban (a lényekre és a fekvő pózra), ez javította a GitHub Actions #8–#10 hibáját; utána #11, #12 success.
- Lead Programmer: a tile-kirakás cellára pontosan követi az Art Director referencia-implementációját (kiterjesztett 9-slice kulcsok,
  `connects_with`, variánsok, azonos hash); fixtúra-generátor és cellánkénti teszt mind a 4 helyszínre (BUG-0004 is megoldva).
- Koordinátor: `tools/ci/capture_m1_screens.sh` – 8 jelenet × 2 felbontás, minden kép ellenőrizve (0 hibás blokk).

## 2026-11-29 – M1: harc, AI, boss, helyszínek és környezeti grafika (`409429c` – `e603a72`)

**Végezte:** négy párhuzamos munkafolyam a `docs/specs/M1_INTERFACES.md` szerződése alapján, utána koordinátori integráció.

- Lead Programmer – LP-W (TASK-M1-P3, `409429c`): helyszínek ASCII-térképekből, helyszínváltás, spawn, NPC-párbeszéd, `GameFlow` (halál → újraéledés, boss-aréna, győzelmi portál), fejlesztői kapcsolók.
- Art Director – ART-C (`fd64b4c`): a játékos harcanimációi, kardív és spóragömb effekt, Spórás, Kriptaspórás, Spóraanya (128×128, CD-jóváhagyásra vár), `ext_mycelium` kiegészítő paletta.
- Lead Programmer – LP-C (TASK-M1-P2, `ddee308`): valós idejű harc, ellenség- és boss-AI, HUD, 51 új teszt.
- Art Director – ART-E (`e603a72`): 4 tileset, Örökmécses, győzelmi portál, 3 NPC.
- Koordinátor (`92fa2e7`): integrációs hiba javítása – a `GameFlow` a HUD-ot a Player jelenetfába kerülése előtt kötötte → `SCRIPT ERROR`; lusta modell-inicializálás és regressziós teszt.

## 2026-11-29 – M1: interfész-szerződés és CI-bővítés (`06589a9`, `f924b9c`)

**Végezte:** koordinátor.

- `docs/specs/M1_INTERFACES.md`: fájltulajdon, sprite- és tileset-konvenció, harc ↔ világ API, harcértékek a párhuzamos munkához.
- A QA-eszközök tesztjei és a `sprite_metrics.py` bekerültek a `run_all_checks.sh`-ba.

## 2026-11-29 – M1: 1. párhuzamos szakasz – tervezés és prototípusok

**Végezte:** négy agent párhuzamosan.

- World Designer (`be56f0d`): 4 helyszín pontos méretű ASCII-térképpel, közös jelmagyarázat, lény-, NPC- és helyszínadat, helyszínenkénti leírás (`docs/world/`). A nevek és a világ-keret javaslatok.
- QA Engineer (`4429f61`): M1 tesztterv, `sprite_metrics.py`, `screenshot_check.py` 27 teszttel, 9 Godot-teszt a megjelenítési és bemeneti beállításokra.
  Tanulság: az agent frontmatterében megadott worktree-izoláció nem érvényesült; azóta a koordinátor explicit worktree-vel indítja a QA-t (`CLAUDE.md`). Az integrációs kapu: 8 engedélyezett, 0 elutasított fájl.
- Lead Programmer (TASK-M1-P1, `a2a66b1`): 4 irányú mozgás, Player, sprite-betöltő placeholderrel, fejlesztői tesztszoba, `player.json` (120 px/s).
- Art Director (M1.B1, `c582263`, `7608a95`): 64×64-es játékosprototípus (`idle`, `walk`, 4 irány), determinisztikus generátor, CD-review lap, Godot import-beállítások.

## 2026-11-29 – M1 indítása: CD-döntések, QA-sandbox, biztonságos engedélyek

**Végezte:** koordinátor (`6fe7f80`)

- **M0 CI:** a GitHub Actions [#1](https://github.com/gf-dipper/pixelmmorpg/actions/runs/46209560551) futás **success**. A naplóban
  ellenőrizve: Studio check OK, 19/19 Python-teszt, 7/7 Godot 4.7.2-teszt, `ALL CHECKS PASSED`.
  Két figyelmeztetés volt: a Pillow `getdata` elavult (javítva), és a GitHub Actions jelezte, hogy a Node 20 elavult (az actionök frissítése később esedékes).
- **CD-döntések rögzítve:** valós idejű akcióharc (D-013), halálbüntetés nincs (D-014), 640×360 és Compatibility (D-015),
  71 színű kezdeti paletta kiegészíthetőséggel (D-016).
- **QA-korlátozás a shellre is:** `isolation: worktree`, Bash-hook (`qa_bash_guard.py`), befejezéskori változásaudit
  (`qa_change_audit.py`) és integrációs kapu (`tools/ci/qa_integration_gate.py`). Valódi git worktree-vel tesztelve.
- **`.claude/settings.json`** a CD kifejezett engedélyével: az ellenőrző parancsok engedélyezve, a force push, a `main` módosítása,
  a `reset --hard`, az ágtörlés és az `rm -rf` tiltva, az `rm`, `rebase`, `merge` és `clean` jóváhagyásköteles.
- **Kiegészítő paletták** (`extra_palettes`, legfeljebb 24 szín, mappánként) a validátorban, tesztekkel.

## 2026-11-29 – M0: Az AI Studio infrastruktúrájának felállítása

**Végezte:** koordinátor (a CD megbízásából, `559b98b`)

- Létrejött az öt subagent (`.claude/agents/`): Art Director, Lead Programmer, World Designer, QA Engineer, Technical Writer.
- A szabályzat (`docs/AGENT_RULES.md`): jogosultsági mátrix, három jóváhagyási szint (High Autonomy), git-szabályok, átadási formátum.
- QA-korlátozás: a szabály mellett a `.claude/hooks/qa_path_guard.py` PreToolUse hook csak a `game/tests/`, `tools/qa/` és `docs/qa/`
  mappák írását engedi a QA agentnek (7 automatizált teszt fedi).
- Közös projektmemória: GDD (a CD alapkoncepciója és 12 pillére rögzítve), ART_BIBLE, WORLD, ARCHITECTURE, PROJECT_STATUS, DEVLOG, ROADMAP,
  valamint feladat- és hibajegy-sablonok.
- Godot 4.7.2 Stable projektváz a `game/` mappában: 640×360-as belső felbontás, egész számú skálázás, nearest szűrő, pixelsnap, Compatibility renderelő.
- Saját, függőség nélküli GDScript tesztkeretrendszer és headless futtató, 7 teszttel (a rögzített motor- és renderelési döntéseket is őrzi).
- Asset pipeline alapja: ideiglenes alappaletta (`art/palettes/studio_base.hex`), validátor (rács, bináris alfa, paletta) és előnézet-generátor.
- Adatvalidátor (`game/data/`) és stúdióellenőrzés (kötelező dokumentumok, agentfájlok).
- Egy belépési pont minden ellenőrzéshez: `tools/ci/run_all_checks.sh`. Ugyanez fut a GitHub Actionsben, a Godot telepítése rögzített SHA-512 hash-sel történik.
- A `.claude/settings.json` engedélylista szándékosan nem készült el (a CD dönt róla), később a CD jóváhagyásával létrejött.
