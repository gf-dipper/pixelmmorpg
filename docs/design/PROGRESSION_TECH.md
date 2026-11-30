# Karakterfejlődés – technikai megvalósíthatósági terv (TASK-D2)

> **Szerző:** Lead Programmer · **Dátum:** 2026-11-30 · **Állapot:** tervezési javaslat, **nem rögzített döntés**.
> A játéktervezői rész a `docs/design/PROGRESSION.md` (World Designer). Ez a dokumentum csak azt vizsgálja, hogyan építhető meg
> technikailag a D-024 iránya (felszerelés-alapú képességek, mesteri szint, stílusok), és – a CD 2026-11-30-i kérésére – a
> „nagy skill tree” és a hibrid változat (7. pont).
> Kiindulópont: a mostani harcmag (`ARCHITECTURE.md` 9.5), A-005 (adatvezérelt), A-006 (szerver-authoritatív elv), P-003/P-004 (nyitott).

## 0. Röviden

- A harcmag **jól bővíthető**: az `AttackTimeline` már most általános fázisgép, a `Hitbox` téglalapot és kört is tud, a `Projectile`
  és a boss `slam_aoe` kódja kis paraméterezéssel játékos-képességgé általánosítható, a `MovementModel.speed_multiplier` és a
  `locked` mező kész a lassításhoz és a fagyasztáshoz. Új: képesség-végrehajtó, cooldown-tár, státuszhatások, módosító-lánc,
  karakterállapot-mentés (ma **semmilyen mentés nincs**), VFX-lejátszó, hotbar.
- A legfontosabb technikai javaslat: **egyetlen módosító-lánc** (`Modifier` → `ResolvedAbility`), amely a stílusokat, a
  fegyver-bónuszokat, a passzív fa-csomópontokat és a mesteri szint skálázását egyformán kezeli. Ezzel a 7. pontban vizsgált
  három változat (felszerelés / fa / hibrid) ugyanazon a végrehajtón fut; a különbség az, **honnan jön** a képesség és a módosító.
- M3-prototípus: 2 fegyvernem + 1 kiegészítő + 1 iskola + 1 stílus, ~12 képesség. Becslés: **~15–17 agent-feladat** (ebből ~10
  Lead Programmer) a felszerelés-alapú változatra; a nagy fa ~1,6×, a hibrid ~1,4× munka (7.6).

## 1. Adatmodell-javaslat

Minden tartalom JSON a `game/data/` alatt (A-005), a meglévő `{"entries": [...]}` formában (`tools/data/validate_data.py` ezt
ismeri). Az azonosítók `snake_case` stringek; a hálózaton egész indexre képezzük le (3.3). A sémabővítés koordinátori ellenőrzést
igényel (AGENT_RULES 3), a tartalom a World Designeré.

### 1.1 Fájlok

| Fájl | Tartalom | Gazda (séma / tartalom) |
|---|---|---|
| `game/data/abilities.json` | képesség-definíciók | LP / WD |
| `game/data/status_effects.json` | lassítás, fagyás, méreg (DoT), lopakodás stb. | LP / WD |
| `game/data/items/weapons.json` | fegyverek és kiegészítők: típus, címkék, adott képességek, módosítók | LP / WD |
| `game/data/masteries.json` | iskolák/fegyvernemek, XP-görbe, szint → skálázás | LP / WD |
| `game/data/styles.json` | stílusok: feltételek, aktív követelmények, módosítók | LP / WD |
| `game/data/loadout_rules.json` | slotok száma, slot → forrás szabály | LP / WD |
| `game/data/player.json` | marad; az `attack` blokk az „üres kéz” alaptámadás tartalékja lesz | LP |

### 1.2 Képesség-definíció (`abilities.json`)

```json
{"id": "frost_bolt", "school": "frost", "weapon_types": ["staff"], "tags": ["spell", "projectile", "frost"],
 "cost": {"resource": "focus", "amount": 15}, "cooldown": 4.0,
 "timeline": {"windup": 0.35, "active": 0.0, "recovery": 0.2, "move_during": "none", "cancel_by_dodge": "windup"},
 "targeting": {"mode": "facing"},
 "delivery": {"kind": "projectile", "speed": 180, "range": 224, "radius": 5, "pierce": 0, "count": 1, "spread_deg": 0},
 "effects": [{"type": "damage", "amount": 14, "knockback": 3},
             {"type": "status", "status": "chill", "duration": 3.0, "magnitude": 0.4}],
 "telegraph": {"kind": "line", "show": "pvp"},
 "anim": {"caster": "cast", "fallback": "attack"},
 "vfx": {"cast": "frost_cast", "travel": "frost_bolt", "impact": "frost_burst"},
 "mastery_scaling": {"damage_pct_per_level": 2.0, "cooldown_pct_per_level": -0.5, "max_level": 20}}
```

| Mező | Jelentés | Meglévő megfelelő |
|---|---|---|
| `timeline.windup/active/recovery` | fázisok (s), tickre pontosan | `AttackTimeline`, `player.json → attack` |
| `cooldown` | **képességenként**, start-to-start | `AttackTimeline.cooldown` |
| `move_during` | `none` / `slow` (szorzó) / `free` | `MovementModel.locked`, `speed_multiplier` |
| `cancel_by_dodge` | a kitérés melyik fázisban szakíthatja meg | `AttackTimeline.cancel()` |
| `targeting.mode` | `facing` (4 irány, D-008; módosítva: D-036) / `self` / `ground_offset` (N px előre) – egérrel célzás **nem** része az M3-nak | `CombatGeometry` |
| `delivery.kind` | `melee` (`hitbox: {shape,size,origin}` mint a `creatures.json`-ban) / `projectile` / `area` (`radius`, `delay`, `duration`, `tick_interval`) / `self` / `dash` | `Hitbox`, `Projectile`, boss `slam_aoe`, `DodgeModel` |
| `effects[]` | `damage`, `heal`, `status`, `knockback`, `stealth_enter`, `cleanse` | `DamageInfo` |
| `telegraph` | kitérhető jelzés: `ring`/`line`/`cone`; `show`: `always`/`pvp`/`never` | `SlamTelegraph`, `VolleyTelegraph`, `ChargeTelegraph` |
| `vfx` | effekt-azonosítók (5. pont) | `assets/effects/<id>/` |
| `mastery_scaling` | szintenkénti százalékos módosítók (a módosító-lánc egy forrása, 1.6). (D-025 és D-037 szerint frissítve, 2026-11-30: sem a mesteri szint, sem a Vándorrang nem adhat nyers erőt, ezért a példa `damage_pct_per_level: 2.0` értéke nem használható; az LP cseréli, `CHARACTER.md` 9. pont 2.) | új |

**Erőforrás:** a D-024 nem dönt róla (mana/fókusz/semmi). Technikailag a `cost` opcionális; ha nincs erőforrás, csak cooldown van.
Ez **játéktervezői kérdés** (PROGRESSION.md).

### 1.3 Fegyver, kiegészítő → képességhely

```json
{"id": "iron_sword", "slot": "main", "weapon_type": "sword", "tags": ["melee", "blade"],
 "abilities": ["sword_slash", "sword_lunge", "sword_whirl"], "modifiers": []}
```
`loadout_rules.json` (példa – a számok a WD/CD döntése):
```json
{"active_slots": 6,
 "slots": [{"index": 0, "source": "main", "fixed": "basic"},
           {"index": 1, "source": "main"}, {"index": 2, "source": "main"},
           {"index": 3, "source": "offhand"}, {"index": 4, "source": "offhand"},
           {"index": 5, "source": "free", "requires_mastery": 5}]}
```
Szabály: egy slotba csak olyan képesség tehető, amelyet a slot forrása (az épp viselt fő fegyver / kiegészítő) **ad**, vagy a
`free` slotnál bármely olyan képesség, amelynek az iskolájában a karakter elérte a `requires_mastery` szintet. A validálás egy tiszta
függvény: `LoadoutRules.validate(state, items_db, abilities_db) -> Array[String]` (üres = érvényes) – ugyanaz fut kliensen és szerveren.

### 1.4 Loadout és karakterállapot (mentés)

```json
{"schema_version": 1, "character_id": "local-1",
 "equipment": {"main": "iron_sword", "offhand": "frost_focus"},
 "loadout": ["sword_slash", "sword_lunge", "sword_whirl", "frost_bolt", "frost_nova", "mend"],
 "loadout_profiles": {"solo": [...], "boss": [...]},
 "masteries": {"sword": 1840, "frost": 220},
 "styles": {"discovered": ["spellblade"], "active": "spellblade"},
 "counters": {"ability_uses.frost_bolt": 112, "kills.spore_mother": 1},
 "flags": ["secret.frozen_shrine"]}
```
- A mesteri szintet **nem tároljuk**, csak az XP-t; a szint a görbéből számolódik (nincs eltérés görbe-hangolás után).
- `counters`/`flags`: a stílusfeltételekhez (1.5). Csak a szerver írja (3.).
- **Ma nincs mentés.** M3-ban: `CharacterStore` interfész, prototípus-implementáció `user://characters/<id>.json`, migráció a
  `schema_version` alapján. M2/M3 után a szerver-oldali tároló cseréli (P-004). A tárolás helye és formája **core döntés** (6.3).

### 1.5 Mesteri szint (XP-görbe)

```json
{"id": "frost", "kind": "school", "max_level": 20,
 "xp_curve": {"type": "power", "base": 100, "exponent": 1.6},
 "xp_sources": {"hit_creature": 1, "kill_creature_per_hp": 0.1, "per_target_cap_per_min": 30}}
```
- `xp(level) = round(base * level^exponent)` (kumulált tábla gyorsítótárban). Tiszta osztály: `MasteryCurve.level_for(xp)`,
  `xp_for(level)`; Python-tükör a `balance_sim`-ben (4.).
- Forrás: csak **elfogadott** találat élő, nem barátságos, XP-t érő célponton (`Hurtbox.accept_hit` → `true`), célpontonkénti/
  percenkénti plafonnal (gyakorló báb, egymást ütő játékosok elleni farmolás ellen). A képesség `school`-ja és a fegyver
  `weapon_type`-ja kap XP-t (a WD dönti el, mindkettő vagy csak az egyik).

### 1.6 Stílus és a közös módosító-lánc

```json
{"id": "spellblade", "hidden": true, "exclusive_group": "style",
 "unlock": {"all": [{"mastery": "sword", "min_level": 5}, {"mastery": "frost", "min_level": 5},
                    {"counter": "ability_uses.frost_bolt", "min": 50}, {"flag": "secret.frozen_shrine"}]},
 "active_requires": {"main_weapon_type": ["sword"], "offhand_tags": ["frost"]},
 "modifiers": [{"target": {"tags_all": ["melee"]}, "op": "add_effect",
                "value": {"type": "status", "status": "chill", "duration": 1.5, "magnitude": 0.2}},
               {"target": {"ability": "frost_bolt"}, "field": "cooldown", "op": "mul", "value": 0.85}]}
```
- **Feltétel-nyelv:** kicsi, zárt predikátumkészlet (`all`/`any`/`not`, `mastery`, `counter`, `flag`, `equipped_tag`) – nem
  szkript, így szerveren biztonságosan kiértékelhető és a validátor ellenőrizheti.
- **Módosító:** `{target, field, op, value}`; `op`: `add`, `mul`, `override`, `add_effect`, `replace_delivery`. A célzás
  azonosítóra vagy címkére. **Egy helyen alkalmazva:** `AbilityResolver.resolve(def, sources) -> ResolvedAbility`, rögzített
  sorrendben: alap → fegyver → mesteri szint → stílus → (fa-passzív, 7.) → `add`-ok, majd `mul`-ok, végül `override`. A
  feloldás **loadout-váltáskor és szintlépéskor** fut, nem tickenként (olcsó, gyorsítótárazható, determinisztikus).
- Aktív stílus egyszerre egy (`exclusive_group`); levétel/felvétel ugyanaz a validált művelet, mint a loadout-váltás (3.4).

## 2. A harcmag bővítése

### 2.1 Célszerkezet

```
CombatIntent (+ ability_slot, aim) ──► PlayerCombatModel.step()
                                          ├─ AbilityCaster ── CastChannel (AttackTimeline) + CooldownBank + Resource
                                          │      └─ jelek: cast_started / activated(ResolvedAbility) / cast_finished / cast_rejected(reason)
                                          ├─ StatusEffects (lassítás, fagyás, DoT, lopakodás) ─► MovementModel / Health
                                          ├─ RegenModel (D-021, változatlan)
                                          └─ DodgeModel
Node-réteg (Player): activated → AbilityDelivery.spawn(resolved, caster) → Hitbox / Projectile / AreaEffect / Dash
```

- **Egy „cast csatorna”**: egyszerre egy képesség lehet windup/active/recovery fázisban (`is_busy()` = mozgás zárva, mint ma).
  A **cooldown képességenként** külön (`CooldownBank`: `id → remaining`), mert a mostani `AttackTimeline` COOLDOWN fázisa
  csak egy támadásra jó. Megoldás: a csatorna `AttackTimeline`-ja `cooldown = 0`-val fut, a start-to-start cooldownt a
  `CooldownBank` tartja (ugyanazzal az `EPSILON`-os tickpontos visszaszámlálással).
- A mostani alaptámadás az `abilities.json` első képessége lesz (`basic_unarmed`, a `player.json → attack` értékeiből), így a
  M1-es viselkedés és tesztek (tickszámok) változatlanok maradnak – ez a regressziós kapu.
- `PlayerCombatModel.State.ATTACK` → `CAST` (a `get_state_name()` régi `"attack"` neve megmaradhat a képesség `tags`-e alapján,
  mert a `RegenModel`, a HUD és az E2E-bot erre épít).

### 2.2 Mi újrahasznosítható, mi új

| Elem | Meglévő | Teendő |
|---|---|---|
| Fázisgép | `AttackTimeline` (windup/active/recovery/cooldown, maradékidő átvitele, `cancel`, `skip_to_recovery`) | **Változatlanul** újrahasznosítható; új: tick-intervallumos „csatornázás” az ACTIVE alatt (`active_tick_interval`, jel: `pulse`) |
| Cooldown | `AttackTimeline.cooldown` | új `CooldownBank` (tiszta), képességenként |
| Közelharci terület | `Hitbox.set_rect/set_circle`, `CombatGeometry` (irányfüggő méret, `origin: front`) | változatlan; a `ResolvedAbility.delivery.hitbox` tölti |
| Lövedék | `Projectile`: egyenes, `enemy_attack` réteg, csak a `player` hurtboxot találja, a `spore_orb` beégetve | paraméterezés: csapat (`set_team` mint a `Hitbox`-nál), `vfx_id`, `pierce`, `on_hit` effektlista, `radius`; a fal-lekérdezés marad |
| Területi hatás | `BossBrain` `slam_aoe` + `SlamTelegraph` (a gyűrű **ugyanabból** az értékből, mint a hitbox) | kiemelés új `AreaEffect` Node-ba: `delay` (telegraph) → `Hitbox` kör → opcionális `duration` + `tick_interval` (talajra rakott DoT/gyógyító mező); a boss is ezt használja (egy kód, két felhasználó) |
| Sorozat/legyező | `BossBrain` projectile: `projectile_count`, `spread_deg`, `VolleyTelegraph` | a `delivery.count/spread_deg` ugyanígy |
| Roham/dash | `DodgeModel` (rögzített irány, `speed × duration`), `EnemyBrain` `charge` | `delivery.kind = dash`: `DodgeModel`-példány i-frame nélkül + mozgó `Hitbox` |
| Találat | `DamageInfo`, `Health.apply_damage`, `Hurtbox.accept_hit` | `DamageInfo` + `effects: Array`, `tags`, `ability_id`, `is_backstab`; a `Hurtbox` változatlan |
| Gyógyítás | `Health.heal`, `healed(amount, source)`, `Hud.show_heal_number` | `source = "ability"`; lásd 2.4 |
| Lassítás/fagyás | `MovementModel.speed_multiplier`, `locked` | új `StatusEffects` írja; az `EnemyBrain`/`BossBrain` sebességét és `step`-jét is szorozza/szünetelteti |
| Telegraph-rajzolás | `SlamTelegraph`, `VolleyTelegraph`, `ChargeTelegraph` | közös `TelegraphFactory` a `telegraph.kind` alapján |
| Effekt-lejátszás | `SlashEffect` (a `slash` beégetve, placeholder-ívvel) | általános `VfxPlayer` (5.); a `SlashEffect` ennek egy esete lesz |
| Adatbetöltés | `JsonData.load_dict`, `CreatureDb` (statikus, csak olvas) | `AbilityDb`, `ItemDb`, `StyleDb`, `MasteryDb` ugyanígy, **autoload nélkül** |
| Ellenség-célzás | `player` csoport | lopakodásnál szűrés (2.5) |

### 2.3 Státuszhatások (`StatusEffects`, tiszta osztály)

| Hatás | Megvalósítás | Halmozás (javaslat, WD dönti) |
|---|---|---|
| `slow` / `chill` | `speed_multiplier = Π(1 − m)`, alsó korlát pl. 0,3 | erősebb felülír, időtartam frissül |
| `freeze` / `root` | `movement.locked`, a cast-csatorna szünetel (fagyás) vagy csak a mozgás (root) | nem halmozódik; utána rövid immunitás (PvP lánc-fagyasztás ellen) |
| `dot` (méreg, égés) | `tick_interval` + akkumulátor, mint a `RegenModel`-ben (egész HP, `EPSILON`) | forrásonként külön példány, max N |
| `stun` | AI-n: a brain `step` nem fut; játékoson: `HURT`-szerű zár | rövid, immunitással |
| `stealth` | 2.5 | – |

A hatások lejárata tickalapú, a `step(delta)` sorrendje rögzített (health → status → regen → cast), így determinisztikus.

### 2.4 Gyógyítás képességből vs. D-021

A D-021 (3) „harc közben nincs gyógyulás” a passzív regenerációra készült. A gyógyító képesség ezzel **ütközik**, ha szó szerint
olvassuk → **CD/WD-döntés kell** (javaslat: a D-021 a passzív regenre vonatkozik, a képesség-gyógyítás harcban is működik, de
cooldown/erőforrás korlátozza). Technikailag: a `heal` effekt `Health.heal`-t hív, `healed(amount, "ability")` jelet küld; a
`RegenModel` időzítőjét **nem** nullázza (nem támadás), a támadó képességek viszont igen (`regen.notify_combat()`, mint ma az
`attack.start()`-nál). A mécses-gyógyítás változatlan.

### 2.5 Lopakodás és orvtámadás (vázlat)

- `stealth` státusz: belépés képességgel, harcon kívül vagy rövid harci kitérővel; **megszakad** támadáskor (cast `activated`),
  elfogadott találatkor, illetve idő után. Mozgás közben `speed_multiplier` < 1.
- AI: az `EnemyBrain` aggro-ellenőrzése `aggro_range × stealth_detection` (pl. 0,3) távon belül veszi észre; a már üldöző lény
  `CHASE` → keresés (utolsó ismert pozíció) → `RETURN`. A `RegenModel.ENGAGING_STATES` ehhez igazodik.
- Orvtámadás: `is_backstab = dot(target_facing, dir_target_to_attacker) < −0,5` (a cél hátulról kapja). A lények már tartanak
  `facing`-et (`EnemyBrain.facing`), a boss is. Hatás: sebzésszorzó vagy extra effekt a képesség `effects`-ében
  (`{"type":"damage","backstab_mul":2.0}`).
- **MP-kockázat:** a lopakodó játékos pozícióját a szerver nem küldheti el azoknak a klienseknek, akik nem látják (különben egy
  módosított kliens kirajzolja) → érdekeltségi szűrés (interest management) kell, ez P-003-függő.

## 3. Multiplayer-szempontok (M2)

### 3.1 Felelősségmegosztás

| Szerver (authoritatív) | Kliens |
|---|---|
| slot → képesség feloldása a **szerveren tárolt** loadoutból | bemenet → `CombatIntent` (`ability_slot`, irány, `seq`) |
| cast-csatorna állapota, `CooldownBank`, erőforrás | saját cast előrejelzése: animáció, windup-VFX azonnal (a cooldown-ikon is) |
| találat-kiértékelés (`Hitbox`/`Projectile`/`AreaEffect`), sebzés, státusz, gyógyítás | `cast_rejected` esetén visszaállás (animáció megszakítása, ikon vissza) |
| mesteri XP, számlálók, stílus-feloldás, flagek | sebzésszám, VFX, hang – csak a szervereseményből |
| loadout-, felszerelés-, stílusváltás validálása; mentés | másik játékos castjának megjelenítése (esemény + interpoláció) |

A kliens **soha** nem küld sebzést, cooldownt vagy XP-t – csak szándékot. Ez a mostani A-006 elv egyenes folytatása; a
`PlayerCombatModel` ma is szándékból számol, így ugyanaz a kód fut a szerveren (headless) és előrejelzésre a kliensen.

### 3.2 A képesség-esemény hálózati formája (javaslat)

| Üzenet | Irány | Mezők |
|---|---|---|
| `InputFrame` | K → Sz | `tick`, `seq`, `move` (Dir), `ability_slot` (−1..5), `dodge`, `interact` |
| `CastStarted` | Sz → mindenki (érdekeltségi körben) | `tick`, `caster`, `ability_idx`, `dir`, `seq` (a saját előrejelzés egyeztetéséhez) |
| `CastRejected` | Sz → kezdeményező | `seq`, `reason` (`cooldown`/`busy`/`cost`/`invalid_slot`/`stunned`) |
| `Hit` | Sz → érintettek | `tick`, `source`, `target`, `ability_idx`, `amount`, `flags` (backstab, kill), `knockback_dir` |
| `StatusChanged` | Sz → érintettek | `target`, `status_idx`, `duration_ticks`, `magnitude` |
| `ProjectileSpawn` / `AreaSpawn` | Sz → érintettek | `id`, `tick`, `origin`, `dir`, `ability_idx` (a kliens determinisztikusan szimulálja a pályát, a találatot a szerver mondja meg) |
| `LoadoutChangeRequest` / `Result` | K ↔ Sz | a teljes kért állapot / elfogadva + új `ResolvedAbility`-hash vagy elutasítás okkal |

- `ability_idx`: az `abilities.json` rendezett indexe; kapcsolódáskor a kliens és a szerver **adat-hash-t** egyeztet (eltérés →
  nem lép be). Ez a `game/data/` egészére is jó (verziókezelés).
- Kitérhető telegraph és késleltetés: a szerver a windupot a saját tickjén indítja; a többi kliens a `CastStarted` `tick`-jéből
  számolja a hátralévő windupot (lag-kompenzáció nélkül a telegraph rövidebbnek látszik → a windup-minimumot a ping-költségvetéssel
  kell megválasztani, pl. ≥ 0,3 s ellenséges képességre – QA-mérés).

### 3.3 Loadout-váltás validálása

`LoadoutRules.validate` (1.3) + feltételek: (1) **harcon kívül**: ugyanaz a definíció, mint a `RegenModel`-ben (találat/támadás az
utolsó `out_of_combat_delay` s-ban, vagy őt célzó lény, aktív boss) – a meglévő `is_engaged_by_creatures()` logika szerver-oldali
változata; (2) a tárgy a karakteré és viselhető; (3) minden képességet ad a slot forrása, vagy a `free` slot mesteri feltétele
teljesül; (4) stílus: `discovered` és `active_requires` teljesül; (5) rátakorlát (pl. 1/s). Váltáskor a futó cooldownok
**megmaradnak** (különben a váltás cooldown-reset exploit).

### 3.4 Csalás elleni minimum

Mesteri XP csak szerver-eseményből (elfogadott `Hit`); célpontonkénti/percenkénti plafon; PvP-ben nincs XP (vagy külön szabály);
a stílus-`counter`ek szerveren nőnek; a mentést a kliens nem írja.

## 4. Tesztelhetőség és balansz-szimuláció

| Szint | Mit | Hogyan |
|---|---|---|
| Unit (GDScript) | `AbilityCaster`, `CooldownBank`, `StatusEffects`, `AbilityResolver`, `LoadoutRules`, `MasteryCurve`, feltétel-kiértékelő | Node nélkül, rögzített `delta = 1/60`, tickszám-pontos assertek (mint a `test_combat_core.gd`) |
| Adat (Python, CI) | `validate_data.py` bővítése | hivatkozások (ability → vfx, item → ability, style → ability/mastery), mezőtípusok, a windup ≥ minimum, tiltott `op` |
| Analitikus balansz (Python) | `tools/qa/balance_sim.py` bővítése | `build`: `{equipment, loadout, mastery levels, style}` + `rotation` (prioritási lista) → DPS, burst (első 5 s), TTK lényenként, túlélés (a lények `creatures.json`-beli ciklusával), gyógyítás/perc, cooldown-kihasználtság |
| Szimulációs balansz (GDScript, headless) | `test_balance_builds.gd` | ugyanazt a buildet a **valódi** `AbilityCaster`-rel futtatja egy bábu ellen N tickig; az M1-es gyakorlat szerint ±1–2 tick eltérés a Python-modelltől |
| Kombinatorika | build-mátrix | 12 képesség, 6 slot, 2 fegyver + 1 kiegészítő: néhány száz érvényes loadout → mind lefuttatható; kiugró DPS/túlélés → BAL-jegy |

- Build-fájlok: `tools/qa/builds/*.json` (QA gazda), ugyanazt a formát olvassa a Python és a GDScript.
- Determinizmus: a lövedék-szórás és bármi véletlen **rögzített magú RNG** (mint az `EnemyBrain` `creature_id.hash()`-e), a
  szerveren tick-alapú mag. A kritikus találat (ha lesz) is ilyen.
- Kockázat: a Python-modell és a GDScript-kód **két implementáció**. Mérséklés: a Python csak az időzítést és a számokat modellezi
  (geometriát nem), a geometriát a GDScript-szimuláció adja; a kettőt egy CI-teszt veti össze.

## 5. „PixelLab → játék” lánc a képességekhez

> **Figyelem:** a repóban jelenleg **nincs** `vfx_workbench` eszköz és PixelLab-integráció (a mostani effekteket a
> `tools/art/build_effects.py` generálja). Az alábbi a szükséges **szerződés**; az eszköz az Art Director hatásköre
> (`tools/art/`), egy külső szolgáltatás (PixelLab) bevonása AGENT_RULES 3 szerint CD-jóváhagyásköteles.

### 5.1 Lánc

| Lépés | Kimenet | Felelős |
|---|---|---|
| 1. Karakter casting-animáció | `assets/characters/player/player_cast.png` + `player.json → animations.cast` (4 irány; javasolt `cast` (windup, loop) és `cast_release` (1–3 kocka)) | Art Director |
| 2. Effekt (workbench/PixelLab → palettázás → validátor) | `assets/effects/<vfx_id>/<vfx_id>.png` + `<vfx_id>.json` | Art Director |
| 3. Hivatkozás | `abilities.json → vfx.cast/travel/impact`, `anim.caster` | World Designer |
| 4. Lejátszás | `VfxPlayer` (a `CharacterSpriteLoader`-rel tölt, hiány → placeholder) | Lead Programmer |
| 5. Ellenőrzés | `validate_assets.py`, `validate_data.py` (hivatkozás létezik), review-kép | AD / QA |

### 5.2 Asset-konvenció (a mostani `effects/` bővítése)

A mai `slash.json` / `spore_orb.json` mezői (`frame_size`, `pivot`, `directions`, `animations{file, frames, fps, loop}`)
**maradnak** (a `CharacterSpriteLoader` ezt már olvassa), új, opcionális mezők:

```json
{"frame_size": [64, 64], "pivot": [32, 48], "directions": ["down"],
 "animations": {"burst": {"file": "frost_burst.png", "frames": 6, "fps": 16, "loop": false}},
 "anchor": "target_feet", "draw_height": 0, "layer": "above", "rotate": "none",
 "palette_ext": ["ext_frost"], "sync": {"phase": "active", "frame": 2}}
```

| Mező | Érték | Miért |
|---|---|---|
| `anchor` | `caster_feet` / `caster_hand` / `hitbox_center` / `target_feet` / `projectile` / `ground` | hova kerül a pivot (a `slash` ma `hitbox_center`) |
| `draw_height` | px | rajzolási eltolás a talajsík felett (a `slash` +18, a `spore_orb` +12 – ma kódban) |
| `layer` | `below` (talaj-telegraph) / `sorted` (y-sort) / `above` | rétegezés |
| `rotate` | `none` / `dir4` (sorok) – **szabad forgatás nincs** (pixel-perfect, A-004) | |
| `sync` | a képesség melyik fázisa/kockája = a hitbox élesedése | a vizuális és a logikai időzítés egyezése (mint ma a `slash` 2. kockája = aktív hitbox) |
| `palette_ext` | kiegészítő paletták (D-016) | validátor |

- Elnevezés: `<vfx_id>` = `<iskola>_<név>[_cast|_travel|_impact]`; animációnév szerepenként rögzített (`cast`, `fly`, `burst`, `loop`).
- Méret: a 16-os rács marad (`asset_rules.json`); nagy területi effekt 64/96/128 px – a 128 felett tile-ozott vagy kódból rajzolt
  gyűrű (mint a `SlamTelegraph`), mert a telegraph mérete **az adatból** jön, nem a sprite-ból.
- Additív keverés, alfa-átmenet nincs (bináris alfa, ART_BIBLE) – a „ragyogást” a sprite rajzolja.

## 6. Kockázatok, legkisebb prototípus, becslés

### 6.1 Legkisebb M3-prototípus (technikai javaslat)

| Elem | Tartalom | Mit bizonyít |
|---|---|---|
| Fegyvernem | kard (közelharc), bot (lövedék) | melee + projectile végrehajtás, slot-forrás csere |
| Kiegészítő | fagy-fókusz (frost iskola) | offhand slotok, iskola-XP |
| Képességek (~12) | kard 4 (alap, döfés-dash, forgó-AoE, hárítás-buff), bot 4 (alap lövedék, legyező, talaj-AoE késleltetéssel, hátralökő), fagy 3 (lassító lövedék, fagyasztó nova, gyógyító/pajzs), +1 lopakodás vagy orvtámadás | minden `delivery.kind`, mind a 4 státusz, gyógyítás, telegraph |
| Mesteri szint | 3 görbe (kard, bot, fagy) | XP-forrás, plafon, skálázás |
| Stílus | 1 rejtett (pl. „spellblade”: kard + fagy, feltétel + titok-flag) | feltétel-nyelv, módosító-lánc, felfedezés |
| Mentés | helyi `CharacterStore` | perzisztencia, migráció |
| UI | 6-os hotbar cooldown-ikonokkal, egyszerű loadout-panel harcon kívül | |

### 6.2 Munkabecslés (agent-feladat ≈ egy TASK-M1-P8 méretű egység)

| # | Feladat | Agent | Egység |
|---|---|---|---|
| 1 | `AbilityDb`/`ItemDb`/…, sémák, `validate_data.py` bővítés | LP | 1 |
| 2 | `AbilityCaster` + `CooldownBank` + `CombatIntent` bővítés, alaptámadás átköltöztetése (M1-regresszió zöld) | LP | 1,5 |
| 3 | `AbilityDelivery`: melee/dash, `Projectile` általánosítás, `AreaEffect` kiemelés (boss is) | LP | 1,5 |
| 4 | `StatusEffects` + AI-integráció (lassítás, fagyás, DoT, stun) | LP | 1 |
| 5 | `AbilityResolver` (módosító-lánc), `MasteryCurve`, stílus-feltételek | LP | 1 |
| 6 | `LoadoutRules`, `CharacterStore` (mentés), loadout-váltás harcon kívül | LP | 1 |
| 7 | Lopakodás/orvtámadás | LP | 0,5–1 |
| 8 | `VfxPlayer`, `TelegraphFactory`, Input Map `ability_1..6` | LP | 1 |
| 9 | HUD: hotbar, cooldown, loadout-panel | LP | 1 |
| 10 | Tartalom: 12 képesség, 3 tárgy, 3 görbe, 1 stílus | WD | 1,5 |
| 11 | Casting-animáció + ~10 effekt (+ workbench, ha nincs) | AD | 2 (+1 eszköz) |
| 12 | Unit/balansz-tesztek, build-sim (Python + GDScript), E2E | QA | 2 |
| 13 | Rendszerleírás, állapot | TW | 0,5 |
| | **Összesen** | | **~15–17** (LP ~10) |

### 6.3 Kockázatok és CD-jóváhagyást igénylő pontok

| Kockázat / döntés | Miért core / kockázatos | Javaslat |
|---|---|---|
| **Karakterállapot tárolása** (helyi JSON most, szerver később) | perzisztencia = P-004-gyel összefügg; később sémamigráció | CD: M3-ban helyi `CharacterStore`, interfész mögött; a backend az M2-döntéssel |
| **Képesség-esemény hálózati modell** (3.2) | P-003-függő; ha az M3 az M2 előtt jön, utólagos átírás | CD: előbb P-003, vagy az M3 single-player legyen, de a 3.1 szerinti szétválasztással |
| **Új mappa** `scripts/abilities/` és új adatfájlok | mappaszerkezet (LP-szabály szerint CD-jóváhagyás) | CD: elfogadás |
| **Input Map** `ability_1..6` (pl. 1–6, Q/E/R…) | Q-006 nyitott, az `E` ma interakció | CD + QA |
| D-021 vs. gyógyító képesség (2.4) | rögzített játékszabály értelmezése | CD/WD |
| Erőforrás (mana/fókusz) | gazdaság/tervezés | WD → CD |
| PixelLab külső szolgáltatás | AGENT_RULES 3 (külső szolgáltatás) | CD |
| Lopakodás MP-ben | érdekeltségi szűrés nélkül csalható | P-003-mal együtt |
| Két balansz-implementáció (Python/GDScript) eltér | hamis balansz-képet ad | CI-összevető teszt (4.) |
| Telegraph olvashatóság késleltetés mellett | D-013 (kitérhető) MP-ben sérülhet | windup-minimum, QA-mérés |
| Kombinatorikus balansz | stílus × loadout robban | módosító-költségvetés (7.4), build-mátrix CI-ben |

## 7. Változatok összehasonlítása: felszerelés-alapú, nagy skill tree, hibrid (CD-kérés, 2026-11-30)

| Változat | Honnan jön a képesség | Mit ad a fegyver / kiegészítő |
|---|---|---|
| **A – felszerelés-alapú** (D-024 mai szövege) | a fő fegyver és a kiegészítő | a képességkészletet (1.3) |
| **B – nagy skill tree** | a fa aktív csomópontjai | csak bónuszt (statisztika, címkére szóló módosító) |
| **C – hibrid** | a fa | a képességek **módosítóit** (pl. kard → a „lökés” közelharci kúp; bot → lövedék) |

> **Ütközés:** a D-024 rögzítetten „a felszerelés határozza meg a képességeket”. A B és a C változat ezt megváltoztatja →
> csak CD-döntéssel (GDD rögzített döntés módosítása).

### 7.1 A fa adatmodellje (`game/data/skill_tree.json`)

```json
{"version": 1, "points": {"per_level": 1, "from_mastery": {"sword": 0.5}},
 "nodes": [
  {"id": "n_frost_bolt", "kind": "active", "grants_ability": "frost_bolt", "cost": 1, "region": "frost", "ui": [12, 4]},
  {"id": "n_cold_edge", "kind": "passive", "cost": 1, "modifiers": [{"target": {"tags_all": ["frost"]}, "field": "damage", "op": "mul", "value": 1.05}]},
  {"id": "n_spellblade", "kind": "style_gate", "hidden": true, "grants_style": "spellblade",
   "reveal": {"flag": "secret.frozen_shrine"}, "cost": 2},
  {"id": "n_glacier", "kind": "keystone", "cost": 3, "exclusive_group": "frost_keystone", "modifiers": [...]}],
 "edges": [["root", "n_frost_bolt"], ["n_frost_bolt", "n_cold_edge"], ["n_cold_edge", "n_spellblade"]]}
```

| Elem | Technikai megoldás |
|---|---|
| Csomópont-típusok | `active` (képességet ad), `passive` (módosítók – ugyanaz a `Modifier`, mint a stílusnál), `keystone` (`exclusive_group`), `style_gate` (stílust nyit) |
| Élek | irányítatlan szomszédság a gyökértől (PoE-szerű) vagy irányított előfeltétel (`requires`). Javaslat: **szomszédság + összefüggőség** (egyszerűbb validálás, rugalmas útvonal) |
| Feltételek | élen vagy csomóponton a közös predikátumnyelv (1.6): `mastery`, `flag`, `level` |
| Rejtett csomópontok | `hidden: true` + `reveal` predikátum. **A szerver nem küldi el** a fel nem fedett csomópontot a kliensnek (különben adatbányászattal kiolvasható – a „közösség térképezi fel” pillér sérül) → a kliens-buildben a fa adata is szűrt, vagy titkosított/szerveroldali. Ez **új követelmény az adatterjesztésre** (core) |
| UI-koordináta | `ui: [x, y]` rácspont – a fa nézete 640×360-on **nagy UI-feladat** (görgetés, nagyítás egész skálán, keresés) |

CI-validátor (Python): egyedi id-k, minden él létező csomópontra mutat, minden csomópont elérhető a gyökérből, a `hidden` csomópontnak
van `reveal`-je, az `exclusive_group`-on belül nincs egymást igénylő pár, minden `grants_ability`/`grants_style` létezik.

### 7.2 Respec és build-profilok

```json
"tree": {"allocated": ["n_frost_bolt", "n_cold_edge"], "profiles": {"solo": [...], "group": [...]}, "active_profile": "solo",
         "respec_tokens": 3}
```
- Tárolás: a lefoglalt csomópontok **halmaza** (nem sorrend), profilonként. Kicsi (néhány száz id → egész indexek bitkészlete a
  hálózaton és a DB-ben).
- **Szerver-validálás** (`TreeRules.validate(allocated, state) -> errors`, tiszta függvény, kliensen is fut az UI-hoz):
  (1) Σ költség ≤ megszerzett pont; (2) a halmaz összefüggő és tartalmazza a gyökeret (BFS, O(n)); (3) `exclusive_group`-onként ≤ 1;
  (4) minden csomópont feltétele teljesül (rejtettnél a `reveal` is); (5) harcon kívül (3.3); (6) respec-költség (WD/CD gazdasági
  szabály). Profilváltás = ugyanez a validálás + a `ResolvedAbility`-k újraszámolása.
- A D-024 „szabadon váltható” szelleméhez a profilváltás harcon kívül **ingyenes**, a profil átszerkesztése lehet költséges – ez
  gazdasági döntés (CD).

### 7.3 Fegyver-bónusz mint módosító az ability-végrehajtóban

Ugyanaz a `AbilityResolver` (1.6), a fegyver csak egy újabb forrás a láncban:

| Forrás | Példa-módosító |
|---|---|
| B: fegyver-bónusz | `{"target":{"tags_all":["melee"]},"field":"damage","op":"mul","value":1.15}` |
| C: fegyver mint képesség-alakító | `{"target":{"ability":"shove"},"op":"replace_delivery","value":{"kind":"melee","hitbox":{"shape":"cone",...}}}` (kard) vs. `{"kind":"projectile",...}` (bot) |

- A C-hez kell a `replace_delivery` és képességenként **fegyvertípusonkénti variáns** (vagy `variants: {"sword": {...}, "staff": {...}}`
  a képesség-definícióban – ez egyszerűbb és jobban validálható, javaslat ez). A VFX- és animáció-igény variánsonként sokszorozódik
  (asset-kockázat).
- A végrehajtó (`AbilityCaster`, `AbilityDelivery`) **változatlan** mindhárom változatban – csak a `ResolvedAbility` más.

### 7.4 Balansz-szimulálhatóság nagy fánál

- A változat: néhány száz loadout → **teljes** bejárás lehetséges.
- B/C: egy 200+ csomópontos fán a buildek száma csillagászati → teljes bejárás nincs. Szükséges eszközök:
  1. **Teljesítmény-költségvetés:** minden csomópont/módosító kap egy `power` becslést (DPS%, EHP%), a validátor jelzi a
     költség/erő arány kiugrásait.
  2. **Mintavétel:** véletlen érvényes buildek (Monte Carlo, rögzített mag) + **mohó/gerinc-kereső** optimalizáló a legerősebb
     buildek keresésére adott pontszámon (a játékosok ezt fogják megtalálni).
  3. **Módosító-kölcsönhatás-teszt:** a multiplikatív láncok (pl. 5 × 1,05 + keystone) összeszorzott maximumának korlátja.
  4. A C-nél ráadásul képesség × fegyvervariáns mátrix.
- A Python `balance_sim` a 4. pont szerint bővíthető; a fa csak egy „build-generátor” elé. Becslés: +1–1,5 QA-egység a B/C-hez.

### 7.5 Közös mag – mindhárom változatban kell

Képesség-végrehajtó, cooldown-tár, státuszok, `AreaEffect`/`Projectile`-általánosítás, módosító-lánc, `CharacterStore`, VFX-lejátszó,
hotbar, hálózati eseményforma: a 6.2 1–4., 5. (részben), 8–9. sora ≈ **7–8 LP-egység** változattól függetlenül. **A közös mag
elindítható a változat kiválasztása előtt**, ha a CD jóváhagyja a 6.3 core pontjait.

### 7.6 Összehasonlítás az M3-ra

| | A – felszerelés-alapú | B – nagy skill tree | C – hibrid (fa ad, fegyver módosít) |
|---|---|---|---|
| Közös mag (LP) | 7–8 | 7–8 | 7–8 |
| Változat-specifikus kód (LP) | 2–3 (loadout-szabály, slot-forrás, mesteri szint, stílus) | 4–5 (fa-adat + validátor, pontgazdaság, respec/profilok, rejtett csomópontok szűrt terjesztése, **fa-UI ~2**) | 5–6 (B teljes + `variants`/`replace_delivery`, variánsonkénti feloldás) |
| Tartalom (WD) | 1,5 | 3 (a fa értelmes M3-méretben is 40–60 csomópont) | 3,5 |
| Art (AD) | 2 | 2,5 (fa-UI ikonok) | 3,5 (variánsonkénti VFX/anim) |
| QA / balansz | 2 | 3–3,5 (mintavétel, optimalizáló) | 3,5–4 |
| **Összesen (agent-egység)** | **~15–17** | **~23–26 (~1,6×)** | **~20–24 a fa szűk M3-verziójával, ~26–30 teljes** (~1,4–1,8×) |
| Technikai kockázat | **alacsony** – a mostani harcmag egyenes bővítése, teljes build-bejárás | **közepes–magas** – balansz nem bejárható, nagy UI 640×360-on, rejtett csomópontok kliensoldali szivárgása | **magas** – B kockázatai + asset-sokszorozódás + legtöbb kölcsönhatás |
| Kockázat a D-024/pillérekkel | nincs (ez a D-024) | D-024 módosítása kell; a „szabad váltás” respec-szabálytól függ | D-024 módosítása kell; a felszerelés szerepe megmarad (módosít) |
| MP / csalás | loadout-validálás egyszerű | fa-validálás O(n), de a rejtett adat terjesztése új követelmény | mint B |
| Bővíthetőség később | fa-réteg utólag hozzáadható passzívokra (a módosító-lánc kész) | – | – |

**Lead Programmer-javaslat (nem döntés):** M3-ra az **A** változat a legkisebb kockázat, és a módosító-lánc miatt nem zárja ki,
hogy később egy kisebb passzív fa (B/C-szerű réteg) rákerüljön. Ha a CD a fát választja, a C szűkített M3-változata
(~40 csomópont, 2 fegyvervariáns) a reális prototípus.
