#!/usr/bin/env python3
"""TASK-M1-A4 scale study - parametric study props (sketch quality, exact sizes).

Every function draws one prop at an arbitrary pixel size with the house style of the M1 environment generators
(tools/art/envlib.py): base palette only, binary alpha, light from the upper left, 1 px sel-out outline per layer.
Texture density stays at 1 px (nothing is upscaled), only the silhouettes and part sizes grow.

A Prop = RGBA array + foot point (pivot, the y-sort line) + ground-shadow spec. These props are NOT game assets: they
live in art/source/scale_study/ and only serve the CD's scale decision.
"""
from __future__ import annotations

import math
import sys
from dataclasses import dataclass, field
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from envlib import PAL, ROOT, T, Layer, bayer, darker, ellipse_mask, lighter, rect_mask, rng, sphere_shade  # noqa: E402,F401

P = PAL
LIGHT = np.array([-0.55, -0.65, 0.52])
LIGHT = LIGHT / np.linalg.norm(LIGHT)


def up16(v: float) -> int:
    return int(math.ceil(v / 16.0)) * 16


@dataclass
class Prop:
    name: str
    rgba: np.ndarray                 # (H, W, 4) uint8, alpha 0/255
    pivot: tuple[int, int]           # foot point inside the image (x, y) - the y-sort line
    shadows: list[tuple] = field(default_factory=list)  # ("ellipse", dx, dy, rx, ry) | ("sil", dx, dy)
    size: tuple[int, int] = (0, 0)   # measured opaque bbox (w, h)

    def __post_init__(self) -> None:
        a = self.rgba[..., 3] > 0
        ys, xs = np.nonzero(a)
        self.size = (int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)) if len(xs) else (0, 0)


def stack(layers: list[Layer]) -> Layer:
    """Composite back -> front (first = back)."""
    out = Layer(layers[0].w, layers[0].h)
    for lay in layers:
        out = lay.over(out)
    return out


def ramp_level(val: np.ndarray, n: int, dither_amp: float = 0.8) -> np.ndarray:
    h, w = val.shape
    return np.clip(val * (n - 0.01) + (bayer(h, w) - 0.5) * dither_amp, 0, n - 1).astype(int)


# ============================================================================================== trees
def broadleaf(key: str, W: int, H: int, ramp: list[str], crown_frac: float = 0.74, sparkle: str | None = None,
              squash: float = 1.0) -> Prop:
    """Deciduous tree: lumpy crown of leaf clusters over a visible trunk with a root flare.
    W x H = canvas; the crown takes ~crown_frac of the height, the foot (pivot) is the trunk base."""
    r = rng("ss_broadleaf", key, W, H)
    n = len(ramp)
    cols = [P[c] for c in ramp]
    yy, xx = np.mgrid[0:H, 0:W]
    foot_y = H - 3
    crown_h = int(H * crown_frac)
    cx = W / 2 + r.uniform(-0.8, 0.8)
    cy = crown_h / 2 + 1
    rx, ry = W / 2 - 2.0, (crown_h / 2 - 1.0) * squash
    nx, ny = (xx + 0.5 - cx) / rx, (yy + 0.5 - cy) / ry
    d2 = nx * nx + ny * ny
    nz = np.sqrt(np.clip(1 - d2, 0, 1))
    glam = np.clip(nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2], 0, 1)

    crown = Layer(W, H)
    sp = 6 + W // 32                          # leaf-cluster spacing: 8 px at 64 wide, 9 px at 96
    rc0 = sp * 0.78
    base = ((xx + 0.5 - cx) / (rx - rc0 * 0.6)) ** 2 + ((yy + 0.5 - cy) / (ry - rc0 * 0.6)) ** 2 <= 1
    lv = ramp_level(glam * 0.55, n - 1)       # the deep interior between clusters is dark
    for i in range(n - 1):
        crown.fill(base & (lv == i), cols[i])
    centres = []
    gy = 0
    y = cy - ry
    while y < cy + ry + sp:
        off = (sp / 2) if gy % 2 else 0
        x = cx - rx + off
        while x < cx + rx + sp:
            jx, jy = x + r.uniform(-sp * 0.3, sp * 0.3), y + r.uniform(-sp * 0.25, sp * 0.25)
            if ((jx - cx) / (rx - rc0 * 0.75)) ** 2 + ((jy - cy) / (ry - rc0 * 0.75)) ** 2 <= 1:
                centres.append((jx, jy, rc0 * r.uniform(0.85, 1.15), r.uniform(0, 2 * math.pi)))
            x += sp
        y += sp * 0.82
        gy += 1
    centres.sort(key=lambda c: c[0] + c[1] * 1.3, reverse=True)    # lower-right first, upper-left (lit) on top
    for (sx, sy, sr, ph) in centres:
        ang = np.arctan2(yy + 0.5 - sy, xx + 0.5 - sx)
        rad = np.hypot(xx + 0.5 - sx, yy + 0.5 - sy)
        rr = sr * (0.88 + 0.12 * np.sin(3 * ang + ph))
        m = rad <= rr
        if not m.any():
            continue
        dx, dy = (xx + 0.5 - sx) / sr, (yy + 0.5 - sy) / sr
        z = np.sqrt(np.clip(1 - dx * dx - dy * dy, 0, 1))
        llam = np.clip(dx * LIGHT[0] + dy * LIGHT[1] + z * LIGHT[2], 0, 1)
        g = float(glam[int(min(H - 1, max(0, sy))), int(min(W - 1, max(0, sx)))])
        val = 0.62 * g + 0.48 * llam - 0.02
        lvl = ramp_level(val, n, 0.7)
        crease = (rad <= rr + 1.2) & ~m & crown.on & (((xx - sx) * 0.7 + (yy - sy)) > 0)
        crown.col[crease] = cols[0] if g < 0.45 else cols[1]
        for i in range(n):
            crown.fill(m & (lvl == i), cols[i])
    nzf = r.random((H, W))
    for y_, x_ in zip(*np.nonzero(crown.on & (nzf < 0.05))):
        crown.col[y_, x_] = darker(tuple(int(v) for v in crown.col[y_, x_]))
    if sparkle:
        lit = crown.on & (nzf > 0.975) & (glam > 0.6)
        crown.col[lit] = P[sparkle]
    crown = crown.with_outline(P[ramp[0]])

    # trunk (cylinder lit from the left) + root flare, partly hidden by the crown
    tw = max(5, int(round(W / 8)))
    tx0 = int(round(cx - tw / 2))
    t_top = int(crown_h * 0.6)
    trunk = Layer(W, H)
    wd = ["WD3", "WD2", "WD2", "WD1"]
    for y_ in range(t_top, foot_y + 1):
        flare = max(0, (y_ - (foot_y - 4))) if y_ > foot_y - 4 else 0
        x0, x1 = tx0 - flare, tx0 + tw - 1 + flare
        for x_ in range(x0, x1 + 1):
            t = (x_ - x0) / max(1, x1 - x0)
            trunk.set(x_, y_, P[wd[min(3, int(t * 4))]])
    br = rng("bark", key, W)
    for _ in range(tw * 3):
        x_ = int(br.integers(tx0 + 1, tx0 + tw - 1))
        y0 = int(br.integers(t_top, foot_y - 3))
        for k in range(int(br.integers(2, 5))):
            trunk.set(x_, y0 + k, P["WD1"])
    # root tips
    for sx_, dx_ in ((tx0 - 3, -1), (tx0 + tw + 2, 1)):
        trunk.set(sx_, foot_y, P["WD2"])
        trunk.set(sx_ + dx_, foot_y, P["WD1"])
    # crown shadow on the upper trunk
    sh = trunk.on & (yy < crown_h + max(3, tw // 2)) & (yy >= t_top)
    for y_, x_ in zip(*np.nonzero(sh)):
        trunk.col[y_, x_] = darker(tuple(int(v) for v in trunk.col[y_, x_]))
    trunk = trunk.with_outline(P["WD0"])
    out = stack([trunk, crown])
    return Prop(f"tree_{key}", out.to_rgba(), (int(round(cx)), foot_y),
                [("ellipse", int(W * 0.1), -1, W * 0.42, max(4.0, W * 0.13))])


def pine(key: str, W: int, H: int, ramp: list[str], tiers: int = 4) -> Prop:
    """Conifer: stacked, saw-edged tiers (front view), short trunk."""
    r = rng("ss_pine", key, W, H)
    cols = [P[c] for c in ramp]
    n = len(cols)
    yy, xx = np.mgrid[0:H, 0:W]
    foot_y = H - 3
    trunk_vis = max(6, int(H * 0.12))
    f_top, f_bot = 1, foot_y - trunk_vis
    fh = f_bot - f_top
    cx = W / 2
    lay = Layer(W, H)
    for i in reversed(range(tiers)):            # bottom tier first, upper tiers overlap it
        yb = f_top + fh * (i + 1) / tiers
        yt = max(f_top, yb - fh / tiers * 1.9) if i else f_top
        hw_max = (W / 2 - 2) * (0.38 + 0.62 * (i + 1) / tiers)
        t = np.clip((yy + 0.5 - yt) / max(1, yb - yt), 0, 1)
        hw = hw_max * (0.12 + 0.88 * t ** 0.85)
        saw = 2.5 * np.abs(((xx * 0.30 + i) % 2) - 1)
        m = (np.abs(xx + 0.5 - cx) <= hw) & (yy >= yt) & (yy + 0.5 <= yb - saw * (np.abs(xx + 0.5 - cx) / max(1, hw_max)))
        rel = (xx + 0.5 - cx) / np.maximum(hw, 1)
        val = 0.62 - rel * 0.33 - t * 0.38
        streak = (np.abs(np.sin((xx - cx) * 0.9 + (yy - yt) * 0.55 + i)) < 0.22) & (t > 0.25)
        lvl = ramp_level(val, n, 0.7)
        lvl = np.where(streak, np.maximum(lvl - 1, 0), lvl)
        if i < tiers - 1:   # cast shadow of this tier on the tier below
            shadow = np.zeros_like(m)
            shadow[2:, :] = m[:-2, :]
            shadow &= ~m & lay.on
            for y_, x_ in zip(*np.nonzero(shadow)):
                lay.col[y_, x_] = darker(tuple(int(v) for v in lay.col[y_, x_]))
        for k in range(n):
            lay.fill(m & (lvl == k), cols[k])
    tip = int(cx)
    lay.set(tip, f_top, cols[-1])
    lay = lay.with_outline(P[ramp[0]])
    tw = max(4, W // 10)
    trunk = Layer(W, H)
    for y_ in range(f_bot - 6, foot_y + 1):
        for k in range(tw):
            trunk.set(int(cx - tw / 2) + k, y_, P[["WD3", "WD2", "WD1", "WD1"][min(3, k * 4 // tw)]])
    trunk = trunk.with_outline(P["WD0"])
    out = stack([trunk, lay])
    return Prop(f"pine_{key}", out.to_rgba(), (int(cx), foot_y),
                [("ellipse", int(W * 0.12), -1, W * 0.40, max(4.0, W * 0.12))])


# ============================================================================================ village
def thatch(w: int, h: int) -> np.ndarray:
    import build_tilesets as bt
    tile = bt.thatch_tex("roof")
    reps = (h // T + 2, w // T + 2, 1)
    return np.tile(tile, reps)[:h, :w]


def door_layer(W: int, H: int, x0: int, y0: int, dw: int, dh: int) -> Layer:
    """Plank door with a rounded top, iron hinges and a brass handle; (x0, y0) = top-left of the leaf."""
    lay = Layer(W, H)
    x1, y1 = x0 + dw - 1, y0 + dh - 1
    lay.fill(rect_mask(W, H, x0, y0, x1, y1), P["WD2"])
    for x in range(x0 + 1, x1, 4):
        lay.col[y0:y1 + 1, x] = P["WD1"]
    lay.col[y0:y1 + 1, x0] = P["WD3"]
    lay.col[y0:y1 + 1, x0 + 1] = P["WD3"]
    lay.col[y0:y1 + 1, x1] = P["WD1"]
    # rounded top (arch): cut the corners
    cut = max(2, dw // 6)
    for k in range(cut):
        for j in range(cut - k):
            lay.on[y0 + k, x0 + j] = False
            lay.on[y0 + k, x1 - j] = False
    lay.col[y0, x0:x1 + 1] = P["WD3"]
    for hy in (y0 + dh // 4, y0 + dh * 3 // 4):       # hinges
        lay.col[hy:hy + 2, x0:x0 + dw * 2 // 3] = P["ST1"]
        lay.col[hy, x0:x0 + dw * 2 // 3] = P["ST2"]
    hx, hy = x1 - max(2, dw // 6), y0 + dh // 2       # handle
    lay.set(hx, hy, P["GD3"])
    lay.set(hx, hy + 1, P["GD1"])
    lay.set(hx - 1, hy, P["GD2"])
    return lay.with_outline(P["WD0"])


def hanging_lantern(W: int, H: int, x: int, y: int, s: int) -> Layer:
    """Small lantern (s = body height) hanging from a bracket at (x, y) on the wall."""
    lay = Layer(W, H)
    w = max(3, s * 2 // 3)
    lay.fill(rect_mask(W, H, x, y + 2, x + w - 1, y + 1 + s), P["GD3"])
    lay.col[y + 2, x:x + w] = P["GD1"]
    lay.col[y + 1 + s, x:x + w] = P["GD1"]
    lay.col[y + 3:y + 1 + s, x + w // 2] = P["GD4"]
    lay.set(x + w // 2, y + 2 + s // 2, P["FX3"])
    lay.set(x + w // 2, y + 1, P["GD1"])
    out = lay.with_outline(P["GD0"])
    for k in range(-2, w // 2 + 1):
        out.set(x + w // 2 + k - (w // 2 + 1), y, P["WD0"])
    return out


def window_layer(W: int, H: int, x0: int, y0: int, ww: int, wh: int) -> Layer:
    lay = Layer(W, H)
    x1, y1 = x0 + ww - 1, y0 + wh - 1
    lay.fill(rect_mask(W, H, x0, y0, x1, y1), P["GD3"])
    lay.fill(rect_mask(W, H, x0, y0, x0 + ww // 3, y0 + wh // 4), P["GD4"])
    lay.fill(rect_mask(W, H, x0 + ww // 2 + 1, y0 + wh // 2 + 1, x1, y1), P["GD2"])
    lay.col[y0:y1 + 1, x0 + ww // 2] = P["WD1"]
    lay.col[y0:y1 + 1, x0 + ww // 2 - 1] = P["WD1"]
    lay.col[y0 + wh // 2, x0:x1 + 1] = P["WD1"]
    win = lay.with_outline(P["WD0"])
    sill = Layer(W, H)
    sill.fill(rect_mask(W, H, x0 - 2, y1 + 2, x1 + 2, y1 + 2), P["WD3"])
    sill.fill(rect_mask(W, H, x0 - 1, y1 + 3, x1 + 1, y1 + 4), P["WD1"])
    r = rng("flowerbox", x0, y0)
    for x in range(x0 - 1, x1 + 2):
        if r.random() < 0.8:
            sill.set(x, y1 + 1, P["FO3"] if r.random() < 0.6 else P["FO2"])
        if r.random() < 0.22:
            sill.set(x, y1, P[["RD3", "GD3", "FX2"][int(r.integers(0, 3))]])
    # shutters
    sh = Layer(W, H)
    sw = max(3, ww // 4)
    for sx in (x0 - sw - 1, x1 + 2):
        sh.fill(rect_mask(W, H, sx, y0, sx + sw - 1, y1), P["RD1"])
        sh.col[y0:y1 + 1, sx] = P["RD2"]
        for yy_ in range(y0 + 2, y1, 3):
            sh.col[yy_, sx:sx + sw] = P["RD0"]
    return stack([sh.with_outline(P["RD0"]), win, sill.with_outline(P["WD0"])])


def house(key: str, wall_w: int, wall_h: int, roof_h: int, door: tuple[int, int], door_cx: int,
          window: tuple[int, int], chimney: bool = True, overhang: int = 4) -> Prop:
    """Half-timbered cottage, front view: thatch roof seen from above (roof_h px deep) over a wall_h px wall face.
    door_cx = door centre measured from the wall's left edge. Pivot = middle of the wall base (y-sort line)."""
    W = up16(wall_w + 2 * overhang + 4)
    chim_h = 14 if chimney else 0
    H = up16(roof_h + wall_h + chim_h + 4)
    ox = (W - wall_w) // 2
    base = H - 2                                    # last row of the plinth
    wall_top = base - wall_h + 1
    eave = wall_top + 2                             # the eave overlaps the top of the wall
    roof_top = eave - roof_h + 1
    rx0, rx1 = ox - overhang, ox + wall_w - 1 + overhang
    yy, xx = np.mgrid[0:H, 0:W]

    # --- wall
    wall = Layer(W, H)
    wm = rect_mask(W, H, ox, wall_top, ox + wall_w - 1, base)
    wall.fill(wm, P["EA4"])
    wall.col[wm & (yy > wall_top + wall_h * 0.55) & (bayer(H, W) < 0.25)] = P["EA3"]
    ph = max(6, wall_h // 7)
    plinth = rect_mask(W, H, ox, base - ph + 1, ox + wall_w - 1, base)
    wall.col[plinth] = P["SN2"]
    wall.col[base - ph + 1, ox:ox + wall_w] = P["SN1"]
    for row in range(base - ph + 2, base + 1, 3):
        off = 0 if (row // 3) % 2 else 4
        wall.col[row, ox:ox + wall_w] = P["SN1"]
        for x in range(ox + off, ox + wall_w, 8):
            wall.col[row:row + 3, x] = P["SN1"]
            if x + 1 < ox + wall_w:
                wall.col[min(base, row + 1), x + 1] = P["SN3"]
    # timber frame
    timber_bot = base - ph
    panels = max(2, round(wall_w / 56))
    posts = [ox + round(i * (wall_w - 3) / panels) for i in range(panels + 1)]
    for px in posts:
        wall.col[wall_top:timber_bot + 1, px:px + 3] = P["WD1"]
        wall.col[wall_top:timber_bot + 1, px] = P["WD2"]
    rail_y = wall_top + (timber_bot - wall_top) * 45 // 100
    wall.col[rail_y:rail_y + 2, ox:ox + wall_w] = P["WD1"]
    wall.col[rail_y, ox:ox + wall_w] = P["WD2"]
    wall.col[timber_bot - 1:timber_bot + 1, ox:ox + wall_w] = P["WD1"]
    wall.col[wall_top + 2:wall_top + 4, ox:ox + wall_w] = P["WD1"]
    # door + windows in the panels
    dw, dh = door
    dx0 = ox + door_cx - dw // 2
    panel_spans = list(zip(posts[:-1], posts[1:]))
    feats = []
    for (a, b) in panel_spans:
        mid = (a + b + 3) // 2
        if a <= dx0 + dw // 2 < b:
            continue
        feats.append(mid)
    ww, wh = window
    win_y = wall_top + max(6, (rail_y - wall_top) // 2 - wh // 4)
    layers_front = []
    for i, mid in enumerate(feats):
        if i % 2 == 0 or len(feats) <= 2:
            layers_front.append(window_layer(W, H, mid - ww // 2, win_y, ww, wh))
        else:   # brace
            a = mid - (posts[1] - posts[0]) // 2 + 4
            for k in range(rail_y - wall_top - 6):
                x = a + int(k * 1.2)
                wall.col[wall_top + 5 + k, x:x + 2] = P["WD1"]
    # under-eave shadow
    wall.col[wm & (yy >= wall_top) & (yy < wall_top + 5) & (bayer(H, W) < 0.5)] = P["EA2"]
    wall.col[wm & (yy >= wall_top) & (yy < wall_top + 2)] = P["EA1"]
    # wall side edges: plaster corner, lit left, dark right
    wall.col[wall_top:base + 1, ox] = P["WD2"]
    wall.col[wall_top:base + 1, ox + wall_w - 1] = P["WD0"]
    wall = wall.with_outline(P["WD0"])
    door_l = door_layer(W, H, dx0, base - dh + 1, dw, dh)
    step = Layer(W, H)
    step.fill(rect_mask(W, H, dx0 - 3, base - 1, dx0 + dw + 2, base), P["SN3"])
    step.col[base, dx0 - 3:dx0 + dw + 3] = P["SN2"]
    step = step.with_outline(P["SN0"])
    lantern = hanging_lantern(W, H, dx0 + dw + 3, base - dh + 2, max(5, dh // 7))

    # --- roof
    roof = Layer(W, H)
    rm = rect_mask(W, H, rx0, roof_top, rx1, eave)
    tex = thatch(W, H)
    roof.fill(rm, P["GD1"])
    roof.col[rm] = tex[rm]
    # big-form shading: the ridge zone is lit, the lower roof darker; left edge lit
    f = rng("roofshade", key).random()
    lower = rm & (yy > roof_top + (eave - roof_top) * 0.62) & (bayer(H, W) < 0.5)
    for y_, x_ in zip(*np.nonzero(lower)):
        roof.col[y_, x_] = darker(tuple(int(v) for v in roof.col[y_, x_]))
    _ = f
    roof.col[roof_top, rx0:rx1 + 1] = P["WD0"]
    roof.col[roof_top + 1, rx0:rx1 + 1] = P["GD3"]
    roof.col[roof_top + 2:roof_top + 4, rx0:rx1 + 1] = P["GD2"]
    roof.col[roof_top + 4, rx0:rx1 + 1] = P["GD0"]
    for x in range(rx0 + 2, rx1, 6):
        roof.col[roof_top + 2, x] = P["WD1"]
    roof.col[roof_top:eave + 1, rx0] = P["WD0"]
    roof.col[roof_top + 1:eave + 1, rx0 + 1] = P["WD3"]
    roof.col[roof_top + 1:eave + 1, rx0 + 2] = P["WD2"]
    roof.col[roof_top:eave + 1, rx1] = P["WD0"]
    roof.col[roof_top + 1:eave + 1, rx1 - 1] = P["WD1"]
    roof.col[eave - 1, rx0:rx1 + 1] = P["GD3"]
    roof.col[eave, rx0:rx1 + 1] = P["WD0"]
    # mossy patch
    mr = rng("moss", key)
    mx, my = int(mr.integers(rx0 + 10, rx1 - 20)), int(mr.integers(roof_top + 8, eave - 8))
    moss = ellipse_mask(W, H, mx, my, 9, 4) & rm & (bayer(H, W) < 0.4)
    roof.col[moss] = P["FO1"]
    layers_roof = [roof]
    if chimney:
        cw = 12
        cxl = rx0 + (rx1 - rx0) * 3 // 4
        ch = Layer(W, H)
        cm = rect_mask(W, H, cxl, roof_top - chim_h + 4, cxl + cw - 1, roof_top + roof_h // 3)
        ch.fill(cm, P["SN2"])
        ch.col[cm & (xx < cxl + 3)] = P["SN3"]
        ch.col[cm & (xx > cxl + cw - 4)] = P["SN1"]
        for row in range(roof_top - chim_h + 7, roof_top + roof_h // 3, 3):
            ch.col[row, cxl:cxl + cw] = P["SN1"]
        ch.fill(rect_mask(W, H, cxl - 1, roof_top - chim_h + 2, cxl + cw, roof_top - chim_h + 4), P["SN3"])
        ch.fill(rect_mask(W, H, cxl + 2, roof_top - chim_h + 2, cxl + cw - 3, roof_top - chim_h + 2), P["N1"])
        layers_roof.append(ch.with_outline(P["SN0"]))
    out = stack([wall, *layers_front, door_l, step, lantern, *layers_roof])
    return Prop(f"house_{key}", out.to_rgba(), (ox + wall_w // 2, base), [("sil", 4, 3)])


def lamp_post(h: int) -> Prop:
    """Street lamp: stone foot, wooden post, iron arm, glowing lantern on top. h = total height (px)."""
    W = 16 if h < 60 else 32
    H = up16(h + 3)
    cx = W // 2
    foot = H - 2
    top = foot - h + 1
    lan_h = max(9, h // 5)
    lan_w = max(6, lan_h * 3 // 4) | 1
    post = Layer(W, H)
    pw = 3
    post.fill(rect_mask(W, H, cx - pw // 2 - 1, top + lan_h + 1, cx - pw // 2 + pw - 2, foot - 3), P["WD2"])
    post.col[top + lan_h + 1:foot - 2, cx - pw // 2 - 1] = P["WD3"]
    base = rect_mask(W, H, cx - 5, foot - 4, cx + 3, foot)
    post.fill(base, P["SN2"])
    post.col[foot - 4, cx - 5:cx + 4] = P["SN3"]
    post.col[foot, cx - 5:cx + 4] = P["SN1"]
    post.col[foot - 3:foot + 1, cx + 3] = P["SN1"]
    # little cross arm below the lantern
    post.fill(rect_mask(W, H, cx - 4, top + lan_h + 3, cx + 2, top + lan_h + 3), P["WD1"])
    post = post.with_outline(P["WD0"])
    lan = Layer(W, H)
    lx0 = cx - lan_w // 2 - 1
    lan.fill(rect_mask(W, H, lx0, top + 2, lx0 + lan_w - 1, top + lan_h), P["GD3"])
    lan.col[top + 3:top + lan_h, lx0 + lan_w // 2] = P["GD4"]
    lan.col[top + 3:top + lan_h, lx0 + lan_w // 2 - 1] = P["GD4"]
    lan.set(lx0 + lan_w // 2, top + 2 + lan_h // 2, P["FX3"])
    lan.set(lx0 + lan_w // 2 - 1, top + 2 + lan_h // 2, P["FX3"])
    lan.col[top + lan_h, lx0:lx0 + lan_w] = P["GD1"]
    lan.col[top + 2, lx0:lx0 + lan_w] = P["GD1"]
    lan.col[top + 2:top + lan_h + 1, lx0 + lan_w - 1] = P["GD1"]
    lan.fill(rect_mask(W, H, lx0 + 1, top + 1, lx0 + lan_w - 2, top + 1), P["GD1"])
    lan.set(lx0 + lan_w // 2, top, P["GD1"])
    lan = lan.with_outline(P["GD0"])
    out = stack([post, lan])
    return Prop(f"lamp_{h}", out.to_rgba(), (cx, foot), [("ellipse", 2, 0, 6, 2.5)])


def barrel(w: int, h: int) -> Prop:
    W, H = up16(w + 4), up16(h + 4)
    cx = W / 2
    foot = H - 2
    top = foot - h + 1
    lid_ry = max(2.5, w * 0.2)
    yy, xx = np.mgrid[0:H, 0:W]
    lay = Layer(W, H)
    body = ellipse_mask(W, H, cx, (top + foot) / 2 + 1, w / 2, h * 0.78) & (yy >= top + lid_ry) & (yy <= foot)
    lay.fill(body, P["WD2"])
    rel = (xx + 0.5 - (cx - w / 2)) / w
    lay.col[body & (rel < 0.28)] = P["WD3"]
    lay.col[body & (rel > 0.72)] = P["WD1"]
    lay.col[body & (xx % 4 == 1) & (rel > 0.1) & (rel < 0.9)] = P["WD1"]
    for hy in (top + lid_ry + h * 0.14, foot - h * 0.16):
        hy = int(hy)
        lay.col[body & (yy >= hy) & (yy <= hy + (1 if h > 30 else 0))] = P["ST2"]
        lay.col[body & (yy == hy) & (rel < 0.3)] = P["ST3"]
    lid = ellipse_mask(W, H, cx, top + lid_ry, w / 2, lid_ry)
    lay.fill(lid, P["WD3"])
    lay.col[ellipse_mask(W, H, cx, top + lid_ry + 0.5, w / 2 - 2, lid_ry - 1.2) & lid] = P["WD2"]
    lay.col[lid & (yy >= top + lid_ry * 1.7)] = P["WD2"]
    lay.set(int(cx - w / 4), int(top + lid_ry - 1), P["EA4"])
    out = lay.with_outline(P["WD0"])
    return Prop(f"barrel_{w}x{h}", out.to_rgba(), (int(cx), foot), [("ellipse", 2, 0, w * 0.55, max(2.5, w * 0.16))])


def crate_layer(W: int, H: int, x0: int, foot: int, w: int, h: int) -> Layer:
    """Wooden crate, front face + top face seen from above (top depth ~ h/4)."""
    td = max(4, h // 4)
    y0 = foot - h + 1
    lay = Layer(W, H)
    top = rect_mask(W, H, x0, y0, x0 + w - 1, y0 + td - 1)
    lay.fill(top, P["WD3"])
    for y in range(y0 + 2, y0 + td - 1, 3):
        lay.col[y, x0:x0 + w] = P["WD2"]
    lay.col[y0, x0:x0 + w] = P["EA4"]
    face = rect_mask(W, H, x0, y0 + td, x0 + w - 1, foot)
    lay.fill(face, P["WD2"])
    lay.col[y0 + td, x0:x0 + w] = P["WD1"]
    for y in range(y0 + td + 4, foot, 4):
        lay.col[y, x0 + 2:x0 + w - 2] = P["WD1"]
    lay.col[y0 + td:foot + 1, x0:x0 + 2] = P["WD3"]
    lay.col[y0 + td:foot + 1, x0 + w - 2:x0 + w] = P["WD1"]
    lay.col[foot - 1:foot + 1, x0:x0 + w] = P["WD1"]
    fh = foot - (y0 + td)
    for k in range(fh):                       # diagonal brace
        x = x0 + 2 + int(k * (w - 5) / max(1, fh))
        lay.col[y0 + td + k, x:x + 2] = P["WD3"]
        lay.col[y0 + td + k, x + 2:x + 3] = P["WD1"]
    return lay.with_outline(P["WD0"])


def crate(w: int, h: int) -> Prop:
    W, H = up16(w + 4), up16(h + 4)
    x0 = (W - w) // 2
    lay = crate_layer(W, H, x0, H - 2, w, h)
    return Prop(f"crate_{w}x{h}", lay.to_rgba(), (W // 2, H - 2), [("sil", 3, 2)])


def crate_stack(w: int, h: int) -> Prop:
    """Big crate with a smaller crate stacked on top, offset to the right; h = total height."""
    hb = int(h * 0.6)
    ws, hs = int(w * 0.66), h - hb + max(4, hb // 4) - 1
    W, H = up16(w + ws // 3 + 6), up16(h + 4)
    x0 = 2
    foot = H - 2
    big = crate_layer(W, H, x0, foot, w, hb)
    small = crate_layer(W, H, x0 + w - ws + ws // 3, foot - hb + max(4, hb // 4) + 1, ws, hs)
    out = stack([big, small])
    return Prop(f"crates_{w}x{h}", out.to_rgba(), (x0 + w // 2, foot), [("sil", 3, 2)])


def market_crate(w: int, h: int) -> Prop:
    W, H = up16(w + 4), up16(h + 4)
    x0 = (W - w) // 2
    foot = H - 2
    lay = crate_layer(W, H, x0, foot, w, h)
    fruit = Layer(W, H)
    td = max(4, h // 4)
    y0 = foot - h + 1
    r = rng("ss_fruit", w)
    fr = 2.2 if w < 40 else 2.8
    step = int(fr * 2 + 1)
    for yrow in range(y0 - 2, y0 + td - 1, step - 2):
        for x in range(x0 + 2, x0 + w - 3, step):
            c = P[["RD2", "GD2", "FO3"][int(r.integers(0, 3))]]
            m = ellipse_mask(W, H, x + fr, yrow + fr, fr, fr)
            fruit.fill(m, c)
            fruit.set(int(x + fr - 1), int(yrow + fr - 1), lighter(c))
    out = stack([lay, fruit.with_outline(None)])
    return Prop(f"market_{w}x{h}", out.to_rgba(), (W // 2, foot), [("sil", 3, 2)])


def boulder(w: int, h: int, key: str = "b") -> Prop:
    W, H = up16(w + 4), up16(h + 4)
    cx, foot = W / 2, H - 2
    yy, xx = np.mgrid[0:H, 0:W]
    lay = Layer(W, H)
    rr = w / 2
    m, col = sphere_shade(W, H, cx, foot - h / 2 + 2, rr, [P["SN0"], P["SN1"], P["SN2"], P["SN3"]])
    m &= ellipse_mask(W, H, cx, foot - h / 2 + 1, w / 2, h / 2) & (yy <= foot)
    lay.fill(m, P["SN2"])
    lay.col[m] = col[m]
    import envlib
    moss = m & (envlib.blob_field(rng("ss_boulder", key), 2, max(W, H))[:H, :W] < 0.45) & (yy < foot - h * 0.45)
    lay.col[moss] = P["FO2"]
    lay.col[moss & (xx + yy < cx + foot - h * 0.6)] = P["FO3"]
    out = lay.with_outline(P["SN0"])
    return Prop(f"boulder_{w}x{h}", out.to_rgba(), (int(cx), foot), [("sil", 3, 2)])


# ======================================================================================== Everflame
def shrine(s: float) -> Prop:
    """The Everflame (tools/art/build_props.py shrine_frame) redrawn at scale s: same design, more pixels, 1 px rims."""
    import build_props as bp
    W = H = up16(64 * s)
    X = lambda x: int(round((x - 32) * s + W / 2))          # noqa: E731
    Y = lambda y: int(round((y - 64) * s + H))              # noqa: E731
    yy, xx = np.mgrid[0:H, 0:W]
    cx = W / 2
    dais = Layer(W, H)
    top = ellipse_mask(W, H, cx, Y(46), 27 * s, 13 * s)
    face = ellipse_mask(W, H, cx, Y(50), 27 * s, 13 * s) & ~top & (yy > Y(46))
    dais.fill(face, P["SN1"])
    dais.col[face & (xx > X(44))] = P["SN0"]
    dais.col[face & (xx < X(18))] = P["SN2"]
    for x in range(8, 58, 7):
        dais.col[face & (xx == X(x))] = P["SN0"]
    dais.fill(top, P["SN2"])
    dais.col[top & ~ellipse_mask(W, H, cx + 0.5, Y(46) + 0.5, 27 * s - 1, 13 * s - 1)] = P["SN1"]
    dais.col[top & ~ellipse_mask(W, H, cx - 1, Y(46) - 1, 27 * s - 0.5, 13 * s - 0.5) & (xx + yy < X(30) + Y(40))] = P["SN3"]
    ring = ellipse_mask(W, H, cx, Y(46), 20 * s, 9.5 * s) & ~ellipse_mask(W, H, cx, Y(46), 20 * s - 1, 9.5 * s - 1)
    dais.col[ring] = P["GD1"]
    dais.col[ring & (xx < X(30)) & (yy < Y(46))] = P["GD2"]
    for a in range(8):
        ang = a * math.pi / 4 + math.pi / 8
        x, y = int(cx + math.cos(ang) * 23.5 * s), int(Y(46) + math.sin(ang) * 11 * s)
        dais.set(x, y, P["GD2"])
        dais.set(x + 1, y, P["GD1"])
    glow_in = ellipse_mask(W, H, cx, Y(45), 15 * s, 7 * s)
    glow_out = ellipse_mask(W, H, cx, Y(45), 19 * s, 9 * s) & ~glow_in
    b = bayer(H, W)
    dais.col[top & glow_in & (b < 0.55)] = P["GD2"]
    dais.col[top & glow_in & (b < 0.2)] = P["GD3"]
    dais.col[top & glow_out & (b < 0.25)] = P["GD1"]
    dais = dais.with_outline(P["SN0"])

    pil = Layer(W, H)
    bp.cyl(pil, X(27), X(37), Y(26), Y(46), ["SN3", "SN2", "SN1", "SN0"])
    for x in (30, 33):
        pil.col[Y(27):Y(46), X(x)] = P["SN1"]
    pil.col[Y(27):Y(46), X(28)] = P["SN4"]
    pil.fill(rect_mask(W, H, X(24), Y(43), X(40), Y(48)), P["SN2"])
    pil.col[Y(43), X(24):X(40) + 1] = P["SN3"]
    pil.col[Y(48), X(24):X(40) + 1] = P["SN0"]
    pil.col[Y(43) + 1:Y(48), X(40)] = P["SN0"]
    pil.col[Y(43) + 1:Y(48), X(24)] = P["SN3"]
    pil.fill(rect_mask(W, H, X(23), Y(23), X(41), Y(27)), P["SN2"])
    pil.col[Y(23), X(23):X(41) + 1] = P["SN4"]
    pil.col[Y(27), X(23):X(41) + 1] = P["SN0"]
    pil.col[Y(28):Y(42), X(27) + 1][::2] = P["GD2"]
    pil = pil.with_outline(P["SN0"])

    back = Layer(W, H)
    for x in range(X(23), X(41) + 1):
        back.set(x, Y(13), P["GD1"])
    back = back.with_outline(P["GD0"])
    fl = Layer(W, H)
    bp.flame(fl, int(cx), Y(22), 0, 1.3 * s)
    r = rng("embers", 0)
    for _ in range(int(4 * s)):
        fl.set(int(r.integers(X(25), X(40))), int(r.integers(Y(0), Y(5))), P["GD4"] if r.random() < 0.5 else P["RD3"])
    fl_o = fl.with_outline(P["RD2"])
    front = Layer(W, H)
    bar_w = 1 if s < 1.6 else 2
    for x in range(23, 42, 6):
        lean = 0 if x == 32 else (1 if x < 32 else -1)
        for y in range(Y(14), Y(23)):
            xx_ = X(x) + (lean * max(1, int(s)) if y > Y(19) else 0)
            for k in range(bar_w):
                front.set(xx_ + k, y, P["GD3"] if x < 30 else P["GD2"] if x < 36 else P["GD1"])
    for x in range(X(22), X(42) + 1):
        for k in range(max(1, int(s))):
            front.set(x, Y(14) + k, P["GD3"] if x < X(31) else P["GD2"])
    for x in range(X(24), X(40) + 1):
        for k in range(max(1, int(s))):
            front.set(x, Y(22) + k, P["GD2"] if x < X(31) else P["GD1"])
        front.set(x, Y(22) + max(1, int(s)), P["GD1"])
    front = front.with_outline(P["GD0"])
    halo = Layer(W, H)
    hm = ellipse_mask(W, H, cx, Y(12), 16 * s, 12 * s) & ~ellipse_mask(W, H, cx, Y(12), 11 * s, 9 * s) & (b < 0.1)
    halo.fill(hm, P["GD3"])
    out = stack([halo, dais, pil, back, fl_o, front])
    return Prop(f"shrine_x{s}", out.to_rgba(), (W // 2, Y(58)), [("ellipse", 3, -1, 26 * s, 6 * s)])


# ===================================================================================== small player
def parse_parts(path: Path) -> tuple[dict, dict, dict]:
    """Same text format as art/source/characters/<id>/<id>_parts.txt: legend / ramp / part ... end."""
    legend: dict[str, tuple[tuple[int, int, int], str]] = {}
    ramps: dict[str, list[str]] = {}
    parts: dict[str, tuple[int, int, list[str]]] = {}
    lines = path.read_text(encoding="utf-8").splitlines()
    i = 0
    while i < len(lines):
        ln = lines[i].split("#", 1)[0].rstrip()
        tok = ln.split()
        if not tok:
            i += 1
            continue
        if tok[0] == "legend":
            h = tok[2]
            legend[tok[1]] = ((int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)), tok[3])
        elif tok[0] == "ramp":
            ramps[tok[1]] = tok[2:]
        elif tok[0] == "part":
            name, ox, oy = tok[1], int(tok[2]), int(tok[3])
            rows = []
            i += 1
            while lines[i].strip() != "end":
                rows.append(lines[i].rstrip())
                i += 1
            parts[name] = (ox, oy, rows)
        i += 1
    return legend, ramps, parts


def build_figure(path: Path, order: list[str], size: int = 64, recolor: dict[str, str] | None = None) -> np.ndarray:
    """Composite the listed parts back -> front; each part gets its own 1 px sel-out outline (ramp[0] colour).
    recolor: legend char -> palette key (envlib PAL), for quick colour-swap sketches."""
    legend, ramps, parts = parse_parts(path)
    for ch, key in (recolor or {}).items():
        legend[ch] = (P[key], legend[ch][1])
    out = Layer(size, size)
    for name in order:
        ox, oy, rows = parts[name]
        lay = Layer(size, size)
        ramp_of = np.full((size, size), "", dtype=object)
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch == "." or ch == " ":
                    continue
                c, rname = legend[ch]
                lay.set(ox + x, oy + y, c)
                ramp_of[oy + y, ox + x] = rname
        # outline: darkest colour of the ramp of the touching fill pixel
        ol = Layer(size, size)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            for y, x in zip(*np.nonzero(lay.on)):
                ty, tx = y + dy, x + dx
                if 0 <= ty < size and 0 <= tx < size and not lay.on[ty, tx] and not ol.on[ty, tx]:
                    rname = ramp_of[y, x]
                    ol.set(tx, ty, legend[ramps[rname][0]][0])
        out = lay.over(ol).over(out)
    return out.to_rgba()
