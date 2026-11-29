#!/usr/bin/env python3
"""TASK-M1-A4 scale study - step 1: measure the CURRENT character / environment proportions from the real assets.

Sprites (characters, creatures, the Everflame) are measured from their opaque pixels. Tiles are fully opaque, so the
tile objects (trees, door, lamp post, barrel, crates) are regenerated with the real generator functions of
tools/art/build_tilesets.py on a flat 'N0' ground: the darkest palette colour cannot get darker, so every pixel that
differs from it belongs to the object (ground shadows stay N0 and are not counted). Houses are measured on the real
lantern_hollow map (rows x 32 px, minus the 3 px of grass above the ridge).

Output: art/source/scale_study/measurements_current.json + a Markdown table on stdout.
Usage: python3 tools/art/scale_study_measure.py
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from envlib import PAL, ROOT, T, new_tile  # noqa: E402
import build_tilesets as bt  # noqa: E402

OUT = ROOT / "art/source/scale_study/measurements_current.json"
PLAYER_H = 49  # ART_BIBLE 9: hair top -> sole, idle down frame 0 (50 with the standing lock)


def sprite_bbox(path: Path, frame: int = 0, row: int = 0, size: int = 64) -> tuple[int, int]:
    im = np.array(Image.open(path).convert("RGBA"))
    f = im[row * size:(row + 1) * size, frame * size:(frame + 1) * size, 3] > 0
    ys, xs = np.nonzero(f)
    return int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)


def tile_bbox(tile: np.ndarray) -> tuple[int, int]:
    diff = np.any(tile != np.array(PAL["N0"], dtype=np.uint8), axis=2)
    ys, xs = np.nonzero(diff)
    return int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)


def measure() -> list[dict]:
    ch = ROOT / "game/assets/characters"
    flat = lambda *a, **k: new_tile(PAL["N0"])  # noqa: E731
    rows: list[dict] = []

    def add(name: str, wh: tuple[int, int], how: str) -> None:
        w, h = wh
        rows.append({"name": name, "w": w, "h": h, "ratio": round(h / PLAYER_H, 2),
                     "tiles_h": round(h / T, 2), "how": how})

    add("player (idle, down)", sprite_bbox(ch / "player/player_idle.png"), "sprite bbox, 64x64 canvas")
    for npc in ("keeper_edra", "elder_halvard", "scout_liss"):
        add(f"NPC {npc}", sprite_bbox(ch / f"npc_{npc}/npc_{npc}_idle.png"), "sprite bbox (Halvard: with staff)")
    add("sporeling", sprite_bbox(ch / "sporeling/sporeling_idle.png"), "sprite bbox")
    add("crypt_sporeling", sprite_bbox(ch / "crypt_sporeling/crypt_sporeling_idle.png"), "sprite bbox")
    add("spore_mother (boss)", sprite_bbox(ch / "spore_mother/spore_mother_idle.png", size=128), "sprite bbox, 128x128")
    ramp_v = ["FO0", "FO1", "FO2", "FO3", "FO4"]
    add("village tree", tile_bbox(bt.canopy_tree("v0", flat(), ramp_v, 6, sparkle="FO5")), "tile 32x32, crown + trunk")
    add("forest tree", tile_bbox(bt.canopy_tree("f0", flat(), ["FO0", "FO1", "FO2", "FO3"], 6)), "tile 32x32")
    add("forest pine", tile_bbox(bt.pine_tree("f2", flat(), ["FO0", "FO0", "FO1", "FO2", "FO3"])), "tile 32x32")
    # door: the door leaf drawn into the front wall tile (compare door tile vs plain wall tile)
    door = bt.door_pieces(flat())["b"]
    wall = bt.house_wall("door", flat(), "S", "plain")
    d = np.any(door[:30] != wall[:30], axis=2)
    d[:, 22:] = False  # exclude the hanging lantern right of the door
    ys, xs = np.nonzero(d)
    add("house door (leaf + frame)", (int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)), "inside 1 wall tile")
    add("house wall face (eave -> plinth)", (32, 32 - 6), "bottom tile row: wall y=6..31")
    add("house, 3-row (roof 2 + wall 1)", (5 * 32, 3 * 32 - 3), "map lantern_hollow (11..15, 3..5)")
    add("house, 4-row (roof 3 + wall 1)", (6 * 32, 4 * 32 - 3), "map lantern_hollow (4..9, 9..12)")
    props = bt.village_props(flat)
    for name, tile in zip(("barrel", "crate stack", "haystack", "lamp post", "market crate"), props):
        add(name, tile_bbox(tile), "prop_obstacle tile 32x32")
    add("Everflame (respawn shrine)", sprite_bbox(ROOT / "game/assets/props/respawn_shrine/respawn_shrine.png"),
        "prop 64x64 (2x2 tiles)")
    return rows


def main() -> int:
    rows = measure()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps({"player_height_px": PLAYER_H, "tile": T, "items": rows}, indent=2) + "\n",
                   encoding="utf-8")
    print("| Elem | Szélesség (px) | Magasság (px) | Magasság / játékos | Tile-magasság | Mérés |")
    print("|---|---|---|---|---|---|")
    for r in rows:
        print(f"| {r['name']} | {r['w']} | {r['h']} | {r['ratio']} | {r['tiles_h']} | {r['how']} |")
    print(OUT.relative_to(ROOT))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
