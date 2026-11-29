#!/usr/bin/env python3
"""NPC review sheet for the Creative Director: art/review/npcs_review.png (not a game asset).

Shows every NPC idle frame at 6x (pivot marked) next to the player for scale, the measured height, and a 2x crop of
the village mock (build/previews/map_lantern_hollow.png, made by build_environment_review.py) with the NPCs in place.
Usage: python3 tools/art/make_npc_review.py
"""
from __future__ import annotations

import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
BG = (34, 32, 44, 255)
PANEL = (52, 50, 66, 255)
TEXT = (236, 232, 244, 255)
DIM = (160, 156, 180, 255)
MARK = (255, 158, 199, 255)
NPCS = ["keeper_edra", "elder_halvard", "scout_liss"]
S = 6


def font(size: int) -> ImageFont.ImageFont:
    try:
        return ImageFont.load_default(size=size)
    except TypeError:
        return ImageFont.load_default()


def frames(path: Path, n: int) -> list[Image.Image]:
    im = Image.open(path).convert("RGBA")
    return [im.crop((i * 64, 0, i * 64 + 64, 64)) for i in range(n)]


def bbox_h(fr: Image.Image) -> tuple[int, int]:
    b = fr.getbbox()
    return (b[3] - b[1], b[1]) if b else (0, 0)


def main() -> int:
    npcs = {e["id"]: e for e in json.loads((ROOT / "game/data/world/npcs.json").read_text(encoding="utf-8"))["entries"]}
    f_big, f_mid, f_small = font(26), font(18), font(15)
    cell = 64 * S
    W = 40 + (len(NPCS) * 2 + 1) * (cell + 16)
    H = 90 + cell + 120 + 30 + 352 * 2 // 2 * 2 + 40
    sheet = Image.new("RGBA", (W, H), BG)
    d = ImageDraw.Draw(sheet)
    d.text((20, 18), "NPC review - idle (down, 2 frames, 2 fps), 64x64, pivot (32,60), shown at 6x", fill=TEXT, font=f_big)
    x = 20
    y = 80
    items = [("player (scale ref.)", frames(ROOT / "game/assets/characters/player/player_idle.png", 1))]
    for nid in NPCS:
        meta = json.loads((ROOT / f"game/assets/characters/npc_{nid}/npc_{nid}.json").read_text(encoding="utf-8"))
        items.append((nid, frames(ROOT / f"game/assets/characters/npc_{nid}/{meta['animations']['idle']['file']}",
                                  meta["animations"]["idle"]["frames"])))
    for name, frs in items:
        for i, fr in enumerate(frs):
            sheet.paste(PANEL, (x, y, x + cell, y + cell))
            sheet.alpha_composite(fr.resize((cell, cell), Image.Resampling.NEAREST), (x, y))
            px, py = x + 32 * S, y + 60 * S
            d.line((px - 8, py, px + 8, py), fill=MARK)
            d.line((px, py - 8, px, py + 8), fill=MARK)
            d.text((x + 6, y + 4), f"{i}", fill=DIM, font=f_small)
            h, top = bbox_h(fr)
            d.text((x, y + cell + 6), f"{name}" if i == 0 else "", fill=TEXT, font=f_mid)
            d.text((x, y + cell + 30), f"bbox height {h}px (top y={top})", fill=DIM, font=f_small)
            x += cell + 16
    y += cell + 60
    for i, nid in enumerate(NPCS):
        brief = npcs[nid]["visual_brief"]
        d.text((20, y + i * 20), f"{nid}: {brief[:150]}{'...' if len(brief) > 150 else ''}", fill=DIM,
               font=f_small)
    y += 80
    mock = ROOT / "build/previews/map_lantern_hollow.png"
    if mock.exists():
        im = Image.open(mock).convert("RGBA")
        crop = im.crop((17 * 32, 10 * 32 + 8, 17 * 32 + 640, 10 * 32 + 8 + 352)).resize((1280, 704), Image.Resampling.NEAREST)
        d.text((20, y), "In the village (2x crop of the environment mock; the Everflame shrine, Edra at (21,13), Halvard at "
                        "(22,18), Liss at (36,13) by the stream, the player at (19,15))", fill=TEXT, font=f_mid)
        sheet = sheet.crop((0, 0, max(W, 1320), y + 40 + 704 + 20))
        bg = Image.new("RGBA", sheet.size, BG)
        bg.alpha_composite(sheet)
        bg.alpha_composite(crop, (20, y + 34))
        sheet = bg
    out = ROOT / "art/review/npcs_review.png"
    sheet.save(out, optimize=True)
    print(out.relative_to(ROOT))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
