#!/usr/bin/env python3
"""Assemble the environment review sheet from the REAL maps and the tileset JSONs (docs/ART_BIBLE.md 7.1).

The placement logic here is the reference implementation of the tileset contract (docs/specs/M1_INTERFACES.md 3):
  * list value   -> one of the variants, picked by a deterministic hash of the tile coordinate,
  * 9-slice dict -> key from the 4 side neighbours (+ diagonals for the inner-corner extension keys), where
                    "same" = same semantic name or one listed in connects_with; outside the map counts as same;
                    a missing key falls back to "c"; nine_slice_variants (optional) add hash-picked variants.
  * marker glyphs (P E L B N < > W) and S stand on the legend ground; P is on path, the others take path when at
    least 2 side neighbours are path (or they sit on the map edge next to a path) - same as the World Designer's
    notes in legend.json.
It also checks coverage: every semantic name used on a biome's maps must exist in that biome's tileset.

Outputs:
  art/review/environment_review.png      - 4 biomes: 20x11-tile 1x mock (640x352) + 2x crop, player in scene
  build/previews/map_<location>.png      - full maps at 1x (not committed)
Usage: python3 tools/art/build_environment_review.py [--check]   (--check: coverage only, exit 1 on gaps)
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
from envlib import ROOT, T, nine_key, resolve_key  # noqa: E402

DATA = ROOT / "game/data/world"
MARKERS = set("PELBN<>W")
BG = (34, 32, 44, 255)
TEXT = (236, 232, 244, 255)
DIM = (160, 156, 180, 255)

# review crops: location -> (x0, y0) of the 20x11 window, the player tile, and the 2x crop centre tile
CROPS = {
    "lantern_hollow": {"origin": (14, 8), "player": (19, 15), "zoom": (20, 13)},
    "whispering_wilds": {"origin": (4, 19), "player": (16, 24), "zoom": (15, 25)},
    "spore_crypt": {"origin": (10, 7), "player": (20, 12), "zoom": (19, 11)},
    "mycelium_sanctum": {"origin": (0, 2), "player": (10, 9), "zoom": (10, 7)},
}


def font(size: int) -> ImageFont.ImageFont:
    try:
        return ImageFont.load_default(size=size)
    except TypeError:
        return ImageFont.load_default()


def tile_hash(x: int, y: int, salt: int = 0) -> int:
    h = (x * 73856093) ^ (y * 19349663) ^ (salt * 83492791)
    return (h ^ (h >> 13)) & 0x7FFFFFFF


class Tileset:
    def __init__(self, biome: str) -> None:
        d = ROOT / "game/assets/tiles" / biome
        self.meta = json.loads((d / f"{biome}_tiles.json").read_text(encoding="utf-8"))
        self.img = Image.open(d / self.meta["image"]).convert("RGBA")
        self.tiles: dict = self.meta["tiles"]
        self.connects: dict = self.meta.get("connects_with", {})
        self.variants: dict = self.meta.get("nine_slice_variants", {})

    def crop(self, cell: list[int]) -> Image.Image:
        x, y = cell
        return self.img.crop((x * T, y * T, x * T + T, y * T + T))


def load_map(loc: dict) -> list[str]:
    path = DATA / loc["map_file"].replace("res://data/world/", "")
    return [ln for ln in path.read_text(encoding="utf-8").splitlines() if ln]


def resolve_underlying(rows: list[str]) -> list[list[str]]:
    h, w = len(rows), len(rows[0])
    out = [list(r) for r in rows]

    def is_path(x: int, y: int) -> bool:
        return 0 <= x < w and 0 <= y < h and rows[y][x] in "=Pb"

    for y in range(h):
        for x in range(w):
            ch = rows[y][x]
            if ch not in MARKERS and ch != "S":
                continue
            if ch == "P":
                out[y][x] = "="
                continue
            n = sum(is_path(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            edge = x in (0, w - 1) or y in (0, h - 1)
            inward = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                      if 0 <= x + dx < w and 0 <= y + dy < h]
            if n >= 2 or (edge and any(is_path(ix, iy) for ix, iy in inward)) or (ch == "S" and n >= 1):
                out[y][x] = "="
            else:
                out[y][x] = "."
    return out


def render_map(loc: dict, legend: dict, ts: Tileset, problems: list[str]) -> tuple[Image.Image, list[str]]:
    rows = load_map(loc)
    grid = resolve_underlying(rows)
    h, w = len(grid), len(grid[0])
    img = Image.new("RGBA", (w * T, h * T))
    names = [[legend[grid[y][x]] for x in range(w)] for y in range(h)]
    for y in range(h):
        for x in range(w):
            name = names[y][x]
            spec = ts.tiles.get(name)
            if spec is None:
                problems.append(f"{loc['id']}: '{name}' at ({x},{y}) missing from the {loc['biome']} tileset")
                continue
            if isinstance(spec, list):
                cell = spec[tile_hash(x, y) % len(spec)]
            else:
                fam = {name, *ts.connects.get(name, [])}

                def same(dx: int, dy: int) -> bool:
                    nx, ny = x + dx, y + dy
                    if not (0 <= nx < w and 0 <= ny < h):
                        return True
                    return names[ny][nx] in fam

                key = nine_key({"N": same(0, -1), "S": same(0, 1), "W": same(-1, 0), "E": same(1, 0),
                                "NW": same(-1, -1), "NE": same(1, -1), "SW": same(-1, 1), "SE": same(1, 1)})
                key = resolve_key(spec, key)
                options = ts.variants.get(name, {}).get(key, [spec[key]])
                cell = options[tile_hash(x, y, 7) % len(options)]
            img.paste(ts.crop(cell), (x * T, y * T))
    # props
    shrine = ROOT / "game/assets/props/respawn_shrine/respawn_shrine.png"
    portal = ROOT / "game/assets/props/victory_portal/victory_portal.png"
    done = set()
    for y in range(h):
        for x in range(w):
            if rows[y][x] == "S" and (x, y) not in done and shrine.exists():
                done |= {(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)}
                im = Image.open(shrine).convert("RGBA")
                img.alpha_composite(im, (x * T, y * T))
            if rows[y][x] == "W" and portal.exists():
                im = Image.open(portal).convert("RGBA")
                frame = 1 if loc["id"] == "mycelium_sanctum" else 0
                img.alpha_composite(im.crop((frame * T, 0, frame * T + T, T)), (x * T, y * T))
    return img, rows


def char_frame(path: Path, col: int = 0, row: int = 0) -> Image.Image | None:
    if not path.exists():
        return None
    im = Image.open(path).convert("RGBA")
    return im.crop((col * 64, row * 64, col * 64 + 64, row * 64 + 64))


def place_char(img: Image.Image, frame: Image.Image, tx: int, ty: int) -> None:
    """Pivot (32,60) on the tile's foot point (centre x, 4 px above the bottom)."""
    fx, fy = tx * T + 16, ty * T + 28
    # dithered ground shadow (the engine draws a real one, ART_BIBLE 5.)
    sh = Image.new("RGBA", img.size, (0, 0, 0, 0))
    px = sh.load()
    for dy in range(-3, 4):
        for dx in range(-9, 10):
            if (dx / 9.5) ** 2 + (dy / 3.5) ** 2 <= 1 and (dx + dy) % 2 == 0:
                if 0 <= fx + dx < img.width and 0 <= fy + dy + 1 < img.height:
                    px[fx + dx, fy + dy + 1] = (13, 11, 20, 255)
    img.alpha_composite(sh)
    img.alpha_composite(frame, (fx - 32, fy - 60))


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args(argv)
    legend = json.loads((DATA / "legend.json").read_text(encoding="utf-8"))["tiles"]
    locations = json.loads((DATA / "locations.json").read_text(encoding="utf-8"))["entries"]
    npcs = json.loads((DATA / "npcs.json").read_text(encoding="utf-8"))["entries"]
    problems: list[str] = []
    rendered = {}
    prev = ROOT / "build/previews"
    prev.mkdir(parents=True, exist_ok=True)
    player = char_frame(ROOT / "game/assets/characters/player/player_idle.png")
    for loc in locations:
        ts = Tileset(loc["biome"])
        img, rows = render_map(loc, legend, ts, problems)
        for npc in npcs:
            if npc["location"] == loc["id"]:
                fr = char_frame(ROOT / f"game/assets/characters/npc_{npc['id']}/npc_{npc['id']}_idle.png")
                if fr is not None:
                    place_char(img, fr, *npc["spawn_tile"])
        if player is not None:
            place_char(img, player, *CROPS[loc["id"]]["player"])
        img.save(prev / f"map_{loc['id']}.png")
        rendered[loc["id"]] = img
    for p in problems:
        print("MISSING", p)
    if args.check:
        return 1 if problems else 0

    f_big, f_mid, f_small = font(26), font(18), font(15)
    pad, mock_w, mock_h, lab = 24, 640, 352, 34
    W = pad * 3 + mock_w * 2
    H = 70 + len(locations) * (mock_h + lab + pad) + 60
    sheet = Image.new("RGBA", (W, H), BG)
    d = ImageDraw.Draw(sheet)
    d.text((pad, 18), "Environment review - M1 tilesets on the real maps (32x32 tiles, 1x = internal 640x360)",
           fill=TEXT, font=f_big)
    y = 70
    for loc in locations:
        img = rendered[loc["id"]]
        cx, cy = CROPS[loc["id"]]["origin"]
        mock = img.crop((cx * T, cy * T, cx * T + 20 * T, cy * T + 11 * T))
        zx, zy = CROPS[loc["id"]]["zoom"]
        x0 = min(max(0, zx * T + 16 - 160), img.width - 320)
        y0 = min(max(0, zy * T + 16 - 88), img.height - 176)
        zoom = img.crop((x0, y0, x0 + 320, y0 + 176)).resize((640, 352), Image.Resampling.NEAREST)
        d.text((pad, y), f"{loc['id']} (biome: {loc['biome']}) - 1x, 20x11 tiles from ({cx},{cy})",
               fill=TEXT, font=f_mid)
        d.text((pad * 2 + mock_w, y), "2x crop (as on a 1280x720 screen)", fill=DIM, font=f_mid)
        sheet.alpha_composite(mock, (pad, y + lab))
        sheet.alpha_composite(zoom, (pad * 2 + mock_w, y + lab))
        # mark the 2x crop on the 1x mock
        rx, ry = pad + x0 - cx * T, y + lab + y0 - cy * T
        d.rectangle((rx, ry, rx + 320, ry + 176), outline=(255, 158, 199, 255))
        y += mock_h + lab + pad
    notes = ["Placement = reference rule (ART_BIBLE 7.1): lists hash-picked, 9-slice by side neighbours (+diagonal inner "
             "corners), connects_with groups, map edge counts as same.",
             "Shadows under the characters are dithered stand-ins for the engine's ellipse. Pink frame = the 2x crop area."]
    for i, n in enumerate(notes):
        d.text((pad, y + i * 22), n, fill=DIM, font=f_small)
    out = ROOT / "art/review/environment_review.png"
    sheet.save(out, optimize=True)
    print(out.relative_to(ROOT))
    return 1 if problems else 0


if __name__ == "__main__":
    raise SystemExit(main())
