# Game Design Document (GDD)

> **Tulajdonos:** Creative Director. A Technical Writer csak a CD kimondott döntéseit rögzíti. Az agentek javaslatot tehetnek.
> **Munkacím:** *PixelMMORPG* (a végleges cím még nincs eldöntve)
> **Utolsó frissítés:** 2026-11-29

## 1. Összefoglaló

Hosszú távú, multiplayer **fantasy MMORPG** részletgazdag, anime stílusú pixel arttal, klasszikus top-down 2D RPG
perspektívában. A játék a szabad karakterfejlődésre, egy hatalmas, felfedezhető világra és a szerver közösségének
közös történelmére épül. A gazdasági modell **Buy to Play**, fizetős játékelőnyök nélkül.

## 2. Rögzített döntések (csak CD-jóváhagyással módosítható)

| # | Döntés | Érték | Dátum |
|---|---|---|---|
| D-001 | Műfaj | Hosszú távú, multiplayer fantasy MMORPG | 2026-11-29 |
| D-002 | Grafika | Detailed anime-style pixel art | 2026-11-29 |
| D-003 | Kamera | Valódi top-down, klasszikus 2D RPG perspektíva | 2026-11-29 |
| D-004 | Karakterarányok | Anime, **nem chibi** | 2026-11-29 |
| D-005 | Környezet | Részletgazdag, moduláris pixel art | 2026-11-29 |
| D-006 | Alap tile méret | 32×32 px | 2026-11-29 |
| D-007 | Karaktervászon | 64×64 px (kiinduló érték, prototípussal validálandó) | 2026-11-29 |
| D-008 | Animációs irányok | Kezdetben 4 irány (le, fel, balra, jobbra) | 2026-11-29 |
| D-009 | Renderelés | Pixel-perfect, nearest-neighbor | 2026-11-29 |
| D-010 | Motor és nyelv | Godot 4.7.2 Stable, csak GDScript (C# nem) | 2026-11-29 |
| D-011 | Üzleti modell | Buy to Play, pay-to-win nélkül | 2026-11-29 |
| D-012 | Fejlesztési sorrend | Előbb a stúdió-infrastruktúra, utána a vertical slice. A teljes MMORPG még nem indul. | 2026-11-29 |
| D-013 | Harcmodell | **Valós idejű akcióharc**, pozicionálásra és reflexekre építve. **Tab-target rendszer nincs.** | 2026-11-29 |
| D-014 | Halálbüntetés (prototípus) | Nincs: újraéledés a városban, tárgy- és XP-veszteség nélkül | 2026-11-29 |
| D-015 | Belső felbontás és renderelő | 640×360, Godot Compatibility renderer, pixel-perfect, nearest, egész számú skálázás. Ellenőrizendő 1280×720 és 1920×1080 felbontáson. | 2026-11-29 |
| D-016 | Paletta | A 71 színű alappaletta a kezdeti standard. **Nem végleges korlát:** biomok, mágikus effektek és egyedi környezetek kiegészítő palettát kaphatnak (`ART_BIBLE.md` 4. pont). | 2026-11-29 |
| D-017 | Karakter ↔ környezet méretrend | **B+** (méretarány-tanulmány, `art/review/scale_study.png`): a karakter marad (64×64 vászon, ~49 px), a környezet a karakterhez képest túlméretezett – fák ~2–3 tile magasak, ajtó ~1,5 tile, házfal ~2 tile + tető, propok derék–váll magasságig; kiemelt elemek (Örökmécses, falu főépülete, néhány öreg fa, kriptabejárat) C-méretet kapnak. A 32×32-es tile (D-006) és a 64×64-es vászon (D-007) marad. | 2026-11-29 |
| D-018 | Mozgási sebesség | **120 px/s** (60 Hz-en pontosan 2 px/tick, egyenletes pixel-lépés) | 2026-11-29 |
| D-019 | Nevek és világ-keret (M1) | A World Designer javaslata elfogadva: Aldmor világ, Mohaszél régió, „fény kontra micélium”; Lámpásvölgy, Suttogó Rengeteg, Spórakripta, Micéliumszentély; Spórás, Kriptaspórás, Spóraanya; Edra, Halvard, Liss | 2026-11-29 |
| D-020 | Boss-harc hossza | A CD szerint a 450 HP-s Spóraanya-harc túl rövid. Cél: a QA-tesztterv 60–120 s-os sávja átlagos játékossal. A pontos értéket a QA mérése után a World Designer hangolja (`creatures.json`). | 2026-11-29 |
| D-021 | Gyógyulás (M1) | A CD kérésére a koordinátor döntötte el: (1) az Örökmécses közelében teljes gyógyulás; (2) harcon kívüli regeneráció: 6 s sebződés és támadás nélkül után 2 HP/s; (3) harc közben nincs gyógyulás. Az értékek a `game/data/player.json`-ban hangolhatók. | 2026-11-29 |
| D-022 | A spórás erősítése | A spórás sebzése 8 → 12 (BAL-002; a CD könnyűnek találta a játékot) | 2026-11-29 |
| D-023 | „Segítség előny, nem feltétel” | A 4. pillér átfogalmazva: minden lényeges tartalom (történet, fejlődés, a legtöbb dungeon) egyedül is teljesíthető, a dungeonök a résztvevők számához igazodnak; a csoportos tartalom (raid, világfőnök) bónusz, a világfőnök nyílt esemény; a crafting-specializáció értékes, de nem kötelező (NPC-tartalék, a játékospiac jobb árat és ritkább árut ad); kevés játékos esetére bérelhető NPC-társak. | 2026-11-30 |
| D-024 | Karakterfejlődés iránya | Nincs kaszt. A felszerelés határozza meg a képességeket (fő fegyver + kiegészítő + szabad hely, kevés aktív képességhely), harcon kívül bármikor váltható, a fejlődés fegyvernemenként/iskolánként megmarad (horizontális). A rejtett specializációk felfedezhető, fel- és letehető **stílusok** (kombinációkból és titkokból nyílnak), nem bezárt kasztok. A részleteket a fejlődési tervdokumentum (TASK-D1) és a CD választása dönti el. | 2026-11-30 |
| D-025 | Fejlődési rendszer | A `docs/design/PROGRESSION.md` **B változata**: fő fegyver (2 hely) + kiegészítő (1 hely) + 2 szabad hely bármely mágiaiskola képességeinek; **iskolánkénti kis képességfák** (5–8 csomópont) mutatják a mesteri szintet, amely használatból nő és szélességet ad, nem nyers sebzést. Később ritka/Unique fegyverek módosíthatják a képességeket. 3 mentett összeállítás, harcon kívül bárhol váltható. | 2026-11-30 |
| D-026 | Aktív képességhelyek | **5** (2 fegyver + 1 kiegészítő + 2 szabad), plusz alaptámadás, kitérés és stílus | 2026-11-30 |
| D-027 | Gyógyítás harc közben | **Képességből igen** (pl. Mécsesfény). A D-021 passzív regenerációja továbbra is csak harcon kívül működik. | 2026-11-30 |
| D-028 | Stílusváltás | Stílust **csak az Örökmécsesnél**, szertartásként lehet felvenni és cserélni (fegyver és képességek: harcon kívül bárhol) | 2026-11-30 |
| D-029 | Célzás | **Egérrel, szabad irányban** (nem csak 4 irányba). A mozgás és a sprite-irányok külön kérdés (lásd Q-013). | 2026-11-30 |
| D-030 | Kozmológia és a világ pillérei | **A Három Erő** (Láng, Fonat, Dér; egyik sem jó vagy gonosz), a **kötött vándorok** (a játékosok), a **Szerverkrónika** és az **Elnyelt Korok Unique ereklyéi** a világ alapvető pillérei (`docs/design/WORLD_LORE.md`). A **micélium erkölcsileg semleges, titokzatos erő**, nem egyszerű gonosz fertőzés. A T1 többi javaslata irányként elfogadva: Elmora 7 régióval (munkaverzió), csak ember 5 kultúrával, a micélium csak stílus (Q-016, frakció nélkül), magyar forrásnevek + átköltött angol, kulcsalapú lokalizáció. | 2026-11-30 |
| D-031 | Szerverdöntések a régiókról | A közösség döntései alakítják a régiók történetét, de **véglegesen nem zárhatnak ki tartalmat**: a korábbi régióállapotok más módon (pl. emlékek, instance-ok, krónika) továbbra is felfedezhetők. | 2026-11-30 |
| D-032 | Tárgy- és gazdasági irány | A T2 javaslatai irányként elfogadva (`docs/design/ITEMS_ECONOMY.md`): hibrid ritkaság (minőség 1–5 + 0–2 jegy, képességmódosító csak Nevezetes/Unique tárgyon), javítható kopás, hibrid kötődés, 2 mesterfokú mesterség, standok + szerverszintű piactábla, 1 arany + kötött hírnév-jelvények. Pontosítandó (CD-kérés): a Unique-visszatérés biztonsági szabályai és tulajdonosi figyelmeztetése, a valódi gazdasági specializáció fenntartása, konkrét pénznyelő-rendszer. | 2026-11-30 |
| D-033 | Fizetős bolt | **Kizárólag kozmetikai tárgyak és karakterhelyek.** Nincs fizetős erő, nincs játékbeli előny (kényelmi előny sem), prémium valuta soha. (A kiegészítők mint önálló Buy-to-Play megvásárlások a T10 kérdése.) | 2026-11-30 |
| D-034 | MMO technikai architektúra | A T3 javaslatai elfogadva (`docs/design/TECH_ARCHITECTURE.md`): Godot headless zónaszerverek + Nakama OSS + PostgreSQL, a Nakama-modul TypeScript (szűk kivétel az A-002 alól), Hetzner EU, asztali elsődleges platform, CCU-célok és hálózati telegraph-szabály. Rögzítve: ARCHITECTURE A-010 – A-015. | 2026-11-30 |
| D-035 | PvP formája | **Csak párbaj és aréna** (mindkettő önkéntes). **Nincs PvP-zóna, nincs nyílt világú PvP és nincs céhháború.** Következmény: PvP-ben sehol nincs tárgy- vagy alapanyag-vesztés (a T4/T5 PvP-zónás veszteség-javaslata elvetve). A céhek közötti versengés nem harci formái (rangsor, közös projektek, raid-elsőség) a T7-ben. | 2026-11-30 |

## 3. Játéktervezési pillérek

1. **Szabad karakterfejlődés:** nincs előre kiválasztott kaszt. A karakter abból fejlődik, amit csinál.
2. **Hatalmas, felfedezhető fantasy univerzum:** a felfedezés önmagában is jutalom.
3. **Rejtett specializációk:** a játékosok által felfedezhető **stílusok** (D-024), amelyeket a közösség térképez fel; fel- és letehetők, nem zárnak be.
4. **Mély crafting- és mesterségrendszer:** a specializáció értékes és korlátozott, de nem kötelező. **A segítség előny, nem feltétel** (D-023): a játékosok együttműködése jutalmazott, egyedül is lehet haladni.
5. **Házak és céhházak:** fejleszthető saját házak és közösségi céhházak.
6. **Játékosok közötti kereskedelem:** a gazdaság a játékosokra épül.
7. **Unique tárgyak:** szerverenként egyetlen példányban megszerezhető, egyedi tárgyak.
8. **Hírnév és szervertörténelem:** hírnév, egyedi címek és szervertörténelmi eredmények (például „elsőként legyőzte…”).
9. **Mély PvE és PvP:** mindkettő teljes értékű játékmód.
10. **Dungeonök, raidek, világfőnökök:** csoportos kihívások több nehézségi szinten.
11. **Horizontális fejlődés a maximális szint után:** szélesebb lehetőségek, nem csak nagyobb számok.
12. **Tisztességes üzleti modell:** Buy to Play, fizetős előny nélkül.

## 4. Rendszerek (áttekintés – részletek később, rendszerenként külön specifikációban)

| Rendszer | Állapot | Megjegyzés |
|---|---|---|
| Mozgás (4 irány) | Vertical slice (M1) | |
| Harc (alap) | Vertical slice (M1) | Valós idejű akcióharc (D-013), lásd 5.1 |
| Statisztikák és szabad fejlődés | Koncepció | Pillér 1–3 |
| Crafting és mesterségek | Koncepció | Pillér 4 |
| Házak és céhházak | Koncepció | Pillér 5 |
| Kereskedelem | Koncepció | Pillér 6 |
| Unique tárgyak | Koncepció | Pillér 7 |
| Hírnév, címek, szervertörténelem | Koncepció | Pillér 8 |
| PvP | Koncepció | Pillér 9 |
| Dungeon, raid, világfőnök | Egy dungeon és egy boss: M1 | Pillér 10 |
| Multiplayer és szerver | Koncepció | Architektúra: `ARCHITECTURE.md` |

## 5. Vertical slice (M1) – játékmenet-terv

Részletes elfogadási kritériumok: `ROADMAP.md` → M1.

- Egy játszható karakter, négyirányú mozgással és animációval.
- Alapvető harc: támadás, sebzés, HP, halál vagy újraéledés, ellenség-AI.
- Helyszínek: **kisváros** → **erdő** → **dungeon** → **boss**.
- Cél: a grafikai pipeline, a Godot-integráció és az agentek együttműködésének bizonyítása, nem tartalommennyiség.
- A karaktert először önállóan validáljuk (vászonméret, olvashatóság, animáció), és csak utána integráljuk Godotba.

### 5.1 Harc a prototípusban (D-013)
- **Irányított normál támadás:** a karakter abba az irányba üt, amerre néz (4 irány).
- **Külön támadási hitbox:** a támadás egy rövid ideig aktív, a karakter előtti területen lévő hitbox. A sebezhető terület (hurtbox) ettől külön van.
- **Kitérés (dodge):** rövid, gyors elmozdulás a mozgás irányába, rövid sérthetetlenséggel és saját cooldownnal.
- **Sebzés és sérülési visszajelzés:** HP, villanás vagy színváltás találatkor, hátralökés, sebzésszám.
- **Támadási cooldown:** a támadások között minimális idő telik el.
- **Ellenfél:** egy egyszerű ellenfél (járőrözés, üldözés, támadás), plusz a dungeon végén egy boss.
- **Halál:** újraéledés a városban, büntetés nélkül (D-014).
- Az értékek (HP, sebzés, cooldownok) adatfájlban vannak (`game/data/`), a QA balanszszimulációja alapján hangoljuk őket.

## 6. Nyitott tervezési kérdések (CD-döntésre vár)

| # | Kérdés | Javaslat | Állapot |
|---|---|---|---|
| Q-001 | Harcmodell | – | **Eldöntve:** D-013 |
| Q-002 | Halálbüntetés mértéke (prototípus) | – | **Eldöntve:** D-014 (a végleges játékban újra kell tárgyalni) |
| Q-003 | Végleges cím | – | Nyitott |
| Q-004 | A 64×64-es karaktervászon elfogadása (D-007 validálása, M1.B2) | Maradjon; a kardív külön effekt-sprite, nem nagyobb vászon (Art Director, `ART_BIBLE.md` 9.) | **Eldöntve:** D-017 (a 64×64-es vászon marad) |
| Q-005 | A boss 128×128-as vászna mint a D-007 alóli kivétel | Elfogadás; az M1-ben ideiglenesen használjuk (`ART_BIBLE.md` 6.5) | Nyitott |
| Q-006 | Billentyűkiosztás: WASD/nyilak, J/bal egérgomb (támadás), K/Shift (kitérés), E (interakció); a Space szabad | Elfogadás (Lead Programmer, `ARCHITECTURE.md` 7.) | Nyitott |
| Q-007 | Mozgási sebesség: 120 px/s (a QA célja 80–100 px/s) | 120 px/s: 60 Hz-en pontosan 2 px/tick (Lead Programmer, `ARCHITECTURE.md` 9.1) | **Eldöntve:** D-018 |
| Q-008 | Nevek és világ-keret (Aldmor, Mohaszél, a helyszínek, lények és NPC-k nevei) | A World Designer javaslata (`WORLD.md` 2.1, 3–5.) | **Eldöntve:** D-019 |
| Q-009 | Győzelmi feltétel az M1-ben: a boss halála után a lámpásoltár (portál) visszavisz a faluba | Elfogadás az M1-re (`WORLD.md` 6.) | Nyitott |
| Q-010 | Boss-harc hossza és a spórás sebzése (BAL-002/003: ~22,7–37,9 s vs. 60–120 s; 13 vs. 6–10 találat) | Spóraanya HP 1000–1100 (vagy 800 + 1,4 s cooldown), spórás sebzés 11–12; vagy az eltérés elfogadása (QA, `docs/qa/reports/2026-11-29-m1-e2e.md` 6.) | **Eldöntve:** D-020 és D-022 |
| Q-011 | Gyógyulás az M1-ben (most csak a halál tölti vissza a HP-t) | Az Örökmécses gyógyítson, vagy harcon kívüli regeneráció (QA) | **Eldöntve:** D-021 |
| Q-012 | Manuális P1-ellenőrzések az M1-ben (emberi végigjátszás, GFX-011, ANI-007) | Elvégzés vagy CD által elfogadott elhagyás (QA) | **Részben:** a CD kézi végigjátszása megtörtént (többször, 0 halál; a támadások könnyen kiismerhetők); a GFX-011/ANI-007 ellenőrzőlista a QA-ra vár |
| Q-013 | Mozgás és sprite-irányok az egeres célzás mellett (D-029): marad-e a 4 irányú mozgás, és 4 vagy 8 irányú karakter-sprite kell-e | Lead Programmer + Art Director javaslatot ad | Nyitott |
| Q-014 | Globális karakterszint | A CD át szeretné gondolni („látsszon a beletett munka”); javaslat készül | Nyitott |
| Q-015 | Képesség-erőforrás: mana vagy csak cooldown | M3-ban mindkettő kipróbálható (adatvezérelten kapcsolható) | Nyitott |
| Q-016 | Spóraszavú-stílus: lehet-e a micélium játszható oldal (W-003 értelmezése) | – | **Eldöntve:** D-030 (csak stílus, frakció nélkül) |

## 7. Változásnapló

| Dátum | Változás | Döntött |
|---|---|---|
| 2026-11-29 | Az első verzió: alapkoncepció, pillérek, rögzített döntések | CD |
| 2026-11-29 | M1 indítása: D-013 – D-016 (harcmodell, halálbüntetés, felbontás/renderelő, paletta) | CD |
| 2026-11-29 | D-017: B+ méretrend a böngészős M1-build kipróbálása és a méretarány-tanulmány után | CD |
| 2026-11-29 | D-018 – D-020: 120 px/s, nevek és világ-keret elfogadva, a boss-harc hosszabb lesz | CD |
| 2026-11-29 | D-021 (gyógyulás, a CD felhatalmazásával a koordinátor), D-022 (spórás 12 sebzés); a CD kézi végigjátszása | CD |
| 2026-11-30 | D-023 (4. pillér: segítség előny, nem feltétel), D-024 (fejlődés iránya: felszerelés-alapú, szabadon váltható, felfedezhető stílusok); a 3. és 4. pillér szövege frissítve | CD |
| 2026-11-30 | D-025 – D-029: B fejlődési változat iskolánkénti kis fákkal, 5 képességhely, gyógyítás képességből harcban, stílusváltás az Örökmécsesnél, egeres célzás | CD |
| 2026-11-30 | D-030 – D-033: Három Erő kozmológia és világpillérek, a szerverdöntések nem zárnak ki tartalmat, a T2 gazdasági irány pontosításokkal, a bolt csak kozmetika + karakterhely | CD |
| 2026-11-30 | D-034: a T3 technikai architektúra elfogadva (ARCHITECTURE A-010 – A-015) | CD |
| 2026-11-30 | D-035: PvP csak párbaj és aréna; nincs PvP-zóna és céhháború | CD |
