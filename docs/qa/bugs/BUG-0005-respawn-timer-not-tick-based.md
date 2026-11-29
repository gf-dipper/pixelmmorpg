# BUG-0005: Az újraéledés késleltetése képkocka-idő alapú, nem fizikai tick alapú (nem determinisztikus tickben)

- **Súlyosság:** S4 (a játékos számára nem látható; a determinisztikus szimuláció / későbbi hálózat és replay elvét sérti)
- **Állapot:** Lezárva (QA-ellenőrzés: 2026-11-29, TASK-M1-Q4)
- **Terület:** játékfolyam (`scripts/core/game_flow.gd`, `_on_player_died`)
- **Jelentette:** qa-engineer – 2026-11-29 (TASK-M1-Q3)
- **Commit, amelyen reprodukálva:** `d01f664`
- **Felelős:** lead-programmer

## Reprodukciós lépések
1. `bash tools/qa/run_e2e.sh` (a `with_death` futás x16 sebességgel), majd ugyanez `E2E_SPEED=32`-vel; vagy a
   `test_e2e_death_respawn.gd` valós idejű (x1) futása.
2. Hasonlítsd össze a halál és az újraéledés közötti fizikai tickek számát.

## Elvárt viselkedés
A `RESPAWN_DELAY` = 1,5 s mindig pontosan 90 fizikai tick (1/60 s), a képkockasebességtől függetlenül – mint a harc
minden más időzítése (A-006, `step(delta)`, tick-pontos fázisok).

## Tényleges viselkedés
A késleltetés `get_tree().create_timer(respawn_delay, false)` – ez a *process* (képkocka) időt számolja, nem a fizikai tickeket.
Mért értékek: x1 → 89–90 tick, x16 → 87 és 89 tick (két egymás utáni futás), x32 → 83 tick. Minden más esemény a végigjátszásban tick-azonos minden
sebességen (`test_playthrough_is_deterministic`, `run_e2e.sh` determinizmus-ellenőrzés); a halál utáni rész az egyetlen,
ami a képkocka-ütemezéstől függ. 60 FPS körül ± 1–2 tick; alacsony FPS-nél (pl. 20 FPS, több fizikai lépés képkockánként)
akár ± 3 tick.

## Automatizált reprodukció
`tools/qa/run_e2e.sh` kimenete: `RESPAWN delays (ticks): [89]` (x16); `run_playthrough.gd -- --speed=32 --die-in=mycelium_sanctum`
→ `[83]`. A `test_e2e_death_respawn.gd` emiatt 88–93 tick tűréssel ellenőriz.

## Javítási javaslat (opcionális, a QA nem alkalmazza)
```diff
-	get_tree().create_timer(respawn_delay, false).timeout.connect(respawn_in_town)
+	# Physics-tick timer: deterministic (A-006), independent of the frame rate.
+	get_tree().create_timer(respawn_delay, false, true).timeout.connect(respawn_in_town)
```
(`SceneTree.create_timer(time_sec, process_always, process_in_physics, ignore_time_scale)`), vagy egy tick-számláló a
`GameFlow._physics_process`-ben. Ugyanez érdemes a győzelmi felirat időzítőjére is (ott nem kritikus).

## Javítás (a felelős tölti ki)
- Commit: e8ddb98 (lead-programmer, TASK-M1-P5, 2026-11-29)
- Javítás: Az újraéledés késleltetése a `GameFlow._physics_process`-ben összegzett fizikai `delta` (szimulációs idő) alapján fut; a halál tickje nem számít, így 1,5 s mindig 90 tick. A győzelmi felirat 6 s-a ugyanígy; a `GameFlow` már nem használ `create_timer`-t.
- Regressziós teszt: `game/tests/unit/test_bugfix_0005_respawn_ticks.gd` (pontosan 90 tick x1 és x8 sebességen; a győzelmi felirat 360 tick után tűnik el). A QA mérései: `test_e2e_death_respawn.gd` DTH-001 = 90 tick, `run_e2e.sh` (x16) és `run_playthrough.gd --speed=32 --die-in=mycelium_sanctum` → `RESPAWN delays (ticks): [90]`.
- QA-ellenőrzés: **átment** – qa-engineer, 2026-11-29 (TASK-M1-Q4), munkaág `4796b00` (javítás: `9d59589`).
  - `godot --headless --path game -s res://tests/e2e/run_playthrough.gd -- --speed=N --die-in=mycelium_sanctum`
    N = 4, 32, 64 → mindháromszor `RESPAWN delays (ticks): [90]` és azonos `TOTAL … ticks=8282` (a javítás előtt x32-n 83–84
    tick volt); `bash tools/qa/run_e2e.sh` (x16, 2×) → `[90]`, a szkript ezt most már kötelezően ellenőrzi.
  - `godot --headless --path game -s res://tests/e2e/run_one.gd -- res://tests/unit/test_bugfix_0005_respawn_ticks.gd` → `Tests: 4, failed: 0`.
  - A `test_e2e_death_respawn.gd` DTH-001 tűrése 88–93-ról **pontosan 90 tickre** szűkítve (`DTH-001: death -> respawn =
    90 ticks (1.500 s)` a CI-ben); a javítás előtti kódon ugyanez 89-cel elbukik (mutációs ellenőrzés). Az új
    `test_e2e_death_playthrough.gd` x32-n szintén pontosan `[90]`-et vár.
  - A teljes halálos végigjátszás tick-azonos x4/x16/x32/x64 sebességen (8282 tick) – a halál utáni szakasz már nem függ
    a képkocka-ütemezéstől.
