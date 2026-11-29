#!/usr/bin/env python3
"""Creative Director review sheets for the M1 combat art (not game assets; art/review/ is not validated).

  art/review/combat_player_review.png  player attack/dodge/hurt/death (4x), the slash effect (4x) and
                                       attack + slash composites (how the engine should layer them)
  art/review/creatures_review.png      sporeling, crypt_sporeling, spore_mother (every animation, 4x), the
                                       spore orb, and a 640x360 scene mock with player, sporelings and boss
                                       side by side at 1x plus a 2x crop (size ratios)

Usage: python3 tools/art/make_combat_review.py
"""
from __future__ import annotations

import json
from pathlib import Path

from PIL import Image, ImageDraw

from make_character_review import BG, DIM, PANEL, PIVOT_MARK, TEXT, font, grass_tile, hexrgb

ROOT = Path(__file__).resolve().parents[2]
CHAR = ROOT / "game/assets/characters"
FX = ROOT / "game/assets/effects"
S = 4
SHADOW = (13, 11, 20, 255)
# slash placement used in the composites: hitbox centre = feet + 20 px in the facing direction (M1_INTERFACES 5),
# drawn SLASH_LIFT px higher so the arc sits at sword height rather than on the ground
SLASH_REACH = 20
SLASH_LIFT = 18
FACING = {"down": (0, 1), "left": (-1, 0), "right": (1, 0), "up": (0, -1)}


def load(meta_path: Path) -> tuple[dict, dict[str, dict[str, list[Image.Image]]]]:
    meta = json.loads(meta_path.read_text(encoding="utf-8"))
    fw, fh = meta["frame_size"]
    cut: dict[str, dict[str, list[Image.Image]]] = {}
    for anim, spec in meta["animations"].items():
        sheet = Image.open(meta_path.parent / spec["file"]).convert("RGBA")
        cut[anim] = {d: [sheet.crop((f * fw, r * fh, f * fw + fw, r * fh + fh)) for f in range(spec["frames"])]
                     for r, d in enumerate(meta["directions"])}
    return meta, cut


def big(img: Image.Image, s: int = S) -> Image.Image:
    return img.resize((img.width * s, img.height * s), Image.Resampling.NEAREST)


def cell(sheet: Image.Image, d: ImageDraw.ImageDraw, fr: Image.Image, x: int, y: int, pivot, s: int = S,
         label: str = "") -> None:
    w, h = fr.width * s, fr.height * s
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=PANEL)
    sheet.alpha_composite(big(fr, s), (x, y))
    px, py = pivot
    d.line((x + px * s - 6, y + py * s, x + px * s + 6, y + py * s), fill=PIVOT_MARK)
    d.line((x + px * s, y + py * s - 6, x + px * s, y + py * s + 6), fill=PIVOT_MARK)
    if label:
        d.text((x + 4, y + 2), label, fill=DIM, font=font(14))


def grid_section(sheet, d, meta, cut, anims, x0, y0, s=S, gap=8, dir_label=True) -> tuple[int, int]:
    """Rows = directions, columns = the frames of the given animations side by side. Returns (w, h)."""
    fw = meta["frame_size"][0] * s
    left = 90 if dir_label else 0
    x = x0 + left
    for anim in anims:
        spec = meta["animations"][anim]
        d.text((x, y0), f"{anim}  {spec['frames']}f @ {spec['fps']} fps{'' if spec['loop'] else '  (no loop)'}",
               fill=TEXT, font=font(18))
        for r, direction in enumerate(meta["directions"]):
            yy = y0 + 26 + r * (fw + gap)
            if dir_label and anim == anims[0]:
                d.text((x0, yy + fw // 2 - 10), direction, fill=TEXT, font=font(18))
            for f, fr in enumerate(cut[anim][direction]):
                cell(sheet, d, fr, x + f * (fw + gap), yy, meta["pivot"], s, str(f))
        x += spec["frames"] * (fw + gap) + 30
    return x - x0, 26 + len(meta["directions"]) * (fw + gap)


def ground(w: int, h: int, seed: int = 0, stone: bool = False) -> Image.Image:
    img = Image.new("RGBA", (w, h))
    for ty in range(0, h, 32):
        for tx in range(0, w, 32):
            img.paste(grass_tile(seed + tx * 7 + ty * 13, path=stone), (tx, ty))
    return img


def shadow(img: Image.Image, x: int, y: int, rx: int, ry: int) -> None:
    px = img.load()
    for yy in range(y - ry, y + ry + 1):
        for xx in range(x - rx, x + rx + 1):
            if 0 <= xx < img.width and 0 <= yy < img.height and ((xx - x) / rx) ** 2 + ((yy - y) / ry) ** 2 <= 1 \
                    and (xx + yy) % 2 == 0:
                px[xx, yy] = SHADOW


def put(scene: Image.Image, fr: Image.Image, pivot, feet: tuple[int, int], shadow_r: tuple[int, int] | None) -> None:
    if shadow_r:
        shadow(scene, feet[0], feet[1] - 1, *shadow_r)
    scene.alpha_composite(fr, (feet[0] - pivot[0], feet[1] - pivot[1]))


# ------------------------------------------------------------------------------------------- player
def player_sheet() -> Path:
    pm, pc = load(CHAR / "player/player.json")
    sm, sc = load(FX / "slash/slash.json")
    fw = 64 * S
    W = 20 + 90 + 10 * (fw + 8) + 60 + 40
    top = 70
    sec_h = 26 + 4 * (fw + 8)
    H = top + 2 * (sec_h + 40) + (sec_h + 40) + 4 * (64 * 3 + 12) + 260
    sheet = Image.new("RGBA", (W, H), BG)
    d = ImageDraw.Draw(sheet)
    d.text((20, 18), "player - combat animations (64x64 frames, 4x, pivot (32,60) marked)  |  M1.C3 / TASK-M1-A2",
           fill=TEXT, font=font(28))
    y = top
    grid_section(sheet, d, pm, pc, ["attack", "hurt"], 20, y)
    grid_section(sheet, d, pm, pc, ["dodge"], 20 + 90 + 6 * (fw + 8) + 60, y, dir_label=False)
    y += sec_h + 40
    grid_section(sheet, d, pm, pc, ["death"], 20, y)
    d.text((20 + 90 + 5 * (fw + 8) + 40, y + 40), "death[4] lies on the ground: its bbox is 19-22 px tall\n"
           "(sprite_metrics 'height' FAIL is expected for this pose).\nLeft = mirrored right; sword in the near hand.\n"
           "Dodge = crouched dash with speed lines (i-frames 0.25 s).", fill=DIM, font=font(18))
    y += sec_h + 40
    d.text((20, y), "effects/slash - 64x64, pivot (32,32) = hitbox centre, 4 frames @ 18 fps, no loop "
                    "(0 streak, 1 sweep, 2 full arc = active hitbox, 3 dissolve)", fill=TEXT, font=font(20))
    grid_section(sheet, d, sm, sc, ["slash"], 20, y + 30)
    # composites: attack frame f + slash frame f, 3x
    cx0 = 20 + 90 + 4 * (fw + 8) + 60
    d.text((cx0, y + 30), f"composite at 3x: feet + {SLASH_REACH} px facing, drawn {SLASH_LIFT} px up "
                          "(attack frame n + slash frame n)", fill=TEXT, font=font(18))
    cw = 112
    for r, direction in enumerate(pm["directions"]):
        for f in range(4):
            sc_img = Image.new("RGBA", (cw, cw), (0, 0, 0, 0))
            sc_img.paste(ground(cw, cw, 5 + r), (0, 0))
            feet = (cw // 2, 74)
            put(sc_img, pc["attack"][direction][f], pm["pivot"], feet, (9, 2))
            fx, fy = FACING[direction]
            hx, hy = feet[0] + fx * SLASH_REACH, feet[1] + fy * SLASH_REACH - SLASH_LIFT
            sc_img.alpha_composite(sc["slash"][direction][f], (hx - 32, hy - 32))
            sheet.alpha_composite(big(sc_img, 3), (cx0 + f * (cw * 3 + 8), y + 60 + r * (cw * 3 + 8)))
    out = ROOT / "art/review/combat_player_review.png"
    sheet = sheet.crop((0, 0, W, min(H, y + 60 + 4 * (cw * 3 + 8) + 20)))
    sheet.convert("RGB").save(out, optimize=True)
    return out


# ---------------------------------------------------------------------------------------- creatures
def creatures_sheet() -> Path:
    spm, spc = load(CHAR / "sporeling/sporeling.json")
    csm, csc = load(CHAR / "crypt_sporeling/crypt_sporeling.json")
    bm, bc = load(CHAR / "spore_mother/spore_mother.json")
    pm, pc = load(CHAR / "player/player.json")
    om, oc = load(FX / "spore_orb/spore_orb.json")
    fw = 64 * S
    cs_cols = sum(s["frames"] for s in csm["animations"].values())
    W = 90 + cs_cols * (fw + 8) + len(csm["animations"]) * 30 + 40
    sec = 26 + 4 * (fw + 8)
    boss_rows = len(bm["animations"])
    bh = 128 * S
    H = 70 + 2 * (sec + 60) + 40 + boss_rows * (bh + 40) + 200 + 360 * 2 + 200
    sheet = Image.new("RGBA", (W, H), BG)
    d = ImageDraw.Draw(sheet)
    d.text((20, 18), "creatures - every animation at 4x (pivot marked)  |  sporeling, crypt_sporeling (64x64), "
                     "spore_mother (128x128, D-007 exception: CD approval pending)", fill=TEXT, font=font(28))
    y = 70
    d.text((20, y), "sporeling (Sporas) - pivot (32,60), ~28-29 px tall", fill=TEXT, font=font(22))
    grid_section(sheet, d, spm, spc, list(spm["animations"]), 20, y + 34)
    y += sec + 60
    d.text((20, y), "crypt_sporeling (Kriptasporas) - pivot (32,60), ~41 px tall, + charge_windup (extra), charge, "
                    "stunned", fill=TEXT, font=font(22))
    grid_section(sheet, d, csm, csc, list(csm["animations"]), 20, y + 34)
    y += sec + 60
    d.text((20, y), "spore_mother (Sporaanya) - 128x128, pivot (64,120), down row only; ~88 px tall (idle), "
                    "103 px at the top of slam_windup", fill=TEXT, font=font(22))
    y += 34
    for anim, spec in bm["animations"].items():
        d.text((20, y + bh // 2 - 30), f"{anim}\n{spec['frames']}f @ {spec['fps']} fps"
                                       f"{'' if spec['loop'] else chr(10) + 'no loop'}", fill=TEXT, font=font(18))
        for f, fr in enumerate(bc[anim]["down"]):
            cell(sheet, d, fr, 200 + f * (bh + 8), y, bm["pivot"], S, str(f))
        y += bh + 40
    # spore orb
    d.text((20, y), "effects/spore_orb - 16x16, pivot (8,8), 4f @ 10 fps loop (8x)", fill=TEXT, font=font(20))
    for f, fr in enumerate(oc["fly"]["down"]):
        cell(sheet, d, fr, 20 + f * (16 * 8 + 8), y + 30, om["pivot"], 8)
    y += 30 + 16 * 8 + 50

    # scene mock: player, sporeling, crypt sporeling, boss (1x) + 2x crop
    scene = ground(640, 360, 3)
    stone = ground(256, 192, 11, stone=True)
    scene.paste(stone, (352, 96))
    put(scene, pc["idle"]["right"][0], pm["pivot"], (210, 236), (9, 2))
    put(scene, spc["idle"]["left"][0], spm["pivot"], (262, 238), (8, 2))
    put(scene, csc["idle"]["left"][0], csm["pivot"], (306, 240), (11, 3))
    put(scene, bc["idle"]["down"][0], bm["pivot"], (470, 250), (34, 5))
    put(scene, pc["attack"]["up"][2], pm["pivot"], (470, 330), (9, 2))
    for i, (ox, oy) in enumerate(((432, 266), (470, 272), (508, 266))):
        scene.alpha_composite(oc["fly"]["down"][i % 4], (ox - 8, oy - 8))
    put(scene, spc["windup"]["down"][1], spm["pivot"], (120, 160), (8, 2))
    put(scene, pc["idle"]["up"][0], pm["pivot"], (120, 230), (9, 2))
    d.text((20, y), "Scene mock at 640x360 (1x, 32x32 tiles): player 49 px | sporeling 28 px | crypt sporeling 41 px | "
                    "spore_mother 88 px (+ orbs, windup flash)", fill=TEXT, font=font(20))
    sheet.alpha_composite(scene, (20, y + 30))
    crop = scene.crop((160, 120, 560, 345))
    crop2 = crop.resize((crop.width * 2, crop.height * 2), Image.Resampling.NEAREST)
    d.text((700, y), "2x crop (as on a 1280x720 screen)", fill=TEXT, font=font(20))
    sheet.alpha_composite(crop2, (700, y + 30))
    y += 30 + max(360, crop2.height) + 20
    notes = [
        "Telegraphs: sporeling windup = squat + cap flash (pink -> white, sparkles), 2f looping at 4 fps = 0.5 s; "
        "crypt charge_windup = dig in + gills flare green + dust;",
        "spore_mother slam_windup = rises 4/9/13 px, spots green -> white, mouth opens (hold last frame); "
        "volley_windup = cap swells, 3 orbs grow on the rim (left, crown, right).",
        "sprite_metrics 'height' FAILs are expected for the creatures (rule tuned for 40-56 px humanoids) and for "
        "lying/collapsed death frames.",
    ]
    for i, line in enumerate(notes):
        d.text((20, y + i * 26), line, fill=TEXT, font=font(18))
    y += len(notes) * 26 + 20
    sheet = sheet.crop((0, 0, W, y))
    out = ROOT / "art/review/creatures_review.png"
    sheet.convert("RGB").save(out, optimize=True)
    return out


def main() -> int:
    for path in (player_sheet(), creatures_sheet()):
        print(path.relative_to(ROOT))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
