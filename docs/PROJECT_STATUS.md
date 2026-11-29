# Projektállapot

> **Tulajdonos:** Technical Writer. **Utolsó frissítés:** 2026-11-29

## Röviden
**M0 lezárva** (a CI első futása sikeres). **M1 – vertical slice: folyamatban.** A CD döntései (D-013 – D-016) rögzítve vannak.

## Aktuális mérföldkő
| Mérföldkő | Állapot |
|---|---|
| M0 – AI Studio infrastruktúra | ✅ Kész. GitHub Actions [#1](https://github.com/gf-dipper/pixelmmorpg/actions/runs/46209560551): **success** (minden ellenőrzés lefutott: 19 Python-teszt, 7 Godot-teszt) |
| M1 – Grafikai és technikai vertical slice | 🔄 Folyamatban (1. fázis: párhuzamos tervezés és prototípus) |

## Kész
- M0: agentcsapat, szabályzat, dokumentáció, Godot-projektváz, CI.
- A CD M1-döntéseinek rögzítése (GDD D-013 – D-016, ARCHITECTURE A-008, A-009, ART_BIBLE 3–4. pont).
- A QA írási korlátozása 4 rétegben, a shellre is (AGENT_RULES 2.1). 12 új automatizált teszt fedi.
- Biztonságos `.claude/settings.json` (CD-jóváhagyással): a tesztparancsok engedélyezve, a visszafordíthatatlan műveletek tiltva vagy jóváhagyáskötelesek.
- Kiegészítő paletták támogatása a validátorban (D-016).

## Folyamatban
- M1, 1. fázis: World Designer (4 helyszín), Art Director (64×64 karakterprototípus), Lead Programmer (mozgásrendszer), QA (tesztterv és grafikai validálás).

## Blokkolt
- Nincs.

## Döntésre vár (Creative Director)
| # | Kérdés | Javaslat | Forrás |
|---|---|---|---|
| – | Jelenleg nincs nyitott döntés | | |

## Ismert kockázatok és megjegyzések
- A QA Bash-hook heurisztikus elemző. A garanciát a worktree-elkülönítés és a változásaudit/integrációs kapu adja (AGENT_RULES 2.1).
- A 64×64-es karaktervászon validálása az M1.B2 feladat.
