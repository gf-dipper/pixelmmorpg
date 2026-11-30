# Képességrendszer 2.0 – technikai és balanszterv (8 elem × 8 fegyver × 8 kiegészítő)

> **Szerző:** Lead Programmer · **Dátum:** 2026-11-30 · **Állapot:** tervezési javaslat, **nem implementáció és nem döntés**.
> **Megbízás:** a CD 2026-11-30-i kérése („a 8 elemet, az összes fegyvert és az összes kiegészítőt … nézzék át”). A tartalmi rész a
> `docs/design/ABILITIES.md` (World Designer), a grafikai rész az Art Directoré. Ez a dokumentum a technikai megvalósíthatóságot, a
> balanszot és a tesztelhetőséget vizsgálja, és ahol a koordinátori vázlat rossz ötletet tartalmaz, ott ezt kimondja.
> **Keretek:** A-005, A-006, A-010, A-015; D-013, D-021, D-023 – D-029, D-034, D-036 – D-039, D-042; TV-001 – TV-006.
> **Párdokumentumok:** `PROGRESSION_TECH.md` (módosító-lánc, `AbilityCaster`, üzenetek), `COMBAT_PVP.md` (4. státusz, 6.3 R1–R8, 7.),
> `TECH_ARCHITECTURE.md` (2.1, 2.4, 4.2), `CHARACTER.md` (2., 4.), `ITEMS_ECONOMY.md` (2.1, 2.4, 8.), `ART_AUDIO.md` (4.3, 5.2).
>
> **Jelölés:** **[J]** = a Lead Programmer javaslata (a CD vagy a gazda-agent elvetheti) · **[NY]** = nyitott, CD- vagy WD-döntés kell.
> Minden szám kiinduló érték a QA méréséhez (D-043). Idő: **tick** = 1/60 s (A-010), a JSON-ban is tickben.

## 0. Röviden

| # | Megállapítás | Jel |
|---|---|---|
| 1 | Az „alapforma + elemszabály + kevés egyedi felülírás” modell **jó és megépíthető** a meglévő módosító-lánccal (`PROGRESSION_TECH.md` 1.6). ~110 forma + 8 elemszabály + ~40–60 felülírás kezelhető; 880 kézi változat nem. | [J] |
| 2 | **Rossz ötlet: az elemszabály „minden képességet módosít” korlátlanul.** A Villám-ugrás egy 360°-os vágáson, a Jég-fagyasztás egy 0,35 s-os alaptámadáson vagy egy DoT minden tickjén végtelen CC-t és telegraph nélküli sebzést ad. Helyette: az elemszabály **csak kísérőhatás** (elemjel + puha hatás) a képesség **szerepe** szerint, belső cooldownnal; időzítést, területet és kemény CC-t csak a kézi felülírás változtathat. | [J] |
| 3 | A vázlat 6 állapota közül a **„fagyott” kemény CC**, ezért nem lehet a Jég alapjele. Javaslat: két réteg – **elemjel** (célpontonként 1, puha) és **hatás** (`COMBAT_PVP.md` 4.1). A fagyás csak reakció vagy kulcsképesség eredménye lehet, közös DR-rel. A Levegőnek és a Fénynek nincs jele (WD). | [J] / [NY] |
| 4 | **Kétkezes csapda:** a Nagykard, a Lándzsa és a Bot mellé csak Talizmán és Totem jöhet, és mindkettő gyógyító. Ez 3 fegyvert gyógyító kiegészítőre kényszerít, a harci kiegészítők pedig elérhetetlenek számukra. Javaslat: a Csáklya legyen viselt (övre akasztott), így minden kétkezes fegyver mellé választható. | [NY] |
| 5 | **„Ezer árny”** (3 s sebezhetetlenség, ugrálás 5 cél között) és az **Árnylépés „a cél mögé”**: célpontrögzítés (D-013), azonnali teleport (R3) és bossmechanika-kikerülés. A 3.2 pont teljesíthető változatot ad. | [J] |
| 6 | A végső képesség töltése **a tier-referenciához normált hatásos sebzésből és gyógyításból** jöjjön, ráta-plafonnal. Így a boss-harconkénti végsők száma buildtől független (4.1). Az erőforrás-teszttel (TV-001) összefér, de a tesztet újra kell specifikálni, mert a „szabad hely” megszűnik. | [J] |
| 7 | A CD 2+2+1-es sávja a **D-026 mellett a D-025-öt** (2 szabad hely, iskolánkénti fák) és a **D-037-et** (7 iskola × 10) is érinti. A Vándorrang 0–70 két tiszta változatban megtartható (7.). | [NY] |
| 8 | Az ARCHITECTURE rögzített döntéseivel (A-001 – A-015) **nincs kemény ütközés**. A `game/data/abilities/` almappa mappaszerkezeti kérdés (CD), a többi ütközés a GDD-vel és a `COMBAT_PVP.md` R3/R5 szabályaival van (9.). | [J] |

## 1. Adatmodell

### 1.1 Rétegek és feloldási sorrend [J]

A `PROGRESSION_TECH.md` 1.6 `AbilityResolver`-e marad, egy új réteggel (az **elem**) az alap után. A feloldás loadout-váltáskor fut, nem
tickenként. Kimenete egy determinisztikus `ResolvedAbility` (és ennek hash-e a kliens–szerver egyeztetéshez).

```
alapforma (abilities/<forrás>.json)
  → elemszabály (elements.json: riders[szerep])          – csak kísérőhatás, az időzítéshez és a területhez nem nyúl
  → egyedi elemfelülírás (alapforma.element_overrides[elem]) – csak a "key": true képességen, csak engedélyezett mezőkön
  → tárgy-módosító (Nevezetes/Unique, ITEMS 2.4)          – képességenként legfeljebb 1
  → mesteri ágválasztás (7.)                              → stílus, ha marad (D-024, [NY])
  → mód-réteg: pve | pvp (pvp_overrides + globális PvP-szorzók, COMBAT 5.4) → arena_normalize (D-038)
```

### 1.2 Fájlok (`game/data/`, `{"entries": [...]}` formában) [J]

| Fájl | Tartalom | Séma / tartalom |
|---|---|---|
| `abilities/weapon_<típus>.json` (8 db), `abilities/offhand_<típus>.json` (8 db) | alapformák: időzítés, szállítás, hatások, `role`, `key`, `element_overrides` | LP / WD |
| `abilities/ultimates.json` | végső képességek elemenként (8 × 1–2) | LP / WD |
| `elements.json` | a 8 elem: index, jel, `riders` szerepenként, `budget_mul`, paletta- és glifa-azonosító | LP / WD (+AD: szín) |
| `statuses.json` | elemjelek és hatások: kategória, időtartam, halmozás, DR-csoport, PvP-érték | LP / WD |
| `reactions.json` | elempár → reakció: hatás, `consumes`, kredit, ICD, PvP-réteg | LP / WD |
| `items/weapons.json`, `items/offhands.json`, `items/gems.json` | tárgysablon: `hands`, `worn`, `category` (`combat`/`support`), foglalat; elemkő | LP / WD |
| `combat_rules.json` | globális számok: DR, CC-plafon, végső-töltés, ICD-k, PvP-szorzók, `resource_rules` (TV-001) | LP / QA |

### 1.3 Sémavázlat [J]

```json
// abilities/weapon_sword.json – egy alapforma
{"id": "sword_blade_rush", "source": {"kind": "weapon", "type": "sword"}, "key": true,
 "role": "dash", "tags": ["melee", "mobility"],
 "cooldown_ticks": 360,
 "timeline": {"windup_ticks": 12, "active_ticks": 10, "recovery_ticks": 12, "cancel_by_dodge": "windup"},
 "delivery": {"kind": "dash", "distance_px": 64, "hit_shape": {"shape": "rect", "size": [20, 20]}, "pass_through": false},
 "effects": [{"type": "damage", "power_pm": 1400, "knockback_px": 6}],
 "telegraph": {"kind": "line", "from": "delivery"},
 "element_overrides": {"shadow": {"$ref": "sword_blade_rush.shadow"}}}

// elements.json – egy elem
{"id": "fire", "index": 1, "mark": "mark_fire", "palette": "ext_fx_fire", "glyph": "elem_fire",
 "riders": {"strike": {"apply_mark": true},
            "area":   {"apply_mark": true, "max_marked": 3},
            "dash":   {"apply_mark": true, "spawn_area": {"id": "fire_trail", "duration_ticks": 90, "tick_power_pm": 150}},
            "projectile": {"apply_mark": true}, "dot": {}, "control": {"apply_mark": true},
            "heal":   {"hot_share_pm": 300}, "shield": {"on_break": {"type": "damage", "power_pm": 300, "radius_px": 32}}},
 "budget_mul": {"strike": 1.00, "area": 0.95, "dash": 0.95, "projectile": 1.00, "heal": 1.00}}

// statuses.json – egy elemjel
{"id": "mark_fire", "category": "mark", "element": "fire", "duration_ticks": 240, "refresh": "reset",
 "dot": {"interval_ticks": 30, "power_pm": 60}, "pvp": {"dot_power_pm": 40}}

// reactions.json – egy reakció
{"id": "overload", "elements": ["fire", "lightning"], "order": "any", "consumes": "mark",
 "effect": {"type": "damage", "power_pm": 800, "radius_px": 40, "knockback_px": 16},
 "applies_mark": false, "target_icd_ticks": 60, "credit": {"trigger_pm": 600, "mark_owner_pm": 400},
 "pvp": {"power_mul_pm": 600, "max_target_hp_pm": 80}}
```

- **Egész számok mindenhol** (`*_pm` = ezrelék, idő tickben). A szerver, a kliens-előrejelzés és a Python-szimuláció így bitre azonos
  eredményt ad, a kerekítés rögzített (lefelé, a végén). Ez a QA-szimuláció és a GDScript-mag egyezésének feltétele (`PROGRESSION_TECH.md` 4.). [J]
- **Szerep (`role`)** zárt halmaz: `strike`, `area`, `dash`, `projectile`, `dot`, `control`, `heal`, `shield`, `buff`. Az elemszabály
  **szerepenként** ad kísérőhatást, így 8 × 9 = 72 cellás táblázat írja le mind a 8 elemet, nem képességenkénti kézi munka. [J]
- **Felülírás-fehérlista:** az `element_overrides` csak ezeket módosíthatja: `effects`, `delivery.pass_through`, `delivery.kind` (azonos
  szereposztályon belül), `telegraph.kind`, `vfx`, `tags`. A `windup_ticks` csak **növelhető**, a terület legfeljebb +25%-kal nőhet. Ami
  ezen túl van, az új képesség, nem változat. A validátor ellenőrzi. [J]
- Mennyiség: 8 fegyver × 5–6 + 8 kiegészítő × 5 + 8–16 végső ≈ **95–110 alapforma**; kulcsképesség fegyverenként 1 (+ kiegészítőnként
  0–1) → 8 elemmel **≈ 64–128 felülírás**, ezt az Art Director VFX-költsége korlátozza. Indulásra fegyverenként 1 kulcsképességet javaslok (64). [NY]

### 1.4 Kidolgozott példa: Pengeroham × 3 elem [J]

Alap: 0,2 s windup (12 tick), 2 tile-os dash, 1,4× fegyvererő, vonal-telegraph. A számok csak illusztrálják a mechanizmust.

| | **Tűz** (elemszabály, `dash` szerep) | **Villám** (elemszabály, `dash` szerep) | **Árnyék** (egyedi felülírás, `key`) |
|---|---|---|---|
| Időzítés, terület | változatlan | változatlan | windup 12 → 15 tick (a hosszabb, átsuhanó út miatt; csak növelhető, 1.3) |
| Hatás | Tűzjel az eltalált célon + 1,5 s-os égő nyom az útvonalon (`spawn_area`, látható talajfolt) | Villámjel minden áthaladt célon; ha a célon már Villámjel volt: **kisülés** a 64 px-en belüli többi villámjeles célra (1 ugrás, 0,3×) | „Árnyroham”: `pass_through: true` (átsuhan a célon), Árnyékjel, a végén a nézés megfordul → a cél háta mögött állsz |
| Telegraph | vonal + talajfolt (a folt saját, kitérhető jelzés) | vonal; a kisülés csak **már megjelölt** célra ugrik (a jel látszik) | vonal, hossza = a dash |
| PvP | égő nyom: 0,6× | kisülés játékosra legfeljebb 1 ugrás, ≤ 4% max. HP | nincs i-frame; a „hátulról” a visszatekert nézésből számol (R7) |
| VFX | alap-dash + tűz-átfedés + `fire_trail` | alap-dash + villám-átfedés + `chain_arc` | egyedi `shadow_rush` |

A Villám „átugrik a közeli célokra” szabálya itt **jelalapú**: csak a már megjelölt célok között ugrik. Így olvasható (a jel látszik a
célon), korlátos (1 ugrás, ICD), és nem talál a telegraphon kívül olyan célt, amelyet semmi nem jelzett. A szabad ugrás (bármely közeli
cél) PvE-ben elfogadható, PvP-ben nem. [J]

### 1.5 A fegyver, a kiegészítő és az elemkő mint tárgy [J]

- **Sablon** (`items/weapons.json`): `{"id", "type": "greatsword", "hands": 2, "socket": 1, "ability_set": "weapon_greatsword"}`;
  kiegészítő: `{"type": "quiver", "worn": true, "category": "combat", "requires_main": ["bow"]}`. A kezességi szabály adat, nem kód:
  `hands: 2` → a kiegészítőn `worn: true` kell; `requires_main` szűr.
- **Elemkő = saját `item_instance`** (`ITEMS_ECONOMY.md` 8., `TECH_ARCHITECTURE.md` 4.2): beillesztve `owner_kind = 'socket'`,
  `owner_id = <a fegyver vagy kiegészítő példánya>`, `slot = 'gem0'`. A meglévő invariáns marad: **egy tárgy pontosan egy helyen van**, a
  csere egyetlen UPDATE egy tranzakcióban. Ehhez az `owner_kind` egy új értéket kap. Ez sémabővítés, de éles adatbázis még nincs.
- **Elemkő nélkül a tárgy „halandó”** (nincs elemszabály, nincs reakció). Ez a kezdő állapot és a balansz nullpontja (6.1).
- **Az elemkő minősége** ne adjon nyers erőt, az erő a fegyver sávjából és minőségéből jön (ITEMS 2.2). Ha a kő minősége számít, az új
  gazdasági tengely (mesteremberi kereslet), de egyben új balanszdimenzió is. [NY] (WD/T2)
- Aréna-statkiegyenlítés (D-038): az elem számít, a kő minősége és jegyei nem.

### 1.6 Build-profilok (3 db, D-025) [J]

```json
"loadouts": {"schema_version": 2, "active": 0, "profiles": [
  {"name": "Orv", "main": "9f2c…", "offhand": "41aa…", "gems": {"main": "77b0…", "offhand": "5c19…"},
   "weapon_abilities": ["dagger_shadowstep", "dagger_backstab"], "offhand_abilities": ["knives_throw", "knives_fan"],
   "ultimate": "ult_shadow_1"}]}
```

- A `character_progress.loadouts` JSONB-ben (`TECH_ARCHITECTURE.md` 4.2). A profil **hivatkozik** a tárgyakra és a kövekre, nem birtokolja
  őket. Profilváltáskor a szerver egy tranzakcióban áthelyezi a köveket a profil foglalataiba (harcon kívül, ráta 1/s, `PROGRESSION_TECH.md` 3.3).
- **Validálás** (`LoadoutRules.validate`, tiszta függvény, kliensen és szerveren ugyanaz): (1) a tárgyak és a kövek a karakteréi;
  (2) kezességi szabály; (3) a 2 + 2 képesség a fegyver, illetve a kiegészítő `ability_set`-jéből van, és különbözik; (4) a végső
  `element` mezője a két beillesztett kő egyike; (5) eladott vagy hiányzó kő esetén a profil „halandó” elemmel tölthető be, figyelmeztetéssel.
- **Migráció:** a `PROGRESSION_TECH.md` 1.4-es v1 formátuma (6 hely, iskolák) **sosem került mentésre** (ma nincs mentés), ezért adatmigráció
  nem kell, csak a dokumentum frissítése. A v2 lesz az első mentett séma.

## 2. Állapot- és reakciómotor

### 2.1 Két réteg: elemjel és hatás [J]

| Réteg | Mi ez | Célpontonként | Példa |
|---|---|---|---|
| **Elemjel** (`category: mark`) | a reakció bemenete; mindig **puha** (legfeljebb lassítás vagy DoT, sosem cselekvés- vagy mozgástiltás) | **legfeljebb 1** | Tűzjel (égés-DoT), Vízjel (nedves), Villámjel (töltött), Jégjel (hűtött: lassítás, **nem fagyás**), Árnyékjel (átkozott), Földjel (megingott: +hátralökés, nincs megszakítás) |
| **Hatás** (`COMBAT_PVP.md` 4.1) | lassítás, gyökerezés, fagyasztás, kábítás, vakítás, égés, méreg, sebezhetőség | kategóriánként a 2.2 szerint | a fagyasztás a Víz+Jég reakció eredménye, nem a Jég alapjele |

- **Miért csak 1 jel:** a reakciógép így egy kis állapotgép (8 + 1 állapot célpontonként), a hálózaton 1 bájt, a HUD-on 1 ikonhely (a TV-008
  legfeljebb 3 ikont enged), és nincs „melyik két jel reagál” kétértelműség. [J]
- **Új jel érkezése:** ha a pár szerepel a `reactions.json`-ban → reakció, és mindkét jel elfogy (`consumes`). Ha nem szerepel → az új jel
  felülírja a régit. Azonos elem → frissít. [J]
- **A Levegő és a Fény jele hiányzik a vázlatból.** Technikai feltétel: puha legyen. Javaslat a WD-nek: Levegő = „sodort” (a következő
  hátralökés ×1,5), Fény = „megvilágított” (a lopakodás megszűnik, a hátulról jövő találat +X%). [NY]
- Jelet csak **ellenséges** célpontra lehet tenni. A szövetségesre ható (gyógyító) képesség elemszabálya a `heal`/`shield` szerep kísérője,
  nem jel. Barátságos tűz és szövetségesen kiváltott reakció nincs. [J]

### 2.2 Időtartam, halmozódás, prioritás [J]

| Kategória | Időtartam (kiinduló) | Újra rárakva | Halmozódás | Mi szünteti meg |
|---|---|---|---|---|
| Elemjel | 4 s (240 tick) | azonos elem: frissít; más elem: reakció vagy felülírás | nincs (1/cél) | reakció, lejárat, halál |
| DoT (égés, méreg) | 3–6 s | frissít | forrásonként 1, célponton legfeljebb 3 forrás | lejárat; Víz-reakció (égés) |
| Lassítás | 1–4 s | **az erősebb nyer**, az időtartam frissül | nincs szorzódás; padló: −60% | lejárat; Tűz-reakció (hűtött) |
| Kemény CC (gyökér, fagyás, kábítás) | PvE 1–1,5 s, PvP ≤ 1,5 s | aktív CC alatt: a **hosszabb maradék** nyer | közös DR: 100 → 50 → 25% → 8 s immunitás; 15 s CC nélkül nullázódik | lejárat; fagyásnál az első találat (+50%) |
| Vakítás | 1 s | nem | 3 s immunitás utána | lejárat |
| Sebezhetőség, átok | 4–6 s | frissít | plafon +20% kapott sebzés minden forrásból együtt | lejárat |

**Megjelenítési prioritás** (HP-sáv feletti 3 ikonhely): kemény CC > elemjel > DoT > többi. A DR-immunitást fehér körvonal jelzi (COMBAT 4.2). [J]

### 2.3 Reakciószabályok (a végtelen láncok ellen) [J]

1. **Mélység 1:** a reakció hatása nem tehet elemjelet (`applies_mark: false` kötelező, a validátor ellenőrzi). Reakcióból nem lesz reakció.
2. **Másodlagos találat nem jelöl:** ugrás, fröccsenés, talajfolt-tick és reakciósebzés `can_mark = false`. Csak a képesség elsődleges
   találata jelöl. (Különben egy 5 célos Forgószél + Villám-ugrás reakcióvihart okoz.)
3. **Jelölési ICD:** forrás × cél × elem szerint 30 tick. A 0,25 s-os Szúrássorozat így nem jelöl minden ütéssel.
4. **Reakció-ICD célpontonként** (`target_icd_ticks`, alap 60). Két játékos váltakozó Tűz–Jég ütése sem ad 2 reakciót másodpercenként.
5. **Kemény CC-t adó reakció** a közös DR-csoportba tartozik, bosson a törésmérőt tölti (COMBAT 4.3), PvP-ben puha hatássá alakul (2.6).
6. **10–12 kézi reakció 28 elempárra:** a maradék 16–18 pár „felülírás” lesz. Ezt a UI-nak és a játékosnak érthetően jeleznie kell, vagy
   a WD néhány általános reakciócsaládot ad (például „kioltás”: mindkét jel elfogy, kis sebzés). Technikailag mindkettő ugyanaz a tábla. [NY]

### 2.4 Determinizmus a 60 Hz-es szimulációban (A-010) [J]

- **Minden időzítő egész tick.** A betöltő a másodperceket egyszer váltja tickre. A mai kód `float` + `EPSILON` megoldása a meglévő
  modellekben maradhat, az új motorban nem.
- **Rögzített sorrend tickenként:** (1) bemenetek → cast-indítások; (2) mozgás; (3) találatgyűjtés listába; (4) **rendezés**
  `(forrás entitás-id, cast_seq, alindex)` szerint; (5) alkalmazás egyenként: sebzés → jel vagy reakció → hatás; (6) lejáratok és DoT-tickek
  (ezek a *következő* tick (3) lépésébe kerülnek, mint saját forrású találatok); (7) regeneráció; (8) végső-töltés.
- Két játékos azonos tickű, ugyanarra a célra eső találatának sorrendjét az entitás-id dönti el. Ez önkényes, de determinisztikus és visszajátszható.
- Véletlen nincs. Ha lesz (krit), a mag `hash(tick, forrás, cél, cast_seq)`. Az ugrás célja: legkisebb egész távolság², egyenlőségnél a kisebb entitás-id.

### 2.5 Teljesítmény (a GDScript-tick költsége) [J]

300 lény × 6 hatás × tickenkénti ciklus GDScriptben becslésem szerint 2–4 ms a 16,6 ms-os tickből (TECH 1.2 kockázat). Ezért:
**eseményvezérelt lejárat** (időzítőkerék: `tick → [hatás-id]`), a DoT a saját intervallumán ütemezve, és csak az aktív hatású entitások
érintettek. Elfogadási mérés az M3-ban: 300 entitás, entitásonként 3 aktív hatás mellett ≤ 1 ms/tick (headless, a CI-gépen). [J]

### 2.6 Hálózati kódolás (snapshot, bájtköltség) [J]

| Adat | Hogyan | Költség |
|---|---|---|
| Elemjel | snapshot: 1 bájt/entitás (3 bit elem, 5 bit maradék idő 0,25 s-os lépésben) | 50 látható entitás × 20 Hz = **1 KB/s** |
| Hatások | **esemény** (megbízható csatorna): `StatusApplied {entitás 2 B, hatás 1 B, kezdő tick delta 2 B, időtartam 1 B}` = 6 B; a lejárat a kliensen számolódik | erős harcban ~10 esemény/s → ~60 B/s |
| Hatás-ellenőrzőösszeg | snapshot, 2 Hz-en: 1 bájt CRC8 entitásonként; eltérésnél újraszinkronizálás | ~100 B/s |
| Reakció | esemény: `Reaction {cél 2 B, reakció 1 B, kiváltó 2 B, tick 2 B}` = 7 B (a VFX és a sebzésszám ebből) | elhanyagolható |
| Saját végső-töltés | a saját állapotban 1 bájt (0–255) | elhanyagolható |
| Mások végsője kész-e | 1 bit (PvP-olvashatóság) | elhanyagolható |

Összesen ~+10% a `TECH_ARCHITECTURE.md` 5.4 becsült ~12 KB/s/játékos értékéhez képest. A teljes hatáslista snapshotban (2–3 B/entitás) +25% lenne,
ezért nem javaslom. [J]

### 2.7 Csapatreakciók: kié a sebzés, ki kap töltést [J]

- A jel tárolja a **felrakóját** (csak a szerveren, a hálózaton nem kell). A reakció **forrása a kiváltó** (a második elem gazdája): övé a
  sebzésszám, a fenyegetés és a találat-esemény.
- **Végső-töltés:** a kredit szerint (alap 60% a kiváltónak, 40% a felrakónak), így a csapatmunka mindkét félnek megéri. Mesteri XP (PvE):
  mindkettőnek a reakciót kiváltó, illetve a jelet felrakó képesség pályáján.
- Egyedül is van reakció: a fegyver és a kiegészítő két eleme egymással reagál. Ezért a balanszmediánnak tartalmaznia kell az egyéni reakciókat is (6.1).

### 2.8 PvE és PvP különbségei [J]

| Szabály | PvE | PvP (párbaj, aréna) |
|---|---|---|
| Jel a játékoson | igen (a lények is jelölnek), látható ikon és sprite-árnyalat | igen |
| Reakciósebzés | teljes | ×0,6, és egy reakció ≤ 8% max. HP (R2: a reakciónak nincs saját telegraphja) |
| Kemény CC-t adó reakció | közönséges lény: teljes; elit: DR; boss: törésmérő | puha hatássá alakul (például fagyás → 1,5 s, 50%-os lassítás) |
| Villám-ugrás | jelalapú, legfeljebb 3 ugrás | legfeljebb 1 ugrás játékosra |
| Lény-reakció a játékoson | két lény jelei reagálhatnak, de ≤ 8% max. HP, kivéve a telegraphos bossmechanikát | – |

## 3. Telegraph és tisztesség

### 3.1 Windup-padlók a feloldott változatokon [J]

- A CI-validátor nem az alapformát, hanem **minden feloldott változatot** ellenőriz (forma × 9 elemállapot × mód + felülírások, ~2000 sor):
  R1: PvE-ben ellenségre ≥ 21 tick (0,35 s); PvP-ben, ha az **elsődleges találat + a legnagyobb kiváltható reakció** ≥ 15% max. HP, akkor
  ≥ 27 tick (0,45 s, D-038); R2: 12 tick alatti windupnál egy találat ≤ 8% célpont-HP.
- Példa, amit ez kiszűr: a vázlat Hátbaszúrása (0,15 s windup, 2,5× hátulról, „átkozott célt mindig kritikusan”) 2,5 × 2 = 5× szorzóval
  PvP-ben biztosan átlépi az R2-t. Ez nem tartalmi hiba, hanem a sebzés–windup költségvetés jelzése: vagy hosszabb windup, vagy a krit
  PvP-ben ne halmozódjon a hátszorzóval.
- A **lények elemes támadásai** ugyanazt a 0,35 s-os padlót kapják. Az elem a windupot sosem rövidíti (a felülírás-fehérlista ezt kizárja).

### 3.2 Villanás, teleport, láthatatlanság PvP-ben [J]

| Elem a vázlatból | Probléma | Javaslat |
|---|---|---|
| Árnylépés „a cél mögé” | célpontrögzítés (D-013: nincs tab-target), azonnali teleport (R3), a visszatekerés rossz helyre teheti a találatot | **dash** a célzás irányába, 2,5 tile, ≥ 9 tick, átsuhan a lényeken (`pass_through`); ha átsuhant egy célon, a háta mögé ér. Ugyanaz az eredmény tudásból, nem rögzítésből |
| „Ezer árny”: 3 s sebezhetetlenség, ugrálás 5 cél között | célrögzítés; 3 s alatt minden bossmechanika kikerülhető; PvP-ben válasz nélküli; 5 teleport = rubberband | 0,5 s windup (árnytócsa, telegraph), utána **3 irányzott dash-csapás** (újracélozható, egyenként 9 tick, i-frame csak a dash alatt), az eltaláltak Árnyékjelet kapnak. Össz-i-frame ≈ 0,45 s |
| Láthatatlanság (Füstbomba és társai) | módosított kliens kirajzolja; arénában frusztráló | szerveroldali érdekeltségi szűrés (TECH 2.1); PvP-ben **„homály”**: 2 tile-on belül és mozgás közben vibráló körvonal; sebzésre megszűnik; ≤ 3 s, és utána 8 s-ig nem lehet újra |

**Általános végső- és mozgásszabály:** egyetlen képesség sem adhat 0,5 s-nál hosszabb folyamatos sebezhetetlenséget, és a teljes i-frame-
aránya 10 s-os ablakban ≤ 40% (a mai kitérés önmagában ~31%: 0,25 s / 0,8 s). A CI számolja buildenként (6.3). [J]

### 3.3 „Egyszerre legfeljebb 2 ellenfél készül támadásra” (D-039) [J]

- A támadási jegy szerveroldali (`AttackTokenPool` játékosonként); a lény a WINDUP előtt kér jegyet. Az elem ezen nem változtat: egy elemes
  támadás ugyanúgy 1 jegy.
- **Ami nem jegyköteles, de korlátozni kell:** (a) tartós talajfolt és aura (a lény mozgása, nem támadás) – egy játékos körül legfeljebb 2 aktív
  ellenséges folt; (b) **lény-reakció** (két lény jele reagál a játékoson): ez a játékos szemszögéből jelzés nélküli sebzés, ezért ≤ 8% max. HP;
  (c) **lény-ugrás/fröccsenés:** a lény támadása sosem talál a saját telegraphján kívül (E1), tehát lény-oldalon nincs szabad ugrás.
- A rajzó-kivétel (D-039) marad, de a rajzó **nem rakhat elemjelet**, különben a rajzók tömege reakciógéppé válik.

### 3.4 A telegraph-színek és az elemszínek ütközése (ART_AUDIO 4.3) [J] / [NY]

A fenntartott telegraph-színek: sárga = kitérhető, narancs = nagy sebzés, lila = CC, fehér = megszakítható vagy biztonságos. A kézenfekvő
elemszínek közül **négy ütközik:** Villám (sárga), Tűz (narancs), Árnyék (lila), Fény (fehér).

- **Szabály:** a telegraph kitöltése **mindig a veszélyt kódolja, sosem az elemet**. Az elem a castoló VFX-én (kéz, fegyver), a célpont
  jelikonján és egy 8×8-as elemglifán látszik a telegraph közepén.
- A `ART_AUDIO.md` 4.3 „perem = Erő” csatornája 3 Erőre és a halandóra készült. 8 elemhez a 2 px-es perem textúrája 640×360-on nem
  különböztethető meg biztosan. Javaslat: a perem maradjon az Erőké (ha a WD az elemeket az Erőkhöz rendeli), az elemet a glifa jelezze.
- Az elem-VFX palettái ne használják a telegraph telített árnyalatait (például Villám: ciánfehér, nem sárga; Tűz: mélyvörös–parázs, nem
  telegraph-narancs). Az Art Director dönt. **Átadás.**

## 4. A végső képesség

### 4.1 Töltési képlet [J]

```
töltés: 0..1000 egész pont; tele = 1000; használatkor 0-ra áll (részleges használat nincs)
Δ = ⌊ (hatásos_sebzés + w_heal · hatásos_gyógyítás) · K_tier ⌋ + reakció_kredit
  hatásos_sebzés   = a cél HP-jából ténylegesen levett rész (túlölés nem számít); csak töltést adó célon
  hatásos_gyógyítás = a nem túlgyógyított rész + az elnyelt pajzs; w_heal = 1,0
  K_tier = 1000 / (REF_DPS[sáv] · T_fill)       – REF_DPS: a balansz-szimuláció mediánbuildje az adott sávban; T_fill = 50 s
  reakció_kredit = 40 pont × kredit-arány (60/40, 2.7), a reakció-ICD korlátozza
ráta-plafon: csúszó 300 tickes (5 s) ablakban ≤ 2 × névleges (vagyis a leggyorsabb feltöltés ~25 s)
```

- **Következmény:** a boss-harconkénti végsők száma ≈ `boss_HP / (REF_DPS · T_fill)`, **a build DPS-étől független**: a gyorsabb build
  gyorsabban tölt, de rövidebb a harca is. A Spóraanya D-020-célja (60–120 s) mellett ez a CD „harconként 1–2” kérésének felel meg.
  Ezt a szimuláció egyetlen paraméterrel (`T_fill`) hangolja. [J]
- **Csoportban** a boss HP-ja szublineárisan nő (`f(n)`, TECH 3.4), ezért fejenként kevesebb végső jutna. Korrekció: instance-ban
  `K_tier × n / f(n)`. [J]
- Kapott sebzésből nincs töltés (a „beállok a tűzbe” stratégiát jutalmazná). Tudást jutalmazó változat: a **tökéletes kitérés** (az i-frame elnyel
  egy találatot) +20 pont, 1 s ICD-vel. [NY]

### 4.2 A farmolás ellen [J]

- **Csak töltést adó cél számít:** a lényadatban `grants_ult_charge` (alapértelmezés: igaz; edzőbábu, saját idézett lény, NPC-társ: hamis);
  PvP-ben az aréna/párbaj ellenfele.
- **Harcon kívüli lecsengés:** ha a játékos nincs harcban (a `RegenModel` meglévő definíciója), 10 s után 10%/s-mal fogy. Nincs „feltöltöm a
  trash-en, aztán bemegyek a bosshoz” bankolás. A zóna- és instance-váltás 0-ra állít.
- **Gyakorló mód:** a városi bábunál a végső szabadon tölthető, de egy `practice` jelzővel, amely a bábu körzetéből kilépve törlődik.
- **Ráta-plafon:** rajzók elleni területi sebzéssel sem tölthető 25 s alatt.

### 4.3 PvE- és PvP-hangolás [J]

| | PvE | PvP |
|---|---|---|
| `T_fill` | 50 s (a mediánbuild névleges ideje) | 40 s, saját `REF_DPS_pvp` (a PvP-szorzók után) |
| Kezdő töltés | 0 | 0, **körönként** nullázódik |
| Windup | ≥ 0,35 s, ha ellenségre kitérhető | mindig ≥ 0,45 s (minden végső „nagy sebzés”) |
| Sebezhetetlenség | ≤ 0,5 s egyben (3.2) | ugyanaz |
| Olvashatóság | – | „kész” jelzés az ellenfél keretén (1 bit, 2.6) |

### 4.4 Viszony az erőforrás-teszthez (TV-001) [J] / [NY]

- **Összefér:** a végső külön mérő, nem erőforrás. A HUD-on nem új sáv, hanem a végső-hely kitöltődő kerete (UI 3.3).
- **De a TV-001-et újra kell specifikálni:** az E-C „Fókusz csak a varázslatokra” a *szabad helyek iskolai képességeire* épült. Ha a 2+2+1
  sávval a szabad hely megszűnik, „varázslat” nincs. Új változat: **E-C′ = Fókusz a 2 kiegészítő-képességen**, a fegyverképesség csak
  cooldownos. Ez ugyanazt a kérdést teszteli („a fegyver mindig megy, a másik oldal döntés”). [NY] (CD/WD)
- A teszt tartsa **állandóan** a végső szabályait mindkét módban, és mérje a végsők számát harconként is. Várható hatás: a végső a „gazdálkodási
  döntés” egy részét már megadja, így az E-A (csak cooldown) esélye nő. Ezt a döntési szabály ne tekintse torzításnak.
- A `resource_rules.json` kapcsoló (CHARACTER 4.3) a `combat_rules.json` része lesz, a séma változatlan: `mode`, `max`, `regen_per_s`, `on_basic_hit`.

## 5. Gyógyítás csak a kiegészítőből [J] / [NY]

| Szabály | Mit jelent technikailag |
|---|---|
| D-027 (gyógyítás harcban képességből) | **Összefér**, csak szűkül: `heal` szerepű hatás kizárólag `category: support` kiegészítő képességén lehet. A validátor tiltja a fegyveren, a harci kiegészítőn és a végsőn. Az élet-szívás is gyógyítás, ezért szintén tilos (különben kiskapu). |
| D-021 (passzív regen csak harcon kívül) | **Változatlan.** A gyógyító képesség nem nullázza a regen-időzítőt, a támadó igen (`PROGRESSION_TECH.md` 2.4). |
| „Minden elem tud gyógyítani” | a 3 támogató kiegészítő × 8 elem = 24 gyógyító készlet; az elem a `heal` szerep kísérőjét adja (Tűz: HoT-rész, Víz: tisztítás, Föld: pajzs…) |
| Pajzs/elnyelés | külön hatástípus (`absorb`), **nem gyógyítás**. Ha a harci kiegészítő (Pajzs) kaphat elnyelést, a harci buildeknek is van túlélési eszköze. [NY] |

**D-023 (egyéni túlélés harci kiegészítővel) – kockázatot jelzek:**

1. Harci kiegészítővel (Pajzs, Dobótőrök, Varázskönyv, Csáklya, Tegez) a harcban **semmi nem gyógyít**. Egy 60–120 s-os boss egyedül csak
   kitéréssel, védekezéssel (blokk, elnyelés, DR) és **főzettel** teljesíthető. A főzet nem képesség, így nem sérti a szabályt. A közös
   cooldownja (20 s, CHARACTER 4.2) és az NPC-tartalék (D-023) a feltétel. A QA mérje meg: a harci kiegészítős buildek egyedüli boss-harca a
   250 ms-os reakcióidejű bottal ugyanúgy a 60–120 s-os sávban maradjon, főzettel (6.2).
2. **Kétkezes fegyvereknél fordított a baj:** a Nagykard, a Lándzsa és a Bot mellé csak Talizmán vagy Totem jöhet, mindkettő gyógyító. Ez a
   3 fegyver mindig gyógyítóképes, és sosem kap harci kiegészítőt. A legális fegyver–kiegészítő párok: 4 egykezes × 7 + Íj × 3 + 3 kétkezes × 2
   = **37**. A kétkezes buildek választéka így a töredéke az egykezesekének. Javaslat: a **Csáklya legyen viselt** (övre akasztott), így minden
   kétkezes fegyver mellé választható (→ 40 pár). A Csáklya PvP-ben csak önmagát húzhatja, ellenfelet nem (R5). [NY]
3. A végső ne gyógyítson, hacsak nem támogató kiegészítő eleméből választott. Ezt a profil-validálás (1.6/4) ellenőrizheti. [NY]

## 6. Balansz-módszertan a nagy mátrixhoz

### 6.1 A mátrix mérete és a felbontás [J]

Teljes buildtér: 37 pár × C(6,2) = 15 fegyverképesség-pár × C(5,2) = 10 kiegészítő-pár × 8 × 8 elem × 2 végső ≈ **710 000** (a halandó
elemmel ~900 000). Ez analitikusan (Python, ~0,3 ms/build) egy éjszakai futásban bejárható, geometriával (GDScript) nem. Ezért rétegesen:

| Szint | Mit | Mikor | Eszköz |
|---|---|---|---|
| 0. Költségvetés | minden alapforma `power` becslése (DPS-egyenérték, CC-másodperc, mozgás, gyógyítás); minden elem `budget_mul` átlaga szerepenként ±5%-on belül | minden commit | `validate_data.py` |
| 1. Feloldott változatok | R1–R5, felülírás-fehérlista, `applies_mark`, gyógyításforrás, i-frame | minden commit | `validate_data.py` + GDScript `AbilityResolver` |
| 2. Mag-mátrix | 37 pár × 9 × 9 elem, képességpárként a legjobb 3 (mohó választás) ≈ 9 000 build | minden commit (~3 s) | `tools/qa/balance_sim.py` |
| 3. Teljes mátrix | mind a ~710 000 build, analitikusan | éjszaka / kézi | `balance_sim.py --full` |
| 4. Valódi mag | a 3. szint legjobb és legrosszabb 20 buildje + 50 rögzített magú véletlen build headless GDScript-szimulációban | éjszaka | `test_balance_builds.gd` |

- **Forgatási politika:** a szimulált játékos prioritási listával dönt, és **reakciótudatos** (ha a célon X jel van, és van Y elemű képessége,
  amely reagál vele, azt választja). Reakció nélkül a kételemű buildeket alulmérnénk.
- **Halandó nullpont és mono vs. duál:** a kő nélküli build a referencia. Az egyelemű (mono) build egyedül nem kap reakciót, ezért kell neki
  egy saját előny (például „rezonancia”: hosszabb jel), különben a duál mindig nyer. Cél: mono ≈ duál, ±10%-on belül. [NY] (WD)

### 6.2 Célszámok [J]

| Metrika | Cél | Forrás |
|---|---|---|
| Egyedüli Spóraanya-harc | 60–120 s minden buildre; **egyik sem > 30%-kal gyorsabb a mediánnál** | D-020, PROGRESSION 7., TV-004 |
| Elem-semlegesség | elemenként a legjobb build ≤ 10%-kal tér el a többi elem legjobbjától | új |
| Végső / harc | 1–2 minden buildre | 4.1 |
| Kemény CC | egy célponton bármely 10 s-ban ≤ 3 s (PvE elit és PvP) | COMBAT 7., TV-004 |
| PvP-mátrix | egyik build nyerési aránya sem > 60% a mezőny ellen, 200/300/400 ms reakcióidővel | TV-006 |
| Gyógyítás | támogató build HPS-e < a referencia-boss DPS-e kitérés nélkül (nincs „arcból tankolás”) | új |

### 6.3 Degenerált kombinációk automatikus keresése [J]

| Degeneráció | Keresés | Küszöb |
|---|---|---|
| Végtelen kábítás | optimális CC-ütemező (mohó, DR-rel és reakciókkal) buildenként, 60 s-on | ≤ 3 s / 10 s |
| Végtelen láthatatlanság | lopakodási lefedettség a cooldown-csökkentés plafonjával (20%, ITEMS 2.2) | ≤ 50% / 30 s, újrabelépés-tiltás érvényes |
| Végtelen gyógyítás | HPS a 0 kitérésű referencia-sebzés ellen; gyógyítás célszám szerint plafonozva | lásd 6.2 |
| Végtelen sebezhetetlenség | i-frame-arány (kitérés + dash + végső) | ≤ 40% / 10 s |
| Cooldown-visszaállító hurok | a `reset_cooldown` hatás csak fehérlistán, ICD-vel; „ölésre visszaállít” + rajzó-tömeg szimuláció | ≤ 2× névleges használat/perc |
| Reakcióvihar | reakció/s egy célponton, 4 fős csapattal | ≤ 1/s (ICD) |

A találat BAL-jegy a `docs/qa/` alatt; a küszöböt átlépő build a CI-ben figyelmeztetés (3. szint) vagy hiba (1–2. szint).

### 6.4 Ellenállás-szabályok [J]

- Lényenként elemenként legfeljebb **±25%** (`creatures.json → resist: {"fire": 250}` ezrelékben), immunitás fontos tartalomban nincs (a validátor tiltja).
- **Kritika:** a ±25% egyetlen lényen rendben van, de ha egy egész régió vagy boss-encounter Tűzálló, a monotűz build TTK-ja 1,33×, és kiesik
  a „≤ 30%-os eltérés” célból. Ezért: **encounterenként az elemenkénti átlagos ellenállás ≤ 10%**. A bossok elemidentitása inkább a
  **jel időtartamán** látsszon (például „Tűzlény: a Tűzjel fele annyi ideig tart”), ne a sebzésen.
- Játékos-ellenállás (jegy, ITEMS 2.2): PvP-ben plafon 15%, rangsorolt arénában kiegyenlítve (D-038).

## 7. Fejlődés technikailag (mesteri szint és Vándorrang 0–70)

### 7.1 Mi a mesteri szint új egysége? [J] / [NY]

| Egység | Pályák | Vélemény |
|---|---|---|
| **Fegyver + kiegészítő** | 8 + 8 = 16 | **javasolt**: a képességek forrása a tárgy (D-024), a fák (D-025) a tárgy képességeinek ágválasztásait adják |
| + elem | 24 | **nem javaslom:** az elemkő „harcon kívül szabadon cserélhető”, de az elem-mesteri szint a cserét a gyakorlatban büntetné (grind), és a balansztér +1 dimenziót kap |

A XP-forrás a meglévő (`PROGRESSION_TECH.md` 1.5): elfogadott találat töltést/XP-t adó célon, plafonnal. Fegyverképesség és alaptámadás →
fegyverpálya; kiegészítő → kiegészítőpálya; reakció → mindkét érintett pálya (2.7); végső → a két pálya fele-fele arányban.

### 7.2 A Vándorrang 0–70 megtartása: két tiszta változat [J]

| | **V-A: a legjobb 7 pálya összege** (javasolt) | V-B: arányos rang |
|---|---|---|
| Képlet | `rang = Σ min(szint, 10)` a 7 legmagasabb pályára | `rang = ⌊70 · Σ szint / (pályák · 10)⌋` |
| Plafon | mindig pontosan 70, új fegyverrel sem nő | 70, de új pálya felvételekor a rang csökkenhet (a nevező nő) – ez kerülendő |
| „1 szint = 1 rang” | igen, a legjobb 7 pályán belül | nem: 16 pályánál 1 rang ≈ 2,3 szint |
| Szélesség jutalma | 7 pályáig (például 4 fegyver + 3 kiegészítő) | minden pálya |
| Egy fegyver maxolva | rang 10 | rang 4 (lassú érzet) |
| Tárolás | nincs: a mesteri XP-ből számolódik (`PROGRESSION_TECH.md` 1.4 elve) | ugyanígy |

A D-037 szövege „7 iskola × 10”. A V-A ennek **szerkezeti megfelelője**: 7 beszámító pálya × 10, nyers erő nélkül. A CD-nek csak azt kell
jóváhagynia, hogy a „7” a legjobb 7 pályát jelenti, nem 7 rögzített iskolát. [NY]

### 7.3 Migráció a `PROGRESSION_TECH.md`-ből [J]

Mentett adat nincs (1.6), ezért ez dokumentum- és sémamigráció, nem adatmigráció: `masteries.json` `kind: school` → `weapon`/`offhand`; a
`mastery_scaling` nyers sebzése törlődik (A-3); az iskolánkénti kis fák → pályánkénti kis fák (5–8 csomópont, D-025), ahol az ágválasztás
a `ResolvedAbility` egy módosítója (1.1); a `loadout_rules.json` `free` helye és a `requires_mastery` mező megszűnik.

## 8. M3-prototípus-kör (a legkisebb bizonyító szelet)

### 8.1 Tartalom [J]

| Elem | Választás | Miért ez |
|---|---|---|
| Fegyver (2) | **Kard** (egykezes, közelharc) · **Íj** (kétkezes, távolsági) | kezességi szabály, melee + lövedék, a `PROGRESSION.md` 7. és a CHARACTER 1.5 kezdő fegyverei |
| Kiegészítő (2) | **Pajzs** (harci, csak a Karddal) · **Talizmán** (támogató, viselt, mindkettővel) | gyógyításforrás-szabály, harci vs. támogató, 3 legális pár |
| Elem (3) | **Tűz, Jég, Villám** | a három legkockázatosabb szabálytípus: DoT (Tűz), CC → DR (Jég), ugrás (Villám) |
| Reakció (3) | Tűz + Jég (gőz: vakító felhő, puha), Jég + Villám (ridegítés: +sebzés, a hűtött jel elfogy), Tűz + Villám (túlterhelés: kis robbanás, hátralökés) | mindhárom pár; a kemény CC-t adó reakció a 4. lehet (Víz nélkül nincs fagyás), M3b |
| Végső (2) | 1 Tűz, 1 Villám | töltés, ráta-plafon, PvP-szabály |
| Képességek | Kard 5, Íj 5, Pajzs 4, Talizmán 4, végső 2 = **20 alapforma**; kulcsfelülírás: Kard 1 × 3 elem | elemszabály + felülírás + validátor |
| Árnyék, lopakodás, Orvgyilkos-példa | **M3b** | az érdekeltségi szűrés M2-függő; az orvgyilkos-kombók (3.1, 3.2) önálló kört érdemelnek |

### 8.2 Mit mérünk, és mi az elfogadás [J]

| # | Elfogadási feltétel | Kapcsolat |
|---|---|---|
| E1 | A kódban nincs elemnév és képességszám: egy teszt a `game/scripts/` alatt keres (`"fire"`, `"lightning"`…) → 0 találat | A-005 |
| E2 | `AbilityResolver`: ugyanabból a bemenetből bitre azonos `ResolvedAbility` és hash; a Python-modell a 20 formán ±0 egész eltéréssel egyezik | 2.4, 6.1 |
| E3 | A validátor mind a ~170 feloldott változaton (20 forma × 4 elemállapot × PvE/PvP + felülírások) lefut, R1–R5 + gyógyításforrás + `applies_mark` hibás adaton bizonyítottan elbukik | 3.1, 5. |
| E4 | Mind a 3 × 16 build (pár × elempár) egyedül 60–120 s alatt viszi a Spóraanyát; egyik sem > 30%-kal gyorsabb a mediánnál; mono ≈ duál ±10% | D-020, TV-004 |
| E5 | Kemény CC ≤ 3 s / 10 s, i-frame ≤ 40%, reakció ≤ 1/s/cél minden buildben | 6.3, TV-004 |
| E6 | Végső: 1–2 Spóraanya-harconként minden buildnél; edzőbábun 0 töltés | 4.1–4.2 |
| E7 | Telegraph-találati arány (250 ms-os bot): ≥ 90% kitérés a lények elemes támadásai elől; ≤ 2 windup egyszerre egy játékosra | TV-004, D-039 |
| E8 | Állapotmotor: 300 entitás, 3 aktív hatás mellett ≤ 1 ms/tick | 2.5 |
| E9 | 8 irányú mozgás és kitérés változatlan a dash-képességek mellett is (egész pixel, 120 px/s átlag) | TV-002 |
| E10 | Irányzott képesség és ugrás: az irány a kezdő tickben rögzül, a hitbox szabad szögű, a VFX 8 előre rajzolt szögből választ | TV-003 |
| E11 | TV-001 az E-A vs. E-C′ változattal (4.4), a végső mindkét módban azonos | TV-001 |
| E12 | „Helyi szerver” módban bot–bot párbaj mesterséges 50/100/150 ms-os késleltetéssel: a jel- és reakcióesemények sorrendje determinisztikus, a reakcióablak mérhető (a TV-005 előmérése; a valódi hálózat az első PvP-mérföldkő) | TV-005 |

**Becslés:** a `PROGRESSION_TECH.md` 6.2 15–17 egységéhez képest +3–4 egység (állapot- és reakciómotor 1,5, elem-réteg a resolverben
0,5, végső 0,5, validátor-bővítés 0,5, QA-mátrix +1). Összesen **~19–21 agent-feladat**, ebből ~12 Lead Programmer. [J]

## 9. Ütközések

### 9.1 ARCHITECTURE A-001 – A-015 [J]

| Döntés | Viszony | Teendő |
|---|---|---|
| A-002, A-005, A-006 | megfelel (GDScript, minden adat a `game/data/` alatt, a kliens csak szándékot küld) | – |
| A-010 | megfelel; a jel- és hatásesemények a saját replikációs protokoll részletei (2.6) | – |
| A-011 | megfelel; az `item_instance.owner_kind = 'socket'` és a `loadouts` v2 sémabővítés, éles DB még nincs | élesítéskor migráció (AGENT_RULES 3: visszafordíthatatlan → CD) |
| A-015 | megfelel, ha a validátor a feloldott változatokat ellenőrzi (3.1). A PvP 0,45 s továbbra sincs az A-015 szövegében (A-2) | LP: az A-2 rendezése a „Rögzített döntések” módosításával → **CD-jóváhagyás** |
| Mappaszerkezet | új almappa: `game/data/abilities/` (és `items/`) | **CD-jóváhagyás** (mappaszerkezet, LP-szabály) |
| Autoload | nem kell: `AbilityDb`, `ElementDb`, `ReactionDb` statikus betöltők, mint a `CreatureDb` | – |

### 9.2 A GDD és a tervdokumentumok érintett pontjai (csak jelzés) [NY]

D-026 (5 hely összetétele: 2+1+2 → 2+2+1 végső), D-025 (2 szabad hely, iskolánkénti fák), D-037 („7 iskola × 10”, 7.2), D-027 (szűkül:
csak kiegészítőből), D-024 és D-028 (a stílusok sorsa nyitott; technikailag a módosító-lánc változatlanul viszi őket, de minden stílus egy
újabb balanszdimenzió – az M3 után javaslom eldönteni), `COMBAT_PVP.md` R3 (teleport: 3.2) és R5 (Csáklya-húzás PvP-ben). A D-030 Három
Erő és a 8 elem viszonya a WD-é (a `ART_AUDIO.md` 4.3 perem-csatornája ettől függ).

### 9.3 A `PROGRESSION_TECH.md` elavuló részei (nem módosítottam) [J]

| Rész | Mi avul el |
|---|---|
| 1.1 | a `masteries.json` iskolái, a `styles.json` (ha a stílus megszűnik), a `loadout_rules.json` szabad helye; új fájlok: 1.2 |
| 1.2 | `school` mező, `mastery_scaling.damage_pct_per_level` (A-3), másodperces időzítés (→ tick), `targeting.mode: facing` (D-029/D-036) |
| 1.3 | a 6 helyes `loadout_rules`, a `free` hely, a `requires_mastery` |
| 1.4 | a 6 elemű `loadout` és az iskolánkénti `masteries` (→ 1.6, 7.1) |
| 1.5 | `kind: school` (→ fegyver/kiegészítő pálya) |
| 2.3 | a státusztábla (→ 2.1–2.2: jel + hatás, DR); a lassítás `Π(1 − m)` szorzása helyett „az erősebb nyer” |
| 3.2 | `ability_slot` −1..5 → 0..4 (2 fegyver, 2 kiegészítő, 1 végső); új üzenetek: `StatusApplied`, `Reaction`, végső-töltés (2.6) |
| 6.1–6.2 | az M3-szelet (kard + bot + fagy-fókusz, 1 iskola, 1 stílus) és a becslés (→ 8.) |
| 7. | a fa-változatok összevetése a 2+2+1 sávval nagyrészt tárgytalan; a módosító-lánc (7.3) marad |

A billentyűkiosztás nem változik: a `UI_UX.md` KB-A öt helye (jobb egérgomb, Q, E, R, F) pontosan lefedi a 2 + 2 + 1-es sávot.

## 10. Döntésre vár (CD) – technikai kérdések

| # | Kérdés | Javaslat (Lead Programmer) |
|---|---|---|
| 1 | Mit módosíthat az **elemszabály**? | **Csak kísérőhatást** (elemjel + puha hatás) a képesség szerepe szerint, ICD-vel. Időzítést, területet és kemény CC-t csak a kulcsképességek kézi felülírása változtathat, fehérlistán (1.3, 2.3) |
| 2 | **Állapotmodell**: hány elemjel lehet egy célponton, és mi a fagyás helye? | **1 jel/célpont**, a jelek mindig puhák; a fagyás csak reakcióból vagy kulcsképességből, közös DR-rel; reakció mélység 1; PvP-ben a kemény CC-t adó reakció puha hatássá alakul (2.1–2.3, 2.8) |
| 3 | **Kétkezes fegyver + kiegészítő**: a Nagykard, a Lándzsa és a Bot csak gyógyító kiegészítőt kaphat | a **Csáklya legyen viselt**, így minden kétkezes fegyver mellé választható; PvP-ben csak önmagát húzhatja (5/2.) |
| 4 | **Végső töltése** | hatásos sebzés + hatásos gyógyítás, tier-referenciához normálva, + reakciókredit; ráta-plafon 2×; harcon kívül lecseng; edzőbábun 0; PvP-ben körönként 0; ≤ 0,5 s sebezhetetlenség; az „Ezer árny” és az Árnylépés a 3.2 szerint (4.1–4.3) |
| 5 | **Gyógyítás csak a kiegészítőből és a D-023** | a validátor kényszeríti (élet-szívás is tilos); a harci buildek túlélése: kitérés, blokk, elnyelés (`absorb` ≠ gyógyítás), főzet; a QA mérje a harci kiegészítős egyedüli boss-harcot (5.) |
| 6 | **Mesteri egység és Vándorrang** | pályák: 8 fegyver + 8 kiegészítő, elem-mesteri szint nincs; Vándorrang = **a legjobb 7 pálya összege** (V-A), így pontosan 0–70 marad (7.) |

**Átadások (javaslat):** World Designer – a Levegő és a Fény jele, a 28 elempár reakciótáblája vagy a reakciócsaládok, a mono-elem előnye, a
Csáklya besorolása, az E-C′ tartalma; Art Director – az elem-VFX palettái a telegraph-színeken kívül, az elemglifa (8×8), az alap-VFX +
elem-átfedés felépítés (1.4); QA – a 6. pont mátrixszintjei a `balance_sim.py`-ban, az E1–E12 tesztterv.
