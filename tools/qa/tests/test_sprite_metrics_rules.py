"""Unit tests for the data-driven height rules of tools/qa/sprite_metrics.py (TASK-M1-Q2)."""
import contextlib
import copy
import io
import json
import tempfile
import unittest
from pathlib import Path

from PIL import Image

from _qa_load import load

sm = load("tools/qa/sprite_metrics.py", "sprite_metrics_rules_under_test")

BODY = (200, 60, 60, 255)
DIRECTIONS = ["down", "left", "right", "up"]
FOOT = 60  # pivot y


def figure_sheet(frames: int, height_fn) -> Image.Image:
    """4-direction sheet; height_fn(col) -> figure height in px, feet on the pivot row."""
    img = Image.new("RGBA", (frames * 64, 4 * 64), (0, 0, 0, 0))
    for r in range(4):
        for c in range(frames):
            h = height_fn(c)
            for y in range(FOOT - h + 1, FOOT + 1):
                for x in range(24, 40):
                    img.putpixel((c * 64 + x, r * 64 + y), BODY)
    return img


BASE_RULES = {
    "schema_version": 1,
    "default": {"height": [40, 56], "reason": "humanoid"},
    "ids": {"sporeling": {"height": [26, 34], "reason": "knee-high mushroom"}},
    "exceptions": [
        {"id": "player", "animation": "death", "frames": [4], "height": [17, 24], "reason": "lying pose"},
    ],
}


class HeightRulesTest(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self.tmp.name)
        self.rules = sm.HeightRules.from_dict(copy.deepcopy(BASE_RULES), "test")

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def character(self, cid: str, anims: dict[str, tuple[int, object]], base: Path | None = None,
                  extra: dict | None = None) -> Path:
        """anims: name -> (frames, height_fn). Writes <base>/<cid>.json and its sheets."""
        base = base or self.dir
        base.mkdir(parents=True, exist_ok=True)
        meta = {"frame_size": [64, 64], "pivot": [32, FOOT], "directions": DIRECTIONS, "animations": {}}
        for name, (frames, fn) in anims.items():
            figure_sheet(frames, fn).save(base / f"{cid}_{name}.png")
            meta["animations"][name] = {"file": f"{cid}_{name}.png", "frames": frames}
        meta.update(extra or {})
        path = base / f"{cid}.json"
        path.write_text(json.dumps(meta))
        return path

    def write_rules(self, data: object, raw: str | None = None) -> Path:
        path = self.dir / "rules.json"
        path.write_text(raw if raw is not None else json.dumps(data))
        return path

    def run_main(self, *args: str) -> tuple[int, str, str]:
        out, err = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = sm.main(list(args))
        return code, out.getvalue(), err.getvalue()

    def height_errors(self, rep) -> list[str]:
        return [e for e in rep.errors if "character height" in e]

    # ------------------------------------------------------------------ id override

    def test_id_override_applies(self) -> None:
        path = self.character("sporeling", {"idle": (4, lambda c: 28)})
        rep = sm.analyse(path, self.dir, self.rules)
        self.assertEqual(rep.errors, [])
        self.assertTrue(all(fm.height_rule == "id:sporeling" and fm.height_range == [26, 34] for fm in rep.frames))
        # The same sheet fails under the built-in humanoid default.
        self.assertEqual(len(self.height_errors(sm.analyse(path, self.dir))), 16)

    def test_id_override_is_a_range_not_a_waiver(self) -> None:
        path = self.character("sporeling", {"idle": (4, lambda c: 48 if c == 2 else 28)})  # humanoid height
        errs = self.height_errors(sm.analyse(path, self.dir, self.rules))
        self.assertEqual(len(errs), 4, errs)
        self.assertIn("idle/down[2]: character height 48 px outside 26..34 (rule id:sporeling)", errs)

    def test_metadata_id_key_wins_over_file_stem(self) -> None:
        path = self.character("mushroom_variant", {"idle": (4, lambda c: 28)}, extra={"id": "sporeling"})
        rep = sm.analyse(path, self.dir, self.rules)
        self.assertEqual(rep.character_id, "sporeling")
        self.assertEqual(rep.errors, [])

    # ------------------------------------------------------------------ default

    def test_id_without_override_uses_default(self) -> None:
        short = self.character("npc_guard", {"idle": (4, lambda c: 28)})
        rep = sm.analyse(short, self.dir, self.rules)
        self.assertEqual(len(self.height_errors(rep)), 16)
        self.assertTrue(all(fm.height_rule == "default" and fm.height_range == [40, 56] for fm in rep.frames))
        self.assertIn("outside 40..56 (rule default)", self.height_errors(rep)[0])
        ok = self.character("npc_smith", {"idle": (4, lambda c: 48)})
        self.assertEqual(sm.analyse(ok, self.dir, self.rules).errors, [])

    # ------------------------------------------------------------------ explicit exception

    def test_exception_only_hits_named_frame(self) -> None:
        path = self.character("player", {"death": (5, lambda c: 20 if c >= 3 else 48),
                                         "idle": (5, lambda c: 20 if c == 4 else 48)})
        rep = sm.analyse(path, self.dir, self.rules)
        errs = self.height_errors(rep)
        # death[3] (not named) and idle[4] (other animation) fail, death[4] passes: 2 frames x 4 directions.
        self.assertEqual(len(errs), 8, errs)
        self.assertTrue(all(("death/" in e and "[3]" in e) or ("idle/" in e and "[4]" in e) for e in errs), errs)
        rules = {(fm.animation, fm.index): fm.height_rule for fm in rep.frames}
        self.assertEqual(rules[("death", 4)], "exc:player/death[4]")
        self.assertEqual(rules[("death", 3)], "default")
        self.assertEqual(rules[("idle", 4)], "default")

    def test_exception_is_id_specific(self) -> None:
        path = self.character("npc_guard", {"death": (5, lambda c: 20 if c == 4 else 48)})
        errs = self.height_errors(sm.analyse(path, self.dir, self.rules))
        self.assertEqual(len(errs), 4, errs)  # player's death[4] exception does not leak to other ids

    def test_exception_beats_id_override(self) -> None:
        data = copy.deepcopy(BASE_RULES)
        data["exceptions"].append({"id": "sporeling", "animation": "death", "frames": [3], "height": [17, 24],
                                   "reason": "collapsed"})
        rules = sm.HeightRules.from_dict(data)
        self.assertEqual(rules.lookup("sporeling", "death", 3).label, "exc:sporeling/death[3]")
        self.assertEqual(rules.lookup("sporeling", "death", 2).label, "id:sporeling")
        self.assertEqual(rules.lookup("player", "death", 3).label, "default")

    def test_stale_exception_is_reported(self) -> None:
        path = self.character("player", {"death": (4, lambda c: 48)})  # no frame 4
        rep = sm.analyse(path, self.dir, self.rules)
        self.assertTrue(any("unused height exception exc:player/death[4]" in w for w in rep.warnings), rep.warnings)

    # ------------------------------------------------------------------ other hard rules stay hard

    def test_foot_and_empty_checks_ignore_height_rules(self) -> None:
        path = self.character("player", {"death": (5, lambda c: 20 if c == 4 else 48)})
        img = Image.open(self.dir / "player_death.png").convert("RGBA")
        # Lift the lying frame (death/down[4]) by 4 px and blank death/up[4].
        frame = img.crop((4 * 64, 0, 5 * 64, 64))
        img.paste((0, 0, 0, 0), (4 * 64, 0, 5 * 64, 64))
        img.paste(frame.crop((0, 4, 64, 64)), (4 * 64, 0))
        img.paste((0, 0, 0, 0), (4 * 64, 3 * 64, 5 * 64, 4 * 64))
        img.save(self.dir / "player_death.png")
        rep = sm.analyse(path, self.dir, self.rules)
        self.assertIn("death/up[4]: empty frame", rep.errors)
        self.assertTrue(any(e.startswith("death/down[4]: foot row") for e in rep.errors), rep.errors)
        self.assertEqual(self.height_errors(rep), [])

    # ------------------------------------------------------------------ CLI / file handling

    def test_cli_rules_option_and_report_shows_rule(self) -> None:
        path = self.character("sporeling", {"idle": (4, lambda c: 28)})
        rules = self.write_rules(BASE_RULES)
        code, out, _ = self.run_main(str(path), "--root", str(self.dir), "--rules", str(rules))
        self.assertEqual(code, 0)
        self.assertIn("id:sporeling", out)
        self.assertIn("26..34", out)
        self.assertIn(f"height rules: {rules}", out)
        code, out, _ = self.run_main(str(path), "--root", str(self.dir), "--rules", str(rules), "--json")
        data = json.loads(out)
        self.assertEqual(data["reports"][0]["frames"][0]["height_rule"], "id:sporeling")
        self.assertEqual(data["reports"][0]["character_id"], "sporeling")

    def test_bad_rules_file_exit_2(self) -> None:
        path = self.character("npc_guard", {"idle": (4, lambda c: 48)})

        def broken(mutate):
            data = copy.deepcopy(BASE_RULES)
            mutate(data)
            return data

        cases = {
            "invalid json": (None, "{not json"),
            "not an object": ([1, 2], None),
            "missing default": (broken(lambda d: d.pop("default")), None),
            "missing schema_version": (broken(lambda d: d.pop("schema_version")), None),
            "wrong schema_version": (broken(lambda d: d.update(schema_version=2)), None),
            "unknown top key": (broken(lambda d: d.update(height=[1, 2])), None),
            "height not a pair": (broken(lambda d: d["default"].update(height=[40])), None),
            "height min > max": (broken(lambda d: d["default"].update(height=[56, 40])), None),
            "height not int": (broken(lambda d: d["ids"]["sporeling"].update(height=[26.5, 34])), None),
            "id without reason": (broken(lambda d: d["ids"]["sporeling"].pop("reason")), None),
            "exception without reason": (broken(lambda d: d["exceptions"][0].update(reason=" ")), None),
            "exception wildcard frames": (broken(lambda d: d["exceptions"][0].update(frames="*")), None),
            "exception empty frames": (broken(lambda d: d["exceptions"][0].update(frames=[])), None),
            "exception negative frame": (broken(lambda d: d["exceptions"][0].update(frames=[-1])), None),
            "exception missing animation": (broken(lambda d: d["exceptions"][0].pop("animation")), None),
            "exception typo key": (broken(lambda d: d["exceptions"][0].update(frame=[4])), None),
            "overlapping exceptions": (broken(lambda d: d["exceptions"].append(dict(d["exceptions"][0]))), None),
        }
        for name, (data, raw) in cases.items():
            with self.subTest(name):
                rules = self.write_rules(data, raw)
                code, _, err = self.run_main(str(path), "--root", str(self.dir), "--rules", str(rules))
                self.assertEqual(code, 2, err)
                self.assertIn("bad height rules", err)
        code, _, err = self.run_main(str(path), "--root", str(self.dir), "--rules", str(self.dir / "missing.json"))
        self.assertEqual(code, 2, err)

    def test_scan_skips_effects(self) -> None:
        self.character("hero", {"idle": (4, lambda c: 48)}, base=self.dir / "game/assets/characters/hero")
        fx = self.dir / "game/assets/effects/slash"
        fx.mkdir(parents=True)
        (fx / "slash.json").write_text(json.dumps({"animations": {"slash": {"file": "missing.png", "frames": 4}}}))
        code, out, _ = self.run_main("--root", str(self.dir), "--rules", str(self.write_rules(BASE_RULES)))
        self.assertEqual(code, 0, out)
        self.assertIn("hero.json", out)
        self.assertNotIn("slash", out)


class RepoRulesFileTest(unittest.TestCase):
    """Contract checks on the committed tools/qa/sprite_metrics_rules.json."""

    @classmethod
    def setUpClass(cls) -> None:
        cls.rules = sm.HeightRules.load(sm.DEFAULT_RULES)

    def test_default_is_humanoid_40_56(self) -> None:
        self.assertEqual((self.rules.default.min, self.rules.default.max), (40, 56))

    def test_player_stays_on_humanoid_default(self) -> None:
        self.assertNotIn("player", self.rules.ids)
        player_exc = [(e.animation, e.frames) for e in self.rules.exceptions if e.id == "player"]
        self.assertEqual(player_exc, [("death", (4,))])
        for anim in ("idle", "walk", "attack", "dodge", "hurt"):
            for i in range(6):
                self.assertEqual(self.rules.lookup("player", anim, i).label, "default")

    def test_npcs_fall_back_to_default(self) -> None:
        self.assertFalse(any(cid.startswith("npc_") for cid in self.rules.ids))
        self.assertEqual(self.rules.lookup("npc_elder", "idle", 0).label, "default")

    def test_ranges_are_not_overly_wide(self) -> None:
        for cid, rule in self.rules.ids.items():
            self.assertLessEqual(rule.max - rule.min, 10, cid)
        for exc in self.rules.exceptions:
            self.assertLessEqual(exc.rule.max - exc.rule.min, 18, exc.rule.label)

    def test_default_rules_used_without_option(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp) / "game/assets/characters/sporeling"
            base.mkdir(parents=True)
            figure_sheet(4, lambda c: 28).save(base / "sporeling_idle.png")
            (base / "sporeling.json").write_text(json.dumps(
                {"animations": {"idle": {"file": "sporeling_idle.png", "frames": 4}}}))
            out = io.StringIO()
            with contextlib.redirect_stdout(out), contextlib.redirect_stderr(io.StringIO()):
                code = sm.main(["--root", tmp])
            self.assertEqual(code, 0, out.getvalue())
            self.assertIn("id:sporeling", out.getvalue())


if __name__ == "__main__":
    unittest.main()
