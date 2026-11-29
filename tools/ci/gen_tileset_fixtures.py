#!/usr/bin/env python3
"""Generate the tileset placement fixtures from the REFERENCE implementation (docs/ART_BIBLE.md 7.1).

The reference is tools/art/build_environment_review.py (render_map + envlib.nine_key); it draws
art/review/environment_review.png. This script runs that very render_map on every location, records which
atlas cell it pastes on every map cell, and writes one fixture per location:

  game/tests/fixtures/tileset_expected_<location>.json
    {"location", "biome", "width", "height",
     "terrain": ["...=..", ...]          # resolved glyph under markers / S ("=" path, "." ground, else the glyph)
     "atlas":   [[[x, y] | null, ...], ...]}   # the atlas cell drawn on each map cell, row-major

The GDScript test (game/tests/unit/test_tileset_reference.gd) compares TilesetDef cell by cell against these,
so the game and the review sheet show the same picture.

B+ scale (docs/specs/M1_SCALE_BPLUS.md 4.6, 4.8): trees, houses, doors and "o" obstacles are multi-tile props
(game/scripts/world/prop_placer.gd), the tile layer draws the biome ground under them. The reference is run with
those glyphs mapped to "ground" (PROP_GLYPHS), so their expected value is the reference's ground variant of the
cell; every other cell (and the 9-slice neighbourhood of the other semantics) is unchanged.
Exception (Art Director): a dense "T" cell (2+ "T" side neighbours, the forest wall) keeps the dark tree tile as
its floor; only the lone "T" (at most 1 "T" side neighbour, PropPlacer.is_lone_tree) is ground. The reference
sees lone trees as LONE_TREE (mapped to "ground"), the terrain row keeps the real glyphs.

Requirements: Pillow + numpy (same as tools/art/). Run after a map, legend or tileset JSON change:
  python3 tools/ci/gen_tileset_fixtures.py          # write the fixtures
  python3 tools/ci/gen_tileset_fixtures.py --check  # exit 1 if a fixture is stale
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/art"))
import build_environment_review as ref  # noqa: E402

OUT_DIR = ROOT / "game/tests/fixtures"
# Glyphs drawn as props (PropPlacer): the tile layer shows the ground there (TilesetDef.PROP_SEMANTICS).
PROP_GLYPHS = ("H", "D", "o")
# Stand-in glyph of a lone "T" while the reference renders (dense "T" stays "tree").
LONE_TREE = "\x01"


def mark_lone_trees(rows: list[str]) -> list[str]:
    """Rows with every lone "T" (at most 1 "T" side neighbour) replaced by LONE_TREE."""
    h = len(rows)
    out = []
    for y, row in enumerate(rows):
        cells = list(row)
        for x, glyph in enumerate(row):
            if glyph != "T":
                continue
            n = 0
            for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0)):
                nx, ny = x + dx, y + dy
                if 0 <= ny < h and 0 <= nx < len(rows[ny]) and rows[ny][nx] == "T":
                    n += 1
            if n <= 1:
                cells[x] = LONE_TREE
        out.append("".join(cells))
    return out


class _CellRef:
    """Stands in for a cropped tile image: remembers which atlas cell was cropped."""

    def __init__(self, cell: list[int]) -> None:
        self.cell = [int(cell[0]), int(cell[1])]


class _RecordingCanvas:
    """Stands in for the map image of render_map: records paste(tile, (px, py)), ignores the props."""

    def __init__(self, size: tuple[int, int]) -> None:
        self.width, self.height = size
        self.pasted: dict[tuple[int, int], list[int]] = {}

    def paste(self, tile: _CellRef, pos: tuple[int, int]) -> None:
        self.pasted[(pos[0] // ref.T, pos[1] // ref.T)] = tile.cell

    def alpha_composite(self, *_args: object, **_kwargs: object) -> None:
        pass


class _ImageShim:
    """Replaces PIL.Image inside the reference module during render_map (only Image.new is redirected)."""

    def __init__(self, real: object) -> None:
        self._real = real
        self.last: _RecordingCanvas | None = None

    def new(self, _mode: str, size: tuple[int, int], *_args: object) -> _RecordingCanvas:
        self.last = _RecordingCanvas(size)
        return self.last

    def __getattr__(self, name: str) -> object:
        return getattr(self._real, name)


class _RecordingTileset(ref.Tileset):
    def crop(self, cell: list[int]) -> _CellRef:  # type: ignore[override]
        return _CellRef(cell)


def build_fixtures() -> dict[str, str]:
    legend = json.loads((ref.DATA / "legend.json").read_text(encoding="utf-8"))["tiles"]
    legend = {glyph: ("ground" if glyph in PROP_GLYPHS else name) for glyph, name in legend.items()}
    legend[LONE_TREE] = "ground"
    locations = json.loads((ref.DATA / "locations.json").read_text(encoding="utf-8"))["entries"]
    shim = _ImageShim(ref.Image)
    real_image = ref.Image
    real_load_map = ref.load_map
    out: dict[str, str] = {}
    try:
        ref.Image = shim
        ref.load_map = lambda loc: mark_lone_trees(real_load_map(loc))
        for loc in locations:
            problems: list[str] = []
            ts = _RecordingTileset(loc["biome"])
            _img, rows = ref.render_map(loc, legend, ts, problems)
            canvas = shim.last
            assert canvas is not None
            h, w = len(rows), len(rows[0])
            terrain = ["".join(r) for r in ref.resolve_underlying(real_load_map(loc))]
            atlas = [[canvas.pasted.get((x, y)) for x in range(w)] for y in range(h)]
            doc = {
                "_generated_by": "tools/ci/gen_tileset_fixtures.py (reference: tools/art/build_environment_review.py)",
                "location": loc["id"],
                "biome": loc["biome"],
                "width": w,
                "height": h,
                "terrain": terrain,
                "atlas": atlas,
            }
            out[loc["id"]] = _dump(doc)
    finally:
        ref.Image = real_image
        ref.load_map = real_load_map
    return out


def _dump(doc: dict) -> str:
    """Compact but diff-friendly: one map row per line."""
    lines = ["{"]
    for key in ("_generated_by", "location", "biome", "width", "height"):
        lines.append(f"  {json.dumps(key)}: {json.dumps(doc[key])},")
    lines.append('  "terrain": [')
    lines.append(",\n".join(f"    {json.dumps(r)}" for r in doc["terrain"]))
    lines.append("  ],")
    lines.append('  "atlas": [')
    lines.append(",\n".join(f"    {json.dumps(r, separators=(',', ':'))}" for r in doc["atlas"]))
    lines.append("  ]")
    lines.append("}")
    return "\n".join(lines) + "\n"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true", help="only compare, exit 1 if a fixture is stale")
    args = ap.parse_args(argv)
    stale = 0
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for loc_id, text in build_fixtures().items():
        path = OUT_DIR / f"tileset_expected_{loc_id}.json"
        current = path.read_text(encoding="utf-8") if path.exists() else None
        if current == text:
            print(f"up to date  {path.relative_to(ROOT)}")
            continue
        if args.check:
            print(f"STALE       {path.relative_to(ROOT)}")
            stale += 1
        else:
            path.write_text(text, encoding="utf-8")
            print(f"written     {path.relative_to(ROOT)}")
    return 1 if stale else 0


if __name__ == "__main__":
    raise SystemExit(main())
