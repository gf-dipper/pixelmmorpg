# Projektállapot

> **Tulajdonos:** Technical Writer. **Utolsó frissítés:** 2026-11-29

## Röviden
**M0 lezárva.** **M1 – vertical slice: tartalmilag kész, lezárásra vár.** A slice elejétől a végéig játszható (város → erdő →
dungeon → boss → vissza a városba), a tesztek zöldek. A lezáráshoz CD-döntések kellenek (lásd „Döntésre vár”), és egy S3 hiba
javítása folyamatban van. Részletes beszámoló: [`docs/reports/M1/M1_REPORT.md`](reports/M1/M1_REPORT.md).

## Aktuális mérföldkő
| Mérföldkő | Állapot |
|---|---|
| M0 – AI Studio infrastruktúra | ✅ Kész. GitHub Actions [#1](https://github.com/gf-dipper/pixelmmorpg/actions/runs/46209560551): **success** |
| M1 – Grafikai és technikai vertical slice | 🔄 Lezárásra vár. QA-javaslat: **jelenleg nem elfogadható** (balansz-döntés és manuális P1-ellenőrzések hiányoznak; nyitott S1/S2 nincs). A kritériumok: `ROADMAP.md` → M1 |

## Kész (M1)
- Mozgás, harc (D-013), ellenség-AI, boss (2 minta), 4 helyszín, 3 NPC párbeszéddel, halál és újraéledés (D-014), HUD. Lásd `docs/systems/`.
- Grafika: játékos (6 animáció), 3 lény, 2 effekt, 4 tileset, 2 prop, 3 NPC – determinisztikus generátorokból, validátoron átmenve.
- Tesztek: `run_all_checks.sh` → `ALL CHECKS PASSED` (218/218 Godot-teszt, 33 + 55 Python-eszközteszt); `tools/qa/run_e2e.sh` →
  `ALL PLAYTHROUGHS PASSED` (bemenet-alapú bot, 71,6 s, determinisztikus; halálos futás: újraéledés pontosan 90 tick).
- Képernyőképek: 8 jelenet × 1280×720 és 1920×1080, 16/16 pixel-perfect (`docs/reports/M1/screenshots/`).
- Hibák: BUG-0001 – BUG-0005 javítva és QA által lezárva.
- Dokumentáció: rendszerleírások (`docs/systems/`), M1-beszámoló.

## Folyamatban
- **BUG-0006 (S3)** – javítva (`7096c1a`, TASK-M1-P6, a repro `FIXED`). A QA független ellenőrzése és a jegy lezárása hátravan.
- GitHub Actions: az M1 alatt a #8–#10 futás elbukott (sprite_metrics, javítva), a #11–#18 futás mind success.

## Blokkolt
- **M1.E6 (CD-elfogadás)**: a „Döntésre vár” 1–9. pontjára vár.
- **M1.E2 (grafikai ellenőrzés az Art Bible alapján)**: manuális, QA + Art Director; még nem indult.

## Döntésre vár (Creative Director)
| # | Kérdés | Javaslat | Forrás |
|---|---|---|---|
| 1 | 64×64-es karaktervászon elfogadása (D-007, M1.B2) | Maradjon; a kardív külön effekt-sprite (Art Director) | ART_BIBLE 9., GDD Q-004 |
| 2 | Boss 128×128-as vászna mint a D-007 alóli kivétel | Elfogadás; jelenleg ideiglenesen használjuk | ART_BIBLE 6.5, GDD Q-005 |
| 3 | Billentyűkiosztás (WASD/nyilak, J/bal egér, K/Shift, E; a Space szabad) | Elfogadás (Lead Programmer) | ARCHITECTURE 7., GDD Q-006 |
| 4 | Mozgási sebesség 120 px/s (QA-cél: 80–100) | 120 marad: 2 px/tick, egyenletes lépés (Lead Programmer) | ARCHITECTURE 9.1, GDD Q-007 |
| 5 | Nevek és világ-keret (Aldmor, Mohaszél, helyszínek, lények, NPC-k) | Elfogadás vagy csere (World Designer) | WORLD 2.1, 3–5., GDD Q-008 |
| 6 | Győzelmi feltétel: portál (lámpásoltár) vissza a faluba + „Győzelem!” | Elfogadás az M1-re | WORLD 6., GDD Q-009 |
| 7 | Boss-balansz és spórás sebzés (BAL-002/003) | Spóraanya HP 1000–1100 (vagy 800 + 1,4 s cooldown), spórás sebzés 11–12; vagy az eltérés elfogadása (QA) | QA-jelentés 6., GDD Q-010 |
| 8 | Gyógyulás az M1-ben (jelenleg csak a halál tölt vissza) | Az Örökmécses gyógyítson, vagy harcon kívüli regeneráció (QA) | QA-jelentés 6., GDD Q-011 |
| 9 | Manuális P1-ellenőrzések (emberi E2E-jegyzőkönyv, GFX-011, ANI-007) | Elvégzés vagy CD által elfogadott elhagyás az M1-ben (QA) | QA-jelentés 11.4, GDD Q-012 |
| 10 | Végleges cím | – | GDD Q-003 |
| 11 | ~~M2 előtt: hálózat (P-003) és backend (P-004)~~ | **Eldöntve:** D-034 (ARCHITECTURE A-010 – A-015), 2026-11-30 | GDD |

## Ismert kockázatok és megjegyzések
- Részletesen: `docs/reports/M1/M1_REPORT.md` 9. pont.
- A QA Bash-hook heurisztikus. A garanciát a worktree-elkülönítés és az integrációs kapu adja (AGENT_RULES 2.1). A QA-t a koordinátor
  mindig explicit worktree-vel indítja, mert az első futásnál a frontmatter `isolation` beállítása nem érvényesült.
- GitHub Actions: Node 20 elavulási figyelmeztetés (az actionök frissítése később).
