#!/usr/bin/env python3
"""Build down-facing NPC idle sheets from hand-drawn layers (docs/ART_BIBLE.md 6.2 and 7.4).

An NPC-specific sibling of build_character.py (that file stays untouched). Same principles: palette-checked
legend, colour ramps, every layer gets its own 1 px sel-out outline (darkest shade of the touching ramp), layers are
composed back to front, deterministic output.

Source: art/source/characters/npc_<id>/npc_<id>_parts.txt
  legend <char> <RRGGBB> <ramp>          palette colour (must be in art/palettes/studio_base.hex)
  ramp <name> <c0 c1 ...>                dark -> light, c0 = outline colour
  band <name> <left> <mid> <right>       colours of a span's left / middle / right pixels (light from the left)
  part <name> <ox> <oy> [noline]         hand-drawn rows ('.' = transparent) ... 'end'
  spans <name> [noline]                  rows 'y0-y1 x0-x1 band' (absolute frame pixels) ... 'end'
  frame <i> <layer>[@dx,dy] ...          layers of frame i, back to front (offset optional)
  fps <n>
Output: game/assets/characters/npc_<id>/npc_<id>_idle.png (frames x 1 row, down only) and npc_<id>.json
        (directions ["down"], pivot (32,60), docs/specs/M1_INTERFACES.md 2-3).

Usage: python3 tools/art/build_npc.py <id> [<id> ...] [--preview]     e.g. keeper_edra
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
FRAME = 64
PIVOT = (32, 60)
Grid = dict[tuple[int, int], str]


def _rgb(h: str) -> tuple[int, int, int]:
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)


def _lum(rgb: tuple[int, int, int]) -> float:
    return 0.299 * rgb[0] + 0.587 * rgb[1] + 0.114 * rgb[2]


def _range(text: str) -> tuple[int, int]:
    a, _, b = text.partition("-")
    return int(a), int(b or a)


def load_palette(path: Path) -> set[tuple[int, int, int]]:
    cols = set()
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.split("#", 1)[0].strip()
        if line:
            cols.add(_rgb(line))
    return cols


class NpcSource:
    def __init__(self, path: Path, palette: set[tuple[int, int, int]]) -> None:
        self.colours: dict[str, tuple[int, int, int]] = {}
        self.char_ramp: dict[str, str] = {}
        self.ramps: dict[str, list[str]] = {}
        self.bands: dict[str, tuple[str, str, str]] = {}
        self.parts: dict[str, Grid] = {}
        self.noline: set[str] = set()
        self.frames: dict[int, list[tuple[str, int, int]]] = {}
        self.fps = 2
        self._parse(path)
        for ch, rgb in self.colours.items():
            if rgb not in palette:
                raise ValueError(f"legend '{ch}' #{rgb[0]:02x}{rgb[1]:02x}{rgb[2]:02x} is not in the base palette")
        for ch, ramp in self.char_ramp.items():
            if ramp not in self.ramps:
                raise ValueError(f"legend '{ch}': unknown ramp '{ramp}'")

    def _parse(self, path: Path) -> None:
        mode: tuple | None = None
        rows: list[str] = []
        for lineno, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1):
            line = raw.rstrip()
            if mode is not None:
                if line.strip() == "end":
                    self._close(mode, rows, path)
                    mode, rows = None, []
                elif line.strip() and not line.lstrip().startswith("#"):
                    rows.append(line.strip())
                continue
            if not line or line.lstrip().startswith("#"):
                continue
            tok = line.split()
            if tok[0] == "legend":
                self.colours[tok[1]] = _rgb(tok[2])
                self.char_ramp[tok[1]] = tok[3]
            elif tok[0] == "ramp":
                self.ramps[tok[1]] = tok[2:]
            elif tok[0] == "band":
                self.bands[tok[1]] = (tok[2], tok[3], tok[4])
            elif tok[0] == "part":
                mode = ("part", tok[1], int(tok[2]), int(tok[3]))
                if "noline" in tok[4:]:
                    self.noline.add(tok[1])
            elif tok[0] == "spans":
                mode = ("spans", tok[1])
                if "noline" in tok[2:]:
                    self.noline.add(tok[1])
            elif tok[0] == "frame":
                layers = []
                for item in tok[2:]:
                    name, _, off = item.partition("@")
                    dx, dy = (int(v) for v in off.split(",")) if off else (0, 0)
                    layers.append((name, dx, dy))
                self.frames[int(tok[1])] = layers
            elif tok[0] == "fps":
                self.fps = int(tok[1])
            else:
                raise ValueError(f"{path}:{lineno}: unknown directive '{tok[0]}'")
        if mode is not None:
            raise ValueError(f"{path}: block '{mode[1]}' is missing 'end'")

    def _close(self, mode: tuple, rows: list[str], path: Path) -> None:
        grid: Grid = {}
        if mode[0] == "part":
            _, name, ox, oy = mode
            widths = {len(r) for r in rows}
            if len(widths) != 1:
                raise ValueError(f"{path}: part '{name}' has rows of different widths {sorted(widths)}")
            for dy, row in enumerate(rows):
                for dx, ch in enumerate(row):
                    if ch == ".":
                        continue
                    if ch not in self.colours:
                        raise ValueError(f"{path}: part '{name}' uses unknown char '{ch}'")
                    grid[(ox + dx, oy + dy)] = ch
        else:
            name = mode[1]
            for row in rows:
                yr, xr, band = row.split()
                y0, y1 = _range(yr)
                x0, x1 = _range(xr)
                left, mid, right = self.bands[band]
                for y in range(y0, y1 + 1):
                    for x in range(x0, x1 + 1):
                        grid[(x, y)] = left if x == x0 and x1 > x0 else right if x == x1 and x1 > x0 else mid
        self.parts[name] = grid

    def outline(self, grid: Grid) -> Grid:
        out: Grid = {}
        for (x, y), ch in grid.items():
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if (nx, ny) in grid:
                    continue
                cand = self.ramps[self.char_ramp[ch]][0]
                prev = out.get((nx, ny))
                if prev is None or _lum(self.colours[cand]) < _lum(self.colours[prev]):
                    out[(nx, ny)] = cand
        return out

    def render(self, i: int) -> Grid:
        frame: Grid = {}
        for name, dx, dy in self.frames[i]:
            if name not in self.parts:
                raise ValueError(f"frame {i}: unknown layer '{name}'")
            layer = {(x + dx, y + dy): ch for (x, y), ch in self.parts[name].items()}
            if name not in self.noline:
                frame.update(self.outline(layer))
            frame.update(layer)
        for (x, y) in frame:
            if not (0 <= x < FRAME and 0 <= y < FRAME):
                raise ValueError(f"frame {i}: pixel outside the {FRAME}x{FRAME} canvas at {(x, y)}")
        return frame


def build(npc_id: str, preview: bool) -> None:
    name = f"npc_{npc_id}"
    src = NpcSource(ROOT / "art/source/characters" / name / f"{name}_parts.txt",
                    load_palette(ROOT / "art/palettes/studio_base.hex"))
    n = len(src.frames)
    img = Image.new("RGBA", (FRAME * n, FRAME), (0, 0, 0, 0))
    px = img.load()
    for i in range(n):
        for (x, y), ch in src.render(i).items():
            px[i * FRAME + x, y] = (*src.colours[ch], 255)
    out = ROOT / "game/assets/characters" / name
    out.mkdir(parents=True, exist_ok=True)
    sheet = out / f"{name}_idle.png"
    img.save(sheet, optimize=True)
    meta = {
        "frame_size": [FRAME, FRAME],
        "pivot": list(PIVOT),
        "directions": ["down"],
        "animations": {"idle": {"file": sheet.name, "frames": n, "fps": src.fps, "loop": True}},
    }
    (out / f"{name}.json").write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
    print(sheet.relative_to(ROOT))
    if preview:
        prev = ROOT / "build/previews"
        prev.mkdir(parents=True, exist_ok=True)
        big = img.resize((img.width * 8, img.height * 8), Image.Resampling.NEAREST)
        bg = Image.new("RGBA", big.size, (128, 150, 110, 255))
        bg.alpha_composite(big)
        bg.save(prev / f"{name}_idle_x8.png")


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("ids", nargs="+")
    ap.add_argument("--preview", action="store_true")
    args = ap.parse_args(argv)
    try:
        for npc_id in args.ids:
            build(npc_id, args.preview)
    except (OSError, ValueError, KeyError) as exc:
        print(f"SOURCE ERROR: {exc}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
