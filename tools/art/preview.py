#!/usr/bin/env python3
"""Make nearest-neighbour upscaled previews of assets for visual review.

Usage: python3 tools/art/preview.py <png> [<png> ...] [--scale 4] [--out build/previews]
Previews are review-only and are git-ignored.
"""
from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("files", nargs="+", type=Path)
    parser.add_argument("--scale", type=int, default=4)
    parser.add_argument("--out", type=Path, default=Path("build/previews"))
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    for src in args.files:
        with Image.open(src) as img:
            img = img.convert("RGBA")
            big = img.resize((img.width * args.scale, img.height * args.scale), Image.Resampling.NEAREST)
            # checkerboard background makes transparency visible
            bg = Image.new("RGBA", big.size, (60, 60, 70, 255))
            cell = 8 * args.scale
            for y in range(0, big.height, cell):
                for x in range(0, big.width, cell):
                    if (x // cell + y // cell) % 2:
                        bg.paste((80, 80, 92, 255), (x, y, min(x + cell, big.width), min(y + cell, big.height)))
            bg.alpha_composite(big)
            dest = args.out / f"{src.stem}_x{args.scale}.png"
            bg.save(dest)
            print(dest)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
