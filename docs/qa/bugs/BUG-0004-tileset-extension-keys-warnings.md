# BUG-0004: A TilesetDef „invalid 9-slice entry” figyelmeztetést ad az Art Bible kiterjesztett kulcsaira, és nem használja őket

- **Súlyosság:** S4 (kozmetikai: a szerződés szerinti tartalék `c` darab jelenik meg, és minden helyszínbetöltés zajos figyelmeztetést ír)
- **Állapot:** Javítva – ellenőrzésre vár
- **Terület:** grafika / világépítés (`scripts/world/tileset_def.gd`)
- **Jelentette:** qa-engineer – 2026-11-29 (TASK-M1-Q3)
- **Commit, amelyen reprodukálva:** `d01f664`
- **Felelős:** lead-programmer (az Art Directorral egyeztetve)

## Reprodukciós lépések
1. `godot --headless --path game -s res://tests/e2e/run_playthrough.gd -- --speed=32` (vagy bármely helyszín betöltése).
2. Nézd a naplót.

## Elvárt viselkedés
Az ART_BIBLE 7.1 szerinti kiterjesztett 9-slice kulcsok (`v`, `h`, `v_t`, `v_b`, `h_l`, `h_r`, `single`, `in_tl`, `in_tr`,
`in_bl`, `in_br`), a `nine_slice_variants` és a `connects_with` érvényes leíró-elemek: vagy használja őket a motor
(az 1 tile széles falak/utak, belső sarkok, variánsok és a `path → bridge` kapcsolat helyes darabot kapnak), vagy – ha
szándékosan nem – csendben a `c`-re esik vissza (ART_BIBLE 7.1: „ha a motor nem ismeri őket, a szerződés szerint `c` kerül oda”).

## Tényleges viselkedés
Minden helyszín betöltésekor biomonként egy hosszú figyelmeztetés (a teljes végigjátszás alatt 5×):
```
WARNING: TilesetDef: 'crypt': 'wall': invalid 9-slice entry 'v'; 'wall': invalid 9-slice entry 'h'; ... 'in_br'
WARNING: TilesetDef: 'village': 'path': invalid 9-slice entry 'v'; ... 'bridge': invalid 9-slice entry 'in_br'
```
A `TilesetDef.SLICE_KEYS` csak a 9 alapkulcsot ismeri, a többit hibaként listázza és eldobja; a `nine_slice_variants`
és a `connects_with` mezőt nem olvassa (a `CONNECT_GROUPS` beégetett, és a `path ↔ bridge` hiányzik belőle). Így
például a kripta 1 tile széles falszakaszai és a falak belső sarkai a `c` darabot kapják, a falfelület `b` variánsai
(gyökér, kihunyt lámpás, relief) sosem jelennek meg. A szerződést formailag nem sérti, de az Art Director munkájának egy
része láthatatlan, és a valódi hibákat elfedi a figyelmeztetés-zaj.

## Automatizált reprodukció
nincs (a figyelmeztetés minden Godot-tesztfutás naplójában látszik: `bash tools/ci/run_godot_tests.sh | grep TilesetDef`).

## Javítási javaslat (opcionális, a QA nem alkalmazza)
- Rövid távon: az ismert kiterjesztett kulcsokat ne listázza hibaként (`EXTENSION_KEYS` konstans), csak az ismeretleneket.
- M1 polírozás: a `slice_key()` kapja meg az ART_BIBLE 7.1 táblázatát (referencia: `tools/art/envlib.py` → `nine_key`),
  olvassa a `connects_with` és a `nine_slice_variants` mezőt. Regressziós teszt: `test_tileset_def.gd` – 1 széles sáv → `v`/`h`,
  belső sarok → `in_*`, `path` mellett `bridge` → nincs perem.

## Javítás (a felelős tölti ki)
- Commit: TASK-M1-P4 (ellenőrzés és regressziós teszt: e8ddb98) (lead-programmer, TASK-M1-P5, 2026-11-29)
- Javítás: Javítva (TASK-M1-P4): a `TilesetDef` ismeri az ART_BIBLE 7.1 kiterjesztett kulcsait, olvassa a `connects_with` és a `nine_slice_variants` mezőt (ARCHITECTURE 9.6 „Kirakási szabály”). A TASK-M1-P5-ben csak ellenőrzés és regressziós teszt készült; a figyelmeztetés már nem jelenik meg.
- Regressziós teszt: `game/tests/unit/test_bugfix_0004_tileset_keys.gd` (mind a 4 biom descriptora hiba nélkül töltődik; a kiterjesztett kulcsok ismert 9-slice kulcsok). A teljes tesztfutás és az E2E-naplók nem tartalmaznak `TilesetDef` figyelmeztetést.
- QA-ellenőrzés: …
