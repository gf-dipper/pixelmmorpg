extends "res://tests/framework/test_case.gd"
## Regression test for BUG-0004 (fixed in TASK-M1-P4): every shipped biome descriptor parses
## without "invalid 9-slice entry" errors (the ART_BIBLE 7.1 extension keys are known).

const BIOMES: Array[String] = ["village", "forest", "crypt", "crypt_sanctum"]
const EXTENSION_KEYS: Array[String] = ["v", "h", "v_t", "v_b", "h_l", "h_r", "single", "in_tl", "in_tr", "in_bl", "in_br"]


func test_shipped_tilesets_parse_without_errors() -> void:
	for biome: String in BIOMES:
		var def: TilesetDef = TilesetDef.load_biome(biome)
		assert_not_null(def, "%s descriptor exists" % biome)
		if def == null:
			continue
		assert_true(def.errors.is_empty(), "%s: no errors (%s)" % [biome, "; ".join(def.errors)])


func test_extension_keys_are_slice_keys() -> void:
	for key: String in EXTENSION_KEYS:
		assert_true(TilesetDef.is_slice_key(key), "'%s' is a known 9-slice key" % key)
