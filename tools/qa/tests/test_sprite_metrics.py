"""Unit tests for tools/qa/sprite_metrics.py with sheets generated at test time."""
import contextlib
import io
import json
import tempfile
import unittest
from pathlib import Path

from PIL import Image

from _qa_load import load

sm = load("tools/qa/sprite_metrics.py", "sprite_metrics")

BODY = (200, 60, 60, 255)
DIRECTIONS = ["down", "left", "right", "up"]


def draw_figure(img: Image.Image, ox: int, oy: int, *, top: int = 12, bottom: int = 60, left: int = 24,
                right: int = 39, asym: bool = False) -> None:
    """Fill an inclusive rectangle inside the 64x64 frame at (ox, oy); asym adds a marker pixel on the left."""
    for y in range(top, bottom + 1):
        for x in range(left, right + 1):
            img.putpixel((ox + x, oy + y), BODY)
    if asym:
        img.putpixel((ox + left, oy + top), (10, 10, 200, 255))


def make_sheet(frames: int, rows: int = 4, frame_fn=None) -> Image.Image:
    img = Image.new("RGBA", (frames * 64, rows * 64), (0, 0, 0, 0))
    for r in range(rows):
        for c in range(frames):
            (frame_fn or (lambda im, ox, oy, r, c: draw_figure(im, ox, oy)))(img, c * 64, r * 64, r, c)
    return img


class SpriteMetricsTest(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self.tmp.name)

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def write(self, sheets: dict[str, tuple[Image.Image, int]], meta_extra: dict | None = None) -> Path:
        anims = {}
        for name, (img, frames) in sheets.items():
            img.save(self.dir / f"player_{name}.png")
            anims[name] = {"file": f"player_{name}.png", "frames": frames}
        meta = {"frame_size": [64, 64], "pivot": [32, 60], "directions": DIRECTIONS, "animations": anims}
        meta.update(meta_extra or {})
        path = self.dir / "player.json"
        path.write_text(json.dumps(meta))
        return path

    def run_main(self, *args: str) -> tuple[int, str]:
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(io.StringIO()):
            code = sm.main(list(args))
        return code, out.getvalue()

    # ------------------------------------------------------------------ passing sheet

    def test_valid_sheet_passes_and_measures(self) -> None:
        path = self.write({"idle": (make_sheet(4), 4), "walk": (make_sheet(6), 6)})
        rep = sm.analyse(path, self.dir)
        self.assertEqual(rep.errors, [])
        self.assertEqual(len(rep.frames), 4 * 4 + 6 * 4)
        fm = rep.frames[0]
        self.assertEqual(fm.bbox, [24, 12, 39, 60])
        self.assertEqual(fm.height, 49)
        self.assertEqual(fm.foot_offset, 0)
        self.assertEqual(fm.center_offset, 0.0)
        self.assertTrue(all(j.bottom == 0 and j.top == 0 for j in rep.jitter))
        code, text = self.run_main(str(path), "--root", str(self.dir))
        self.assertEqual(code, 0)
        self.assertIn("RESULT: OK", text)

    def test_json_output(self) -> None:
        path = self.write({"idle": (make_sheet(4), 4)})
        code, text = self.run_main(str(path), "--json", "--root", str(self.dir))
        self.assertEqual(code, 0)
        data = json.loads(text)
        self.assertTrue(data["ok"])
        self.assertEqual(len(data["reports"][0]["frames"]), 16)

    # ------------------------------------------------------------------ hard rules

    def test_size_mismatch_fails(self) -> None:
        path = self.write({"walk": (make_sheet(5), 6)})  # sheet has 5 columns, JSON says 6
        rep = sm.analyse(path, self.dir)
        self.assertTrue(any("metadata implies 384x256" in e for e in rep.errors), rep.errors)
        self.assertEqual(self.run_main(str(path), "--root", str(self.dir))[0], 1)

    def test_missing_sheet_fails(self) -> None:
        path = self.write({"idle": (make_sheet(4), 4)})
        (self.dir / "player_idle.png").unlink()
        rep = sm.analyse(path, self.dir)
        self.assertTrue(any("cannot open sheet" in e for e in rep.errors))

    def test_empty_frame_fails(self) -> None:
        def fn(im, ox, oy, r, c):
            if not (r == 2 and c == 3):
                draw_figure(im, ox, oy)
        path = self.write({"idle": (make_sheet(4, frame_fn=fn), 4)})
        rep = sm.analyse(path, self.dir)
        self.assertIn("idle/right[3]: empty frame", rep.errors)

    def test_foot_offset_over_two_px_fails(self) -> None:
        def fn(im, ox, oy, r, c):
            draw_figure(im, ox, oy, top=9, bottom=57 if c == 1 else 60)  # 3 px too high
        path = self.write({"idle": (make_sheet(4, frame_fn=fn), 4)})
        rep = sm.analyse(path, self.dir)
        foot_errors = [e for e in rep.errors if "foot row" in e]
        self.assertEqual(len(foot_errors), 4, rep.errors)  # one per direction
        self.assertIn("offset -3 px", foot_errors[0])

    def test_foot_offset_two_px_is_tolerated(self) -> None:
        def fn(im, ox, oy, r, c):
            draw_figure(im, ox, oy, top=12, bottom=62 if c == 0 else 60)
        path = self.write({"idle": (make_sheet(4, frame_fn=fn), 4)})
        rep = sm.analyse(path, self.dir)
        self.assertFalse(any("foot row" in e for e in rep.errors), rep.errors)
        self.assertTrue(any("foot row jitters 2 px" in w for w in rep.warnings), rep.warnings)

    def test_height_out_of_range_fails(self) -> None:
        def short(im, ox, oy, r, c):
            draw_figure(im, ox, oy, top=22)  # 39 px
        def tall(im, ox, oy, r, c):
            draw_figure(im, ox, oy, top=4)  # 57 px
        for fn, h in ((short, 39), (tall, 57)):
            path = self.write({"idle": (make_sheet(4, frame_fn=fn), 4)})
            rep = sm.analyse(path, self.dir)
            self.assertTrue(any(f"height {h} px outside 40..56" in e for e in rep.errors), rep.errors)

    def test_height_boundaries_pass(self) -> None:
        for top in (21, 5):  # 40 px and 56 px
            path = self.write({"idle": (make_sheet(4, frame_fn=lambda im, ox, oy, r, c: draw_figure(im, ox, oy, top=top)), 4)})
            self.assertEqual(sm.analyse(path, self.dir).errors, [])

    # ------------------------------------------------------------------ soft findings

    def test_centre_offset_and_jitter_are_warnings(self) -> None:
        def fn(im, ox, oy, r, c):
            shift = 6 if c == 2 else 0
            draw_figure(im, ox, oy, left=24 + shift, right=39 + shift, top=12 + c)
        path = self.write({"walk": (make_sheet(6, frame_fn=fn), 6)})
        rep = sm.analyse(path, self.dir)
        self.assertEqual(rep.errors, [])
        self.assertTrue(any("centre offset +6.0" in w for w in rep.warnings), rep.warnings)
        self.assertTrue(any("left edge jitters 6 px" in w for w in rep.warnings), rep.warnings)
        self.assertTrue(any("top edge jitters 5 px" in w for w in rep.warnings), rep.warnings)
        self.assertEqual(self.run_main(str(path), "--root", str(self.dir))[0], 0)

    def test_mirror_report(self) -> None:
        def mirrored(im, ox, oy, r, c):
            if DIRECTIONS[r] == "left":
                draw_figure(im, ox, oy, left=20, right=35, asym=True)
                im.putpixel((ox + 20, oy + 12), (10, 10, 200, 255))
            elif DIRECTIONS[r] == "right":
                draw_figure(im, ox, oy, left=28, right=43)
                im.putpixel((ox + 43, oy + 12), (10, 10, 200, 255))
            else:
                draw_figure(im, ox, oy)
        path = self.write({"idle": (make_sheet(4, frame_fn=mirrored), 4)})
        m = sm.analyse(path, self.dir).mirror[0]
        self.assertEqual((m.frames_compared, m.identical_frames, m.bbox_mirrored_frames), (4, 4, 4))
        self.assertEqual(m.pixel_match_ratio, 1.0)

        def not_mirrored(im, ox, oy, r, c):
            draw_figure(im, ox, oy, asym=DIRECTIONS[r] in ("left", "right"))
        path = self.write({"idle": (make_sheet(4, frame_fn=not_mirrored), 4)})
        rep = sm.analyse(path, self.dir)
        m = rep.mirror[0]
        self.assertEqual(m.identical_frames, 0)
        self.assertLess(m.pixel_match_ratio, 1.0)
        self.assertEqual(rep.errors, [])  # mirror consistency is informational only

    # ------------------------------------------------------------------ metadata handling

    def test_metadata_aliases(self) -> None:
        make_sheet(4).save(self.dir / "idle.png")
        meta = {"frame_width": 64, "frame_height": 64, "pivot": {"x": 32, "y": 60},
                "animations": [{"name": "idle", "sheet": "idle.png", "frame_count": 4}]}
        path = self.dir / "c.json"
        path.write_text(json.dumps(meta))
        rep = sm.analyse(path, self.dir)
        self.assertEqual(rep.errors, [])
        self.assertEqual(len(rep.frames), 16)

    def test_res_path_resolution(self) -> None:
        sheet_dir = self.dir / "game/assets/characters/player"
        sheet_dir.mkdir(parents=True)
        make_sheet(4).save(sheet_dir / "player_idle.png")
        path = self.dir / "meta.json"
        path.write_text(json.dumps({"animations": {"idle": {
            "file": "res://assets/characters/player/player_idle.png", "frames": 4}}}))
        self.assertEqual(sm.analyse(path, self.dir).errors, [])

    def test_bad_metadata_exit_2(self) -> None:
        path = self.dir / "bad.json"
        path.write_text(json.dumps({"animations": {"idle": {"file": "x.png"}}}))
        self.assertEqual(self.run_main(str(path), "--root", str(self.dir))[0], 2)
        path.write_text("{not json")
        self.assertEqual(self.run_main(str(path), "--root", str(self.dir))[0], 2)

    def test_no_metadata_found_is_ok(self) -> None:
        code, text = self.run_main("--root", str(self.dir))
        self.assertEqual(code, 0)
        self.assertIn("nothing to check", text)

    def test_scan_finds_character_json(self) -> None:
        char_dir = self.dir / "game/assets/characters/hero"
        char_dir.mkdir(parents=True)
        make_sheet(4, frame_fn=lambda im, ox, oy, r, c: draw_figure(im, ox, oy, top=30)).save(char_dir / "hero_idle.png")
        (char_dir / "hero.json").write_text(json.dumps({"animations": {"idle": {"file": "hero_idle.png", "frames": 4}}}))
        code, text = self.run_main("--root", str(self.dir))
        self.assertEqual(code, 1)  # 31 px tall -> hard failure
        self.assertIn("hero.json", text)


if __name__ == "__main__":
    unittest.main()
