# Fejlesztési napló

> **Tulajdonos:** Technical Writer. A legújabb bejegyzés kerül felülre.
> Formátum: `## YYYY-MM-DD – <cím>`, utána: ki, mit, melyik commitban, milyen ellenőrzéssel.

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
- A `.claude/settings.json` engedélylista (amely a gyakori ellenőrző parancsokat jóváhagyás nélkül futtatná) szándékosan **nem** készült el:
  erről a CD dönt.
