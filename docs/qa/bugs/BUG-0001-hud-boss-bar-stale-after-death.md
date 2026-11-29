# BUG-0001: A boss HP-sávja beragad a boss-terem elhagyása / halál után, újabb harcnál SCRIPT ERROR és nem frissül

- **Súlyosság:** S2 (a boss-harc visszajelzése a halál → újrapróbálkozás körben – az M1 fő játékhurka – a futás végéig hibás; minden halál után ismétlődik)
- **Állapot:** Lezárva (QA-ellenőrzés: 2026-11-29, TASK-M1-Q4)
- **Terület:** HUD / játékfolyam (`scripts/ui/hud.gd`, `scripts/core/game_flow.gd`)
- **Jelentette:** qa-engineer – 2026-11-29 (TASK-M1-Q3)
- **Commit, amelyen reprodukálva:** `d01f664`
- **Felelős:** lead-programmer

## Reprodukciós lépések
1. Indítsd a játékot, menj el a Micéliumszentélybe, és lépj be az arénába (a boss felébred, alul megjelenik a „Spóraanya” HP-sávja).
2. Halj meg a bossnál (vagy menj ki a `<` kijáraton harc közben).
3. Az újraéledés után nézd meg a HUD-ot a Lámpásvölgyben.
4. Menj vissza a szentélybe, és lépj be újra az arénába. Üsd meg a bosst, majd győzd le.

## Elvárt viselkedés
- A városban (és bárhol a szentélyen kívül) nincs boss HP-sáv.
- Az újbóli belépéskor a sáv az új boss-példányhoz kötődik, a sebzéssel csökken, a boss halálakor eltűnik.
- Nincs `SCRIPT ERROR` a naplóban.

## Tényleges viselkedés
- A 3. lépésben a boss HP-sávja a városban is látszik (a régi boss utolsó értékével).
- A 4. lépésben az aréna-trigger `Hud.bind_boss()` hívása elszáll:
  ```
  SCRIPT ERROR: Invalid type in function '_disconnect' in base 'CanvasLayer (Hud)'. The Object-derived class of
  argument 1 (previously freed) is not a subclass of the expected argument class.
     at: Hud.bind_boss (res://scripts/ui/hud.gd:74)
     [1] _on_arena_entered (res://scripts/core/game_flow.gd:306)
     [2] _on_arena_body_entered (res://scripts/world/location.gd:315)
  ```
  A függvény a hibánál megszakad, ezért az új boss nincs bekötve: a sáv 450/450-en áll, miközben a boss 400/450, és
  a boss halála után sem tűnik el (a győzelem után a városban is látszik).
- Ok: a `Hud.boss` a már felszabadított boss-példányra mutat (a helyszínnel együtt `queue_free`-zve). A
  `_disconnect(target: Node, …)` típusos paramétere egy felszabadított objektumot kap, a GDScript ezt a hívás előtt
  elutasítja, így a függvényen belüli `is_instance_valid()` ellenőrzés le sem fut. A sávot a boss eltűnésekor semmi nem rejti el
  (csak a `died` jel).

Kimenet (`godot --headless --path game -s res://tests/repro/repro_bug_0001_hud_boss_rebind.gd`, exit 1):
```
ok    boss bar visible in the arena
ok    respawned in the town
FAIL  no boss bar in the town after dying to the boss
SCRIPT ERROR: Invalid type in function '_disconnect' in base 'CanvasLayer (Hud)'. ...
FAIL  boss bar follows the new boss (shown (450, 450), boss 400/450)
FAIL  boss bar hidden after the boss died
BUG-0001 REPRODUCED (3 problems)
```
A teljes végigjátszás szándékos halállal (`bash tools/qa/run_e2e.sh`, `with_death` futás) ugyanezt a `SCRIPT ERROR`-t naplózza.

## Automatizált reprodukció
`game/tests/repro/repro_bug_0001_hud_boss_rebind.gd` (SceneTree-szkript, a CI-runner nem futtatja, mert szándékosan
`SCRIPT ERROR`-t vált ki; a `tools/qa/run_e2e.sh` is lefuttatja). Javítás után: exit 0, „BUG-0001 FIXED”.
Regressziós teszt a javítás után: a `with_death` E2E-futás (`run_playthrough.gd --die-in=mycelium_sanctum`) áttehető a
CI-be (`test_e2e_playthrough.gd`), és a repro-szkript ellenőrzései unit tesztté alakíthatók.

## Javítási javaslat (opcionális, a QA nem alkalmazza)
```diff
--- a/game/scripts/ui/hud.gd
+++ b/game/scripts/ui/hud.gd
 func bind_boss(target: Node) -> void:
-	_disconnect(boss, _on_boss_health_changed)
-	if boss != null and is_instance_valid(boss) and boss.has_signal(&"died") and boss.is_connected(&"died", _on_boss_died):
-		boss.disconnect(&"died", _on_boss_died)
+	if is_instance_valid(boss):
+		_disconnect(boss, _on_boss_health_changed)
+		if boss.has_signal(&"died") and boss.is_connected(&"died", _on_boss_died):
+			boss.disconnect(&"died", _on_boss_died)
+		if boss.tree_exiting.is_connected(_on_boss_gone):
+			boss.tree_exiting.disconnect(_on_boss_gone)
 	boss = target
 	if boss == null:
 		boss_bar.visible = false
 		return
 	boss.connect(&"health_changed", _on_boss_health_changed)
+	boss.tree_exiting.connect(_on_boss_gone)
 ...
+## The bound boss left the tree (location unloaded: death, exit, portal): hide and forget it.
+func _on_boss_gone() -> void:
+	boss = null
+	boss_bar.visible = false
```
Opcionálisan a `GameFlow.change_location()` elején: `if hud != null and hud.has_method("bind_boss"): hud.call("bind_boss", null)`.
Hasonló minta a `bind_player()`-ben is van (`_disconnect(player, …)`); ott a Player tartós, ezért most nem hibás.

## Javítás (a felelős tölti ki)
- Commit: e8ddb98 (lead-programmer, TASK-M1-P5, 2026-11-29)
- Javítás: A `Hud` a régi bosst csak `is_instance_valid()` után érinti (`_unbind_boss()`), a boss `tree_exiting` jelére elrejti a sávot és elengedi a referenciát; a `GameFlow` helyszínváltáskor és a játékos halálakor `bind_boss(null)`-t hív. A `bind_player` is ellenőrzi a régi példányt.
- Regressziós teszt: `game/tests/unit/test_bugfix_0001_hud_boss.gd` (újrakötés felszabadított boss után, a sáv eltűnik, amikor a boss elhagyja a jelenetfát, `bind_player` ugyanígy, GameFlow: halálkor és helyszínváltáskor nincs sáv, újbóli belépéskor az új boss kötődik). A repro-szkript: exit 0, „BUG-0001 FIXED”; a `with_death` E2E-futás SCRIPT ERROR nélkül fut (x16 és x32).
- QA-ellenőrzés: **átment** – qa-engineer, 2026-11-29 (TASK-M1-Q4), munkaág `4796b00` (a javítás a munkaágon `9d59589`; tartalma
  azonos az `e8ddb98`-cal: `git diff e8ddb98 9d59589` üres).
  - `bash tools/qa/run_e2e.sh` (2×) → `repro_bug_0001_hud_boss_rebind.gd: exit 0 - BUG-0001 FIXED`; a `with_death` futás
    `E2E RESULT: PASS`, a naplóban 0 `SCRIPT ERROR` (`grep -c "SCRIPT ERROR"` minden naplóra 0).
  - `godot --headless --path game -s res://tests/e2e/run_one.gd -- res://tests/unit/test_bugfix_0001_hud_boss.gd` → `Tests: 4, failed: 0`.
  - Új CI-regresszió: `game/tests/unit/test_e2e_death_playthrough.gd` – a teljes halálos végigjátszás minden tickjében
    ellenőrzi, hogy a boss-sáv a szentélyen kívül és halál alatt rejtve van, látható állapotban az élő boss aktuális HP-ját
    mutatja, és az újraéledés utáni harcban csökken. → `PASS` (4,6 s). Mutációs ellenőrzés: a javítás előtti kódon
    (`0453f96`, a scratchpadba kicsomagolva) ugyanez a teszt elbukik (`SCRIPT ERROR`, 2756 tick boss-sáv a városban,
    „boss bar follows the new boss's damage (min 450)”), tehát a hibát megfogja.
  - Szélső eset: a boss kilépés közbeni elhagyása és újbóli belépés (BOS-005) a `test_bugfix_0001_hud_boss.gd`
    `test_game_flow_hides_the_boss_bar_on_death_and_location_change` tesztjében lefedve → PASS.
