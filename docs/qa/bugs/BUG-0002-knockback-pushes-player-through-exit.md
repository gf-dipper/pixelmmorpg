# BUG-0002: A sebzés hátralökése a kijárat-zónába tolja a játékost (Spórakripta bejárata), akaratlan helyszínváltás

- **Súlyosság:** S3 (kisebb hiba: harc közben bemenet nélkül visszakerülsz az előző helyszínre, a lények újraéledenek; nem blokkol)
- **Állapot:** Lezárva (QA-ellenőrzés: 2026-11-29, TASK-M1-Q4) – a maradék szélsőeset új jegyben: [BUG-0006](BUG-0006-knocked-into-exit-zone-any-step-leaves.md) (S3, nyitott)
- **Terület:** játékfolyam / pályaadat / harc (`scripts/core/game_flow.gd`, `data/world/maps/spore_crypt.txt`)
- **Jelentette:** qa-engineer – 2026-11-29 (TASK-M1-Q3)
- **Commit, amelyen reprodukálva:** `d01f664`
- **Felelős:** lead-programmer (érkezési pont / trigger), world-designer (a bejárathoz közeli `E` spawn)

## Reprodukciós lépések
1. Menj át a Suttogó Rengetegből a Spórakriptába (érkezés: (20, 28), talppont y = 920; a `<` zóna a 29. sorban, y = 928-tól).
2. Ne nyúlj semmihez.
3. A (22, 25)-ös `E` spawn spórása az érkezéskor azonnal észlel (táv ≈ 115 px < `aggro_range` 128), odajön és fejel.

## Elvárt viselkedés
A játékos a helyszínen marad, amíg maga nem lép a kijáratba. Egy-két találat hátralökése nem visz át helyszínt.

## Tényleges viselkedés
Mindkét találat 4 px-et lök (`hurt.knockback`), a 2. után a lábütköző alja eléri a `<` zónát, és a GameFlow betölti az
erdőt (determinisztikus, minden futásban ugyanígy):
```
arrived in spore_crypt at (20, 28), feet y=920.0 (the '<' zone starts at y=928)
hits at ticks [122, 306], location changed to 'whispering_wilds' at tick 317 without any player input
BUG-0002 REPRODUCED
```
Az érkezési pont minden helyszínen közvetlenül a visszavezető zóna mellett van (a test alja 8 px-re a zónától a kriptában
és a szentélyben, 9 px-re az erdő nyugati bejáratánál), ezért bármilyen 8 px-es hátralökés (2 lény-találat, egy csapás 6 px
+ egy lövedék 4 px) visszadob. A kriptában ezt az is súlyosbítja, hogy a bejárathoz legközelebbi `E` spawn a bejárat
észlelési sugarán belül van, így a lény „táborozza” az érkezést.

Megjegyzés: ezt a végigjátszó bot első verziója találta meg – egy belső hiba miatt állva maradt a bejáratnál, és a
kripta ↔ erdő között oda-vissza pattogott (1400+ helyszínváltás 900 s alatt).

## Automatizált reprodukció
`game/tests/repro/repro_bug_0002_knockback_into_exit.gd` (SceneTree-szkript, nem része a CI-nek; exit 1 = reprodukálva):
`godot --headless --path game -s res://tests/repro/repro_bug_0002_knockback_into_exit.gd`

## Javítási javaslat (opcionális, a QA nem alkalmazza)
Bármelyik elég, a kettő együtt a legjobb:
1. **Lead Programmer:** a kijárat csak akkor váltson, ha a játékos szándékosan lép bele – pl. a `GameFlow._on_exit_entered()`
   hagyja figyelmen kívül, ha a játékos éppen `hurt` (hátralökés) állapotban van, és a trigger a zónában maradáskor
   (`body_entered` helyett a következő mozgásnál) ellenőrizzen újra:
   ```diff
    func _on_exit_entered(connection: Dictionary) -> void:
    	if _transition_pending or _respawn_pending or is_player_dead():
    		return
   +	if player.get_state_name() == "hurt":
   +		return  # knocked into the zone, not walked
   ```
   (ehhez a zónában maradó játékosra a következő tickben újra kell vizsgálni, pl. `get_overlapping_bodies()` a `_physics_process`-ben),
   vagy az érkezési pontot egy tile-lal beljebb tenni (`MapData.arrival`: 2. sor a zónától).
2. **World Designer:** a kripta (22, 25)-ös `E` spawnját legalább 5 tile-ra (> 160 px) vinni a bejárattól, hogy ne
   észleljen azonnal (ENM / DTH-006 „ne táborozza a belépési pontot” elv).

## Javítás (a felelős tölti ki)
- Commit: e8ddb98 (lead-programmer, TASK-M1-P5, 2026-11-29)
- Javítás: Helyszínváltás csak szándékos mozgásra: a kijárat `body_entered` jele csak akkor vált, ha `Player.is_moving_by_intent()` (járás mozgási szándékkal `normal` állapotban, vagy kitérés; `hurt`/hátralökés alatt nem). Ha a hátralökés tolta be, a `GameFlow._physics_process` tickenként újravizsgálja (`Location.exit_connection_under()`), és az első saját lépésnél vált. A kripta (22, 25)-ös spawnjának áthelyezése (a jegy 2. javaslata) továbbra is a World Designer döntése, a kódjavításhoz nem szükséges.
- Regressziós teszt: `game/tests/unit/test_bugfix_0002_knockback_exit.gd` (hátralökés a kripta `<` zónájába → nincs váltás, bemenet nélkül a zónában állva sincs, a zónán belüli első saját lépésre igen; a jel-útvonal figyelmen kívül hagyja a nem szándékos belépést; `Player.is_moving_by_intent()`). A repro-szkript: exit 0, „BUG-0002 FIXED”.
- QA-ellenőrzés: **a jelentett tünet javítva, lezárva** – qa-engineer, 2026-11-29 (TASK-M1-Q4), munkaág `4796b00`
  (javítás: `9d59589`, tartalma azonos az `e8ddb98`-cal).
  - `bash tools/qa/run_e2e.sh` (2×) → `repro_bug_0002_knockback_into_exit.gd: exit 0 - BUG-0002 FIXED` (bemenet nélkül
    900 tick a kriptában, nincs váltás); a három végigjátszás `E2E RESULT: PASS`, determinizmus x16/x32 tick-azonos.
  - `godot --headless --path game -s res://tests/e2e/run_one.gd -- res://tests/unit/test_bugfix_0002_knockback_exit.gd` → `Tests: 3, failed: 0`.
  - **Szélső eset (a feladat kérésére):** a zónába lökött játékos a kijárattól **elfelé** (fel), oldalra (balra) lép, vagy
    felfelé kitér → mindhárom esetben az első szándékos tickben betöltődik az erdő
    (`godot --headless --path game -s res://tests/repro/repro_bug_0006_knockback_exit_step_back.gd` → exit 1,
    `BUG-0006 REPRODUCED (3 problems)`; kontroll: lefelé lépve helyesen vált). Ez a javításban dokumentált egyszerűsítés
    („az első saját lépésnél vált”) következménye.
  - **Értékelés:** a jegy tünete (bemenet nélküli, akaratlan váltás) megszűnt, és van regressziós teszt, ezért a jegy
    lezárható. A szélsőeset viszont **nem fogadható el S4-ként**: a játékos bemenetével ellentétes helyszínváltás
    játékmeneti hiba, a tipikus „táborozott bejárat” helyzetben (hátrálás vagy kitérés a lény elől) jelentkezik, ezért
    **S3-ként** új jegyben követjük: BUG-0006 (felelős: lead-programmer, javítási javaslattal). Az M1-kilépést nem blokkolja.
