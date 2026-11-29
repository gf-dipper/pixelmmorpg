#!/usr/bin/env python3
"""Build creature sprite sheets (docs/ART_BIBLE.md 6.5) - sporeling, crypt_sporeling, spore_mother.

Source per creature (art/source/characters/<id>/):
  <id>_parts.txt  palette legend, ramps and the hand-drawn details (eyes, legs, bones, face, particles)
  <id>_rig.json   shape parameters (cap/stem/legs, spot layout, cracks), extension palettes, animation list

The mushroom body is *parametric*: the cap (shaded dome + rim + gills + spots), the stem and the legs are
rasterised from the rig numbers for every frame, so one design can squash, stretch, lean and flash without
redrawing. The hand-drawn parts are placed on top. Every layer gets the same 1 px sel-out outline as the player
(build_character.Source.outline). Light from the upper left. Binary alpha, palette colours only, deterministic.

Pose tables (POSES below) are in px for the 64x64 sporeling and multiplied by the rig "scale".
The boss (128x128) is built by creature_boss.py with the same helpers.

Usage: python3 tools/art/build_creature.py <id> [--preview]      (<id> = sporeling | crypt_sporeling | spore_mother)
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path

from PIL import Image

from build_character import Grid, Source, shift

ROOT = Path(__file__).resolve().parents[2]
DIRECTIONS = ["down", "left", "right", "up"]


# --------------------------------------------------------------------------------------------- helpers
def place(src: Source, part: str, x: int, y: int) -> Grid:
    return shift(src.part(part), x, y)


def shear(grid: Grid, k: float, base_y: int) -> Grid:
    return {(x + round(k * (base_y - y)), y): ch for (x, y), ch in grid.items()}


def flip(grid: Grid, size: int) -> Grid:
    return {(size - 1 - x, y): ch for (x, y), ch in grid.items()}


def line(a: tuple[int, int], b: tuple[int, int]) -> list[tuple[int, int]]:
    (x0, y0), (x1, y1) = a, b
    pts = []
    dx, dy = abs(x1 - x0), -abs(y1 - y0)
    sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
    err = dx + dy
    while True:
        pts.append((x0, y0))
        if (x0, y0) == (x1, y1):
            return pts
        e2 = 2 * err
        if e2 >= dy:
            err += dy
            x0 += sx
        if e2 <= dx:
            err += dx
            y0 += sy


def render(src: Source, layers: list, size: int) -> Grid:
    """Grids are outlined; ("raw", grid) layers are pasted as they are."""
    frame: Grid = {}
    for layer in layers:
        if isinstance(layer, tuple):
            frame.update(layer[1])
        else:
            frame.update(src.outline(layer))
            frame.update(layer)
    return {(x, y): ch for (x, y), ch in frame.items() if 0 <= x < size and 0 <= y < size}


# ------------------------------------------------------------------------------------- mushroom parts
def cap_grid(rig: dict, cx: float, rim: int, rx: float, ry: float, view: str, flash: int = 0,
             dead: bool = False, gill_flare: int = 0, tilt: float = 0.0) -> Grid:
    """Shaded dome (rows rim-ry+1 .. rim), rim edge and gill rows below it, spots, cracks.
    cx is the horizontal centre in pixel-edge coordinates (32.0 = between pixels 31 and 32)."""
    ramps = rig["ramps"]
    fill = ramps["cap"] if not dead else ramps["dead_cap"]
    spot = ramps["spot"]
    if flash == 1:
        fill = ramps["flash1"]
    elif flash >= 2:
        fill, spot = ramps["flash2"], ramps["spot_flash"]
    lip = rig["cap"]["lip"]
    droop = rig["cap"].get("droop", 0.0)
    su, sv, sr = rig["cap"]["spec"]
    g: Grid = {}
    top = int(rim - ry - 1)
    for y in range(top, rim + lip + int(droop) + 2):
        for x in range(int(cx - rx - 2), int(cx + rx + 2)):
            u = (x + 0.5 - cx) / rx
            if abs(u) > 1.0:
                continue
            base = rim + round(droop * u * u)          # drooping rim (boss): the sides hang lower
            v = (base - y + 0.5) / ry                  # 0 at the rim row, 1 at the top
            if y <= base:
                if u * u + v * v > 1.0:
                    continue
                nz = math.sqrt(max(0.0, 1.0 - u * u - v * v))
                b = -0.55 * (u - tilt) + 0.55 * v + 0.45 * nz
                ch = fill[3] if b > 0.62 else fill[2] if b > 0.3 else fill[1] if b > 0.0 else fill[0]
                if math.hypot((u - su) * rx, (v - sv) * ry) < sr and not dead:
                    ch = ramps.get("spec_char", fill[3]) if flash == 0 else fill[3]
                g[(x, y)] = ch
            else:
                row = y - base                          # 1 .. lip
                if row > lip or abs(u) > 1.0 - 0.6 * row / max(rx, 1) * 2:
                    continue
                if view == "up":
                    if row == 1:
                        g[(x, y)] = fill[0]
                    continue
                if row == 1:
                    g[(x, y)] = ramps["rim"] if not flash else fill[0]
                else:
                    flare = ramps["gill_flare"]
                    g[(x, y)] = flare[min(gill_flare, len(flare)) - 1] if gill_flare else ramps["gill"]
    # spots (mirrored on the back, shifted in profile)
    for u0, v0, r in rig["spots"]:
        if view == "up":
            u0 = -u0
        elif view == "side":
            u0 = u0 * 0.85 + 0.12
        sx, sy = cx + u0 * rx, rim - v0 * ry
        for y in range(int(sy - r - 1), int(sy + r + 2)):
            for x in range(int(sx - r - 1), int(sx + r + 2)):
                d = math.hypot(x + 0.5 - sx, y + 0.5 - sy)
                if d > r or (x, y) not in g or y > rim + round(droop * ((x + 0.5 - cx) / rx) ** 2):
                    continue
                if dead:
                    g[(x, y)] = fill[1]
                    continue
                shade = (x + 0.5 - sx) + (y + 0.5 - sy) > r * 0.55
                g[(x, y)] = spot[0] if shade else spot[1]
    for crack in rig.get("cracks", []):
        pts = [(round(cx + u * rx), round(rim - v * ry)) for u, v in crack]
        for a, b in zip(pts, pts[1:]):
            for p in line(a, b):
                if p in g:
                    g[p] = ramps["crack"]
    return g


def stem_grid(rig: dict, cx: float, top: int, bottom: int, rx: float, shadow_rows: int = 2,
              dead: bool = False) -> Grid:
    dark, mid, light = rig["ramps"]["stem"]
    bulge = rig["stem"].get("base_bulge", 0)
    g: Grid = {}
    h = max(1, bottom - top)
    for y in range(top, bottom + 1):
        t = (y - top) / h
        w = rx + bulge * max(0.0, (t - 0.55) / 0.45)
        if y == bottom:
            w -= 1                                     # rounded foot of the stem
        for x in range(int(cx - w - 1), int(cx + w + 1)):
            u = (x + 0.5 - cx) / w
            if abs(u) > 1.0:
                continue
            ch = light if u < -0.35 else dark if u > 0.5 else mid
            if y - top < shadow_rows:                  # shadow under the cap
                ch = dark if ch != light else mid
            if dead:
                ch = dark if ch != light else mid
            g[(x, y)] = ch
    return g


# ------------------------------------------------------------------------------------------- poses
# Keys (all optional): stretch (stem height delta), cap_dy (cap offset relative to the stem top), cap_drx/dry
# (cap size delta), fwd (lunge towards the facing direction), recoil (away from it), lean (shear k, + = forward),
# legs (spread px), lift_a/lift_b (leg lift px), sway (cap x), flash (0-2), eyes (open/hurt/closed/x),
# fx (list of particle sets), gill (gill flare level), stem_scale (death), flat (cap lying on the ground)
POSES: dict[str, list[dict]] = {
    "idle": [{}, {"stretch": 1}, {"stretch": 1, "cap_drx": 1}, {}],
    "walk": [{}, {"lift_a": 2, "stretch": 1, "sway": -1}, {"legs": 0}, {"lift_b": 2, "stretch": 1, "sway": 1}],
    "windup": [{"stretch": -3, "cap_drx": 1, "cap_dry": -1, "legs": 1, "flash": 1, "lean": -0.08},
               {"stretch": -4, "cap_drx": 2, "cap_dry": -2, "legs": 1, "flash": 2, "lean": -0.1, "fx": ["sparkle"]}],
    "attack": [{"stretch": 2, "fwd": 2, "lean": 0.12},
               {"stretch": 1, "fwd": 5, "lean": 0.3, "cap_dry": -1, "fx": ["impact"]},
               {"fwd": 1, "lean": 0.08}],
    "hurt": [{"recoil": 2, "cap_drx": 2, "cap_dry": -3, "stretch": -1, "eyes": "hurt", "fx": ["puff"], "lean": -0.15},
             {"recoil": 1, "cap_drx": 1, "cap_dry": -1, "eyes": "hurt", "fx": ["puff_far"]}],
    "death": [{"recoil": 2, "cap_drx": 2, "cap_dry": -3, "stretch": -1, "eyes": "hurt", "fx": ["puff"], "lean": -0.15},
              {"stem_scale": 0.5, "cap_dry": -3, "lean": -0.35, "eyes": "closed", "fx": ["puff_far"]},
              {"flat": 5, "cap_drx": 3, "fx": ["cloud"]},
              {"flat": 4, "cap_drx": 3, "dead": True, "fx": ["rise"]}],
    # crypt sporeling extras
    "charge_windup": [{"stretch": -2, "legs": 2, "lean": -0.12, "gill": 1, "fx": ["dust", "glow"]},
                      {"stretch": -3, "legs": 3, "lean": -0.16, "gill": 2, "fx": ["dust2", "glow2"]}],
    "charge": [{"fwd": 4, "lean": 0.35, "lift_a": 2, "gill": 2, "fx": ["speed"]},
               {"fwd": 4, "lean": 0.35, "lift_b": 2, "gill": 2, "stretch": 1, "fx": ["speed2"]}],
    "stunned": [{"sway": -1, "lean": -0.1, "cap_dy": 1, "eyes": "x", "fx": ["stars"]},
                {"sway": 1, "lean": 0.1, "cap_dy": 1, "eyes": "x", "fx": ["stars2"]}],
}
FWD = {"down": (0, 1), "up": (0, -1), "side": (1, 0)}


def mushroom_frame(src: Source, rig: dict, view: str, pose: dict) -> list:
    s = rig["scale"]
    size = rig["canvas"]
    px_, py_ = rig["pivot"]
    ground = py_ - 1
    cx = float(px_)
    S = lambda v: round(v * s)                                     # noqa: E731 - pose px -> rig px
    legs, stem, cap = rig["legs"], rig["stem"], rig["cap"]
    fdx, fdy = FWD[view]
    fwd = S(pose.get("fwd", 0)) - S(pose.get("recoil", 0))
    leg_top = ground - legs["h"] + 1
    stem_bottom = leg_top + 1
    stem_h = stem["h"] + S(pose.get("stretch", 0))
    if "stem_scale" in pose:
        stem_h = max(2, round(stem["h"] * pose["stem_scale"]))
    rx = cap["rx"] + S(pose.get("cap_drx", 0))
    ry = cap["ry"] + S(pose.get("cap_dry", 0))
    layers: list = []
    fx_layers: list = []

    if "flat" in pose:                                             # death: the cap lies on the ground
        ry = S(pose["flat"])
        rim = ground - cap["lip"]
        g = cap_grid(rig, cx, rim, rx, ry, "up" if view == "up" else view, dead=pose.get("dead", False))
        layers.append(g)
        fx_layers += particles(src, rig, pose.get("fx", []), cx, rim - ry, rx, ground, view)
        return layers + fx_layers

    # legs
    spread = S(pose.get("legs", 0))
    lw = legs["w"]
    if view == "side":
        near_x = round(cx) - lw // 2 + S(2) + spread
        far_x = round(cx) - lw // 2 - S(3) - spread
        lift_n, lift_f = S(pose.get("lift_a", 0)), S(pose.get("lift_b", 0))
        far = src.darken(place(src, legs["part_side"], far_x, leg_top - lift_f))
        near = place(src, legs["part_side"], near_x, leg_top - lift_n)
        layers += [far, near]
    else:
        gap = legs["gap"] + spread
        lx = round(cx) - gap - lw + 1
        rxl = round(cx) + gap - 1
        layers.append(place(src, legs["part_front"], lx, leg_top - S(pose.get("lift_a", 0))))
        layers.append(place(src, legs["part_front"], rxl, leg_top - S(pose.get("lift_b", 0))))

    # stem + face + cap move together (lean pivots at the stem foot)
    stem_top = stem_bottom - stem_h + 1
    body_dx = fwd * fdx
    body_dy = 0                                                    # lunging up stretches the stem; down drops the cap
    cap_drop = fwd * fdy if fdy > 0 else 0
    if fdy < 0 and fwd > 0:
        stem_top -= fwd
    elif fdy < 0 and fwd < 0:
        stem_top -= fwd
    stem_top_eff = stem_top
    st = stem_grid(rig, cx, stem_top_eff, stem_bottom, stem["rx"], dead=pose.get("dead", False))
    rim = stem_top_eff + 1 + S(pose.get("cap_dy", 0)) + cap_drop
    if fdy > 0 and fwd < 0:                                        # recoil from a down-facing hit: lean back
        rim += fwd
    eyes = pose.get("eyes", "open")
    eye_row = rim + cap["lip"] + rig["eyes"]["dy"]
    if view == "down":
        name = rig["eyes"]["down"] + ("" if eyes == "open" else f"_{eyes}")
        part = src.part(name)
        w = max(x for x, _ in part) + 1
        st.update(shift(part, round(cx - w / 2 + pose.get("sway", 0) * 0), eye_row))
    elif view == "side":
        name = rig["eyes"]["side"] + ("" if eyes == "open" else f"_{eyes}")
        st.update(place(src, name, round(cx) + stem["rx"] - rig["eyes"]["side_dx"] - 1, eye_row))
    ccx = cx + pose.get("sway", 0) + (1 if view == "side" else 0)
    cp = cap_grid(rig, ccx, rim, rx, ry, view, flash=pose.get("flash", 0), gill_flare=pose.get("gill", 0))
    bones = [place(src, part, round(ccx + u * rx) - 1, round(rim - v * ry) - 1) for part, u, v in rig.get("bones", [])
             if view != "side" or u > -0.6]
    k = pose.get("lean", 0.0)
    lean_dir = fdx if view == "side" else 0
    if view != "side":
        # front/back: a "lean" becomes a squash towards the camera (down) or away (up); keep it simple: sway
        k = 0.0
    # lean: the stem shears from its foot; the cap (and bones) ride on the stem top without distortion
    kk = k * lean_dir
    top_shift = round(kk * (stem_bottom - stem_top_eff))
    st = shear(shift(st, body_dx, body_dy), kk, stem_bottom)
    capgroup = [shift(g, body_dx + top_shift, body_dy) for g in [cp] + bones]
    xs = [x for g in capgroup + [st] for x, _ in g]
    over = max(0, max(xs) + 2 - size) - max(0, 1 - min(xs))      # keep the outline on the canvas
    if over:
        st = shift(st, -over, 0)
        capgroup = [shift(g, -over, 0) for g in capgroup]
    body_dx += top_shift - over
    layers += [st] + capgroup
    fx_layers += particles(src, rig, pose.get("fx", []), ccx + body_dx, rim - ry + body_dy, rx, ground, view)
    return layers + fx_layers


# ---------------------------------------------------------------------------------------- particles
def particles(src: Source, rig: dict, names: list[str], cx: float, cap_top: int, rx: float, ground: int,
              view: str) -> list:
    """Deterministic particle sets placed relative to the cap. Returns raw (no outline) layers, except
    stars/sparkles which get an outline for readability."""
    s = rig["scale"]
    S = lambda v: round(v * s)                                     # noqa: E731
    out: list = []
    c = round(cx)
    raw: Grid = {}

    def put(part: str, x: int, y: int) -> None:
        raw.update(place(src, part, x, y))

    for name in names:
        if name == "sparkle":                                      # windup flash: 4 sparkles around the cap
            for dx, dy in ((-rx - S(5), S(2)), (rx + S(1), S(1)), (-S(3), -S(7)), (S(6), -S(5))):
                put("sparkle", c + round(dx), cap_top + dy)
        elif name == "impact":
            pass
        elif name == "puff":
            for dx, dy, p in ((-rx - 2, 2, "puff_big"), (rx - 1, 0, "puff_small"), (-S(4), -S(5), "puff_small"),
                              (S(5), -S(4), "puff_dot"), (rx + 1, S(6), "puff_dot")):
                put(p, c + round(dx), cap_top + dy)
        elif name == "puff_far":
            for dx, dy, p in ((-rx - 5, -1, "puff_small"), (rx + 2, -3, "puff_small"), (-S(2), -S(8), "puff_dot"),
                              (S(7), -S(7), "puff_dot"), (-rx - 1, S(8), "puff_dot")):
                put(p, c + round(dx), cap_top + dy)
        elif name == "cloud":
            for i in range(9):
                a = math.radians(200 + i * 18)
                dx, dy = math.cos(a) * (rx + S(3)), math.sin(a) * S(10)
                put("puff_big" if i % 3 == 1 else "puff_small", c + round(dx) - 1, cap_top + round(dy) - 1)
        elif name == "rise":
            for dx, dy in ((-S(8), -S(6)), (S(3), -S(10)), (S(9), -S(4)), (-S(2), -S(14))):
                put("puff_dot", c + dx, cap_top + dy)
        elif name in ("dust", "dust2"):
            n = 2 if name == "dust" else 3
            for i in range(n):
                if view == "side":
                    put("dust", c - S(6) - i * S(5), ground - 1 - (i % 2))
                else:
                    put("dust", c - rx - 1 + (i % 2) * 2, ground - 1 - i)
                    put("dust", c + rx - 3 - (i % 2) * 2, ground - 1 - i)
        elif name in ("glow", "glow2"):
            glow = rig["ramps"].get("glow", [])
            if glow:
                n = 3 if name == "glow" else 5
                for i in range(n):
                    x = c - round(rx) + 2 + (i * (2 * round(rx) - 4)) // max(1, n - 1)
                    raw[(x, cap_top + round(rig["cap"]["ry"] * s) + S(3) + (i % 2) * 2)] = glow[i % len(glow)]
        elif name in ("speed", "speed2"):
            sp = rig["ramps"].get("speed", ["p", "p"])
            rows = (cap_top + 4, cap_top + 12, ground - 6) if name == "speed" else (cap_top + 7, cap_top + 16, ground - 3)
            for i, y in enumerate(rows):
                if view == "side":
                    x0 = c - round(rx) - 4 - i * 2
                    for x in range(x0 - 8 + i, x0):
                        raw[(x, y)] = sp[0] if x > x0 - 5 else sp[1]
                else:
                    x = c - round(rx) - 2 + i * (round(rx) + 2)
                    base = cap_top - 3 if view == "down" else ground - 8
                    for y2 in range(base - 6 + i, base):
                        raw[(x, y2)] = sp[0] if y2 > base - 4 else sp[1]
        elif name in ("stars", "stars2"):
            ph = 0 if name == "stars" else 1
            stars: Grid = {}
            for i in range(3):
                a = math.radians(i * 120 + ph * 60)
                x = c + round(math.cos(a) * (rx * 0.7)) - 1
                y = cap_top - S(4) + round(math.sin(a) * S(2)) - 1
                stars.update(place(src, "star", x, y))
            out.append(stars)
    if raw:
        out.insert(0, ("raw", raw))
    return out


# ------------------------------------------------------------------------------------------- build
def load(cid: str) -> tuple[Source, dict]:
    src_dir = ROOT / "art/source/characters" / cid
    rig = json.loads((src_dir / f"{cid}_rig.json").read_text(encoding="utf-8"))
    src = Source(src_dir / f"{cid}_parts.txt", None, ROOT / "art/palettes/studio_base.hex",
                 tuple(ROOT / p for p in rig.get("ext_palettes", [])))
    return src, rig


def frame_grid(src: Source, rig: dict, anim: str, direction: str, f: int) -> Grid:
    size = rig["canvas"]
    view = "side" if direction in ("left", "right") else direction
    frame = render(src, mushroom_frame(src, rig, view, POSES[anim][f]), size)
    return flip(frame, size) if direction == "left" else frame


def build(cid: str, preview: bool) -> int:
    src, rig = load(cid)
    if rig.get("builder") == "boss":
        from creature_boss import boss_frame  # noqa: PLC0415 - sibling module
        frame_fn = lambda a, d, f: render(src, boss_frame(src, rig, a, f), rig["canvas"])  # noqa: E731
    else:
        frame_fn = lambda a, d, f: frame_grid(src, rig, a, d, f)  # noqa: E731
    size = rig["canvas"]
    dirs = rig.get("directions", DIRECTIONS)
    out_dir = ROOT / "game/assets/characters" / cid
    out_dir.mkdir(parents=True, exist_ok=True)
    meta = {"frame_size": [size, size], "pivot": rig["pivot"], "directions": dirs, "animations": {}}
    for anim, spec in rig["animations"].items():
        n = spec["frames"]
        sheet = Image.new("RGBA", (size * n, size * len(dirs)), (0, 0, 0, 0))
        px = sheet.load()
        for row, direction in enumerate(dirs):
            for f in range(n):
                for (x, y), ch in frame_fn(anim, direction, f).items():
                    r, g, b = src.colours[ch]
                    px[f * size + x, row * size + y] = (r, g, b, 255)
        dest = out_dir / f"{cid}_{anim}.png"
        sheet.save(dest, optimize=True)
        meta["animations"][anim] = {"file": dest.name, "frames": n, "fps": spec["fps"], "loop": spec["loop"]}
        print(dest.relative_to(ROOT))
        if preview:
            prev = ROOT / "build/previews"
            prev.mkdir(parents=True, exist_ok=True)
            sc = 8 if size <= 64 else 4
            big = sheet.resize((sheet.width * sc, sheet.height * sc), Image.Resampling.NEAREST)
            bg = Image.new("RGBA", big.size, (110, 120, 95, 255))
            bg.alpha_composite(big)
            bg.save(prev / f"{cid}_{anim}_x{sc}.png")
    (out_dir / f"{cid}.json").write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
    print((out_dir / f"{cid}.json").relative_to(ROOT))
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("id")
    parser.add_argument("--preview", action="store_true", help="also write upscaled previews to build/previews/")
    args = parser.parse_args(argv)
    try:
        return build(args.id, args.preview)
    except (OSError, ValueError, KeyError) as exc:
        print(f"SOURCE ERROR: {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
