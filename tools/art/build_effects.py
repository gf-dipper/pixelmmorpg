#!/usr/bin/env python3
"""Build combat effect sprite sheets (docs/ART_BIBLE.md 6.4).

  slash      game/assets/effects/slash/slash.png       64x64 frames, rows down/left/right/up x 4 frames, pivot (32,32)
  spore_orb  game/assets/effects/spore_orb/spore_orb.png 16x16 frames, 1 row (down) x 4 frames (loop), pivot (8,8)

The slash is a sword smear: a crescent on a ring around the swinging character. The pivot (32,32) is the centre
of the attack hitbox; the ring centre sits 21 px behind it (roughly the character's sword shoulder), so the arc
bulges in the facing direction. Frame 0 = streak, 1 = sweep, 2 = full arc (brightest, matches the active
hitbox), 3 = dissolving tail. Colours: base palette magic/FX + steel (white core, cyan glow, blue rim).

The spore orb is drawn with the mycelium extension palette (art/palettes/ext_mycelium.hex): a pulsing glowing
core with two orbiting spore specks. Pure functions of their parameters: byte-identical output on every run.

Usage: python3 tools/art/build_effects.py [--preview]
"""
from __future__ import annotations

import argparse
import json
import math
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
DIRECTIONS = ["down", "left", "right", "up"]

# ------------------------------------------------------------------------------------------------ slash
SLASH_FRAME = 64
SLASH_PIVOT = (32, 32)
SLASH_R = 30            # outer radius of the smear
SLASH_BACK = 21        # ring centre distance behind the pivot (the arc then straddles the pivot)
# outer edge -> inner edge (fraction of the local thickness)
SLASH_RAMP = [(0.22, "ffffff"), (0.5, "a8fff2"), (0.8, "3fd1c4"), (1.01, "4f74c4")]
SLASH_TAIL = ["d3dbe8", "9aa6bd"]
# per frame: (sweep head 0..1, sweep tail 0..1, max thickness px, broken tail)
SLASH_FRAMES = [(0.35, 0.0, 5.0, False), (0.75, 0.0, 9.0, False), (1.0, 0.15, 11.0, False), (1.0, 0.5, 7.0, True)]
# sweep in screen angles (deg, y down): start -> end, following the body animation of player_attack
SLASH_SWEEP = {
    "down": (150.0, 30.0),     # screen-left -> screen-right, under the character
    "right": (-60.0, 60.0),    # from above -> forward -> down
    "left": (240.0, 120.0),    # mirror of right
    "up": (-30.0, -150.0),     # screen-right -> screen-left, above the character
}
SLASH_CENTRE = {"down": (0, -SLASH_BACK), "up": (0, SLASH_BACK), "right": (-SLASH_BACK, 0), "left": (SLASH_BACK, 0)}


def hexrgb(h: str) -> tuple[int, int, int, int]:
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


def slash_frame(direction: str, f: int) -> Image.Image:
    img = Image.new("RGBA", (SLASH_FRAME, SLASH_FRAME), (0, 0, 0, 0))
    px = img.load()
    head, tail, tmax, broken = SLASH_FRAMES[f]
    a0, a1 = SLASH_SWEEP[direction]
    cx = SLASH_PIVOT[0] + SLASH_CENTRE[direction][0]
    cy = SLASH_PIVOT[1] + SLASH_CENTRE[direction][1]
    span = a1 - a0
    for y in range(SLASH_FRAME):
        for x in range(SLASH_FRAME):
            r = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            if r > SLASH_R or r < SLASH_R - tmax - 1:
                continue
            ang = math.degrees(math.atan2(y + 0.5 - cy, x + 0.5 - cx))
            # progress of this angle along the sweep (0 at the start, 1 at the end)
            d = (ang - a0) % 360.0 if span > 0 else -((a0 - ang) % 360.0)
            if abs(d) > abs(span) + 1e-9:
                continue
            p = d / span
            if p < tail or p > head:
                continue
            # thickness: thick at the head (leading edge), tapering to the tail; rounded head
            q = (p - tail) / max(1e-6, head - tail)
            # crescent: thickest just behind the leading edge, sharp tail, rounded head
            thick = tmax * math.sin(math.pi * min(1.0, 0.15 + 0.85 * q) ** 1.4) ** 0.8
            if (head - p) * abs(span) < 6:
                thick *= max(0.3, (head - p) * abs(span) / 6) ** 0.5
            depth = (SLASH_R - r) / max(1.0, thick)
            if depth > 1.0:
                continue
            if broken and ((x * 3 + y * 5) % 7 in (0, 3) or q < 0.25 and (x + y) % 2):
                continue
            colour = None
            for limit, c in SLASH_RAMP:
                if depth < limit:
                    colour = c
                    break
            if q < 0.18 and not broken:                        # cooling steel trail at the very tail
                colour = SLASH_TAIL[0] if depth < 0.5 else SLASH_TAIL[1]
            px[x, y] = hexrgb(colour)
    if f in (1, 2):                                            # glint on the leading edge
        a = math.radians(a0 + span * head)
        gx = round(cx + (SLASH_R - 2) * math.cos(a) - 0.5)
        gy = round(cy + (SLASH_R - 2) * math.sin(a) - 0.5)
        for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
            if 0 <= gx + dx < SLASH_FRAME and 0 <= gy + dy < SLASH_FRAME:
                px[gx + dx, gy + dy] = hexrgb("ffffff")
        for dx, dy in ((2, 0), (-2, 0), (0, 2), (0, -2)):
            if 0 <= gx + dx < SLASH_FRAME and 0 <= gy + dy < SLASH_FRAME:
                px[gx + dx, gy + dy] = hexrgb("a8fff2")
    return img


def build_slash() -> tuple[Image.Image, dict]:
    sheet = Image.new("RGBA", (SLASH_FRAME * 4, SLASH_FRAME * 4), (0, 0, 0, 0))
    for row, direction in enumerate(DIRECTIONS):
        for f in range(4):
            sheet.alpha_composite(slash_frame(direction, f), (f * SLASH_FRAME, row * SLASH_FRAME))
    meta = {
        "frame_size": [SLASH_FRAME, SLASH_FRAME],
        "pivot": list(SLASH_PIVOT),
        "pivot_note": "centre of the attack hitbox; the arc bulges in the facing direction",
        "directions": DIRECTIONS,
        "animations": {"slash": {"file": "slash.png", "frames": 4, "fps": 18, "loop": False}},
    }
    return sheet, meta


# -------------------------------------------------------------------------------------------- spore orb
ORB = 16
ORB_PIVOT = (8, 8)
# ext_mycelium greens: outline -> glow core
ORB_RAMP = ["1b4a38", "2a7a4e", "46b866", "7fea8e", "c6ffc8", "ffffff"]
ORB_RADIUS = [4.6, 5.1, 4.6, 4.2]            # pulse
ORB_SPECKS = 2


def orb_frame(f: int) -> Image.Image:
    img = Image.new("RGBA", (ORB, ORB), (0, 0, 0, 0))
    px = img.load()
    r = ORB_RADIUS[f]
    c = 7.5
    for y in range(ORB):
        for x in range(ORB):
            d = math.hypot(x - c, y - c)
            if d > r + 0.5:
                continue
            # light from the upper left: shift the bright core
            dl = math.hypot(x - (c - 1.2), y - (c - 1.2))
            if d > r - 0.5:
                col = ORB_RAMP[0]
            elif dl < 1.3:
                col = ORB_RAMP[5]
            elif dl < r * 0.55:
                col = ORB_RAMP[4]
            elif dl < r * 0.85:
                col = ORB_RAMP[3]
            elif x + y > 2 * c + 1:
                col = ORB_RAMP[1]
            else:
                col = ORB_RAMP[2]
            px[x, y] = hexrgb(col)
    # orbiting spore specks (two, opposite, rotating 45 degrees per frame)
    for i in range(ORB_SPECKS):
        a = math.radians(f * 45 + i * 180 + 20)
        sx, sy = round(c + 6.6 * math.cos(a)), round(c + 6.6 * math.sin(a))
        if 0 <= sx < ORB and 0 <= sy < ORB:
            px[sx, sy] = hexrgb(ORB_RAMP[4] if i == 0 else ORB_RAMP[3])
    return img


def build_orb() -> tuple[Image.Image, dict]:
    sheet = Image.new("RGBA", (ORB * 4, ORB), (0, 0, 0, 0))
    for f in range(4):
        sheet.alpha_composite(orb_frame(f), (f * ORB, 0))
    meta = {
        "frame_size": [ORB, ORB],
        "pivot": list(ORB_PIVOT),
        "directions": ["down"],
        "animations": {"fly": {"file": "spore_orb.png", "frames": 4, "fps": 10, "loop": True}},
    }
    return sheet, meta


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--preview", action="store_true", help="also write 8x previews to build/previews/")
    args = parser.parse_args(argv)
    for name, (sheet, meta) in (("slash", build_slash()), ("spore_orb", build_orb())):
        out = ROOT / "game/assets/effects" / name
        out.mkdir(parents=True, exist_ok=True)
        sheet.save(out / f"{name}.png", optimize=True)
        (out / f"{name}.json").write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
        print((out / f"{name}.png").relative_to(ROOT))
        if args.preview:
            prev = ROOT / "build/previews"
            prev.mkdir(parents=True, exist_ok=True)
            big = sheet.resize((sheet.width * 8, sheet.height * 8), Image.Resampling.NEAREST)
            bg = Image.new("RGBA", big.size, (90, 110, 80, 255))
            bg.alpha_composite(big)
            bg.save(prev / f"{name}_x8.png")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
