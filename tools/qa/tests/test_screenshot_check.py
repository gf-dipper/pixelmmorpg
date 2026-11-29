"""Unit tests for tools/qa/screenshot_check.py with screenshots generated at test time."""
import contextlib
import io
import json
import random
import tempfile
import unittest
from pathlib import Path

from PIL import Image

from _qa_load import load

sc = load("tools/qa/screenshot_check.py", "screenshot_check")


def low_res(w: int = 64, h: int = 36, seed: int = 7) -> Image.Image:
    """A deterministic 'internal resolution' frame with plenty of hard colour edges."""
    rng = random.Random(seed)
    img = Image.new("RGB", (w, h))
    img.putdata([(rng.randrange(256), rng.randrange(256), rng.randrange(256)) for _ in range(w * h)])
    return img


class ScreenshotCheckTest(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self.tmp.name)

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def save(self, img: Image.Image, name: str) -> Path:
        path = self.dir / name
        img.save(path)
        return path

    def run_main(self, *args: str) -> tuple[int, str]:
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(io.StringIO()):
            code = sc.main(list(args))
        return code, out.getvalue()

    def test_perfect_2x_and_3x_pass(self) -> None:
        base = low_res()
        for n in (2, 3):
            path = self.save(base.resize((64 * n, 36 * n), Image.Resampling.NEAREST), f"n{n}.png")
            res = sc.check(path, n)
            self.assertTrue(res.ok, res.errors)
            self.assertEqual((res.blocks_x, res.blocks_y, res.bad_blocks), (64, 36, 0))
            self.assertEqual(res.error_ratio, 0.0)
            self.assertEqual(self.run_main(str(path), "--scale", str(n))[0], 0)

    def test_bilinear_upscale_fails(self) -> None:
        base = low_res()
        for n in (2, 3):
            path = self.save(base.resize((64 * n, 36 * n), Image.Resampling.BILINEAR), f"bl{n}.png")
            res = sc.check(path, n)
            self.assertFalse(res.ok)
            self.assertGreater(res.error_ratio, 0.5)
            self.assertTrue(res.first_bad_blocks)
            code, text = self.run_main(str(path), "--scale", str(n))
            self.assertEqual(code, 1)
            self.assertIn("RESULT: FAILED", text)

    def test_single_blurred_block_is_detected(self) -> None:
        img = low_res().resize((128, 72), Image.Resampling.NEAREST)
        img.putpixel((11, 21), (1, 2, 3))  # inside block (5, 10)
        res = sc.check(self.save(img, "one.png"), 2)
        self.assertEqual(res.bad_blocks, 1)
        self.assertEqual(res.first_bad_blocks, [(10, 20)])
        self.assertFalse(res.ok)
        # The same image passes when a small error ratio is allowed.
        self.assertTrue(sc.check(self.dir / "one.png", 2, max_error_ratio=0.001).ok)

    def test_tolerance(self) -> None:
        img = low_res().resize((128, 72), Image.Resampling.NEAREST)
        r, g, b = img.getpixel((0, 0))
        img.putpixel((1, 1), (r ^ 1, g, b))  # off by one in red
        path = self.save(img, "tol.png")
        self.assertFalse(sc.check(path, 2).ok)
        self.assertTrue(sc.check(path, 2, tolerance=1).ok)

    def test_non_integer_scale_fails(self) -> None:
        path = self.save(low_res().resize((160, 90), Image.Resampling.NEAREST), "x25.png")  # 2.5x
        self.assertFalse(sc.check(path, 2).ok)
        self.assertFalse(sc.check(path, 3).ok)

    def test_offset_letterbox(self) -> None:
        scaled = low_res().resize((192, 108), Image.Resampling.NEAREST)
        canvas = Image.new("RGB", (200, 110), (0, 0, 0))
        canvas.paste(scaled, (4, 1))
        path = self.save(canvas, "box.png")
        self.assertFalse(sc.check(path, 3).ok)  # wrong origin
        res = sc.check(path, 3, offset=(4, 1))
        self.assertTrue(res.ok, res.errors)
        self.assertEqual((res.blocks_x, res.blocks_y), (65, 36))  # one partial column of letterbox
        self.assertTrue(any("partial blocks" in w for w in res.warnings))

    def test_auto_scale_picks_largest_passing(self) -> None:
        path = self.save(low_res().resize((192, 108), Image.Resampling.NEAREST), "a3.png")
        self.assertEqual(sc.auto_check(path).scale, 3)
        path = self.save(low_res().resize((128, 72), Image.Resampling.NEAREST), "a2.png")
        self.assertEqual(sc.auto_check(path).scale, 2)
        path = self.save(low_res().resize((128, 72), Image.Resampling.BILINEAR), "ab.png")
        self.assertFalse(sc.auto_check(path).ok)

    def test_expected_and_base_size(self) -> None:
        path = self.save(low_res().resize((128, 72), Image.Resampling.NEAREST), "s.png")
        self.assertTrue(sc.check(path, 2, expect_size=(128, 72), base_size=(64, 36)).ok)
        res = sc.check(path, 2, expect_size=(1280, 720), base_size=(640, 360))
        self.assertEqual(len(res.errors), 2)

    def test_flat_image_warns_and_scale_one_fails(self) -> None:
        path = self.save(Image.new("RGB", (40, 40), (5, 5, 5)), "flat.png")
        res = sc.check(path, 2)
        self.assertTrue(res.ok)
        self.assertTrue(any("single colour" in w for w in res.warnings))
        self.assertFalse(sc.check(path, 1).ok)

    def test_full_hd_3x_json(self) -> None:
        path = self.save(low_res(640, 360).resize((1920, 1080), Image.Resampling.NEAREST), "fhd.png")
        code, text = self.run_main(str(path), "--scale", "3", "--expect-size", "1920x1080",
                                   "--base-size", "640x360", "--json")
        self.assertEqual(code, 0, text)
        data = json.loads(text)
        self.assertTrue(data["ok"])
        self.assertEqual(data["results"][0]["total_blocks"], 640 * 360)

    def test_missing_file_exit_2(self) -> None:
        self.assertEqual(self.run_main(str(self.dir / "nope.png"), "--scale", "2")[0], 2)


if __name__ == "__main__":
    unittest.main()
