import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from _load import ROOT

HOOK = ROOT / ".claude/hooks/qa_bash_guard.py"


def make_repo() -> tempfile.TemporaryDirectory:
    tmp = tempfile.TemporaryDirectory()
    repo = Path(tmp.name) / "repo"
    for d in ("game/tests/unit", "game/scripts", "tools/qa", "docs/qa"):
        (repo / d).mkdir(parents=True)
    subprocess.run(["git", "init", "-q", str(repo)], check=True)
    return tmp


class QaBashGuardTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.tmp = make_repo()
        cls.repo = Path(cls.tmp.name) / "repo"

    @classmethod
    def tearDownClass(cls) -> None:
        cls.tmp.cleanup()

    def run_cmd(self, command: str) -> subprocess.CompletedProcess:
        payload = {"tool_name": "Bash", "tool_input": {"command": command}, "cwd": str(self.repo)}
        env = dict(os.environ, CLAUDE_PROJECT_DIR=str(self.repo))
        return subprocess.run([sys.executable, str(HOOK)], input=json.dumps(payload),
                              capture_output=True, text=True, env=env, check=False)

    def assertAllowed(self, command: str) -> None:
        result = self.run_cmd(command)
        self.assertEqual(result.returncode, 0, f"should allow: {command}\n{result.stderr}")

    def assertBlocked(self, command: str) -> None:
        result = self.run_cmd(command)
        self.assertEqual(result.returncode, 2, f"should block: {command}")
        self.assertIn("QA bash guard", result.stderr)

    def test_read_only_and_test_commands_allowed(self) -> None:
        for cmd in [
            "ls -la game/scripts",
            "cat game/scripts/player.gd | grep speed",
            "bash tools/ci/run_all_checks.sh 2>&1 | tail -20",
            "godot --headless --path game -s res://tests/framework/runner.gd > /dev/null 2>&1; echo $?",
            "git status --short && git diff HEAD -- game/scripts && git log --oneline -5",
            "python3 tools/qa/balance_sim.py --runs 100",
            "find game -name '*.gd' -type f",
            "python3 -c 'print(1+1)'",
        ]:
            self.assertAllowed(cmd)

    def test_writes_inside_qa_area_allowed(self) -> None:
        for cmd in [
            "mkdir -p game/tests/unit/combat docs/qa/reports",
            "touch docs/qa/reports/run.log",
            "python3 tools/qa/sim.py > docs/qa/reports/sim.txt",
            "cp /tmp/x.png docs/qa/reports/shot.png",
            "rm game/tests/unit/test_old.gd",
            "cd game/tests && touch unit/test_new.gd",
            "echo hi > /tmp/scratch.txt",
        ]:
            self.assertAllowed(cmd)

    def test_reverting_files_allowed(self) -> None:
        self.assertAllowed("git restore game/scripts/player.gd")
        self.assertAllowed("git checkout -- game/project.godot")

    def test_writes_to_developer_code_blocked(self) -> None:
        for cmd in [
            "echo x > game/scripts/player.gd",
            "echo x >> game/project.godot",
            "printf x 2> game/scripts/err.log",
            "sed -i 's/a/b/' game/scripts/player.gd",
            "rm -rf game/scripts",
            "mv game/tests/unit/a.gd game/scripts/a.gd",
            "cp game/tests/unit/a.gd game/scripts/a.gd",
            "touch art/new.png",
            "tee game/scripts/x.gd < /dev/null",
            "cd game/tests && rm ../../game/scripts/player.gd",
            "chmod +x tools/ci/run_all_checks.sh",
            "ls; rm tools/setup_godot.sh",
            f"rm {self.repo}/game/scripts/player.gd",
        ]:
            self.assertBlocked(cmd)

    def test_git_state_changes_blocked(self) -> None:
        for cmd in [
            "git commit -am 'qa'",
            "git push origin HEAD",
            "git reset --hard HEAD~1",
            "git checkout main",
            "git branch -D feature",
            "git stash",
            "git -C . rebase -i HEAD~2",
            "git restore --source HEAD~3 game/scripts/player.gd",
        ]:
            self.assertBlocked(cmd)

    def test_unverifiable_constructs_blocked(self) -> None:
        for cmd in [
            "rm $TARGET",
            "rm game/scripts/*.gd",
            "echo $(rm game/scripts/player.gd)",
            "cat <<EOF > game/scripts/x.gd\nx\nEOF",
            "bash -c 'rm game/scripts/player.gd'",
            "python3 -c \"open('game/scripts/x.gd','w').write('x')\"",
            "find game -name '*.gd' -delete",
            "ls | xargs rm",
            "dd if=/dev/zero of=game/scripts/x.gd",
            "echo 'unbalanced",
        ]:
            self.assertBlocked(cmd)


if __name__ == "__main__":
    unittest.main()
