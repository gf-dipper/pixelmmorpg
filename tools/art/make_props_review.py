#!/usr/bin/env python3
"""CD review sheet of the B+ props (TASK-M1-A5): art/review/props_bplus_review.png

  1. every prop (all variants / frames) at 2x on one foot line with the player (49 px) for scale,
  2. two 640x360 mocks with the NEW props on the real M1 ground tiles, shown at 2x:
     - Lámpásvölgy main square (house_9x6 main hall, house_7x5, Everflame 3x2, lamps, barrels, crates, trees),
     - forest edge (dense T block laid out like the LP rule: one tree per 2x2 cells, +-8 px hash jitter, rows offset;
       old tree, pines, rock, the crypt gate on a rock wall).
  Also writes art/review/props_bplus_<village|forest>.png (1x) for in-game comparison.

Uses the committed assets in game/assets/props (run build_world_props.py and build_houses.py first).
Ground shadows: the JSON "shadow" ellipse hint (darkened ground, like the scale study); houses cast a silhouette shadow.
Usage: python3 tools/art/make_props_review.py
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
import scale_study_lib as SL  # noqa: E402
from build_environment_review import tile_hash  # noqa: E402
from envlib import ROOT  # noqa: E402
from scale_study_build import char_prop, check_palette, compose, font, frame, render_tiles  # noqa: E402

PROPS = ROOT / "game/assets/props"
CH = ROOT / "game/assets/characters"
REV = ROOT / "art/review"
SW, SH = 640, 360
BG = (34, 32, 44)


def load(pid: str, variant: int = 0, frame_i: int = 0) -> SL.Prop:
    m = json.loads((PROPS / pid / f"{pid}.json").read_text(encoding="utf-8"))
    im = Image.open(PROPS / pid / m["variants"][variant]).convert("RGBA")
    w, h = m["size"]
    im = im.crop((frame_i * w, 0, frame_i * w + w, h))
    sh = []
    if m.get("shadow"):
        sh = [("ellipse", *m["shadow"]["ellipse"])]
    elif pid.startswith("house_"):
        sh = [("sil", 4, 3)]
    rgba = np.array(im)
    if m["pivot"][1] >= h:     # pivot on the bottom edge (houses): pad one row so compose() can index it
        rgba = np.concatenate([rgba, np.zeros((1, w, 4), dtype=np.uint8)], axis=0)
    return SL.Prop(f"{pid}_{variant}_{frame_i}", rgba, tuple(m["pivot"]), sh)


def all_items() -> list[tuple[str, SL.Prop]]:
    out = []
    for d in sorted(PROPS.iterdir()):
        jf = d / f"{d.name}.json"
        if not jf.exists():
            continue
        m = json.loads(jf.read_text(encoding="utf-8"))
        for vi, _ in enumerate(m["variants"]):
            for fi in range(m["frames"]):
                label = d.name if m["frames"] == 1 and len(m["variants"]) == 1 else \
                    f"{d.name} {'abcdefgh'[vi] if m['frames'] == 1 else fi}"
                out.append((label, load(d.name, vi, fi)))
    return out


# --------------------------------------------------------------------------------------------- mocks
VILLAGE = [
    "....,...........,...",
    "..............,.....",
    ".........,..........",
    ".....,..............",
    "..........,.........",
    "..........=======...",
    "..,.=.....=======..,",
    "....=.....=======...",
    "========================"[:20],
    "====================",
    "......,....===......",
    "...........===...,..",
]
FOREST = [   # 'T' = dense block: the old 32x32 canopy tile stays as the dark forest floor under the tree props
    "TTTTTTTTTTTTTTTTTTTT",
    "TTTTTTTTTTTTTTTTTTTT",
    "TTTTTTTTTTTTTTTTTTTT",
    "TTTTTTTTTTTT...TTTTT",
    "TTTTTTTTTTTT...TTTTT",
    "....,.....,.........",
    "....,..........,....",
    "====================",
    "====================",
    "..,......,..........",
    "...........,........",
    "......,.............",
]


def chars() -> dict[str, SL.Prop]:
    return {"player": char_prop("player", frame(CH / "player/player_idle.png")),
            "halvard": char_prop("halvard", frame(CH / "npc_elder_halvard/npc_elder_halvard_idle.png")),
            "edra": char_prop("edra", frame(CH / "npc_keeper_edra/npc_keeper_edra_idle.png")),
            "liss": char_prop("liss", frame(CH / "npc_scout_liss/npc_scout_liss_idle.png")),
            "spore": char_prop("sporeling", frame(CH / "sporeling/sporeling_idle.png"))}


def cell_foot(x: int, y: int) -> tuple[int, int]:
    return x * 32 + 16, (y + 1) * 32


def village_mock() -> np.ndarray:
    ground = render_tiles("village", VILLAGE)
    c = chars()
    placed = []
    # main hall: 9x6 block, cells x 0..8, y 0..5 -> pivot = bottom edge middle
    placed.append((load("house_9x6"), 9 * 16, 6 * 32))
    placed.append((load("respawn_shrine", 0, 1), 13 * 32 + 16, 8 * 32 - 32))
    placed.append((load("lamp_post", 0), *cell_foot(10, 4)))
    placed.append((load("lamp_post", 1), *cell_foot(17, 4)))
    placed.append((load("barrel", 0), *cell_foot(9, 5)))
    placed.append((load("barrel", 2), *cell_foot(9, 3)))
    placed.append((load("crate_stack", 0), *cell_foot(1, 7)))
    placed.append((load("produce_crate", 0), *cell_foot(6, 10)))
    placed.append((load("produce_crate", 1), *cell_foot(8, 10)))
    placed.append((load("crate", 1), *cell_foot(16, 10)))
    placed.append((load("tree_oak", 0), *cell_foot(19, 1)))
    placed.append((load("tree_old", 0), *cell_foot(14, 2)))
    placed.append((load("tree_oak", 1), *cell_foot(1, 11)))
    placed.append((load("tree_oak", 2), *cell_foot(18, 11)))
    placed.append((c["edra"], 15 * 32 + 20, 7 * 32 - 2))
    placed.append((c["halvard"], 13 * 32 + 16, 10 * 32 + 2))
    placed.append((c["player"], 11 * 32 + 16, 9 * 32 + 6))
    placed.append((c["liss"], 4 * 32 + 16, 8 * 32))
    return compose(ground, placed)[:SH]


def forest_mock() -> np.ndarray:
    ground = render_tiles("forest", FOREST)
    c = chars()
    placed = []
    # dense T block: rows -2..4, every column -> one tree per 2x2 cells (LP rule), +-8 px jitter, odd rows offset
    kinds = [("tree_oak", 0), ("tree_pine", 0), ("tree_oak", 1), ("tree_pine", 1), ("tree_oak", 2), ("tree_pine", 2)]
    for gy in range(-2, 5, 2):
        off = 1 if (gy // 2) % 2 else 0
        for gx in range(-2 + off, 22, 2):
            if gy == 4 and 12 <= gx <= 16:
                continue
            h = tile_hash(gx, gy)
            pid, v = kinds[h % len(kinds)]
            fx, fy = cell_foot(gx, gy)
            placed.append((load(pid, v), fx + (h >> 4) % 17 - 8, fy + (h >> 9) % 9 - 4))
    placed.append((load("crypt_gate"), 12 * 32 + 16, 5 * 32 + 4))
    placed.append((load("tree_old", 1), *cell_foot(17, 5)))
    placed.append((load("rock", 1), *cell_foot(4, 6)))
    placed.append((load("tree_pine", 0), *cell_foot(2, 11)))
    placed.append((load("tree_oak", 1), *cell_foot(18, 11)))
    placed.append((load("rock", 2), *cell_foot(11, 10)))
    placed.append((c["player"], 9 * 32 + 16, 8 * 32 + 4))
    placed.append((c["spore"], 13 * 32 + 16, 10 * 32 + 6))
    placed.append((c["spore"], 15 * 32 + 16, 9 * 32 + 6))
    return compose(ground, placed)[:SH]


# --------------------------------------------------------------------------------------------- sheet
def lineup_rows(items: list[tuple[str, SL.Prop]], player: SL.Prop, width: int, scale: int = 2) -> list[Image.Image]:
    rows, cur, x = [], [], 0
    gap = 8
    pw = player.rgba.shape[1]
    for label, p in items:
        w = p.rgba.shape[1]
        if cur and x + w + gap > width // scale - 10:
            rows.append(cur)
            cur, x = [], 0
        if not cur:
            cur.append(("player 49 px", player))
            x = pw + gap
        cur.append((label, p))
        x += w + gap
    if cur:
        rows.append(cur)
    out = []
    f = font(13)
    for row in rows:
        above = max(p.pivot[1] for _, p in row)
        below = max(p.rgba.shape[0] - p.pivot[1] for _, p in row)
        h = above + below + 4
        img = Image.new("RGBA", (width // scale, h), (47, 102, 51, 255))
        x = 4
        labels = []
        for label, p in row:
            im = Image.fromarray(p.rgba, "RGBA")
            img.alpha_composite(im, (x, above - p.pivot[1]))
            labels.append((x, label, p))
            x += p.rgba.shape[1] + gap
        d0 = ImageDraw.Draw(img)
        d0.line([(0, above), (img.width, above)], fill=(224, 81, 62, 255))
        big = img.resize((img.width * scale, img.height * scale), Image.Resampling.NEAREST)
        lab = Image.new("RGBA", (big.width, big.height + 38), BG + (255,))
        lab.paste(big, (0, 0))
        d = ImageDraw.Draw(lab)
        for li, (lx, label, p) in enumerate(labels):
            hgt = p.pivot[1] - int(np.nonzero(p.rgba[..., 3].any(axis=1))[0].min())
            d.text((lx * scale, big.height + 3 + 17 * (li % 2)), f"{label} ({hgt}px)", fill=(220, 216, 236), font=f)
        out.append(lab)
    return out


def main() -> int:
    REV.mkdir(parents=True, exist_ok=True)
    vil, fo = village_mock(), forest_mock()
    for name, arr in (("village", vil), ("forest", fo)):
        check_palette(arr, name)
        Image.fromarray(arr).save(REV / f"props_bplus_{name}.png", optimize=True)
    items = all_items()
    player = char_prop("player", frame(CH / "player/player_idle.png"))
    width = 1600
    rows = lineup_rows(items, player, width)
    pad = 24
    f_h, f_m = font(30, True), font(18)
    mocks = [Image.fromarray(a).resize((SW * 2, SH * 2), Image.Resampling.NEAREST) for a in (vil, fo)]
    H = pad + 50 + sum(r.height + 10 for r in rows) + 40 + sum(m.height + 44 for m in mocks) + pad
    sheet = Image.new("RGB", (width, H), BG)
    d = ImageDraw.Draw(sheet)
    d.text((pad, pad), "B+ propok (TASK-M1-A5, GDD D-017) – 2x, közös talpvonal (piros) a játékossal", fill=(236, 232, 244),
           font=f_h)
    y = pad + 50
    for r in rows:
        sheet.paste(r.convert("RGB"), (0, y))
        y += r.height + 10
    y += 20
    for title, m in (("Lámpásvölgy főtere – 640x360 mock, 2x (Gyűlésház house_9x6, Örökmécses 3x2, lámpák, öreg fa)", mocks[0]),
                     ("Erdőszél – 640x360 mock, 2x (sűrű T-tömb: 2x2 cellánként egy fa, ±8 px; kriptakapu; öreg fa)", mocks[1])):
        d.text((pad, y), title, fill=(255, 214, 120), font=f_m)
        y += 30
        sheet.paste(m, ((width - m.width) // 2, y))
        y += m.height + 14
    sheet.save(REV / "props_bplus_review.png", optimize=True)
    print("art/review/props_bplus_review.png", sheet.size)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
