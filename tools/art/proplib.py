#!/usr/bin/env python3
"""B+ environment props (GDD D-017, docs/specs/M1_SCALE_BPLUS.md 2) - final M1 drawing library.

Every function returns RGBA numpy arrays drawn in the M1 house style (tools/art/envlib.py): base palette only
(studio_base.hex), binary alpha, light from the upper left, a coloured sel-out outline per layer (lit side one ramp step
softer, shadow side the darkest step), 1 px texture density. Nothing is upscaled. Everything is deterministic (seeds
from crc32 of text keys).

Pivot convention (ART_BIBLE 7.6): the pivot is the point of the image that sits on the bottom edge of the footprint
(the y-sort line). The foot line of the object is the pixel row just above the pivot (pivot_y - 1); roots, steps and
rune light may reach 1-3 px below it.

Used by tools/art/build_world_props.py (all props), tools/art/build_houses.py (house_<w>x<h>) and
tools/art/make_props_review.py (review sheet and mocks).
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from envlib import PAL, RAMP_OF, Layer, bayer, blob_field, darker, ellipse_mask, lighter, rect_mask, rng  # noqa: E402

P = PAL
LIGHT = np.array([-0.55, -0.65, 0.52])
LIGHT = LIGHT / np.linalg.norm(LIGHT)
Colour = tuple[int, int, int]


# ============================================================================================ basics
def c3(v) -> Colour:
    return tuple(int(x) for x in v)


def selout(lay: Layer, steps: int = 2, darkest_below: bool = True) -> Layer:
    """Sel-out outline (1 px, 4-neighbourhood) composited under the layer.
    Outline pixels on the top/left of the shape take the touching fill colour `steps` darker (soft, lit side);
    pixels on the bottom/right take the darkest step of the touching ramp (shadow side)."""
    out = Layer(lay.w, lay.h)
    on = lay.on
    h, w = lay.h, lay.w
    # (dy, dx) = where the outline pixel is relative to the fill pixel
    for dy, dx, lit in ((-1, 0, True), (0, -1, True), (1, 0, False), (0, 1, False)):
        src = np.zeros_like(on)
        ys = slice(max(0, -dy), h - max(0, dy))
        yd = slice(max(0, dy), h - max(0, -dy))
        xs = slice(max(0, -dx), w - max(0, dx))
        xd = slice(max(0, dx), w - max(0, -dx))
        src[yd, xd] = on[ys, xs]
        new = src & ~on & ~out.on
        for y, x in zip(*np.nonzero(new)):
            c0 = c3(lay.col[y - dy, x - dx])
            ramp = RAMP_OF[c0]
            if lit or not darkest_below:
                c = darker(c0, steps)
            else:
                c = ramp[0]
            out.set(x, y, c)
    return lay.over(out)


def stack(layers: list[Layer]) -> Layer:
    out = Layer(layers[0].w, layers[0].h)
    for lay in layers:
        out = lay.over(out)
    return out


def quant(val: np.ndarray, n: int, noise: np.ndarray | None = None, amp: float = 0.0) -> np.ndarray:
    v = val * (n - 0.001)
    if noise is not None:
        v = v + (noise - 0.5) * amp
    return np.clip(v, 0, n - 1).astype(int)


def leaf_noise(key: str, h: int, w: int, smooth: int = 1) -> np.ndarray:
    """Clumpy 0..1 noise (2-3 px blobs) used instead of Bayer dither on foliage: reads as leaves, not as a screen."""
    s = max(h, w)
    s = int(math.ceil(s / 4.0)) * 4
    return blob_field(rng("leafnoise", key), smooth, s)[:h, :w]


def shade_px(lay: Layer, mask: np.ndarray, steps: int = 1) -> None:
    for y, x in zip(*np.nonzero(mask & lay.on)):
        lay.col[y, x] = darker(c3(lay.col[y, x]), steps)


def light_px(lay: Layer, mask: np.ndarray, steps: int = 1) -> None:
    for y, x in zip(*np.nonzero(mask & lay.on)):
        lay.col[y, x] = lighter(c3(lay.col[y, x]), steps)


def line(lay: Layer, x0: float, y0: float, x1: float, y1: float, c: Colour, width: int = 1) -> None:
    n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
    for i in range(n + 1):
        t = i / max(1, n)
        x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
        for k in range(width):
            lay.set(int(round(x)) + k, int(round(y)), c)


def to_rgba(lay: Layer) -> np.ndarray:
    return lay.to_rgba()


# ============================================================================================= trees
OAK_RAMP = ["FO0", "FO1", "FO2", "FO3", "FO4"]
FOREST_RAMP = ["FO0", "FO1", "FO2", "FO3"]


def bark_trunk(W: int, H: int, cx: float, top: int, foot: int, tw: int, key: str, flare: int = 4,
               roots: int = 2, gnarl: float = 0.0, moss: bool = False) -> Layer:
    """Trunk seen from the front, lit from the left: 4-step wood ramp across x, vertical bark furrows,
    a root flare at the foot. gnarl > 0 bends the trunk (old tree)."""
    r = rng("bark", key)
    lay = Layer(W, H)
    wd = ["WD3", "WD2", "WD2", "WD1", "WD1", "WD0"]
    for y in range(top, foot + 1):
        bend = gnarl * math.sin((y - top) / max(1, foot - top) * math.pi * 1.3 + 0.4)
        f = 0
        if y > foot - flare:
            f = int(round((y - (foot - flare)) * 0.75))
        x0 = int(round(cx - tw / 2 + bend)) - f
        x1 = int(round(cx + tw / 2 + bend)) - 1 + f
        for x in range(x0, x1 + 1):
            t = (x - x0 + 0.5) / max(1, x1 - x0 + 1)
            lay.set(x, y, P[wd[min(len(wd) - 1, int(t * len(wd)))]])
    # bark furrows: long vertical dark streaks with light ridges on their left
    for _ in range(max(3, tw)):
        x = int(r.integers(int(cx - tw / 2) + 1, int(cx + tw / 2)))
        y0 = int(r.integers(top, max(top + 1, foot - 6)))
        ln = int(r.integers(4, 10))
        for k in range(ln):
            y = y0 + k
            if y > foot - 2:
                break
            bend = gnarl * math.sin((y - top) / max(1, foot - top) * math.pi * 1.3 + 0.4)
            xx = int(round(x + bend))
            if lay.on[y, xx]:
                lay.col[y, xx] = darker(c3(lay.col[y, xx]))
                if xx - 1 >= 0 and lay.on[y, xx - 1] and k % 2 == 0:
                    lay.col[y, xx - 1] = lighter(c3(lay.col[y, xx - 1]))
    # roots spreading on the ground
    for side in (-1, 1):
        for k in range(roots):
            x = cx + side * (tw / 2 + flare * 0.75 - 1 - k * 3)
            y = foot - 2 - k
            ln = int(r.integers(4, 8)) - k
            for i in range(ln):
                c = P["WD2"] if side < 0 else P["WD1"]
                lay.set(int(round(x)), y, c)
                if i < ln // 2:
                    lay.set(int(round(x)), y + 1, P["WD1"])
                x += side
                if i % 2 == 1:
                    y += 1
                    if y > foot + 2:
                        break
    if moss:
        mm = lay.on & (blob_field(rng("trunkmoss", key), 1, max(W, H))[:H, :W] < 0.18)
        ys, xs = np.nonzero(mm)
        for y, x in zip(ys, xs):
            if x < cx:
                lay.col[y, x] = P["FO3"] if (x + y) % 3 else P["FO2"]
    return lay


def crown_clusters(r: np.random.Generator, lobes: list[tuple[float, float, float, float]], sp: float,
                   rc: float) -> list[tuple[float, float, float]]:
    """Leaf-cluster centres inside a union of ellipse lobes (cx, cy, rx, ry)."""
    out = []
    ys = [lb[1] - lb[3] for lb in lobes]
    ye = [lb[1] + lb[3] for lb in lobes]
    xs = [lb[0] - lb[2] for lb in lobes]
    xe = [lb[0] + lb[2] for lb in lobes]
    y = min(ys)
    row = 0
    while y <= max(ye):
        x = min(xs) + (sp / 2 if row % 2 else 0)
        while x <= max(xe):
            jx, jy = x + r.uniform(-sp * 0.28, sp * 0.28), y + r.uniform(-sp * 0.22, sp * 0.22)
            for (lx, ly, rx, ry) in lobes:
                if ((jx - lx) / max(1, rx - rc * 0.55)) ** 2 + ((jy - ly) / max(1, ry - rc * 0.55)) ** 2 <= 1:
                    out.append((jx, jy, rc * r.uniform(0.82, 1.18)))
                    break
            x += sp
        y += sp * 0.8
        row += 1
    return out


def leafy_crown(W: int, H: int, key: str, lobes: list[tuple[float, float, float, float]], ramp: list[str],
                sp: float = 8.0, sparkle: str | None = None, warm_tips: bool = True) -> Layer:
    """Broadleaf crown: a dark core mass, then leaf clusters (sphere-lit, darkest first, brightest last) with a
    crease shadow on their lower-right, leaf-shaped highlight flecks on the lit side, sel-out outline."""
    r = rng("crown", key)
    cols = [P[c] for c in ramp]
    n = len(cols)
    yy, xx = np.mgrid[0:H, 0:W]
    # global crown sphere (bounding ellipse of the lobes)
    gx0 = min(lb[0] - lb[2] for lb in lobes)
    gx1 = max(lb[0] + lb[2] for lb in lobes)
    gy0 = min(lb[1] - lb[3] for lb in lobes)
    gy1 = max(lb[1] + lb[3] for lb in lobes)
    gcx, gcy, grx, gry = (gx0 + gx1) / 2, (gy0 + gy1) / 2, (gx1 - gx0) / 2, (gy1 - gy0) / 2
    nx, ny = (xx + 0.5 - gcx) / grx, (yy + 0.5 - gcy) / gry
    nz = np.sqrt(np.clip(1 - nx * nx - ny * ny, 0, 1))
    glam = np.clip(nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2], 0, 1)
    ln = leaf_noise(key, H, W)
    rc = sp * 0.82
    core = np.zeros((H, W), dtype=bool)
    for (lx, ly, rx, ry) in lobes:
        core |= ((xx + 0.5 - lx) / (rx - rc * 0.5)) ** 2 + ((yy + 0.5 - ly) / (ry - rc * 0.5)) ** 2 <= 1
    crown = Layer(W, H)
    lv = quant(glam * 0.45, 2, ln, 0.6)
    crown.fill(core, cols[0])
    crown.col[core & (lv >= 1)] = cols[1]
    centres = crown_clusters(r, lobes, sp, rc)
    lit_of = []
    for (sx, sy, sr) in centres:
        g = float(glam[int(np.clip(sy, 0, H - 1)), int(np.clip(sx, 0, W - 1))])
        lit_of.append(g)
    order = np.argsort(np.array(lit_of) + np.array([c[1] for c in centres]) * 0.004)
    for idx in order:
        sx, sy, sr = centres[idx]
        g = lit_of[idx]
        ang = np.arctan2(yy + 0.5 - sy, xx + 0.5 - sx)
        rad = np.hypot(xx + 0.5 - sx, yy + 0.5 - sy)
        ph = r.uniform(0, 2 * math.pi)
        rr = sr * (0.86 + 0.1 * np.sin(3 * ang + ph) + 0.06 * np.sin(5 * ang + ph * 2))
        m = rad <= rr
        if not m.any():
            continue
        dx, dy = (xx + 0.5 - sx) / sr, (yy + 0.5 - sy) / sr
        z = np.sqrt(np.clip(1 - dx * dx - dy * dy, 0, 1))
        llam = np.clip(dx * LIGHT[0] + dy * LIGHT[1] + z * LIGHT[2], 0, 1)
        val = 0.78 * g + 0.46 * llam - 0.2
        lvl = quant(np.clip(val, 0, 1), n, ln, 0.55)
        # crease: the cluster's lower-right rim darkens what is already there (separates overlapping clusters)
        crease = (rad <= rr + 1.3) & ~m & crown.on & ((xx + 0.5 - sx) * 0.6 + (yy + 0.5 - sy) > 0)
        crown.col[crease] = cols[0] if g < 0.5 else cols[1]
        for i in range(n):
            crown.fill(m & (lvl == i), cols[i])
        # leaf flecks on the lit upper-left rim of the cluster
        if g > 0.35:
            rim = m & (rad > rr - 2.2) & ((xx + 0.5 - sx) + (yy + 0.5 - sy) < -sr * 0.5) & (ln > 0.45)
            for y, x in zip(*np.nonzero(rim)):
                crown.col[y, x] = lighter(c3(crown.col[y, x]))
    # scattered single dark leaf gaps and a few holes to the dark core
    hole = crown.on & (ln < 0.06) & core
    crown.col[hole] = cols[0]
    if sparkle:   # a few sunlit leaf tips on the brightest clusters only (2 px leaves, not single dots)
        sp_m = crown.on & (glam > 0.75) & (leaf_noise(key + "sp", H, W, 1) > 0.97)
        sp_m &= np.roll(sp_m, 1, 1) | np.roll(sp_m, -1, 1)
        crown.col[sp_m & (crown.col[..., 1] >= cols[-1][1])] = P[sparkle]
    _ = warm_tips
    return selout(crown, 1)


def oak(key: str, W: int, H: int, crown_h: int, crown_w: int, lobes_rel: list[tuple[float, float, float, float]],
        trunk_w: int = 9, ramp: list[str] | None = None, sparkle: str | None = "FO5", branches: int = 3) -> tuple[np.ndarray, tuple[int, int]]:
    """Deciduous tree on a W x H canvas. lobes_rel: (cx, cy, rx, ry) as fractions of (crown_w, crown_h), crown top at y=1.
    Returns (rgba, pivot). The pivot is (W/2, H - 4): the trunk foot sits on the cell bottom."""
    ramp = ramp or OAK_RAMP
    pivot = (W // 2, H - 4)
    foot = pivot[1] - 1
    cx = W / 2
    x0 = cx - crown_w / 2
    lobes = [(x0 + a * crown_w, 1 + b * crown_h, c * crown_w, d * crown_h) for (a, b, c, d) in lobes_rel]
    crown = leafy_crown(W, H, key, lobes, ramp, sp=8.5 if W >= 80 else 8.0, sparkle=sparkle)
    crown_bot = max(int(lb[1] + lb[3]) for lb in lobes)
    trunk = bark_trunk(W, H, cx, int(crown_bot - crown_h * 0.35), foot, trunk_w, key, flare=4)
    # branches forking into the crown's lower part (visible in the gaps)
    br = Layer(W, H)
    r = rng("branch", key)
    for i in range(branches):
        side = -1 if i % 2 == 0 else 1
        sx, sy = cx + side * (trunk_w / 2 - 1), crown_bot - crown_h * 0.3 + r.uniform(-3, 3)
        ex, ey = sx + side * r.uniform(8, 14), sy - r.uniform(8, 14)
        line(br, sx, sy, ex, ey, P["WD2"] if side < 0 else P["WD1"], 2)
    # crown shadow on the trunk (top part darker)
    yy, xx = np.mgrid[0:H, 0:W]
    shade_px(trunk, yy < crown_bot + 4)
    shade_px(trunk, (yy < crown_bot + 1) & (bayer(H, W) < 0.5))
    trunk = selout(stack([br, trunk]), 1)
    return stack([trunk, crown]).to_rgba(), pivot


def pine(key: str, W: int, H: int, top: int, tiers: int, base_w: float, ramp: list[str] | None = None,
         trunk_vis: int = 10, snowless_tip: bool = True) -> tuple[np.ndarray, tuple[int, int]]:
    """Conifer: stacked drooping branch tiers (front view), chevron needle courses, the tier above casts a shadow
    band on the tier below, lit left / dark right. Pivot (W/2, H - 4)."""
    ramp = ramp or ["FO0", "FO1", "FO2", "FO3", "FO4"]
    cols = [P[c] for c in ramp]
    n = len(cols)
    r = rng("pine", key)
    pivot = (W // 2, H - 4)
    foot = pivot[1] - 1
    cx = W / 2 - 0.5
    f_bot = foot - trunk_vis
    fh = f_bot - top
    yy, xx = np.mgrid[0:H, 0:W]
    ln = leaf_noise("pine" + key, H, W)
    lay = Layer(W, H)
    bounds = []
    for i in range(tiers):
        # tier i: 0 = top. Tiers overlap: each starts ~45% up inside the previous one.
        frac_b = (i + 1) / tiers
        yb = top + fh * (0.18 + 0.82 * frac_b)
        yt = top if i == 0 else top + fh * (0.18 + 0.82 * i / tiers) - fh / tiers * 0.75
        hw = (base_w / 2) * (0.34 + 0.66 * frac_b)
        bounds.append((yt, yb, hw))
    for i in range(tiers):           # top tier last so it overlaps the one below
        pass
    for i in reversed(range(tiers)):
        yt, yb, hw = bounds[i]
        t = np.clip((yy + 0.5 - yt) / max(1.0, yb - yt), 0, 1)
        half = hw * (0.06 + 0.94 * t ** 0.9)
        d = np.abs(xx + 0.5 - cx)
        # drooping tips along the lower edge: scallops
        k = max(3, int(hw / 4.5))
        ph = r.uniform(0, math.pi)
        scal = 2.6 * np.abs(np.sin((xx + 0.5 - cx) / max(1, hw) * k * math.pi / 2 + ph))
        tipdrop = 2.5 * (d / max(1.0, hw)) ** 2
        m = (d <= half) & (yy + 0.5 >= yt) & (yy + 0.5 <= yb + tipdrop - scal)
        # ragged side edge
        m &= ~((d > half - 1.5) & (ln < 0.3))
        rel = (xx + 0.5 - cx) / np.maximum(half, 1)
        val = 0.66 - rel * 0.34 - t * 0.32 + (0.1 if i == 0 else 0)
        # chevron needle courses (down-and-out strokes)
        chev = ((yy + 0.5 - yt) - d * 0.55) % 4.0
        course = (chev < 1.0) & (t > 0.12)
        lvl = quant(np.clip(val, 0, 1), n, ln, 0.5)
        lvl = np.where(course, np.maximum(lvl - 1, 0), lvl)
        lvl = np.where(((chev > 2.6) & (chev < 3.4)) & (rel < -0.1) & (ln > 0.55), np.minimum(lvl + 1, n - 1), lvl)
        if i < tiers - 1:
            pass
        # shadow cast by this tier's lower edge on the tier below (already drawn)
        sh = np.zeros_like(m)
        sh[3:, :] = m[:-3, :]
        sh &= ~m & lay.on
        shade_px(lay, sh)
        for j in range(n):
            lay.fill(m & (lvl == j), cols[j])
        # underside darkness of the tier
        under = m & (yy + 0.5 > yb + tipdrop - scal - 2.2)
        shade_px(lay, under)
    tip = int(round(cx))
    lay.set(tip, top - 1, cols[3] if snowless_tip else P["N6"])
    lay.set(tip, top - 2, cols[2])
    lay = selout(lay, 1)
    trunk = bark_trunk(W, H, cx + 0.5, f_bot - 8, foot, max(5, W // 11), "pt" + key, flare=3, roots=1)
    yy2 = np.mgrid[0:H, 0:W][0]
    shade_px(trunk, yy2 < f_bot + 3)
    trunk = selout(trunk, 1)
    return stack([trunk, lay]).to_rgba(), pivot


# ======================================================================================== small props
def wood_cyl(lay: Layer, x0: int, x1: int, y0: int, y1: int, ramp: list[str]) -> None:
    w = x1 - x0 + 1
    for i in range(w):
        t = (i + 0.5) / w
        idx = min(len(ramp) - 1, int(t * len(ramp)))
        for y in range(y0, y1 + 1):
            lay.set(x0 + i, y, P[ramp[idx]])


def lantern_box(W: int, H: int, x0: int, y0: int, w: int, h: int, lit: bool = True, roof: bool = True) -> Layer:
    """Small iron-and-brass lantern, (x0, y0) = top-left of the glass box. Glass glows warm when lit."""
    lay = Layer(W, H)
    x1, y1 = x0 + w - 1, y0 + h - 1
    if lit:
        lay.fill(rect_mask(W, H, x0, y0, x1, y1), P["GD3"])
        lay.fill(rect_mask(W, H, x0 + 1, y0 + 1, x1 - 1, y1 - 1), P["GD4"])
        cx = (x0 + x1) // 2
        lay.fill(rect_mask(W, H, cx, y0 + h // 3, cx + (1 if w > 5 else 0), y1 - 2), P["FX3"])
        lay.col[y1 - 1, x0 + 1:x1] = P["GD3"]
    else:
        lay.fill(rect_mask(W, H, x0, y0, x1, y1), P["N1"])
        lay.col[y0 + 1:y1, x0 + 1] = P["N2"]
    # frame: corner posts (iron), top + bottom bands (brass)
    lay.col[y0:y1 + 1, x0] = P["ST1"]
    lay.col[y0:y1 + 1, x1] = P["ST0"]
    if w >= 7:
        lay.col[y0:y1 + 1, (x0 + x1) // 2 + 1] = P["ST1"] if not lit else P["GD2"]
    lay.col[y1, x0:x1 + 1] = P["GD1"]
    lay.col[y1 + 1, x0 + 1:x1] = P["GD0"]
    if roof:
        lay.fill(rect_mask(W, H, x0 - 1, y0 - 2, x1 + 1, y0 - 1), P["GD1"])
        lay.col[y0 - 2, x0 - 1:x1 + 1] = P["GD2"]
        lay.fill(rect_mask(W, H, x0 + 1, y0 - 4, x1 - 1, y0 - 3), P["GD1"])
        lay.col[y0 - 4, x0 + 1:x1 - 1] = P["GD2"]
        lay.set((x0 + x1) // 2, y0 - 5, P["GD1"])
    return selout(lay, 2)


# --------------------------------------------------------------------------------------- lamp post
def lamp_post(variant: int) -> tuple[np.ndarray, tuple[int, int]]:
    """Village street lamp, 32 x 64, pivot (16, 60). 0: lantern on the post top, 1: shepherd's crook with a
    hanging lantern, 2: lantern on the top with a banner ribbon. Height 57-59 px."""
    W, H = 32, 64
    pv = (16, 60)
    foot = pv[1] - 1
    lay = Layer(W, H)
    # stone foot: two stepped blocks
    lay.fill(rect_mask(W, H, 10, foot - 4, 21, foot), P["SN2"])
    lay.col[foot - 4, 10:22] = P["SN3"]
    lay.col[foot - 4:foot + 1, 10] = P["SN3"]
    lay.col[foot - 3:foot + 1, 21] = P["SN1"]
    lay.col[foot, 11:22] = P["SN1"]
    lay.col[foot - 2, 15] = P["SN1"]
    lay.fill(rect_mask(W, H, 12, foot - 7, 19, foot - 5), P["SN2"])
    lay.col[foot - 7, 12:20] = P["SN4"]
    lay.col[foot - 6:foot - 4, 19] = P["SN1"]
    base = selout(lay, 1)
    post = Layer(W, H)
    top = foot - 57 + (2 if variant == 1 else 0)
    p_top = top + (14 if variant != 1 else 4)
    wood_cyl(post, 14, 17, p_top, foot - 8, ["WD3", "WD2", "WD1", "WD0"])
    for y in range(p_top + 3, foot - 8, 7):   # iron bands
        post.col[y, 14:18] = P["ST1"]
        post.col[y, 14] = P["ST2"]
    layers = [base]
    if variant == 1:
        # crook: the post bends right at the top, the lantern hangs from the hook
        crook = Layer(W, H)
        pts = [(15, p_top), (15, p_top - 1), (16, p_top - 2), (17, p_top - 3), (18, p_top - 3), (19, p_top - 3),
               (20, p_top - 3), (21, p_top - 2), (22, p_top - 1), (22, p_top)]
        for (x, y) in pts:
            crook.set(x, y, P["WD2"])
            crook.set(x, y + 1, P["WD1"])
        crook.set(22, p_top + 2, P["ST1"])
        crook.set(22, p_top + 3, P["ST1"])
        post = stack([post, crook])
        layers += [selout(post, 1), lantern_box(W, H, 20, p_top + 8, 6, 9)]
    else:
        layers.append(selout(post, 1))
        # bracket under the lantern
        br = Layer(W, H)
        br.fill(rect_mask(W, H, 12, p_top - 1, 19, p_top), P["ST1"])
        br.col[p_top - 1, 12:20] = P["ST2"]
        br.set(11, p_top - 2, P["ST1"])
        br.set(20, p_top - 2, P["ST0"])
        layers.append(selout(br, 1))
        layers.append(lantern_box(W, H, 12, top + 5, 8, 9))
        if variant == 2:
            rib = Layer(W, H)
            for i in range(9):
                rib.set(18 + i // 2, p_top + 4 + i, P["RD2"] if i % 3 else P["RD3"])
                rib.set(19 + i // 2, p_top + 4 + i, P["RD1"])
            rib.set(13, p_top + 4, P["RD2"])
            for i in range(5):
                rib.set(13 - i // 2, p_top + 5 + i, P["RD2"])
            layers.insert(-1, selout(rib, 1))
    return stack(layers).to_rgba(), pv


# --------------------------------------------------------------------------------------- barrels etc.
def barrel(variant: int) -> tuple[np.ndarray, tuple[int, int]]:
    """Oak barrel, 32 x 48, pivot (16, 46). ~34 px tall, 24 px wide. 0: lid, 1: open with water, 2: lid + sack."""
    W, H = 32, 48
    pv = (16, 46)
    foot = pv[1] - 1
    h, w = 33, 24
    top = foot - h + 1
    cx = W / 2
    yy, xx = np.mgrid[0:H, 0:W]
    lid_ry = 4.5
    body = ellipse_mask(W, H, cx, (top + foot) / 2 + 1, w / 2, h * 0.74) & (yy >= top + lid_ry) & (yy <= foot)
    lay = Layer(W, H)
    rel = (xx + 0.5 - (cx - w / 2)) / w
    stave_r = ["WD3", "WD3", "WD2", "WD2", "WD2", "WD1", "WD1", "WD0"]
    for y, x in zip(*np.nonzero(body)):
        lay.set(x, y, P[stave_r[min(7, int(rel[y, x] * 8))]])
    # stave joints
    for sx in (cx - 8, cx - 3, cx + 2, cx + 7):
        m = body & (np.abs(xx + 0.5 - sx) < 0.5)
        shade_px(lay, m)
    # bulge highlight
    light_px(lay, body & (rel > 0.14) & (rel < 0.24) & (yy > top + 9) & (yy < foot - 8))
    # iron hoops
    for hy in (top + 11, top + 12, foot - 7, foot - 6):
        m = body & (yy == hy)
        lay.col[m] = P["ST1"]
        lay.col[m & (rel < 0.3)] = P["ST2"]
        lay.col[m & (rel > 0.8)] = P["ST0"]
    for hy in (top + 11, foot - 7):
        lay.col[body & (yy == hy) & (rel > 0.2) & (rel < 0.24)] = P["ST3"]
    # rivets
    for hy in (top + 12, foot - 6):
        lay.set(int(cx - 6), hy, P["ST3"])
    lid = ellipse_mask(W, H, cx, top + lid_ry, w / 2, lid_ry)
    inner = ellipse_mask(W, H, cx, top + lid_ry + 0.5, w / 2 - 2, lid_ry - 1.3)
    if variant == 1:
        lay.fill(lid, P["WD2"])
        lay.col[lid & (xx < cx - 6)] = P["WD3"]
        lay.col[inner] = P["WA1"]
        lay.col[inner & (yy <= top + lid_ry)] = P["WA2"]
        lay.col[inner & (yy == int(top + lid_ry)) & (xx > cx - 5) & (xx < cx - 1)] = P["WA4"]
        lay.col[inner & (yy == int(top + lid_ry - 1)) & (xx > cx - 7) & (xx < cx - 4)] = P["WA3"]
    else:
        lay.fill(lid, P["WD3"])
        lay.col[lid & ~inner] = P["WD2"]
        lay.col[lid & ~inner & (xx < cx - 4) & (yy < top + lid_ry)] = P["EA4"]
        for x in (cx - 4, cx + 1, cx + 6):
            lay.col[inner & (np.abs(xx + 0.5 - x) < 0.5)] = P["WD2"]
        lay.col[lid & (yy >= top + lid_ry * 1.75)] = P["WD1"]
    out = selout(lay, 2)
    if variant == 2:   # burlap sack slumped against the barrel's right side
        sack = Layer(W, H)
        sm = ellipse_mask(W, H, cx + 9, foot - 6, 7, 7) & (yy <= foot)
        sack.fill(sm, P["EA3"])
        sack.col[sm & (xx + yy > cx + 9 + foot - 6 + 2)] = P["EA2"]
        sack.col[sm & (xx + yy < cx + 9 + foot - 6 - 5)] = P["EA4"]
        sack.fill(rect_mask(W, H, int(cx + 7), foot - 15, int(cx + 10), foot - 12), P["EA3"])
        sack.col[foot - 12, int(cx + 7):int(cx + 11)] = P["WD1"]
        for (x, y) in ((cx + 6, foot - 8), (cx + 8, foot - 4), (cx + 11, foot - 7)):
            sack.set(int(x), int(y), P["EA2"])
        out = stack([out, selout(sack, 2)])
    return out.to_rgba(), pv


def crate_layer(W: int, H: int, x0: int, foot: int, w: int, h: int, mark: str | None = None, td: int | None = None) -> Layer:
    """Plank crate: top face seen from above (td px deep) + front face with frame and diagonal brace."""
    td = td or max(5, h // 4)
    y0 = foot - h + 1
    lay = Layer(W, H)
    x1 = x0 + w - 1
    # top face: planks running left-right
    lay.fill(rect_mask(W, H, x0, y0, x1, y0 + td - 1), P["WD3"])
    for y in range(y0 + 2, y0 + td - 1, 3):
        lay.col[y, x0 + 1:x1] = P["WD2"]
    lay.col[y0, x0:x1 + 1] = P["EA4"]
    lay.col[y0:y0 + td, x0] = P["EA4"]
    lay.col[y0:y0 + td, x1] = P["WD2"]
    # front face
    fy0 = y0 + td
    lay.fill(rect_mask(W, H, x0, fy0, x1, foot), P["WD2"])
    for y in range(fy0 + 4, foot - 1, 4):
        lay.col[y, x0 + 3:x1 - 2] = P["WD1"]
    # frame: lit left post, dark right post, top + bottom rails
    lay.col[fy0:foot + 1, x0:x0 + 3] = P["WD3"]
    lay.col[fy0:foot + 1, x0 + 2] = P["WD2"]
    lay.col[fy0:foot + 1, x1 - 2:x1 + 1] = P["WD1"]
    lay.col[fy0, x0:x1 + 1] = P["WD1"]
    lay.col[fy0 + 1:fy0 + 3, x0 + 3:x1 - 2] = P["WD3"]
    lay.col[foot - 2:foot + 1, x0 + 3:x1 - 2] = P["WD1"]
    lay.col[foot - 2, x0 + 3:x1 - 2] = P["WD2"]
    fh = foot - 2 - (fy0 + 3)
    if mark is None:
        for k in range(fh):            # diagonal brace
            x = x0 + 3 + int(k * (w - 8) / max(1, fh))
            lay.col[fy0 + 3 + k, x:x + 2] = P["WD3"]
            lay.col[fy0 + 3 + k, x + 2] = P["WD1"]
    elif mark == "lantern":           # stencilled lantern mark of the village
        mx, my = x0 + w // 2 - 2, fy0 + 3 + fh // 2 - 3
        for (dx, dy) in ((1, 0), (2, 0), (0, 1), (3, 1), (0, 2), (3, 2), (0, 3), (3, 3), (1, 4), (2, 4), (1, 1), (2, 2)):
            lay.set(mx + dx, my + dy, P["GD2"] if dy < 3 else P["GD1"])
    # nails
    for (x, y) in ((x0 + 1, fy0 + 1), (x1 - 1, fy0 + 1), (x0 + 1, foot - 1), (x1 - 1, foot - 1)):
        lay.set(x, y, P["ST2"])
    return selout(lay, 2)


def crate(variant: int) -> tuple[np.ndarray, tuple[int, int]]:
    """Single crate, 32 x 48, pivot (16, 46). 28 wide, ~31 px tall. 0: brace, 1: lantern mark + rope."""
    W, H = 32, 48
    pv = (16, 46)
    foot = pv[1] - 1
    lay = crate_layer(W, H, 2, foot, 28, 31, mark="lantern" if variant == 1 else None)
    if variant == 1:
        rope = Layer(W, H)
        y0 = foot - 30
        for y in range(y0, y0 + 8):
            rope.set(9, y, P["EA3"] if y % 2 else P["EA2"])
        for x in range(4, 28):
            rope.set(x, y0 + 8, P["EA3"] if x % 2 else P["EA2"])
        lay = stack([lay, selout(rope, 1)])
    return lay.to_rgba(), pv


def crate_stack(variant: int) -> tuple[np.ndarray, tuple[int, int]]:
    """48 x 48, pivot (24, 46). ~40-44 px tall. 0: big crate + small crate, 1: crate + sacks, 2: two crates + barrel lid."""
    W, H = 48, 48
    pv = (24, 46)
    foot = pv[1] - 1
    layers = []
    if variant in (0, 2):
        big = crate_layer(W, H, 4, foot, 32, 28)
        small = crate_layer(W, H, 18, foot - 28 + 7, 22, 20, mark="lantern")
        side = crate_layer(W, H, 34, foot, 12, 18, td=4) if variant == 2 else None
        layers = [big, small] if side is None else [side, big, small]
    else:
        big = crate_layer(W, H, 3, foot, 30, 26)
        sacks = Layer(W, H)
        yy, xx = np.mgrid[0:H, 0:W]
        for (scx, scy, rx, ry) in ((30, foot - 6, 9, 7), (22, foot - 26, 8, 7), (38, foot - 12, 7, 6)):
            m = ellipse_mask(W, H, scx, scy, rx, ry) & (yy <= foot)
            s = Layer(W, H)
            s.fill(m, P["EA3"])
            s.col[m & ((xx - scx) * 0.7 + (yy - scy) > ry * 0.35)] = P["EA2"]
            s.col[m & ((xx - scx) * 0.7 + (yy - scy) < -ry * 0.6)] = P["EA4"]
            s.fill(rect_mask(W, H, scx - 2, int(scy - ry - 3), scx + 1, int(scy - ry)), P["EA3"])
            s.col[int(scy - ry), scx - 2:scx + 2] = P["WD1"]
            sacks = stack([sacks, selout(s, 2)])
        layers = [big, sacks]
    return stack(layers).to_rgba(), pv


def boulder_layer(W: int, H: int, cx: float, foot: int, w: int, h: int, key: str, moss: float, facets: bool = True) -> Layer:
    """Rounded, faceted boulder lit from the upper left; moss on the top."""
    yy, xx = np.mgrid[0:H, 0:W]
    r = rng("boulder", key)
    cy = foot - h / 2 + 1
    ang = np.arctan2(yy + 0.5 - cy, xx + 0.5 - cx)
    ph = r.uniform(0, 6.28)
    rad = 1 + 0.07 * np.sin(3 * ang + ph) + 0.05 * np.sin(5 * ang + ph * 1.7)
    m = (((xx + 0.5 - cx) / (w / 2)) ** 2 + ((yy + 0.5 - cy) / (h / 2)) ** 2 <= rad ** 2) & (yy <= foot)
    nx, ny = (xx + 0.5 - cx) / (w / 2), (yy + 0.5 - cy) / (h / 2)
    nz = np.sqrt(np.clip(1 - nx * nx - ny * ny, 0, 1))
    lam = np.clip(nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2], 0, 1)
    if facets:   # flat planes: quantise the normal direction
        fa = np.round(ang / (math.pi / 3)) * (math.pi / 3)
        fl = np.clip(np.cos(fa) * LIGHT[0] + np.sin(fa) * LIGHT[1], -1, 1) * 0.25
        lam = np.clip(lam + fl * (np.hypot(nx, ny) > 0.45), 0, 1)
    ramp = ["SN0", "SN1", "SN2", "SN3", "SN4"]
    noise = leaf_noise("rock" + key, H, W)
    lvl = quant(lam, 4, noise, 0.5) + 0
    lay = Layer(W, H)
    for i in range(4):
        lay.fill(m & (lvl == i), P[ramp[i]])
    # cracks
    for _ in range(2):
        x, y = cx + r.uniform(-w / 4, w / 4), cy + r.uniform(-h / 4, 0)
        for k in range(int(r.integers(4, 8))):
            if m[int(y), int(x)]:
                lay.col[int(y), int(x)] = P["SN0"]
                if m[int(y), int(x) - 1]:
                    lay.col[int(y), int(x) - 1] = lighter(c3(lay.col[int(y), int(x) - 1]))
            x += r.choice([-1, 0, 1])
            y += 1
    if moss > 0:
        mm = m & (noise < moss) & (ny < 0.1)
        lay.col[mm] = P["FO2"]
        lay.col[mm & (lam > 0.55)] = P["FO3"]
        lay.col[mm & (lam > 0.8)] = P["FO4"]
    return selout(lay, 2)


def rock(variant: int) -> tuple[np.ndarray, tuple[int, int]]:
    """48 x 48, pivot (24, 46). 0: grey boulder (~28 px), 1: mossy forest boulder (~32 px), 2: cluster of stones."""
    W, H = 48, 48
    pv = (24, 46)
    foot = pv[1] - 1
    if variant == 0:
        lay = boulder_layer(W, H, 24, foot, 38, 28, "r0", 0.0)
    elif variant == 1:
        lay = boulder_layer(W, H, 23, foot, 40, 32, "r1", 0.42)
        ferns = Layer(W, H)
        for (x, y, d) in ((6, foot, -1), (41, foot, 1), (38, foot - 1, 1)):
            for k in range(5):
                ferns.set(x + d * k, y - k // 2 - (1 if k > 2 else 0), P["FO3"] if k < 3 else P["FO4"])
                ferns.set(x + d * k, y - k // 2 + 1, P["FO2"])
        lay = stack([lay, selout(ferns, 1)])
    else:
        a = boulder_layer(W, H, 17, foot - 2, 26, 22, "r2a", 0.15)
        b = boulder_layer(W, H, 33, foot, 20, 16, "r2b", 0.0)
        c = boulder_layer(W, H, 9, foot, 10, 8, "r2c", 0.0)
        lay = stack([a, b, c])
    return lay.to_rgba(), pv


FRUITS = {
    "apple": (["RD1", "RD2", "RD3"], 2.6),
    "pear": (["GD1", "GD2", "GD3"], 2.6),
    "cabbage": (["FO2", "FO3", "FO4"], 3.6),
    "pumpkin": (["HW2", "HW3", "HW4"], 5.4),
}


def produce_crate(variant: int) -> tuple[np.ndarray, tuple[int, int]]:
    """Market crate heaped with produce, 48 x 48, pivot (24, 46). ~30 px tall, 40 wide.
    0: apples + pears, 1: cabbages, 2: pumpkins."""
    W, H = 48, 48
    pv = (24, 46)
    foot = pv[1] - 1
    lay = crate_layer(W, H, 4, foot, 40, 22, td=7)
    kinds = [["apple", "pear"], ["cabbage"], ["pumpkin"]][variant]
    r = rng("produce", variant)
    fruit = Layer(W, H)
    y_top = foot - 22 + 1
    items = []
    rad = max(FRUITS[k][1] for k in kinds)
    step = rad * 2 - 0.6
    row = 0
    y = y_top + 3.5
    while y > y_top - 11:
        x = 6 + rad + (rad if row % 2 else 0)
        while x < 4 + 40 - rad:
            hump = 1 - ((x - 24) / 21) ** 2
            if y > y_top + 3 - 12 * hump:
                items.append((x + r.uniform(-0.6, 0.6), y, kinds[int(r.integers(0, len(kinds)))]))
            x += step
        y -= rad * 1.25
        row += 1
    items.sort(key=lambda it: it[1])   # back rows first
    for (fx, fy, k) in items:
        ramp, rr = FRUITS[k]
        s = Layer(W, H)
        m, col = _sphere(W, H, fx, fy, rr, [P[c] for c in ramp])
        s.fill(m, P[ramp[1]])
        s.col[m] = col[m]
        if k == "cabbage":
            yy, xx = np.mgrid[0:H, 0:W]
            s.col[m & (np.abs(xx + 0.5 - fx) < 0.6) & (yy > fy - 1)] = P["FO2"]
            s.col[m & (np.abs((xx + 0.5 - fx) - (yy + 0.5 - fy)) < 0.6) & (yy < fy)] = P["FO4"]
        if k == "pumpkin":
            yy, xx = np.mgrid[0:H, 0:W]
            s.col[m & (np.abs(xx + 0.5 - fx + rr * 0.4) < 0.5)] = P["HW1"]
            s.col[m & (np.abs(xx + 0.5 - fx - rr * 0.45) < 0.5)] = P["HW1"]
            s.set(int(fx), int(fy - rr), P["FO1"])
            s.set(int(fx) + 1, int(fy - rr) - 1, P["FO2"])
        if k in ("apple", "pear"):
            s.set(int(fx), int(fy - rr + 0.5), P["WD1"])
            s.set(int(fx - rr * 0.4), int(fy - rr * 0.35), P["FX3"] if k == "apple" else P["GD4"])
        fruit = stack([fruit, selout(s, 1)])
    # fruit inside the crate is clipped by the crate's front edge
    front = rect_mask(W, H, 4, foot - 22 + 7, 43, foot)
    fruit.on &= ~front
    return stack([lay, fruit]).to_rgba(), pv


def _sphere(W: int, H: int, cx: float, cy: float, r: float, ramp: list) -> tuple[np.ndarray, np.ndarray]:
    yy, xx = np.mgrid[0:H, 0:W]
    dx, dy = (xx + 0.5 - cx) / r, (yy + 0.5 - cy) / r
    d2 = dx * dx + dy * dy
    m = d2 <= 1.0
    z = np.sqrt(np.clip(1 - d2, 0, 1))
    lam = np.clip(dx * LIGHT[0] + dy * LIGHT[1] + z * LIGHT[2], 0, 1)
    lvl = np.clip((lam * (len(ramp) - 0.01)).astype(int), 0, len(ramp) - 1)
    out = np.zeros((H, W, 3), dtype=np.uint8)
    for i, c in enumerate(ramp):
        out[lvl == i] = c
    return m, out


# ============================================================================================ crypt
def mushroom_cluster(lay: Layer, x: int, y: int, count: int, key: str, cap: tuple[str, str, str] = ("FX0", "FX0", "FX1"),
                     stem: str = "N6") -> None:
    r = rng("mush", key)
    for i in range(count):
        mx = x + int(r.integers(-3, 4)) + i * 3
        my = y + int(r.integers(-1, 2))
        hgt = int(r.integers(2, 4))
        for k in range(hgt):
            lay.set(mx, my - k, P[stem])
        cw = int(r.integers(1, 3))
        for dx in range(-cw, cw + 1):
            lay.set(mx + dx, my - hgt, P[cap[0]])
        lay.set(mx, my - hgt - 1, P[cap[2]])
        if cw > 1:
            lay.set(mx - 1, my - hgt - 1, P[cap[1]])


def crypt_pillar(variant: int) -> tuple[np.ndarray, tuple[int, int]]:
    """Crypt column, 32 x 80, pivot (16, 76). ~70 px. 0: intact fluted column, 1: cracked + roots + glowing
    mushrooms, 2: mycelium-wrapped (sanctum)."""
    W, H = 32, 80
    pv = (16, 76)
    foot = pv[1] - 1
    top = foot - 69
    yy, xx = np.mgrid[0:H, 0:W]
    shaft = Layer(W, H)
    s_x0, s_x1 = 9, 22
    cap_b = top + 10
    base_t = foot - 9
    ramp = ["SN3", "SN3", "SN2", "SN2", "SN2", "SN2", "SN1", "SN1", "SN1", "SN1", "SN0", "SN1", "SN0", "SN0"]
    for i, x in enumerate(range(s_x0, s_x1 + 1)):
        shaft.fill(rect_mask(W, H, x, cap_b, x, base_t), P[ramp[i]])
    for x in (11, 14, 17, 20):       # flutes
        for y in range(cap_b + 1, base_t):
            shaft.col[y, x] = darker(c3(shaft.col[y, x]))
    shaft.col[cap_b + 1:base_t, 10] = P["SN4"]
    # damp darkening towards the base + moss
    damp = (yy > base_t - 14) & (bayer(H, W) < np.clip((yy - (base_t - 14)) / 16, 0, 1) * 0.7)
    shade_px(shaft, damp & shaft.on)
    cap = Layer(W, H)
    cap.fill(rect_mask(W, H, 5, top, 26, top + 4), P["SN2"])
    cap.col[top, 5:27] = P["SN4"]
    cap.col[top + 1, 5:27] = P["SN3"]
    cap.col[top:top + 5, 5] = P["SN3"]
    cap.col[top:top + 5, 26] = P["SN0"]
    cap.col[top + 4, 6:27] = P["SN1"]
    cap.fill(rect_mask(W, H, 7, top + 5, 24, cap_b), P["SN2"])
    cap.col[top + 5, 7:25] = P["SN1"]
    cap.col[cap_b, 7:25] = P["SN0"]
    cap.col[top + 6:cap_b, 7] = P["SN3"]
    cap.col[top + 6:cap_b, 24] = P["SN0"]
    for x in range(9, 24, 3):        # dentils
        cap.col[top + 7:top + 9, x] = P["SN1"]
    base = Layer(W, H)
    base.fill(rect_mask(W, H, 7, base_t, 24, foot - 5), P["SN2"])
    base.col[base_t, 7:25] = P["SN3"]
    base.col[base_t:foot - 4, 24] = P["SN0"]
    base.fill(rect_mask(W, H, 5, foot - 4, 26, foot), P["SN1"])
    base.col[foot - 4, 5:27] = P["SN3"]
    base.col[foot - 4:foot + 1, 5] = P["SN2"]
    base.col[foot, 6:27] = P["SN0"]
    base.col[foot - 2, 13] = P["SN0"]
    layers = [selout(shaft, 2), selout(base, 2), selout(cap, 2)]
    if variant == 1:
        cr = Layer(W, H)
        x = 15
        for y in range(cap_b + 2, cap_b + 26):
            cr.set(x, y, P["N1"])
            if y % 3 == 0:
                x += 1 if (y // 3) % 2 else -1
        for k in range(6):
            cr.set(12 + k, cap_b + 12 + k // 2, P["N1"])
        chip = rect_mask(W, H, 22, top, 26, top + 3)
        for lay in layers:
            lay.on &= ~chip
        roots = Layer(W, H)
        for x0 in (8, 23):
            x = x0
            for y in range(foot - 20, foot + 1):
                roots.set(x, y, P["WD1"])
                if y % 4 == 0:
                    x += 1 if x0 < 16 else -1
        caps = Layer(W, H)
        mushroom_cluster(caps, 7, foot - 1, 3, "pm1")
        mushroom_cluster(caps, 13, cap_b + 30, 2, "pm2")
        layers += [cr, selout(roots, 1), selout(caps, 1)]
    if variant == 2:
        th = Layer(W, H)
        r = rng("pwrap", variant)
        for k in range(4):
            y = cap_b + 4 + k * 13 + int(r.integers(-2, 3))
            x = s_x0 - 1
            for i in range(s_x1 - s_x0 + 3):
                th.set(x, y, P["N5"] if i % 4 else P["N6"])
                if i % 2 == 0:
                    th.set(x, y + 1, P["N4"])
                x += 1
                if i % 3 == 0:
                    y += 1
        for _ in range(4):   # strands hanging from the capital
            x = int(r.integers(6, 26))
            for y in range(cap_b, cap_b + int(r.integers(5, 16))):
                th.set(x, y, P["N5"])
            th.set(x, y + 1, P["N6"])
        for _ in range(5):
            x, y = int(r.integers(9, 23)), int(r.integers(cap_b + 4, base_t - 2))
            th.set(x, y, P["FX0"])
            th.set(x + 1, y, P["FX1"])
        th.fill(ellipse_mask(W, H, 16, foot - 1, 13, 3) & (yy >= foot - 3) & ~base.on, P["N4"])
        th.col[ellipse_mask(W, H, 16, foot - 1, 13, 3) & (yy >= foot - 3) & ~base.on & (xx < 12)] = P["N5"]
        layers.append(selout(th, 1))
    return stack(layers).to_rgba(), pv


SKULL = ["..aaaa..", ".abbbbc.", "abbbbbbc", "bddbbddc", "bddbbddc", ".bbcbbc.", "..bcbc.."]


def skull(lay: Layer, x0: int, y0: int, mirror: bool = False) -> None:
    pal = {"a": "N7", "b": "N6", "c": "N5", "d": "N1"}
    for dy, row in enumerate(SKULL):
        if mirror:
            row = row[::-1]
        for dx, ch in enumerate(row):
            if ch != ".":
                lay.set(x0 + dx, y0 + dy, P[pal[ch]])


def long_bone(lay: Layer, x0: float, y0: float, x1: float, y1: float) -> None:
    n = int(max(abs(x1 - x0), abs(y1 - y0)))
    for i in range(n + 1):
        t = i / max(1, n)
        x, y = int(round(x0 + (x1 - x0) * t)), int(round(y0 + (y1 - y0) * t))
        lay.set(x, y, P["N6"])
        lay.set(x, y + 1, P["N5"])
    for (x, y) in ((x0, y0), (x1, y1)):
        for (dx, dy) in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
            lay.set(int(round(x)) + dx, int(round(y)) + dy, P["N6"] if dy < 0 else P["N5"])


def crypt_bones(variant: int) -> tuple[np.ndarray, tuple[int, int]]:
    """Bone pile with a skull, 48 x 32, pivot (24, 30). ~20 px. 0: pile, 1: pile + broken urn + mushrooms."""
    W, H = 48, 32
    pv = (24, 30)
    foot = pv[1] - 1
    r = rng("bones", variant)
    yy, xx = np.mgrid[0:H, 0:W]
    pile = Layer(W, H)
    m = ellipse_mask(W, H, 24, foot - 3, 19, 7) & (yy <= foot)
    pile.fill(m, P["N3"])
    pile.col[m & (yy < foot - 4)] = P["N4"]
    pile.col[m & (bayer(H, W) < 0.3) & (yy < foot - 6)] = P["N5"]
    pile = selout(pile, 1)
    bones = Layer(W, H)
    for i in range(7):
        x0, y0 = r.uniform(9, 30), r.uniform(foot - 12, foot - 3)
        ang = r.uniform(-0.6, 0.6) + (math.pi if r.random() < 0.5 else 0)
        L_ = r.uniform(7, 12)
        long_bone(bones, x0, y0, x0 + math.cos(ang) * L_, y0 + math.sin(ang) * L_ * 0.4)
    bones = selout(bones, 2)
    sk = Layer(W, H)
    skull(sk, 19, foot - 17)
    skull(sk, 31, foot - 9, mirror=True) if variant == 0 else None
    sk = selout(sk, 2)
    layers = [pile, bones, sk]
    if variant == 1:
        urn = Layer(W, H)
        um = ellipse_mask(W, H, 37, foot - 5, 6, 5) & (yy <= foot)
        um2, col = _sphere(W, H, 37, foot - 5, 6, [P["GD0"], P["GD1"], P["GD2"], P["GD3"]])
        urn.fill(um, P["GD1"])
        urn.col[um] = col[um]
        urn.on &= ~((xx > 38) & (yy < foot - 6))
        urn.col[um & (yy == foot - 5)] = P["ST1"]
        urn = selout(urn, 2)
        caps = Layer(W, H)
        mushroom_cluster(caps, 8, foot, 3, "bm")
        layers += [urn, selout(caps, 1)]
    return stack(layers).to_rgba(), pv


def stone_block(W: int, H: int, x0: int, y0: int, w: int, h: int, td: int, key: str) -> Layer:
    """Dressed stone block: top face (td deep) + front face, chipped edges."""
    lay = Layer(W, H)
    x1, y1 = x0 + w - 1, y0 + h - 1
    lay.fill(rect_mask(W, H, x0, y0, x1, y0 + td - 1), P["SN3"])
    lay.col[y0, x0:x1 + 1] = P["SN4"]
    lay.fill(rect_mask(W, H, x0, y0 + td, x1, y1), P["SN1"])
    lay.col[y0 + td, x0:x1 + 1] = P["SN2"]
    lay.col[y0 + td:y1 + 1, x0] = P["SN2"]
    lay.col[y0 + td:y1 + 1, x1] = P["SN0"]
    lay.col[y1, x0:x1 + 1] = P["SN0"]
    r = rng("block", key)
    for _ in range(3):
        cx, cy = int(r.integers(x0 + 2, x1 - 1)), int(r.integers(y0 + td + 1, y1))
        lay.set(cx, cy, P["SN0"])
        lay.set(cx + 1, cy - 1, P["SN0"])
    for (cx, cy) in ((x0, y0), (x1, y0)):
        lay.on[cy, cx] = False
    return selout(lay, 2)


def crypt_rubble(variant: int) -> tuple[np.ndarray, tuple[int, int]]:
    """Collapsed masonry, 48 x 48, pivot (24, 46). ~26-34 px. 0: fallen blocks, 1: broken column drum + debris."""
    W, H = 48, 48
    pv = (24, 46)
    foot = pv[1] - 1
    yy, xx = np.mgrid[0:H, 0:W]
    deb = Layer(W, H)
    r = rng("rubble", variant)
    for _ in range(22):
        x, y = int(r.integers(4, 44)), int(r.integers(foot - 6, foot + 1))
        c = P[["SN1", "SN2", "N3"][int(r.integers(0, 3))]]
        deb.set(x, y, c)
        if r.random() < 0.5:
            deb.set(x + 1, y, darker(c))
    deb = selout(deb, 1)
    if variant == 0:
        a = stone_block(W, H, 3, foot - 17, 24, 17, 6, "ra")
        b = stone_block(W, H, 22, foot - 12, 22, 12, 5, "rb")
        c = stone_block(W, H, 11, foot - 30, 20, 14, 5, "rc")
        layers = [deb, a, c, b]
    else:
        drum = Layer(W, H)
        dm = ellipse_mask(W, H, 22, foot - 9, 17, 9) & (yy <= foot)
        drum.fill(dm, P["SN1"])
        top = ellipse_mask(W, H, 18, foot - 11, 12, 7)
        drum.col[dm & ~top & (xx < 16)] = P["SN2"]
        drum.fill(top & dm, P["SN3"])
        drum.col[top & ellipse_mask(W, H, 18, foot - 11, 9, 5) & ~ellipse_mask(W, H, 18, foot - 11, 8, 4)] = P["SN2"]
        for x in (25, 29, 33):
            drum.col[dm & ~top & (xx == x)] = P["SN0"]
        drum = selout(drum, 2)
        b = stone_block(W, H, 30, foot - 10, 15, 10, 4, "rd")
        layers = [deb, drum, b]
        caps = Layer(W, H)
        mushroom_cluster(caps, 6, foot, 2, "rm")
        layers.append(selout(caps, 1))
    return stack(layers).to_rgba(), pv


# ======================================================================================== flames
def flame(lay: Layer, cx: float, base_y: int, f: int, height: float, width: float) -> None:
    """Teardrop flame with 4 animation phases (sway + height): red rim, gold body, pale core, white heart."""
    sway = [0, 1, 0, -1][f % 4]
    hk = [1.0, 1.1, 0.93, 1.05][f % 4]
    hgt = height * hk
    for y in range(int(base_y - hgt), base_y + 1):
        t = (base_y - y) / hgt
        half = width * math.sqrt(max(0.0, 1 - t)) * (0.5 + 0.5 * math.sin(math.pi * min(1.0, t * 1.5 + 0.25)))
        off = sway * t * t * 2.5
        for x in range(int(cx - half - 2), int(cx + half + 3)):
            d = abs(x + 0.5 - (cx + off)) / max(half, 0.6)
            if d > 1:
                continue
            if d < 0.3 and t < 0.5:
                c = "FX3"
            elif d < 0.58 and t < 0.75:
                c = "GD4"
            elif d < 0.86:
                c = "GD3"
            else:
                c = "RD3"
            lay.set(x, y, P[c])
    # a detached tongue above the tip on the tall frames
    if f % 2 == 1:
        tx = int(cx + sway * 3)
        ty = int(base_y - hgt) - 3
        lay.set(tx, ty, P["GD3"])
        lay.set(tx, ty + 1, P["RD3"])


# ======================================================================================= Everflame
def respawn_shrine(f: int) -> tuple[np.ndarray, tuple[int, int]]:
    """The Everflame, 96 x 112, pivot (48, 108), footprint 3 x 2. Two-tier round stone dais with a bronze inlay ring
    and lantern sigils, two small votive lanterns, a carved stone pillar, a bronze brazier with the eternal flame.
    f = flame frame 0..3 (the light pool and embers follow the flame). ~100 px tall."""
    W, H = 96, 112
    pv = (48, 108)
    foot = pv[1] - 1
    cx = 48
    yy, xx = np.mgrid[0:H, 0:W]
    b = bayer(H, W)
    # ---- lower tier
    lo = Layer(W, H)
    lcy, lrx, lry, lface = 83, 46, 18, 6
    top_l = ellipse_mask(W, H, cx, lcy, lrx, lry)
    face_l = ellipse_mask(W, H, cx, lcy + lface, lrx, lry) & ~top_l & (yy > lcy)
    lo.fill(face_l, P["SN1"])
    lo.col[face_l & (xx > cx + 20)] = P["SN0"]
    lo.col[face_l & (xx < cx - 26)] = P["SN2"]
    for x in range(6, 92, 9):
        lo.col[face_l & (xx == x)] = P["SN0"]
        lo.col[face_l & (xx == x + 1) & (xx < cx)] = P["SN3"]
    lo.fill(top_l, P["SN2"])
    # slab joints on the top: radial lines
    for a in range(12):
        ang = a * math.pi / 6 + 0.13
        for k in np.linspace(0.72, 0.98, 8):
            x, y = int(cx + math.cos(ang) * lrx * k), int(lcy + math.sin(ang) * lry * k)
            if top_l[y, x]:
                lo.col[y, x] = P["SN1"]
    lo.col[top_l & ~ellipse_mask(W, H, cx + 0.5, lcy + 0.7, lrx - 1, lry - 1)] = P["SN1"]
    lo.col[top_l & ~ellipse_mask(W, H, cx - 0.7, lcy - 0.7, lrx - 0.5, lry - 0.5) & (xx + yy * 2 < cx + lcy * 2)] = P["SN3"]
    ring = ellipse_mask(W, H, cx, lcy, 40, 15.5) & ~ellipse_mask(W, H, cx, lcy, 39, 14.5)
    lo.col[ring] = P["GD1"]
    lo.col[ring & (xx < cx) & (yy < lcy)] = P["GD2"]
    for a in range(8):   # lantern sigils on the ring
        ang = a * math.pi / 4 + math.pi / 8
        x, y = int(cx + math.cos(ang) * 39.5), int(lcy + math.sin(ang) * 15)
        for (dx, dy) in ((0, -1), (-1, 0), (1, 0), (0, 1)):
            lo.set(x + dx, y + dy, P["GD2"] if dy <= 0 else P["GD1"])
        lo.set(x, y, P["GD3"])
    # moss in the joints of the face
    lo.col[face_l & (leaf_noise("shrmoss", H, W) < 0.12)] = P["FO1"]
    lo = selout(lo, 2)
    # ---- upper tier
    up = Layer(W, H)
    ucy, urx, ury, uface = 77, 29, 11, 5
    top_u = ellipse_mask(W, H, cx, ucy, urx, ury)
    face_u = ellipse_mask(W, H, cx, ucy + uface, urx, ury) & ~top_u & (yy > ucy)
    up.fill(face_u, P["SN2"])
    up.col[face_u & (xx > cx + 12)] = P["SN1"]
    up.col[face_u & (xx < cx - 18)] = P["SN3"]
    up.fill(top_u, P["SN3"])
    up.col[top_u & ~ellipse_mask(W, H, cx + 0.5, ucy + 0.5, urx - 1, ury - 1)] = P["SN2"]
    # warm light pool from the flame (flickers with the frames)
    k = [0, 1, 0, 2][f]
    pool_in = ellipse_mask(W, H, cx, ucy - 1, 17 + k, 6.5 + k * 0.3)
    pool_out = ellipse_mask(W, H, cx, ucy - 1, 24 + k, 9 + k * 0.3) & ~pool_in
    up.col[top_u & pool_in & (b < 0.55)] = P["GD2"]
    up.col[top_u & pool_in & (b < 0.22)] = P["GD3"]
    up.col[top_u & pool_out & (b < 0.3)] = P["EA4"]
    lo.col[top_l & ~top_u & ~face_u & ellipse_mask(W, H, cx, lcy - 2, 36 + k, 13) & (b < 0.12)] = P["GD1"]
    up = selout(up, 2)
    # ---- pillar
    pil = Layer(W, H)
    px0, px1 = 40, 55
    ptop, pbot = 36, 76
    ramp = ["SN4", "SN3", "SN3", "SN2", "SN2", "SN2", "SN2", "SN2", "SN1", "SN1", "SN1", "SN1", "SN1", "SN0", "SN1", "SN0"]
    for i, x in enumerate(range(px0, px1 + 1)):
        pil.fill(rect_mask(W, H, x, ptop, x, pbot), P[ramp[i]])
    # carved lantern relief (lit gold inside)
    rx, ry = 44, 46
    relief = ["..####..", ".#oooo#.", "#oyyyyo#", "#oyWWyo#", "#oyWWyo#", "#oyyyyo#", ".#oooo#.", "..#..#..",
              "..####.."]
    cmap = {"#": "SN0", "o": "GD1", "y": "GD2", "W": "GD3"}
    for dy, row in enumerate(relief):
        for dx, ch in enumerate(row):
            if ch != ".":
                pil.set(rx + dx, ry + dy, P[cmap[ch]])
    # bands
    for y in (ptop + 4, pbot - 8):
        pil.col[y, px0:px1 + 1] = P["SN1"]
        pil.col[y + 1, px0:px1 + 1] = P["SN3"]
    # warm light grazing the left edge
    pil.col[ptop + 2:pbot - 2:2, px0] = P["GD2"]
    pbase = Layer(W, H)
    pbase.fill(rect_mask(W, H, 36, pbot - 3, 59, pbot + 2), P["SN2"])
    pbase.col[pbot - 3, 36:60] = P["SN4"]
    pbase.col[pbot - 3:pbot + 3, 59] = P["SN0"]
    pbase.col[pbot + 2, 36:60] = P["SN0"]
    pbase.col[pbot - 2:pbot + 2, 36] = P["SN3"]
    pcap = Layer(W, H)
    pcap.fill(rect_mask(W, H, 35, ptop - 5, 60, ptop), P["SN2"])
    pcap.col[ptop - 5, 35:61] = P["SN4"]
    pcap.col[ptop - 4, 35:61] = P["GD2"]
    pcap.col[ptop, 35:61] = P["SN0"]
    pcap.col[ptop - 4:ptop + 1, 60] = P["SN0"]
    pcap.col[ptop - 4:ptop, 35] = P["SN3"]
    pil = selout(pil, 2)
    pbase = selout(pbase, 2)
    pcap = selout(pcap, 2)
    # ---- brazier: back rim, flame, front cage
    back = Layer(W, H)
    for x in range(35, 61):
        back.set(x, 18, P["GD1"])
        back.set(x, 19, P["GD0"])
    back = selout(back, 1)
    fl = Layer(W, H)
    flame(fl, cx - 0.5, 29, f, 26, 12.5)
    r = rng("embers", f)
    for _ in range(6):
        ex, ey = int(r.integers(38, 58)), int(r.integers(1, 10))
        fl.set(ex, ey, P["GD4"] if r.random() < 0.5 else P["RD3"])
    fl = selout(fl, 1)
    front = Layer(W, H)
    for x in range(35, 61, 5):
        lean = 0 if abs(x - 47.5) < 3 else (1 if x < 47 else -1)
        for y in range(19, 30):
            xx_ = x + (lean if y > 25 else 0)
            front.set(xx_, y, P["GD3"] if x < 44 else P["GD2"] if x < 52 else P["GD1"])
            front.set(xx_ + 1, y, P["GD2"] if x < 44 else P["GD1"])
    for x in range(34, 62):
        front.set(x, 19, P["GD3"] if x < 46 else P["GD2"])
        front.set(x, 20, P["GD2"] if x < 46 else P["GD1"])
    for x in range(37, 59):
        front.set(x, 29, P["GD2"] if x < 46 else P["GD1"])
        front.set(x, 30, P["GD1"])
    for x in range(41, 55):
        front.set(x, 31, P["GD0"])
    front = selout(front, 2)
    # ---- votive lanterns on the lower tier (left and right)
    votive = []
    for vx in (10, 79):
        st = Layer(W, H)
        st.fill(rect_mask(W, H, vx, 82, vx + 6, 92), P["SN2"])
        st.col[82, vx:vx + 7] = P["SN3"]
        st.col[82:93, vx + 6] = P["SN0"]
        st.col[82:93, vx] = P["SN3"]
        votive.append(selout(st, 2))
        votive.append(lantern_box(W, H, vx + 1, 74, 5, 7, roof=True))
    # sparse halo around the flame (binary alpha dither)
    halo = Layer(W, H)
    hm = ellipse_mask(W, H, cx, 18, 22 + k, 17) & ~ellipse_mask(W, H, cx, 18, 15 + k, 13) & (b < 0.08)
    halo.fill(hm, P["GD3"])
    out = stack([halo, lo, up, *votive[:2], *votive[2:], pbase, pil, pcap, back, fl, front])
    return out.to_rgba(), pv


# =================================================================================== victory portal
def victory_portal(active: bool) -> tuple[np.ndarray, tuple[int, int]]:
    """The sanctum's lantern altar, 64 x 80, pivot (32, 76), footprint 2 x 1. Stone arch + pedestal + great lantern,
    rune circle on the floor. Inactive: dead lantern, mycelium strands. Active: gold flame, glowing runes, rays."""
    W, H = 64, 80
    pv = (32, 76)
    foot = pv[1] - 1
    cx = 32
    yy, xx = np.mgrid[0:H, 0:W]
    b = bayer(H, W)
    # floor rune circle
    fl = Layer(W, H)
    rcy = foot - 10
    ring = ellipse_mask(W, H, cx, rcy, 30, 10) & ~ellipse_mask(W, H, cx, rcy, 28.5, 8.8)
    ring2 = ellipse_mask(W, H, cx, rcy, 24, 7.6) & ~ellipse_mask(W, H, cx, rcy, 23, 6.8)
    if active:
        fl.fill(ring, P["GD3"])
        fl.col[ring & (xx > cx + 8)] = P["GD2"]
        fl.fill(ring2, P["GD2"])
        fl.fill(ellipse_mask(W, H, cx, rcy, 22, 6.5) & (b < 0.3), P["GD2"])
        fl.fill(ellipse_mask(W, H, cx, rcy, 14, 4) & (b < 0.5), P["GD3"])
        for a in range(10):
            ang = a * math.pi / 5
            x, y = int(cx + math.cos(ang) * 26.5), int(rcy + math.sin(ang) * 8.8)
            fl.set(x, y, P["GD4"])
            fl.set(x + 1, y, P["GD3"])
    else:
        fl.fill(ring, P["N2"])
        fl.col[ring & (xx < cx - 8) & (yy < rcy)] = P["N3"]
        fl.fill(ring2, P["N1"])
        for a in range(10):
            ang = a * math.pi / 5
            x, y = int(cx + math.cos(ang) * 26.5), int(rcy + math.sin(ang) * 8.8)
            fl.set(x, y, P["N3"])
        r = rng("portalthreads")
        for _ in range(5):   # mycelium crawling over the ring
            x, y = int(r.integers(6, 58)), int(r.integers(rcy - 6, rcy + 8))
            for i in range(int(r.integers(4, 9))):
                fl.set(x, y, P["N5"])
                x += 1
                if r.random() < 0.4:
                    y += 1 if r.random() < 0.5 else -1
    # arch
    arch = Layer(W, H)
    for (ax0, ax1) in ((4, 10), (53, 59)):
        arch.fill(rect_mask(W, H, ax0, 18, ax1, foot - 9), P["SN2"])
        arch.col[18:foot - 8, ax0] = P["SN3"]
        arch.col[18:foot - 8, ax1] = P["SN0"]
        for y in range(22, foot - 9, 7):
            arch.col[y, ax0:ax1 + 1] = P["SN1"]
        arch.fill(rect_mask(W, H, ax0 - 1, foot - 12, ax1 + 1, foot - 7), P["SN1"])
        arch.col[foot - 12, ax0 - 1:ax1 + 2] = P["SN3"]
    ang_m = np.zeros((H, W), dtype=bool)
    outer = ellipse_mask(W, H, cx, 22, 28, 18) & (yy <= 22)
    inner = ellipse_mask(W, H, cx, 22, 21, 12) & (yy <= 22)
    ang_m = outer & ~inner
    arch.fill(ang_m, P["SN2"])
    arch.col[ang_m & ~ellipse_mask(W, H, cx, 22.5, 27, 17)] = P["SN3"]
    arch.col[ang_m & ellipse_mask(W, H, cx, 22, 22.2, 13.2)] = P["SN1"]
    for a in range(1, 8):    # voussoir joints
        an = math.pi + a * math.pi / 8
        for t in np.linspace(22, 27, 6):
            x, y = int(cx + math.cos(an) * t), int(22 + math.sin(an) * t * 18 / 28)
            if ang_m[y, x]:
                arch.col[y, x] = P["SN0"]
    key_c = (P["GD3"] if active else P["N3"])
    for (dx, dy) in ((0, 0), (-1, 1), (1, 1), (0, 2), (-1, 2), (1, 2), (0, 3)):
        arch.set(cx - 1 + dx, 5 + dy, key_c)
    if active:   # glowing rune slits in the posts
        for (ax, yv) in ((7, 30), (7, 40), (7, 50), (56, 30), (56, 40), (56, 50)):
            arch.set(ax, yv, P["GD3"])
            arch.set(ax, yv + 1, P["GD2"])
    arch = selout(arch, 2)
    # pedestal
    ped = Layer(W, H)
    ped.fill(rect_mask(W, H, 22, 40, 41, foot - 8), P["SN1"])
    ped.col[40:foot - 7, 22] = P["SN2"]
    ped.col[40:foot - 7, 41] = P["SN0"]
    ped.fill(rect_mask(W, H, 19, 36, 44, 40), P["SN2"])
    ped.col[36, 19:45] = P["SN4"]
    ped.col[40, 19:45] = P["SN0"]
    ped.fill(rect_mask(W, H, 19, foot - 11, 44, foot - 7), P["SN2"])
    ped.col[foot - 11, 19:45] = P["SN3"]
    ped.col[foot - 7, 19:45] = P["SN0"]
    sig = [(31, 45), (32, 45), (30, 46), (33, 46), (30, 47), (33, 47), (30, 48), (33, 48), (31, 49), (32, 49),
           (31, 50), (32, 50), (29, 52), (30, 52), (33, 52), (34, 52)]
    for (x, y) in sig:
        ped.set(x, y, P["GD3"] if active else P["SN0"])
    ped = selout(ped, 2)
    # great lantern
    lan = lantern_box(W, H, 25, 18, 14, 16, lit=active)
    extra = Layer(W, H)
    if not active:
        r = rng("portaldead")
        for _ in range(6):
            x = int(r.integers(19, 45))
            for y in range(int(r.integers(14, 36)), int(r.integers(38, 58))):
                extra.set(x, y, P["N5"])
                if y % 4 == 0:
                    x += 1 if r.random() < 0.5 else -1
        for (x, y) in ((21, 38), (43, 39), (26, 15), (39, 16)):
            extra.set(x, y, P["N6"])
    else:
        # light rays (dithered, binary alpha) + motes
        for (ang, ln) in ((-2.4, 16), (-2.0, 20), (-1.57, 12), (-1.15, 20), (-0.75, 16), (2.6, 12), (0.55, 12)):
            for t in range(13, 13 + ln):
                x, y = cx + math.cos(ang) * t, 26 + math.sin(ang) * t * 0.85
                if (t % 3) != 0:
                    extra.set(int(x), int(y), P["GD4"] if t < 20 else P["GD3"])
        r = rng("portalmotes")
        for _ in range(10):
            extra.set(int(r.integers(8, 56)), int(r.integers(2, foot - 12)), P["GD4"] if r.random() < 0.5 else P["FX3"])
    out = stack([fl, arch, ped, lan, extra] if not active else [extra, fl, arch, ped, lan])
    return out.to_rgba(), pv


# ======================================================================================= crypt gate
def crypt_gate() -> tuple[np.ndarray, tuple[int, int]]:
    """Crypt entrance gate (C-size, WD brief docs/world/whispering_wilds.md), 160 x 160, pivot (16, 156) = the foot of
    the LEFT pillar (footprint 1 x 1 on the left pillar cell). The right pillar stands 4 cells to the right (its
    collision comes from the map's '#' cell), the 3-tile opening (96 px) is between them. Two carved pillars, an
    elliptic arch (~150 px at the crown) with the keystone bearing the dead lantern seal - cracked, faint green light
    and mycelium strands seeping out; roots and moss over the arch, mushrooms at the feet. Cold stone, no warm colour."""
    W, H = 160, 160
    pv = (16, 156)
    foot = pv[1] - 1
    cx = 80
    yy, xx = np.mgrid[0:H, 0:W]
    b = bayer(H, W)
    r = rng("gate2")
    spring = 78
    ocy = spring
    outer = ellipse_mask(W, H, cx, ocy, 80, 72) & (yy <= spring)
    inner = ellipse_mask(W, H, cx, ocy, 48, 46) & (yy <= spring)
    ring = outer & ~inner
    st = Layer(W, H)
    # arch ring
    st.fill(ring, P["ST1"])
    # voussoirs: radial joints, alternating tones, lit on the upper-left
    ang = np.arctan2((yy + 0.5 - ocy) / 72, (xx + 0.5 - cx) / 80)
    seg = np.floor((ang + math.pi) / (math.pi / 11)).astype(int)
    st.col[ring & (seg % 2 == 0)] = P["ST2"]
    nrm = np.hypot((xx + 0.5 - cx) / 80, (yy + 0.5 - ocy) / 72)
    st.col[ring & (nrm > 0.95) & (xx < cx)] = P["ST3"]
    st.col[ring & (nrm > 0.95) & (xx >= cx)] = P["ST2"]
    edge = ((ang + math.pi) % (math.pi / 11)) < 0.035
    st.col[ring & edge] = P["ST0"]
    # soffit: the underside thickness of the arch, seen from below (depth)
    soff = ellipse_mask(W, H, cx, ocy, 48, 46) & ~ellipse_mask(W, H, cx, ocy + 7, 47, 46) & (yy <= spring + 2)
    st.fill(soff & ~ring, P["N2"])
    st.col[soff & (xx > cx)] = P["N1"]
    # pillars
    for (x0, x1) in ((0, 31), (128, 159)):
        pm = rect_mask(W, H, x0, spring, x1, foot - 8)
        st.fill(pm, P["ST1"])
        y = spring
        row = 0
        while y < foot - 8:
            hgt = 10 if row % 2 == 0 else 8
            st.col[y, x0:x1 + 1] = P["ST0"]
            st.col[y + 1, x0:x1 + 1] = P["ST2"]
            jx = x0 + (16 if row % 2 == 0 else 8)
            st.col[y:y + hgt, jx] = P["ST0"]
            if jx + 1 <= x1:
                st.col[y + 2:y + hgt, jx + 1] = P["ST2"]
            y += hgt
            row += 1
        st.col[spring:foot - 7, x0] = P["ST3"]
        st.col[spring:foot - 7, x0 + 1] = P["ST2"]
        st.col[spring:foot - 7, x1] = P["ST0"]
        st.col[spring:foot - 7, x1 - 1] = P["ST0"] if x0 > 0 else P["ST1"]
        # impost block at the spring line
        st.fill(rect_mask(W, H, x0 - (0 if x0 == 0 else 3), spring - 2, x1 + (3 if x0 == 0 else 0), spring + 4), P["ST2"])
        st.col[spring - 2, max(0, x0 - 3):min(W, x1 + 4)] = P["ST4"]
        st.col[spring + 4, max(0, x0 - 3):min(W, x1 + 4)] = P["ST0"]
        # carved (dead) lantern seal on the pillar face
        sx, sy = (x0 + x1) // 2 - 4, 100
        seal = ["..####..", ".#....#.", "#..##..#", "#.#..#.#", "#..##..#", ".#....#.", "..#..#..", "..####.."]
        for dy, row_s in enumerate(seal):
            for dx, ch in enumerate(row_s):
                if ch == "#":
                    st.set(sx + dx, sy + dy, P["ST0"])
                    if dx + 1 < 8 and row_s[dx + 1] != "#":
                        st.set(sx + dx + 1, sy + dy + 1, P["ST3"])
        # plinth
        st.fill(rect_mask(W, H, x0, foot - 7, x1, foot), P["SN1"])
        st.col[foot - 7, x0:x1 + 1] = P["SN3"]
        st.col[foot - 6, x0:x1 + 1] = P["SN2"]
        st.col[foot, x0:x1 + 1] = P["SN0"]
        st.col[foot - 7:foot + 1, x1] = P["SN0"]
        st.col[foot - 5:foot, x0 + 15] = P["SN0"]
    # damp: darker towards the ground
    damp = st.on & (yy > foot - 40) & (b < np.clip((yy - (foot - 40)) / 40, 0, 1) * 0.75) & (yy < foot - 7)
    shade_px(st, damp)
    # keystone
    ks = Layer(W, H)
    kx0, kx1, ky0, ky1 = 66, 93, 2, 40
    ks.fill(rect_mask(W, H, kx0 + 2, ky0, kx1 - 2, ky1), P["ST2"])
    ks.fill(rect_mask(W, H, kx0, ky0, kx1, ky0 + 5), P["ST2"])
    ks.col[ky0, kx0:kx1 + 1] = P["ST4"]
    ks.col[ky0 + 1, kx0:kx1 + 1] = P["ST3"]
    ks.col[ky0 + 5, kx0:kx1 + 1] = P["ST1"]
    ks.col[ky0:ky1 + 1, kx0 + 2] = P["ST3"]
    ks.col[ky0:ky1 + 1, kx1 - 2] = P["ST0"]
    ks.col[ky1, kx0 + 2:kx1 - 1] = P["ST0"]
    seal = ["....######....", "..##......##..", ".#....##....#.", "#....#..#....#", "#...#....#...#",
            "#...#....#...#", "#....#..#....#", ".#....##....#.", "..##......##..", "....#....#....",
            "....######...."]
    for dy, row_s in enumerate(seal):
        for dx, ch in enumerate(row_s):
            if ch == "#":
                ks.set(73 + dx, 11 + dy, P["ST0"])
                if dy + 1 < len(seal) and seal[dy + 1][dx] != "#":
                    ks.set(73 + dx, 12 + dy, P["ST3"])
    x = 80
    for y in range(ky0 + 1, ky1):   # the crack through the seal, faint green light seeping out
        ks.set(x, y, P["N0"])
        if 9 <= y <= 26 and y % 2 == 0:
            ks.set(x + 1, y, P["FO4"] if y % 4 == 0 else P["FO3"])
        if y % 3 == 0:
            x += 1 if (y // 3) % 2 else -1
    st = selout(st, 2)
    ks = selout(ks, 2)
    # roots + moss draped over the arch
    veg = Layer(W, H)
    mt = leaf_noise("gatemoss", H, W)
    top_band = outer & ~ellipse_mask(W, H, cx, ocy + 4, 77, 66) & (mt < 0.6)
    veg.fill(top_band, P["FO2"])
    veg.col[top_band & (xx < cx) & (mt < 0.35)] = P["FO3"]
    veg.col[top_band & (xx > cx + 20)] = P["FO1"]
    for _ in range(9):   # hanging roots / ivy over the arch face
        x = int(r.integers(6, 154))
        if 62 < x < 98:
            continue
        y0 = int(ocy - 72 * math.sqrt(max(0.0, 1 - ((x + 0.5 - cx) / 80) ** 2))) + 2
        ln = int(r.integers(8, 26))
        for i in range(ln):
            y = y0 + i
            if y >= foot - 8:
                break
            veg.set(x, y, P["WD1"] if i % 5 else P["WD0"])
            if i % 3 == 0:
                veg.set(x + (1 if r.random() < 0.5 else -1), y, P["FO3"] if r.random() < 0.5 else P["FO2"])
            if r.random() < 0.15:
                x += 1 if r.random() < 0.5 else -1
    # mycelium strands seeping from the keystone crack and hanging into the opening
    for _ in range(7):
        x = int(r.integers(60, 100))
        y = int(r.integers(30, 36))
        ln = int(r.integers(8, 30))
        for i in range(ln):
            veg.set(x, y, P["N5"] if i < ln - 1 else P["N6"])
            y += 1
            if r.random() < 0.25:
                x += 1 if r.random() < 0.5 else -1
        if r.random() < 0.6:
            veg.set(x, y, P["FO4"])
    for (mx, my) in ((4, foot - 8), (22, foot - 8), (134, foot - 8), (150, foot - 8)):
        mushroom_cluster(veg, mx, my, 2, f"gm{mx}", cap=("FX0", "FX0", "FX1"))
    # moss on the pillar feet
    mm = rect_mask(W, H, 0, foot - 22, 159, foot - 8) & ((xx < 32) | (xx > 127)) & (mt < 0.3)
    veg.fill(mm, P["FO2"])
    veg.col[mm & (mt < 0.15)] = P["FO3"]
    veg = selout(veg, 1)
    out = stack([st, ks, veg])
    return out.to_rgba(), pv


# ========================================================================================= old tree
def tree_old(variant: int) -> tuple[np.ndarray, tuple[int, int]]:
    """Ancient village tree (C-size), 112 x 128, pivot (56, 124). ~120 px. Gnarled mossy trunk with a sacred rope
    and paper charms; 0: two hanging lanterns, 1: no lanterns, a hollow at the foot (forest)."""
    W, H = 112, 128
    pv = (56, 124)
    foot = pv[1] - 1
    cx = W / 2
    crown_w, crown_h = 106, 80
    x0 = cx - crown_w / 2
    rel = [(0.27, 0.6, 0.27, 0.36), (0.73, 0.56, 0.27, 0.4), (0.5, 0.36, 0.34, 0.36), (0.5, 0.66, 0.4, 0.3),
           (0.34, 0.3, 0.2, 0.25)] if variant == 0 else \
          [(0.3, 0.55, 0.3, 0.4), (0.72, 0.6, 0.27, 0.36), (0.52, 0.34, 0.33, 0.34), (0.5, 0.68, 0.38, 0.28)]
    lobes = [(x0 + a * crown_w, 1 + b * crown_h, c * crown_w, d * crown_h) for (a, b, c, d) in rel]
    crown = leafy_crown(W, H, f"old{variant}", lobes, OAK_RAMP if variant == 0 else FOREST_RAMP + ["FO4"],
                        sp=10.0, sparkle="FO5")
    crown_bot = max(int(lb[1] + lb[3]) for lb in lobes)
    trunk = bark_trunk(W, H, cx, crown_bot - 34, foot, 20, f"old{variant}", flare=8, roots=3, gnarl=2.2, moss=True)
    limbs = Layer(W, H)
    for (sx, sy, ex, ey) in ((cx - 6, crown_bot - 22, cx - 30, crown_bot - 40), (cx + 5, crown_bot - 20, cx + 32, crown_bot - 38),
                             (cx - 2, crown_bot - 28, cx - 8, crown_bot - 50)):
        line(limbs, sx, sy, ex, ey, P["WD2"] if ex < cx else P["WD1"], 3)
        line(limbs, sx, sy + 1, ex, ey + 1, P["WD1"], 2)
    yy, xx = np.mgrid[0:H, 0:W]
    shade_px(trunk, yy < crown_bot + 6)
    shade_px(trunk, (yy < crown_bot + 2) & (bayer(H, W) < 0.5))
    if variant == 1:   # hollow at the foot
        hol = ellipse_mask(W, H, cx + 1, foot - 9, 4, 6) & trunk.on
        trunk.col[hol] = P["N0"]
        trunk.col[hol & (xx < cx - 1)] = P["WD0"]
    trunk = selout(stack([limbs, trunk]), 1)
    # sacred rope with zig-zag paper charms around the trunk
    rope = Layer(W, H)
    ry_ = foot - 30
    tw = 20 + 4
    for x in range(int(cx - tw / 2) - 1, int(cx + tw / 2) + 2):
        sag = int(round(1.5 * math.sin((x - (cx - tw / 2)) / tw * math.pi)))
        rope.set(x, ry_ + sag, P["EA4"] if (x % 3) else P["EA3"])
        rope.set(x, ry_ + sag + 1, P["EA2"])
    for px_ in (int(cx - 6), int(cx + 4)):
        for i, (dx, dy) in enumerate(((0, 2), (1, 3), (0, 4), (1, 5), (0, 6), (1, 7))):
            rope.set(px_ + dx, ry_ + dy, P["N7"] if i % 2 == 0 else P["N6"])
    rope = selout(rope, 1)
    layers = [trunk, crown, rope]
    if variant == 0:
        for (lx, ly, ln) in ((24, 66, 8), (84, 60, 6)):
            st = Layer(W, H)
            for y in range(ly - ln, ly):
                st.set(lx + 2, y, P["WD0"])
            layers.append(st)
            layers.append(lantern_box(W, H, lx, ly + 4, 5, 7))
    return stack(layers).to_rgba(), pv


# ============================================================================================ house
SHUTTERS = [("RD1", "RD2", "RD0"), ("HC1", "HC2", "HC0"), ("FO1", "FO2", "FO0"), ("WD1", "WD2", "WD0")]


def thatch_course_tex(W: int, H: int, key: str) -> np.ndarray:
    """Straw-course index map: 0..3 (0 = course highlight, 3 = dark course line), as an int array."""
    r = rng("thatchc", key)
    yy, xx = np.mgrid[0:H, 0:W]
    jitter = np.round(np.sin(xx * 2 * math.pi / 37 + 0.7) * 0.8 + np.sin(xx * 2 * math.pi / 13) * 0.5).astype(int)
    ry = (yy + jitter) % 4
    band = (yy + jitter) // 4
    tone = r.random((H // 4 + 4, W))
    for _ in range(2):   # straw bundles 2-4 px wide instead of single-pixel noise
        tone = (tone + np.roll(tone, 1, 1) + np.roll(tone, -1, 1)) / 3.0
    ranks = tone.argsort(axis=1).argsort(axis=1) / (W - 1)
    v = ranks[np.clip(band, 0, H // 4 + 3), xx]
    line = (ry == 3) & (v < 0.8)
    out = np.where(line, 3, np.where(ry == 0, np.where(v > 0.55, 0, 1), np.where(v > 0.3, 1, 2)))
    out = np.where((ry == 2) & (v < 0.18), 2, out)
    return out


def window(W: int, H: int, x0: int, y0: int, ww: int, wh: int, shutter: tuple[str, str, str], key: str,
           flowers: bool = True) -> Layer:
    lay = Layer(W, H)
    x1, y1 = x0 + ww - 1, y0 + wh - 1
    # deep frame
    lay.fill(rect_mask(W, H, x0 - 1, y0 - 1, x1 + 1, y1 + 1), P["WD1"])
    lay.fill(rect_mask(W, H, x0, y0, x1, y1), P["GD3"])
    lay.fill(rect_mask(W, H, x0, y0, x0 + ww // 2 - 2, y0 + wh // 2 - 2), P["GD4"])
    lay.fill(rect_mask(W, H, x0 + ww // 2 + 1, y0 + wh // 2 + 1, x1, y1), P["GD2"])
    lay.col[y0:y1 + 1, x0 + ww // 2] = P["WD1"]
    lay.col[y0 + wh // 2, x0:x1 + 1] = P["WD1"]
    lay.col[y0, x0:x1 + 1] = P["GD1"]   # shadow of the lintel on the glass
    lay.col[y0 - 2, x0 - 2:x1 + 3] = P["WD2"]   # lintel
    lay.col[y0 - 2, x0 - 2] = P["WD3"]
    win = selout(lay, 2)
    sh = Layer(W, H)
    sw = max(4, ww // 3 + 1)
    for sx in (x0 - sw - 2, x1 + 3):
        sh.fill(rect_mask(W, H, sx, y0 - 1, sx + sw - 1, y1 + 1), P[shutter[0]])
        sh.col[y0 - 1:y1 + 2, sx] = P[shutter[1]]
        for yv in range(y0 + 1, y1 + 1, 3):
            sh.col[yv, sx + 1:sx + sw] = P[shutter[2]]
        sh.set(sx + (sw - 1 if sx > x1 else 0), y0 + wh // 2, P["ST1"])
    sill = Layer(W, H)
    sill.fill(rect_mask(W, H, x0 - 3, y1 + 2, x1 + 3, y1 + 2), P["WD3"])
    sill.fill(rect_mask(W, H, x0 - 2, y1 + 3, x1 + 2, y1 + 5), P["WD1"])
    sill.col[y1 + 3, x0 - 2:x1 + 3] = P["WD2"]
    out = [selout(sh, 1), win, selout(sill, 1)]
    if flowers:
        fl = Layer(W, H)
        r = rng("flowers", key)
        for x in range(x0 - 2, x1 + 3):
            if r.random() < 0.85:
                fl.set(x, y1 + 1, P["FO3"] if r.random() < 0.6 else P["FO2"])
            if r.random() < 0.5:
                fl.set(x, y1, P["FO3"])
            if r.random() < 0.3:
                fl.set(x, y1 - (1 if r.random() < 0.5 else 0), P[["RD3", "GD3", "FX2", "N7"][int(r.integers(0, 4))]])
        out.append(fl)
    return stack(out)


def door(W: int, H: int, x0: int, foot: int, dw: int, dh: int, double: bool = False) -> Layer:
    """Arched plank door with a timber frame, iron hinges and a brass ring; (x0, foot) = left edge, bottom row."""
    y0 = foot - dh + 1
    x1 = x0 + dw - 1
    fr = Layer(W, H)
    fr.fill(rect_mask(W, H, x0 - 3, y0 - 3, x1 + 3, foot), P["WD1"])
    fr.col[y0 - 3:foot + 1, x0 - 3] = P["WD2"]
    fr.col[y0 - 3:foot + 1, x0 - 2] = P["WD2"]
    fr.col[y0 - 3, x0 - 3:x1 + 4] = P["WD2"]
    lay = Layer(W, H)
    lay.fill(rect_mask(W, H, x0, y0, x1, foot), P["WD2"])
    for x in range(x0 + 3, x1, 4):
        lay.col[y0:foot + 1, x] = P["WD1"]
    lay.col[y0:foot + 1, x0] = P["WD3"]
    lay.col[y0:foot + 1, x0 + 1] = P["WD3"]
    lay.col[y0:foot + 1, x1] = P["WD1"]
    # round arch: cut the corners of the leaf and the frame
    rr = dw / 2
    yy, xx = np.mgrid[0:H, 0:W]
    acx, acy = x0 + dw / 2, y0 + rr
    arch_cut = (yy < acy) & (((xx + 0.5 - acx) / rr) ** 2 + ((yy + 0.5 - acy) / rr) ** 2 > 1)
    lay.on &= ~arch_cut
    fr_cut = (yy < acy) & (((xx + 0.5 - acx) / (rr + 3)) ** 2 + ((yy + 0.5 - acy) / (rr + 3)) ** 2 > 1)
    fr.on &= ~fr_cut
    # shadow inside the top of the opening
    lay.col[(yy < acy) & lay.on & (((xx + 0.5 - acx) / rr) ** 2 + ((yy + 0.5 - acy) / rr) ** 2 > 0.72)] = P["WD1"]
    for hy in (y0 + dh // 3, foot - dh // 5):
        if double:
            lay.col[hy:hy + 2, x0 + 1:x1] = P["ST1"]
        else:
            lay.col[hy:hy + 2, x0 + 1:x0 + dw * 2 // 3] = P["ST1"]
        lay.col[hy, x0 + 1:x0 + (dw - 1 if double else dw * 2 // 3)] = P["ST2"]
    if double:
        lay.col[y0:foot + 1, int(acx) - 1] = P["WD0"]
        for hx in (int(acx) - 4, int(acx) + 2):
            lay.set(hx, y0 + dh // 2, P["GD3"])
            lay.set(hx + 1, y0 + dh // 2 + 1, P["GD1"])
    else:
        hx, hy = x1 - 4, y0 + dh // 2 + 2
        for (dx, dy, c) in ((0, 0, "GD3"), (1, 0, "GD2"), (-1, 1, "GD2"), (2, 1, "GD1"), (0, 2, "GD1"), (1, 2, "GD0")):
            lay.set(hx + dx, hy + dy, P[c])
    return stack([selout(fr, 1), lay])


def house(w: int, h: int, door_col: int, main: bool, key: str) -> tuple[np.ndarray, tuple[int, int], dict]:
    """Half-timbered thatch cottage that fills a w x h tile block exactly (+32 px headroom for the chimney).
    Hipped thatch roof seen from the front-top (back slope, ridge, lit left hip, dark right hip, front slope), a wall
    of 64 px (main building: 88 px, two-storey with a sign) with windows, braces, plinth, the door in door_col.
    Returns (rgba, pivot, info) - pivot = (W/2, H): the bottom edge of the block."""
    W = w * 32
    Hb = h * 32
    CH = 32
    H = Hb + CH
    pv = (W // 2, H)
    foot = H - 1
    r = rng("house", key)
    yy, xx = np.mgrid[0:H, 0:W]
    b = bayer(H, W)
    wall_h = 88 if main else 64
    wall_h = min(wall_h, Hb - 40)
    wi = 6
    wx0, wx1 = wi, W - 1 - wi
    wall_top = H - wall_h
    shutter = SHUTTERS[int(r.integers(0, len(SHUTTERS)))] if not main else SHUTTERS[0]
    # ------------------------------------------------------------------ wall
    wall = Layer(W, H)
    wm = rect_mask(W, H, wx0, wall_top, wx1, foot)
    wall.fill(wm, P["EA4"])
    pl_tex = leaf_noise("plaster" + key, H, W)
    wall.col[wm & (pl_tex < 0.16)] = P["EA3"]
    _ = b
    ph = 8
    plinth_top = foot - ph + 1
    stone = Layer(W, H)
    stone.fill(rect_mask(W, H, wx0 - 1, plinth_top, wx1 + 1, foot), P["SN2"])
    stone.col[plinth_top, wx0 - 1:wx1 + 2] = P["SN3"]
    for row, y in enumerate(range(plinth_top + 1, foot + 1, 4)):
        stone.col[min(foot, y + 3), wx0 - 1:wx1 + 2] = P["SN1"]
        off = 0 if row % 2 == 0 else 5
        for x in range(wx0 - 1 + off, wx1 + 1, 10):
            stone.col[y:min(foot, y + 3) + 1, x] = P["SN1"]
            if x + 1 <= wx1:
                stone.set(x + 1, y, P["SN3"])
    stone.col[foot, wx0 - 1:wx1 + 2] = P["SN0"]
    # timber frame
    beam_top = wall_top + 4
    sill_y = plinth_top - 3
    dw, dh = (34, 58) if main else (26, 50)
    dw = min(dw, 34)
    dcx = int(np.clip(door_col * 32 + 16, wx0 + dw // 2 + 6, wx1 - dw // 2 - 6))
    dx0 = dcx - dw // 2
    # panel posts: one each side of the door, then every ~52 px
    posts = {wx0, wx1 - 3, dx0 - 7, dx0 + dw + 4}
    x = dx0 - 7 - 52
    while x > wx0 + 20:
        posts.add(x)
        x -= 52
    x = dx0 + dw + 4 + 52
    while x < wx1 - 22:
        posts.add(x)
        x += 52
    posts = sorted(p for p in posts if wx0 <= p <= wx1 - 3)
    upper_rail = None
    if main:
        upper_rail = wall_top + 30
    rail_y = (wall_top + sill_y) // 2 + (8 if main else 2)
    for px in posts:
        wall.col[beam_top:sill_y + 1, px:px + 3] = P["WD1"]
        wall.col[beam_top:sill_y + 1, px] = P["WD2"]
        wall.col[beam_top:sill_y + 1, px + 2] = P["WD0"]
    for (y, th) in ((beam_top, 3), (sill_y - 1, 3), (rail_y, 2)) + (((upper_rail, 3),) if main else ()):
        wall.col[y:y + th, wx0:wx1 + 1] = P["WD1"]
        wall.col[y, wx0:wx1 + 1] = P["WD2"]
    if main:   # jettied upper storey: the upper beam casts a shadow on the lower wall
        wall.col[upper_rail + 3, wx0:wx1 + 1] = P["WD0"]
        wall.col[(yy == upper_rail + 4) & wm & (b < 0.5)] = P["EA2"]
    # panels: windows / braces
    spans = list(zip(posts[:-1], posts[1:]))
    feats = []
    for i, (a, b_) in enumerate(spans):
        if a <= dcx <= b_ + 3:
            continue
        if b_ - a < 22:
            continue
        feats.append((a + 3, b_))
    front = []
    ww, wh = (12, 14) if not main else (12, 14)
    for i, (a, b_) in enumerate(feats):
        mid = (a + b_) // 2
        lower_top = (upper_rail + 6) if main else beam_top + 3
        if (i + int(r.integers(0, 2))) % 3 != 2 or len(feats) <= 2:
            wy = lower_top + max(4, (rail_y - lower_top) // 2 - wh // 2 + 2)
            front.append(window(W, H, mid - ww // 2, wy, ww, wh, shutter, f"{key}{i}"))
        else:
            # cross brace in the lower panel + small round window above
            for k in range(sill_y - rail_y - 3):
                xa = a + 2 + int(k * (b_ - a - 6) / max(1, sill_y - rail_y - 3))
                wall.col[rail_y + 2 + k, xa:xa + 2] = P["WD1"]
                xb = b_ - 3 - int(k * (b_ - a - 6) / max(1, sill_y - rail_y - 3))
                wall.col[rail_y + 2 + k, xb:xb + 2] = P["WD1"]
            wy = lower_top + max(3, (rail_y - lower_top) // 2 - 4)
            wnd = Layer(W, H)
            wm2 = ellipse_mask(W, H, mid, wy + 4, 4, 4)
            wnd.fill(wm2, P["GD3"])
            wnd.col[wm2 & (xx > mid)] = P["GD2"]
            wnd.col[wm2 & (np.abs(xx + 0.5 - mid) < 0.6)] = P["WD1"]
            front.append(selout(wnd, 2))
        if main:   # upper storey windows
            front.append(window(W, H, mid - 5, wall_top + 11, 10, 11, shutter, f"{key}u{i}", flowers=False))
    if main:   # upper windows above the door too + a signboard with the lantern emblem
        sg = Layer(W, H)
        sy0 = upper_rail - 16
        sg.fill(rect_mask(W, H, dcx - 14, sy0, dcx + 13, sy0 + 11), P["WD2"])
        sg.col[sy0, dcx - 14:dcx + 14] = P["WD3"]
        sg.col[sy0 + 11, dcx - 14:dcx + 14] = P["WD0"]
        sg.col[sy0:sy0 + 12, dcx + 13] = P["WD0"]
        emb = [(0, -3), (-1, -2), (1, -2), (-2, -1), (2, -1), (-2, 0), (2, 0), (-2, 1), (2, 1), (-1, 2), (1, 2), (0, 2),
               (0, -1), (0, 0), (0, 1), (-1, 3), (1, 3)]
        for (ex, ey) in emb:
            sg.set(dcx + ex, sy0 + 5 + ey, P["GD3"] if ey < 1 else P["GD2"])
        front.append(selout(sg, 2))
    # under-eave shadow (the eave overlaps the wall top by 6 px, shadow below it)
    eave_y = wall_top + 5
    shade_px(wall, wm & (yy >= eave_y) & (yy < eave_y + 3))
    shade_px(wall, wm & (yy >= eave_y + 3) & (yy < eave_y + 6) & (b < 0.5))
    # side edges: lit left corner post, dark right
    wall.col[wall_top:foot + 1, wx0] = P["WD2"]
    wall.col[wall_top:foot + 1, wx1] = P["WD0"]
    shade_px(wall, wm & (xx >= wx1 - 3))
    wall = selout(wall, 2)
    stone = selout(stone, 2)
    dr = door(W, H, dx0, foot - 3, dw, dh - 3, double=main)
    step = Layer(W, H)
    step.fill(rect_mask(W, H, dx0 - 5, foot - 2, dx0 + dw + 4, foot), P["SN3"])
    step.col[foot - 2, dx0 - 5:dx0 + dw + 5] = P["SN4"]
    step.col[foot, dx0 - 5:dx0 + dw + 5] = P["SN1"]
    step.col[foot - 2:foot + 1, dx0 + dw + 4] = P["SN1"]
    step = selout(step, 2)
    lan_x = dx0 + dw + 6 if dx0 + dw + 14 < wx1 else dx0 - 13
    lan = lantern_box(W, H, lan_x, foot - dh + 6, 6, 8)
    hook = Layer(W, H)
    hx = lan_x + 3
    for k in range(5):
        hook.set(hx + (k - 4 if lan_x > dcx else 4 - k), foot - dh, P["ST0"])
    hook.set(hx, foot - dh + 1, P["ST1"])
    # ------------------------------------------------------------------ roof
    eave = eave_y + 2                   # lowest roof row
    rtop = CH
    D = eave - rtop + 1
    rx0, rx1 = 1, W - 2
    y_r = rtop + max(6, int(D * 0.3))
    hx_ = int(min(D * 0.62, (rx1 - rx0) * 0.3))
    roof = Layer(W, H)
    rm = rect_mask(W, H, rx0, rtop, rx1, eave)
    # plane id: 0 back, 1 front, 2 left hip, 3 right hip
    fy = yy.astype(float)
    lx_up = rx0 + hx_ * (fy - rtop) / max(1, y_r - rtop)
    lx_dn = rx0 + hx_ * (eave - fy) / max(1, eave - y_r)
    lbound = np.where(fy <= y_r, lx_up, lx_dn)
    rbound = rx1 - (lbound - rx0)
    plane = np.where(fy <= y_r, 0, 1)
    plane = np.where(xx < lbound, 2, plane)
    plane = np.where(xx > rbound, 3, plane)
    tex = thatch_course_tex(W, H, key)
    gd = ["GD0", "GD1", "GD2", "GD3"]
    # tone index: course tex 0..3 -> base offsets per plane (0 = lightest)
    base_lv = {0: 2, 1: 2, 2: 3, 3: 1}   # left hip lightest, right hip darkest
    lvl = np.zeros((H, W), dtype=int)
    for pid, bl in base_lv.items():
        t_ = np.where(tex == 0, bl + 1, np.where(tex == 1, bl, np.where(tex == 2, bl - 1, bl - 2)))
        lvl = np.where(plane == pid, t_, lvl)
    lvl = np.clip(lvl, 0, 3)
    roof.fill(rm, P["GD1"])
    for i in range(4):
        roof.col[rm & (lvl == i)] = P[gd[i]]
    roof.col[rm & (tex == 3) & (plane != 3)] = np.array(P["GD0"])
    roof.col[rm & (tex == 3) & (plane == 3)] = np.array(P["WD1"])
    # big-form: the lower front slope and the back slope edge are darker (curvature of the thatch)
    shade_px(roof, rm & (plane == 1) & (yy > eave - 8) & (tex >= 1))
    light_px(roof, rm & (plane == 1) & (yy < y_r + 6) & (yy > y_r + 3) & (tex <= 1))
    # hip ridges (bound straw rolls) and the ridge cap
    ridge = Layer(W, H)
    for y in range(rtop, eave + 1):
        lb = int(round(lbound[y, 0]))
        rb = int(round(rbound[y, 0]))
        ridge.set(lb, y, P["GD3"])
        ridge.set(lb + 1, y, P["GD2"])
        ridge.set(rb, y, P["GD1"])
        ridge.set(rb - 1, y, P["GD0"])
    rl, rr_ = rx0 + hx_, rx1 - hx_
    ridge.fill(rect_mask(W, H, rl - 1, y_r - 2, rr_ + 1, y_r + 2), P["GD2"])
    ridge.col[y_r - 2, rl - 1:rr_ + 2] = P["GD3"]
    ridge.col[y_r + 2, rl - 1:rr_ + 2] = P["GD0"]
    ridge.col[y_r + 3, rl:rr_ + 1] = P["WD1"]
    for x in range(rl + 2, rr_, 7):   # bindings
        ridge.col[y_r - 1:y_r + 2, x] = P["WD1"]
        ridge.col[y_r - 1:y_r + 2, x + 1] = P["GD1"]
    # eave lip: thick rolled edge with ragged straw ends
    lip = Layer(W, H)
    lip.fill(rect_mask(W, H, rx0, eave - 3, rx1, eave), P["GD2"])
    lip.col[eave - 3, rx0:rx1 + 1] = P["GD3"]
    lip.col[eave - 1, rx0:rx1 + 1] = P["GD1"]
    lip.col[eave, rx0:rx1 + 1] = P["GD0"]
    for x in range(rx0, rx1 + 1):
        if r.random() < 0.3:
            lip.set(x, eave + 1, P["GD0"] if r.random() < 0.7 else P["WD1"])
    lip.col[eave - 3:eave + 1, rx0] = P["GD3"]
    lip.col[eave - 3:eave + 1, rx1] = P["GD0"]
    # weathering: moss + a patch of newer straw
    mt = leaf_noise("roofmoss" + key, H, W)
    mcx = r.uniform(W * 0.15, W * 0.85)
    mcy = r.uniform(y_r + 8, eave - 6)
    moss = rm & ellipse_mask(W, H, mcx, mcy, W * 0.1, D * 0.1) & (mt < 0.62) & (plane == 1)
    roof.col[moss] = P["FO2"]
    roof.col[moss & (tex >= 3)] = P["FO1"]
    roof.col[moss & (tex == 0) & (mt < 0.5)] = P["FO3"]
    if r.random() < 0.7:
        pcx = r.uniform(W * 0.2, W * 0.8)
        patch = rm & ellipse_mask(W, H, pcx, y_r + D * 0.35, W * 0.07, D * 0.1) & (plane == 1)
        light_px(roof, patch & (tex <= 2))
    roof = stack([roof, ridge])
    roof = stack([roof, lip])
    roof = selout(roof, 2)
    # chimney
    ch = Layer(W, H)
    cw = 14 if not main else 16
    cxl = int(W * (0.7 if r.random() < 0.6 else 0.28)) - cw // 2
    c_top = rtop - 22
    c_bot = y_r + 6
    ch.fill(rect_mask(W, H, cxl, c_top + 3, cxl + cw - 1, c_bot), P["SN2"])
    ch.col[c_top + 3:c_bot + 1, cxl] = P["SN3"]
    ch.col[c_top + 3:c_bot + 1, cxl + 1] = P["SN3"]
    ch.col[c_top + 3:c_bot + 1, cxl + cw - 2:cxl + cw] = P["SN1"]
    for row, y in enumerate(range(c_top + 6, c_bot, 4)):
        ch.col[y, cxl:cxl + cw] = P["SN1"]
        off = 0 if row % 2 == 0 else 4
        for x in range(cxl + off + 2, cxl + cw - 1, 7):
            ch.col[y - 3:y, x] = P["SN1"]
    ch.fill(rect_mask(W, H, cxl - 2, c_top, cxl + cw + 1, c_top + 3), P["SN3"])
    ch.col[c_top, cxl - 2:cxl + cw + 2] = P["SN4"]
    ch.col[c_top + 3, cxl - 2:cxl + cw + 2] = P["SN1"]
    ch.fill(rect_mask(W, H, cxl + 2, c_top + 1, cxl + cw - 3, c_top + 2), P["N0"])
    ch.col[c_top + 1, cxl + 2] = P["N2"]
    # chimney shadow on the roof (to the lower right)
    ch_sh = rect_mask(W, H, cxl + cw, c_bot - 8, cxl + cw + 5, c_bot + 4) & roof.on
    shade_px(roof, ch_sh)
    # thatch tucked around the chimney base
    ch.col[c_bot - 1:c_bot + 1, cxl:cxl + cw] = P["GD1"]
    ch = selout(ch, 2)
    out = stack([wall, stone, *front, dr, step, hook, lan, roof, ch])
    info = {"door_px": [int(dx0 - pv[0]), int(foot - dh + 1 - pv[1]), int(dw), int(dh)], "wall_h": int(wall_h),
            "roof_depth": int(D)}
    return out.to_rgba(), pv, info

