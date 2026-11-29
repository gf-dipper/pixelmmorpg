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

## 3. Játéktervezési pillérek

1. **Szabad karakterfejlődés:** nincs előre kiválasztott kaszt. A karakter abból fejlődik, amit csinál.
2. **Hatalmas, felfedezhető fantasy univerzum:** a felfedezés önmagában is jutalom.
3. **Rejtett specializációk:** a játékosok által felfedezhető kasztok és specializációk, amelyeket a közösség térképez fel.
4. **Mély crafting- és mesterségrendszer:** a specializáció korlátozott, ezért a játékosok egymásra vannak utalva.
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
| Harc (alap) | Vertical slice (M1) | A harcmodellről CD-döntés kell (lásd 6. pont) |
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

## 6. Nyitott tervezési kérdések (CD-döntésre vár)

| # | Kérdés | Javaslat | Állapot |
|---|---|---|---|
| Q-001 | Harcmodell: valós idejű akció (irányított támadás, hitbox) vagy tab-target (célpontválasztás, cooldownok)? | A vertical slice-hoz valós idejű akció: jól illik a top-down pixel arthoz, és a hálózati modellt is korán próbára teszi. | Döntésre vár |
| Q-002 | Halálbüntetés mértéke | A prototípusban csak újraéledés a város pontján | Döntésre vár |
| Q-003 | Végleges cím | – | Nyitott |

## 7. Változásnapló

| Dátum | Változás | Döntött |
|---|---|---|
| 2026-11-29 | Az első verzió: alapkoncepció, pillérek, rögzített döntések | CD |
