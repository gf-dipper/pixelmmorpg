"""Unit tests for tools/qa/balance_sim.py (formulas checked against hand calculations and the real data)."""
import contextlib
import io
import json
import math
import tempfile
import unittest
from pathlib import Path

from _qa_load import load

bs = load("tools/qa/balance_sim.py", "balance_sim")

PLAYER = {
    "move_speed": 120, "max_hp": 100, "hurtbox_size": [12, 20],
    "attack": {"damage": 10, "windup": 0.1, "active_time": 0.12, "recovery": 0.08, "cooldown": 0.35},
    "dodge": {"duration": 0.25, "speed": 160, "cooldown": 0.8},
}
SPORELING = {"id": "s", "role": "enemy", "hp": 30, "attack_cooldown": 1.8, "attacks": [
    {"id": "hb", "pattern": "melee_arc", "damage": 8, "windup": 0.5, "active_time": 0.15, "recovery": 0.6}]}
BOSS = {"id": "b", "role": "boss", "hp": 450, "attack_cooldown": 2.0, "attacks": [
    {"id": "slam", "pattern": "slam_aoe", "damage": 25, "windup": 1.0, "active_time": 0.2, "recovery": 1.2,
     "hitbox": {"shape": "circle", "size": [64]}},
    {"id": "volley", "pattern": "projectile", "damage": 12, "windup": 0.7, "active_time": 2.4, "recovery": 0.8,
     "projectile_count": 3, "spread_deg": 30, "projectile_speed": 120, "use_when_distance": [96, 320],
     "hitbox": {"shape": "circle", "size": [6]}}]}


class FormulaTest(unittest.TestCase):
    def test_time_to_kill(self) -> None:
        self.assertEqual(bs.time_to_kill(30, PLAYER), {"hits": 3, "seconds": 0.8})
        self.assertEqual(bs.time_to_kill(31, PLAYER)["hits"], 4)
        self.assertEqual(bs.time_to_kill(450, PLAYER), {"hits": 45, "seconds": 15.5})

    def test_passive_survival_matches_the_measured_cycle(self) -> None:
        s = bs.passive_survival(SPORELING, SPORELING["attacks"][0], PLAYER)
        self.assertEqual(s["hits"], 13)
        self.assertAlmostEqual(s["cycle_s"], 3.05)  # real sim: 3.07 s (2 transition ticks)
        self.assertAlmostEqual(s["seconds"], 0.5 + 12 * 3.05, places=2)

    def test_status(self) -> None:
        self.assertEqual(bs.status(2, 3, 5), "LOW")
        self.assertEqual(bs.status(3, 3, 5), "OK")
        self.assertEqual(bs.status(6, 3, 5), "HIGH")

    def test_slam_escape_from_contact(self) -> None:
        s = bs.slam_escape(BOSS, PLAYER)
        self.assertTrue(s["all_escapable"])
        down = next(c for c in s["cases"] if c["direction"] == "down" and not c["attack_first"])
        # Feet 30 px below the boss feet; the hurtbox top (feet - 20) must pass 64 px -> 54 px = 27 ticks.
        self.assertAlmostEqual(down["travel_s"], 27 / 60, places=3)
        locked = next(c for c in s["cases"] if c["direction"] == "down" and c["attack_first"])
        self.assertAlmostEqual(locked["needed_s"], 27 / 60 + 0.3, places=3)

    def test_slam_not_escapable_with_a_short_windup(self) -> None:
        boss = json.loads(json.dumps(BOSS))
        boss["attacks"][0]["windup"] = 0.3
        self.assertFalse(bs.slam_escape(boss, PLAYER)["all_escapable"])

    def test_volley_gap_matches_the_real_simulation(self) -> None:
        v = bs.volley_gaps(BOSS, PLAYER, distances=(110, 150, 200))
        rows = {(r["orientation"], r["distance"]): r for r in v["rows"]}
        # test_balance_m1.gd: at 110 px side-steps of 14/20/28 px are hit, at 150 px 14/20 are safe and 28
        # is hit, at 200 px 14/20/28 are safe and 60 is hit (inside the side orb's path).
        self.assertLess(rows[("vertical", 110)]["gap_width_px"], 2.0)
        low, high = rows[("vertical", 150)]["between_orbs_px"]
        self.assertTrue(low < 14 < 20 < high < 28)
        low, high = rows[("vertical", 200)]["between_orbs_px"]
        self.assertTrue(low < 14 and high > 28)
        self.assertGreater(rows[("vertical", 200)]["outside_fan_px"], 60)
        self.assertAlmostEqual(v["min_distance_for_gap"]["vertical"], 20 + 24 / math.tan(math.radians(15)), places=1)

    def test_boss_fight_estimate_and_required_hp(self) -> None:
        b = bs.boss_fight(BOSS, PLAYER)
        self.assertAlmostEqual(b["slam_cycle_s"], 4.4)
        self.assertTrue(0.5 < b["utilisation"] < 0.9)
        self.assertAlmostEqual(b["average_s"], b["optimal_s"] / 0.6, delta=0.2)
        self.assertLess(b["hp_for_target_low"], b["hp_for_target_mid"])
        self.assertLess(b["hp_for_target_mid"], b["hp_for_target_high"])

    def test_iframes(self) -> None:
        i = bs.iframe_check(PLAYER, {"b": BOSS})
        self.assertEqual([r["attack"] for r in i["rows"]], ["slam"])  # projectiles excluded
        self.assertTrue(i["rows"][0]["covered_by_iframes"])


class RealDataTest(unittest.TestCase):
    def run_main(self, *args: str) -> tuple[int, str]:
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(io.StringIO()):
            code = bs.main(list(args))
        return code, out.getvalue()

    def test_report_on_the_repository_data(self) -> None:
        code, text = self.run_main()
        self.assertEqual(code, 0)
        for needle in ("sporeling", "crypt_sporeling", "spore_mother", "Slam escape", "Spore volley"):
            self.assertIn(needle, text)

    def test_json_output(self) -> None:
        code, text = self.run_main("--json")
        self.assertEqual(code, 0)
        data = json.loads(text)
        ids = [c["id"] for c in data["creatures"]]
        self.assertEqual(ids, ["sporeling", "crypt_sporeling", "spore_mother"])
        self.assertIn("boss_fight", data)

    def test_unreadable_data_exits_2(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            bad = Path(tmp) / "bad.json"
            bad.write_text("{not json", encoding="utf-8")
            code, _ = self.run_main("--player", str(bad))
            self.assertEqual(code, 2)


if __name__ == "__main__":
    unittest.main()
