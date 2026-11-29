# Roadmap

> **Tulajdonos:** Technical Writer (a mérföldkövek tartalmáról a CD dönt).
> **Utolsó frissítés:** 2026-11-29

Állapotjelölések: ✅ kész · 🔄 folyamatban · ⏳ tervezett · ⛔ blokkolt

## M0 – AI Studio infrastruktúra ✅ (lezárva: 2026-11-29, CI: [#1 success](https://github.com/gf-dipper/pixelmmorpg/actions/runs/46209560551))

Cél: működő agentcsapat, közös projektmemória, Godot-projektváz és automatizált ellenőrzések.

| # | Elfogadási kritérium | Állapot |
|---|---|---|
| M0.1 | 5 subagent (`.claude/agents/`) egyértelmű jogosultságokkal | ✅ |
| M0.2 | A QA nem módosíthat fejlesztői kódot (szabály és hook) | ✅ |
| M0.3 | Közös dokumentáció: GDD, ART_BIBLE, WORLD, ARCHITECTURE, AGENT_RULES, PROJECT_STATUS, DEVLOG, ROADMAP | ✅ |
| M0.4 | Godot 4.7.2 Stable projektváz pixel-perfect beállításokkal, headless indulás | ✅ |
| M0.5 | Automatizált ellenőrzések (helyben és GitHub Actionsben): GDScript-tesztek, asset-, adat- és stúdióellenőrzés | ✅ (GitHub Actions #1: success, 19 Python- és 7 Godot-teszt) |
| M0.6 | Asset pipeline alapja: paletta és validátor | ✅ |

## M1 – Grafikai és technikai vertical slice 🔄 (indítva: 2026-11-29; tartalmilag kész, lezárásra vár)

Cél: **bizonyítani** a grafikai pipeline, a Godot-integráció és az agentek együttműködésének működését.
Nem cél a tartalommennyiség. Részletes beszámoló: [`docs/reports/M1/M1_REPORT.md`](reports/M1/M1_REPORT.md).

Jelölés ebben a szakaszban: 🔄 = elkészült, de egy ellenőrzés vagy CD-döntés hiányzik.

### M1.A – Előkészítés (CD-döntések)
| # | Feladat | Felelős | Állapot |
|---|---|---|---|
| M1.A1 | Harcmodell kiválasztása → valós idejű akcióharc (D-013) | CD | ✅ |
| M1.A2 | Belső felbontás és renderelő jóváhagyása (D-015, A-008, A-009) | CD | ✅ |
| M1.A4 | Halálbüntetés (D-014) és paletta (D-016) | CD | ✅ |
| M1.A5 | QA shell-írási korlátozás (4 réteg) és biztonságos `settings.json` | Koordinátor | ✅ |
| M1.A3 | A slice helyszíneinek nevei és rövid leírása | World Designer → CD | 🔄 A javaslat kész (`be56f0d`, `docs/world/`), CD-döntésre vár |

### M1.B – Karakter és pipeline-validálás
| # | Elfogadási kritérium | Felelős | Állapot |
|---|---|---|---|
| M1.B1 | Prototípus-karakter 64×64-es vásznon: `idle` és `walk`, 4 irány, átmegy a validátoron | Art Director | ✅ (`c582263`) |
| M1.B2 | A 64×64-es vászon validálása: a CD jóváhagyja vagy módosítja (D-007) | CD | ⏳ Döntésre vár |
| M1.B3 | Játszható karakter Godotban: 4 irányú mozgás, irányhelyes animáció, pixel-perfect megjelenítés | Lead Programmer | 🔄 Mozgás és pixel-perfect igazolva; az animációváltás csak részben tesztelt, a manuális ANI-007 hiányzik |
| M1.B4 | Mozgásteszt (sebesség, irány, ütközés) automatizálva | QA | ✅ (unit tesztek + E2E-bot a 4 térképen) |

### M1.C – Harc
| # | Elfogadási kritérium | Felelős | Állapot |
|---|---|---|---|
| M1.C1 | Irányított támadás külön hitboxszal, kitérés, támadási cooldown, sebzés és sérülési visszajelzés, HP, halál és újraéledés a városban (adatvezérelt értékekkel) | Lead Programmer | ✅ (`ddee308`, `409429c`, `9d59589`) |
| M1.C2 | 1–2 alap ellenség AI-val (járőrözés, üldözés, támadás) | Lead Programmer + World Designer | ✅ (Spórás, Kriptaspórás) |
| M1.C3 | Harcanimációk (`attack`, `hurt`, `death`) | Art Director | ✅ (`fd64b4c`) |
| M1.C4 | Harc-unit tesztek és balansz-szimuláció (time-to-kill) | QA | ✅ (`0453f96`); az eredmény két ponton a célon kívül → CD-döntés |

### M1.D – Helyszínek
| # | Elfogadási kritérium | Felelős | Állapot |
|---|---|---|---|
| M1.D1 | Tilesetek: város, erdő, dungeon (32×32, moduláris) | Art Director | ✅ (`e603a72`, cellapontos referencia-egyezés: `ef8eb0a`) |
| M1.D2 | **Kisváros:** 2–3 NPC, újraéledési pont | World Designer + Lead Programmer | ✅ (3 NPC, Örökmécses) |
| M1.D3 | **Erdő:** alap ellenségek | World Designer + Lead Programmer | ✅ |
| M1.D4 | **Dungeon:** szűk terek, erősebb ellenségek | World Designer + Lead Programmer | ✅ |
| M1.D5 | **Boss:** legalább 2 támadási minta, győzelmi állapot | mind | ✅ (a harc hossza a célon kívül: BAL-003, CD-döntés) |
| M1.D6 | Helyszínváltás (város ↔ erdő ↔ dungeon) | Lead Programmer | ✅ (szélsőeset: BUG-0006, S3 – javítva `7096c1a`, QA-lezárásra vár) |

### M1.E – Lezárás
| # | Elfogadási kritérium | Felelős | Állapot |
|---|---|---|---|
| M1.E1 | Teljes végigjátszás (város → boss) hibajegy-mentesen (nincs nyitott S1 vagy S2 hiba) | QA | ✅ (automatizált E2E 2× PASS, S1/S2: 0; az emberi jegyzőkönyv hiányzik) |
| M1.E2 | Grafikai ellenőrzés az Art Bible alapján | QA + Art Director | ⏳ (GFX-011, manuális) |
| M1.E3 | Rendszerleírások (`docs/systems/`) és egy M1 utólagos értékelés | Technical Writer | ✅ (`docs/systems/`, `M1_REPORT.md` 7–9.) |
| M1.E4 | Megjelenítés ellenőrzése 1280×720 és 1920×1080 felbontáson (képernyőképek) | QA | ✅ (16/16 kép, 0 hibás blokk) |
| M1.E5 | Játszható prototípus, képernyőképek, teszteredmények, részletes fejlesztési beszámoló | Koordinátor + Technical Writer | ✅ (`M1_REPORT.md`; a végső CI-eredményt lásd a koordinátori beszámolóban) |
| M1.E6 | CD-elfogadás | CD | ⏳ (`PROJECT_STATUS.md` → „Döntésre vár”) |

## M2+ – Később (vázlat, az M1 tapasztalatai alapján pontosítjuk)

- **M2:** Multiplayer prototípus – dedikált szerver, 2+ kliens, szinkronizált mozgás és harc. Backend- és adatbázis-döntés.
- **M3:** Karakterfejlődés-prototípus – szabad fejlődés, első rejtett specializáció.
- **M4:** Crafting és kereskedelem prototípus.
- Később: házak és céhházak, Unique tárgyak, hírnév és szervertörténelem, PvP, raidek, világfőnökök.
