#!/usr/bin/env python3
"""Build the unique M1 props (docs/specs/M1_INTERFACES.md 3, docs/ART_BIBLE.md 7.3).

  game/assets/props/respawn_shrine/respawn_shrine.png        64x64  the Everflame (2x2 'S' block), static frame
  game/assets/props/respawn_shrine/respawn_shrine_anim.png   256x64 optional: 4 flame frames (frame 0 = static)
  game/assets/props/victory_portal/victory_portal.png        64x32  2 frames of 32x32: inactive | active

Base palette only, binary alpha, light from the upper left. Deterministic.
Usage: python3 tools/art/build_props.py [--preview]
"""
from __future__ import annotations

import argparse
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from envlib import PAL, ROOT, Layer, bayer, ellipse_mask, rect_mask, rng  # noqa: E402

P = PAL


def cyl(lay: Layer, x0: int, x1: int, y0: int, y1: int, ramp: list[str]) -> None:
    """Vertical cylinder lit from the left: ramp light -> dark across x."""
    w = x1 - x0 + 1
    for i in range(w):
        t = i / max(1, w - 1)
        idx = 0 if t < 0.2 else 1 if t < 0.55 else 2 if t < 0.85 else 3
        for y in range(y0, y1 + 1):
            lay.set(x0 + i, y, P[ramp[idx]])


def flame(lay: Layer, cx: int, base_y: int, f: int, scale: float = 1.0) -> None:
    """Teardrop flame, 4 animation phases (sway + height)."""
    sway = [0, 1, 0, -1][f]
    height = [13, 15, 12, 14][f] * scale
    width = 6.5 * scale
    for y in range(int(base_y - height), base_y + 1):
        t = (base_y - y) / height          # 0 at the base, 1 at the tip
        half = width * math.sqrt(max(0.0, 1 - t)) * (0.55 + 0.45 * math.sin(math.pi * min(1, t * 1.6 + 0.2)))
        off = sway * t * t * 2
        for x in range(int(cx - half - 1), int(cx + half + 2)):
            d = abs(x + 0.5 - (cx + off)) / max(half, 0.6)
            if d > 1:
                continue
            if d < 0.35 and t < 0.55:
                c = "FX3"
            elif d < 0.6 and t < 0.8:
                c = "GD4"
            elif d < 0.85:
                c = "GD3"
            else:
                c = "RD3"
            lay.set(x, y, P[c])


def shrine_frame(f: int) -> np.ndarray:
    W = H = 64
    yy, xx = np.mgrid[0:H, 0:W]
    # --- dais (round stone platform) with a front face
    dais = Layer(W, H)
    top = ellipse_mask(W, H, 32, 46, 27, 13)
    face = ellipse_mask(W, H, 32, 50, 27, 13) & ~top & (yy > 46)
    dais.fill(face, P["SN1"])
    dais.col[face & (xx > 44)] = P["SN0"]
    dais.col[face & (xx < 18)] = P["SN2"]
    for x in range(8, 58, 7):   # block joints on the front face
        dais.col[face & (xx == x)] = P["SN0"]
    dais.fill(top, P["SN2"])
    dais.col[top & ~ellipse_mask(W, H, 32.5, 46.5, 26, 12)] = P["SN1"]
    dais.col[top & ~ellipse_mask(W, H, 31, 45, 26.5, 12.5) & (xx + yy < 70)] = P["SN3"]
    # bronze inlay ring + lantern sigils
    ring = ellipse_mask(W, H, 32, 46, 20, 9.5) & ~ellipse_mask(W, H, 32, 46, 19, 8.5)
    dais.col[ring] = P["GD1"]
    dais.col[ring & (xx < 30) & (yy < 46)] = P["GD2"]
    for a in range(8):
        ang = a * math.pi / 4 + math.pi / 8
        x, y = int(32 + math.cos(ang) * 23.5), int(46 + math.sin(ang) * 11)
        dais.set(x, y, P["GD2"])
        dais.set(x + 1, y, P["GD1"])
    # warm light pool on the dais (dithered, binary alpha)
    glow_in = ellipse_mask(W, H, 32, 45, 15, 7)
    glow_out = ellipse_mask(W, H, 32, 45, 19, 9) & ~glow_in
    b = bayer(H, W)
    dais.col[top & glow_in & (b < 0.55)] = P["GD2"]
    dais.col[top & glow_in & (b < 0.2)] = P["GD3"]
    dais.col[top & glow_out & (b < 0.25)] = P["GD1"]
    dais = dais.with_outline(P["SN0"])

    # --- pillar
    pil = Layer(W, H)
    cyl(pil, 27, 37, 26, 46, ["SN3", "SN2", "SN1", "SN0"])
    for x in (30, 33):
        pil.col[27:46, x] = P["SN1"]
    pil.col[27:46, 28] = P["SN4"]
    # base block
    shaft_base = rect_mask(W, H, 24, 43, 40, 48)
    pil.fill(shaft_base, P["SN2"])
    pil.col[43, 24:41] = P["SN3"]
    pil.col[48, 24:41] = P["SN0"]
    pil.col[44:48, 40] = P["SN0"]
    pil.col[44:48, 24] = P["SN3"]
    # capital
    cap = rect_mask(W, H, 23, 23, 41, 27)
    pil.fill(cap, P["SN2"])
    pil.col[23, 23:42] = P["SN4"]
    pil.col[27, 23:42] = P["SN0"]
    # warm light on the pillar's left side
    pil.col[28:42, 27][::2] = P["GD2"]
    pil = pil.with_outline(P["SN0"])

    # --- bronze fire basket (brazier cage) on the capital: back rim, flame, front bars
    back = Layer(W, H)
    for x in range(23, 42):
        back.set(x, 13, P["GD1"])
    back = back.with_outline(P["GD0"])
    fl = Layer(W, H)
    flame(fl, 32, 22, f, 1.3)
    r = rng("embers", f)
    for _ in range(4):   # embers above the flame
        fl.set(int(r.integers(25, 40)), int(r.integers(0, 5)), P["GD4"] if r.random() < 0.5 else P["RD3"])
    fl_o = fl.with_outline(P["RD2"])
    front = Layer(W, H)
    for i, x in enumerate(range(23, 42, 6)):
        lean = 0 if x == 32 else (1 if x < 32 else -1)
        for y in range(14, 23):
            xx_ = x + (lean if y > 19 else 0)
            front.set(xx_, y, P["GD3"] if x < 30 else P["GD2"] if x < 36 else P["GD1"])
    for x in range(22, 43):   # front rim (lit left) and bottom band
        front.set(x, 14, P["GD3"] if x < 31 else P["GD2"])
    for x in range(24, 41):
        front.set(x, 22, P["GD2"] if x < 31 else P["GD1"])
        front.set(x, 23, P["GD1"])
    front = front.with_outline(P["GD0"])
    # soft warm halo around the flame (sparse dither on transparent pixels only)
    halo = Layer(W, H)
    hm = ellipse_mask(W, H, 32, 12, 16, 12) & ~ellipse_mask(W, H, 32, 12, 11, 9) & (bayer(H, W) < 0.1)
    halo.fill(hm, P["GD3"])

    out = Layer(W, H)
    for lay in (halo, dais, pil, back, fl_o, front):
        out = lay.over(out)
    return out.to_rgba()


def portal_frame(active: bool) -> np.ndarray:
    W = H = 32
    yy, xx = np.mgrid[0:H, 0:W]
    b = bayer(H, W)
    out = Layer(W, H)
    # floor rune circle (only visible when active)
    if active:
        ring = ellipse_mask(W, H, 16, 25, 14, 6) & ~ellipse_mask(W, H, 16, 25, 12.5, 5)
        out.fill(ring, P["GD3"])
        out.col[ring & (xx > 18)] = P["GD2"]
        pool = ellipse_mask(W, H, 16, 25, 11, 4.5) & (b < 0.35)
        out.fill(pool, P["GD2"])
        out.fill(ellipse_mask(W, H, 16, 25, 7, 3) & (b < 0.5), P["GD3"])
    # pedestal
    ped = Layer(W, H)
    ped.fill(rect_mask(W, H, 11, 17, 20, 27), P["SN1"])
    ped.col[17:28, 11] = P["SN2"]
    ped.col[17:28, 20] = P["SN0"]
    ped.fill(rect_mask(W, H, 9, 15, 22, 17), P["SN2"])
    ped.col[15, 9:23] = P["SN3"]
    ped.col[17, 9:23] = P["SN0"]
    ped.fill(rect_mask(W, H, 9, 27, 22, 29), P["SN2"])
    ped.col[27, 9:23] = P["SN3"]
    ped.col[29, 9:23] = P["SN0"]
    # carved lantern sigil on the pedestal front
    for (x, y) in ((15, 20), (16, 20), (14, 21), (17, 21), (14, 22), (17, 22), (15, 23), (16, 23), (15, 24), (16, 24)):
        ped.set(x, y, P["GD2"] if active else P["SN0"])
    if not active:   # mycelium strands still cling to the dead altar
        for (x, y) in ((10, 18), (10, 19), (11, 20), (11, 21), (21, 16), (21, 17), (20, 18), (19, 24), (20, 25)):
            ped.set(x, y, P["N5"])
    ped = ped.with_outline(P["N1"])
    # lantern
    lan = Layer(W, H)
    lan.fill(rect_mask(W, H, 12, 5, 19, 14), P["GD1"])
    lan.col[5, 12:20] = P["GD2"]
    lan.col[14, 12:20] = P["GD0"]
    lan.fill(rect_mask(W, H, 13, 3, 18, 4), P["GD1"])
    lan.set(15, 2, P["GD2"])
    lan.set(16, 2, P["GD1"])
    glass = rect_mask(W, H, 13, 7, 18, 13)
    if active:
        lan.col[glass] = P["GD3"]
        lan.col[rect_mask(W, H, 14, 8, 17, 12)] = P["GD4"]
        lan.col[rect_mask(W, H, 15, 9, 16, 11)] = P["FX3"]
    else:
        lan.col[glass] = P["N1"]
        lan.col[rect_mask(W, H, 13, 7, 13, 13)] = P["N2"]
        lan.set(15, 12, P["N3"])
    lan.col[7:14, 15][::3] = P["GD0"] if not active else P["GD3"]
    lan = lan.with_outline(P["GD0"])
    out = ped.over(out)
    out = lan.over(out)
    if active:   # light rays (dithered, binary alpha)
        for (x, y) in ((8, 6), (23, 6), (6, 10), (25, 10), (9, 2), (22, 2), (11, 0), (20, 0), (5, 14), (26, 14)):
            out.set(x, y, P["GD4"] if (x + y) % 3 else P["GD3"])
    return out.to_rgba()


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--preview", action="store_true")
    args = ap.parse_args(argv)
    sdir = ROOT / "game/assets/props/respawn_shrine"
    pdir = ROOT / "game/assets/props/victory_portal"
    sdir.mkdir(parents=True, exist_ok=True)
    pdir.mkdir(parents=True, exist_ok=True)
    frames = [shrine_frame(f) for f in range(4)]
    Image.fromarray(frames[0], "RGBA").save(sdir / "respawn_shrine.png", optimize=True)
    Image.fromarray(np.concatenate(frames, axis=1), "RGBA").save(sdir / "respawn_shrine_anim.png", optimize=True)
    portal = np.concatenate([portal_frame(False), portal_frame(True)], axis=1)
    Image.fromarray(portal, "RGBA").save(pdir / "victory_portal.png", optimize=True)
    for p in (sdir / "respawn_shrine.png", sdir / "respawn_shrine_anim.png", pdir / "victory_portal.png"):
        print(p.relative_to(ROOT))
    if args.preview:
        prev = ROOT / "build/previews"
        prev.mkdir(parents=True, exist_ok=True)
        for p in (sdir / "respawn_shrine_anim.png", pdir / "victory_portal.png"):
            im = Image.open(p)
            bg = Image.new("RGBA", (im.width * 6, im.height * 6), (60, 90, 60, 255))
            bg.alpha_composite(im.resize(bg.size, Image.Resampling.NEAREST))
            bg.save(prev / f"{p.stem}_x6.png")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
