import json
import os
import subprocess
import sys
import unittest

from _load import ROOT

HOOK = ROOT / ".claude/hooks/qa_path_guard.py"


def run_hook(payload: dict) -> subprocess.CompletedProcess:
    env = dict(os.environ, CLAUDE_PROJECT_DIR=str(ROOT))
    return subprocess.run([sys.executable, str(HOOK)], input=json.dumps(payload),
                          capture_output=True, text=True, env=env, check=False)


def edit(path: str, tool: str = "Edit") -> dict:
    return {"tool_name": tool, "tool_input": {"file_path": path}, "cwd": str(ROOT)}


class QaPathGuardTest(unittest.TestCase):
    def test_allows_tests_folder(self) -> None:
        self.assertEqual(run_hook(edit(str(ROOT / "game/tests/unit/test_x.gd"))).returncode, 0)

    def test_allows_qa_docs_and_tools(self) -> None:
        self.assertEqual(run_hook(edit(str(ROOT / "docs/qa/bugs/BUG-0001-x.md"), "Write")).returncode, 0)
        self.assertEqual(run_hook(edit("tools/qa/sim.py", "Write")).returncode, 0)

    def test_blocks_game_scripts(self) -> None:
        result = run_hook(edit(str(ROOT / "game/scripts/core/main.gd")))
        self.assertEqual(result.returncode, 2)
        self.assertIn("QA must not modify developer code", result.stderr)

    def test_blocks_assets_and_docs(self) -> None:
        self.assertEqual(run_hook(edit(str(ROOT / "game/assets/tiles/a.png"), "Write")).returncode, 2)
        self.assertEqual(run_hook(edit(str(ROOT / "docs/GDD.md"))).returncode, 2)

    def test_blocks_path_traversal_and_outside_project(self) -> None:
        self.assertEqual(run_hook(edit(str(ROOT / "game/tests/../scripts/core/main.gd"))).returncode, 2)
        self.assertEqual(run_hook(edit("/etc/passwd", "Write")).returncode, 2)

    def test_blocks_notebook_edit_outside_area(self) -> None:
        payload = {"tool_name": "NotebookEdit", "tool_input": {"notebook_path": str(ROOT / "tools/x.ipynb")}}
        self.assertEqual(run_hook(payload).returncode, 2)

    def test_invalid_payload_blocks(self) -> None:
        env = dict(os.environ, CLAUDE_PROJECT_DIR=str(ROOT))
        result = subprocess.run([sys.executable, str(HOOK)], input="not json",
                                capture_output=True, text=True, env=env, check=False)
        self.assertEqual(result.returncode, 2)


if __name__ == "__main__":
    unittest.main()
