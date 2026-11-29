# Architektúra

> **Tulajdonos:** Lead Programmer. A „Rögzített döntések” csak CD-jóváhagyással módosíthatók.
> **Utolsó frissítés:** 2026-11-29

## 1. Rögzített döntések

| # | Döntés | Érték |
|---|---|---|
| A-001 | Motor | **Godot 4.7.2 Stable** (beta vagy RC verzió nem használható). Telepítés: `tools/setup_godot.sh` (rögzített SHA-512 hash). |
| A-002 | Nyelv | **Csak GDScript**, statikus típusokkal. C# és GDExtension csak CD-jóváhagyással. |
| A-003 | Projekt helye | A Godot projekt a `game/` mappában van (`game/project.godot`). A repó gyökerében a dokumentáció és az eszközök vannak. |
| A-004 | Pixel-perfect renderelés | Nearest szűrő, egész számú skálázás (`stretch/scale_mode = integer`), 2D pixelsnap. Ezt egy automatizált teszt ellenőrzi. |
| A-005 | Adatvezérelt tartalom | A játéktartalom (tárgyak, lények, NPC-k, küldetések) a `game/data/` mappában van, nem a kódban. |
| A-006 | Szerver-authoritatív elv | Már a prototípusban is a bemenet csak szándék, a játékállapotot a szimuláció számolja. A logika a megjelenítéstől elválasztva. |
| A-007 | Tesztelés | Minden ellenőrzés a `tools/ci/run_all_checks.sh` szkripttel fut, helyben és a GitHub Actionsben is. |

## 2. Javasolt döntések (CD-jóváhagyásra vár)

| # | Javaslat | Indoklás |
|---|---|---|
| P-001 | Belső felbontás: **640×360**, alapértelmezett ablak: 1280×720 | Egész számú skálázás 720p, 1080p és 1440p felbontásra (lásd `ART_BIBLE.md`) |
| P-002 | Renderelő: **Compatibility** (OpenGL 3 / WebGL 2) | 2D játékhoz elegendő, a legszélesebb hardvertámogatással. Később Forward+-ra váltható. |
| P-003 | Hálózat (M2-től): Godot high-level multiplayer (ENet), dedikált headless szerver | Natív, GDScriptből használható. A prototípus után újraértékeljük az MMO-léptékhez. |
| P-004 | Adatbázis és backend | Nyitott, az M2 előtt döntünk (perzisztencia, fiókok, kereskedelem). |

## 3. Mappaszerkezet

```
pixelmmorpg/
├── CLAUDE.md                 # koordinátori utasítások
├── .claude/agents/           # subagentek
├── .claude/hooks/            # hook szkriptek (pl. QA path guard)
├── docs/                     # közös projektmemória
├── art/                      # forrás-art, paletták (Art Director)
├── tools/
│   ├── setup_godot.sh        # Godot 4.7.2 telepítő (rögzített checksum)
│   ├── art/                  # asset-validátor és generátorok
│   ├── data/                 # adatvalidátor
│   ├── qa/                   # QA-szkriptek (balansz, szimuláció)
│   ├── ci/                   # ellenőrző szkriptek
│   └── tests/                # Python-tesztek az eszközökhöz
├── game/                     # Godot projekt
│   ├── project.godot
│   ├── scenes/               # .tscn
│   ├── scripts/              # .gd (core/, systems/, entities/, ui/)
│   ├── data/                 # tartalomadatok (JSON)
│   ├── assets/               # importált grafika (characters/, tiles/, props/, ui/)
│   └── tests/                # GDScript-tesztek (framework/, unit/)
└── .github/workflows/ci.yml  # automatizált ellenőrzés
```

## 4. Tesztelés

- **GDScript-tesztek:** saját, függőség nélküli mini keretrendszer (`game/tests/framework/`).
  - Egy tesztfájl: `game/tests/unit/test_*.gd`, amely a `res://tests/framework/test_case.gd` osztályból származik, a metódusai neve `test_` előtaggal kezdődik.
  - Futtatás: `tools/ci/run_godot_tests.sh` (importálás, majd `godot --headless --path game -s res://tests/framework/runner.gd`).
  - Elbukik a futás, ha bármelyik assert elbukik, vagy ha a kimenetben `SCRIPT ERROR` vagy `Parse Error` szerepel.
- **Python-tesztek:** `python3 -m unittest discover -s tools/tests` (validátorok, hookok).
- **Asset-validálás:** `tools/art/validate_assets.py`. **Adatvalidálás:** `tools/data/validate_data.py`.
- **Stúdióellenőrzés:** `tools/ci/check_studio.py` – a kötelező dokumentumok és az agentfájlok megléte, formátuma.

## 5. Kódolási konvenciók

- Fájlnevek: `snake_case.gd`, `snake_case.tscn`. Osztálynevek (`class_name`): `PascalCase`, csak megosztott típusokra.
- Statikus típusok mindenhol. A projekt figyelmeztet a típus nélküli deklarációkra.
- Jelek (signals) használata a felfelé irányuló kommunikációra, közvetlen hívás lefelé.
- Autoloadot csak indokolt esetben, az `ARCHITECTURE.md`-ben dokumentálva lehet felvenni.

## 6. Autoloadok

| Név | Szkript | Feladat |
|---|---|---|
| – | – | (még nincs) |

## 7. Változásnapló

| Dátum | Változás | Szerző |
|---|---|---|
| 2026-11-29 | Az első verzió: projektváz, pixel-perfect beállítások, tesztkeretrendszer, CI | Koordinátor (M0) |
