# Világ – kánon és tartalom

> **Tulajdonos:** World Designer. A „Rögzített döntések” (alapkánon) csak CD-jóváhagyással módosíthatók.
> **Utolsó frissítés:** 2026-11-29

## 1. Rögzített döntések (alapkánon)

| # | Döntés | Érték |
|---|---|---|
| W-001 | Zsáner | Fantasy |
| W-002 | Lépték | Hatalmas, felfedezhető univerzum, több kontinenssel és biommal |

A világ neve, kozmológiája, fő frakciói és kontinensei **még nincsenek eldöntve**. A World Designer javaslatot tesz, a CD dönt.

## 2. Felépítés

```
Univerzum
└── Kontinens
    └── Régió / biom
        ├── Település (város, falu)
        ├── Vadon (erdő, mező, hegy …)
        └── Dungeon / raid (instance)
```

Minden helyszín leírásának minimális tartalma: név, biom, hangulat (3 kulcsszó), szintsáv, fő lények, fontos NPC-k,
kapcsolatok (bejáratok, útvonalak), és egy vizuális brief az Art Directornak.

### 2.1 Világ-keret – Javaslat – CD-jóváhagyásra vár

> Ez **nem** rögzített kánon, és nem kerül be az 1. szakaszba, amíg a CD el nem fogadja. Az M1 helyszínei erre a keretre
> épülnek, de a keret lecserélhető úgy, hogy a pályák és az adatok szerkezete nem változik (csak a nevek és a szövegek).

- **Világ (munkanév):** *Aldmor*. **Régió:** *Mohaszél*, erdős határvidék Aldmor egyik kontinensének peremén (a kontinens neve nyitott).
- Aldmor alatt ősi, élő gombafonal-hálózat, a **micélium** húzódik. Elnyeli a holtakat és a fénytelen helyeket, és spórákból új lényeket formál.
- Az emberek a **fény** köré építik a településeiket. A régi lámpásőrzők tanítása szerint a láng visszatartja a spórákat, a falvak szent lángjai pedig a hozzájuk kötődő vándorokat a halálból is visszahívják. Ez a D-014 szerinti, büntetés nélküli újraéledés világon belüli magyarázata.
- Mohaszélen a falu ősei egykor lámpásjelekkel pecsételték le a régi kriptát. A pecsétek kihunytak, a micélium felébredt, és a mélyben megszületett a Spóraanya.
- A keret nyitva hagyja a nagyobb kozmológiát (istenek, frakciók, kontinensek). A „fény kontra micélium” ellentét egy régió helyi konfliktusa, nem a teljes világ alaptörvénye.

## 3. Vertical slice (M1) helyszínei

> **Javaslat – CD-jóváhagyásra vár:** a helyszínek nevei és leírásai. A pályatervek és az adatok munkaverzióként már használhatók.
> Részletes leírás, vizuális brief és ASCII pályaterv: `docs/world/<id>.md`. Adat: `game/data/world/locations.json`,
> térképek: `game/data/world/maps/<id>.txt`, közös jelmagyarázat: `game/data/world/legend.json`.

Útvonal: **Lámpásvölgy** `>` → `<` **Suttogó Rengeteg** `>` → `<` **Spórakripta** `>` → `<` **Micéliumszentély**, a győzelem után `W` → Lámpásvölgy.

| ID | Név | Típus | Méret (tile) | Hangulat (3 kulcsszó) | Cél a slice-ban | Állapot |
|---|---|---|---|---|---|---|
| `lantern_hollow` | Lámpásvölgy | Település, biztonságos zóna | 40×30 | meleg · békés · lámpásfényes | Kiindulópont, 3 NPC, újraéledési pont (Örökmécses) | Javaslat – CD-jóváhagyásra vár |
| `whispering_wilds` | Suttogó Rengeteg | Vadon (erdő) | 50×35 | zöld félhomály · nyugtalan · titokzatos | Alap harc: 8 spórás 4 csoportban | Javaslat – CD-jóváhagyásra vár |
| `spore_crypt` | Spórakripta | Dungeon (instance) | 40×30 | szűk · nyirkos · fojtogató | Szűk terek (2 tile széles folyosók), 8 spórás és 4 kriptaspórás (elit) | Javaslat – CD-jóváhagyásra vár |
| `mycelium_sanctum` | Micéliumszentély | Boss-terem (a dungeon vége) | 20×15 | baljós · lüktető · fenséges | 1 boss (Spóraanya), 2 támadási minta, győzelmi állapot | Javaslat – CD-jóváhagyásra vár |

Szintsáv: az M1-ben nincs szintrendszer, ezért a helyszíneknek nincs szintsávjuk.

**Méretrend (GDD D-017, B+):** a térképek lenyomatai a B+ méretrendhez igazodnak (`docs/specs/M1_SCALE_BPLUS.md` 3. pont).
A `H`/`D` blokk a ház teljes látható területe (B: 6–8 × 4–5 tile, a falu főépülete, a Gyűlésház C: 9×6), az ajtó az
alsó sorban. Az Örökmécses (`S`) 3×2. A magányos fák egymástól legalább 1 cellányira állnak, a sűrű `T` tömbök erdőfalak.
A kiemelt, C-méretű elemeket (öreg fák, kriptakapu) a `locations.json → props` mező jelöli. Részletek: `docs/world/<id>.md`.

## 4. Lények (bestiárium)

> A számértékek **javaslatok** (`creatures.json` → `"balance_status": "proposal"`). A QA balanszszimulációja után véglegesítjük őket.
> Feltételezett játékos-alapértékek: 100 HP, kb. 110 px/s, kb. 0,25 s-os sérthetetlenség kitéréskor (a végleges értékeket a Lead Programmer és a QA adja meg).

| ID | Név | Helyszín | Szerep | Állapot |
|---|---|---|---|---|
| `sporeling` | Spórás | Suttogó Rengeteg (és a Spórakripta) | Alap ellenség (`enemy`) | Javaslat – CD-jóváhagyásra vár (név) |
| `crypt_sporeling` | Kriptaspórás | Spórakripta | Erősebb változat ugyanabból a vázból (`elite`) | Javaslat – CD-jóváhagyásra vár (név) |
| `spore_mother` | Spóraanya | Micéliumszentély | Boss (`boss`) | Javaslat – CD-jóváhagyásra vár (név) |

### 4.1 Spórás (`sporeling`) – az „egyszerű ellenfél”
Térdig érő, sétáló gomba rozsdavörös, krémszín pöttyös kalappal. A spawnja körül járőrözik (64 px), 128 px-en belül
észreveszi és üldözi a játékost, 288 px után visszatér a helyére.
- **Javasolt értékek:** 30 HP · 55 px/s · 1,8 s támadási cooldown · 32 px támadási táv.
- **Öklelés (`melee_arc`):** 8 sebzés. **Telegraph 0,5 s:** lekuporodik, a kalapja felvillan. **Hitbox:** téglalap, 32×24 px, közvetlenül előtte (a nézési irányba forgatva). Ellenjáték: oldalra lépés vagy kitérés.
- Loot: nincs az M1-ben.

### 4.2 Kriptaspórás (`crypt_sporeling`) – elit
A spórás nagyobb, sötétebb változata zölden világító lemezekkel. Ugyanaz a csontváz és animációkészlet, kiegészítve egy roham-animációval.
- **Javasolt értékek:** 70 HP · 60 px/s · 2,2 s cooldown · 160 px aggro.
- **Öklelés (`melee_arc`):** 12 sebzés, 0,45 s telegraph, téglalap 36×26 px elöl.
- **Roham (`charge`):** 15 sebzés. **Telegraph 0,8 s:** beássa a gyökérlábait, a lemezei zölden felvillannak, porcsík jelzi az irányt. Rögzített irányban egyenesen 128 px-t ront előre (240 px/s), utána **1,0 s-ig kábult** (ütési ablak). Hitbox: 28×28 px a test körül. 64–160 px távolságból használja, falnak ütközve megáll.

### 4.3 Spóraanya (`spore_mother`) – boss
Hatalmas gombaanya gyökértömeggel és maszkszerű, sápadt arccal. Javasolt vászon: 128×128 px (4×4 tile), ehhez az Art Director és a CD megerősítése kell.
A szentélybe lépve ébred fel, és nem hagyja el az arénát. A halála után aktiválódik a győzelmi portál (`W`).
- **Javasolt értékek:** 450 HP · 35 px/s · 2,0 s szünet a támadások között.
- **Választási szabály:** ha a játékos 96 px-en belül van → Kalapcsapás, különben → Spóra-sortűz. Mindig a játékos felé fordul.

| Minta | Sebzés | Telegraph (windup) | Hitbox | Aktív / visszaállás | Olvashatóság és ellenjáték |
|---|---|---|---|---|---|
| **Kalapcsapás** (`slam_aoe`) | 25 | 1,0 s: felemelkedik, a talajon egy gyűrű középről kifelé kitöltődik | kör, r = 64 px a boss körül | 0,2 s / 1,2 s | A gyűrű pontosan a hitbox. Ki lehet sétálni belőle (1,0 s alatt kb. 110 px megtehető), vagy kitérni a becsapódás pillanatában. Az 1,2 s-os visszaállás a fő ütési ablak. |
| **Spóra-sortűz** (`projectile`) | 12 / lövedék | 0,7 s: a kalap felfúvódik, 3 izzó gömb jelenik meg a peremén | 3 lövedék, kör r = 6 px, 30°-os legyező, 120 px/s, 288 px hatótáv | – / 0,8 s | A kilövés pillanatában a játékos helyzetére céloz. Lassú, fényes gömbök: oldalra lépés a gömbök közé, kitérés, vagy fedezék a 4 oszlop mögött. |

Bővítési ötlet (nem része az M1-nek, külön döntést igényel): 50% HP alatt egy harmadik minta, egyenes vonalú gyökérkitörés (32×160 px-es sáv, 1,0 s-os repedés-telegraph).

## 5. NPC-k

> **Javaslat – CD-jóváhagyásra vár:** nevek és párbeszédek. Adat: `game/data/world/npcs.json` (a pozíció a `spawn_tile` mezőben, tile-koordinátában).

| ID | Név | Helyszín | Funkció | Állapot |
|---|---|---|---|---|
| `keeper_edra` | Edra, a mécsesőr | Lámpásvölgy, az Örökmécses mellett (22,14) | Az újraéledési pont őre: elmagyarázza a büntetés nélküli újraéledést (D-014) | Javaslat – CD-jóváhagyásra vár |
| `elder_halvard` | Halvard, a falu öregje | Lámpásvölgy, a tér délkeleti sarka (22,18) | Üdvözlő: bemutatja a falut, és a kripta felé irányítja a játékost (narratív cél) | Javaslat – CD-jóváhagyásra vár |
| `scout_liss` | Liss, a felderítő | Lámpásvölgy, a keleti kapu (36,13) | Harci tanácsadó: elmagyarázza a telegraphokat és a kitérést, mielőtt a játékos kilép az erdőbe | Javaslat – CD-jóváhagyásra vár |

Az NPC-k az M1-ben csak párbeszédet adnak (egymás után lejátszott sorok). Bolt, küldetés és jutalom nincs.

## 6. Küldetések és történetek

Az M1-ben nincs küldetésrendszer. A slice narratív kerete egyetlen, szóban elmondott cél.

| ID | Cím | Helyszín | Összefoglaló | Állapot |
|---|---|---|---|---|
| `story_spore_mother` | A kihunyt pecsétek | Lámpásvölgy → Micéliumszentély | Halvard elmondja, hogy a Rengeteg mélyén lévő kriptából jönnek a gombalények. A játékos végigjárja az erdőt és a kriptát, legyőzi a Spóraanyát, a szentély lámpásoltára (győzelmi portál) pedig visszaviszi a faluba. Csak narratív keret, rendszerszintű követés nincs. | Javaslat – CD-jóváhagyásra vár |

## 7. Rejtett felfedezések (titkos specializációk nyomai)

> Bizalmas tervezési információ: játékos felé nem kommunikáljuk.

| ID | Mit nyit meg | Hol vannak a nyomok | Állapot |
|---|---|---|---|
| `hidden_lampwarden` | Ötlet egy későbbi rejtett specializációra („lámpásőrző”, fényalapú képességek) | A Spórakripta falain lévő régi lámpásjel-reliefek (az M1-ben csak díszlet, interakció nincs) és Edra harmadik párbeszédsora | Ötlet. Az M3 (karakterfejlődés) előtt dolgozzuk ki, az M1-ben nincs mechanikája. |

## 8. Szójegyzék

| Fogalom | Jelentés |
|---|---|
| Aldmor | A világ javasolt munkaneve (Javaslat – CD-jóváhagyásra vár). |
| Mohaszél | Erdős határvidék Aldmoron, a vertical slice régiója (Javaslat – CD-jóváhagyásra vár). |
| Micélium | A föld alatti, élő gombafonal-hálózat, amely a holtakból és a sötétből spóralényeket formál. |
| Lámpásvölgy (`lantern_hollow`) | Kis falu Mohaszélen, a slice kiindulópontja és újraéledési helye. |
| Örökmécses | Lámpásvölgy szent lángja a falu terén, az újraéledési pont (térképjel: `S`, 3×2-es blokk; a kezdőpont, `P`, előtte van). |
| Gyűlésház | Lámpásvölgy főépülete a falu északnyugati részén, Halvard, a falu öregjének csarnoka (C-méretű, 9×6-os `H` blokk). Az M1-ben díszlet. |
| Lámpásőrzők | A fény őrzőinek régi rendje, a falvak szent lángjait gondozzák. Edra is közéjük tartozik. |
| Suttogó Rengeteg (`whispering_wilds`) | Öreg erdő Lámpásvölgytől keletre. A fák közötti suttogás a spórák nesze. |
| Spórakripta (`spore_crypt`) | A falu alapítóinak ősi kriptája az erdő északi részén, mára a micélium fészke. |
| Micéliumszentély (`mycelium_sanctum`) | A kripta legmélyebb terme, a Spóraanya arénája. |
| Lámpásjel | A falu ősei által a kripta lezárására használt, fényből „írt” pecsétjel. Mára kihunyt. |
| Kriptakapu (`crypt_gate`) | Boltíves kőkapu a Suttogó Rengeteg északi sziklafalában, a Spórakripta bejárata; a zárókövén kihunyt lámpásjel (C-méretű prop). |
| Öreg fa (`tree_old`) | A Suttogó Rengeteg néhány kiemelt, C-méretű, mohos óriásfája; tájékozódási pontok. |
| Spórás (`sporeling`) | Sétáló gombalény, a slice alap ellensége. |
| Kriptaspórás (`crypt_sporeling`) | A spórás nagyobb, rohamozó, elit változata a kriptában. |
| Spóraanya (`spore_mother`) | A kripta mélyén megszületett gombaanya, a slice bossa. |
| Telegraph | Egy támadás előtti, jól látható figyelmeztető jelzés (animáció, talajjelölés). A hossza a `windup`. |
| Győzelmi portál | A szentély lámpásoltára, amely a boss halála után felgyullad, és visszaviszi a játékost Lámpásvölgybe (térképjel: `W`). |
