# Rendszer: mozgás

> **Tulajdonos:** Technical Writer (leírás). A rendszer gazdája a Lead Programmer. **Állapot:** M1, 2026-11-29.
> Technikai részletek (osztályok, API): `docs/ARCHITECTURE.md` 7., 9.1–9.3.

## Hogyan működik (játékos szemmel)

- **Négy irány, átló nélkül** (D-008; ez az M1-kód állapota – a végleges cél a 8 irányú mozgás és karakter, D-036). Ha két irány egyszerre van lenyomva, a **legutóbb lenyomott** nyer; elengedésekor a korábbi, még
  lenyomott irány veszi át.
- **Sebesség: 120 px/s** (3,75 tile/s). 60 Hz-es fizikánál ez pontosan 2 px/tick, így a karakter egyenletes, egész pixeles lépésekkel
  halad. A QA javasolt tartománya 80–100 px/s; a 120 px/s megerősítése CD-döntés (GDD Q-007).
- **Nézési irány:** a mozgás iránya; álláskor megmarad. Támadás és sérülés alatt a karakter nem mozog és nem fordul.
- **Ütközés:** a karakternek csak a lába ütközik (14×8 px-es téglalap a talpponton), így a feje „belóghat” a fal vagy a fa elé – ez a
  top-down nézetben természetes hatás.
- **Animáció:** mozgás közben `walk_<irány>`, álláskor `idle_<irány>`.
- **Kamera:** a játékost követi, simítás nélkül, egész pixelre kerekítve (nincs remegés); a pálya szélén megáll.

## Billentyűk

| Akció | Billentyű |
|---|---|
| Mozgás | W A S D vagy nyilak |
| Támadás | J vagy bal egérgomb |
| Kitérés | K vagy Shift |
| Interakció (NPC) | E |

A kiosztás fizikai billentyűkód szerint működik (QWERTZ-n is ugyanott van). A Space szabad. A kiosztás CD-jóváhagyásra vár (GDD Q-006).

## Hangolás

| Érték | Fájl | Mező |
|---|---|---|
| Mozgási sebesség | `game/data/player.json` | `move_speed` (px/s) |
| Kitérés (táv, idő) | `game/data/player.json` | `dodge` – lásd [`combat.md`](combat.md) |

A fizika rögzítetten 60 tick/s. Ha a sebesség nem osztható 60-nal egész pixelre (pl. 96 px/s = 1,6 px/tick), a lépések 1 és 2 px között
váltakoznak, ami enyhe akadozásnak látszhat.

## Tesztek

Unit tesztek (irány, sebesség, ütközés) és az E2E-bot, amely a 4 valódi térképen ≈ 4300 ticken át mozog elakadás nélkül
(`docs/qa/reports/2026-11-29-m1-e2e.md` 8.).
