# Projektállapot

> **Tulajdonos:** Technical Writer. **Utolsó frissítés:** 2026-11-29

## Röviden
**M0 – AI Studio infrastruktúra: kész.** Következő: **M1 – vertical slice**, amely CD-döntésekre vár (lásd lent).

## Aktuális mérföldkő
| Mérföldkő | Állapot |
|---|---|
| M0 – AI Studio infrastruktúra | ✅ Kész (a GitHub Actions első futása még nincs megerősítve) |
| M1 – Grafikai és technikai vertical slice | ⏳ Indításra vár |

## Kész
- Agentcsapat és szabályzat (5 subagent, jogosultsági mátrix, QA path guard hook).
- Közös dokumentáció (8 kötelező dokumentum, 2 sablon).
- Godot 4.7.2 Stable projektváz, pixel-perfect beállítások.
- Automatizált ellenőrzések: stúdióstruktúra, eszköztesztek (Python), asset- és adatvalidáció, GDScript-tesztek.

## Folyamatban
- Nincs.

## Blokkolt
- Az M1 indítása a „Döntésre vár” pontok közül legalább a **Q-001 (harcmodell)** döntésre vár.

## Döntésre vár (Creative Director)
| # | Kérdés | Javaslat | Forrás |
|---|---|---|---|
| Q-001 | Harcmodell: valós idejű akció vagy tab-target? | Valós idejű akció | GDD 6. pont |
| Q-002 | Halálbüntetés a prototípusban | Újraéledés a városban, büntetés nélkül | GDD 6. pont |
| P-001 | Belső felbontás 640×360 (ablak 1280×720) | Elfogadásra javasolt (ideiglenesen már be van állítva) | ARCHITECTURE 2. pont |
| P-002 | Compatibility renderelő | Elfogadásra javasolt (ideiglenesen már be van állítva) | ARCHITECTURE 2. pont |
| AB-1 | Ideiglenes alappaletta (71 szín) | Az M1 alatt finomítjuk, a véglegesítés CD-döntés | ART_BIBLE 3–4. pont |
| S-001 | `.claude/settings.json` engedélylista (ellenőrző parancsok, godot, git commit jóváhagyás nélkül; force push, `reset --hard` tiltva) | Kevesebb jóváhagyási kérdés, a High Autonomy működéshez ajánlott. A CD hozza létre, vagy kifejezetten kérje. | AGENT_RULES 3. pont |

## Ismert kockázatok és megjegyzések
- A GitHub Actions munkafolyamat helyben nem futtatható. Az első futás eredményét a push után a GitHubon kell ellenőrizni.
- A QA path guard hook az Edit és Write eszközöket blokkolja. A Bash-alapú fájlírást csak a szabályzat tiltja, technikailag nincs kikényszerítve.
- Az ideiglenes 64×64-es karaktervászon a prototípus-karakterrel validálandó (D-007, M1.B2).
