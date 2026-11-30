# Projektállapot

> **Tulajdonos:** Technical Writer. **Utolsó frissítés:** 2026-11-30

## Röviden
**Tervezési fázis („papíron előbb mindent”).** A CD kérésére a PixelLab-előfizetés előtt a játék minden fontos rendszerét
papíron tervezzük meg; ez alatt nem írunk játékkódot (`docs/design/DESIGN_PLAN.md`). Kész és elfogadott: **T0 – T7**
(D-023 – D-045). A T7-ben a CD 2026-11-30-án döntött a saját házról (**D-044**: fiókonként 1 ház, instance kapukkal, mind a
8 munkaállomás a Vándorkamrában, 30–40 bútoros mintacsomag; **D-045**: realmenként 1 ház, nincs lakótárs, a Unique
szellemváltozata kiállítható, a valódi tárgy a hordozónál marad); a T7 maradék nyitott kérdései lent vannak. **A teljes housing-implementáció
még nem indul:** előbb a design és a technikai architektúra konzisztenciája. **T8 (UI/UX) és T9 (művészet és hang): kész, CD-döntésre
vár.** Hátravan: T10, T11. Ami papíron nem dönthető el, az a `GDD.md` 6.1 „Tesztelésre váró kérdések” táblájában van (D-042).

**M1 – vertical slice: tartalmilag kész.** A slice elejétől a végéig játszható (város → erdő → dungeon → boss → vissza a városba).
A QA kilépési javaslata a 2026-11-29-i lezáráskor: **elfogadható** (`DEVLOG.md`). A CD formális M1-elfogadása (M1.E6) a
dokumentumokban nincs rögzítve [ellenőrizendő]. Részletes beszámoló: [`docs/reports/M1/M1_REPORT.md`](reports/M1/M1_REPORT.md).

## Aktuális mérföldkő
| Mérföldkő | Állapot |
|---|---|
| M0 – AI Studio infrastruktúra | ✅ Kész. GitHub Actions [#1](https://github.com/gf-dipper/pixelmmorpg/actions/runs/46209560551): **success** |
| M1 – Grafikai és technikai vertical slice | 🔄 Tartalmilag kész, QA-javaslat: elfogadható; a CD-elfogadás (M1.E6) és a GFX-011/ANI-007 manuális ellenőrzés nincs rögzítve. A kritériumok: `ROADMAP.md` → M1 |
| Tervezési fázis (T0 – T11) | 🔄 T0 – T7 ✅; T8, T9 kész, CD-döntésre vár; T10, T11 ⏳ (`docs/design/DESIGN_PLAN.md`) |

## Kész
- **M1:** mozgás, harc (D-013), ellenség-AI, boss (2 minta), 4 helyszín, 3 NPC párbeszéddel, halál és újraéledés (D-014), gyógyulás
  (D-021), HUD. Tesztek az M1 lezárásakor: 280/280 Godot-teszt, `run_e2e.sh` → `ALL PLAYTHROUGHS PASSED`, 16+1 pixel-perfect
  képernyőkép. BUG-0001 – BUG-0007 javítva. Lásd `docs/systems/` és `DEVLOG.md`.
- **Tervezés:** T0 fejlődés (D-025 – D-029), T1 világ és lore (D-030, D-031), T2 tárgyak és gazdaság (D-032, D-033, D-040),
  T3 technikai architektúra (D-034, ARCHITECTURE A-010 – A-015), T4 karakter, T5 harc és PvP, T6 tartalom (D-035 – D-043),
  T7 közösség és házak (D-044, D-045; `SOCIAL_HOUSING.md` 3. változat, technikai terv: `TECH_ARCHITECTURE.md` 9.).
- **Javaslat kész, CD-döntésre vár:** T8 UI/UX (`UI_UX.md`), T9 művészeti irány 2.0 és hang (`ART_AUDIO.md`).

## Folyamatban
- A D-044 utáni összehangolás kész: a `SOCIAL_HOUSING.md` 3. változata, a `TECH_ARCHITECTURE.md` 9. (`775a768`) és a `UI_UX.md` 4.
  (`1b9f42c`) egymással konzisztens. A D-045 (2026-11-30) átvezetve a T7, TECH 9., UI 4., `ITEMS_ECONOMY.md` és
  `CHARACTER.md` 7.2 érintett pontjain. Nyitott: A-14.
- A 2026-11-30-i döntések (D-036 – D-044) többi összehangolása: lásd „Nyitott összehangolási feladatok”.

## Blokkolt
- **M1.E6 (CD-elfogadás)** és **M1.E2 (grafikai ellenőrzés az Art Bible alapján, GFX-011)**: nincs rögzített eredmény [ellenőrizendő].
- **F-002, F-003 (PixelLab-próbák, housing-mintacsomag):** a PixelLab-előfizetéstől függ (`ART_AUDIO.md` 9/8.).

## Döntésre vár (Creative Director)

Rövidítések: SH = `SOCIAL_HOUSING.md`, TECH = `TECH_ARCHITECTURE.md`, UI = `UI_UX.md`, AA = `ART_AUDIO.md`. A „Javaslat” oszlop a
tervdokumentum javaslata, nem döntés.

**T12 – Képességrendszer 2.0 (új, 2026-11-30):** a kérdések az `ABILITIES.md` 11. pontjában (Q1–Q10: erőtérkép, 2+2+1-es sáv – a D-026 módosítása, gyógyító végső, hordmódok, Vadásztáska, rejtett specializáció V1/V2/V3 – a D-024/D-028 sorsa, 16 pálya és Vándorrang 0–70, indulási kör 8+8 vs. 8+6+6, elemkő, ellenállás), az `ABILITIES_TECH.md` 10. pontjában (6 technikai kérdés) és az `ART_AUDIO.md` 10. pontjában (5 grafikai kérdés). Megjegyzés: a WD indulásra 6+6-ot javasol (tervezési okból), az AD szerint a 6+6 csak 1–2%-kal olcsóbb a 8+8-nál.

### Korábbi kérdések (M1, T2, T5)
| # | Kérdés | Javaslat | Forrás |
|---|---|---|---|
| 2 | Boss 128×128-as vászna mint a D-007 alóli kivétel | Elfogadás; jelenleg ideiglenesen használjuk | ART_BIBLE 6.5, GDD Q-005 |
| 3 | Billentyűkiosztás (WASD/nyilak, J/bal egér, K/Shift, E; a Space szabad) | Elfogadás (Lead Programmer); a T8 új javaslata: **KB-A** (lásd T8/1) | ARCHITECTURE 7., GDD Q-006 |
| 6 | Győzelmi feltétel: portál (lámpásoltár) vissza a faluba + „Győzelem!” | Elfogadás az M1-re | WORLD 6., GDD Q-009 |
| 9 | Manuális P1-ellenőrzések (GFX-011, ANI-007) | A CD kézi végigjátszása megtörtént; a két ellenőrzőlista a QA-ra vár | GDD Q-012 |
| 10 | Végleges cím | – | GDD Q-003 |
| 12 | Támadási jegyek: emelheti-e a nehézségi fokozat (Hősi) 3-ra a legfeljebb 2 egyszerre támadó ellenfelet? | A CD a 2-es szabályt fogadta el (D-039); a `COMBAT_PVP.md` 1. és 3.5 javaslata 3-ra emelné | GDD D-039 |
| 13 | Az aréna-statkiegyenlítés csak a rangsorolt arénára vagy minden arénára vonatkozik? | A javaslat: csak rangsorolt (`COMBAT_PVP.md` 5.4); a CD szövege: „PvP-aréna” [ellenőrizendő] | GDD D-038 |
| 14 | A 10v10-es csatamező-instance beletartozik-e a D-035 „aréna” fogalmába? | – [ellenőrizendő] | `COMBAT_PVP.md` 5.1 |
| 15 | Opt-in e-mail az ereklye halványulásáról: új külső szolgáltatás, az általános iránybeli elfogadás (D-043) elég-e | Külön CD-jóváhagyás (AGENT_RULES 3.) [ellenőrizendő] | `ITEMS_ECONOMY.md` 9. pont 4. |

Eldöntve (a korábbi számozás szerint): 1 (D-017), 4 (D-018), 5 (D-019), 7 (D-020, D-022), 8 (D-021), 11 (D-034); Q-013 (D-036),
Q-014 (D-037). A Q-015 nem CD-döntésre, hanem tesztre vár (lásd lent).

### T7 – házak és közösség (SH 10.)
| # | Kérdés | Javaslat | Forrás |
|---|---|---|---|
| ~~Q-017~~ | ~~A Unique kiállítása a házban~~ | **Eldöntve: D-045** – a Unique **szellemváltozata** kiállítható (statok nélkül, nem használható, nem átadható), a valódi tárgy a hordozónál marad. A maradék két javaslat **elfogadva: D-046** (a céhház trófeatermében is csak szellemváltozat; visszatéréskor az egykori hordozó emlékeként marad) | SH 6., 7., 10/11.; TECH 9.2.6; `ITEMS_ECONOMY.md` 3.3.5, 3.3.7 |
| ~~Q-018~~ | ~~Az 1 ház realmenként vagy fiókonként összesen értendő?~~ | **Eldöntve: D-045** – realmenként (szerverenként) 1, `UNIQUE (realm_id, account_id)` | SH 2.5, 10/2.; TECH 9.9/1. |
| ~~T7/3~~ | ~~Lakótárs: összeköltözhet-e két fiók egy házba?~~ | **Eldöntve: D-045** – nincs lakótárs; a „fiókonként egy aktív lakhely” (`parked`) javaslat tárgytalan | SH 2.5, 10/3.; TECH 9.8/23. |
| T7/4 | A fejlett műhely tartalma | **látvány + szociális funkciók** (többelemes műhely, 3 variáns, díszítés, mesterjel, Mester → Ágcsúcs → Hírnév; „Rendelj tőlem”, javítópad, házi inas); gazdasági bónusz nincs (D-023) | SH 4.4, 10/4. |
| T7/5 | A fenntartás összegei | Vándorkamra 0, **Kunyhó 60** (a T2-ben 120), Ház 300, Udvarház 600 arany/hét; elhanyagolt 2, alvó 8 hét után; mérés: TV-011 | SH 3.4–3.5, 10/5.; `ITEMS_ECONOMY.md` 5.3 |
| T7/6 | Hordozható szerszámzat és padbér | **hordozható szerszámzat, városi padbérrel** (a ház kényelem, nem gazdasági kényszer); mérés: TV-011 | SH 4.2, 10/6.; `ITEMS_ECONOMY.md` 4.5 |
| T7/7 | Ad-e a ház saját bónuszt (pl. „pihent” mesterség-XP)? | **semmit, ami csak a házban jár**; ha lesz pihenés-bónusz, a fogadó is adja | SH 10/7. |
| T7/8 | Bolti díszítő témák | **csak dísz-témák**, a díszkatalógus legfeljebb 20–40%-a, legalább 60% csak játékból; munkaállomás, fejlett műhely, trófea, tároló, modul, fokozat soha (D-033) | SH 5.7, 10/8. |
| T7/9 | A „forgatás” értelmezése | **90°-os, előre rajzolt irányok + tükrözés** (a szabad szög a D-009-et sértené) | SH 5.1, 10/9. |
| T7/10 | Céhméret és versengés | **3 fős alapítás**, ingyenes Céhterem, 100 fő (mérés után 200), nem harci versengés (D-035) | SH 7., 8.2, 8.6, 10/10. |

A GDD-ben: Q-017 és Q-018 (eldöntve: D-045), Q-019 (T7/4 – T7/10 összesítve; a T7/3 eldöntve: D-045), Q-020 (TECH 9.9/2–5).

### T7 – technika (TECH 9.9)
| # | Kérdés | Javaslat (Lead Programmer) | Forrás |
|---|---|---|---|
| ~~9.9/1~~ | ~~A ház egyediségi kulcsa~~ | **Eldöntve: D-045** (= Q-018, realmenként egy) | TECH 9.9/1. |
| 9.9/2 | Kié a név és a címer a homlokzaton? | a ház neve és címere a fiók házáé; mellette opcionálisan egy képviselő karakter; a többi karakter nem jelenik meg (alt-adatvédelem) | TECH 9.1.5, 9.9/2. |
| 9.9/3 | Szerkesztési modell: szerveroldali vázlat egy tranzakciós mentéssel; elfogadható-e, hogy a nem mentett vázlat kapcsolatbontáskor elvész? | **igen**; a mentett állapot és az utolsó 5 mentés visszaállítható | TECH 9.3.2–9.3.3, 9.9/3. |
| 9.9/4 | Homlokzat a külvilágban: nézőfüggő homlokzat-helyek kártyaadattal, nem élő épület | **elfogadás**; a kiválasztási sorrendet a World Designer javasolja (SH 11.) | TECH 9.1.5, 9.9/4. |
| 9.9/5 | A szűk technikai prototípus (egy szoba, „helyi szerver” mód) jóváhagyása és ütemezése | a mintacsomag után vagy azzal párhuzamosan, helykitöltő grafikával; 3–5 agent-feladat; **a CD külön indítsa el** | TECH 9.7.2, 9.9/5. |

### T8 – UI/UX (UI 10.)
| # | Kérdés | Javaslat | Forrás |
|---|---|---|---|
| T8/1 | Billentyűkiosztás (a Q-006 frissítése): KB-A (egér + Q/E/R/F, interakció G) vagy KB-B (1–5, E marad) | **KB-A**, Space kitéréssel, minden átállítható, csak billentyűzetes presettel | UI 6., 10/1.; GDD Q-006 |
| T8/2 | UI-skála: U1 (UI = játékpixel) + U2 (nagy szöveg betűváltással), vagy U3 (külön, sűrűbb UI-réteg) | **U1 + U2 induláskor**; U3 csak később, külön döntéssel | UI 10/2. |
| T8/3 | Egész számú nagyítás (2×/3×) a menükben mint „mixel”-kivétel | **igen**, de csak harcon kívüli menükben | UI 10/3. |
| T8/4 | Pixelfont: saját vagy kész OFL/CC0 font | **saját**, 3 méret, teljes magyar ékezetkészlettel | UI 10/4. |
| T8/5 | Kontroller induláskor | **a menük fókusz-navigációja igen, a harc nem** | UI 10/5. |
| T8/6 | Mutassa-e a stílusablak a felfedezetlen stílusok számát („3/10”)? | **nem** | UI 10/6. |
| T8/7 | Képernyőn kívüli fenyegetésjelző (legfeljebb 2 nyíl) | **igen** | UI 10/7. |
| T8/8 | HUD-alapértékek: sebzésszámok, mások effektjei 6 fő felett csökkentve, elrejthető játékoskeret | **igen**, mind átállítható | UI 10/8. |

### T9 – művészeti irány és hang (AA 9.)
| # | Kérdés | Javaslat | Forrás |
|---|---|---|---|
| T9/1 | Stílushorgony | **H-3 hibrid:** 3 irány PixelLabbal (~600 gen), a CD választ, utána emberi polírozás | AA 2., 9/1. |
| T9/2 | Paper-doll architektúra | **B horgonyos hibrid**, a P1-próba sikere után véglegesítve | AA 3., 8.2, 9/2. |
| T9/3 | Testalkatok száma | **2**, ha a P1 ≤ 1,5 perc/kocka; különben 1 az alfára | AA 9/3. |
| T9/4 | Felső test és láb szétválasztása | **F-0 nincs**; F-1, ha a mozgás- és célzásteszt csúszást mutat (TV-002, TV-003) | AA 9/4. |
| T9/5 | Prototípus-art | **helykitöltő**, régiónkénti cserével | AA 9/5. |
| T9/6 | Telegraph-nyelv | **szín = veszély, perem és textúra = Erő** | AA 4., 9/6. |
| T9/7 | Hang és zene | **hibrid:** ember a fő- és régiótémákra, PixelLab/AI a tömeg-SFX-re, saját szintézis a telegraph- és UI-hangokra | AA 7., 9/7. |
| T9/8 | Előfizetés és kézi kapacitás | **Artisan a tervezés lezárása után**, 8–9 hónapnyi kerettel; a béta előtt részidős takarító-pixelartist. Ettől függ az F-002 és az F-003 | AA 8.4, 9/8. |

## Tesztelésre vár
A mérést vagy playtestet igénylő kérdések listája, a mérőszámokkal, a mérföldkővel, a felelőssel és a döntési szabállyal:
**`GDD.md` 6.1 „Tesztelésre váró kérdések”** (TV-001 – TV-012), a függő munkákkal együtt (F-001 – F-003). Kiemelve:
- **TV-001** – mana / Fókusz vs. csak cooldown (Q-015): M3 előtt nem véglegesíthető (D-042).
- **TV-002 – TV-004** – a 8 irányú mozgás, az egeres célzás és a harcérzet külön tesztje (D-042).
- **TV-005** – a 0,45 s-os PvP-előrejelzés mérése (D-038).
- **TV-010 – TV-012 (D-044)** – a házi termelés hozamkerete (≤ 15–20%), a házfenntartás terhe és a padbér-egyenérték, a ház-instance
  terhelése (100–200 ház / vCPU, 2–5 MB / ház).
- **F-001** – a grafikai költségbecslés újraszámolása – **kész** (`ART_AUDIO.md` 8.2); az F-002 próba pontosítja.
- **F-002** – PixelLab-próbák (rétegezett paper doll, szobagenerálás). **F-003** – housing-mintacsomag (30–40 bútor, egy teljes ház,
  8 munkaállomás, kert; SH 5.8 P-1 – P-13, TECH 9.7.1 V1 – V10). Mindkettő a PixelLab-előfizetés után; az F-003 1. lépése
  összevonható az F-002 szobapróbájával.

## Nyitott összehangolási feladatok (nem CD-döntés)
A 2026-11-30-i döntések után maradt ellentmondások. A Technical Writer ezeket nem oldotta fel, mert a gazda-dokumentum másé,
vagy érdemi tervezést igényelnek.

| # | Mi | Hol | Felelős |
|---|---|---|---|
| A-1 | Az Art Bible rögzített döntései között „Irányok: 4” – hivatkozás a D-036-ra (végleges cél 8 irány, M3-ban 4 irányú sprite); a CD jóváhagyása a D-036-tal megvan | `ART_BIBLE.md` 2. | Art Director |
| A-2 | Az Input Map („4 irányú mozgás, nincs átló”) és az A-015 (a PvP ≥ 0,45 s hiányzik) – hivatkozás a D-036-ra és a D-038-ra | `ARCHITECTURE.md` 7., A-015 | Lead Programmer |
| A-3 | A `mastery_scaling.damage_pct_per_level: 2.0` példa nyers sebzést adna (D-025, D-037) – csere | `PROGRESSION_TECH.md` 1.2 | Lead Programmer |
| A-4 | Egeres célzás az M3-ban: a `PROGRESSION_TECH.md` 1.2 szerint nem része az M3-nak, a D-042 külön célzástesztet kér (TV-003) | `PROGRESSION_TECH.md` 1.2, `PROGRESSION.md` 6. pont 8. | Lead Programmer + koordinátor (T11) |
| A-5 | A Mélyülő 1–10 tartalma: a `COMBAT_PVP.md` 3.5 heti forgó módosítókat és szigorúbb puha időkorlátot ír, a `CONTENT.md` 3.3 fonatjegyeket és „időkorlát nincs”-et (a név már egységes, lásd „Feloldva”) | `COMBAT_PVP.md` 3.5, `CONTENT.md` 3.3 | World Designer + Lead Programmer |
| A-6 | A D-031 tartalmi formái két néven: Fonatemlék, Parázsálom, Krónikacsarnok, Visszhanghét vs. visszhang-instance, krónikatárlat, emlékszilánk; az „Emlékszilánk” és az „Emlékfoszlány” angolul egyaránt *Memory Shard* | `WORLD_LORE.md` 8., 13.2; `CONTENT.md` 5.2, 10.; `CHARACTER.md` 10. | World Designer |
| A-7 | Az ingyenes karakterhelyek száma (4 vs. 6), és hogy a fiókszintű alt-segítség (+50% mesteri XP, közös Vándornapló-tudás) összefér-e a D-040-nel. **Részben feloldva:** a ház sora kész (`CHARACTER.md` 7.2: fiók, realmenként 1, D-044, D-045) | `CHARACTER.md` 7.1–7.2, `ITEMS_ECONOMY.md` 6.6 | World Designer (T10) |
| A-8 | Az 5 régiós indulás pontos régiólistája („I–IV + a Mélység első rétege” vs. „a Dérbérc és a teljes Mélység évadokban”) | `CONTENT.md` 8.2, 9. pont 8. | World Designer + koordinátor (T11) |
| A-9 | PvP-zónás és céhháborús szövegek a D-035 után (a döntési táblák jelölve, a törzsszöveg nem átírva): `COMBAT_PVP.md` 5.1–5.3, 5.5; `CHARACTER.md` 5.2 (H-C); `ITEMS_ECONOMY.md` 7. | lásd ott | Lead Programmer + World Designer |
| A-10 | Edra sora „büntetés nélküli újraéledést” ígér; a H-A (kopás) irányként elfogadva (D-043) | `WORLD.md` 5. | World Designer |
| ~~A-11~~ | **Feloldva (`775a768`).** Az állomás-állapotfüggvény: elhanyagolt vagy alvó házban is „dolgozik”/„kész”, ha van nyitott munka; „hideg” csak tétlenül (SH 9/12.) | TECH 9.4.1 | Lead Programmer |
| ~~A-12~~ | **Feloldva (`1b9f42c`).** A fejlett műhely a **fiók** mesterfokait követi (≤ 3, D-044), a UI 9/8. kérdése ezzel megválaszolt; a 4. szakasz hivatkozásai még a SH régi (közös utcás) változatára mutatnak (SH 9/13.) | UI 4., 9/8–9. | Art Director + Lead Programmer |
| ~~A-13~~ | **Feloldva (`775a768`).** A 9. fejléce és a 9.8 eltéréslistája a SH-t „átdolgozás alatt”-ként, a 2. változat szerint írja le; a 3. változat mind a tíz eltérést átvette (SH 9/11.) | TECH 9., 9.8 | Lead Programmer |
| A-14 | Időigényes-e a gyártás (TECH 9.4.1 [NY]); a ház mindkét esetben működik (SH 9/14.) | `ITEMS_ECONOMY.md` 4. | World Designer (T2), később |

**Feloldva (2026-11-30):**
- A „Mítikus” név minden tervdokumentumból kivezetve (D-041); a `UI_UX.md` 9/7. sora „Megoldva”. A szó már csak a GDD D-041 sorában
  szerepel, a kivezetés tényeként.
- A ház sora a karakter–fiók táblában: `CHARACTER.md` 7.2 → „fiók (D-044)” (SH 9/6.).
- A ház és a céhház szétválasztása az adatmodellben: `TECH_ARCHITECTURE.md` 3.5, 4.2 (`50e9869`; SH 9/7.).
- A T2 házas szövegei a D-044-hez igazítva (fokozatnevek, a Unique kiállítása [NY] – ezt a D-045 zárta –, a szerszámzat és a Kunyhó-fenntartás [J]):
  `ITEMS_ECONOMY.md` (SH 9/1–4.).
- A négy házfokozat neve a `WORLD.md` szójegyzékében, a D-044-gyel egyezően (fiókonként egy ház).
- A D-045 átvezetése (Q-017, Q-018, lakótárs): GDD, SH 0., 2.5, 2.6, 3.4, 5.9, 6., 7., 9., 10., 12.; TECH 9. fejléc, 9.0, 9.2.1, 9.2.6, 9.4.4, 9.5,
  9.8, 9.9; UI 0., 4.; `ITEMS_ECONOMY.md` fejléc, 0., 3.3.5, 9.; `CHARACTER.md` 7.2. A TECH 9.8/23. (lakótárs) és a „fiókonként egy
  aktív lakhely” / `parked` javaslat: elvetve (D-045).

## Ismert kockázatok és megjegyzések
- Részletesen: `docs/reports/M1/M1_REPORT.md` 9. pont.
- A QA Bash-hook heurisztikus. A garanciát a worktree-elkülönítés és az integrációs kapu adja (AGENT_RULES 2.1). A QA-t a koordinátor
  mindig explicit worktree-vel indítja, mert az első futásnál a frontmatter `isolation` beállítása nem érvényesült.
- GitHub Actions: Node 20 elavulási figyelmeztetés (az actionök frissítése később).
- A D-043 sok javaslatot „irányként” fogad el: ezek nem végleges számok. Ahol egy szám a QA mérésétől függ, a tervdokumentum ezt jelzi.
- A D-044 számai (méretek, keretek, fenntartás, hozamkeret, ±16 px eltolás) a tervdokumentumokban javaslatok [J]; a végleges
  értékeket a mérés (TV-010 – TV-012, F-003) és a CD dönti el.
