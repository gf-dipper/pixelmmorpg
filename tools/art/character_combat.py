#!/usr/bin/env python3
"""Combat poses for the humanoid character rig (docs/ART_BIBLE.md 6.3) - used by build_character.py.

The poses reuse the hand-drawn parts (head/torso per direction, sheaths, face overlays) and the limb rig of
<name>_rig.json. New pixels are only generated for things that move freely in combat:
  * posed arms: a polyline shoulder -> elbow -> wrist -> hand, 3 px wide, coloured with the rig bands
    (light side = the side facing the upper-left light),
  * the drawn sword: Bresenham line on a "clean" pixel slope (0, 1:2, 1:1, 2:1) with guard, grip and pommel,
  * speed lines (dodge, no outline), body lean (shear), knee bend (row squash) and the 90-degree rotation
    for the lying death pose (lossless, no resampling).
Everything is deterministic and stays on the 64x64 canvas; the feet stay on row 58-59 (pivot y = 60).

Facing conventions: the sword hand is the character's right hand -> screen-left arm in `down`, screen-right
arm in `up`, the near arm in `right`; `left` mirrors `right` (sword and sheath on the near side).
"""
from __future__ import annotations

import math

from build_character import FRAME, Grid, Source, flip, shift

# ------------------------------------------------------------------------------------------- helpers


def shear(grid: Grid, k: float, base_y: int = 36) -> Grid:
    """Lean: rows above base_y move by k px per row (positive = towards +x)."""
    return {(x + round(k * (base_y - y)) if y < base_y else x, y): ch for (x, y), ch in grid.items()}


def squash_rows(grid: Grid, lo: int, hi: int, n: int) -> Grid:
    """Bend knees: compress rows lo..hi by n rows, keep the rows below hi fixed, move the rows above down."""
    if n <= 0:
        return dict(grid)
    span = hi - lo + 1
    out: Grid = {}
    for (x, y), ch in sorted(grid.items(), key=lambda kv: kv[0][1]):
        if y > hi:
            ny = y
        elif y < lo:
            ny = y + n
        else:
            ny = lo + n + math.floor((y - lo) * (span - n) / span)
        out[(x, ny)] = ch
    return out


def limb_path(src: Source, pts: list[tuple[int, int]], bands: list[str], radius: float = 1.2) -> Grid:
    """Thick polyline limb. Segment i uses bands[i]; later segments are drawn on top."""
    grid: Grid = {}
    for i in range(len(pts) - 1):
        (ax, ay), (bx, by) = pts[i], pts[i + 1]
        left, mid, right = src.bands[bands[i]]
        dx, dy = bx - ax, by - ay
        length = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / length, dx / length
        if nx * -1 + ny * -1 < 0 or (abs(nx * -1 + ny * -1) < 1e-9 and nx > 0):
            nx, ny = -nx, -ny                       # normal points towards the light (upper left)
        x0, x1 = int(min(ax, bx) - 2), int(max(ax, bx) + 2)
        y0, y1 = int(min(ay, by) - 2), int(max(ay, by) + 2)
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                t = ((x - ax) * dx + (y - ay) * dy) / (length * length)
                t = max(0.0, min(1.0, t))
                px, py = ax + t * dx, ay + t * dy
                if math.hypot(x - px, y - py) > radius:
                    continue
                s = (x - px) * nx + (y - py) * ny
                grid[(x, y)] = left if s >= 0.6 else right if s <= -0.6 else mid
    return grid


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


def sword(hand: tuple[int, int], d: tuple[int, int], blade: int) -> Grid:
    """Drawn sword held at `hand`, pointing along the integer slope d (e.g. (1,-2)). Blade = 2 px (core T,
    shadow t on the side away from the light), 1 px tip, gold cross-guard, brown grip, gold pommel."""
    hx, hy = hand
    m = max(abs(d[0]), abs(d[1]))
    ux, uy = d[0] / m, d[1] / m                       # one step along the major axis

    def at(k: float) -> tuple[int, int]:
        return (round(hx + ux * k), round(hy + uy * k))

    g: Grid = {}
    for p in line(at(-2), at(0)):
        g[p] = "u"                                    # grip (mostly under the hand)
    g[at(-3)] = "y"                                   # pommel
    # dark side offset (away from the upper-left light)
    off = (0, 1) if abs(d[0]) > abs(d[1]) else (1, 0)
    if d[0] * d[1] < 0 and abs(d[0]) == abs(d[1]):
        off = (1, 0)
    blade_pts = line(at(2), at(1 + blade))
    for i, (x, y) in enumerate(blade_pts):
        g[(x, y)] = "T"
        if i < len(blade_pts) - 2:
            g.setdefault((x + off[0], y + off[1]), "t")
    # cross guard: perpendicular to the blade, 3 px
    gx, gy = at(1)
    px_, py_ = (0, 1) if abs(d[0]) >= abs(d[1]) else (1, 0)
    if abs(d[0]) == abs(d[1]):
        px_, py_ = (1, -1) if d[0] * d[1] > 0 else (1, 1)
        g[(gx + px_, gy + py_)] = "g"
        g[(gx - px_, gy - py_)] = "y"
        g[(gx, gy)] = "G"
    else:
        g[(gx - px_, gy - py_)] = "G"
        g[(gx, gy)] = "g"
        g[(gx + px_, gy + py_)] = "y"
    return g


SPEED = "c"     # cfcbdc
SPEED_DIM = "k"  # 9d99b0


def speed_lines(spec: list[tuple[int, int, int, int]]) -> Grid:
    """(x0, y0, x1, y1) straight lines; the first half bright, the trailing half dim."""
    g: Grid = {}
    for x0, y0, x1, y1 in spec:
        pts = line((x0, y0), (x1, y1))
        for i, p in enumerate(pts):
            g[p] = SPEED if i < (len(pts) + 1) // 2 else SPEED_DIM
    return g


def rotate_frame(frame: Grid, clockwise: bool) -> Grid:
    """Lossless 90-degree rotation of a rendered frame; the result lies on the ground (bottom row 59),
    horizontally centred on the pivot x."""
    if clockwise:
        rot = {(-y, x): ch for (x, y), ch in frame.items()}
    else:
        rot = {(y, -x): ch for (x, y), ch in frame.items()}
    xs = [x for x, _ in rot]
    ys = [y for _, y in rot]
    dx = 32 - (min(xs) + max(xs) + 1) // 2
    dy = 59 - max(ys)
    return shift(rot, dx, dy)


# ------------------------------------------------------------------------------------------- poses
DOWN_SHOULDER_L, DOWN_SHOULDER_R = (24, 25), (39, 25)
SIDE_SHOULDER = (32, 24)
ARM_BANDS = ["sleeve", "bracer", "hand"]

# attack: arm = elbow, wrist, hand (shoulder implied); sword = (slope, blade length); back = sword behind body
ATTACK = {
    "down": [
        dict(body=0, arm=[(21, 21), (21, 18), (21, 16)], sword=((-1, -2), 10), back=True, free=0),
        dict(body=1, arm=[(21, 30), (22, 33), (23, 35)], sword=((-1, 1), 10), back=False, free=2),
        dict(body=1, arm=[(28, 31), (31, 34), (33, 36)], sword=((1, 1), 11), back=False, free=2),
        dict(body=0, arm=[(24, 30), (25, 33), (26, 36)], sword=((1, 2), 9), back=False, free=1),
    ],
    "up": [
        dict(body=0, arm=[(42, 21), (42, 18), (42, 16)], sword=((1, -2), 10), back=False, free=0),
        dict(body=-1, arm=[(41, 19), (39, 17), (37, 15)], sword=((-1, -1), 8), back=True, free=2),
        dict(body=-1, arm=[(36, 19), (33, 17), (31, 16)], sword=((-2, -1), 10), back=True, free=2),
        dict(body=0, arm=[(41, 30), (41, 33), (41, 35)], sword=((1, 2), 8), back=False, free=1),
    ],
    "right": [
        dict(body=0, dx=-1, arm=[(28, 25), (26, 23), (25, 21)], sword=((-2, -1), 11), legs="stance", farm="AB"),
        dict(body=0, dx=1, arm=[(36, 23), (39, 23), (41, 22)], sword=((2, -1), 11), legs="lunge", farm="AB"),
        dict(body=1, dx=1, arm=[(36, 26), (38, 27), (40, 28)], sword=((2, 1), 11), legs="lunge", farm="AB"),
        dict(body=0, dx=0, arm=[(33, 29), (35, 31), (36, 33)], sword=((1, 2), 9), legs="lunge", farm="Am"),
    ],
}

# dodge: crouch (body dy, knee squash) + lean; speed lines trail behind the movement
DODGE_DY = [2, 4, 4, 1]
DODGE_SQ = [2, 4, 4, 1]
DODGE_LINES = {
    "down": [[], [(24, 5, 24, 10), (40, 6, 40, 10), (32, 4, 32, 7)],
             [(22, 4, 22, 11), (42, 5, 42, 11), (28, 4, 28, 8), (37, 4, 37, 7)], [(22, 7, 22, 9), (42, 8, 42, 9)]],
    "up": [[], [(20, 46, 20, 55), (44, 47, 44, 55)],
           [(19, 44, 19, 57), (45, 45, 45, 57), (22, 52, 22, 57), (42, 53, 42, 57)], [(19, 53, 19, 57), (45, 54, 45, 57)]],
    "right": [[], [(10, 26, 19, 26), (6, 34, 17, 34), (12, 44, 21, 44)],
              [(6, 24, 18, 24), (3, 32, 16, 32), (8, 41, 20, 41), (11, 50, 21, 50)], [(8, 33, 14, 33), (12, 43, 18, 43)]],
}
DODGE_LEAN = [0.08, 0.2, 0.2, 0.08]


def _arm(src: Source, shoulder: tuple[int, int], pts: list[tuple[int, int]], dy: int) -> Grid:
    full = [shoulder] + list(pts)
    full = [(x, y + dy) for x, y in full]
    return limb_path(src, [full[0], full[1], full[2], full[3]], ARM_BANDS)


def _puff(src: Source, side: str, dy: int) -> Grid:
    """The puffed shoulder of a front/back arm (kept when the arm is posed)."""
    name = "down_arm_l" if side == "l" else "down_arm_r"
    return {p: ch for p, ch in shift(src.limb(name), 0, dy).items() if p[1] <= 24 + dy}


def _body(src: Source, direction: str, dy: int, overlay: str | None = None) -> Grid:
    body = src.part(f"{direction}_body")
    if overlay:
        body.update(src.part(overlay))
    return shift(body, 0, dy)


def _front_legs(src: Source, view: str, sq: int = 0, spread: int = 0) -> list[Grid]:
    ll = shift(src.limb(f"{view}_leg_l", sq), -spread, sq)
    lr = shift(src.limb(f"{view}_leg_r", sq), spread, sq)
    return [ll, lr]


def _side_legs(src: Source, kind: str) -> tuple[Grid, Grid]:
    """(far, near) legs for the side view."""
    if kind == "lunge":
        return src.darken(src.limb("side_leg_B")), src.limb("side_leg_F2")
    if kind == "stride":
        return src.darken(src.limb("side_leg_B")), src.limb("side_leg_F")
    return src.darken(shift(src.limb("side_leg_P"), -2, 0)), shift(src.limb("side_leg_P"), 1, 0)


def _mirror_if_left(direction: str, layers: list) -> list:
    if direction != "left":
        return layers
    out = []
    for layer in layers:
        if isinstance(layer, tuple):
            out.append((layer[0], flip(layer[1])))
        else:
            out.append(flip(layer))
    return out


def attack_layers(src: Source, direction: str, f: int) -> list:
    if direction in ("down", "up"):
        p = ATTACK[direction][f]
        dy = p["body"]
        legs = _front_legs(src, direction, 0, 1)
        if direction == "down":
            body = _body(src, "down", dy)
            sword_sh, free_name, free_side = DOWN_SHOULDER_L, "down_arm_r", "r"
            sheath = shift(src.part("down_sword_sheath"), 0, dy)
        else:
            body = _body(src, "up", dy)
            sword_sh, free_name, free_side = DOWN_SHOULDER_R, "down_arm_l", "l"
            sheath = shift(src.part("up_sheath"), 0, dy)
        free = shift(src.limb(free_name, p["free"]), 0, dy)
        arm = _arm(src, sword_sh, p["arm"], dy)
        arm.update(_puff(src, "l" if free_side == "r" else "r", dy))
        hx, hy = p["arm"][-1]
        blade = sword((hx, hy + dy), *p["sword"])
        if direction == "down":
            order = ([blade, *legs, body, free, sheath, arm] if p["back"]
                     else [*legs, body, free, sheath, blade, arm])
        else:
            order = ([*legs, sheath, blade, arm, body, free] if p["back"]
                     else [*legs, sheath, body, free, arm, blade])
            if not p["back"]:
                order = [*legs, sheath, body, free, blade, arm]
        return order
    p = ATTACK["right"][f]
    dy, dx = p["body"], p.get("dx", 0)
    far_leg, near_leg = _side_legs(src, p["legs"])
    body = shift(src.part("right_body"), dx, dy)
    sheath = src.darken(shift(src.part("right_sheath"), dx, dy))
    far_arm = src.darken(shift(src.limb(f"side_arm_{p['farm']}"), dx - 1, dy))
    arm = _arm(src, (SIDE_SHOULDER[0] + dx, SIDE_SHOULDER[1]), p["arm"], dy)
    hx, hy = p["arm"][-1]
    blade = sword((hx, hy + dy), *p["sword"])
    if direction == "right":
        return [sheath, far_arm, far_leg, near_leg, body, blade, arm]
    return _mirror_if_left(direction, [far_arm, far_leg, near_leg, body, sheath, blade, arm])


def dodge_layers(src: Source, direction: str, f: int) -> list:
    dy, sq = DODGE_DY[f], DODGE_SQ[f]
    if direction in ("down", "up"):
        legs = _front_legs(src, direction, sq, 0)
        body = _body(src, direction, dy)
        # arms swing back and out (foreshortened), shoulders follow the crouch
        a_l = shift(src.limb("down_arm_l", 2 if f in (1, 2) else 1), -1 if f in (1, 2) else 0, dy)
        a_r = shift(src.limb("down_arm_r", 2 if f in (1, 2) else 1), 1 if f in (1, 2) else 0, dy)
        lines = ("raw", speed_lines(DODGE_LINES[direction][f]))
        if direction == "down":
            sheath = shift(src.part("down_sword_sheath"), 0, dy)
            hilt = shift(src.part("down_sword_hilt"), 0, dy)
            return [lines, *legs, body, a_l, sheath, a_r, hilt]
        sheath = shift(src.part("up_sword_sheath"), 0, dy)
        return [*legs, body, sheath, a_l, a_r, lines]
    k = DODGE_LEAN[f]
    far_leg, near_leg = _side_legs(src, "stride" if f in (1, 2) else "stance")
    far_leg, near_leg = squash_rows(far_leg, 38, 48, sq), squash_rows(near_leg, 38, 48, sq)
    body = shear(shift(src.part("right_body"), 1, dy), k, 36 + dy)
    sword_l = src.darken(shear(shift(src.part("right_sword"), 1, dy), k, 36 + dy))
    near_arm = shear(shift(src.limb("side_arm_AB"), 1, dy), k, 36 + dy)
    far_arm = src.darken(shear(shift(src.limb("side_arm_AB"), 0, dy), k, 36 + dy))
    lines = ("raw", speed_lines(DODGE_LINES["right"][f]))
    if direction == "right":
        return [lines, sword_l, far_arm, far_leg, near_leg, body, near_arm]
    return _mirror_if_left(direction, [lines, far_arm, far_leg, near_leg, body,
                                       shear(shift(src.part("right_sword"), 1, dy), k, 36 + dy), near_arm])


HURT = [dict(dy=-1, k=-0.22, kf=0.16, arm_out=2), dict(dy=0, k=-0.08, kf=0.06, arm_out=1)]


def hurt_layers(src: Source, direction: str, f: int, eyes: str = "hurt") -> list:
    p = HURT[f]
    if direction in ("down", "up"):
        dy = p["dy"] if direction == "down" else -p["dy"]
        legs = _front_legs(src, direction, 0, 0)
        body = _body(src, direction, dy, f"down_eyes_{eyes}" if direction == "down" else None)
        o = p["arm_out"]
        kf = p["kf"]                                     # stagger: the upper body tilts sideways
        body = shear(body, kf, 36 + dy)
        a_l = shear(shift(src.limb("down_arm_l", 2 * o), -o, dy - o), kf, 36 + dy)
        a_r = shear(shift(src.limb("down_arm_r", 2 * o), o, dy - o), kf, 36 + dy)
        if direction == "down":
            sheath = shift(src.part("down_sword_sheath"), 0, dy)
            hilt = shear(shift(src.part("down_sword_hilt"), 0, dy), kf, 36 + dy)
            return [*legs, body, a_l, sheath, a_r, hilt]
        sheath = shift(src.part("up_sword_sheath"), 0, dy)
        return [*legs, body, sheath, a_l, a_r]
    k = p["k"]
    far_leg, near_leg = _side_legs(src, "stance")
    body = src.part("right_body")
    body.update(src.part(f"right_eye_{eyes}"))
    body = shear(shift(body, -1 if f == 0 else 0, 0), k)
    sw = shear(shift(src.part("right_sword"), -1 if f == 0 else 0, 0), k)
    near_arm = shear(src.limb("side_arm_AF" if f == 0 else "side_arm_M"), k)
    far_arm = src.darken(shear(shift(src.limb("side_arm_AF"), -1, 0), k))
    if direction == "right":
        return [src.darken(sw), far_arm, far_leg, near_leg, body, near_arm]
    return _mirror_if_left(direction, [far_arm, far_leg, near_leg, body, sw, near_arm])


def _kneel(src: Source, direction: str, sq: int, k: float, eyes: str) -> list:
    """Knees bent by `sq` rows, upper body lowered by sq and leaning by k (towards the fall side)."""
    if direction in ("down", "up"):
        legs = [squash_rows(g, 38, 49, sq) for g in _front_legs(src, direction, 0, 1)]
        body = shear(_body(src, direction, sq, f"down_eyes_{eyes}" if direction == "down" else None), k, 36 + sq)
        a_l = shear(shift(src.limb("down_arm_l"), 0, sq + 1), k, 36 + sq)
        a_r = shear(shift(src.limb("down_arm_r"), 0, sq + 1), k, 36 + sq)
        if direction == "down":
            sheath = shear(shift(src.part("down_sword_sheath"), 0, sq), k, 36 + sq)
            hilt = shear(shift(src.part("down_sword_hilt"), 0, sq), k, 36 + sq)
            return [*legs, body, a_l, sheath, a_r, hilt]
        sheath = shear(shift(src.part("up_sword_sheath"), 0, sq), k, 36 + sq)
        return [*legs, body, sheath, a_l, a_r]
    far_leg, near_leg = _side_legs(src, "stance")
    far_leg, near_leg = squash_rows(far_leg, 38, 49, sq), squash_rows(near_leg, 38, 49, sq)
    body = src.part("right_body")
    body.update(src.part(f"right_eye_{eyes}"))
    body = shear(shift(body, 0, sq), k, 36 + sq)
    sw = shear(shift(src.part("right_sword"), 0, sq), k, 36 + sq)
    near_arm = shear(shift(src.limb("side_arm_Af"), 0, sq + 1), k, 36 + sq)
    far_arm = src.darken(shear(shift(src.limb("side_arm_M"), -1, sq + 1), k, 36 + sq))
    layers = [src.darken(sw), far_arm, far_leg, near_leg, body, near_arm]
    return layers


def death_layers(src: Source, direction: str, f: int) -> list:
    from build_character import render_frame  # noqa: PLC0415
    side = "right" if direction in ("right", "left") else direction
    fall = {"down": -1, "up": 1, "right": 1}[side]      # lean towards the side the body falls to
    if f == 0:
        return hurt_layers(src, direction, 0)
    if f in (1, 2, 3):
        sq, k = [(4, 0.0), (8, 0.1), (10, 0.45)][f - 1]
        layers = _kneel(src, side, sq, k * fall, "hurt" if f == 1 else "closed")
        if side == "right" and direction == "left":
            return _mirror_if_left("left", layers[1:] + [layers[0]])
        return layers
    # f == 4: lying on the ground (the standing pose rotated 90 degrees towards the fall side)
    standing = _kneel(src, side, 0, 0.0, "closed")
    frame = render_frame(src, standing)
    lying = rotate_frame(frame, clockwise=fall > 0)
    if direction == "left":
        lying = flip(lying)
    return [("frame", lying)]


def combat_layers(src: Source, direction: str, anim: str, f: int) -> list:
    if anim == "attack":
        return attack_layers(src, direction, f)
    if anim == "dodge":
        return dodge_layers(src, direction, f)
    if anim == "hurt":
        return hurt_layers(src, direction, f)
    if anim == "death":
        return death_layers(src, direction, f)
    raise ValueError(f"unknown combat animation {anim}")


__all__ = ["combat_layers", "FRAME"]
