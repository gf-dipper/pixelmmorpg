# BUG-0003: A GameFlow újraéledéskor és párbeszéd végén visszakapcsolja a helyi bemenetet (`input_enabled = true`)

- **Súlyosság:** S4 (kozmetikai / API-szerződés; az egyjátékos M1-ben nem látszik)
- **Állapot:** Javítva – ellenőrzésre vár
- **Terület:** játékfolyam (`scripts/core/game_flow.gd`)
- **Jelentette:** qa-engineer – 2026-11-29 (TASK-M1-Q3)
- **Commit, amelyen reprodukálva:** `d01f664`
- **Felelős:** lead-programmer

## Reprodukciós lépések
1. `player.input_enabled = false`, és a játékost az `external_intent` / `external_attack` / `external_dodge` mezők vezérlik
   (ARCHITECTURE 9.5: hálózati/szerver-állapot, átvezető, AI, teszt).
2. A játékos meghal → 1,5 s múlva a `GameFlow.respawn_in_town()` lefut (vagy egy NPC-párbeszéd véget ér).

## Elvárt viselkedés
Az újraéledés / párbeszéd vége visszaállítja a párbeszéd előtti vezérlési módot (vagy csak azt oldja fel, amit maga zárt le),
a külső vezérlést nem kapcsolja át helyi billentyűzetre.

## Tényleges viselkedés
`respawn_in_town()` és `_on_dialogue_finished()` feltétel nélkül `player.input_enabled = true`-t állít, így a külső vezérlés
csendben megszűnik (a végigjátszó botnak ezért minden tickben vissza kell állítania – lásd `game/tests/e2e/e2e_bot.gd`, `step()`).

## Automatizált reprodukció
nincs külön teszt (kódolvasás: `game/scripts/core/game_flow.gd` 200. sor `respawn_in_town()`, 329. sor
`_on_dialogue_finished()`; a bot megkerüli). Regressziós teszt a javításhoz: `input_enabled = false` → halál → újraéledés után
`input_enabled` továbbra is `false`.

## Javítási javaslat (opcionális, a QA nem alkalmazza)
```diff
 func open_dialogue_with(npc: Node2D) -> void:
 	...
-	player.input_enabled = false
+	_input_before_dialogue = player.input_enabled
+	player.input_enabled = false
 ...
 func _on_dialogue_finished() -> void:
 	dialogue_box.hide_box()
 	if player != null and not is_player_dead():
-		player.input_enabled = true
+		player.input_enabled = _input_before_dialogue
```
és a `respawn_in_town()`-ból a `player.input_enabled = true` sor elhagyható (a halál nem kapcsolja ki a bemenetet,
csak a párbeszéd, amelyet a halál `dialogue.close()`-zal már lezár).

## Javítás (a felelős tölti ki)
- Commit: e8ddb98 (lead-programmer, TASK-M1-P5, 2026-11-29)
- Javítás: A `GameFlow` a párbeszéd megnyitásakor elmenti az `input_enabled` értékét, a végén (a halál miatti bezáráskor is) azt állítja vissza; a `respawn_in_town()` nem nyúl a vezérlési módhoz.
- Regressziós teszt: `game/tests/unit/test_bugfix_0003_input_restore.gd` (`input_enabled = false` → halál → újraéledés után is `false`; párbeszéd után az előző érték áll vissza mindkét módban; halál párbeszéd közben → a helyi vezérlés visszatér).
- QA-ellenőrzés: …
