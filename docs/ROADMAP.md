# Roadmap

> **Tulajdonos:** Technical Writer (a mérföldkövek tartalmáról a CD dönt).
> **Utolsó frissítés:** 2026-11-29

Állapotjelölések: ✅ kész · 🔄 folyamatban · ⏳ tervezett · ⛔ blokkolt

## M0 – AI Studio infrastruktúra ✅

Cél: működő agentcsapat, közös projektmemória, Godot-projektváz és automatizált ellenőrzések.

| # | Elfogadási kritérium | Állapot |
|---|---|---|
| M0.1 | 5 subagent (`.claude/agents/`) egyértelmű jogosultságokkal | ✅ |
| M0.2 | A QA nem módosíthat fejlesztői kódot (szabály és hook) | ✅ |
| M0.3 | Közös dokumentáció: GDD, ART_BIBLE, WORLD, ARCHITECTURE, AGENT_RULES, PROJECT_STATUS, DEVLOG, ROADMAP | ✅ |
| M0.4 | Godot 4.7.2 Stable projektváz pixel-perfect beállításokkal, headless indulás | ✅ |
| M0.5 | Automatizált ellenőrzések (helyben és GitHub Actionsben): GDScript-tesztek, asset-, adat- és stúdióellenőrzés | ✅ (a GitHub Actions első futása még nincs megerősítve) |
| M0.6 | Asset pipeline alapja: paletta és validátor | ✅ |

## M1 – Grafikai és technikai vertical slice ⏳

Cél: **bizonyítani** a grafikai pipeline, a Godot-integráció és az agentek együttműködésének működését.
Nem cél a tartalommennyiség.

### M1.A – Előkészítés (CD-döntések)
| # | Feladat | Felelős | Állapot |
|---|---|---|---|
| M1.A1 | Harcmodell kiválasztása (GDD Q-001) | CD | ⏳ |
| M1.A2 | Belső felbontás és renderelő jóváhagyása (ARCHITECTURE P-001, P-002) | CD | ⏳ |
| M1.A3 | A slice helyszíneinek nevei és rövid leírása | World Designer → CD | ⏳ |

### M1.B – Karakter és pipeline-validálás
| # | Elfogadási kritérium | Felelős | Állapot |
|---|---|---|---|
| M1.B1 | Prototípus-karakter 64×64-es vásznon: `idle` és `walk`, 4 irány, átmegy a validátoron | Art Director | ⏳ |
| M1.B2 | A 64×64-es vászon validálása: a CD jóváhagyja vagy módosítja (D-007) | CD | ⏳ |
| M1.B3 | Játszható karakter Godotban: 4 irányú mozgás, irányhelyes animáció, pixel-perfect megjelenítés | Lead Programmer | ⏳ |
| M1.B4 | Mozgásteszt (sebesség, irány, ütközés) automatizálva | QA | ⏳ |

### M1.C – Harc
| # | Elfogadási kritérium | Felelős | Állapot |
|---|---|---|---|
| M1.C1 | Támadás, sebzés, HP, halál és újraéledés (adatvezérelt értékekkel) | Lead Programmer | ⏳ |
| M1.C2 | 1–2 alap ellenség AI-val (járőrözés, üldözés, támadás) | Lead Programmer + World Designer | ⏳ |
| M1.C3 | Harcanimációk (`attack`, `hurt`, `death`) | Art Director | ⏳ |
| M1.C4 | Harc-unit tesztek és balansz-szimuláció (time-to-kill) | QA | ⏳ |

### M1.D – Helyszínek
| # | Elfogadási kritérium | Felelős | Állapot |
|---|---|---|---|
| M1.D1 | Tilesetek: város, erdő, dungeon (32×32, moduláris) | Art Director | ⏳ |
| M1.D2 | **Kisváros:** 2–3 NPC, újraéledési pont | World Designer + Lead Programmer | ⏳ |
| M1.D3 | **Erdő:** alap ellenségek | World Designer + Lead Programmer | ⏳ |
| M1.D4 | **Dungeon:** szűk terek, erősebb ellenségek | World Designer + Lead Programmer | ⏳ |
| M1.D5 | **Boss:** legalább 2 támadási minta, győzelmi állapot | mind | ⏳ |
| M1.D6 | Helyszínváltás (város ↔ erdő ↔ dungeon) | Lead Programmer | ⏳ |

### M1.E – Lezárás
| # | Elfogadási kritérium | Felelős | Állapot |
|---|---|---|---|
| M1.E1 | Teljes végigjátszás (város → boss) hibajegy-mentesen (nincs nyitott S1 vagy S2 hiba) | QA | ⏳ |
| M1.E2 | Grafikai ellenőrzés az Art Bible alapján | QA + Art Director | ⏳ |
| M1.E3 | Rendszerleírások (`docs/systems/`) és egy M1 utólagos értékelés | Technical Writer | ⏳ |
| M1.E4 | CD-elfogadás | CD | ⏳ |

## M2+ – Később (vázlat, az M1 tapasztalatai alapján pontosítjuk)

- **M2:** Multiplayer prototípus – dedikált szerver, 2+ kliens, szinkronizált mozgás és harc. Backend- és adatbázis-döntés.
- **M3:** Karakterfejlődés-prototípus – szabad fejlődés, első rejtett specializáció.
- **M4:** Crafting és kereskedelem prototípus.
- Később: házak és céhházak, Unique tárgyak, hírnév és szervertörténelem, PvP, raidek, világfőnökök.
