# Projektállapot

> **Tulajdonos:** Technical Writer. **Utolsó frissítés:** 2026-11-30

## Röviden
**Tervezési fázis („papíron előbb mindent”).** A CD kérésére a PixelLab-előfizetés előtt a játék minden fontos rendszerét
papíron tervezzük meg; ez alatt nem írunk játékkódot (`docs/design/DESIGN_PLAN.md`). Kész és elfogadott: T0 – T6
(D-023 – D-043). Folyamatban: T7 (közösség) és T9 (művészeti irány és hang). Hátravan: T8, T10, T11.
Ami papíron nem dönthető el, az a `GDD.md` 6.1 „Tesztelésre váró kérdések” táblájába került (D-042).

**M1 – vertical slice: tartalmilag kész.** A slice elejétől a végéig játszható (város → erdő → dungeon → boss → vissza a városba).
A QA kilépési javaslata a 2026-11-29-i lezáráskor: **elfogadható** (`DEVLOG.md`). A CD formális M1-elfogadása (M1.E6) a
dokumentumokban nincs rögzítve [ellenőrizendő]. Részletes beszámoló: [`docs/reports/M1/M1_REPORT.md`](reports/M1/M1_REPORT.md).

## Aktuális mérföldkő
| Mérföldkő | Állapot |
|---|---|
| M0 – AI Studio infrastruktúra | ✅ Kész. GitHub Actions [#1](https://github.com/gf-dipper/pixelmmorpg/actions/runs/46209560551): **success** |
| M1 – Grafikai és technikai vertical slice | 🔄 Tartalmilag kész, QA-javaslat: elfogadható; a CD-elfogadás (M1.E6) és a GFX-011/ANI-007 manuális ellenőrzés nincs rögzítve. A kritériumok: `ROADMAP.md` → M1 |
| Tervezési fázis (T0 – T11) | 🔄 T0 – T6 ✅, T7 és T9 🔄, T8, T10, T11 ⏳ (`docs/design/DESIGN_PLAN.md`) |

## Kész
- **M1:** mozgás, harc (D-013), ellenség-AI, boss (2 minta), 4 helyszín, 3 NPC párbeszéddel, halál és újraéledés (D-014), gyógyulás
  (D-021), HUD. Tesztek az M1 lezárásakor: 280/280 Godot-teszt, `run_e2e.sh` → `ALL PLAYTHROUGHS PASSED`, 16+1 pixel-perfect
  képernyőkép. BUG-0001 – BUG-0007 javítva. Lásd `docs/systems/` és `DEVLOG.md`.
- **Tervezés:** T0 fejlődés (D-025 – D-029), T1 világ és lore (D-030, D-031), T2 tárgyak és gazdaság (D-032, D-033, D-040),
  T3 technikai architektúra (D-034, ARCHITECTURE A-010 – A-015), T4 karakter, T5 harc és PvP, T6 tartalom (D-035 – D-043).

## Folyamatban
- T7 – Közösség (`docs/design/SOCIAL_HOUSING.md`), T9 – Művészeti irány 2.0 és hang (`docs/design/ART_AUDIO.md`).
- A 2026-11-30-i döntések (D-036 – D-043) összehangolása a dokumentumokban: lásd „Nyitott összehangolási feladatok”.

## Blokkolt
- **M1.E6 (CD-elfogadás)** és **M1.E2 (grafikai ellenőrzés az Art Bible alapján, GFX-011)**: nincs rögzített eredmény [ellenőrizendő].

## Döntésre vár (Creative Director)
| # | Kérdés | Javaslat | Forrás |
|---|---|---|---|
| 1 | ~~64×64-es karaktervászon elfogadása~~ | **Eldöntve:** D-017 | GDD Q-004 |
| 2 | Boss 128×128-as vászna mint a D-007 alóli kivétel | Elfogadás; jelenleg ideiglenesen használjuk | ART_BIBLE 6.5, GDD Q-005 |
| 3 | Billentyűkiosztás (WASD/nyilak, J/bal egér, K/Shift, E; a Space szabad) | Elfogadás (Lead Programmer); a T8 is érinti | ARCHITECTURE 7., GDD Q-006 |
| 4 | ~~Mozgási sebesség 120 px/s~~ | **Eldöntve:** D-018 | GDD Q-007 |
| 5 | ~~Nevek és világ-keret~~ | **Eldöntve:** D-019 | GDD Q-008 |
| 6 | Győzelmi feltétel: portál (lámpásoltár) vissza a faluba + „Győzelem!” | Elfogadás az M1-re | WORLD 6., GDD Q-009 |
| 7 | ~~Boss-balansz és spórás sebzés~~ | **Eldöntve:** D-020, D-022 | GDD Q-010 |
| 8 | ~~Gyógyulás az M1-ben~~ | **Eldöntve:** D-021 | GDD Q-011 |
| 9 | Manuális P1-ellenőrzések (GFX-011, ANI-007) | A CD kézi végigjátszása megtörtént; a két ellenőrzőlista a QA-ra vár | GDD Q-012 |
| 10 | Végleges cím | – | GDD Q-003 |
| 11 | ~~Hálózat (P-003) és backend (P-004)~~ | **Eldöntve:** D-034 | GDD |
| 12 | Támadási jegyek: emelheti-e a nehézségi fokozat (Hősi) 3-ra a legfeljebb 2 egyszerre támadó ellenfelet? | A CD a 2-es szabályt fogadta el (D-039); a `COMBAT_PVP.md` 1. és 3.5 javaslata 3-ra emelné | GDD D-039 |
| 13 | Az aréna-statkiegyenlítés csak a rangsorolt arénára vagy minden arénára vonatkozik? | A javaslat: csak rangsorolt (`COMBAT_PVP.md` 5.4); a CD szövege: „PvP-aréna” [ellenőrizendő] | GDD D-038 |
| 14 | A 10v10-es csatamező-instance beletartozik-e a D-035 „aréna” fogalmába? | – [ellenőrizendő] | `COMBAT_PVP.md` 5.1 |
| 15 | Opt-in e-mail az ereklye halványulásáról: új külső szolgáltatás, az általános iránybeli elfogadás (D-043) elég-e | Külön CD-jóváhagyás (AGENT_RULES 3.) [ellenőrizendő] | `ITEMS_ECONOMY.md` 9. pont 4. |

A Q-013 és a Q-014 eldőlt (D-036, D-037). A Q-015 nem CD-döntésre, hanem tesztre vár (lásd lent).

## Tesztelésre vár
A mérést vagy playtestet igénylő kérdések listája, a mérőszámokkal, a mérföldkővel, a felelőssel és a döntési szabállyal:
**`GDD.md` 6.1 „Tesztelésre váró kérdések”** (TV-001 – TV-009), a függő munkákkal együtt (F-001 – F-002). Kiemelve:
- **TV-001** – mana / Fókusz vs. csak cooldown (Q-015): M3 előtt nem véglegesíthető (D-042).
- **TV-002 – TV-004** – a 8 irányú mozgás, az egeres célzás és a harcérzet külön tesztje (D-042).
- **TV-005** – a 0,45 s-os PvP-előrejelzés mérése (D-038).
- **F-001** – a grafikai költségbecslés újraszámolása a teljes rétegezett felszerelési rendszerrel – **kész** (`ART_AUDIO.md` 8.2); az F-002 próba pontosítja.

## Nyitott összehangolási feladatok (nem CD-döntés)
A 2026-11-30-i döntések után maradt ellentmondások. A Technical Writer ezeket nem oldotta fel, mert a gazda-dokumentum másé,
vagy érdemi tervezést igényelnek.

| # | Mi | Hol | Felelős |
|---|---|---|---|
| A-1 | Az Art Bible rögzített döntései között „Irányok: 4” – hivatkozás a D-036-ra (végleges cél 8 irány, M3-ban 4 irányú sprite); a CD jóváhagyása a D-036-tal megvan | `ART_BIBLE.md` 2. | Art Director |
| A-2 | Az Input Map („4 irányú mozgás, nincs átló”) és az A-015 (a PvP ≥ 0,45 s hiányzik) – hivatkozás a D-036-ra és a D-038-ra | `ARCHITECTURE.md` 7., A-015 | Lead Programmer |
| A-3 | A `mastery_scaling.damage_pct_per_level: 2.0` példa nyers sebzést adna (D-025, D-037) – csere | `PROGRESSION_TECH.md` 1.2 | Lead Programmer |
| A-4 | Egeres célzás az M3-ban: a `PROGRESSION_TECH.md` 1.2 szerint nem része az M3-nak, a D-042 külön célzástesztet kér (TV-003) | `PROGRESSION_TECH.md` 1.2, `PROGRESSION.md` 6. pont 8. | Lead Programmer + koordinátor (T11) |
| A-5 | A Mélyülő 1–10 tartalma: a `COMBAT_PVP.md` 3.5 heti forgó módosítókat és szigorúbb puha időkorlátot ír, a `CONTENT.md` 3.3 fonatjegyeket és „időkorlát nincs”-et | `COMBAT_PVP.md` 3.5, `CONTENT.md` 3.3 | World Designer + Lead Programmer |
| A-6 | A D-031 tartalmi formái két néven: Fonatemlék, Parázsálom, Krónikacsarnok, Visszhanghét vs. visszhang-instance, krónikatárlat, emlékszilánk; az „Emlékszilánk” és az „Emlékfoszlány” angolul egyaránt *Memory Shard* | `WORLD_LORE.md` 8., 13.2; `CONTENT.md` 5.2, 10.; `CHARACTER.md` 10. | World Designer |
| A-7 | Az ingyenes karakterhelyek száma (4 vs. 6), és hogy a fiókszintű alt-segítség (+50% mesteri XP, közös Vándornapló-tudás) összefér-e a D-040-nel | `CHARACTER.md` 7.1–7.2, `ITEMS_ECONOMY.md` 6.6 | World Designer (T10) |
| A-8 | Az 5 régiós indulás pontos régiólistája („I–IV + a Mélység első rétege” vs. „a Dérbérc és a teljes Mélység évadokban”) | `CONTENT.md` 8.2, 9. pont 8. | World Designer + koordinátor (T11) |
| A-9 | PvP-zónás és céhháborús szövegek a D-035 után (a döntési táblák jelölve, a törzsszöveg nem átírva): `COMBAT_PVP.md` 5.1–5.3, 5.5; `CHARACTER.md` 5.2 (H-C); `ITEMS_ECONOMY.md` 7. | lásd ott | Lead Programmer + World Designer |
| A-10 | Edra sora „büntetés nélküli újraéledést” ígér; a H-A (kopás) irányként elfogadva (D-043) | `WORLD.md` 5. | World Designer |

## Ismert kockázatok és megjegyzések
- Részletesen: `docs/reports/M1/M1_REPORT.md` 9. pont.
- A QA Bash-hook heurisztikus. A garanciát a worktree-elkülönítés és az integrációs kapu adja (AGENT_RULES 2.1). A QA-t a koordinátor
  mindig explicit worktree-vel indítja, mert az első futásnál a frontmatter `isolation` beállítása nem érvényesült.
- GitHub Actions: Node 20 elavulási figyelmeztetés (az actionök frissítése később).
- A D-043 sok javaslatot „irányként” fogad el: ezek nem végleges számok. Ahol egy szám a QA mérésétől függ, a tervdokumentum ezt jelzi.
