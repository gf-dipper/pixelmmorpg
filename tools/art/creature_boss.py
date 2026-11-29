#!/usr/bin/env python3
"""Spore Mother boss frames (docs/ART_BIBLE.md 6.5) - used by build_creature.py (rig "builder": "boss").

Layers back to front: back roots -> trunk (twisted root strands + mycelium threads) -> front roots ->
decorative mini sporelings -> mask face -> cap (drooping mauve dome, glowing spots, gill rim) -> hanging
threads -> effects (orbs, dust, spores). Telegraphs:
  * slam_windup: she rises on the root mass (trunk stretches up to 13 px), the cap spots go from green to
    white-hot and the face opens its mouth; the frames hold on the last one (loop: false) for the 1.0 s windup.
  * volley_windup: the cap swells and three glowing orbs grow on the rim (left, crown, right) up to the size of
    the spore_orb projectile; release frame = green bursts at the same three points.
The ground ring of the slam (64 px) is drawn by the engine, not by the sprite.
"""
from __future__ import annotations

import copy
import math

from build_character import Grid, Source
from build_creature import cap_grid, line, particles, place, shift

G = Grid

BOSS: dict[str, list[dict]] = {
    "idle": [{"phase": 0}, {"phase": 1, "cap_dy": -1, "glow": 1}, {"phase": 2, "cap_dy": -1, "glow": 1}, {"phase": 3}],
    "move": [{"phase": 0, "drag": 2}, {"phase": 1, "drag": 2, "cap_dy": -1}, {"phase": 2, "drag": 2},
             {"phase": 3, "drag": 2, "cap_dy": -1}],
    "slam_windup": [{"lift": 4, "glow": 1, "cap_dry": 1},
                    {"lift": 9, "glow": 2, "cap_dry": 2, "face": "roar", "tight": 1},
                    {"lift": 13, "glow": 3, "flash": 1, "cap_dry": 2, "cap_drx": -2, "face": "roar", "tight": 2}],
    "slam": [{"lift": -6, "cap_drx": 6, "cap_dry": -8, "face": "hurt", "fx": ["impact"], "glow": 2},
             {"lift": -3, "cap_drx": 3, "cap_dry": -3, "fx": ["dust_wide"], "glow": 1},
             {"fx": ["dust_settle"]}],
    "volley_windup": [{"cap_drx": 2, "cap_dry": 2, "glow": 1, "orbs": 2.0},
                      {"cap_drx": 3, "cap_dry": 4, "glow": 2, "orbs": 3.2},
                      {"cap_drx": 4, "cap_dry": 5, "glow": 3, "flash": 1, "orbs": 4.6, "face": "roar"}],
    "volley": [{"cap_drx": -2, "cap_dry": -2, "fx": ["bursts"], "face": "roar", "glow": 2},
               {"glow": 1, "fx": ["spores"]}],
    "hurt": [{"cap_drx": 2, "cap_dry": -4, "lift": -2, "face": "hurt", "fx": ["puff"]},
             {"cap_drx": 1, "cap_dry": -1, "face": "hurt", "fx": ["puff_far"]}],
    "death": [{"face": "hurt", "cracks": 1, "fx": ["puff"], "cap_dry": -3, "lift": -2},
              {"face": "dead", "cracks": 2, "glow": -1, "cap_dy": 4, "droop": 4, "lift": -5},
              {"face": "dead", "cracks": 2, "glow": -1, "cap_dy": 10, "droop": 7, "lift": -12, "limp": 1,
               "fx": ["puff_far"]},
              {"split": 4, "cap_dy": 15, "cap_dry": -4, "droop": 6, "lift": -15, "dead": True, "limp": 2,
               "fx": ["cloud"]},
              {"split": 6, "flat": 11, "dead": True, "stump": True, "limp": 3, "fx": ["cloud_big"]},
              {"split": 7, "flat": 9, "dead": True, "stump": True, "limp": 3, "fx": ["rise"]}],
}

ORB_RAMP = ["2", "3", "4", "5", "6", "W"]


def bezier(a, c, b, t):
    return ((1 - t) ** 2 * a[0] + 2 * (1 - t) * t * c[0] + t * t * b[0],
            (1 - t) ** 2 * a[1] + 2 * (1 - t) * t * c[1] + t * t * b[1])


def root_grid(src: Source, start, ctrl, end, thick: float, layer_dark: bool) -> G:
    """Tapering root along a quadratic curve, shaded towards the upper-left light."""
    ramp = ["M", "m", "l"] if not layer_dark else ["K", "M", "m"]
    best: dict[tuple[int, int], tuple[float, str]] = {}
    steps = 60
    for i in range(steps + 1):
        t = i / steps
        px, py = bezier(start, ctrl, end, t)
        qx, qy = bezier(start, ctrl, end, min(1.0, t + 0.02))
        dx, dy = qx - px, qy - py
        ln = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / ln, dx / ln
        if nx + ny > 0:
            nx, ny = -nx, -ny
        r = max(0.8, thick * (1.0 - 0.72 * t) / 2)
        for y in range(int(py - r - 1), int(py + r + 2)):
            for x in range(int(px - r - 1), int(px + r + 2)):
                d = math.hypot(x + 0.5 - px, y + 0.5 - py)
                if d > r:
                    continue
                s = ((x + 0.5 - px) * nx + (y + 0.5 - py) * ny) / r
                ch = ramp[2] if s > 0.35 else ramp[0] if s < -0.45 else ramp[1]
                prev = best.get((x, y))
                if prev is None or d / r < prev[0]:
                    best[(x, y)] = (d / r, ch)
    return {p: ch for p, (_, ch) in best.items()}


def trunk_grid(rig: dict, cx: int, top: int, bottom: int, phase: int) -> G:
    tr = rig["trunk"]
    g: G = {}
    h = max(1, bottom - top)
    for y in range(top, bottom + 1):
        t = (y - top) / h
        if t < 0.5:
            hw = tr["w_top"] + (tr["w_mid"] - tr["w_top"]) * (t / 0.5)
        else:
            hw = tr["w_mid"] + (tr["w_base"] - tr["w_mid"]) * ((t - 0.5) / 0.5) ** 1.6
        for x in range(int(cx - hw - 1), int(cx + hw + 2)):
            u = (x + 0.5 - cx) / hw
            if abs(u) > 1.0:
                continue
            ch = "l" if u < -0.45 else "M" if u > 0.5 else "m"
            # twisted strands: dark grooves following a slow wave
            wave = round(2.5 * math.sin((y + phase * 2) / 6.0 + x * 0.05))
            if (x + wave) % 6 == 0:
                ch = "M" if ch != "M" else "K"
            if y - top < 3:
                ch = "M" if ch == "l" else "K"
            g[(x, y)] = ch
    # mycelium threads across the trunk (pale, with glowing nodes)
    for i, x0 in enumerate((-8, 3, 9)):
        for y in range(top + 4, bottom - 2):
            x = cx + x0 + round(2 * math.sin((y + i * 7 + phase * 3) / 5.0))
            if (x, y) in g and (y + i) % 9 != 0:
                g[(x, y)] = "q" if (y * 3 + i) % 11 else "5"
    return g


def orb(cx: int, cy: int, r: float) -> G:
    g: G = {}
    for y in range(int(cy - r - 1), int(cy + r + 2)):
        for x in range(int(cx - r - 1), int(cx + r + 2)):
            d = math.hypot(x - cx, y - cy)
            if d > r + 0.5:
                continue
            dl = math.hypot(x - (cx - r * 0.25), y - (cy - r * 0.25))
            if d > r - 0.5:
                ch = ORB_RAMP[0]
            elif dl < max(0.8, r * 0.3):
                ch = ORB_RAMP[5]
            elif dl < r * 0.6:
                ch = ORB_RAMP[4]
            else:
                ch = ORB_RAMP[3]
            g[(x, y)] = ch
    return g


def split_cap(cap: G, cx: int, gap: int) -> G:
    """Death: the cap cracks in two; the halves slide apart and the outer edges sink."""
    out: G = {}
    for (x, y), ch in cap.items():
        if x < cx:
            out[(x - gap, y + gap // 2 + (cx - x) // 16)] = ch
        elif x > cx:
            out[(x + gap, y + gap // 2 + 1 + (x - cx) // 16)] = ch
    return out


def boss_frame(src: Source, rig: dict, anim: str, f: int) -> list:
    p = BOSS[anim][f]
    size = rig["canvas"]
    cx = rig["pivot"][0]
    ground = rig["pivot"][1] - 1
    capr = rig["cap"]
    lift = p.get("lift", 0)
    phase = p.get("phase", f)
    rim = rig["rim_y"] - lift + p.get("cap_dy", 0)
    rx = capr["rx"] + p.get("cap_drx", 0)
    ry = capr["ry"] + p.get("cap_dry", 0)
    trunk_bottom = rig["trunk"]["bottom"]
    limp = p.get("limp", 0)
    tight = p.get("tight", 0)
    drag = p.get("drag", 0)

    # cap rig variant for this frame (glow level, cracks, droop)
    crig = copy.deepcopy(rig)
    glow = p.get("glow", 0)
    if glow >= 0:
        crig["ramps"]["spot"] = rig["ramps"]["spot_glow"][min(glow, 3)]
    if p.get("cracks"):
        crig["cracks"] = rig["death_cracks"][p["cracks"] - 1]
    crig["cap"]["droop"] = capr["droop"] + p.get("droop", 0)

    layers: list = []
    # ---- roots
    base_y = trunk_bottom - 4
    back, front = [], []
    for i, (sdx, edx, cdx, cdy, thick, layer) in enumerate(rig["roots"]):
        wob = round(1.5 * math.sin(phase * math.pi / 2 + i * 1.7)) if anim in ("idle", "move") else 0
        wob += round(drag * math.sin(phase * math.pi / 2 + i)) if drag else 0
        spread = 1.0 + 0.03 * limp - 0.08 * tight
        start = (cx + sdx, base_y - (2 if layer == 0 else 0) - max(0, -lift) // 3)
        end = (cx + round(edx * spread) + wob, ground)
        ctrl = (cx + round(cdx * spread) + wob, base_y + cdy + 2 * limp - 2 * tight)
        g = root_grid(src, start, ctrl, end, thick, layer == 0)
        (back if layer == 0 else front).append(g)
    layers += back

    # ---- trunk + face
    stump = p.get("stump", False)
    if "flat" in p:
        top = trunk_bottom - 6
    else:
        top = rim - 3
    if not stump or True:
        layers.append(trunk_grid(rig, cx, top, trunk_bottom, phase))
    layers += front
    for part, x, y in rig["minis"]:
        if not stump or part != "mini_small":
            layers.append(place(src, part, x, y))
    if "flat" not in p and "split" not in p:
        face = p.get("face", "face")
        name = "face" if face == "face" else f"face_{face}"
        layers.append(place(src, name, cx - 9, rim + capr["lip"]))

    # ---- cap
    if "flat" in p:
        crig["cap"]["droop"] = 2
        crig["cracks"] = rig["death_cracks"][1]
        cap_rim = ground - capr["lip"] - 1
        cap = cap_grid(crig, float(cx), cap_rim, rx - 2, p["flat"], "down", dead=True)
        cap = split_cap(cap, cx, p["split"])
        cap = shift(cap, 0, ground - max(y for _, y in cap))   # the halves rest on the ground row
        layers.append(cap)
        cap_top = min(y for _, y in cap)
    else:
        cap = cap_grid(crig, float(cx), rim, rx, ry, "down", flash=p.get("flash", 0), dead=p.get("dead", False))
        if "split" in p:
            cap = split_cap(cap, cx, p["split"])
        layers.append(cap)
        cap_top = rim - ry
        # hanging mycelium threads (raw, 1 px)
        if not p.get("dead"):
            th: G = {}
            for u, ln in rig["threads"]:
                x = round(cx + u * rx)
                y0 = rim + round(crig["cap"]["droop"] * u * u) + capr["lip"]
                sway = round(math.sin(phase * math.pi / 2 + u * 3))
                pts = line((x, y0), (x + sway, y0 + ln))
                for j, pt in enumerate(pts):
                    th[pt] = "5" if j == len(pts) - 1 else "q"
            layers.append(("raw", th))

    # ---- effects
    if "orbs" in p:
        r = p["orbs"]
        for u, v in ((-0.66, 0.0), (0.0, 1.0), (0.66, 0.0)):
            ox = round(cx + u * rx)
            oy = round(rim - v * ry + (capr["lip"] + round(crig["cap"]["droop"] * u * u) + 2 if v == 0 else -2))
            layers.append(("raw", orb(ox, oy, r)))
    fx = p.get("fx", [])
    raw: G = {}
    for name in fx:
        if name == "impact":
            for dx, dy in ((-46, -3), (-34, -6), (-22, -3), (14, -3), (26, -6), (38, -3)):
                raw.update(place(src, "dust_big", cx + dx, ground + dy))
            for dx, dy in ((-54, -9), (48, -10), (-28, -10), (20, -11), (-6, -4)):
                raw.update(place(src, "dust_small", cx + dx, ground + dy))
            for a in (200, 230, 310, 340):                         # ground cracks
                ar = math.radians(a)
                for pt in line((cx + round(20 * math.cos(ar)), ground), (cx + round(34 * math.cos(ar)), ground - 1)):
                    raw[pt] = "k"
        elif name == "dust_wide":
            for dx in (-58, -48, 40, 50):
                raw.update(place(src, "dust_big", cx + dx, ground - 4))
            for dx in (-34, 28):
                raw.update(place(src, "dust_small", cx + dx, ground - 8))
        elif name == "dust_settle":
            for dx in (-60, 54, -40, 36):
                raw.update(place(src, "dust_small", cx + dx, ground - 3))
        elif name == "bursts":
            for u, v in ((-0.66, 0.0), (0.0, 1.0), (0.66, 0.0)):
                ox = round(cx + u * rx)
                oy = round(rim - v * ry + (capr["lip"] + round(crig["cap"]["droop"] * u * u) + 2 if v == 0 else -2))
                raw.update(place(src, "burst", ox - 3, oy - 3))
        elif name == "spores":
            for dx, dy in ((-30, -10), (26, -8), (-4, -14), (40, 4), (-44, 6)):
                raw.update(place(src, "puff_dot", cx + dx, cap_top + dy + 14))
    if raw:
        layers.append(("raw", raw))
    other = [n for n in fx if n in ("puff", "puff_far", "cloud", "rise")]
    if "cloud_big" in fx:
        other = ["cloud", "puff_far"]
    if other:
        sc = dict(rig)
        sc["scale"] = 2.0
        layers += particles(src, sc, other, float(cx), cap_top, rx * 0.8, ground, "down")
    return layers
