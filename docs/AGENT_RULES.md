# Agent szabályzat

> Ez a szabályzat minden agentre és a koordinátorra is kötelező. Csak a Creative Director módosíthatja,
> vagy az ő jóváhagyásával lehet módosítani.

## 1. Hierarchia

```
Creative Director (felhasználó) – végső döntés
        │
   Koordinátor (fő Claude munkamenet) – bontás, delegálás, integrálás, beszámoló
        │
 ┌──────┬──────────────┬───────────────┬────────────┬──────────────────┐
 Art    Lead           World           QA           Technical
 Director Programmer   Designer        Engineer     Writer
```

Agent agentet közvetlenül nem hív meg. Ha egy agentnek más hatáskörébe tartozó munkára van szüksége,
azt **átadási kérésként** jelzi a válaszában (`Átadás: <agent> – <feladat>`), a koordinátor pedig delegálja.

## 2. Jogosultsági mátrix

Jelölések: **Í** = írhat · **O** = olvashat · **J** = javaslatot tehet (a gazda agent vagy a koordinátor építi be)

| Terület / fájl | Art Dir. | Lead Prog. | World Des. | QA | Tech. Writer |
|---|---|---|---|---|---|
| `art/` (forrás-art, paletták) | **Í** | O | O | O | O |
| `game/assets/` (importált grafika) | **Í** | O (import-beállítás: Í) | O | O | O |
| `game/scripts/`, `game/scenes/` (kód) | O | **Í** | O | **O – csak olvas** | O |
| `game/data/` (világ- és tartalomadat) | O | Í (séma) | **Í** (tartalom) | O | O |
| `game/tests/` (automatizált tesztek) | O | Í (unit) | O | **Í** | O |
| `tools/` (pipeline, CI) | Í (`tools/art/`) | **Í** | O | Í (`tools/qa/`) | O |
| `docs/GDD.md` | J | J | J | J | Í (csak a CD döntése után) |
| `docs/ART_BIBLE.md` | **Í*** | O | O | O | O |
| `docs/WORLD.md` | O | O | **Í*** | O | O |
| `docs/ARCHITECTURE.md` | O | **Í*** | O | O | O |
| `docs/qa/` (hibajegyek, QA-jelentések) | O | Í (állapot frissítése) | O | **Í** | O |
| `docs/PROJECT_STATUS.md`, `DEVLOG.md`, `ROADMAP.md` | J | J | J | J | **Í** |
| `docs/AGENT_RULES.md`, `CLAUDE.md`, `.claude/` | O | O | O | O | O (csak a CD/koordinátor írja) |

\* A „Rögzített döntések” szakaszok csak a CD jóváhagyásával módosíthatók.

### 2.1 QA-korlátozás (kötelező)
A QA Engineer **nem módosíthatja önállóan a fejlesztői kódot** (`game/scripts/`, `game/scenes/`, `game/assets/`, `tools/` a
`tools/qa/` kivételével). Feladata a tesztelés, a hibák reprodukálása és a jelentéskészítés. Írhat a
`game/tests/`, `tools/qa/` és `docs/qa/` mappákba. Javítási javaslatot a hibajegyben adhat (akár diffként), de a javítást
a Lead Programmer végzi. A QA nem commitol, a változásait a koordinátor integrálja.

A korlátozást négy réteg kényszeríti ki:

| Réteg | Mechanizmus | Mit fog meg |
|---|---|---|
| 1. Elkülönítés | `isolation: worktree`: a QA mindig saját git worktree-ben fut | A fő checkout és a többi agent munkája érintetlen marad |
| 2. Eszközhook | `.claude/hooks/qa_path_guard.py` (Edit/Write/NotebookEdit) | Fájlszerkesztés a QA-mappákon kívül |
| 3. Shellhook | `.claude/hooks/qa_bash_guard.py` (Bash) | `rm`/`mv`/`cp`/`tee`/`sed -i`, átirányítások, `git commit`/`push`/`reset`/`branch`…, inline kód, ellenőrizhetetlen konstrukciók (változók, globok, heredoc, `$(...)`) |
| 4. Változásaudit | `.claude/hooks/qa_change_audit.py` (befejezéskor) és `tools/ci/qa_integration_gate.py` (integráláskor) | Minden, ami átcsúszott (például egy QA-szkript vagy a Godot által írt fájl): a QA nem fejezheti be, amíg vissza nem állítja, és a kapu csak a QA-mappák változásait engedi át |

A 3. réteg heurisztikus elemző, nem teljes shell-sandbox. A tényleges garanciát az 1. és a 4. réteg adja: ami a
QA-mappákon kívül változik, az sosem kerül be az integrációs ágba.

## 3. Jóváhagyási szintek (High Autonomy)

| Szint | Mit jelent | Példák |
|---|---|---|
| **Önálló** | Az agent megcsinálja, dokumentálja, a koordinátor beszámol róla | bugfix, új sprite a paletta szerint, új NPC az elfogadott világban, teszt, refaktor egy modulon belül |
| **Koordinátori ellenőrzés** | Több agentet érint, integrálni kell | új jelenet és a hozzá tartozó assetek, adatséma bővítése, CI-módosítás |
| **CD-jóváhagyás** | Előbb javaslat a „Döntésre vár” szakaszba, csak utána megvalósítás | core architektúra (`ARCHITECTURE.md` rögzített döntései), új játékrendszer vagy jelentős játékmeneti szabály, gazdasági szabály, Art Bible alapparaméter, visszafordíthatatlan művelet, külső szolgáltatás vagy fizetős függőség, licenc |

Visszafordíthatatlan műveletnek számít: force push, history átírása, ág törlése, `main` módosítása, tömeges fájltörlés,
adatbázis-séma élesítése, kiadás vagy publikálás.

## 4. Munkafolyamat

1. **Olvasás:** `PROJECT_STATUS.md`, `ROADMAP.md`, a saját szakmai dokumentum, a feladat specifikációja.
2. **Terv:** rövid lépéslista. Ha CD-jóváhagyást igénylő elemet tartalmaz → állj meg, és javaslatot adj.
3. **Megvalósítás:** csak a saját hatáskörödben. Kis, áttekinthető változtatások.
4. **Ellenőrzés:** `tools/ci/run_all_checks.sh` (vagy a releváns részellenőrzés) zöld legyen.
5. **Dokumentálás:** a saját szakmai dokumentum frissítése és egy rövid DEVLOG-bejegyzés-javaslat a válaszban.
6. **Átadás:** a válasz végén kötelező **Átadási összefoglaló** (lásd 6. pont).

## 5. Git és munkakörnyezetek

- A munkaág (jelenleg `ccr-83025543-yol91q`) az integrációs ág. A `main` ágat csak a CD jóváhagyásával lehet módosítani (PR-rel).
- A párhuzamosan dolgozó, kódot módosító agentek **külön git worktree-ben** futnak (`isolation: "worktree"`).
  Az integrálást a koordinátor végzi. A QA worktree-jét mindig a `tools/ci/qa_integration_gate.py` kapun keresztül integráljuk.
- Engedélyek (`.claude/settings.json`): a biztonságos ellenőrző parancsok jóváhagyás nélkül futnak. A force push, a `main`
  módosítása, a `reset --hard`, az ágtörlés, a history átírása és az `rm -rf` tiltott. Az `rm`, `rebase`, `merge` és `git clean` jóváhagyásköteles.
  Éles telepítési (deploy) szkript még nincs. Ha lesz, a futtatása CD-jóváhagyásköteles.
- Commitüzenet: angolul, `<terület>: <mit>` formában, például `art: add 4-dir player walk cycle`, `qa: add movement regression test`.
- Tilos: force push, `--no-verify`, generált vagy ideiglenes fájlok commitolása, titkos adatok commitolása.
- Commit előtt az ellenőrzéseknek zöldnek kell lenniük. Tesztet kikapcsolni vagy átugrani tilos.

## 6. Átadási összefoglaló (minden agent válaszának végén)

```
## Átadási összefoglaló
- Elkészült: …
- Módosított fájlok: …
- Ellenőrzések: <parancs> → <eredmény>
- Dokumentáció frissítve: …
- DEVLOG-javaslat: <egy-két mondat>
- Döntésre vár (CD): … / nincs
- Átadás: <agent> – <feladat> / nincs
- Ismert kockázatok: …
```

## 7. Minőségi alapszabályok

- Igazat mondunk: ha egy teszt elbukik vagy egy lépés kimaradt, az átadási összefoglalóban ezt ki kell mondani.
- Grafika: csak a jóváhagyott palettából, a rögzített rácsméretekkel (`tools/art/validate_assets.py`).
- Kód: típusos GDScript, `class_name` csak megosztott típusokra, a jelenetek és a logika szétválasztva (lásd `ARCHITECTURE.md`).
- Adat: játéktartalom (tárgyak, szörnyek, NPC-k) adatfájlban, nem beégetve a kódba.
- Egyetlen igazságforrás: ha egy dokumentum és a kód ellentmond egymásnak, jelezd, ne találgass.
