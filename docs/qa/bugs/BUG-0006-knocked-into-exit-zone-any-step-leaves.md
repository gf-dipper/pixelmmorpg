# BUG-0006: Ha a hátralökés a kijárat-zónába tolja a játékost, bármely irányú első lépése (a kijárattól elfelé is) helyszínt vált

- **Súlyosság:** S3 (kisebb játékmeneti hiba: a játékos szándékával ellentétes helyszínváltás, a lények újraéledenek; nem blokkol, nem omlik össze)
- **Állapot:** Lezárva (QA-ellenőrzés: 2026-11-29, TASK-M1-Q5, munkaág `2e837e9`)
- **Terület:** játékfolyam (`scripts/core/game_flow.gd` `_check_exit_overlap()`, `scripts/entities/player.gd` `is_moving_by_intent()`)
- **Jelentette:** qa-engineer – 2026-11-29 (TASK-M1-Q4, a BUG-0002 javításának szélsőeset-vizsgálata)
- **Commit, amelyen reprodukálva:** `4796b00` (a BUG-0002 javítása: `9d59589`)
- **Felelős:** lead-programmer (a kripta (22, 25)-ös spawnjának áthelyezése továbbra is world-designer-javaslat, lásd BUG-0002)

## Kapcsolat a BUG-0002-vel
A BUG-0002 jelentett tünete (bemenet nélküli helyszínváltás a hátralökéstől) javítva van, a jegy lezárva. A javítás
egyszerűsítése viszont a zónában álló játékos **minden** szándékos mozgását „kilépésnek” veszi: a `_check_exit_overlap()`
csak azt nézi, hogy a játékos szándékosan mozog-e (`is_moving_by_intent()`), azt nem, hogy a kijárat felé. Ezt a Lead
Programmer a BUG-0002 javításában egyszerűsítésként dokumentálta („az első saját lépésnél vált”); ez a jegy ennek a
következményét rögzíti.

## Reprodukciós lépések
1. Lépj be az erdőből a Spórakriptába (érkezés (20, 28), talppont y = 920, a `<` zóna y = 928-tól).
2. A bejárat melletti spórás két fejelése (2 × 4 px) a zónába tol (talppont y ≥ 928). Ekkor még nincs váltás – helyes.
3. Lépj **felfelé** (vissza a kriptába, el a kijárattól), vagy oldalra, vagy térj ki felfelé.

## Elvárt viselkedés
A játékos a kriptában marad: csak a kijárat felé tett lépés (itt: lefelé) vált helyszínt. A BUG-0002 elvárt viselkedése
is ez: „a játékos a helyszínen marad, amíg maga nem lép a kijáratba”.

## Tényleges viselkedés
Az első szándékos tick (bármely irány, kitérés is) után betöltődik a Suttogó Rengeteg. Determinisztikus, 3/3 futásban azonos:
```
ok    control: walk DOWN (into exit)   in_zone=true feet_y=936.0 -> location=whispering_wilds (expected whispering_wilds)
      trace: t0:y=934,normal,deliberate=true,zone=true t1:changed
FAIL  walk UP (away from exit)         in_zone=true feet_y=936.0 -> location=whispering_wilds (expected spore_crypt)
      trace: t0:y=936,normal,deliberate=true,zone=true t1:changed
FAIL  walk LEFT (sideways)             in_zone=true feet_y=936.0 -> location=whispering_wilds (expected spore_crypt)
      trace: t0:y=933,dodge,deliberate=true,zone=true t1:changed
FAIL  dodge UP (away from exit)        in_zone=true feet_y=936.0 -> location=whispering_wilds (expected spore_crypt)
BUG-0006 REPRODUCED (3 problems)
```
(`godot --headless --path game -s res://tests/repro/repro_bug_0006_knockback_exit_step_back.gd`, exit 1.)

**Súlyosság indoklása (S3, nem S4):** nem kozmetikai – a játékállapot (helyszín, a kripta lényei) a játékos bemenetével
ellentétesen változik. A tipikus helyzetben pont ez történik: a bejáratot „táborozó” spórás a zónába löki a játékost, aki
elhátrál vagy kitér előle, és ettől kerül ki az erdőbe. A játékos számára a tünet szinte ugyanaz, mint a BUG-0002-ben, csak
egy gombnyomással később. Nem S2: nem blokkol (az erdőből azonnal vissza lehet lépni), nincs adatvesztés, és ritka (az
érkezési pontnál kell legalább 8 px hátralökést kapni). Az M1-kilépést nem blokkolja (S3, felelőssel és javítási tervvel).

## Automatizált reprodukció
`game/tests/repro/repro_bug_0006_knockback_exit_step_back.gd` (SceneTree-szkript, nem része a CI-nek, mert most elbukik;
a `tools/qa/run_e2e.sh` minden futáskor kiírja az állapotát). 4 eset, mindegyik friss GameFlow-val: kontroll (lefelé → vált),
fel, balra, kitérés felfelé (→ nem válthat). Javítás után: exit 0, „BUG-0006 FIXED”. Regressziós tesztként a három esetet
érdemes a `test_bugfix_0002_knockback_exit.gd`-be vagy egy új `test_bugfix_0006_*.gd`-be átvenni.

## Javítási javaslat (opcionális, a QA nem alkalmazza)
A zónában tartózkodó játékos csak akkor lépjen ki, ha a mozgása (vagy kitérése) **a kijárat irányába** mutat. A kijárat
iránya a zóna térképszélből adódik (a slice-ban minden kijárat a térkép szélén van: utolsó sor → le, 0. sor → fel,
0. oszlop → balra, utolsó oszlop → jobbra), vagy adatból (`connections[].dir`, ha a séma bővül).
```diff
--- a/game/scripts/entities/player.gd
+++ b/game/scripts/entities/player.gd
+## Direction of the last deliberate movement (walk intent or dodge), Direction4.Dir.NONE otherwise.
+func deliberate_direction() -> int:
+	if not is_moving_by_intent():
+		return Direction4.Dir.NONE
+	return combat.get_dodge_direction() if combat.get_state_name() == "dodge" else _last_move_intent
--- a/game/scripts/core/game_flow.gd
+++ b/game/scripts/core/game_flow.gd
 func _check_exit_overlap() -> void:
 	...
 	var connection: Dictionary = current_location.exit_connection_under(player)
-	if not connection.is_empty():
+	if not connection.is_empty() and _moves_towards_exit(connection):
 		_on_exit_entered(connection)
+
+## Outward direction of the exit = the map border its zone lies on (Location can cache it per area).
+func _moves_towards_exit(connection: Dictionary) -> bool:
+	return int(player.call("deliberate_direction")) == current_location.exit_direction(connection)
```
(A `combat.get_dodge_direction()` és a `Location.exit_direction()` új, kis segédfüggvény; a `body_entered` útvonalon a
szándékos belépés iránya természetesen a kijárat felé mutat, ott a jelenlegi ellenőrzés elég.)

## Javítás (a felelős tölti ki)
- Commit: `52bc31e` (lead-programmer, TASK-M1-P6, 2026-11-29)
- Javítás: a zónában álló (pl. belökött) játékos csak akkor vált helyszínt, ha a szándékos mozgása **a kijárat felé** mutat.
  - A kijárat „kifelé” iránya a zóna pályaszéli oldala: `MapData.exit_direction(glyph)` megszámolja, a jel cellái közül
    hány áll az utolsó soron (→ le), a 0. soron (→ fel), a 0. oszlopon (→ balra) és az utolsó oszlopon (→ jobbra); a
    legtöbb cellát tartalmazó oldal nyer. Ha a zóna nem a pálya szélén van, vagy döntetlen, `NONE` (ilyenkor a régi,
    BUG-0002 szerinti viselkedés él: bármely szándékos lépés vált). Az M1 mind a 7 kijárata a pálya szélén van, egyértelmű
    iránnyal (kripta `<` le, `>` fel; erdő `<` balra, `>` fel; város `>` jobbra; szentély `<` le). Adatséma-bővítés nem kellett.
  - `Location` kijárat-zónánként eltárolja az irányt (`exit_direction` meta), lekérdezés: `Location.exit_direction(connection)`.
  - `Player.deliberate_direction()`: kitérés alatt a kitérés iránya, járás közben a mozgási szándék, egyébként `NONE`.
  - `GameFlow._check_exit_overlap()` (a tickenkénti újravizsgálat) csak akkor vált, ha
    `player.deliberate_direction() == current_location.exit_direction(connection)` (`_player_moves_towards_exit`).
  - A normál belépés (kívülről besétálva, `body_entered` útvonal) változatlan: ott továbbra is elég a szándékos mozgás.
    A zónából kilépő, majd szándékosan visszalépő játékosra a `body_entered` újra lefut, tehát vált.
- Regressziós teszt: `game/tests/unit/test_bugfix_0006_exit_zone_direction.gd` – a repro 3 hibás esete (fel, balra, kitérés
  felfelé → marad a kriptában) és a kontroll (le → vált), a 4 helyszín 7 kijáratának iránya a térképből, valamint a
  `Player.deliberate_direction()` (állás, járás, kitérés). A QA repro-szkript: exit 0, „BUG-0006 FIXED”.
- QA-ellenőrzés: **javítva, lezárva** – qa-engineer, 2026-11-29 (TASK-M1-Q5), munkaág `2e837e9`. A jegyben szereplő
  `52bc31e` a Lead Programmer worktree-commitja; az integrált javítás `7096c1a`, a `game/scripts/` tartalma azonos
  (`git diff 52bc31e 7096c1a -- game/scripts` üres).
  - `godot --headless --path game -s res://tests/repro/repro_bug_0006_knockback_exit_step_back.gd` → exit 0, mind a 4 eset
    `ok` (kontroll: le → `whispering_wilds`; fel, balra, kitérés felfelé → `spore_crypt`), `BUG-0006 FIXED`; a
    `bash tools/qa/run_e2e.sh` is ezt írja ki.
  - `godot … -s res://tests/e2e/run_one.gd -- res://tests/unit/test_bugfix_0006_exit_zone_direction.gd` → `Tests: 6, failed: 0`.
  - **Mutációs ellenőrzés** (a javítás előtti `7096c1a~1` `game/` fája `git archive`-val a scratchpadba, rajta a regressziós
    teszt): az eredeti teszt csak **1 / 3** hibás esetet fogott meg (oldalra lépés). A „fel” és a „kitérés felfelé” eset a
    javítás nélkül is zöld volt, mert a 12 tickes mozgás kripta → erdő váltás után az erdő `>` kijáratán (0. sor, felfelé)
    azonnal visszavitt a kriptába, és a teszt csak a végső helyszínt nézte. **A QA megerősítette a tesztet:** a `_step()`
    mostantól a `GameFlow.location_changed` jeleit gyűjti, és a „marad” esetek üres listát várnak (a kontroll pontosan
    `["whispering_wilds"]`-t). Az erősített teszt a javítás előtti kódon **3 / 3** esetben elbukik
    (`got <["whispering_wilds", "spore_crypt"]>` / `<["whispering_wilds"]>`), a jelenlegi kódon 6/6 PASS.
  - A teljes CI (`bash tools/ci/run_all_checks.sh`) és az E2E (`bash tools/qa/run_e2e.sh`) zöld – lásd
    `docs/qa/reports/2026-11-29-m1-e2e.md` 13. pont.
