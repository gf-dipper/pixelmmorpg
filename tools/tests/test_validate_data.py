import json
import tempfile
import unittest
from pathlib import Path

from _load import load

vd = load("tools/data/validate_data.py", "validate_data")


class ValidateDataTest(unittest.TestCase):
    def write(self, content: str) -> Path:
        tmp = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False)
        tmp.write(content)
        tmp.close()
        self.addCleanup(Path(tmp.name).unlink)
        return Path(tmp.name)

    def test_valid_entries(self) -> None:
        path = self.write(json.dumps({"entries": [{"id": "forest_wolf"}, {"id": "slime_01"}]}))
        self.assertEqual(vd.validate_file(path), [])

    def test_invalid_json(self) -> None:
        self.assertTrue(vd.validate_file(self.write("{oops")))

    def test_duplicate_and_bad_ids(self) -> None:
        path = self.write(json.dumps([{"id": "wolf"}, {"id": "wolf"}, {"id": "Bad-Id"}, {"name": "x"}]))
        errors = vd.validate_file(path)
        self.assertEqual(len(errors), 3, errors)

    def test_plain_config_object_is_allowed(self) -> None:
        self.assertEqual(vd.validate_file(self.write(json.dumps({"tile_size": 32}))), [])


if __name__ == "__main__":
    unittest.main()
