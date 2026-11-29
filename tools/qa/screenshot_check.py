#!/usr/bin/env python3
"""Pixel-perfect screenshot check (QA, docs/qa/M1_TEST_PLAN.md - area RND; ROADMAP M1.E4).

The game renders at 640x360 and is scaled by an integer factor with nearest filtering (ARCHITECTURE A-004,
A-008): 1280x720 = 2x, 1920x1080 = 3x. In such a screenshot every NxN block (aligned to the scaling origin)
must be a single colour. A non-uniform block means filtering/blur, a non-integer scale, sub-pixel movement
of a sprite that is not snapped, or a misaligned origin.

Reported: total blocks, non-uniform blocks, error ratio, first offending blocks, distinct-colour count
(a flat, single-colour image passes trivially, so it is flagged as a warning).

Usage:
  python3 tools/qa/screenshot_check.py shot.png --scale 2
  python3 tools/qa/screenshot_check.py shot.png --scale 3 --offset 0 0 --max-error-ratio 0 --json
  python3 tools/qa/screenshot_check.py shot.png --scale auto         # largest of 4,3,2 that passes
  python3 tools/qa/screenshot_check.py shot.png --scale 2 --expect-size 1280x720 --base-size 640x360
Exit code 0 = pass, 1 = fail, 2 = usage/IO error.
"""
from __future__ import annotations

import argparse
import json
import sys
from dataclasses import asdict, dataclass, field
from pathlib import Path

try:
    from PIL import Image, ImageChops
except ImportError:  # pragma: no cover - environment problem
    print("ERROR: Pillow is required (pip install Pillow)", file=sys.stderr)
    sys.exit(2)

MAX_LISTED = 10
AUTO_SCALES = (4, 3, 2)


@dataclass
class CheckResult:
    path: str
    scale: int
    offset: tuple[int, int]
    image_size: tuple[int, int]
    blocks_x: int
    blocks_y: int
    total_blocks: int
    bad_blocks: int
    error_ratio: float
    max_error_ratio: float
    distinct_colours: int
    first_bad_blocks: list[tuple[int, int]] = field(default_factory=list)  # pixel coords of block origin
    errors: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)

    @property
    def ok(self) -> bool:
        return not self.errors


def _pixels(img: Image.Image) -> list:
    """Flat pixel list; Pillow >= 12.1 renamed getdata() to get_flattened_data()."""
    getter = getattr(img, "get_flattened_data", None) or img.getdata
    return list(getter())


def block_uniformity(img: Image.Image, scale: int, offset: tuple[int, int] = (0, 0),
                     tolerance: int = 0) -> tuple[int, int, int, list[tuple[int, int]]]:
    """Return (blocks_x, blocks_y, bad_blocks, first bad block origins) for the aligned full blocks."""
    ox, oy = offset
    w, h = img.size
    bx, by = (w - ox) // scale, (h - oy) // scale
    if bx <= 0 or by <= 0:
        return 0, 0, 0, []
    region = img.crop((ox, oy, ox + bx * scale, oy + by * scale))
    # Reference image: one sample per block, replicated back to NxN. Equal to the region iff blocks are uniform.
    reference = region.resize((bx, by), Image.Resampling.NEAREST).resize(region.size, Image.Resampling.NEAREST)
    diff = ImageChops.difference(region, reference)
    bands = diff.split()
    mx = bands[0]
    for band in bands[1:]:
        mx = ImageChops.lighter(mx, band)
    mask = mx.point(lambda v: 255 if v > tolerance else 0)
    # Box-reduce: any differing pixel in a block gives a non-zero block value (>= 255 / scale^2, never rounds to 0).
    per_block = mask.reduce(scale)
    data = _pixels(per_block)
    bad = [(i % bx, i // bx) for i, v in enumerate(data) if v > 0]
    first = [(ox + x * scale, oy + y * scale) for x, y in bad[:MAX_LISTED]]
    return bx, by, len(bad), first


def check(path: Path, scale: int, offset: tuple[int, int] = (0, 0), max_error_ratio: float = 0.0,
          tolerance: int = 0, expect_size: tuple[int, int] | None = None,
          base_size: tuple[int, int] | None = None) -> CheckResult:
    with Image.open(path) as raw:
        img = raw.convert("RGB")
    w, h = img.size
    bx, by, bad, first = block_uniformity(img, scale, offset, tolerance)
    total = bx * by
    ratio = bad / total if total else 1.0
    colours = img.getcolors(maxcolors=1 << 24)
    res = CheckResult(str(path), scale, offset, (w, h), bx, by, total, bad, round(ratio, 6), max_error_ratio,
                      len(colours) if colours else 0, first)
    if scale < 2:
        res.errors.append("scale must be >= 2 (a 1x screenshot carries no pixel-perfect information)")
    if total == 0:
        res.errors.append(f"image {w}x{h} too small for scale {scale} at offset {offset}")
    elif ratio > max_error_ratio:
        res.errors.append(f"{bad}/{total} blocks ({ratio:.2%}) are not uniform {scale}x{scale} "
                          f"(allowed {max_error_ratio:.2%})")
    rem = ((w - offset[0]) % scale, (h - offset[1]) % scale)
    if rem != (0, 0):
        res.warnings.append(f"partial blocks at right/bottom edge ({rem[0]} px, {rem[1]} px) were not checked")
    if expect_size and (w, h) != expect_size:
        res.errors.append(f"image is {w}x{h}, expected {expect_size[0]}x{expect_size[1]}")
    if base_size and (bx, by) != base_size:
        res.errors.append(f"block grid is {bx}x{by}, expected the internal resolution "
                          f"{base_size[0]}x{base_size[1]} at {scale}x")
    if res.distinct_colours < 2:
        res.warnings.append("image has a single colour - the check passes trivially, verify the capture")
    return res


def auto_check(path: Path, **kwargs: object) -> CheckResult:
    """Try 4x, 3x, 2x and return the first (largest) passing result, else the 2x result."""
    last: CheckResult | None = None
    for s in AUTO_SCALES:
        last = check(path, s, **kwargs)  # type: ignore[arg-type]
        if last.ok:
            return last
    assert last is not None
    return last


def _size(text: str) -> tuple[int, int]:
    try:
        a, b = text.lower().split("x")
        return int(a), int(b)
    except ValueError as exc:
        raise argparse.ArgumentTypeError(f"expected WxH, got '{text}'") from exc


def format_result(r: CheckResult) -> str:
    lines = [
        f"== {r.path}",
        f"image {r.image_size[0]}x{r.image_size[1]}, scale {r.scale}x, offset {r.offset}, "
        f"grid {r.blocks_x}x{r.blocks_y} blocks, {r.distinct_colours} colours",
        f"non-uniform blocks: {r.bad_blocks}/{r.total_blocks} = {r.error_ratio:.4%} (limit {r.max_error_ratio:.4%})",
    ]
    if r.first_bad_blocks:
        lines.append("first bad blocks (x,y px): " + " ".join(f"({x},{y})" for x, y in r.first_bad_blocks))
    lines += [f"WARN  {w}" for w in r.warnings]
    lines += [f"FAIL  {e}" for e in r.errors]
    lines.append(f"RESULT: {'OK' if r.ok else 'FAILED'}")
    return "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("images", nargs="+", type=Path)
    parser.add_argument("--scale", default="auto", help="integer scale factor (2, 3, 4) or 'auto'")
    parser.add_argument("--offset", nargs=2, type=int, default=(0, 0), metavar=("X", "Y"),
                        help="origin of the scaled image (letterbox offset), default 0 0")
    parser.add_argument("--max-error-ratio", type=float, default=0.0, help="allowed non-uniform block ratio (0..1)")
    parser.add_argument("--tolerance", type=int, default=0, help="per-channel colour tolerance (lossless PNG: 0)")
    parser.add_argument("--expect-size", type=_size, default=None, help="expected screenshot size, e.g. 1280x720")
    parser.add_argument("--base-size", type=_size, default=None, help="expected internal resolution, e.g. 640x360")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args(argv)

    kwargs = dict(offset=tuple(args.offset), max_error_ratio=args.max_error_ratio, tolerance=args.tolerance,
                  expect_size=args.expect_size, base_size=args.base_size)
    results: list[CheckResult] = []
    try:
        for img in args.images:
            if args.scale == "auto":
                results.append(auto_check(img, **kwargs))
            else:
                results.append(check(img, int(args.scale), **kwargs))  # type: ignore[arg-type]
    except (OSError, ValueError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2

    ok = all(r.ok for r in results)
    if args.json:
        print(json.dumps({"results": [dict(asdict(r), ok=r.ok) for r in results], "ok": ok}, indent=2))
    else:
        print("\n\n".join(format_result(r) for r in results))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
