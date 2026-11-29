#!/usr/bin/env python3
"""Build 4-direction character sprite sheets from hand-drawn pixel maps (docs/ART_BIBLE.md 6).

Source (per character, under art/source/characters/<name>/):
  <name>_parts.txt  - palette legend, colour ramps and hand-drawn part maps (fill only)
  <name>_rig.json   - limb spans (arms/legs) and their colour bands

The generator composes every frame from layers (back to front). Each layer gets its own 1 px sel-out
outline (outside its fill, 4-neighbourhood, coloured with the darkest shade of the touching ramp), so
overlapping parts stay readable. Output: game/assets/characters/<name>/<name>_<anim>.png (idle, walk and the
combat animations attack, dodge, hurt, death from character_combat.py) and
<name>.json. Everything is deterministic: the same source always produces byte-identical PNGs.

Usage:
  python3 tools/art/build_character.py player [--preview]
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
DIRECTIONS = ["down", "left", "right", "up"]
ANIMATIONS = {
    "idle": {"frames": 4, "fps": 4, "loop": True},
    "walk": {"frames": 6, "fps": 10, "loop": True},
    # combat (M1.C3, ART_BIBLE 6.3): built from the same parts plus posed limbs (see combat_layers)
    "attack": {"frames": 4, "fps": 18, "loop": False},
    "dodge": {"frames": 4, "fps": 16, "loop": False},
    "hurt": {"frames": 2, "fps": 8, "loop": False},
    "death": {"frames": 5, "fps": 8, "loop": False},
}
COMBAT = ("attack", "dodge", "hurt", "death")

Grid = dict[tuple[int, int], str]


# --------------------------------------------------------------------------------------------- source
class Source:
    def __init__(self, parts_path: Path, rig_path: Path | None, palette_path: Path,
                 extra_palettes: tuple[Path, ...] = ()) -> None:
        self.colours: dict[str, tuple[int, int, int]] = {}
        self.char_ramp: dict[str, str] = {}
        self.ramps: dict[str, list[str]] = {}
        self.parts: dict[str, Grid] = {}
        self._parse_parts(parts_path)
        palette = _load_palette(palette_path)
        for extra in extra_palettes:
            palette |= _load_palette(extra)
        for ch, rgb in self.colours.items():
            if rgb not in palette:
                raise ValueError(f"legend '{ch}' #{rgb[0]:02x}{rgb[1]:02x}{rgb[2]:02x} is not in {palette_path}"
                                 + "".join(f" / {e}" for e in extra_palettes))
        rig = json.loads(rig_path.read_text(encoding="utf-8")) if rig_path else {}
        self.bands: dict[str, list[str]] = rig.get("bands", {})
        self.limbs: dict[str, dict] = rig.get("limbs", {})

    def _parse_parts(self, path: Path) -> None:
        current: tuple[str, int, int] | None = None
        rows: list[str] = []
        for lineno, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1):
            line = raw.rstrip()
            if current is not None:
                if line.strip() == "end":
                    name, ox, oy = current
                    widths = {len(r) for r in rows}
                    if len(widths) != 1:
                        raise ValueError(f"{path}: part '{name}' has rows of different widths {sorted(widths)}")
                    grid: Grid = {}
                    for dy, row in enumerate(rows):
                        for dx, ch in enumerate(row):
                            if ch == ".":
                                continue
                            if ch not in self.colours:
                                raise ValueError(f"{path}: part '{name}' uses unknown char '{ch}'")
                            grid[(ox + dx, oy + dy)] = ch
                    self.parts[name] = grid
                    current, rows = None, []
                else:
                    rows.append(line.strip())
                continue
            if not line or line.lstrip().startswith("#"):
                continue
            tok = line.split()
            if tok[0] == "legend":
                ch, hexcol, ramp = tok[1], tok[2], tok[3]
                self.colours[ch] = (int(hexcol[0:2], 16), int(hexcol[2:4], 16), int(hexcol[4:6], 16))
                self.char_ramp.setdefault(ch, ramp)
            elif tok[0] == "ramp":
                self.ramps[tok[1]] = tok[2:]
            elif tok[0] == "part":
                current = (tok[1], int(tok[2]), int(tok[3]))
            else:
                raise ValueError(f"{path}:{lineno}: unknown directive '{tok[0]}'")
        if current is not None:
            raise ValueError(f"{path}: part '{current[0]}' is missing 'end'")
        for ch, ramp in self.char_ramp.items():
            if ramp not in self.ramps:
                raise ValueError(f"legend '{ch}': unknown ramp '{ramp}'")

    # ---- grid operations
    def part(self, name: str) -> Grid:
        return dict(self.parts[name])

    def limb(self, name: str, squash: int = 0) -> Grid:
        spec = self.limbs[name]
        rows: list[tuple[int, int, int, str]] = []
        for span in spec["spans"]:
            yr, xr, band = span.split(":")
            y0, y1 = _range(yr)
            x0, x1 = _range(xr)
            for y in range(y0, y1 + 1):
                rows.append((y, x0, x1, band))
        if squash:
            lo, hi = spec["squash"]
            cut = set(range(hi - squash + 1, hi + 1))
            rows = [(y - squash if y > hi else y, x0, x1, b) for (y, x0, x1, b) in rows if y not in cut]
        grid: Grid = {}
        for y, x0, x1, band in rows:
            left, mid, right = self.bands[band]
            width = x1 - x0 + 1
            for x in range(x0, x1 + 1):
                if width == 1:
                    ch = mid
                elif x == x0:
                    ch = left
                elif x == x1:
                    ch = right
                else:
                    ch = mid
                grid[(x, y)] = ch
        return grid

    def darken(self, grid: Grid, steps: int = 1) -> Grid:
        out: Grid = {}
        for pos, ch in grid.items():
            ramp = self.ramps[self.char_ramp[ch]]
            idx = ramp.index(ch) if ch in ramp else 1
            out[pos] = ramp[max(1, idx - steps)] if idx > 0 else ch
        return out

    def outline(self, grid: Grid) -> Grid:
        out: Grid = {}
        for (x, y) in grid:
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if (nx, ny) in grid:
                    continue
                cand = self.ramps[self.char_ramp[grid[(x, y)]]][0]
                prev = out.get((nx, ny))
                if prev is None or _lum(self.colours[cand]) < _lum(self.colours[prev]):
                    out[(nx, ny)] = cand
        return out


def shift(grid: Grid, dx: int = 0, dy: int = 0) -> Grid:
    return {(x + dx, y + dy): ch for (x, y), ch in grid.items()}


def flip(grid: Grid) -> Grid:
    return {(FRAME - 1 - x, y): ch for (x, y), ch in grid.items()}


def _range(text: str) -> tuple[int, int]:
    a, _, b = text.partition("-")
    return int(a), int(b or a)


def _lum(rgb: tuple[int, int, int]) -> float:
    return 0.299 * rgb[0] + 0.587 * rgb[1] + 0.114 * rgb[2]


def _load_palette(path: Path) -> set[tuple[int, int, int]]:
    cols = set()
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.split("#", 1)[0].strip()
        if line:
            cols.add((int(line[0:2], 16), int(line[2:4], 16), int(line[4:6], 16)))
    return cols


# ------------------------------------------------------------------------------------------------ rig
WALK_SIDE_LEGS = ["F", "F2", "P", "B", "L", "S"]          # near leg; far leg is 3 frames later
WALK_SIDE_ARMS = ["AB", "Am", "Af", "AF", "Af", "Am"]     # near arm; far arm is 3 frames later
WALK_BOB = [0, 0, -1, 0, 0, -1]                           # body rises 1 px on the passing frames
WALK_LIFT_A = [0, 2, 1, 0, 0, 0]                          # front/back view: leg foreshortening (px)
WALK_LIFT_B = [0, 0, 0, 0, 2, 1]
WALK_ARM_A = [0, 0, 0, 1, 0, 0]                           # forward-swinging arm is foreshortened 1 px
WALK_ARM_B = [1, 0, 0, 0, 0, 0]
IDLE_BODY = [0, -1, -1, 0]                                # breathing: chest/head rise ...
IDLE_ARMS = [0, 0, -1, 0]                                 # ... then the shoulders follow


def frame_layers(src: Source, direction: str, anim: str, f: int) -> list[Grid]:
    """Layers back to front for one frame."""
    if anim in COMBAT:
        from character_combat import combat_layers  # noqa: PLC0415 - sibling module in tools/art
        return combat_layers(src, direction, anim, f)
    if anim == "idle":
        body_dy, arm_dy = IDLE_BODY[f], IDLE_ARMS[f]
    else:
        body_dy = WALK_BOB[f]
        arm_dy = body_dy

    if direction in ("down", "up"):
        legs = "down" if direction == "down" else "up"
        lift_l = WALK_LIFT_A[f] if anim == "walk" else 0
        lift_r = WALK_LIFT_B[f] if anim == "walk" else 0
        arm_l = WALK_ARM_A[f] if anim == "walk" else 0
        arm_r = WALK_ARM_B[f] if anim == "walk" else 0
        leg_l = src.limb(f"{legs}_leg_l", lift_l)
        leg_r = src.limb(f"{legs}_leg_r", lift_r)
        body = shift(src.part(f"{direction}_body"), 0, body_dy)
        a_l = shift(src.limb("down_arm_l", arm_l), 0, arm_dy)
        a_r = shift(src.limb("down_arm_r", arm_r), 0, arm_dy)
        if direction == "down":
            sheath = shift(src.part("down_sword_sheath"), 0, body_dy)
            hilt = shift(src.part("down_sword_hilt"), 0, body_dy)
            return [leg_l, leg_r, body, a_l, sheath, a_r, hilt]
        sheath = shift(src.part("up_sword_sheath"), 0, body_dy)
        return [leg_l, leg_r, body, sheath, a_l, a_r]

    # side views are drawn facing right; left mirrors the body and brings the sword to the near side
    if anim == "idle":
        near_leg = shift(src.limb("side_leg_P"), 1, 0)
        far_leg = shift(src.limb("side_leg_P"), -2, 0)
        near_arm = shift(src.limb("side_arm_M"), 0, arm_dy)
        far_arm = shift(src.limb("side_arm_M"), 0, arm_dy)
    else:
        near_leg = src.limb(f"side_leg_{WALK_SIDE_LEGS[f]}")
        far_leg = src.limb(f"side_leg_{WALK_SIDE_LEGS[(f + 3) % 6]}")
        near_arm = shift(src.limb(f"side_arm_{WALK_SIDE_ARMS[f]}"), 0, arm_dy)
        far_arm = shift(src.limb(f"side_arm_{WALK_SIDE_ARMS[(f + 3) % 6]}"), -1, arm_dy)
    far_leg = src.darken(far_leg)
    far_arm = src.darken(far_arm)
    body = shift(src.part("right_body"), 0, body_dy)
    sword = shift(src.part("right_sword"), 0, body_dy)
    if direction == "right":
        return [src.darken(sword), far_arm, far_leg, near_leg, body, near_arm]
    return [flip(far_arm), flip(far_leg), flip(near_leg), flip(body), flip(sword), flip(near_arm)]


def render_frame(src: Source, layers: list) -> Grid:
    """Layers are grids (outlined) or ("raw", grid) tuples (no outline, e.g. speed lines) or ("frame", grid)
    (an already rendered frame, e.g. a rotated pose)."""
    frame: Grid = {}
    for layer in layers:
        if isinstance(layer, tuple):
            frame.update(layer[1])
            continue
        frame.update(src.outline(layer))
        frame.update(layer)
    for (x, y) in frame:
        if not (0 <= x < FRAME and 0 <= y < FRAME):
            raise ValueError(f"pixel outside the {FRAME}x{FRAME} frame at {(x, y)}")
    return frame


def build_sheet(src: Source, anim: str) -> Image.Image:
    n = ANIMATIONS[anim]["frames"]
    img = Image.new("RGBA", (FRAME * n, FRAME * len(DIRECTIONS)), (0, 0, 0, 0))
    px = img.load()
    for row, direction in enumerate(DIRECTIONS):
        for f in range(n):
            frame = render_frame(src, frame_layers(src, direction, anim, f))
            for (x, y), ch in frame.items():
                r, g, b = src.colours[ch]
                px[f * FRAME + x, row * FRAME + y] = (r, g, b, 255)
    return img


def metadata(name: str) -> dict:
    return {
        "frame_size": [FRAME, FRAME],
        "pivot": list(PIVOT),
        "directions": DIRECTIONS,
        "animations": {
            anim: {"file": f"{name}_{anim}.png", "frames": spec["frames"], "fps": spec["fps"], "loop": spec["loop"]}
            for anim, spec in ANIMATIONS.items()
        },
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("name")
    parser.add_argument("--preview", action="store_true", help="also write 8x previews to build/previews/")
    args = parser.parse_args(argv)

    src_dir = ROOT / "art/source/characters" / args.name
    out_dir = ROOT / "game/assets/characters" / args.name
    try:
        src = Source(src_dir / f"{args.name}_parts.txt", src_dir / f"{args.name}_rig.json",
                     ROOT / "art/palettes/studio_base.hex")
    except (OSError, ValueError, KeyError) as exc:
        print(f"SOURCE ERROR: {exc}", file=sys.stderr)
        return 2
    out_dir.mkdir(parents=True, exist_ok=True)
    for anim in ANIMATIONS:
        sheet = build_sheet(src, anim)
        dest = out_dir / f"{args.name}_{anim}.png"
        sheet.save(dest, optimize=True)
        print(dest.relative_to(ROOT))
        if args.preview:
            prev_dir = ROOT / "build/previews"
            prev_dir.mkdir(parents=True, exist_ok=True)
            big = sheet.resize((sheet.width * 8, sheet.height * 8), Image.Resampling.NEAREST)
            bg = Image.new("RGBA", big.size, (128, 150, 110, 255))
            bg.alpha_composite(big)
            bg.save(prev_dir / f"{args.name}_{anim}_x8.png")
    meta = out_dir / f"{args.name}.json"
    meta.write_text(json.dumps(metadata(args.name), indent=2) + "\n", encoding="utf-8")
    print(meta.relative_to(ROOT))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
