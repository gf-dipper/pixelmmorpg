# Game Design Document (GDD)

> **Tulajdonos:** Creative Director. A Technical Writer csak a CD kimondott döntéseit rögzíti. Az agentek javaslatot tehetnek.
> **Munkacím:** *PixelMMORPG* (a végleges cím még nincs eldöntve)
> **Utolsó frissítés:** 2026-11-30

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
| D-008 | Animációs irányok | Kezdetben 4 irány (le, fel, balra, jobbra). **Módosítva: D-036 (2026-11-30):** a végleges cél a 8 irányú mozgás és a 8 irányú játékoskarakter; az M3-ban a 4 irányú sprite átmeneti megoldás. | 2026-11-29 |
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
| D-036 | Nyolcirányú rendszer (Q-013) | A **8 irányú mozgás és a 8 irányú játékoskarakter** a végleges cél (`CHARACTER.md` 6.1: M-8/8; `COMBAT_PVP.md` 2.1: I-C). **Módosítja a D-008-at.** Az M3-ban a 4 irányú sprite átmeneti megoldásként elfogadható (a javaslat: 8 irányú mozgás + 4 irányú sprite, `CHARACTER.md` 6.1 M-8/4). A PixelLab-pipeline-t (T9) már a 8 irányú végleges rendszerre kell tervezni. | 2026-11-30 |
| D-037 | Vándorrang (Q-014) | Elfogadva a **0–70-es Vándorrang** (`CHARACTER.md` 2., K-B: a mesteri szintek összege, 7 iskola × 10 szint). **Nem ad közvetlen statbónuszt**, így PvP-előnyt sem okozhat (a K-B+ „szerény erő” változat ezzel kizárva). **A történetet, a régiókat és az alapvető tartalmakat nem zárja el:** a régiók nehézségi fokozatot (I–V) kapnak, a régiók ajánlott rangja csak tájékoztat (`CHARACTER.md` 2.2). | 2026-11-30 |
| D-038 | PvP-szabályok | (1) **Fokozatos bevezetés** (`COMBAT_PVP.md` 5.1): az első PvP-mérföldkő a párbaj és az 1v1/3v3 aréna (ezen mérhető a balansz); a további formák később, a D-035 keretén belül. (2) **Aréna-statkiegyenlítés** (`COMBAT_PVP.md` 5.4): a viselt tárgyak azonos minőségi szinten számítanak, a Nevezetes/Unique képességmódosítók kikapcsolva; a tudás és a build dönt. (3) A **nagy sebzésű PvP-képességek** legalább **0,45 s-os előrejelzést** (windupot) kapnak (`COMBAT_PVP.md` 6.1, 6.3 R1; a „nagy sebzés” küszöbének javaslata ≥ 15% max. HP, nem végleges szám). A 0,35 s-os PvE-padló (A-015) változatlan. | 2026-11-30 |
| D-039 | PvE támadási szabály | Egy játékos ellen egyszerre **legfeljebb 2 ellenfél** készülhet támadásra (windup, „támadási jegy”), a **rajzó lények** kivételével (`COMBAT_PVP.md` 1. „Támadási jegyek”; a rajzó a kis sebzésű, rövid windupú, sok egyedből álló ellenfélszerep, 3.1). A többi lény körbeveszi a játékost, pozicionál és vár. | 2026-11-30 |
| D-040 | Gazdasági korlátok | (1) **Mesterfok-korlát:** karakterenként 2, fiókonként 3 mesterfok (`ITEMS_ECONOMY.md` 4.3.2 V3, Mesterpecsét; a javaslat szerint a fiókkeret realmenként értendő). (2) **A Unique tárgy nem adható át** (nincs örökségátadás, `ITEMS_ECONOMY.md` 9. pont 3.; a Unique nem kereskedhető, 3.1). (3) **A fizetős karakterhely semmilyen gazdasági vagy fejlődési előnyt nem biztosíthat** (`ITEMS_ECONOMY.md` 6.6, `CHARACTER.md` 7.). | 2026-11-30 |
| D-041 | Tartalom | (1) **Ötrégiós indulás:** a kiadás 5 régióval, a Dérbérc és a teljes Elnyelt Mélység évadtartalomként (`CONTENT.md` 8.2, 9. pont 8.; a pontos régiólistát a T11 pontosítja). (2) **Raid:** rugalmas **6–10 fős** rendszer (Normál, legfeljebb 2 NPC-társsal) és **fix 8 fős Krónika-fokozat** NPC-társ nélkül, a szerverelsőség ezen mérhető (`CONTENT.md` 4.1–4.2). (3) **Dungeon-fokozatok:** Normál / Hősi / **Mélyülő 1–10** (angolul *Deepening*); ez a hivatalos elnevezés minden dokumentumban, a „Mítikus” név kivezetve. | 2026-11-30 |
| D-042 | Tesztelési elvek | (1) A mana / Fókusz / csak cooldown kérdése (Q-015) **M3 előtt nem véglegesíthető**, az M3-teszt dönt (6.1, TV-001). (2) A **8 irányú mozgást, a célzást és a harcérzetet külön-külön** kell tesztelni (6.1, TV-002 – TV-004). (3) A **grafikai költségbecslést** a teljes rétegezett felszerelési rendszerrel együtt újra kell számolni (6.1, F-001). | 2026-11-30 |
| D-043 | A T1, T2, T4, T5, T6 többi javaslata | A CD: „az irány alapvetően elfogadott”. A `WORLD_LORE.md`, `ITEMS_ECONOMY.md`, `CHARACTER.md`, `COMBAT_PVP.md` és `CONTENT.md` javaslatai, amelyekről a D-030 – D-042 nem szól, **irányként elfogadva** (a D-032 mintájára). **Ezek irányok, nem végleges számok:** a számokat a QA mérése és a playtest után rögzítjük. Kivétel: ami a D-035-tel ütközik (PvP-zóna, céhháború, PvP-zónás veszteség), a 6.1 tesztelésre váró kérdései, és ami az `AGENT_RULES.md` 3. pontja szerint külön CD-jóváhagyást igényel (új külső szolgáltatás: `ITEMS_ECONOMY.md` 9. pont 4., opt-in e-mail) [ellenőrizendő]. | 2026-11-30 |
| D-044 | Saját ház (housing) | (1) **Tulajdon és fejlődés:** a fejlődési sor **Vándorkamra → Kunyhó → Ház → Udvarház**. Minden játékos ingyenes Vándorkamrát kap. **Fiókonként 1 ház** (a CD ugyanaznapi módosítása: „fiókonként legyen inkább 1 ház és ne karakterenként”; az eredeti szöveg „Karakterenként egyetlen főotthon lehet” mondata ezzel **nem érvényes**). A ház előre meghatározott méretkategóriák között fejleszthető. A fenntartás elmaradása nem okoz adósságot vagy tárgyvesztést; az elhanyagolt és az alvó állapot elfogadva. (2) **Elhelyezés:** a korábbi döntés változatlan: a házak **különálló instance-okban** működnek (D-034, `TECH_ARCHITECTURE.md` 3.5). A világban látogatható kapuk és bejáratok vezetnek hozzájuk; a ház homlokzata, neve és címere a külvilágban is megjelenhet. A közös lakónegyedek és NPC-háztartások ötlete a világ felépítéséhez megmarad, de a rendszer **nem alakul át kizárólag közös utcás, fizikai házakká**. (3) **Mesterségek:** mind a 8 mesterség gyakorolható már az ingyenes Vándorkamrában; minden mesterségnek saját, interaktív munkaállomása van. A két mesterfokra fejlesztett mesterség fejlettebb, személyre szabható műhelyt kap; a többi mesterség teljes értékűen használható marad. A városi műhely ugyanazokat az alapfunkciókat biztosítja. A munkaállomások négy állapota: **tétlen, dolgozik, kész, hideg**. (4) **Építkezés:** 32 px-es alaprács, finom pixeleltolás, forgatás és tükrözés, rétegezett dekoráció, festés, fény és napszak, kert, interaktív bútorok, megosztható építési sablonok, 50 lépéses visszavonás. A ház mérete előre meghatározott kategóriákhoz kötött, a belső elrendezésen belül komoly szabadság van. (5) **Grafikai tartalom:** a teljes induló tartalom célja **200 bútor és 5 regionális építőkészlet**. Előtte **30–40 bútoros mintacsomag** készül egy teljes házzal, mind a 8 mesterség munkaállomásával és egy kerttel, PixelLab MCP-vel és Godottal validálva; nagyobb mennyiségű asset csak ezután (6.1 F-003). (6) **Közösség:** a céhház a személyes otthontól **különálló rendszer**; a közös építés, a céhes rangsorok, a vendégjogosultságok és a trófeatermek ötlete a T7 tervezésében marad. (7) **Unique tárgyak:** a házban való kiállításuk **nyitott kérdés**, nem elfogadott döntés (Q-017). **Eldöntve: D-045 (2026-11-30):** a Unique szellemváltozata kiállítható, a valódi tárgy a hordozónál marad. (8) **A teljes housing-implementáció még nem indul; előbb a design és a technikai architektúra konzisztenciája.** A mintacsomag gyártása a PixelLab-előfizetés után indul. **Következmény** (a fiókszintű ház és a D-040 együtt, `SOCIAL_HOUSING.md` 4.4 [D]): a fejlett műhely a **fiók** mesterfokait követi, így egy házban **legfeljebb 3** fejlett műhely lehet (D-040: fiókonként 3 mesterfok). Részletek: `SOCIAL_HOUSING.md` (3. változat), `TECH_ARCHITECTURE.md` 9.; nyitott kérdések: 6. (Q-019, Q-020; a Q-017 és a Q-018: D-045). | 2026-11-30 |
| D-045 | Saját ház: Unique-kiállítás, realm, lakótárs (Q-017, Q-018) | (1) **Unique a házban (Q-017)** – a CD szavával: „… ki lehessen a szellemváltozatot, a tényleg közben nálad maradhat”. A házban a Unique **szellemváltozata** állítható ki: statok nélküli, nem használható, nem átadható kiállítási másolat. **A valódi tárgy közben a hordozónál marad**, ugyanúgy viselhető és használható. A Unique továbbra sem adható át (D-040). A trófeák láthatóságának szabálya (csak a kijelölt karaktereké, `SOCIAL_HOUSING.md` 2.5, `TECH_ARCHITECTURE.md` 9.2.5) erre is vonatkozik. (2) **Realmenként (szerverenként) 1 ház (Q-018)** – a CD: „szerverenként”. A D-044 „fiókonként 1 ház” szabálya realmenként értendő; kulcs: `UNIQUE (realm_id, account_id)`. (3) **Nincs lakótárs** – a CD: „ne legyen lakótárs”. Két fiók nem költözhet egy házba; a T7 2.5 javaslata és a „fiókonként egy aktív lakhely” (`parked`) változat elvetve. Javaslat, nem döntés: a szellemváltozat sorsa a Unique visszatérésekor (`ITEMS_ECONOMY.md` 3.3.7) és az egységes elnevezés (`SOCIAL_HOUSING.md` 6., 12.). | 2026-11-30 |
| D-046 | A Unique szellemváltozata: céhház és visszatérés | A CD elfogadta a D-045 két maradék javaslatát: (1) a **céhház trófeatermében** is ugyanez a szabály érvényes: csak a Unique **szellemváltozata** állítható ki, a valódi tárgy a hordozónál marad (`SOCIAL_HOUSING.md` 7.); (2) ha a Unique **visszatér a világba** (`ITEMS_ECONOMY.md` 3.3.7), a kiállított szellemváltozat **az egykori hordozó emlékeként a helyén marad**, krónikalappal („a(z) {ereklye} egykori hordozója”) (`SOCIAL_HOUSING.md` 6., `TECH_ARCHITECTURE.md` 9.2.6). Az egységes elnevezés (szellemváltozat / árnyékmásolat) továbbra is javaslat. | 2026-11-30 |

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
| Mozgás (4 irány) | Vertical slice (M1) | Végleges cél: 8 irány (D-036) |
| Harc (alap) | Vertical slice (M1) | Valós idejű akcióharc (D-013), lásd 5.1 |
| Statisztikák és szabad fejlődés | Koncepció | Pillér 1–3 |
| Crafting és mesterségek | Koncepció | Pillér 4 |
| Házak és céhházak | Tervezés (T7) | Pillér 5; D-044, D-045 (`SOCIAL_HOUSING.md`, `TECH_ARCHITECTURE.md` 9.); implementáció még nem indul |
| Kereskedelem | Koncepció | Pillér 6 |
| Unique tárgyak | Koncepció | Pillér 7 |
| Hírnév, címek, szervertörténelem | Koncepció | Pillér 8 |
| PvP | Koncepció | Pillér 9; csak párbaj és aréna (D-035), fokozatos bevezetés (D-038) |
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
| Q-013 | Mozgás és sprite-irányok az egeres célzás mellett (D-029): marad-e a 4 irányú mozgás, és 4 vagy 8 irányú karakter-sprite kell-e | Lead Programmer + Art Director javaslatot ad | **Eldöntve:** D-036 |
| Q-014 | Globális karakterszint | A CD át szeretné gondolni („látsszon a beletett munka”); javaslat készül | **Eldöntve:** D-037 |
| Q-015 | Képesség-erőforrás: mana vagy csak cooldown | M3-ban mindkettő kipróbálható (adatvezérelten kapcsolható) | **Tesztelésre vár (M3) – nem véglegesíthető M3 előtt** (D-042, 6.1 TV-001) |
| Q-016 | Spóraszavú-stílus: lehet-e a micélium játszható oldal (W-003 értelmezése) | – | **Eldöntve:** D-030 (csak stílus, frakció nélkül) |
| Q-017 | A Unique tárgyak kiállítása a házban (és a céhházban) | (a) nem tehető házba (`ITEMS_ECONOMY.md` 3.3.5) / (b) csak a hordozó, csak kiállításként, kölcsönzés nélkül; a T7 javaslata a (b) (`SOCIAL_HOUSING.md` 6., 10/11.); technikailag csak bővítési pont (`TECH_ARCHITECTURE.md` 9.2.6) | **Eldöntve:** D-045 (a szellemváltozat kiállítható, a valódi tárgy a hordozónál marad) |
| Q-018 | A fiókonkénti 1 ház realmenként vagy fiókonként összesen értendő? | Realmenként 1, kulcs: `UNIQUE (realm_id, account_id)` (World Designer és Lead Programmer: `SOCIAL_HOUSING.md` 2.5, 10/2.; `TECH_ARCHITECTURE.md` 9.9/1.) | **Eldöntve:** D-045 (realmenként 1) |
| Q-019 | A T7 többi nyitott kérdése: ~~lakótárs (10/3.)~~ (eldöntve: nincs, D-045), a fejlett műhely tartalma (10/4.), a fenntartás összegei (10/5.), hordozható szerszámzat és padbér (10/6.), saját házbónusz (10/7.), bolti díszítő témák (10/8.), a „forgatás” értelmezése (10/9.), céhméret és versengés (10/10.) | A javaslatok: `SOCIAL_HOUSING.md` 10.; tételesen: `PROJECT_STATUS.md` „Döntésre vár” | Nyitott |
| Q-020 | A housing technikai kérdései: a név és a címer gazdája (9.9/2.), a szerkesztési modell (9.9/3.), a homlokzat a külvilágban (9.9/4.), a szűk technikai prototípus jóváhagyása és ütemezése (9.9/5.) | A javaslatok: `TECH_ARCHITECTURE.md` 9.9 (a 9.9/1. = Q-018, eldöntve: D-045) | Nyitott |

### 6.1 Tesztelésre váró kérdések

> A CD 2026-11-30-i döntése (D-042) szerint ezek a kérdések **nem véglegesíthetők papíron**: mérés vagy playtest dönt. A döntést a
> teszt után is a CD hozza; a döntési szabály a tervdokumentum javaslata (irány, D-043), nem végleges szám.

| # | Kérdés | Mit mérünk | Mikor | Ki teszteli | Döntési szabály | Forrás |
|---|---|---|---|---|---|---|
| TV-001 | Képesség-erőforrás (Q-015): **E-A csak cooldown** vs. **E-C Fókusz csak a varázslatokra** (E-B csak kapcsolóként) | képességhasználat/perc és a használt helyek száma, az alaptámadás aránya, erőforráshiányos idő % (cél < 15%), gyógyítás harc közben/perc, boss-idő (D-020), főzethasználat/óra; kérdőív (1–5 skála). Azonos 3 build, Spóraanya-harc + 15 perces erdei szakasz, módonként 2 ülés, felcserélt sorrend | M3 | QA (mérés), Lead Programmer (`resource_rules.json` kapcsoló), CD (döntés) | Ha az E-C nem hoz mérhetően több döntést (használt helyek, alaptámadás-arány), és a kérdőív sem jobb, marad az **E-A**; az E-B csak akkor, ha a játékosok kifejezetten a gazdálkodást kérik | `CHARACTER.md` 4.3, D-042 |
| TV-002 | **8 irányú mozgás** (külön teszt) | átlós mozgás egész pixeles lépésmintával (átlagosan 120 px/s, egész pozíció, nincs remegés; D-018), átlós kitérés, a talajjelekből való kilépés; játékérzet a 4 irányú átmeneti sprite-tal („holdjárás”-érzet) | M3 | Lead Programmer (`MovementModel` unit teszt), QA (playtest, E2E) | nincs rögzítve | `CHARACTER.md` 6.1, `COMBAT_PVP.md` 2.1, D-036, D-042 |
| TV-003 | **Egeres célzás** (külön teszt) | szögindex (0–255), az irány rögzítése a cast kezdő tickjén, szabad szögű hitbox, a sprite-nézés kvantálása (8 irány: legfeljebb 22,5° eltérés), effekt-sprite 8 előre rajzolt szögben; a billentyűs (J) alaptámadás nem romlik | M3 [ellenőrizendő: a `PROGRESSION_TECH.md` 1.2 szerint az egeres célzás nem része az M3-nak] | Lead Programmer, QA | nincs rögzítve | `COMBAT_PVP.md` 2.3, D-029, D-042 |
| TV-004 | **Harcérzet** (külön teszt) | telegraph-találati arány (250 ms-os reakcióidejű bot Normálon), egyszerre legfeljebb 2 windup egy játékosra (D-039), egyedüli boss-harc buildenként, kemény CC egy célponton 10 s alatt; a CD és a playtesterek érzete | M3 | QA (`balance_sim`, E2E-bot, playtest), CD | a `COMBAT_PVP.md` 7. elfogadási céljai (javaslat): bot ≥ 90%-ban kitér; boss 60–120 s, egyik build sem > 30%-kal gyorsabb a mediánnál; ≤ 3 s kemény CC / 10 s | `COMBAT_PVP.md` 1., 7., D-042 |
| TV-005 | **0,45 s-os PvP-előrejelzés** (D-038) | hatásos reakcióablak 50/100/150 ms RTT-n; „bot vs. bot” párbaj helyi szerver módban mesterséges késleltetéssel | az első PvP-mérföldkő (párbaj + aréna); hálózat kell hozzá [ellenőrizendő: mérföldkő a T11-ben] | QA, Lead Programmer | cél: 150 ms RTT-n türelem nélkül is ≥ 200 ms; ha nem teljesül, CD-döntés | `COMBAT_PVP.md` 6.1, 6.3 R1, 7. |
| TV-006 | PvP-balansz (build × build) | párbaj-mátrix analitikusan, 200/300/400 ms-os reakcióidő-paraméterrel; CC-lefedettség PvP-ben | az első PvP-mérföldkő (párbaj + aréna), a D-038 szerint ezen mérhető a balansz | QA (`balance_sim`) | cél: egyik build nyerési aránya sem > 60% a mezőny ellen | `COMBAT_PVP.md` 5.1, 7. |
| TV-007 | Iskolák egyensúlya régiós szinten („egyik iskola sem kötelező”) | egy régió tipikus tartalmán az iskolapárosítások ideje | M3 (az M3 3 iskolájával), később régiónként | QA (szimuláció) | egyik iskolapárosítás sem > 30%-kal gyorsabb a mediánnál | `WORLD_LORE.md` 3.9 4. pont |
| TV-008 | Státuszhatás-ikonok olvashatósága | 8×8 px-es ikonok (legfeljebb 3) és sprite-árnyalatok 640×360-on | a T8 (UI/UX) prototípusa [ellenőrizendő: mérföldkő] | Art Director, QA | nincs rögzítve | `COMBAT_PVP.md` 4.2 |
| TV-009 | Gazdaság: infláció és mesterségek egészsége | I1–I6 indikátorok, szimuláció kohorszokkal; mesterségenkénti mutatók; a mesterút hossza | M4 (crafting és kereskedelem prototípus) [ellenőrizendő] | QA (`balance_sim`) | az `ITEMS_ECONOMY.md` 5.4 küszöbei és a 4.7 (d) „gyenge jel” szabálya | `ITEMS_ECONOMY.md` 4.3.3, 4.7, 5.4–5.6 |
| TV-010 | Házi termelés hozamkerete (D-044) | a kert és a gyűjtőmodulok heti hozama az aktív gyűjtés heti mennyiségéhez képest, házanként (`house_yield`) | M4 [ellenőrizendő] | QA (`balance_sim`) | legfeljebb 15–20% (javaslat) | `SOCIAL_HOUSING.md` 4.6, 11.; `TECH_ARCHITECTURE.md` 9.4.4 |
| TV-011 | Házfenntartás és padbér-egyenérték (D-044) | a fenntartás a heti bevétel arányában (jövedelmi sávonként); a városi padbér és a házfenntartás összevetése egy rendszeresen otthon dolgozó játékosnál | M4 [ellenőrizendő] | QA (`balance_sim`) | a Kunyhó fenntartása a II. sávú alkalmi játékos heti bevételének legfeljebb 25%-a (javaslat); a padbér-egyenértékre nincs rögzítve. Az összegek és a padbér léte CD-kérdés (Q-019: 10/5., 10/6.) | `SOCIAL_HOUSING.md` 3.5, 4.2, 11.; `ITEMS_ECONOMY.md` 5.3 |
| TV-012 | A ház-instance terhelése (D-044) | egyidejű ház-instance-ok száma egy instance-host folyamatban, RAM/ház, felépítési idő, az elrendezés mérete | M2 (hálózati próba) [ellenőrizendő: mérföldkő a T11-ben]; a mintacsomagon a TECH 9.7.1 V9 | Lead Programmer, QA | munkahipotézis: 100–200 ház / vCPU, 2–5 MB / ház; V9: felépítés ≤ 100 ms, ≤ 5 MB / ház, bináris elrendezés ≤ 14 KB (javaslat) | `TECH_ARCHITECTURE.md` 9.1.2, 9.7.1 |

**Függő munka (nem teszt):**

| # | Feladat | Ki | Hol | Forrás |
|---|---|---|---|---|
| F-001 | A grafikai költségbecslés **újraszámolása a teljes rétegezett felszerelési rendszerrel** (8 irány × rétegek × animációk; a tükrözés kérdése) | Art Director | **Kész:** `docs/design/ART_AUDIO.md` 8.2 (javasolt B változat, 8 irány: ~17 400 generálás; teljes 5 régiós kiadás ~40 100) – a számokat az F-002 próba pontosítja | D-042, `CHARACTER.md` 1.2, `COMBAT_PVP.md` 2.2 |
| F-002 | PixelLab-próbák: rétegezett paper doll (1 test, 2 haj, 1 ruha, 1 fegyver, `idle` + `walk`) és szobagenerálás; a karakterlétrehozás pipeline-ja csak ezután véglegesíthető | Art Director | T9 | `CHARACTER.md` 1.2, 8. pont 6.; `CONTENT.md` 8.2 |
| F-003 | **Housing-mintacsomag** (D-044 (5)): 30–40 bútor + egy teljes ház + mind a 8 mesterség munkaállomása + egy kert, PixelLab MCP-től Godotig validálva. Elfogadás: `SOCIAL_HOUSING.md` 5.8 P-1 – P-13; technikai mérés: `TECH_ARCHITECTURE.md` 9.7.1 V1 – V10 (a QA-jelentés a `docs/qa/reports/` alá). A 200 bútor és az 5 építőkészlet csak a sikeres validálás után. **Feltétel: PixelLab-előfizetés.** Kapcsolat az F-002-vel: a mintacsomag 1. lépése (építőkészlet + első szoba) összevonható az F-002 szobagenerálási próbájával (`ART_AUDIO.md` 4.2, P2) | Art Director + Lead Programmer (mérés: QA; jóváhagyás: CD) | T7, T9 | D-044, `SOCIAL_HOUSING.md` 5.7–5.8, 11.; `TECH_ARCHITECTURE.md` 9.7 |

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
| 2026-11-30 | D-036 – D-043: 8 irányú rendszer (a D-008 módosítva), 0–70-es Vándorrang statbónusz nélkül, PvP-szabályok, PvE támadási szabály, gazdasági korlátok, 5 régiós indulás és raid-fokozatok, „Mélyülő 1–10”, tesztelési elvek; a T1, T2, T4, T5, T6 többi javaslata irányként. Q-013, Q-014 eldöntve; Q-015 tesztelésre vár; új 6.1 (TV-001 – TV-009, F-001 – F-002) | CD |
| 2026-11-30 | D-044: saját ház (Vándorkamra → Kunyhó → Ház → Udvarház, **fiókonként 1 ház** – a CD módosítása a „karakterenként egyetlen főotthon” helyett –, instance kapukkal, mind a 8 munkaállomás a Vándorkamrában, építkezési eszközök, 30–40 bútoros mintacsomag, külön céhház); a teljes implementáció még nem indul. Új nyitott kérdések: Q-017 (Unique kiállítása), Q-018 – Q-020; 6.1: TV-010 – TV-012, F-003 | CD |
| 2026-11-30 | D-045: a Unique szellemváltozata kiállítható a házban, a valódi tárgy a hordozónál marad (Q-017); realmenként (szerverenként) 1 ház (Q-018); nincs lakótárs (a Q-019-ből kikerült). A D-044 (7) pontja „Eldöntve: D-045” jelölést kapott | CD |
| 2026-11-30 | D-046: a Unique szellemváltozata a céhház trófeatermében is kiállítható; visszatéréskor az egykori hordozó emlékeként marad | CD |
