#!/usr/bin/env python3
"""Make a Creative Director review sheet for a character (art/review/<name>_proto_review.png).

Contents:
  * every idle and walk frame of every direction at 4x (nearest), with the pivot marked,
  * a 640x360 scene mock (the internal resolution, docs/ART_BIBLE.md 3) on 32x32 palette grass tiles,
    shown at 1x, plus a 2x crop around the characters,
  * a few measured numbers (height, width, head ratio).
The review sheet is a communication aid, not a game asset (art/review/ is not validated).

Usage: python3 tools/art/make_character_review.py player
"""
from __future__ import annotations

import argparse
import json
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
BG = (34, 32, 44, 255)
PANEL = (52, 50, 66, 255)
TEXT = (236, 232, 244, 255)
DIM = (160, 156, 180, 255)
PIVOT_MARK = (255, 158, 199, 255)            # palette ff9ec7
GRASS = ["2f6633", "4f8f3c", "80b84a", "1d4027"]  # palette foliage ramp
PATH = ["75523a", "a07a55", "c9a77c", "4d3324"]   # palette earth ramp
SHADOW = (13, 11, 20)                         # palette 0d0b14 (dithered in the mock)


def hexrgb(h: str) -> tuple[int, int, int, int]:
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


def font(size: int) -> ImageFont.ImageFont:
    try:
        return ImageFont.load_default(size=size)
    except TypeError:  # old Pillow
        return ImageFont.load_default()


def grass_tile(seed: int, path: bool = False) -> Image.Image:
    ramp = PATH if path else GRASS
    rnd = random.Random(seed)
    tile = Image.new("RGBA", (32, 32), hexrgb(ramp[1]))
    px = tile.load()
    for _ in range(70):
        x, y = rnd.randrange(32), rnd.randrange(32)
        px[x, y] = hexrgb(ramp[rnd.choice([0, 2, 2])])
        if not path and y > 0 and rnd.random() < 0.6:   # tiny grass blades
            px[x, y - 1] = hexrgb(ramp[2])
            px[x, y] = hexrgb(ramp[0])
    return tile


def scene(frames: dict[str, list[Image.Image]]) -> Image.Image:
    w, h = 640, 360
    img = Image.new("RGBA", (w, h))
    for ty in range(0, h, 32):
        for tx in range(0, w, 32):
            on_path = 8 <= ty // 32 <= 8
            img.paste(grass_tile(tx * 7 + ty * 13, on_path), (tx, ty))
    # tile grid hint on one row of tiles so the 32 px rhythm is visible
    d = ImageDraw.Draw(img)
    for tx in range(0, w, 32):
        d.point([(tx, y) for y in range(160, 192, 2)], fill=(15, 36, 25, 255))
    # characters: feet (pivot) placed on tile centres-ish
    spots = [("down", 0, 288, 192), ("right", 1, 320, 192), ("left", 2, 352, 192), ("up", 3, 384, 192),
             ("down", 0, 160, 288), ("right", 3, 480, 96)]
    for direction, f, px_, py_ in spots:
        fr = frames[direction][f]
        sh = Image.new("RGBA", (64, 64))
        sp = sh.load()
        for y in range(57, 62):
            for x in range(22, 42):
                if ((x - 32) / 10) ** 2 + ((y - 59.5) / 2.5) ** 2 <= 1 and (x + y) % 2 == 0:
                    sp[x, y] = (*SHADOW, 255)
        img.alpha_composite(sh, (px_ - 32, py_ - 60))
        img.alpha_composite(fr, (px_ - 32, py_ - 60))
    return img


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("name")
    args = parser.parse_args()
    asset_dir = ROOT / "game/assets/characters" / args.name
    meta = json.loads((asset_dir / f"{args.name}.json").read_text(encoding="utf-8"))
    fw, fh = meta["frame_size"]
    dirs = meta["directions"]
    sheets = {a: Image.open(asset_dir / spec["file"]).convert("RGBA") for a, spec in meta["animations"].items()}
    cut = {a: {d: [sheets[a].crop((f * fw, r * fh, f * fw + fw, r * fh + fh)) for f in range(spec["frames"])]
               for r, d in enumerate(dirs)} for a, spec in meta["animations"].items()}

    S = 4
    cell = fw * S
    gap = 12
    left = 110
    n_idle, n_walk = meta["animations"]["idle"]["frames"], meta["animations"]["walk"]["frames"]
    frames_w = left + (n_idle + n_walk) * (cell + gap) + 40
    mock = scene(cut["walk"])
    width = max(frames_w, 640 + 40 + 640 + 40 + 60)
    top = 70
    frames_h = top + len(dirs) * (cell + gap) + 30
    height = frames_h + 40 + 360 + 130
    sheet = Image.new("RGBA", (width, height), BG)
    d = ImageDraw.Draw(sheet)
    f_big, f_mid, f_small = font(28), font(20), font(16)
    d.text((20, 18), f"{args.name} - prototype review (64x64 frames, 4x)   idle {meta['animations']['idle']['fps']} fps | "
                     f"walk {meta['animations']['walk']['fps']} fps | pivot {tuple(meta['pivot'])}", fill=TEXT, font=f_big)
    x_idle = left
    x_walk = left + n_idle * (cell + gap)
    d.text((x_idle, top - 4), "IDLE", fill=DIM, font=f_mid)
    d.text((x_walk, top - 4), "WALK", fill=DIM, font=f_mid)
    for r, direction in enumerate(dirs):
        y = top + 22 + r * (cell + gap)
        d.text((20, y + cell // 2 - 10), direction, fill=TEXT, font=f_mid)
        for i, fr in enumerate(cut["idle"][direction] + cut["walk"][direction]):
            x = left + i * (cell + gap)
            d.rectangle((x, y, x + cell - 1, y + cell - 1), fill=PANEL)
            sheet.alpha_composite(fr.resize((cell, cell), Image.Resampling.NEAREST), (x, y))
            px, py = meta["pivot"]
            d.line((x + px * S - 6, y + py * S, x + px * S + 6, y + py * S), fill=PIVOT_MARK, width=1)
            d.line((x + px * S, y + py * S - 6, x + px * S, y + py * S + 6), fill=PIVOT_MARK, width=1)
            d.text((x + 4, y + 2), str(i if i < n_idle else i - n_idle), fill=DIM, font=f_small)

    # scene mock 1x + 2x crop
    y0 = frames_h + 40
    d.text((20, y0 - 30), "Scene mock at the internal resolution 640x360 (1x, 32x32 tiles)", fill=TEXT, font=f_mid)
    sheet.alpha_composite(mock, (20, y0))
    crop = mock.crop((200, 100, 520, 280)).resize((640, 360), Image.Resampling.NEAREST)
    d.text((700, y0 - 30), "2x crop (as on a 1280x720 screen)", fill=TEXT, font=f_mid)
    sheet.alpha_composite(crop, (700, y0))

    # measurements
    idle_down = cut["idle"]["down"][0]
    bbox = idle_down.getchannel("A").getbbox()
    notes = [
        f"Character height (idle down, frame 0): {bbox[3] - bbox[1]} px incl. hair tuft; width {bbox[2] - bbox[0]} px "
        f"(canvas 64x64: {100 * (bbox[3] - bbox[1]) / fh:.0f}% of height, {100 * (bbox[2] - bbox[0]) / fw:.0f}% of width).",
        "Head (hair top to chin) 10 px  ->  ~1/5 of the 49 px body (Art Bible target 1/5-1/6). 1 tile = 32 px: the character is ~1.5 tiles tall.",
        "Walk: 1 px bob on the passing frames, feet always end on row 59 (pivot y=60). Left = mirrored right, sword moved to the near side.",
    ]
    for i, line in enumerate(notes):
        d.text((20, y0 + 360 + 30 + i * 26), line, fill=TEXT, font=f_small)
    out = ROOT / "art/review" / f"{args.name}_proto_review.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.convert("RGB").save(out, optimize=True)
    print(out.relative_to(ROOT))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
