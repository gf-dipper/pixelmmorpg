# MMO technikai architektúra – tervdokumentum (T3)

> **Szerző:** Lead Programmer · **Dátum:** 2026-11-30 · **Állapot:** az 1–8. pontot a CD elfogadta (**D-034**, rögzítve:
> `ARCHITECTURE.md` A-010 – A-015). A **9. pont (házak és céhház)** új tervezési javaslat a CD 2026-11-30-i housing-döntéseihez
> (D-044), **nem implementáció**. A számok becslések, az M2-ben és a 9.7 mintacsomag-mérésen kell mérni őket.
> Ráépül: `ARCHITECTURE.md` (A-001 – A-009, 9.x), `GDD.md` (D-013, D-018, D-023, D-025 – D-029, pillérek),
> `PROGRESSION_TECH.md` 3. pont (szerver/kliens felosztás, képesség-üzenetek) – azt itt nem ismételjük, csak hivatkozunk rá.

## 1. Összefoglaló és célok

**Javaslat egy mondatban:** a játékszimulációt **Godot headless zónaszerverek** futtatják **ugyanazzal a GDScript-kóddal**,
mint a kliens (A-002, A-006), a fiókokat, a közösségi funkciókat és a perzisztenciát egy önállóan üzemeltetett **Nakama OSS**
végzi **PostgreSQL**-lel; a gazdasági invariánsokat (Unique, kereskedelem) **adatbázis-kényszerek** garantálják.
Belépő költség: egy EU-s VPS, kb. **15–25 €/hó** az alfában.

```
 ┌──────────────────────────┐  HTTPS / WSS: belépés, chat, céh, barátok, piac, mentés-olvasás
 │ Godot kliens (GDScript)  │──────────────────────────────────────────────┐
 │ 640×360, előrejelzés,    │                                              ▼
 │ interpoláció             │                                   ┌─────────────────────┐
 └────────────┬─────────────┘                                   │ Nakama OSS (Go)     │
              │ UDP / ENet (asztali)  ·  WSS (web-playtest)     │ auth, chat, csoport,│
              │ bemenet ↔ snapshot + események                  │ storage, RPC-modul  │
              ▼                                                 └──────┬──────────────┘
 ┌───────────────────────────────────────────┐  szerver–szerver RPC   │ SQL
 │ Zónaszerver-folyamatok (Godot --headless) │◄──────────────────────►│
 │  ├ zóna: Lámpásvölgy (1..n csatorna)      │  (belépőjegy, mentés,  ▼
 │  ├ zóna: Suttogó Rengeteg                 │   tárgy-tranzakció) ┌──────────────┐
 │  └ instance-host: dungeonök, házak        │                     │ PostgreSQL   │──► napi dump + WAL
 └───────────────────────────────────────────┘                     │ (nakama +    │    → Storage Box
                                                                   │  game séma)  │
                                                                   └──────────────┘
```

### 1.1 Célok

| Cél | Mérhető forma |
|---|---|
| D-013 megmarad multiplayerben | Ellenséges telegraph 150 ms RTT mellett is kitérhető (QA-mérés, 4. pont: „reakcióablak ≥ 200 ms”) |
| Egy kódbázis | A tiszta modellek (`MovementModel`, `PlayerCombatModel`, `AttackTimeline`, `EnemyBrain`, `BossBrain`, `MapData`) változtatás nélkül futnak a szerveren |
| Szerver-authoritás (A-006) | A kliens csak `InputFrame`-et küld; pozíciót, sebzést, cooldownt, lootot soha |
| Gazdasági épség | Tárgyduplikáció és Unique-ütközés adatbázis-szinten lehetetlen (4.3) |
| Olcsó üzemeltetés | Alfa ≤ 30 €/hó, béta ≤ 150 €/hó, kiadás ≤ ~600 €/hó (5.4) |
| Egyjátékos fejlesztés megmarad | „Helyi szerver” mód: a kliens a szimulációt saját folyamatban futtatja → E2E-bot, tesztek, offline fejlesztés |

### 1.2 Egyidejű játékos-célok (CCU, javaslat)

| Fázis | CCU / világszerver | Világszerver (realm) | Megjegyzés |
|---|---|---|---|
| M2 prototípus | 2–10 | 1 (helyi + 1 VPS) | 2+ kliens, botokkal 50 |
| Alfa | **50** | 1 | 1 zóna-folyamat elég |
| Béta | **300–500** | 1 | csatornák, több zóna-folyamat |
| Kiadás | **1000–2000** | 1–3 | csak az M2/béta terheléses mérése után vállalható |

Kockázat: a GDScript-szimuláció tickköltsége ma ismeretlen. Munkahipotézis: **egy zóna-folyamat ~100–150 játékos + ~300 lény
60 Hz-en, 1 vCPU-n**. Ha az M2-mérés ennek a felét sem hozza, a 2. pont (b) változata vagy a forró útvonalak natív kódja
(GDExtension, A-002 alóli kivétel) kerül elő – ez külön CD-döntés lenne.

### 1.3 Nem-célok (most)

- Nincs „seamless” (varrat nélküli) nyílt világ: zónák vannak, töltőképernyővel / átjárással.
- Nincs több tízezer fős egy-shard (EVE-modell). Világszerverenként ezres nagyságrend, csatornákkal.
- Nincs kliensoldali anti-cheat (kernel-modul, obfuszkáció). A védelem a szerver-authoritás.
- Nincs menedzselt felhő-backend (Heroic Cloud, PlayFab, AWS GameLift) – költség és lock-in miatt.
- Nincs konzol/mobil-port és cross-realm (szerverek közötti) tartalom a kiadásig.

## 2. Hálózati modell – változatok

### 2.1 (a) Godot headless zónaszerver + Nakama a „meta” funkciókhoz – **javasolt**

- **Szimuláció:** a Godot exportált Linux-szerverbuildje (`--headless`) futtatja a helyszíneket. A `Location`, a `WorldBuilder`
  ütközői, a `Hitbox`/`Hurtbox`/`Projectile` és az AI **ugyanazok a jelenetek**, csak a vizuális Node-ok nélkül (headless jelző).
  Egy folyamat több zónát is vihet: zónánként saját `World2D` (külön fizikai tér) – ezt az M2-ben ki kell próbálni; tartalék:
  egy zóna = egy folyamat (~60–120 MB RAM/folyamat, mérendő).
- **Szállítás:** Godot `ENetMultiplayerPeer` (UDP, csatornák: megbízható-rendezett eseményeknek, megbízhatatlan a snapshotnak),
  web-playtesthez `WebSocketMultiplayerPeer` – egy vékony `NetTransport` réteg mögött, hogy cserélhető legyen.
  A replikáció **saját, tömör csomagformátum** (`PackedByteArray`, egész koordináták), nem `MultiplayerSynchronizer`:
  az MMO-léptékű érdekeltségi szűrést és sávszélesség-prioritást mi akarjuk kézben tartani.
- **Nakama:** fiók és auth (e-mail, eszköz, később Steam), chat, barátok, csoportok (céhek), storage, értesítések, RPC-modul
  (belépőjegy, mentés, tárgy-tranzakciók). A zónaszerver a Nakamával szerver–szerver HTTP-n (http_key) beszél.

| Szempont | (a) megoldása |
|---|---|
| Authoritás (A-006) | Teljes: a szerver a mostani `step(intent, delta)` modelleket futtatja |
| Tick | Szimuláció **60 Hz** (= kliens, D-018: 2 px/tick, a meglévő tickpontos tesztek érvényesek); snapshot **20 Hz** (10–30 állítható); bemenet 60 Hz, 2 tickenként csomagolva, az utolsó 3 frame redundánsan |
| Kliens-előrejelzés | Saját mozgás, kitérés, cast-animáció azonnal; egyeztetés `seq` alapján, eltérésnél visszajátszás. A pixel-perfect miatt a korrekció néhány tick alatt, egész pixeles lépésekben simul |
| Mások megjelenítése | Interpoláció ~100 ms (2 snapshot) késéssel; lények, lövedékek determinisztikus pályája a `ProjectileSpawn`-ból (PROGRESSION_TECH 3.2) |
| Késleltetés-kompenzáció | 2.4 pont (telegraph és kitérés) |
| Interest management | Rácscellák (512×512 px ≈ 16×16 tile; a képernyő 640×360), a játékos a 3×3 szomszédságra iratkozik; lopakodó entitás csak annak megy, aki észleli (PROGRESSION_TECH 2.5) |
| Csalás elleni minimum | Pozíció/sebzés nem fogadható el kliensről; bemenet-ráta ≤ 1 frame/tick; a többi a 6. pontban |
| GDScript-szabály | **Megfelel**: a játékszerver GDScript. A Nakama-modul nem GDScript (TS vagy Go) → CD-döntés (8. pont, 3. kérdés) |
| Munka | M2: ~12–16 agent-feladat (7. pont). Sok mostani kód marad |
| Üzemeltetés | 2 komponens (Godot-szerver, Nakama+Postgres), Docker Compose; olcsó |
| Fő kockázat | GDScript tickköltség nagy CCU-nál; a Godot high-level multiplayer nem MMO-ra készült (ezért saját replikáció) |

### 2.2 (b) Nakama authoritative match handler a szimulációhoz

- A szimuláció a Nakama „authoritative match” ciklusában fut (Go, TypeScript vagy Lua), a kliens a Nakama realtime socketjén
  (WebSocket, TCP) kapcsolódik. A match-tick állítható (tipikusan 10–30 Hz; a 60 Hz-et nem erre tervezték).
- **Ára:** a teljes harcmagot (mozgás falcsúszással, hitboxok, lövedékek, AI, boss) **újra kell írni** Go/TS-ben saját 2D-ütközéssel,
  és a kliens-előrejelzéshez a GDScript-változat is megmarad → **két implementáció**, amelyek elcsúszhatnak.
- Előny: egyetlen szerverkomponens, a match életciklusát (létrehozás, jelenlét, címkék) a Nakama kezeli.
- D-013: a TCP head-of-line blokkolása csomagvesztésnél akadást okoz; alacsonyabb tick mellett a kitérés ablaka durvább.
- GDScript-szabály: a játékszabályok nagy része nem GDScript → A-002 szellemével ütközik. Munka: ~2–3× az (a)-hoz képest.

### 2.3 (c) SpacetimeDB (adatbázis + szerverlogika egyben)

- A logika „reducerekben” fut (Rust vagy C#, újabban TypeScript is – verziófüggő, ellenőrizendő), az állapot táblákban él, a
  kliensek lekérdezésekre iratkoznak fel. Erős konzisztencia és beépített perzisztencia (a BitCraft ezen fut).
- **Akadályok:** nincs hivatalos GDScript kliens-SDK (a C# SDK az A-002-t sértené, közösségi GDScript-port kockázatos);
  60 Hz-es valós idejű fizikára nem ez a fő terep (ütemezett reducerek); licenc: BSL 1.1 (önüzemeltetésnél vizsgálandó);
  a harcmagot itt is újra kell írni. Ma **nem javasolt**; a kiadás utáni gazdasági/perzisztencia-rétegként újraértékelhető.

### 2.4 Telegraph és kitérés multiplayerben (D-013) – az (a) változatra

Idővonal 150 ms RTT-nél (egyirányú ~75 ms, interpoláció 100 ms):

```
szerver:  windup indul (T0) ──────────────── hitbox aktív (T0+W) ── találat függőben (≤100 ms) ── véglegesítés
kliens:        └─ +75 ms hálózat ─ +≤50 ms snapshot-köz ─ telegraph látszik (~T0+125 ms)
játékos:                         reakció ─ kitérés-bemenet ─ +75 ms ─► szerver (kliens-tick időbélyeggel)
```

Szabályok (javaslat, QA-val hangolandó):

1. **Telegraph a szerver kezdő tickjével:** a `CastStarted`/telegraph-esemény a kezdő ticket hordozza; a kliens a hátralévő
   windupot ebből számolja, és a telegraphot **azonnal**, az interpolációs késés nélkül rajzolja (az esemény elsőbbséget kap).
2. **Védekező javára döntés, korláttal:** a játékost érő lény-találat **legfeljebb 6 tickig (100 ms) függőben** marad. Ha ezalatt
   megérkezik egy kitérés, amelynek kliens-időbélyege a hitbox aktiválása előtti (a kliens által látott időben), a találat
   elmarad. 100 ms fölötti késést nem kompenzálunk (lag switch ellen).
3. **Windup-minimum:** ellenséges, kitérésre szánt képesség windupja **≥ 0,35 s** (PvE). (D-038 szerint frissítve, 2026-11-30:
   150 ms RTT-nél ez a 100 ms-os védekezői türelemmel ad ≥ 200 ms-os reakcióablakot, türelem nélkül ~175 ms-ot, `COMBAT_PVP.md`
   6.1. PvP-ben a kitérésre szánt nagy sebzésű képesség windupja **≥ 0,45 s**, így ott türelem nélkül is ≥ 200 ms marad.) A mostani `creatures.json` windupjait a QA ezzel a szabállyal ellenőrizze (adatellenőrzés a CI-ben).
4. **PvP:** a támadó a célt a múltban látja; a hitbox-átfedést a célpont **visszatekert** (≤ 150 ms) pozícióján értékeljük, de ha a
   cél a szerver idejében már kitérésben volt, a kitérés nyer. A részletek a T5 (`COMBAT_PVP.md`) dolga.
5. Mérőszám: „hatásos reakcióablak” = windup − (RTT + snapshot-köz/2) − 100 ms-os türelem nélkül; QA-célérték ≥ 200 ms.

### 2.5 Javaslat

**(a) változat.** Indok: a mostani, tisztán tesztelhető GDScript-harcmag szerveren és kliensen is futhat (egy igazság), a 60 Hz-es
tick megtartja a D-018/D-013 érzetét, a Nakama pedig ingyen adja azt, amit kis csapatként nem érdemes megírni (auth, chat, céh).
A P-003 mostani szövegét pontosítani kell: ENet igen, de **saját replikációs protokollal**, nem `MultiplayerSynchronizer`-rel.

## 3. Világ felosztása

### 3.1 Szintek

| Szint | Mi ez | Példa | Hol fut |
|---|---|---|---|
| Világszerver (realm) | Önálló közösség és gazdaság; a Unique tárgyak és a szervertörténelem **realmenként** | „Aldmor-1” | saját zóna-folyamatok, közös Nakama, `realm_id` minden adatban |
| Régió | Tartalmi egység, szintsáv (T1) | Mohaszél | – (logikai) |
| Zóna | Egy betölthető térkép (mai `Location`) | Lámpásvölgy, Suttogó Rengeteg | zóna-folyamatban |
| Csatorna | Ugyanannak a zónának párhuzamos példánya | Rengeteg #1, #2 | ugyanabban vagy másik folyamatban |
| Instance | Csoporthoz/játékoshoz kötött példány | Spórakripta (csapatnak), saját ház | instance-host folyamat, igény szerint |

### 3.2 Átjárás zónák között

- A kijárat-trigger (`exit_entered`) a szerveren dönt; a zóna **menti és elengedi** a karaktert, a cél zóna **átveszi**.
- **Tulajdonosi bérlet (lease):** `character_session(character_id, zone_id, epoch)` sor; egy karaktert egyszerre csak egy
  folyamat birtokolhat. Ez véd a dupla belépés és az átjárás közbeni duplikáció ellen.
- A kliens új belépőjegyet kap (Nakama RPC) a cél zóna címével; a töltőképernyő alatt csatlakozik át.

### 3.3 Csatornák kevés és sok játékosnál (D-023)

| Helyzet | Szabály (javaslat) |
|---|---|
| Kevés játékos | Zónánként **egy** csatorna; a tartalom egyedül is teljesíthető, NPC-társak tölthetnek ki (D-023) |
| Puha korlát | ~60–80 játékos/csatorna (mérés után) → új csatorna nyílik |
| Elosztás | Csapat- és céhtagok ugyanabba a csatornába kerülnek; csatornaváltás harcon kívül, 30 s-os korláttal |
| Összevonás | Ha egy csatorna 10 perce < 15 játékos, az újonnan érkezők a fő csatornába mennek, az üres csatorna leáll |

### 3.4 Nyílt világfőnök-esemény skálázása

- **Egy esemény, egy fő csatorna:** az esemény előtt a zóna „eseménycsatornát” jelöl ki (kapacitás ~150, harc közben ~120
  játékos + effektek); a többi csatorna játékosai átléphetnek, amíg van hely. Túlcsordulás esetén a további csatornák **saját
  főnökpéldányt** kapnak (külön esemény, ugyanazzal a jutalommal, de a „szervertörténelmi első” csak egyszer adható).
- **HP-skálázás:** `hp = base × f(n)`, ahol `n` = az utolsó 30 s-ban sebzést okozó/gyógyító résztvevők száma, `f` alsó korláttal
  (1 játékos + NPC-társ is legyőzheti, hosszabb harccal) és csökkenő hozammal (sok játékosnál nem lineáris).
- **Jutalom:** személyes (minden, a küszöböt elért résztvevő saját dobást kap) – nincs „kill-steal”, nincs csapatkényszer.
- **Sávszélesség:** sok játékosnál a távoli játékosok snapshotja ritkul (prioritás: célpont, csapattárs, közeli), a sebzésszámok
  csak a saját és a csapat találatairól jönnek, a többi összesítve.

### 3.5 Instance-ok

- **Dungeon:** a csapat (1–5 fő) saját példányt kap; a nehézség a résztvevők számából skálázódik (D-023). Az instance-host igény
  szerint indítja, üresen 5 perc után leállítja.
- **Ház / céhház:** két **külön** instance-fajta (D-044): a fiók háza és a céh céhháza. A tartalom (elrendezés, bútor, tároló,
  munkaállomás) adatbázisban, belépéskor töltődik. Életciklus, kapuk, homlokzat-kártya: **9.1**; adatmodell: **9.2**.

## 4. Adatok

### 4.1 Adatbázis-választás

| Változat | Előny | Hátrány |
|---|---|---|
| Nakama + beépített CockroachDB | elosztott, skálázható | nagyobb erőforrásigény és üzemeltetési komplexitás, kis léptékben felesleges |
| **Nakama + PostgreSQL (egy példány), külön `game` séma** – javasolt | olcsó, jól ismert, tranzakciók, kényszerek, JSONB, PITR-mentés | egy gépre skálázódik (kiadási léptékig bőven elég); a séma kezelése a mi dolgunk |
| Csak Nakama storage (JSON-objektumok) | nincs saját séma | relációs kényszer nincs; piacra, kereskedelemre, naplóra gyenge |

**Javaslat:** PostgreSQL. A Nakama a saját sémáját kezeli (`nakama migrate up`), a játékadatok a `game` sémában vannak. A Nakama
storage csak egyszerű, játékosonkénti beállításokra (billentyűkiosztás, UI). Az adatbázist **csak a Nakama-modul** írja
(a zónaszerver RPC-n kér mentést / tranzakciót) – egy hozzáférési pont, egy jogosultsági réteg.

### 4.2 Adatmodell (vázlat)

| Tábla | Fő mezők | Megjegyzés |
|---|---|---|
| `account` | Nakama `users` | e-mail, jelszó-hash (bcrypt), Steam ID – a Nakama kezeli |
| `character` | `id`, `realm_id`, `account_id`, `name` (realmenként egyedi), `zone`, `pos`, `hp`, `version` | optimista zárolás `version`-nel |
| `character_progress` | `character_id`, `mastery` (JSONB: iskola → XP), `loadouts` (JSONB, 3 db, D-025), `styles` (JSONB: felfedezett, aktív, számlálók) | JSONB, amíg a T0/T4 rendszerei változnak; később normalizálható |
| `item_instance` | `id` (UUID), `realm_id`, `template_id`, `owner_kind` (karakter/bank/ház/céhház/piac/céh/gyártási letét), `owner_id`, `slot`, `qty`, `durability`, `rolls` (JSONB) | **minden** tárgy példány; mozgatás = egy UPDATE tranzakcióban; a ház-, céhház- és letétfajták: 9.2 |
| `unique_item` | `realm_id`, `template_id`, `item_id`, `first_owner`, `obtained_at` | `PRIMARY KEY (realm_id, template_id)` → **szerverenként egyszer, DB-garancia** |
| `ledger` | `id`, `realm_id`, `tx_id`, `account`/`character`, `currency`, `delta`, `reason`, `ts` | kettős könyvelés: tranzakciónként az összeg 0 (kivéve forrás/nyelő, `reason`-nel) |
| `market_order` | `id`, `realm_id`, `seller`, `item_id`, `price`, `state`, `expires_at` | vétel = egy tranzakció: tárgy mozgatása + ledger + order lezárása |
| `server_history` | `id`, `realm_id`, `kind`, `payload` (JSONB), `ts` | **csak hozzáfűzés** (append-only); „elsőként legyőzte…” `UNIQUE(realm_id, kind, subject)` |
| `house`, `guild_hall`, `layout_*`, `craft_job` | lásd **9.2** | fiókonként egy ház (D-044); a céhház külön entitás; közös elrendezés-formátum |
| `character_session` | `character_id`, `zone_id`, `epoch`, `heartbeat` | átjárás-bérlet (3.2) |
| céh, barát, chat | Nakama `groups`, `user_edge`, `message` | a céhház a `guild_hall` táblában (9.5), nem a `house`-ban |

**Unique-garancia:** a Unique tárgy megszerzése **egy** tranzakció: `INSERT INTO unique_item …` (ütközésnél hiba → a tárgy már
létezik, a dobás tartalékjutalomra vált) + `item_instance` létrehozása. Két egyidejű szerzés közül pontosan egy sikerül, a
zónaszerverek számától függetlenül. Megsemmisülés esetén a sor marad (`destroyed_at`), ha a T2 úgy dönt, hogy nem szerezhető újra.

**Idempotencia:** minden pénz/tárgy-RPC kap egy `tx_id`-t (a zónaszerver generálja); ismételt kérés (újrapróbálás hálózati hiba
után) nem hajtódik végre kétszer (`UNIQUE(tx_id)` a ledgerben).

### 4.3 Mentési stratégia

| Adat | Mikor | Hogyan |
|---|---|---|
| Tárgy, pénz, Unique, piac, kereskedelem | **azonnal, a művelet előtt** | DB-tranzakció → siker után alkalmazza a zóna a memóriában („a DB az igazság”) |
| Mesteri XP, számlálók, stílus-feloldás | 30–60 s-onként + zónaváltás, kilépés, stílusváltás | kötegelt UPDATE, `version`-nel |
| Pozíció, HP | 60 s-onként + zónaváltás, kilépés | ha a zóna összeomlik, ≤ 60 s haladás elveszhet, **tárgy soha nem duplikálódik** |
| Szervertörténelem | esemény pillanatában | append-only INSERT |

### 4.4 Migrációk és verziózás

- A `game` séma verziózott, csak előre haladó SQL-fájlokkal (`server/migrations/NNNN_*.sql`), egyszerű, saját futtatóval
  (vagy egy kis eszközzel – új függőség, CD). Minden migráció staging-en fut előbb; éles séma-módosítás visszafordíthatatlan
  műveletnek számít (AGENT_RULES 3) → CD-jóváhagyás.
- JSONB-mezőkben `schema_version`; a betöltő régi formátumot is olvas, mentéskor újat ír.
- A `game/data/` tartalom-hash a kliens–szerver kézfogásban (PROGRESSION_TECH 3.2); a tárgy- és képesség-azonosítók
  stabil szöveges ID-k, sosem újrahasznosítva.

## 5. Üzemeltetés

### 5.1 Környezetek

| Környezet | Hol | Mi fut | Adat |
|---|---|---|---|
| dev | fejlesztői gép / CI | `docker compose`: Nakama + Postgres + 1 zónaszerver; vagy „helyi szerver” mód Nakama nélkül | eldobható, seed |
| staging | a legkisebb VPS (béta előtt nem kell) | ugyanaz az image, mint prodban | szintetikus / anonimizált |
| prod | Hetzner EU (Falkenstein/Nürnberg/Helsinki) | Nakama, Postgres, zóna-folyamatok | éles, mentett |

### 5.2 Telepítés és kiadás

- **Docker image-ek:** `zone-server` (Godot 4.7.2 Linux szerver-export + `game/` pck, a `tools/setup_godot.sh` ellenőrzött
  binárisával), `nakama` (hivatalos image + a mi modulunk). A CI (GitHub Actions) építi és a GHCR-be tolja; élesíteni csak
  kézzel jóváhagyott szkripttel lehet (AGENT_RULES 5: deploy = CD-jóváhagyás).
- **Verziózás:** kliens `0.MINOR.PATCH` + `protocol_version` (egész) + adat-hash. Eltérő protokoll → a kliens frissítést kér.
  Steam-en a kliens automatikusan frissül; a szerver karbantartási ablakban (alfa: heti), később zónánkénti „drain”-nel
  (5 perces bejelentés, a zóna nem fogad új játékost, mentés, újraindítás).

### 5.3 Monitorozás

| Mit | Eszköz |
|---|---|
| Nakama-metrikák | beépített Prometheus-végpont |
| Zónaszerver: tickidő (p50/p99), túlfutott tickek, játékos-/entitásszám, kimenő sávszélesség, RTT-eloszlás | saját egyszerű metrika-végpont vagy strukturált log |
| Gyűjtés, riasztás | Prometheus + Grafana (+ Loki a logokhoz), self-host egy kis VPS-en; riasztás: tick p99 > 12 ms, DB-hiba, mentés-hiba |
| Kívülről | ingyenes uptime-figyelő |

### 5.4 Költségbecslés (2026-os Hetzner-árak nagyságrendje, ellenőrizendő)

| Fázis | Felállás | Becsült havi költség |
|---|---|---|
| Dev / M2 | helyi gép + CI | 0 € (+ opcionálisan 1 kis VPS teszthez: ~5 €) |
| Alfa (50 CCU) | 1 VPS (4 vCPU, 8 GB): Nakama + Postgres + 1–2 zóna-folyamat; Storage Box mentésnek | **~15–25 €** |
| Béta (500 CCU) | DB+Nakama gép (dedikált vCPU) + 2 zónagép + staging + monitor-VPS | **~80–150 €** |
| Kiadás (2000 CCU/realm, 1–3 realm) | 1 DB-gép (dedikált szerver) + realmenként 2–3 dedikált zónagép + staging + monitor | **~300–600 €** |

Sávszélesség-becslés: ~12 B/entitás × ~50 látható entitás × 20 Hz ≈ **12 KB/s/játékos** lefelé. 500 CCU ≈ 6 MB/s; a Hetzner
csomagokban foglalt havi forgalom (EU-ban jellemzően 20 TB) a bétában elég, kiadásnál a dedikált szerverek korlátlan/nagy keretével
számolunk.

### 5.5 Mentés (backup)

- Napi `pg_dump` + folyamatos WAL-archiválás (PITR, béta-tól) egy másik helyszínre (Hetzner Storage Box vagy S3-kompatibilis tár),
  titkosítva. Megőrzés: 7 napi, 4 heti, 6 havi.
- **Havi visszaállítási próba** staging-re (a mentés csak akkor ér valamit, ha visszaállítható).
- Gazdasági incidens (duplikáció-gyanú) esetén a `ledger` és az `item_instance` előzményei alapján célzott javítás, nem
  teljes visszagörgetés.

## 6. Biztonság

### 6.1 Fiók és auth

- Belépés a Nakamán (e-mail + jelszó, bcrypt; Steamen Steam session ticket). Rövid életű session-token + frissítő token, TLS.
- **Belépőjegy a zónához:** a Nakama-modul ad egy 30 s-ig érvényes, egyszer használható, HMAC-kal aláírt jegyet
  (`account`, `character`, `zone`, `nonce`, `exp`); a zónaszerver DB-kérés nélkül ellenőrzi. Az ENet-forgalom DTLS-sel
  titkosítható (a Godot `ENetConnection` támogatja) – a jegy miatt ezt javasoljuk.
- Admin-funkciók csak külön szerepkörrel, auditnaplóval; a http_key és a titkok környezeti változóban, sosem a repóban.

### 6.2 Rate limit

| Mire | Korlát (javaslat) |
|---|---|
| `InputFrame` | ≤ 1 / tick, legfeljebb 3 tick előre; régebbi, mint 100 ms → eldobva |
| Chat | 1 üzenet/s, löket 5; ismételt üzenet szűrése |
| Kereskedelem, piac, loadout-váltás | 1/s, piac-feladás 10/perc |
| Házszerkesztés, sablon, homlokzat-kártya | lásd 9.3.6 |
| Belépés | IP-nként és fiókonként csúszóablak, ismételt hiba után késleltetés |
| DDoS | a Hetzner alapvédelme; a zónaszerver ismeretlen forrású csomagot jegy nélkül nem dolgoz fel |

### 6.3 Csalás

| Csalás | Védelem |
|---|---|
| Sebesség, teleport | A kliens nem küld pozíciót; a szerver a szándékból számol (A-006). Zónaváltás csak szerver-triggerből |
| Cooldown, erőforrás | `CooldownBank` és erőforrás a szerveren; váltáskor a cooldown megmarad (PROGRESSION_TECH 3.3) |
| Lag switch, időmanipuláció | Bemenet-időbélyeg legfeljebb 100 ms-ig kompenzálva (2.4); a kliens tick-órája a szerverhez igazítva |
| Falon át látás, lopakodók felfedése | Érdekeltségi szűrés: amit a kliens nem láthat, azt nem kapja meg |
| Loot-duplikálás | DB-tranzakció előbb, memória utána; `tx_id` idempotencia; tárgy-UUID; zóna-bérlet (3.2) |
| Botok, RMT (alapok) | Bemenet-időzítés és útvonal-ismétlődés statisztikája, 24 órás aktivitás-jelzők, `ledger`-anomáliák (hirtelen pénzáramlás új fiókok felé), bejelentés-gomb. Új fiókok kereskedelmi korlátja gazdasági szabály → T2/CD |
| Módosított kliens (célzássegéd) | Elfogadott kockázat: a szerver csak az emberileg lehetséges bemenetet fogadja (célzás-ráta), automatikus kitérés ellen statisztika |

### 6.4 Adatvédelem (GDPR – EU-s fejlesztő)

- **Adattakarékosság:** e-mail, jelszó-hash, Steam ID, karakteradat, IP (biztonsági napló, **30 nap**), chatnapló (**30–90 nap**).
- **EU-s tárolás:** Hetzner (DE/FI), adatfeldolgozási szerződés (DPA/AVV) megkötve. Nem EU-s szolgáltató csak DPA-val és
  megfelelő garanciával.
- **Érintetti jogok:** adatkiadás (JSON-export RPC), törlés: a fiók és a személyes adat törlődik, a szervertörténelemben a
  karakternév **álnevesül** („Névtelen hős”), a gazdasági napló fiók-azonosító nélkül marad (a gazdaság épsége miatt).
- Adatvédelmi tájékoztató, ÁSZF, minimális életkor (Magyarországon 16 év a hozzájárulási korhatár), adatkezelési nyilvántartás,
  incidens esetén 72 órás bejelentés. Jogi szöveghez szakértő kell (T10).

## 7. Fejlesztési út: M1 → M2 multiplayer prototípus

### 7.1 Lépések (legkisebb kockázattal)

| # | Lépés | Kimenet | Kockázatot csökkent |
|---|---|---|---|
| 1 | **Szimuláció–megjelenítés szétválasztás befejezése:** `WorldSim` entitás-azonosítókkal, fix tickkel; a Node-ok csak megjelenítenek. A `Player.external_intent` már ma is létezik | egyjátékos mód változatlanul fut, E2E zöld | a refaktor nem töri az M1-et |
| 2 | **„Helyi szerver” mód:** kliens és szimuláció egy folyamatban, de csak `InputFrame`/snapshot üzeneteken át beszélnek (memóriabeli transzport) | a protokoll hálózat nélkül tesztelhető | protokollhibák korán |
| 3 | **Headless szerver-export + ENet**, 1 zóna (Lámpásvölgy + Rengeteg), 2+ kliens | szinkron mozgás és harc | M2-elfogadás |
| 4 | **Előrejelzés + egyeztetés + interpoláció**, késés- és csomagvesztés-szimulátor a transzportban (GDScript) | 150 ms / 2 % veszteség mellett játszható | D-013 multiplayerben |
| 5 | **Telegraph-szabályok** (2.4), QA-mérés a reakcióablakra | QA-jelentés | harcérzet |
| 6 | **Nakama helyben (Docker Compose):** belépés, belépőjegy, karakter mentése/betöltése | perzisztens karakter | backend-integráció |
| 7 | **Terheléses mérés:** az E2E-bot headless klienssé alakítva, 50 → 150 bot | tickidő-görbe, sávszélesség | a CCU-célok (1.2) validálása |
| 8 | Egy alfa-VPS, kézi telepítés | külső játékosok kipróbálhatják | üzemeltetési tapasztalat |

Becslés: ~12–16 agent-feladat (1–5: ~8, 6: ~3, 7–8: ~3), plusz QA-körök.

### 7.2 Mi marad, mi íródik újra

| Marad változatlanul | Bővül | Újraíródik / új |
|---|---|---|
| `MovementModel`, `PlayerCombatModel`, `AttackTimeline`, `DodgeModel`, `Health`, `RegenModel`, `EnemyBrain`, `BossBrain`, `MapData`, `TilesetDef`, `WorldBuilder` ütközői, `game/data/` | `Player` (helyi/távoli/szerver mód), `Enemy`/`BossSporeMother` (szerveren AI, kliensen proxy), `Location` (headless: csak ütközők, nincs vizuál), `Hud` (replikált állapothoz köt) | `GameFlow` → `ClientFlow` + `ZoneServer`; új: `WorldSim`, `NetTransport`, `Snapshot`/`InputFrame` kódolók, `Interpolator`, `InterestGrid`, Nakama-kliens (saját vékony REST/WS réteg, hogy ne kelljen addon) |

A meglévő tickpontos unit tesztek és az E2E-bot „helyi szerver” módban regressziós kapuként maradnak.

### 7.3 Mi kezdhető el a PixelLab-előfizetés előtt

**Gyakorlatilag az egész M2.** A hálózati réteg, a szimuláció szétválasztása, a Nakama-integráció, a terheléses mérés és az
üzemeltetési alapok (Docker, CI-image, mentés) placeholder-grafikával is elkészülnek; a játékosok közötti megkülönböztetéshez
elég a mostani sprite színezése vagy egy névcímke. Ami vár: a 8 irányú sprite-ok (Q-013, eldöntve: D-036) hálózati kódolása csak 1 bájt, ezért ez
sem blokkol.

## 8. Döntésre vár (CD)

> **Eldöntve:** a CD a 2026-11-30-i D-034-gyel az alábbi 1–8. kérdést a javaslat szerint elfogadta (ARCHITECTURE A-010 – A-015).
> A táblát történeti okból hagyjuk meg. A házak nyitott technikai kérdései: **9.9**.

| # | Kérdés | Javaslat |
|---|---|---|
| 1 | **P-003 hálózati modell:** (a) Godot headless + Nakama, (b) Nakama match handler, (c) SpacetimeDB | **(a)**, ENet + saját replikációs protokoll; sim 60 Hz, snapshot 20 Hz |
| 2 | **P-004 backend és adatbázis** | **Nakama OSS self-host + PostgreSQL** (nem CockroachDB), játékadat a `game` sémában, DB-kényszeres Unique-garancia |
| 3 | **A szerver nyelve:** az A-002 („csak GDScript”) a zónaszerverre is vonatkozzon? A Nakama-modul nyelve? | Zónaszerver: **GDScript** (A-002 kiterjesztése). Nakama-modul: **TypeScript** + a kritikus gazdasági műveletek Postgres-függvényben/kényszerben; Go csak mérés indokolta esetben. Ez az A-002 alóli szűk kivétel |
| 4 | **Hosting** | **Hetzner EU** (GDPR, ár); alfa: 1 VPS ~15–25 €/hó; menedzselt backend nincs |
| 5 | **Új függőségek és mappa:** Docker, Nakama, Postgres; új gyökérmappa `server/` (Nakama-modul, migrációk, compose) | Elfogadás; a `nakama-godot` addon **helyett** saját vékony kliens a `game/`-ben (nincs új addon) |
| 6 | **Platform és szállítás:** a webes build cél-platform, vagy csak playtest? | Asztali (Steam) az elsődleges, ENet/UDP; a web csak playtest, WebSocketen (TCP, gyengébb harcérzet csomagvesztésnél) |
| 7 | **Léptek és csatornák:** CCU-célok (alfa 50, béta 300–500, kiadás 1000–2000/realm), csatornás zónák, világfőnök eseménycsatornával és résztvevőszám-skálázással | Elfogadás; a kiadási célt az M2-es terhelésmérés után erősítjük meg |
| 8 | **Telegraph-szabály (D-013 hálózaton):** ellenséges windup ≥ 0,35 s, 100 ms-os védekezői türelem, PvP-visszatekerés ≤ 150 ms | Elfogadás; a QA az M2-ben méri, a T5 pontosítja a PvP-t |

Ütközés-jelzés: a mostani **P-003** szöveg („Godot high-level multiplayer (ENet)”) az (a) változattal összhangban van, de a
`MultiplayerSynchronizer`-alapú replikáció helyett saját protokollt javaslunk. A `server/` gyökérmappa az A-003 /
mappaszerkezet módosítása. Egyik javaslat sem írja felül csendben a D- vagy A-döntéseket.

## 9. Házak és céhház – technikai terv (T7, D-044)

> **Terv, nem implementáció.** A CD (2026-11-30): „Egyelőre továbbra sem kérek teljes housing implementációt. Először a design és a
> technikai architektúra legyen konzisztens.” Játékkód ehhez a ponthoz nem készült. A 9.7.2 szűk prototípusa csak **külön
> CD-jóváhagyás** után épülhet meg.
>
> **Jelölés:** **[D]** = a CD döntése (D-044; D-045 szerint frissítve, 2026-11-30: D-045 is) · **[J]** = Lead Programmer-javaslat ·
> **[NY]** = nyitott kérdés. A számok becslések, a 9.7 mérése és az M2 pontosítja őket.
> **Gazda-dokumentumok:** a játéktervezés a `SOCIAL_HOUSING.md` **3. változatában** van (World Designer, `70cb422`; röviden: T7).
> Ez a szakasz csak a technikát írja le; a T7 5.9 erre hivatkozik. Ahol a kettő eltér, a 9.8 jelzi.

### 9.0 A CD döntései, amelyekre a terv épül

| Téma | Döntés [D] |
|---|---|
| Tulajdon | **Fiókonként egy ház** (a CD 2026-11-30-i módosítása, felülírja a korábbi „karakterenként egyetlen főotthon” pontot). A fiók minden karaktere beléphet, és használhatja a munkaállomásokat. Mindenki ingyenes **Vándorkamrát** kap. **Realmenként (szerverenként) egy ház, nincs lakótárs** (D-045 szerint frissítve, 2026-11-30) |
| Fejlődés | Vándorkamra → Kunyhó → Ház → Udvarház; előre meghatározott **méretkategóriák**; a belső elrendezésben komoly szabadság |
| Fenntartás | Az elmaradás nem okoz **adósságot vagy tárgyvesztést**; állapotok: aktív, **elhanyagolt**, **alvó** |
| Elhelyezés | **Különálló instance-ok** (a D-034-ben elfogadott T3-mal egyezően). A világban látogatható **kapuk és bejáratok** vezetnek hozzájuk. A **homlokzat, a név és a címer a külvilágban is megjelenik**. Nincs közös utca fizikai házakkal. A közös lakónegyedek és az NPC-háztartások csak világépítő elemek |
| Mesterség | Mind a 8 mesterség gyakorolható a Vándorkamrában, mindegyik **saját interaktív munkaállomással**. Négy állapot: **tétlen, dolgozik, kész, hideg**. A mesterfokú mesterségek fejlettebb, személyre szabható műhelyt kapnak; a fiókházban ez a **fiók mesterfokaihoz** igazodik, így legfeljebb 3 ilyen műhely van (D-040: fiókonként 3 mesterfok). A **városi műhely** ugyanazokat az alapfunkciókat adja |
| Építkezés | **32 px-es rács**, finom pixeleltolás, **forgatás és tükrözés**, rétegezett dekoráció, festés, fény és napszak, kert, interaktív bútorok, **megosztható sablonok**, **50 lépéses visszavonás** |
| Grafika | Cél: 200 bútor + 5 regionális építőkészlet. Előbb egy **30–40 bútoros mintacsomag** (egy teljes ház, mind a 8 munkaállomás, egy kert), PixelLab MCP-vel és Godottal validálva |
| Céhház | **Különálló rendszer** a háztól |
| Unique a házban | A Unique **szellemváltozata** kiállítható (statok nélkül, nem használható, nem átadható); a valódi tárgy a hordozónál marad (D-045 szerint frissítve, 2026-11-30; technika: 9.2.6) |

### 9.1 Instance-modell

#### 9.1.1 A házinstance életciklusa

Az instance két részből áll (T7 2.1): **udvar** (előkert, kert, a ház külseje a homlokzattal) és **belső tér** (szintek). A
világban látható homlokzat ugyanaz az asset, amely az udvarban áll (9.1.5).

| Fázis | Mi történik | Jelölés |
|---|---|---|
| Indítás | Az első belépő kérésére (9.1.4) a Nakama-modul kiválasztja a legkevésbé terhelt instance-hostot, és lefoglalja a házat egy **bérlettel**: `container_session(container_kind, container_id, host_id, epoch, heartbeat)`, a 3.2 karakterbérletének mintájára. Egy házat egyszerre **csak egy** instance tarthat betöltve, így két példány nem írhatja felül egymás elrendezését | [J] |
| Betöltés | A host egyetlen körben beolvassa a `house` sort, a szinteket, az elhelyezéseket, a kertet és a nyitott gyártási munkákat (9.2), és felépíti a `LayoutModel`-t (tiszta adat). Ütköző csak a nem járható cellákra kerül, összevont téglalapokként, mint a mai `Location` trigger-zónáinál | [J] |
| Futás | Ugyanaz a 60 Hz-es szimuláció, mint a zónában (A-010), de **harc nélkül**: a házban és a céhházban nincs sebzés, párbaj és lény-AI (a T7 2.1 megerősítette). Ettől olcsó. A 20 Hz-es snapshot csak a mozgó entitásokat viszi; az elrendezés nem része a snapshotnak (9.2.5) | [J] |
| Időfüggő állapot | Nincs szerveroldali időzítő a ház távollétében: a kert növekedése, a munkaállomás „kész” állapota és a fenntartási állapot **időbélyegekből származtatott érték** (9.4.1). Ezért a ház offline is „halad”, futó instance nélkül | [J] |
| Leállítás | Ha az instance üres, **5 perc** után leáll (a dungeon szabálya, 3.5). Nincs mit kiírni: a szerkesztés és a gyártás azonnal tranzakcióban ment (9.3.2, 9.4.1). A leállítás csak a bérletet engedi el | [J], a 9.7 mérése után rövidíthető |
| Összeomlás | A bérlet lejár (heartbeat), a következő belépés új hoston tölti be. Legfeljebb a nem mentett szerkesztési vázlat vész el, tárgy soha | [J] |

#### 9.1.2 Az instance-host terhelése (becslés, mérendő)

- **Munkahipotézis [J]:** egy ház-instance terhelése néhány mozgó karakter, kevés ütköző és néhány interakciós zóna. Egy instance-host
  folyamatban **100–200 egyidejű ház** fér el 1 vCPU-n, házanként kb. **2–5 MB** RAM-mal (a 9.7 méri meg).
- **Csúcsterhelés:** ha a csúcs-CCU 20–30%-a otthon van, akkor a bétában (500 CCU) **100–150 ház-instance** fut, ez 1 folyamat.
  Mivel fiókonként egy ház van, a házak száma nem nő a karakterek számával.
- **Kockázat:** a zónánkénti saját `World2D` (2.1) sok kis instance-nál is működik-e egy folyamatban. Ezt az M2 próbája úgyis
  méri. Tartalék: kevesebb ház folyamatonként, több folyamat.

#### 9.1.3 Látogatás és vendégjogosultság

| Elem | Szabály | Jelölés |
|---|---|---|
| Ki a tulajdonos? | A **fiók**. Bármelyik karaktere ugyanazokkal a jogokkal lép be és szerkeszt | [D] |
| Jogosultsági szint | házanként: **zárt / barátok / céh / nyitott**; a belső tér, a műhely és a kert külön állítható (T7 2.4) | [J] |
| Céh-jogosultság | a ház a fióké, a céhtagság a karakteré: a `permissions.guild_scope` megadja, **melyik saját karakterek céhére** vonatkozik a „céh” szint (alapértelmezés: mindegyikére, T7 2.4). A Nakama-modul a vendég céhét ezekkel a céhekkel veti össze | [J] |
| Ellenőrzés | a Nakama-modul a belépőjegy kiadásakor (barát: `user_edge`, céh: `groups` + `guild_scope`, kitiltási lista, fenntartási állapot); a host a jegyet DB-kérés nélkül fogadja el (6.1) | [J] |
| Vendég a tárolóban | soha; a vendég csak a saját táskájához fér hozzá (T7 2.4) | [J] |
| Vendég a munkaállomáson | csak „műhely: …” jogosultsággal, a **saját** alapanyagával és tudásával. Időzített gyártás esetén a vendég munkája a vendég fiókjához kötődik (9.4.4) | [J] |
| Létszám | ház: 40, céhház: 80 egyidejű látogató (T7 2.4), mérés után | [J] |
| Kiküldés, kitiltás | a tulajdonos fiók bármelyik karaktere; a kitiltás a fiókra szól, nem a karakterre | [J] |
| Offline látogatás | a ház a tulajdonos távollétében is betöltődik, ha a jogosultság engedi | [J] |
| Alvó ház | **vendég nem léphet be**, és a ház kikerül a látogatói listákról és a homlokzat-helyekről (T7 3.4). A fiók karakterei beléphetnek, és a ház legalább Vándorkamra-szinten működik (mind a 8 alapállomás, a tároló, a bútor) | [J] |
| Karakterfalak, trófeák | a vendég csak a **kijelölt karakterek** (`showcase_character_ids`, 9.2.1) falait és trófeáit kapja meg; a többi karakteré csak a fiók saját karaktereinek megy ki (9.2.5, szűrés a szerveren) | [J] |

#### 9.1.4 Kapu és bejárat a világzónában

```
játékos ─ interact(entity_id) ─► zónaszerver: távolság, jogosultság a kapuhoz
                                   └─► kapu-UI: saját ház · barátok · céh · Házak tablója · keresés (házra, képviselő karakterre)
kliens ─ house_enter(house_id, gate_id) ─► Nakama-modul: vendégjog → instance kiválasztása/indítása (9.1.1) → belépőjegy
zónaszerver: menti és elengedi a karaktert (3.2) ─► kliens: töltőképernyő, csatlakozás az instance-hoz
kilépés a házból ─► mindig oda, ahol beléptél: a kapu zónájába, a kapu visszatérési pontjára (a jegyben van; T7 2.1)
```

- A kapu **zónatartalom** (A-005): a `locations.json`-ban `gates` bejegyzés (`id`, `kind`, `cell`, `return_point`, `facade_slots`),
  az interakciós rétegen (6. réteg, ARCHITECTURE 8.). Fajták (T7 2.2) [J]:

| `kind` | Hol | Hová visz |
|---|---|---|
| `chamber_door` (kamraajtó) | minden város és nagyobb falu fogadójában | a belépő **saját** házába, bármely fokozatban; lista nélkül |
| `quarter_gate` (negyedkapu) | a lakónegyed bejáratánál | kapu-UI: kereső, barát- és céhlista |
| `facade_slot` (homlokzat-hely ajtaja) | a lakónegyed utcáján | az éppen látott homlokzat házába, jogosultság szerint (9.1.5) |
| `crest_wall` (címerfal) | a negyedkapu mellett | a Házak tablója és a „Nyitott kapuk” napi listája |
| `guild_row_gate` (Céhsor-kapu) | Mécsvár, Révhaza | céhházak (9.5) |

- Az átirányítás ugyanaz a mechanizmus, mint a zónaváltás (3.2: bérlet, belépőjegy). Új hálózati elem nem kell hozzá. Mivel a
  kilépés a belépés helyére visz, a ház nem teleport, és nem kerüli meg az utazás díját (T7 2.1).

#### 9.1.5 Homlokzat, név és címer a külvilágban

A ház nem fizikai épület a zónában, ezért a homlokzat **nézőfüggő megjelenítés** [J]: a kapu körül **homlokzat-helyek**
(`facade_slots`) vannak, amelyeknek a helye, a lenyomata és az ütközője rögzített zónaadat (méretkategóriánként egy keret). Az
ütközés így minden nézőnél azonos, és a szerver szimulációja nem függ attól, ki melyik homlokzatot látja. Csak a kép változik.

| Elem | Javaslat [J] |
|---|---|
| Hány hely? | negyedenként **8–12** ajtós házhely, ebből néhány **állandó NPC-háztartás** (T7 2.2); a helyek a `locations.json` `facade_slots` adatai |
| Mi kerül egy helyre? | A zónaszerver a nézőnek küld egy `slot → house_id` listát, ha a negyed rácscellája a feliratkozási körzetébe (3×3, 2.1) ér. **Kiválasztási sorrend [J] (a World Designer javaslata, T7 2.2):** (1) a néző **saját háza**, mindig ugyanazon a helyen, ha a kapuja ebben a negyedben van; (2) **barátok és céhtársak** házai; (3) a **Házak tablójának** legjobbjai; (4) **véletlen nyitott** házak. Alvó és zárt ház nem kerül idegen nézőhöz. A listát a Nakama-modul állítja össze (barát, céh, tabló), a zónaszerver csak továbbítja |
| Tartalék [J] | ha a néző szerinti megjelenítés a 9.7 vagy az M2 mérése szerint drága, a negyed csak negyedkaput és címerfalat kap (név, címer, kis homlokzat-kép a listában), a homlokzat-helyeken NPC-házak állnak (T7 2.2) |
| Homlokzat-kártya | Kis, verziózott adatlap házanként (`house_card`): `house_id`, `card_version`, `tier_id`, `region_kit`, `facade_variant` (az udvarban álló homlokzat-elemből), festés (2–3 palettaindex), **a ház neve** és **címere** (fiókszintű, a házé; adatelemekből: mező, címerkép, 2 szín a palettáról; **feltöltött kép nincs**), opcionális **képviselő karakter** neve (T7 2.5, 9.9/2.), cégér (a műhelygazda fő mestersége + a fejlett műhely szintje: Mester / Ágcsúcs / Hírnév, 9.4.3), `state` (aktív / elhanyagolt / alvó), `active_job_until` (kémény, ablakfény), krónikajel. Bináris formában ~64 B |
| Honnan jön? | Nakama-RPC (`house_cards(ids, known_versions)`), kötegelve. A kliens `(house_id, card_version)` szerint gyorsítótáraz, csak a változottat kéri le. A kártya **nem része** a 20 Hz-es snapshotnak |
| Frissítés | A `card_version` eseményre nő (név, címer, homlokzat, fokozat, képviselő, új krónikabejegyzés), házanként legfeljebb percenként egyszer. A kémény és az ablakfény a kliensen az `active_job_until`-ből számolódik, ehhez nem kell push. Az állapot (aktív/elhanyagolt/alvó) a lekérdezéskor számolódik az időbélyegből, ütemezett feladat nélkül |
| Sávszélesség | egy 16 helyes kapu ≈ 1 KB, kapulátogatásonként egyszer |
| Szerverkrónika | A kártya krónikajele a `server_history`-ból (append-only, 4.2) olvasott összesítés, **csak a képviselő karakter** bejegyzéseiből (pl. „3 krónikabejegyzés, 1 szervertörténelmi első”). A többi kijelölt karakter krónikalapjai a házon **belül**, a karakterfalakon látszanak (9.1.3). Új bejegyzés → `card_version` nő. A ház maga is lehet krónika-alany (pl. „az első Udvarház”) a `server_history.kind = 'house_*'` soraival [J] |
| Adatvédelem | A kártya **soha nem listázza a fiók összes karakterét**, és nem árulja el, melyik fiókhoz tartozik a ház: ez felfedné az alt karaktereket (T7 2.5, 8.3: a játékos dönti el, mit látnak róla). Fióktörlés után a név a 6.4 szerint álnevesül |
| Lámpás a kapuban | a „tetszik” (T7 2.4): heti egy házanként és fiókonként, `house_lantern (house_id, account_id, iso_week)` PK-val; ebből számolódik hetente a Házak tablója (a 3. kiválasztási szint) |
| Moderálás | A ház neve szabad szöveg: ugyanaz a szűrő és bejelentés, mint a karakternévnél. A címer adatelemekből áll, nem kell moderálni |

#### 9.1.6 Lakónegyed és NPC-háztartás

Csak **zónatartalom** (`locations.json`, NPC-adat, propok): díszlet, NPC-k, kapuk és homlokzat-helyek. A negyed a város része
(zóna vagy zónarész, a szokásos csatornákkal, 3.3), nem saját instance (T7 2.3). Nincs saját adatbázis-entitásuk, telkük vagy
negyed-példányuk (a korábbi „E-C” utcamodell a D-044 után kikerült, T7 2.6). A „költözés” (a kapu áthelyezése másik negyedbe) csak a
`house.quarter_id` mezőt írja át; az instance és a berendezés változatlan.

### 9.2 Adatmodell (PostgreSQL `game` séma, a Nakama-modul írja – A-011)

#### 9.2.1 Táblák

| Tábla | Fő mezők | Kényszer, megjegyzés |
|---|---|---|
| `house` | `id`, `realm_id`, `account_id`, `tier_id`, `quarter_id` (a kapu negyede), `name`, `crest` (JSONB: adatindexek), `facade` (JSONB: `region_kit`, változat, festés), `representative_character_id` (NULL lehet), `showcase_character_ids` (uuid[], a **kijelölt karakterek**), `workshop_hosts` (JSONB: mesterség → műhelygazda karakter, 9.4.3), `permissions` (JSONB, benne `guild_scope`), `upkeep_paid_until`, `last_used_at`, `layout_version`, `card_version`, `created_at` | **[D] fiókonként és realmenként egy ház:** `UNIQUE (realm_id, account_id)` **[D · D-045]** (D-045 szerint frissítve, 2026-11-30; 9.9/1., T7 10/2.). A képviselő, a kijelölt és a műhelygazda karakter csak a fiók karaktere lehet (trigger). A `showcase_character_ids` alapértelmezése: csak a képviselő karakter (T7 2.5). A Vándorkamra sora lustán, az első belépéskor jön létre (`INSERT … ON CONFLICT DO NOTHING`), díja 0. Lakótárs nincs (D-045 szerint frissítve, 2026-11-30): a ház egyetlen fióké, a kulcs változatlan (9.8/23. elvetve) |
| `house_tier` | **statikus adat**, nem tábla: `game/data/housing/house_tiers.json` (9.2.7) | A DB csak a `tier_id`-t tárolja; a szerver a betöltött adatból ellenőriz. A kliens–szerver kézfogás adat-hash-e (4.4) véd az eltérő tier-adat ellen |
| `layout_level` | `container_kind` (`house`/`guild_hall`), `container_id`, `level_id` (`cellar`, `ground`, `upper`, `attic`, `yard`), `w`, `h`, `floor` (bytea: cellánként anyag + festés, 2 B), `walls` (bytea: élbitmaszk + ajtó/boltív fajtája), `ambient` (JSONB: napszak-mód, fény-preset), `version` | PK `(container_kind, container_id, level_id)`. A `yard` az udvar és a kert (T7 2.1), benne a homlokzat-elem. A belső fal, az ajtó, a boltív és a padló **felületadat, nem tárgy, és nem fogyaszt anyagot** (T7 5.3): a szabad átrendezés nem kerül pénzbe. Csak a **festés** fogyaszt: a mentés tranzakciója a felhasznált festéket a szokásos tárgymozgással vonja le (T7 5.4). Az építőanyagot a fokozat és a modul fogyasztja (T7 3.1–3.2) |
| `layout_placement` | `item_id`, `container_kind`, `container_id`, `level_id`, `cell_x`, `cell_y`, `off_x`, `off_y`, `dir` (0–3), `flip`, `layer` (1–8), `socket_of` (NULL vagy másik `item_id`), `state`, `paint`, `placed_by_character`, `placed_at` | **PK `item_id`** → egy tárgy egyszerre csak egy helyen lehet. Összetett FK `(item_id, container_kind, container_id)` → `item_instance (id, owner_kind, owner_id)`, `DEFERRABLE INITIALLY DEFERRED`: egy elhelyezett bútor csak a ház tulajdonában lehet. `CHECK` az eltolásra, az irányra és a rétegre |
| `garden_plot` | `house_id`, `level_id`, `cell_x`, `cell_y`, `plant_id`, `planted_at`, `watered_count`, `harvested_at` | A növekedési fázis időbélyegből és a `garden.json` adataiból számolódik (9.4.1) |
| `craft_job` | `id`, `realm_id`, `account_id`, `character_id`, `station_kind` (`house`/`city`/`guild_hall`), `station_ref`, `recipe_id`, `started_at`, `completes_at`, `output_item_id`, `collected_at`, `tx_id` | `UNIQUE (tx_id)`. Házi állomáson `UNIQUE (station_ref) WHERE collected_at IS NULL` → állomásonként egy aktív munka (9.4) |
| `house_yield` | `house_id`, `period` (ISO-hét), `yield_class`, `amount` | A házi termelés heti kerete (a T7 4.6 balanszszáma: a gyűjtő mesterség heti mennyiségének 15–20%-a). Feltételes `UPDATE … WHERE amount + :x <= :cap` egy tranzakcióban. Ez **gazdasági balansz**, nem a D-040 védelme (9.4.4) |
| `layout_revision` | `container_kind`, `container_id`, `version`, `diff` (bytea), `committed_by_character`, `ts` | Az utolsó **5** mentett változat [J]: „visszaállítás az előző mentésre” és ügyfélszolgálati vizsgálat (céhháznál a szerkesztők közötti vitához is) |
| `layout_template` | `id`, `author_account_id`, `name`, `share_code`, `scope` (`room`/`house`), `min_tier_id`, `container_kind`, `schema_version`, `payload` (bytea, tömörítve), `payload_sha256`, `visibility` (`saved`/`shared`), `house_id` (a mentett elrendezésnél), `created_at` | `UNIQUE (share_code)`; a `payload` mérete `CHECK`-kel legfeljebb 16 KB. Tárgy-azonosítót és tulajdonost **nem** tartalmaz (9.3.4). Házanként legfeljebb **5 mentett elrendezés** (`visibility = 'saved'`, a számlálást a mentő Postgres-függvény ellenőrzi, T7 5.6) |
| `house_lantern` | `house_id`, `account_id`, `iso_week` | PK mindhárom mezőre: heti egy lámpás házanként és fiókonként (T7 2.4); a Házak tablója hetente ebből számolódik |
| `house_guestbook` | `id`, `house_id`, `author_character_id`, `text`, `ts`, `hidden` | moderálható szöveg; a tulajdonos törölheti (T7 2.4) |
| `guild_hall` | lásd 9.5 | `UNIQUE (realm_id, guild_id)` |

#### 9.2.2 Kapcsolat az `item_instance`-szel

| `owner_kind` | `owner_id` | `slot` | Mikor |
|---|---|---|---|
| `house` | `house.id` | `placed` vagy `furniture_store` | elhelyezett bútor, illetve a **bútorraktárban** lévő, le nem rakott bútor (T7 4.7) |
| `guild_hall` | `guild_hall.id` | `placed` / `furniture_store` | a céhházban (9.5); a céhbank külön, a T7 7. szerint |
| `craft_escrow` | `craft_job.id` | – | a gyártás kimenete az átvételig (9.4.1) |

- **Tároló (T7 4.7):** a házból a **fiók közös bankja** és a belépő karakter saját bankja érhető el, plusz a bútorraktár. Általános
  plusz tárhelyet a ház nem ad, ezért a bútorraktár csak bútor-sablonú tárgyat fogad (`template_id` a `furniture.json`-ban),
  ezt a Postgres-függvény ellenőrzi.
- **Levétel = tárgymozgás:** a levett bútor a bútorraktárba vagy a levevő karakter táskájába kerül, **soha nem vész el**.
  Fenntartási állapot és fokozatváltás nem mozgat tárgyat (ezt teszt őrzi, 9.4.3). Az egyetlen automatikus mozgatás a fejlett műhely
  szunnyadása (9.4.3): ekkor a kiegészítők a bútorraktárba kerülnek, ugyanabban a házban.
- **Kötött tárgy [J]:** a fiók minden karaktere hozzáfér a házhoz, ezért a **karakterhez kötött** tárgy elhelyezésekor a
  `placed_by_character` megmarad, és levenni csak az a karakter tudja. Így a ház nem kerülőút a kötött tárgyak karakterek közötti
  átadására. A fiókhoz kötött tárgyat bármelyik karakter leveheti.
- **Fenntartási állapot:** nem tárolt, hanem számolt: `aktív`, ha `now <= upkeep_paid_until`; `elhanyagolt` 2 hét után; `alvó`
  8 hét után (a küszöbök a `house_tiers.json`-ban, 9.2.7). **Nincs adósság [D]:** befizetéskor
  `upkeep_paid_until = max(now, upkeep_paid_until) + hetek`, vagyis a múltra soha nem számolunk díjat. A Vándorkamra mindig aktív.
  Az állapotok hatása (T7 3.4) [J]:

| Állapot | Technikai hatás |
|---|---|
| Elhanyagolt | a `house_yield` kerete 0 (a kert és a modulok nem teremnek); a fokozat- és modulbővítő RPC elutasít; a munkaállomások **működnek** (9.4.1); a kártya `state` mezője „elhanyagolt” |
| Alvó | mint az elhanyagolt, és: vendég nem kap belépőjegyet, a ház kikerül a homlokzat-helyekről és a listákról (9.1.3, 9.1.5). A fiók karakterei beléphetnek; **a ház sosem rosszabb a Vándorkamránál** (mind a 8 alapállomás, a tároló és a bútor elérhető) |
| Újraélesztés | egy heti díj befizetése (a fenti képlettel); a ház pontosan úgy ébred, ahogy elaludt, mert semmi nem változott rajta |

#### 9.2.3 Méretkorlátok és költség

| Korlát | Érték [J] | Miért |
|---|---|---|
| Elhelyezett elem / ház | a fokozat kerete (`house_tiers.json`, WD), **technikai plafon: 1 000** (céhház: 2 000) | betöltési idő, kliens-draw call, DB-sorok |
| Szintek | ≤ 5 (pince, földszint, emelet, padlás, udvar és kert) | egyszerű szintváltás |
| Szint mérete | ≤ 32×24 cella (1 024×768 px; a képernyő 640×360, a kamera görget) | a foglaltsági rács ≤ 768 cella / szint |
| Foglalat (socket) bútoronként | ≤ 4 | felület-réteg |
| Fényforrás / szint | ≤ 32, egyszerre látható ≤ 16 (a 9.7 méri) | Compatibility renderer |
| Egy elhelyezés a DB-ben | ~120 B soronként indexszel | 1 000 elem ≈ 120 KB / ház |
| Egy elhelyezés a hálózaton | **13 B** bináris (helyi index u16, def-index u16, cella 2×u8, eltolás 2×i8, jelzők u8: irány 2 bit + tükrözés 1 + réteg 3 + szint 2, állapot u8, festés u8, foglalat-szülő u16) | teljes ház ≈ 13 KB (keret: ≤ 14 KB) + szintenként ≤ 4 KB padló/fal; megbízható csatornán, darabolva (~12 csomag) |
| Egy mentés | ≤ 200 művelet egy tranzakcióban | a tranzakció rövid marad |
| Betöltés | DB ≤ 20 ms (6 indexelt lekérdezés), szerveroldali felépítés ≤ 100 ms, kliensoldali felépítés ≤ 250 ms | a 9.7 elfogadási feltétele |
| Tárhely összesen | pl. 50 000 fiók × átlagosan 150 elem ≈ 7,5 M sor ≈ **0,9 GB** | a mentés (5.5) és a PITR költsége elfogadható |

A def-index a `furniture.json` sorrendjéből jön, és a kézfogás adat-hash-e garantálja, hogy a kliens és a szerver ugyanazt a
katalógust látja (4.4). A DB-ben **szöveges** def-azonosító sincs: a def mindig a tárgy `template_id`-jéből származik, a kliens nem
küldheti (9.3.5).

#### 9.2.4 Példa (JSON-nézet a teszteknek és a sablon-exportnak; a hálózaton bináris)

```json
{"house": {"id": "uuid", "realm_id": 1, "account_id": "uuid", "tier_id": "cottage", "name": "Mohaköves Porta",
  "crest": {"field": 3, "charge": 12, "tinctures": [41, 7]}, "representative_character_id": "uuid",
  "showcase_character_ids": ["uuid"], "workshop_hosts": {"smith": "uuid"},
  "permissions": {"interior": "friends", "workshop": "guild", "garden": "owner", "guild_scope": "all"},
  "layout_version": 41},
 "levels": [{"level_id": "ground", "w": 14, "h": 6, "placements": [
   {"item_id": "uuid", "cell": [2, 1], "offset": [0, -3], "dir": 0, "flip": false, "layer": 4,
    "socket_of": null, "state": "idle", "paint": 0}]}]}
```

#### 9.2.5 Az elrendezés a hálózaton

- **Belépéskor:** teljes elrendezés bináris formában (9.2.3), megbízható csatornán.
- **Mentés után:** csak a különbség (`layout_diff(version, ops[])`) megy az instance minden kliensének.
- **Interaktív állapot** (ajtó, kandalló, ülés, munkaállomás): külön esemény (`prop_state(local_idx, state, t)`), nem snapshot.
- Az animációkat a kliens helyben futtatja; a szerver csak az állapotot és a kezdő időt küldi.
- **Nézőfüggő szűrés (alt-adatvédelem, T7 2.5, 6.) [J]:** a karakterhez kötött kiállított tárgyat (trófea, krónikalap, címfal-elem)
  a szerver csak akkor küldi el egy kliensnek, ha a néző a tulajdonos fiókjához tartozik, vagy az elhelyező karakter a
  `showcase_character_ids` listán van. Különben a foglalat üresnek látszik. Ezért a karakterhez kötött kiállított tárgy csak
  **ütközés nélküli** rétegen (3, 5, 6, 7) vagy egy bútor foglalatában állhat; a hordozó talapzat (bútor) mindenkinek látszik. Így
  a szűrés soha nem okoz láthatatlan falat, és a szimuláció minden nézőnél azonos.

#### 9.2.6 Bővítési pont: a Unique szellemváltozatának kiállítása [D · D-045; a részletek J]

(D-045 szerint frissítve, 2026-11-30.) **[D]** A házban a Unique **szellemváltozata** állítható ki (statok nélkül, nem
használható, nem átadható); a valódi tárgy a hordozónál marad, ugyanúgy viselhető és használható. Technikailag ebből következik:
a kiállított elem **csak a `unique_item`-re hivatkozik**, a tárgyat **nem mozgatja**: az `item_instance` `owner_kind` és `owner_id`
értéke nem változik (a karakteré marad, D-040), és nem jön létre új `item_instance` sem, ezért a `unique_item` kényszere (A-011)
és a duplikáció elleni garancia érintetlen.

**[J] Vázlat (a Lead Programmer pontosítja):**
- egy `relic_display` sor: `house_id`, `realm_id`, `template_id` (FK → `unique_item (realm_id, template_id)`), `character_id` (a
  kiállító hordozó), a kiállító bútor `item_id`-je és foglalata, `state` (`holder` / `former_holder`), `created_at`;
- létrehozáskor a Postgres-függvény ellenőrzi, hogy a `character_id` a fiók karaktere és az ereklye jelenlegi hordozója;
- a kliens a megjelenést a sablonadatból rajzolja, áttetsző „szellem” effekttel; statot, képességet és interakciót nem kap;
- a láthatóság a 9.2.5 nézőfüggő szűrését követi (`showcase_character_ids`), mint minden karakterhez kötött trófea;
- visszatéréskor (T2 3.3.7) a `state` ugyanabban a tranzakcióban `former_holder` lesz: a sor az egykori hordozó árnyékmásolataként
  a helyén marad, krónikalappal (T7 6.; **[D · D-046]**). A céhház trófeaterme ugyanezt a modellt használja (D-046). (D-046 szerint frissítve, 2026-11-30) A szellemváltozatnak nincs egyedisége: az új hordozó a saját házában a sajátját
  állíthatja ki.

Most sem veszünk fel hozzá táblát vagy kódot: a teljes housing-implementáció még nem indul (D-044 (8)).

#### 9.2.7 `house_tiers.json` – a technikailag kötelező mezők [J]

A tartalom a World Designeré (T7 3.1, 11.), a séma és a validátor a Lead Programmeré. Minden érték [J], a CD és a QA mérése
után változhat. A validátor kötelezővé teszi a mezőket, és ellenőrzi a lent jelölt alsó korlátot.

| Mező | Érték (javaslat) | Ellenőrzés a validátorban |
|---|---|---|
| `tiers[].id` | `wayfarer_room`, `cottage`, `house`, `manor` (a D-044 négy fokozata) | pontosan ez a négy, ebben a sorrendben |
| `tiers[].levels` | szintenként `w`, `h` cellában (pl. Vándorkamra: `ground` 7×6, `yard` nincs) | ≤ 32×24 (9.2.3) |
| `tiers[].placement_budget` | 60 / 200 / 450 / 900 (T7 3.1), rétegenként bontva | ≤ 1 000 (9.2.3) |
| `tiers[].workstation_slots` | **Vándorkamra ≥ 8** (mind a 8 alapállomás, kompakt változattal); Kunyhótól 8 + legfeljebb 3 fejlett műhely | `wayfarer_room` ≥ 8 [D: mind a 8 mesterség a Vándorkamrában] |
| `tiers[].light_budget` | szintenként ≤ 32 | ≤ 32 |
| `tiers[].upkeep_per_week` | 0 / 60 / 300 / 600 (T7 3.5; a T2 120-as kunyhóértéke CD-döntésre vár, T7 10/5.) | `wayfarer_room` = 0 [D] |
| `neglected_after_days` | **14** (2 hét) | > 0 |
| `dormant_after_days` | **56** (8 hét) | > `neglected_after_days` |
| `station_cold_after_days` | **14** | > 0 |
| `placement_offset_px` | **±16** (alapérték; a CD csak „finom pixeleltolást” döntött el, T7 5.1) | egész, 0 < x ≤ 16 |
| `visitor_cap` | 40 (céhház: 80, a `guild_hall_tiers.json`-ban) | > 0 |
| `upkeep_prepay_max_weeks` | 12 (T7 3.4) | > 0 |

### 9.3 Szerkesztés

#### 9.3.1 Ugyanaz a modell a kliensen és a szerveren

A szabályokat egy **tiszta, jelenet nélküli `LayoutModel`** (GDScript) tartalmazza, amely a kliensen és a szerveren is fut. Ez
ugyanaz az elv, mint a harcmagnál (A-006, 7.2). A kliens azonnal jelez (zöld vagy piros „szellem”), de a végső döntést **mindig a
szerver** hozza.

#### 9.3.2 Vázlat és mentés [J]

| Lépés | Hol | Mi történik |
|---|---|---|
| Szerkesztő mód | instance | Házanként egyszerre **egy szerkesztői munkamenet** (céhháznál szintenként, 9.5). A vázlat az **instance memóriájában** van, és csak a szerkesztő látja; a látogatók a mentett elrendezést látják |
| Művelet | kliens → instance | `place`, `move`, `rotate`, `flip`, `remove`, `set_state`, `paint`, `wall_set`, `wall_clear`, `level_ambient` – mindegyik `op_seq` sorszámmal. Az instance a 9.3.5 szerint ellenőrzi őket, és `ok` vagy `reject(reason)` választ ad |
| Mentés (`commit`) | instance → Nakama-modul → Postgres | **egy tranzakció:** `layout_version` optimista ellenőrzés + az elhelyezések különbsége + a tárgyak `owner_kind` mozgatása + a szintadat + a `layout_revision` sor + `tx_id`-idempotencia. Siker után az instance alkalmazza az új elrendezést, és szétküldi a különbséget |
| Ütközés mentéskor | Postgres | ha egy tárgy közben máshová került (pl. a fiók másik munkamenetéből eladták), az egész mentés elutasítódik, a válasz megnevezi a hibás elemeket, a vázlat megmarad |
| Elvetés, kapcsolat bontása | instance | a vázlat elvész [J]; a mentett állapot érintetlen |

Ez a `SOCIAL_HOUSING.md` 2. változatának belső ellentmondását („minden művelet tranzakció” kontra „a vázlat mód kliensoldali”) oldotta fel; a T7 5.6 (3. változat) ezt a modellt vette át (9.8/2.).

#### 9.3.3 Az 50 lépéses visszavonás [D: 50 lépés; J: a megvalósítás]

- **Kliensoldali parancsverem:** legfeljebb 50 bejegyzés, mindegyik `(művelet, inverz művelet)`. Az újra-verem ugyanígy működik.
- **A visszavonás közönséges inverz parancs:** a kliens elküldi az inverzet (pl. `move` vissza az előző cellára), a szerver
  ugyanúgy ellenőrzi, mint bármely más műveletet. Ezért nincs külön jogosultság vagy csalási felület. Ha az inverz már nem érvényes
  (pl. a régi helyet közben elfoglalta egy másik elem), a szerver elutasítja, és a verem a megelőző lépésnél áll meg.
- **Szerveroldalon** csak a vázlat műveletnaplója van meg, újracsatlakozáskor ebből szinkronizálunk; a visszavonási verem nem.
- A verem a szerkesztői munkamenet végéig él, mentésen át is: mentés után a visszavonás új vázlatot nyit.
- A mentések között a `layout_revision` (utolsó 5) ad durvább visszaállítást.

#### 9.3.4 Sablonok importja és exportja [D: megosztható sablonok; J: a formátum]

| Elem | Javaslat [J] |
|---|---|
| Két szint (T7 5.6) | **szoba-sablon** (`scope = room`: egy 7×6-os szoba, bármely fokozatba importálható) és **ház-sablon** (`scope = house`: a teljes elrendezés). Házanként legfeljebb 5 **mentett elrendezés** (`visibility = 'saved'`, nem nyilvános), ezek ugyanebben a formátumban vannak |
| Export | Csak az elrendezés: `schema_version`, `scope`, `container_kind`, `min_tier_id`, szintek (méret, padló, fal) és elhelyezések **def-azonosítóval** (tárgy-azonosító, tulajdonos és név nélkül). Bináris kódolás + tömörítés, legfeljebb 16 KB |
| Megosztás | (a) rövid kód a szerveren (`layout_template.share_code`, pl. `HZ-4K7P-9QDM`), a sablon neve moderált; (b) offline szövegkód (base64url) fórumra és Discordra |
| Import | Csak a **vázlatba** kerül. A szerver a def-eket a fiók saját tárgyaira képezi le (bútorraktár, a belépett karakter táskája és bankja, a fiók közös bankja), mohó illesztéssel. A hiányzó def-ekből **bevásárlólista** lesz (def → darab, forrás: mesterség, NPC, piac). Ami nem fér a fokozat keretébe vagy a rétegszabályba, kimarad, és a jelentés felsorolja |
| Garancia | **Az import soha nem hoz létre tárgyat**; csak a mentés mozgat tárgyat, a szokásos tranzakcióban |
| Biztonság | Saját, explicit dekóder: mezőnként típus- és tartomány-ellenőrzés, méretkorlát a kibontás előtt és után. **Tilos** a `bytes_to_var_with_objects` / `str_to_var` használata külső adaton, mert objektumot vagy kódot is be tudna hozni |
| Kategóriák között | A kisebb fokozatba importált sablon a keretre vágódik; a céhház- és a házsablon nem keverhető (`container_kind`) |

#### 9.3.5 Szerveroldali ellenőrzés (minden műveletre, ebben a sorrendben)

1. **Jogosultság:** a fiók háza (bármelyik karaktere), illetve a céhháznál a rang joga a szintre vagy a szobára (9.5).
2. **Tárgytulajdon:** az `item_id` a fiók elérhető helyén van (bútorraktár, a belépett karakter táskája és bankja, a fiók közös bankja), nincs
   zárolva (piac, kereskedés), és nem egy másik karakterhez kötött.
3. **Def a tárgyból:** a def a `template_id`-ből jön; a kliens def-et nem küldhet.
4. **Rétegszabály** (`SOCIAL_HOUSING.md` 5.2): bútor csak padlócellára; felület csak egy bútor szabad foglalatába; fali elem csak
   olyan falélre, ahol fal van; kültéri elem csak a kert szintjére; a padlódísz nem ütközik.
5. **Kategóriahatár:** a cellák a szint méretén belül vannak, és nem esnek a külső falra.
6. **Ütközés:** rétegenkénti foglaltsági rács. A bútorréteg cellája kizárólagos; a lenyomat irány szerint forog (w×h → h×w).
7. **Elérhetőség:** szélességi kereséssel (≤ 768 cella / szint, olcsó) ellenőrizzük, hogy a bejárat cellája szabad, és onnan minden
   ajtó, lépcső és munkaállomás munkahely-cellája elérhető. Így a vendég nem zárható be.
8. **Keretek:** a fokozat rétegenkénti kerete, a fények száma és a munkaállomás-helyek (mesterségenként egy).
9. **Pixelszabály:** az eltolás egész szám, és `−16 ≤ off ≤ 16` [J; a tartomány adat]; az irány 0–3; nincs szabad szögű forgatás
   és nem egész skálázás (A-004).
10. **Rátakorlát** (9.3.6).

Ha egy entitás áll ott, ahová a mentés új ütközőt tesz, a szerver a legközelebbi szabad cellára teszi.

#### 9.3.6 Csalás és visszaélés

| Kockázat | Védelem [J] |
|---|---|
| Nem saját vagy nem létező tárgy elhelyezése | a 2. és 3. lépés; a DB összetett FK-ja (9.2.1) |
| Tárgyduplikáció elhelyezés/levétel közben | az elhelyezés tárgymozgás egy tranzakcióban; `item_id` PK; `tx_id` |
| Kötött tárgy átjátszása másik karakterre | `placed_by_character` (9.2.2) |
| Keret túllépése, túlméretes sablon | a 8. lépés; a `CHECK` és a 16 KB-os korlát |
| Vendég bezárása, csapda | a 7. lépés |
| Falon át kijutás, „kilógó” ütköző | az ütköző a bútor saját celláira vágódik (ugyanaz a szabály, mint az M1 `PropPlacer` 7. pontjánál) |
| Rosszindulatú sablonkód | a 9.3.4 dekódere |
| Elárasztás | szerkesztési művelet ≤ 20/s (löket 40); mentés ≤ 1 / 2 s; sablonimport ≤ 1 / 10 s; kártyakérés kötegelve, ≤ 2/s |
| Sértő háznév vagy sablonnév | szűrő és bejelentés (9.1.5) |

### 9.4 Mesterség és termelés

#### 9.4.1 A munkaállomás-állapotok szerveroldali modellje

Az állapot **időbélyegekből számolt érték**, nem futó időzítő [J]. A sorrend a T7 3.4 és 4.3 szerint: a nyitott munka mindig
elsőbbséget kap, a „hideg” csak tétlen állomásra vonatkozik:

```
state(now, station, job, house):
  ha van nyitott munka és now <  job.completes_at                                   → dolgozik
  különben, ha van nyitott munka és now >= job.completes_at                         → kész   (átvételig)
  különben, ha a ház elhanyagolt vagy alvó,
            vagy now − station.last_used_at > station_cold_after_days (14 nap)      → hideg
  különben                                                                           → tétlen
```

- **A hideg csak látvány:** a hideg állomás bármikor használható; munka indításakor rövid „felizzás” átmenettel azonnal
  „dolgozik” lesz (T7 4.3). Elhanyagolt és alvó házban is működnek az állomások (T7 3.4), ezért a gyártás kódútja a
  fenntartási állapotot **nem** ellenőrzi; csak a látvány és a `house_yield` kerete függ tőle.
- Ezt a sorrendet egyetértéssel vettem át a T7 9/12. sorából: az előző változat (a ház állapota felülírja a nyitott munkát) egy
  dolgozó állomást is hidegnek mutatott volna, ami ellentmond a „hideg csak látvány” elvnek.

- **Munka indítása** (Nakama-RPC, kritikus gazdasági művelet, Postgres-függvény, A-012): egy tranzakcióban az alapanyag
  elfogy, a kimenet **letét-tárgyként** létrejön (`owner_kind = craft_escrow`; a minőséget a szerver a kezdéskor dobja), és
  létrejön a `craft_job` sor. **Átvétel:** a letét a karakter táskájába kerül. A tárgy így sosem „lóg” két állapot között, és nem
  duplikálható.
- **Offline „kész”:** ha a `completes_at` a tulajdonos távollétében telik le, a ház következő betöltésekor az állomás magától
  „kész”. Nincs ütemezett feladat. Betöltött instance-ban a host egy helyi eseményt ütemez a `completes_at`-re, hogy az animáció
  időben váltson.
- **Azonnali recept:** `duration = 0` esetén a munka azonnal kész, ugyanazon a kódúton. **[NY]:** hogy a gyártás időigényes-e, az
  tervezési (T2/WD) kérdés. A modell mindkettőt kezeli.
- A „hideg” küszöb (`station_cold_after_days`, 14 nap) adat (9.2.7); a hideg állomás bármikor újra használható, nincs büntetése.

#### 9.4.2 Azonos alapfunkció a városi műhellyel: közös kódút [D: azonos alapfunkció; J: a megvalósítás]

- Egy **`CraftingService`** (tiszta GDScript) és egy **`WorkstationModel`** (4 állapotú állapotgép) szolgál ki minden állomást. A
  különbség csak a `StationContext`: `station_kind` (`house`/`city`/`guild_hall`), a tulajdonos és a jogosultság, a padbér-szabály
  (városban: ledger-tétel, nyelő), és a felszerelt szerszámzat.
- A minőségképlet „műhely (0/5/10)” tagja (ITEMS_ECONOMY 4.5) a **szerszámzat-tárgyból** jön, soha nem a helyszínből, a házból
  vagy az állomás változatából (a hordozható szerszámzat: T7 4.2 [J]; a CD döntése: T7 10/6.). Mivel a bónusz a szerszámzaté, az elhanyagolt házban is
ugyanannyi (T7 3.4). A céhház T2-es
  céh-bónusza (+3) a céhház kontextusa, külön teszttel (9.5).
- **Paritásteszt [J]:** ugyanazokra a bemenetekre és ugyanarra a véletlenmagra a `CraftingService` a városi padon, a házi alap
  állomáson és a fejlett házi műhelyben **bájtra azonos** eredményt ad. Ez CI-kapu lesz, amikor a kód elkészül.

#### 9.4.3 A fejlett műhely mint adat

- [D] A fejlett, személyre szabható műhely a **fiók mesterfokaihoz** igazodik: legfeljebb 3 (D-040, a Mesterpecsét fiókszintű
  kerete, ITEMS_ECONOMY 4.3.3). A szerver a fiók pecsétjeiből számolja, melyik mesterség állomásán nyílnak a változatok.
- [J] (T7 4.4) **Mesterségenként egy műhely:** ha két saját karakter ugyanabban a mesterségben mesterfokú, egy műhely áll, mindkét
  ág kiegészítőjével. A fejlett műhelyek száma = a fiók mesterfokú mesterségeinek száma (≤ 3). A **műhelygazda** (akinek a
  mesterjele, cégére és hírneve látszik) a `house.workshop_hosts` mezőben van; csak az adott mesterségben mesterfokú saját
  karakter lehet (trigger).
- [J] **Szintek:** F1 = az alapállomás minden mesterségnek; F2 Mester, F3 Ágcsúcs, F4 Hírnév = a fejlett műhely szintjei, csak a
  mesterfokú mesterségeknek (T7 4.4). A Vándorkamrában a fejlett műhely **mestersarok**: az alapállomás mester-kinézetet és 1–2
  díszfoglalatot kap; a többelemes műhely a Kunyhótól fér el (a `house_tiers.json` állomás-helyei, 9.2.7).
- [J] **Szunnyadás:** ha a pecsét másik mesterséghez kerül (T2 4.3.3), egy tranzakcióban a műhely kiegészítői a bútorraktárba
  kerülnek, az elrendezésük egy `workshop_snapshot` mentett részsablonba (9.3.4 formátum), és a helyükön az alapállomás marad. A
  mesterfok visszatértével a részsablon a szokásos ellenőrzéssel visszarakható („egy kattintás”). Semmi nem vész el.
- A `workstations.json` változatai (alap- és kompakt kinézet, F2–F4 elemek, díszítő foglalatok, festhető csatornák, munkahely-cella,
  munka-mozdulat) **csak látványmezőket** tartalmazhatnak.
  A `tools/data/validate_data.py` **engedélylistás sémával** utasít el minden gazdasági mezőt (szorzó, sebesség, minőség, hozam,
  tárolóhely) a változatokban [J]. A fejlett műhely tehát változat és díszítés, nem gazdasági szorzó.
- D-033: a munkaállomás, a változat és a mesterfok-kinézet `shop_allowed = false`; ezt a validátor kötelezővé teszi.
- **Teszt [J]:** fenntartási állapotváltás és fokozatváltás nem módosít `item_instance` sort, és nem mozgat tárgyat; a szunnyadás
  csak a házon belül mozgat (elhelyezve → bútorraktár), a tárgyak száma és tulajdonosa változatlan.

#### 9.4.4 A D-040 védelme: a fiók egyetlen háza a kulcs

**[D] Fiókonként egy ház van, és a ház termelése ehhez az egy házhoz kötődik, ezért a D-040 („a fizetős karakterhely semmilyen
gazdasági vagy fejlődési előnyt nem biztosíthat”) külön fiókszintű plafon nélkül is teljesül.** Több karakterrel ugyanannyi ház,
kert, termelőmodul, munkaállomás, párhuzamos házi munka, bútorraktár és fejlett műhely (≤ 3) jár; általános plusz tárhelyet a ház
nem ad (T7 4.7). A `house_yield` heti kerete (9.2.1) házanként, tehát fiókonként él. Ez a gazdasági balansz része (T7 4.6,
QA-szimuláció), nem a D-040 kiegészítése; a T7 4.6 ugyanígy írja.

Hogy ez **így is maradjon**, a technikai feltételek [J]:

| # | Feltétel | Ellenőrzés |
|---|---|---|
| 1 | Minden házi termelés, kert és párhuzamos munka kulcsa a `house_id` (= fiók + realm), soha nem a `character_id` | `UNIQUE (realm_id, account_id)` a `house`-on; a `craft_job` állomásonkénti kényszere; kódáttekintés |
| 2 | A városi pad **ne nyisson karakterenként párhuzamos, offline futó munkát**. Ha a gyártás időigényes (9.4.1 [NY]), a városi időzített munka is fiókhoz kötött legyen (fiókonként egy aktív városi munka), vagy csak jelenlétben fusson | DB: `UNIQUE (realm_id, account_id) WHERE station_kind = 'city' AND collected_at IS NULL` |
| 3 | A vendégként, más házában indított munka a vendég fiókját terheli (2. pont szerint), és nem ad neki saját házi termelőhelyet | a `craft_job.account_id` a munkát indító fiók |
| 4 | A céhház termelése céhenként számít, nem tagonként; az alt-karakterek belépése nem növeli | 9.5 |
| 5 | A Vándorkamra fiókonként jár, nem karakterenként | a `house` egyediségi kényszere |
| 6 | ~~Ha a CD elfogadja a lakótársat (T7 2.5, 10/3.), a közös ház egy termelőhely marad, és a két fiók mesterfokaiból is legfeljebb 3 fejlett műhely áll~~ **Elvetve (D-045):** nincs lakótárs (D-045 szerint frissítve, 2026-11-30) | – |

### 9.5 Céhház (`guild_hall`)

**[D] Különálló rendszer.** Saját entitás, instance-fajta, jogosultság és gazdaság; a kód egy részét közösen használja a házzal.

| Mező | Megjegyzés |
|---|---|
| `id`, `realm_id`, `guild_id` (Nakama-csoport), `tier_id`, `name`, `crest`, `rank_permissions` (JSONB: rang → jog, T7 7.), `upkeep_paid_until`, `layout_version`, `card_version` | `UNIQUE (realm_id, guild_id)`; a fokozatok (Céhterem → Céhház → Céhudvar, T7 7.) külön adatfájlban (`guild_hall_tiers.json`). Külön tábla, ezért **nem számít bele** a fiókonkénti egy házba (T7 7.) |
| `guild_hall_invite`: `guild_hall_id`, `grantee_kind` (`account`/`guild`), `grantee_id`, `role` (`visitor`/`guest_master`/`ally`), `issued_by_character`, `expires_at` | a T7 7. vendégszintjei (látogató, vendégmester, szövetséges), **időkorlátos** meghívóval; a kiadás és a használat a céh naplójába kerül (append-only) |

| Közös a házzal [J] | Nem közös |
|---|---|
| `LayoutModel` (szabályok, foglaltsági rács, inverz műveletek), `LayoutCodec`, a szerkesztési protokoll (9.3.2), `FurnitureDef`, a `layout_level`/`layout_placement`/`layout_revision` táblák (`container_kind`), a `WorkstationModel` és a `CraftingService`, az instance-életciklus és a bérlet, a homlokzat-kártya formátuma, a sablonformátum (`container_kind`-dal elválasztva) | **Tulajdon:** a betett tárgy `owner_kind = guild_hall`, `contributed_by_account` naplóval; karakterhez kötött tárgy nem tehető be; levétel ranggal, a céhbankba; a céh megszűnésekor postán vissza a betevőknek (T7 7.). **Jogosultság:** rangmátrix, nem fiók. **Párhuzamos szerkesztés:** több szerkesztő, **szintenkénti szerkesztési zár** [J], mentés a 9.3.2 szerint. **Gazdaság:** a T2 +3-as céh-bónusza a céhház-kontextus tulajdonsága, saját paritás-kivétellel és teszttel; fenntartás a céhbankból (ledger). **Méretek:** 2 000 elem, 80 látogató. **Kapuk:** Céhsor-kapu Mécsváron és Révhazán, néző szerinti homlokzat-helyekkel; a saját céh homlokzata mindig látszik (T7 7.); a Céhterem bejárata a Céhszövetség-csarnokban. **Közös műhely:** minden állomás mutatja, ki dolgozott rajta utoljára (a `craft_job` utolsó sora, csak a karakternév). **Trófeaterem:** a tagok ereklyéinek kiállítása: a házban a D-045 szerint csak a szellemváltozat; a céhházra ugyanez a minta (9.2.6), **[D · D-046]** (D-046 szerint frissítve, 2026-11-30) |

### 9.6 Asset- és Godot-oldal

#### 9.6.1 Bútordefiníció: a B+ prop-rendszer kiterjesztése [J]

A meglévő `PropDef` / `PropLibrary` / `PropPlacer` / `WorldProps` (ARCHITECTURE 9.6, `docs/specs/M1_SCALE_BPLUS.md` 2.) marad az
alap. A bútor egy `FurnitureDef`, amely egy `PropDef`-et **tartalmaz** (kompozíció), és az új mezőket olvassa. Két fájl:

| Fájl | Gazda | Tartalom |
|---|---|---|
| `game/assets/props/<id>/<id>.json` | Art Director | **ahogy kinéz:** a meglévő mezők (`variants`, `size`, `pivot`, `footprint`, `collision.rect`, `frames`, `fps`, `shadow`, `anchor`) + az új mezők lent |
| `game/data/housing/furniture.json` | World Designer (séma: LP) | **ami a játékban:** `id`, `category`, `layer`, `interaction`, `source`, `shop_allowed`, `workstation` hivatkozás, a tárgy `template_id`-je |

Új mezők a prop-JSON-ban:

```json
{"id": "forge_small", "size": [64, 96], "pivot": [32, 92], "footprint": [2, 1],
 "dirs": {"down": "forge_small_down.png", "right": "forge_small_right.png",
          "left": {"mirror_of": "right"}, "up": "forge_small_up.png"},
 "flip_allowed": true,
 "sockets": [{"at": [-12, -40], "accepts": "small"}],
 "wall_mount": null,
 "states": {"idle":    {"sheet": "forge_small_idle.png",    "frames": 4, "fps": 4, "loop": true},
            "working": {"sheet": "forge_small_working.png", "frames": 8, "fps": 10, "loop": true},
            "done":    {"sheet": "forge_small_done.png",    "frames": 6, "fps": 8, "loop": true,
                        "intro": {"sheet": "forge_small_done_in.png", "frames": 4, "fps": 10}},
            "cold":    {"sheet": "forge_small_cold.png",    "frames": 1}},
 "light": {"sprite": "forge_small_glow.png", "offset": [0, -30], "states": ["working", "done"],
           "flicker": {"frames": 4, "fps": 6}},
 "paint_channels": ["wood_a", "metal_a"]}
```

- **Irányok:** a forgatás 4 **előre rajzolt** irány (a PixelLab irányos objektum-eszközéből 4 irányt használunk; az eszközt az AD
  választja, T7 5.7 [E]), a tükrözés `flip_h`. A lenyomat 90°-onként forog. Szabad szögű forgatás nincs (A-004). A „forgatás”
  ilyen értelmezését a CD-nek meg kell erősítenie (T7 10/9.).
- **Finom eltolás:** a pivot = a lenyomat-blokk alsó közepe (`anchor`) + `(off_x, off_y)` egész pixel. Az ütköző az eltolással
  mozog, de a saját cellákra vágódik.
- **Validátor [J]:** minden állapot-sheet azonos kockaméretű és azonos pivotú (állapotváltáskor nincs ugrás); a méret 16
  többszöröse; az irányok lenyomata egyezik; a `mirror_of` létező irány; a `light.states` létező állapotok.

#### 9.6.2 Rajzolási sorrend (y-sort)

| Réteg (`SOCIAL_HOUSING.md` 5.2) | Godot-csomópont | Rendezés |
|---|---|---|
| 1 Padló, 2 Fal (felülete) | `TileMapLayer` (Ground, Walls), batchelve | rács |
| 3 Padlódísz | `FloorProps` alatt (mint a mai talajárnyék) | mindig a karakterek alatt |
| 4 Bútor, 8 Kültéri | `Entities/Props` (y-sort, a karakterekkel közösen, mint a `Location`-ben) | pivot y |
| 5 Felület | a hordozó bútor gyereke, relatív `z_index +1` | a hordozóval együtt |
| 6 Fali | `Entities/Props`, a pivot a **fal tövén** | a fal előtt álló karakter elé kerül |
| 7 Mennyezeti | külön csomópont az `Entities` felett | ha a játékos talppontja alatta van, félig átlátszó lesz |

A hátsó fal teljes magasságú, az elülső és az oldalsó fal alacsony szegély (cutaway, `SOCIAL_HOUSING.md` 5.2); ez az Art Director
és a Lead Programmer közös feladata a mintacsomagban.

#### 9.6.3 Munkaállomás-animációk

- Négy állapot = négy sheet (9.6.1). Tétlen → dolgozik: azonnali váltás a 0. kockán; kész: egyszeri `intro`, utána hurok; hideg:
  **előre rajzolt, palettás** statikus kép (nem shaderes szürkítés, hogy a paletta megmaradjon).
- A szerver csak az állapotot és a kezdő időt küldi (9.2.5); a kliens a meglévő `looping_sprite.gd` mintájára animál.
- Részecske és szikra: **előre rajzolt effekt-sprite** (determinisztikus, pixel-perfect). `CPUParticles2D` csak akkor, ha a 9.7
  szerint egész pixelre igazítva is jól néz ki.
- A karakter munka-animációja (5 mozdulat, oldalnézet) a paper doll része (`ART_AUDIO.md` 3.5), nem a bútoré.

#### 9.6.4 Festés, fény és napszak (Compatibility renderer, 640×360)

| Elem | Javaslat [J] | Tartalék / mérendő |
|---|---|---|
| Festés | **Betöltéskori palettacsere gyorsítótárral:** a sprite fenntartott rámpáit (`paint_channels`) a választott palettarámpára cseréljük `Image`-szinten, és a textúrát `(def, változat, festés)` kulccsal tároljuk. Determinisztikus, a paletta (D-016) nem sérül, és nem bontja a batchelést, mert nincs külön anyag | az `ART_AUDIO.md` 3.5 index-paletta shadere (a paper dollhoz úgyis elkészül), a festékindex a `modulate` színcsatornában, hogy a batchelés megmaradjon. A 9.7 mérése dönt |
| Padló- és falfestés | ugyanez a TileSet-atlaszra, szintenként egyszer | – |
| Napszak | szintenként egy `CanvasModulate` a `house_tiers.json` / ambient preset színével (reggel, délután, este, éjjel); a házban a realm órája szerint, a szerkesztőben előnézettel | – |
| Fény | **Előre rajzolt, ditherelt, palettás fényfolt-sprite** additív keveréssel (`CanvasItemMaterial`, `BLEND_MODE_ADD`), egész pixelen, a pislákolás kockaanimáció | `PointLight2D` pixeles textúrával, ha a 9.7 szerint a Compatibility rendererben 16 egyszerre látható fény belefér a keretbe |
| Ablak | napszak szerinti fénycsík-sprite; éjjel az ablakfény a homlokzat-kártyára is kikerül (9.1.5) | – |

**Megjegyzés az Art Directornak:** a `CanvasModulate` és az additív fény a képernyőn a palettán kívüli színeket is előállít. A
D-016 az assetekre vonatkozik, de az Art Bible-ben rögzíteni kell, hogy ez elfogadott-e (átadás).

### 9.7 A mintacsomag technikai validálása

#### 9.7.1 Mit mérünk a Godotban (a 30–40 bútoros mintacsomagon [D])

| # | Mérés | Eszköz | Elfogadási feltétel [J] |
|---|---|---|---|
| V1 | Import | a javasolt `tools/art/pixellab_import.py` (`ART_AUDIO.md` 1.1 G3), Godot-import (nearest, mipmap nélkül) | újrafuttatáskor bájtra azonos kimenet; 0 importhiba |
| V2 | Asset-szabályok | `tools/art/validate_assets.py` (paletta, bináris alfa, 16 többszörös) + a 9.6.1 új séma-ellenőrzései | **0 hiba** mind a 30–40 elemen |
| V3 | Metrika | a `tools/qa/sprite_metrics.py` ma csak karakterre mér; a QA bővítse prop-módra: pivot a legalsó fedett soron ±1 px, állapotok közötti bbox-ugrás ≤ 1 px | 0 kemény hiba |
| V4 | Y-sort | jelenetteszt a `test_props_scene.gd` mintájára, minden bútorra: karakter a pivot felett mögötte, alatta előtte; fali elem a fal előtt álló karakter mögött; felület a hordozó fölött; mennyezet átlátszik | 100% zöld |
| V5 | Rács + eltolás + irány + tükrözés | `LayoutModel` unit tesztek; minden def `{−16, 0, +16}` eltolással, 4 iránnyal és tükrözve; az ütköző a saját cellákon belül; egész pixeles pozíció | 100% zöld; képernyőkép 2× és 3× skálán pixel-perfect (`screenshot_check`) |
| V6 | 4 állapot | mind a 8 munkaállomás `idle`/`working`/`done`/`cold` sheettel; a 9.4.1 állapotgépe injektált órával (`completes_at` előtt, után, offline; elhanyagolt ház nyitott munkával és anélkül) | mind a 32 állapot megvan; az állapotgép-tesztek zöldek; a hideg és a tétlen 640×360-on, 1× nagyításban megkülönböztethető (T7 P-5) |
| V7 | Festés, fény, napszak | 3 festés × 4 napszak képernyőképe; a fények száma szerinti képidő | a review-lapon a CD és az AD elfogadja; a fény nem bontja a pixelrácsot |
| V8 | Teljesítmény egy teljes házzal | szintetikus Udvarház-méretű szint 1 000 elhelyezéssel (a mintacsomag ismételve), 16 látható fény, 8 dolgozó állomás; kliens 1280×720 és 1920×1080, Compatibility renderer | kliens: képidő p99 ≤ 16,6 ms a referenciagépen [NY: a referenciagép, pl. integrált GPU-s laptop]; draw call-szám rögzítve (alapérték); betöltés ≤ 250 ms (kliens) |
| V9 | Szerveroldal (headless) | ugyanaz a ház headless módban; elrendezés-kódolás | felépítés ≤ 100 ms; ≤ 5 MB RAM / ház; bináris elrendezés ≤ 14 KB |
| V10 | Kert | egy kert 3–4 növekedési fázissal, időbélyegből számolva | a fázis a betöltéskor helyes (offline növekedés) |

**Kapcsolat a T7 5.8 elfogadási feltételeivel:** a T7 P-11 a fenti V1–V10-re hivatkozik. A technikai P-feltételek forrása: P-1 → V1–V3,
P-3 → V5, P-5 → V6, P-6 (Vándorkamra-próba: 8 kompakt alapállomás + ágy, láda, asztal egy 7×6-os szobában) → a `LayoutModel`
elérhetőség-ellenőrzése (9.3.5/7.) a mintacsomag lenyomat-adatain, P-7 → V4, P-8 → V7, P-10 → V10. A T7 5.8 7. lépésének
homlokzat-mockja (negyedkapu) a 9.1.5 homlokzat-helyeit használja: ugyanaz az asset az udvarban és a világban.

A mérés eredménye a `docs/qa/reports/` alá kerül (QA), a döntés a CD-é.

#### 9.7.2 Szűk technikai prototípus (terv, **most nem építjük meg**, külön CD-jóváhagyás kell) [J]

| | Tartalom |
|---|---|
| Hatókör | **Egy szoba** (7×6 cella, Vándorkamra), **6–8 bútor** (a mintacsomag első darabjai vagy a `placeholder_prop_painter.gd` helykitöltői), **egy munkaállomás** (pl. kovácstűz) a 4 állapottal, egy fényforrás, 2 napszak-preset, egy festhető bútor |
| Szerkesztő | `place`/`move`/`rotate`/`flip`/`remove`, 50 lépéses visszavonás, vázlat + mentés **„helyi szerver” módban** (7.1/2. lépés: memóriabeli transzport, mentés JSON-fájlba) |
| Kód | `LayoutModel`, `LayoutCodec`, `FurnitureDef`, `WorkstationModel` (tiszta osztályok), vékony `HouseRoom` jelenet a meglévő `WorldProps` mintájára; **új autoload nincs** |
| Tesztek | `LayoutModel` (ütközés, réteg, elérhetőség, inverz műveletek, keret), kodek oda-vissza, állapotgép injektált órával, y-sort jelenet, teljesítményjelenet (V8, V9) |
| Kívül marad | Nakama, adatbázis, látogatás, sablonmegosztás, kert, céhház, homlokzat-kártya, több szint, falszerkesztés |
| Becslés | 3–5 agent-feladat + egy QA-kör; a mintacsomag (Art Director) után vagy azzal párhuzamosan, helykitöltő grafikával |
| Kilépési feltétel | V2, V4–V6, V8 és V9 teljesül a prototípus szobáján és a szintetikus teljes házon |

### 9.8 Konzisztencia-ellenőrzés (a Lead Programmer szemszögéből)

**Core architektúra (A-xxx):** a fenti terv **egyik rögzített döntést sem módosítja**, ezért nincs CD-jóváhagyást igénylő
A-módosítás. Részletesen:

| Döntés | Viszony a ház tervéhez |
|---|---|
| A-010 (headless zónaszerver, 60/20 Hz, saját ENet-protokoll) | ✅ A ház az instance-hoston fut, ugyanazzal a szimulációval. Az elrendezés megbízható eseményként megy, nem snapshotként; a homlokzat-kártya Nakama-RPC. Ez az érdekeltségi szűrés (2.1) bővítése, nem a hálózati modell változása |
| A-011 (Nakama + Postgres, csak a modul ír, Unique-kényszer, ledger, `tx_id`) | ✅ A szerkesztés mentése, a munka indítása és az átvétel a modul tranzakciója `tx_id`-vel; a fenntartás ledger-tétel; a `unique_item` érintetlen (a szellemváltozat kiállítása csak hivatkozik rá, a tárgyat nem mozgatja, 9.2.6; D-045 szerint frissítve, 2026-11-30) |
| A-012 (GDScript zónaszerver, TS-modul, kritikus gazdaság Postgresben) | ✅ A munka indítása és a hozamkeret Postgres-függvény vagy -kényszer; a `LayoutModel` GDScript |
| A-013 (Hetzner, `server/`, nincs új addon) | ✅ Új addon nincs; az új táblák a `server/migrations/`-be kerülnek, **élesítésük CD-jóváhagyás** (AGENT_RULES 3) |
| A-014 (asztali elsődleges, web csak playtest) | ✅ A szerkesztő egérre készül; a webes playtestben is működik |
| A-015 (telegraph-szabály) | ➖ Nem érinti: a házban nincs harc [J] |
| A-004, A-008, A-009 | ✅ Egész pixeles eltolás, előre rajzolt irányok, nincs szabad szögű forgatás; 640×360; a fény és a festés Compatibility-kompatibilis technikával (9.6.4) |
| A-005 | ✅ Bútor, állomás, fokozat, kert és kapu adatfájlban (`game/data/housing/`, `locations.json`) |

**A TECH_ARCHITECTURE többi része:** a 3.5 és a 4.2 régi „ház / céhház a `house` táblában, `owner_kind` (karakter/céh)” sora
ellentmondott a D-044-nek (a céhház külön rendszer, a ház a fióké). Ebben a változatban **javítva** (3.5, 4.2 → 9.).

**`SOCIAL_HOUSING.md` (World Designer; nem módosítottam).** Az első táblázat a T7 2. változatával szemben talált eltérések
állapota. A 3. változat (`70cb422`) mind a tízet feloldotta; a második táblázat a 3. változattal végzett új összevetés.

| # | Hol (2. változat) | Mi volt | Állapot |
|---|---|---|---|
| 1 | 0., 2.1–2.3, 5.8 | „E-C” közös utca, negyed-példány, telek | **feloldva (70cb422):** T7 2.1–2.3, 2.6; kapu + néző szerinti homlokzat-hely (9.1.4–9.1.5) |
| 2 | 5.8 „Mentés” | „minden művelet tranzakció” kontra kliensoldali vázlat | **feloldva (70cb422):** T7 5.6 – szerveroldali vázlat, egytranzakciós mentés (9.3.2) |
| 3 | 2.4, 5.8 JSON | a ház kulcsa | **feloldva (70cb422):** T7 2.5, 5.9 – `UNIQUE (realm_id, account_id)`; a realm a kulcs része: **[D] D-045** (D-045 szerint frissítve, 2026-11-30) |
| 4 | 4.4 | külön fiókszintű termelési plafon | **feloldva (70cb422):** T7 4.6 – házanként, a D-040 a fiók egy házával teljesül (9.4.4) |
| 5 | 4.1, 3.1 | 1 átalakítható munkapad a Vándorkamrában | **feloldva (70cb422):** T7 4.1, 4.3 – 8 kompakt alapállomás; `workstation_slots` ≥ 8 (9.2.7) |
| 6 | 4.3 | a fejlett műhely a belépett karakteré | **feloldva (70cb422):** T7 4.4 – a fiók mesterfokai, ≤ 3, műhelygazdával (9.4.3) |
| 7 | 3.4 | elhanyagolt házban szünetel a szerszámzat-bónusz | **feloldva (70cb422):** T7 3.4 – ugyanannyi, mert a szerszámzaté; a CD döntése nyitott (T7 10/6.) |
| 8 | 6. | Unique-kiállítás | **feloldva (70cb422):** T7 6., 10/11. – csak bővítési pont (9.2.6). **Eldöntve: D-045** – a szellemváltozat kiállítható, a tárgy nem mozdul (D-045 szerint frissítve, 2026-11-30) |
| 9 | 5.1 | ±16 px mint döntés | **feloldva (70cb422):** T7 5.1 – adat, alapérték ±16 (9.2.7) |
| 10 | 2.4, 6. | alt karakterek felfedése a trófeákkal | **feloldva (70cb422):** T7 2.5, 6. – kijelölt karakterek; technikailag `showcase_character_ids` és nézőfüggő szűrés (9.1.3, 9.2.5) |

**Összevetés a 3. változattal (a T7 9. és 11. pontjának átadásai is):**

| # | T7 | Mi | Állapot / LP-javaslat |
|---|---|---|---|
| 11 | 3.4, 4.3, 9/12. | Elhanyagolt vagy alvó házban az állomás nem mindig „hideg”: nyitott munkánál „dolgozik” vagy „kész”, hideg csak tétlenül | **Ebben a változatban átvéve** (9.4.1). Egyetértek: a hideg csak látvány, és a gyártás kódútja nem függ a fenntartási állapottól |
| 12 | 2.5, 6., 11. | „Kijelölt karakterek” lista a képviselő karakter mellett | **Átvéve:** `house.showcase_character_ids` (9.2.1), nézőfüggő szűrés (9.2.5) |
| 13 | 2.2, 11. | A homlokzat-helyek kiválasztási sorrendje | **Átvéve:** saját → barátok/céh → Házak tablója → véletlen nyitott (9.1.5); hozzá a `house_lantern` tábla (9.2.1) |
| 14 | 5.3, 11. | A fal és a padló felületadat, anyagfogyasztás nélkül; a festés festéket fogyaszt | **Átvéve** (9.2.1 `layout_level`) |
| 15 | 3.1, 3.4, 5.1, 11. | `house_tiers.json` adatai | **Átvéve** [J] (9.2.7) |
| 16 | 2.1, 2.2 | Az udvar az instance része, a homlokzat ott áll; a kilépés a belépés helyére visz; kapufajták | **Átvéve** (9.1.1, 9.1.4: `yard` szint, `gates.kind`) |
| 17 | 2.4 | Céh-jogosultság a fiók kiválasztott karaktereinek céhére | **Átvéve:** `permissions.guild_scope` (9.1.3) |
| 18 | 3.4 | Alvó ház: vendég nem léphet be; a ház sosem rosszabb a Vándorkamránál; elhanyagoltban nincs bővítés | **Átvéve** (9.1.3, 9.2.2) |
| 19 | 4.4 | Mesterségenként egy fejlett műhely, műhelygazda, szunnyadás a pecsét áthelyezésekor | **Átvéve** (9.4.3: `workshop_hosts`, `workshop_snapshot`). A szunnyadás tárgyat mozgat a házon belül (bútorraktárba); ezért a 9.2.2 tesztszabálya pontosítva |
| 20 | 4.7 | A ház a fiók bankját és a karakter bankját éri el, plusz bútorraktár; általános plusz tárhely nincs | **Átvéve:** `slot = furniture_store`, csak bútor-sablon (9.2.2) |
| 21 | 5.6 | Szoba- és ház-sablon; házanként 5 mentett elrendezés | **Átvéve:** `layout_template.scope`, `visibility = 'saved'` (9.2.1, 9.3.4) |
| 22 | 7. | Céhház-vendégszintek időkorlátos meghívóval és naplóval; a saját céh homlokzata mindig látszik | **Átvéve:** `guild_hall_invite` (9.5) |
| 23 | 2.5, 10/3. | ~~Új eltérés – lakótárs: két fiók egy házban, a lakótárs saját háza „alvó”~~ | **Elvetve (D-045):** nincs lakótárs, ezért a `UNIQUE (realm_id, account_id)` kulcs a `house`-on változatlanul tartható; a `house_owner` tábla, a „fiókonként egy aktív lakhely” értelmezés és a `parked` állapot tárgytalan (D-045 szerint frissítve, 2026-11-30) |
| 24 | 9/14., 4.2 | Időigényes-e a gyártás | **[NY], marad** (T2/WD). A 9.4.4/2. feltétel a városi padra ettől függ |
| 25 | 9/13. | A `UI_UX.md` házszerkesztő-hivatkozásai a régi E-C szövegre mutatnak | **feloldva (`1b9f42c`):** a `UI_UX.md` 4. a T7 3. változatához és a TECH 9-hez igazítva |

**Más dokumentumok:** a `CHARACTER.md` 7.2 sora „fiók, realmenként 1 (D-044, D-045)” (D-045 szerint frissítve, 2026-11-30); az `ITEMS_ECONOMY.md`
4.5 a műhelybónuszt [J]-ként jelöli, a CD döntéséig (T7 10/6.) nyitott; az `ITEMS_ECONOMY.md` 6.6 „öszvér” ellenszere a fiókházzal
teljesül, mert a ház általános plusz tárhelyet nem ad (T7 4.7).

### 9.9 Döntésre vár (CD) – technikai kérdések

| # | Kérdés | Javaslat (LP) |
|---|---|---|
| 1 | ~~**A ház egyediségi kulcsa:** fiókonként egy (`account_id`), vagy fiókonként és realmenként egy (`realm_id, account_id`)? (= T7 10/2.)~~ | **Eldöntve: D-045** – realmenként (szerverenként) egy: `UNIQUE (realm_id, account_id)`. Lakótárs nincs, ezért a „fiókonként egy aktív lakhely” változat elvetve (9.8/23.) (D-045 szerint frissítve, 2026-11-30) |
| 2 | **Kié a név és a címer a homlokzaton?** | A **ház neve és címere a fiók házáé** (a tulajdonos adja meg). Mellette opcionálisan egy **kiválasztott képviselő karakter** neve és krónikajele látszik. A fiók többi karaktere soha nem jelenik meg nyilvánosan (alt-adatvédelem). Ha nincs képviselő, csak a ház neve látszik. A házon belül a vendég csak a **kijelölt karakterek** falait látja [J]; a T7 2.5 ugyanezt javasolja |
| 3 | **Szerkesztési modell:** szerveroldali vázlat egy tranzakciós mentéssel, a visszavonás kliensoldali inverz parancsokkal (9.3.2–9.3.3) – elfogadható-e, hogy a nem mentett vázlat kapcsolatbontáskor elvész? | **Igen** [J]; a mentett állapot és az utolsó 5 mentés mindig visszaállítható |
| 4 | **Homlokzat a külvilágban:** nézőfüggő homlokzat-helyek a kapuk körül, kártyaadattal (9.1.5), nem élő épület a zónában | **Elfogadás** [J], a World Designer kiválasztási sorrendjével (T7 2.2): saját ház → barátok és céhtársak → Házak tablója → véletlen nyitott ház; tartalékként csak negyedkapu és címerfal |
| 5 | **A szűk technikai prototípus (9.7.2)** jóváhagyása és ütemezése | A **mintacsomag (9.7.1) után** vagy azzal párhuzamosan, helykitöltő grafikával, „helyi szerver” módban, Nakama és adatbázis nélkül; 3–5 agent-feladat. A CD külön indítsa el |
