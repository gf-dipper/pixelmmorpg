# Fejlesztési napló

> **Tulajdonos:** Technical Writer. A legújabb bejegyzés kerül felülre.
> Formátum: `## YYYY-MM-DD – <cím>`, utána: ki, mit, melyik commitban, milyen ellenőrzéssel.

## 2026-11-29 – M1 indítása: CD-döntések, QA-sandbox, biztonságos engedélyek

**Végezte:** koordinátor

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

**Végezte:** koordinátor (a CD megbízásából)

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
