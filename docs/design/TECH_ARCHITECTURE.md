# MMO technikai architektúra – tervdokumentum (T3)

> **Szerző:** Lead Programmer · **Dátum:** 2026-11-30 · **Állapot:** tervezési javaslat, **nem rögzített döntés**.
> Core architektúrát érint (P-003 hálózat, P-004 backend, a szerver nyelve, új külső függőség, mappaszerkezet), ezért minden
> pontja **CD-jóváhagyásra vár** (AGENT_RULES 3). A számok becslések, az M2-ben mérni kell őket.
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
- **Ház / céhház:** instance-ként (a pillér 5 részletei a T7-ben). A ház tartalma (bútor, tároló) adatbázisban, belépéskor töltődik.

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
| `item_instance` | `id` (UUID), `realm_id`, `template_id`, `owner_kind` (karakter/bank/ház/piac/céh), `owner_id`, `slot`, `qty`, `durability`, `rolls` (JSONB) | **minden** tárgy példány; mozgatás = egy UPDATE tranzakcióban |
| `unique_item` | `realm_id`, `template_id`, `item_id`, `first_owner`, `obtained_at` | `PRIMARY KEY (realm_id, template_id)` → **szerverenként egyszer, DB-garancia** |
| `ledger` | `id`, `realm_id`, `tx_id`, `account`/`character`, `currency`, `delta`, `reason`, `ts` | kettős könyvelés: tranzakciónként az összeg 0 (kivéve forrás/nyelő, `reason`-nel) |
| `market_order` | `id`, `realm_id`, `seller`, `item_id`, `price`, `state`, `expires_at` | vétel = egy tranzakció: tárgy mozgatása + ledger + order lezárása |
| `server_history` | `id`, `realm_id`, `kind`, `payload` (JSONB), `ts` | **csak hozzáfűzés** (append-only); „elsőként legyőzte…” `UNIQUE(realm_id, kind, subject)` |
| `house`, `house_item` | `id`, `owner_kind` (karakter/céh), `layout` (JSONB) | a T7 után pontosítjuk |
| `character_session` | `character_id`, `zone_id`, `epoch`, `heartbeat` | átjárás-bérlet (3.2) |
| céh, barát, chat | Nakama `groups`, `user_edge`, `message` | céhház a `house` táblában |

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
