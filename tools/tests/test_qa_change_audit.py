import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from _load import ROOT

AUDIT = ROOT / ".claude/hooks/qa_change_audit.py"
GATE = ROOT / "tools/ci/qa_integration_gate.py"


def git(repo: Path, *args: str) -> None:
    subprocess.run(["git", "-C", str(repo), "-c", "user.name=t", "-c", "user.email=t@t", *args],
                   check=True, capture_output=True)


class QaChangeAuditAndGateTest(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        base = Path(self.tmp.name)
        self.main = base / "main"
        for rel in ("game/scripts/player.gd", "game/tests/unit/test_a.gd", "docs/qa/.gitkeep"):
            (self.main / rel).parent.mkdir(parents=True, exist_ok=True)
            (self.main / rel).write_text("x\n")
        subprocess.run(["git", "init", "-q", "-b", "work", str(self.main)], check=True)
        git(self.main, "add", "-A")
        git(self.main, "commit", "-qm", "init")
        self.wt = base / "qa_wt"
        git(self.main, "worktree", "add", "-q", "-b", "qa", str(self.wt))

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def audit(self, cwd: Path, stop_hook_active: bool = False) -> subprocess.CompletedProcess:
        payload = {"hook_event_name": "SubagentStop", "cwd": str(cwd), "stop_hook_active": stop_hook_active}
        env = dict(os.environ, CLAUDE_PROJECT_DIR=str(self.main))
        return subprocess.run([sys.executable, str(AUDIT)], input=json.dumps(payload),
                              capture_output=True, text=True, env=env, check=False)

    def gate(self, *extra: str) -> subprocess.CompletedProcess:
        return subprocess.run([sys.executable, str(GATE), str(self.wt), *extra],
                              capture_output=True, text=True, check=False)

    def test_clean_and_allowed_changes_pass(self) -> None:
        self.assertEqual(self.audit(self.wt).returncode, 0)
        (self.wt / "game/tests/unit/test_new.gd").write_text("t\n")
        (self.wt / "docs/qa/report.md").write_text("r\n")
        self.assertEqual(self.audit(self.wt).returncode, 0)
        self.assertEqual(self.gate().returncode, 0)

    def test_developer_change_blocks_finish_in_worktree(self) -> None:
        (self.wt / "game/scripts/player.gd").write_text("hacked\n")
        result = self.audit(self.wt)
        self.assertEqual(result.returncode, 2)
        self.assertIn("game/scripts/player.gd", result.stderr)
        # second attempt does not loop forever, but still warns
        self.assertEqual(self.audit(self.wt, stop_hook_active=True).returncode, 0)

    def test_untracked_file_outside_area_blocks(self) -> None:
        (self.wt / "game/scripts/new.gd").write_text("n\n")
        self.assertEqual(self.audit(self.wt).returncode, 2)

    def test_main_checkout_only_warns(self) -> None:
        (self.main / "game/scripts/player.gd").write_text("coordinator wip\n")
        result = self.audit(self.main)
        self.assertEqual(result.returncode, 0)
        self.assertIn("WARNING", result.stderr)

    def test_gate_rejects_commits_and_changes_outside_area(self) -> None:
        (self.wt / "game/tests/unit/test_new.gd").write_text("t\n")
        (self.wt / "game/scripts/player.gd").write_text("hacked\n")
        git(self.wt, "commit", "-qam", "sneaky")
        result = self.gate("--copy-to", str(self.main))
        self.assertEqual(result.returncode, 1)
        self.assertIn("REJECT  [C] game/scripts/player.gd", result.stdout)
        self.assertEqual((self.main / "game/scripts/player.gd").read_text(), "x\n")
        self.assertFalse((self.main / "game/tests/unit/test_new.gd").exists(), "nothing copied when rejected")

    def test_gate_copies_allowed_files(self) -> None:
        (self.wt / "game/tests/unit/test_new.gd").write_text("t\n")
        result = self.gate("--copy-to", str(self.main))
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual((self.main / "game/tests/unit/test_new.gd").read_text(), "t\n")


if __name__ == "__main__":
    unittest.main()
