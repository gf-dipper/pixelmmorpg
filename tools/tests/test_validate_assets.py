import json
import tempfile
import unittest
from pathlib import Path

from PIL import Image

from _load import load

va = load("tools/art/validate_assets.py", "validate_assets")

PALETTE = "# test palette\n000000\nff0000\n00ff00 # inline comment\n"


class ValidateAssetsTest(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        (self.root / "art").mkdir()
        (self.root / "art/pal.hex").write_text(PALETTE)
        (self.root / "art/ext_crystal.hex").write_text("0c2238\n")
        self.rules = self.root / "rules.json"
        self.rules.write_text(json.dumps({
            "palette": "art/pal.hex",
            "rules": [
                {"path": "game/assets/tiles", "grid": 32},
                {"path": "game/assets/characters", "grid": 64},
                {"path": "game/assets/tiles/crystal", "grid": 32, "extra_palettes": ["art/ext_crystal.hex"]},
            ],
        }))

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def make(self, rel: str, size: tuple[int, int], color=(255, 0, 0, 255)) -> Path:
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        Image.new("RGBA", size, color).save(path)
        return path

    def errors_for(self, path: Path) -> list[str]:
        (result,) = va.run(self.root, self.rules, [path])
        return result.errors

    def test_palette_parsing_ignores_comments(self) -> None:
        self.assertEqual(va.load_palette(self.root / "art/pal.hex"), {(0, 0, 0), (255, 0, 0), (0, 255, 0)})

    def test_valid_tile_passes(self) -> None:
        self.assertEqual(self.errors_for(self.make("game/assets/tiles/grass.png", (64, 32))), [])

    def test_fully_transparent_pixels_ignore_palette(self) -> None:
        self.assertEqual(self.errors_for(self.make("game/assets/tiles/empty.png", (32, 32), (1, 2, 3, 0))), [])

    def test_wrong_grid_size_fails(self) -> None:
        errors = self.errors_for(self.make("game/assets/characters/hero.png", (96, 64)))
        self.assertTrue(any("64px grid" in e for e in errors), errors)

    def test_semi_transparent_pixel_fails(self) -> None:
        errors = self.errors_for(self.make("game/assets/tiles/glass.png", (32, 32), (255, 0, 0, 128)))
        self.assertTrue(any("non-binary alpha" in e for e in errors), errors)

    def test_off_palette_colour_fails(self) -> None:
        errors = self.errors_for(self.make("game/assets/tiles/odd.png", (32, 32), (12, 34, 56, 255)))
        self.assertTrue(any("outside palette" in e for e in errors), errors)

    def test_uncovered_path_fails(self) -> None:
        errors = self.errors_for(self.make("game/assets/misc/x.png", (32, 32)))
        self.assertTrue(any("no asset rule" in e for e in errors), errors)

    def test_extension_palette_only_applies_to_its_folder(self) -> None:
        colour = (0x0C, 0x22, 0x38, 255)
        self.assertEqual(self.errors_for(self.make("game/assets/tiles/crystal/cave.png", (32, 32), colour)), [])
        errors = self.errors_for(self.make("game/assets/tiles/forest/cave.png", (32, 32), colour))
        self.assertTrue(any("outside palette" in e for e in errors), errors)

    def test_oversized_extension_palette_is_config_error(self) -> None:
        (self.root / "art/ext_crystal.hex").write_text("".join(f"{i:06x}\n" for i in range(30)))
        with self.assertRaises(ValueError):
            va.run(self.root, self.rules, [self.make("game/assets/tiles/crystal/a.png", (32, 32))])

    def test_studio_palette_is_valid(self) -> None:
        palette = va.load_palette(va.Path(__file__).resolve().parents[2] / "art/palettes/studio_base.hex")
        self.assertGreaterEqual(len(palette), 32)


if __name__ == "__main__":
    unittest.main()
