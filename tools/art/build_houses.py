#!/usr/bin/env python3
"""Generate one house prop per H/D block size of the village maps (B+, docs/specs/M1_SCALE_BPLUS.md 2 + 4.3).

Reads game/data/world/locations.json, takes every location whose biome is "village", finds the rectangular H/D blocks
(4-connected components of 'H'/'D') on its map, and writes for every block size w x h:

  game/assets/props/house_<w>x<h>/house_<w>x<h>.json
  game/assets/props/house_<w>x<h>/house_<w>x<h>_d<col>.png      one PNG per door column (0-based, inside the block)

The sprite is exactly w*32 x (h*32 + 32): the block plus 32 px of chimney headroom on the top.
pivot = (w*16, h*32 + 32) = the bottom edge of the block, horizontal middle. The LP looks up
json["door_variants"][str(door_col)] (the column of the 'D' cell inside the block, 0-based from the left);
if the column is missing, json["variants"][0] is the fallback. The largest block (by area) is the main building
(C-size: 88 px two-storey wall, double door, sign); all others have a 64 px wall.

A 'D' that is not in the bottom row (old M1 back doors) is drawn as a front door in the same column, with a warning.

Usage (one command after the World Designer changed the maps):
  python3 tools/art/build_houses.py                      # all village maps -> game/assets/props/house_*
  python3 tools/art/build_houses.py --prune              # ... and delete house_* folders no map needs any more
  python3 tools/art/build_houses.py --block 7x5:3 --block 9x6:4 --out build/previews/houses   # test blocks
Options can be combined (map blocks + --block extras). --no-maps skips the maps. Deterministic output.
"""
from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import proplib as L  # noqa: E402
from envlib import ROOT  # noqa: E402

DATA = ROOT / "game/data/world"
OUT = ROOT / "game/assets/props"


def find_blocks(rows: list[str]) -> list[dict]:
    """Rectangular 4-connected H/D components -> {x, y, w, h, door_col, door_row}."""
    h, w = len(rows), max(len(r) for r in rows)
    grid = [r.ljust(w, ".") for r in rows]
    seen = set()
    blocks = []
    for y in range(h):
        for x in range(w):
            if grid[y][x] not in "HD" or (x, y) in seen:
                continue
            stack, cells = [(x, y)], []
            seen.add((x, y))
            while stack:
                cx, cy = stack.pop()
                cells.append((cx, cy))
                for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                    if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in seen and grid[ny][nx] in "HD":
                        seen.add((nx, ny))
                        stack.append((nx, ny))
            xs = [c[0] for c in cells]
            ys = [c[1] for c in cells]
            x0, y0, bw, bh = min(xs), min(ys), max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
            doors = [(cx - x0, cy - y0) for (cx, cy) in cells if grid[cy][cx] == "D"]
            blocks.append({"x": x0, "y": y0, "w": bw, "h": bh, "rect": len(cells) == bw * bh,
                           "door_col": doors[0][0] if doors else bw // 2,
                           "door_row": doors[0][1] if doors else bh - 1, "doors": len(doors)})
    return blocks


def village_blocks() -> list[dict]:
    locs = json.loads((DATA / "locations.json").read_text(encoding="utf-8"))
    locs = (locs.get("entries") or locs.get("locations") or []) if isinstance(locs, dict) else locs
    out = []
    for loc in locs:
        if loc.get("biome") != "village":
            continue
        path = DATA / loc["map_file"].replace("res://data/world/", "")
        rows = [ln for ln in path.read_text(encoding="utf-8").splitlines() if ln]
        for b in find_blocks(rows):
            b["map"] = loc["id"]
            if not b["rect"]:
                print(f"WARNING {loc['id']} ({b['x']},{b['y']}): H/D block is not a rectangle - bounding box used")
            if b["doors"] != 1:
                print(f"WARNING {loc['id']} ({b['x']},{b['y']}): {b['doors']} 'D' cells (expected 1)")
            if b["door_row"] != b["h"] - 1:
                print(f"WARNING {loc['id']} ({b['x']},{b['y']}): 'D' is not in the bottom row - drawn as a front door")
            out.append(b)
    return out


def build(blocks: list[dict], out_root: Path) -> list[str]:
    by_size: dict[tuple[int, int], set[int]] = {}
    for b in blocks:
        by_size.setdefault((b["w"], b["h"]), set()).add(b["door_col"])
    if not by_size:
        return []
    max_area = max(w * h for (w, h) in by_size)
    written = []
    for (w, h), cols in sorted(by_size.items()):
        pid = f"house_{w}x{h}"
        main = w * h == max_area
        d = out_root / pid
        d.mkdir(parents=True, exist_ok=True)
        files, door_variants, doors = [], {}, {}
        info = None
        for col in sorted(cols):
            rgba, pivot, info = L.house(w, h, col, main, f"{pid}_d{col}")
            assert rgba.shape[0] % 16 == 0 and rgba.shape[1] % 16 == 0
            name = f"{pid}_d{col}.png"
            Image.fromarray(rgba, "RGBA").save(d / name, optimize=True)
            files.append(name)
            door_variants[str(col)] = name
            doors[str(col)] = info["door_px"]
        H = h * 32 + 32
        meta = {
            "id": pid,
            "variants": files,
            "door_variants": door_variants,
            "size": [w * 32, H],
            "pivot": [w * 16, H],
            "footprint": [w, h],
            "collision": {"rect": [-w * 16, -h * 32, w * 32, h * 32]},
            "frames": 1,
            "fps": 0,
            "biomes": ["village"],
            "main_building": main,
            "wall_h": info["wall_h"],
            "door_rect": doors,
            "note": "Pick door_variants[str(door_col)] (door_col = column of the 'D' cell inside the block, 0-based); "
                    "fallback variants[0]. door_rect = the door opening relative to the pivot [x, y, w, h].",
        }
        (d / f"{pid}.json").write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
        written.append(pid)
        print(f"{pid:12s} size {meta['size']} pivot {meta['pivot']} door cols {sorted(cols)} "
              f"{'MAIN (C, wall 88)' if main else 'wall ' + str(info['wall_h'])}")
    return written


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--block", action="append", default=[], help="extra block WxH:door_col, e.g. 7x5:3")
    ap.add_argument("--no-maps", action="store_true", help="only the --block extras")
    ap.add_argument("--out", type=Path, default=OUT)
    ap.add_argument("--prune", action="store_true", help="delete house_* folders in --out that were not written")
    ap.add_argument("--preview", action="store_true", help="4x previews in build/previews/houses/")
    args = ap.parse_args(argv)
    blocks = [] if args.no_maps else village_blocks()
    for spec in args.block:
        size, _, col = spec.partition(":")
        w, h = (int(v) for v in size.lower().split("x"))
        blocks.append({"w": w, "h": h, "door_col": int(col) if col else w // 2, "map": "--block"})
    out = args.out if args.out.is_absolute() else ROOT / args.out
    written = build(blocks, out)
    if args.prune:
        for d in sorted(out.glob("house_*")):
            if d.is_dir() and d.name not in written:
                shutil.rmtree(d)
                print(f"pruned {d.relative_to(ROOT)}")
    if args.preview:
        prev = ROOT / "build/previews/houses"
        prev.mkdir(parents=True, exist_ok=True)
        for pid in written:
            for f in sorted((out / pid).glob("*.png")):
                im = Image.open(f).convert("RGBA")
                bg = Image.new("RGBA", im.size, (47, 102, 51, 255))
                bg.alpha_composite(im)
                bg.resize((im.width * 3, im.height * 3), Image.Resampling.NEAREST).save(prev / f.name)
    _ = np
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
