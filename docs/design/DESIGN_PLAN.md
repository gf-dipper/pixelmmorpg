# Tervezési térkép – „papíron előbb mindent”

> **Tulajdonos:** koordinátor. **Indult:** 2026-11-30, a CD kérésére: a PixelLab-előfizetés előtt a játék minden
> fontos rendszerét papíron megtervezzük, és csak utána építünk.
>
> **Módszer:** minden témához egy tervdokumentum készül (`docs/design/<TÉMA>.md`). Mindegyik 2–3 változatot ad
> előnyökkel, hátrányokkal, példákkal és egy javaslattal, a végén pedig rövid, eldönthető kérdéseket a CD-nek.
> A CD döntései a GDD-be kerülnek (D-xxx). A témák csomagokban haladnak, csomagonként legfeljebb 3, hogy a
> kérdések kezelhetők maradjanak.

## A témák és a sorrend

| # | Téma | Dokumentum | Írja | Függ ettől | Állapot |
|---|---|---|---|---|---|
| T0 | Karakterfejlődés (képességek, iskolák, stílusok) | `PROGRESSION.md`, `PROGRESSION_TECH.md` | WD + LP | – | ✅ D-025 – D-029; Q-013: D-036, Q-014: D-037, Q-016: D-030; Q-015 tesztelésre vár (GDD 6.1, TV-001) |
| **1. csomag – alapok** | | | | | |
| T1 | **Világ és lore** – kozmológia, kontinensek, régiók, frakciók, népek/fajok, történelem, a fő konfliktus, régiók szintsávjai | `WORLD_LORE.md` | WD | – | ✅ D-030, D-031; a többi javaslat irányként (D-043) |
| T2 | **Felszerelés, crafting és gazdaság** – tárgytípusok, ritkaság, statok, tartósság, Unique tárgyak (pillér 7), gyűjtés és mesterségek, pénznem, NPC-árusok, játékospiac, árukivonás (gold sink), Buy-to-Play elvek | `ITEMS_ECONOMY.md` | WD | T0 | ✅ D-032, D-033, D-040; a többi javaslat irányként (D-043) |
| T3 | **MMO technikai architektúra** – hálózati modell (P-003), szerver és backend, adatbázis (P-004), régiók/zónák/instance-ok, skálázás, mentés, csalás elleni védelem, interest management, telegraph és késleltetés (D-013) | `TECH_ARCHITECTURE.md` | LP | T0 | ✅ elfogadva (D-034, ARCHITECTURE A-010 – A-015) |
| **2. csomag – karakter és játékmenet** | | | | | |
| T4 | **Karakter** – létrehozás és megjelenés, népek, globális szint (Q-014), statok, erőforrás (Q-015), halál és büntetés a teljes játékban (D-014 csak a prototípusé) | `CHARACTER.md` | WD + LP | T0, T1 | ✅ (D-036 – D-042) |
| T5 | **Harc és PvP** – PvE-mélység (elit, boss-mechanikák), PvP-formák (aréna, nyílt világ, zónák, beleegyezés), egeres célzás és sprite-irányok (Q-013), státuszhatások | `COMBAT_PVP.md` | LP + WD | T0, T3 | ✅ (D-035, D-036 – D-042) |
| T6 | **Tartalom** – küldetések, dungeonök, raidek, világfőnökök, események, felfedezés, régiók tartalomsűrűsége, NPC-társak (D-023), endgame és horizontális fejlődés (pillér 11) | `CONTENT.md` | WD | T1, T4 | ✅ (D-036 – D-042) |
| **3. csomag – közösség és élmény** | | | | | |
| T7 | **Közösség** – csapat, céh, céhház, saját ház (pillér 5), hírnév, címek, szervertörténelem (pillér 8), chat, barátok | `SOCIAL_HOUSING.md` (+ `TECH_ARCHITECTURE.md` 9.) | WD + LP | T2, T3 | ✅ D-044, D-045 (fiókonként és realmenként 1 ház, Unique szellemváltozat, nincs lakótárs); nyitott kérdések: `SOCIAL_HOUSING.md` 10. és `TECH_ARCHITECTURE.md` 9.9 (GDD Q-019, Q-020); a teljes housing-implementáció még nem indul |
| T8 | **UI/UX** – HUD, hotbar (5 hely), inventory, képességfák, térkép, párbeszéd, menük, 640×360-as olvashatóság, billentyű- és kontrollerkiosztás (Q-006) | `UI_UX.md` | AD + LP | T0, T4–T7 | ✅ kész, CD-döntésre vár (10. pont) |
| T9 | **Művészeti irány 2.0 és hang** – PixelLab-pipeline, stílushorgony, 8 irány, effektek (vfx_workbench), régiónkénti vizuális nyelv, zene és hangeffektek | `ART_AUDIO.md` | AD | T1, T5 | ✅ kész, CD-döntésre vár (9. pont); 8 irányú pipeline (D-036), költségbecslés a rétegezett felszereléssel (8.2, F-001) |
| T12 | **Képességrendszer 2.0** – 8 elem (Tűz, Víz, Föld, Levegő, Villám, Jég, Fény, Árnyék), 8 fegyver, 8 kiegészítő, reakciók, végső képességek, a rejtett specializáció stílusok nélkül (a CD ötlete, 2026-11-30) | `ABILITIES.md`, `ABILITIES_TECH.md`, `ART_AUDIO.md` 10. | WD + LP + AD | T0, T5, T9 | ✅ javaslat kész, CD-döntésre vár (`ABILITIES.md` 11.: Q1–Q10; `ABILITIES_TECH.md` 10.; `ART_AUDIO.md` 10.) |
| **4. csomag – kiadás** | | | | | |
| T10 | **Üzlet és kiadás** – Buy-to-Play ár, kiegészítők és DLC, platformok (Steam, web), alfa/béta menet, szerverüzemeltetés költsége, közösségépítés | `BUSINESS.md` | TW + LP | T3, T7 | ⏳ |
| T11 | **Fejlesztési ütemterv** – mérföldkövek M2-től a kiadásig a fenti döntések alapján | `ROADMAP.md` (frissítés) | koordinátor + TW | minden | ⏳ |

## Szabályok
- Minden dokumentum magyarul készül, tömören, példákkal; a számok javaslatok.
- Új név vagy kánonelem csak „Javaslat – CD-jóváhagyásra vár” jelöléssel kerülhet be.
- Ha egy javaslat egy meglévő döntéssel (D-xxx) ütközik, a dokumentum ezt jelzi; csendben nem írja felül.
- A tervezés alatt nem írunk játékkódot.
- A CD 2026-11-30-i döntése után (D-042) a mérést vagy playtestet igénylő kérdések a `GDD.md` 6.1 „Tesztelésre váró kérdések”
  táblájába kerülnek; ezeket papíron nem véglegesítjük.
