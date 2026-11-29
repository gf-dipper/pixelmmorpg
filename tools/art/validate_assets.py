#!/usr/bin/env python3
"""Validate pixel-art assets against the Art Bible (docs/ART_BIBLE.md).

Checks every PNG under the configured asset folders:
  * dimensions are multiples of the folder's grid size,
  * alpha is binary (0 or 255) - no anti-aliased / semi-transparent pixels,
  * every opaque pixel uses a colour from the approved base palette, or from an extension palette
    assigned to that folder via "extra_palettes" in asset_rules.json (max 24 colours each).

Usage:
  python3 tools/art/validate_assets.py [--rules tools/art/asset_rules.json] [--root .] [files...]
Exit code 0 = all valid, 1 = violations found, 2 = configuration error.
"""
from __future__ import annotations

import argparse
import json
import sys
from dataclasses import dataclass, field
from pathlib import Path

try:
    from PIL import Image
except ImportError:  # pragma: no cover - environment problem, not a test path
    print("ERROR: Pillow is required (pip install Pillow)", file=sys.stderr)
    sys.exit(2)

MAX_REPORTED_PIXELS = 5


@dataclass
class Result:
    path: Path
    errors: list[str] = field(default_factory=list)

    @property
    def ok(self) -> bool:
        return not self.errors


def load_palette(path: Path) -> set[tuple[int, int, int]]:
    colours: set[tuple[int, int, int]] = set()
    for lineno, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1):
        line = raw.split("#", 1)[0].strip()  # '#' starts a comment
        if not line:
            continue
        if len(line) != 6:
            raise ValueError(f"{path}:{lineno}: expected RRGGBB, got '{line}'")
        colours.add((int(line[0:2], 16), int(line[2:4], 16), int(line[4:6], 16)))
    if not colours:
        raise ValueError(f"{path}: palette is empty")
    return colours


def rule_for(asset: Path, rules: list[dict], root: Path) -> dict | None:
    """Most specific rule whose path prefix covers the asset."""
    rel = asset.resolve().relative_to(root.resolve()).as_posix()
    best: tuple[int, dict] | None = None  # (prefix length, rule)
    for rule in rules:
        prefix = rule["path"].rstrip("/") + "/"
        if rel.startswith(prefix) and (best is None or len(prefix) > best[0]):
            best = (len(prefix), rule)
    return best[1] if best else None


MAX_EXTRA_PALETTE = 24  # docs/ART_BIBLE.md 4: an extension palette has at most 24 colours


def palette_for(rule: dict, base: set[tuple[int, int, int]], root: Path) -> set[tuple[int, int, int]]:
    colours = set(base)
    for extra in rule.get("extra_palettes", []):
        ext = load_palette(root / extra)
        if len(ext) > MAX_EXTRA_PALETTE:
            raise ValueError(f"{extra}: extension palette has {len(ext)} colours (max {MAX_EXTRA_PALETTE})")
        colours |= ext
    return colours


def validate_image(asset: Path, grid: int, palette: set[tuple[int, int, int]]) -> Result:
    result = Result(asset)
    try:
        with Image.open(asset) as img:
            img = img.convert("RGBA")
            width, height = img.size
            raw = img.tobytes()  # RGBA, 4 bytes per pixel (version-independent, unlike getdata)
            pixels = [tuple(raw[i:i + 4]) for i in range(0, len(raw), 4)]
    except Exception as exc:  # noqa: BLE001 - report any decode problem
        result.errors.append(f"cannot open image: {exc}")
        return result

    if width % grid or height % grid:
        result.errors.append(f"size {width}x{height} is not a multiple of the {grid}px grid")

    semi: list[str] = []
    off_palette: dict[tuple[int, int, int], str] = {}
    for index, (r, g, b, a) in enumerate(pixels):
        if a not in (0, 255):
            if len(semi) < MAX_REPORTED_PIXELS:
                semi.append(f"({index % width},{index // width}) a={a}")
            elif len(semi) == MAX_REPORTED_PIXELS:
                semi.append("...")
        if a == 255 and (r, g, b) not in palette and (r, g, b) not in off_palette:
            off_palette[(r, g, b)] = f"({index % width},{index // width})"

    if semi:
        result.errors.append("non-binary alpha at " + ", ".join(semi))
    if off_palette:
        shown = [f"#{r:02x}{g:02x}{b:02x}@{pos}" for (r, g, b), pos in list(off_palette.items())[:MAX_REPORTED_PIXELS]]
        extra = len(off_palette) - len(shown)
        result.errors.append(
            f"{len(off_palette)} colour(s) outside palette: " + ", ".join(shown) + (f" (+{extra} more)" if extra > 0 else "")
        )
    return result


def collect_assets(root: Path, rules: list[dict]) -> list[Path]:
    found: list[Path] = []
    for rule in rules:
        folder = root / rule["path"]
        if folder.is_dir():
            found.extend(sorted(folder.rglob("*.png")))
    # nested rules (e.g. characters + characters/<id>) cover the same files: check each file once
    return sorted(set(found))


def run(root: Path, rules_path: Path, files: list[Path] | None = None) -> list[Result]:
    config = json.loads(rules_path.read_text(encoding="utf-8"))
    palette = load_palette(root / config["palette"])
    rules = config["rules"]
    targets = files if files else collect_assets(root, rules)
    results: list[Result] = []
    for asset in targets:
        rule = rule_for(asset, rules, root)
        if rule is None:
            results.append(Result(asset, [f"no asset rule covers this path (see {rules_path})"]))
            continue
        results.append(validate_image(asset, int(rule["grid"]), palette_for(rule, palette, root)))
    return results


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--rules", type=Path, default=None)
    parser.add_argument("files", nargs="*", type=Path)
    args = parser.parse_args(argv)

    root: Path = args.root
    rules_path: Path = args.rules or root / "tools/art/asset_rules.json"
    try:
        results = run(root, rules_path, [f.resolve() for f in args.files] or None)
    except (OSError, ValueError, KeyError, json.JSONDecodeError) as exc:
        print(f"CONFIG ERROR: {exc}", file=sys.stderr)
        return 2

    failed = [r for r in results if not r.ok]
    for r in results:
        rel = r.path.resolve().relative_to(root.resolve()) if r.path.resolve().is_relative_to(root.resolve()) else r.path
        if r.ok:
            print(f"OK    {rel}")
        else:
            for err in r.errors:
                print(f"FAIL  {rel}: {err}")
    print(f"\nAssets checked: {len(results)}, failed: {len(failed)}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
