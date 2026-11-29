#!/usr/bin/env python3
"""Build the M1 biome tilesets (docs/specs/M1_INTERFACES.md 3, docs/ART_BIBLE.md 7).

Output per biome (village, forest, crypt, crypt_sanctum):
  game/assets/tiles/<biome>/<biome>_tiles.png   - 32x32 grid, every tile fully opaque
  game/assets/tiles/<biome>/<biome>_tiles.json  - semantic name -> list of variants | 9-slice object

Every tile is generated procedurally and deterministically (seeded by name), from the base palette only.
9-slice pieces are cut from one continuous "region depth" field (distance to the open sides, with smooth edge
noise that is ~0 at the tile corners), so any two pieces that the neighbour rule puts side by side join without a
seam. Besides the 9 contract keys, the generic terrains also get extension keys (1-wide strips, ends, inner
corners - see ART_BIBLE 7.1); an engine that ignores them falls back to "c" as the contract says.

Usage: python3 tools/art/build_tilesets.py [biome ...] [--preview]
"""
from __future__ import annotations

import argparse
import json
import math
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from envlib import (KEY_OPEN, INNER_KEYS, PAL, ROOT, T, Layer, bayer, blob_field, darker, edge_noise, lowfreq_field,  # noqa: E402
                    ellipse_mask, grid, light_map, lighter, new_tile, rect_mask, rng, shade_map, sphere_shade)

P = PAL
COLS = 16
ALL_KEYS = list(KEY_OPEN) + list(INNER_KEYS)


# =============================================================================================== sheet
class Sheet:
    def __init__(self, biome: str) -> None:
        self.biome = biome
        self.tiles: list[np.ndarray] = []
        self.names: dict[str, object] = {}
        self.extra: dict[str, dict[str, list]] = {}
        self.seen: dict[bytes, int] = {}

    def add(self, tile: np.ndarray) -> list[int]:
        """Append a tile (identical tiles are stored once and share their cell)."""
        assert tile.shape == (T, T, 3), tile.shape
        key = tile.tobytes()
        if key in self.seen:
            idx = self.seen[key]
            return [idx % COLS, idx // COLS]
        idx = len(self.tiles)
        self.seen[key] = idx
        self.tiles.append(tile.copy())
        return [idx % COLS, idx // COLS]

    def add_list(self, name: str, tiles: list[np.ndarray]) -> None:
        self.names[name] = [self.add(t) for t in tiles]

    def add_nine(self, name: str, pieces: dict[str, np.ndarray], variants: dict[str, list[np.ndarray]] | None = None) -> None:
        obj = {}
        std = ["tl", "t", "tr", "l", "c", "r", "bl", "b", "br"]
        for key in std + [k for k in ALL_KEYS if k not in std]:
            if key in pieces:
                obj[key] = self.add(pieces[key])
        self.names[name] = obj
        if variants:
            self.extra[name] = {k: [obj[k]] + [self.add(t) for t in v] for k, v in variants.items()}

    def save(self, preview: bool, connects: dict[str, list[str]]) -> None:
        out = ROOT / "game/assets/tiles" / self.biome
        out.mkdir(parents=True, exist_ok=True)
        rows = (len(self.tiles) + COLS - 1) // COLS
        img = np.zeros((rows * T, COLS * T, 4), dtype=np.uint8)
        for i, t in enumerate(self.tiles):
            x, y = (i % COLS) * T, (i // COLS) * T
            img[y:y + T, x:x + T, :3] = t
            img[y:y + T, x:x + T, 3] = 255
        png = out / f"{self.biome}_tiles.png"
        Image.fromarray(img, "RGBA").save(png, optimize=True)
        meta = {
            "tile_size": T,
            "image": png.name,
            "tiles": self.names,
            "nine_slice_variants": self.extra,
            "connects_with": connects,
            "_notes": "See docs/ART_BIBLE.md 7.1: 9-slice neighbour rule incl. extension keys (fallback 'c'), "
                      "nine_slice_variants (optional extra variants of a 9-slice key, pick by tile hash), "
                      "connects_with (semantic names that count as 'same' for a 9-slice neighbour test).",
        }
        text = json.dumps(meta, indent=2)
        text = re.sub(r"\[\s+(-?\d+),\s+(-?\d+)\s+\]", r"[\1, \2]", text)   # one [x, y] cell per line
        (out / f"{self.biome}_tiles.json").write_text(text + "\n", encoding="utf-8")
        print(png.relative_to(ROOT), f"{len(self.tiles)} tiles")
        if preview:
            pdir = ROOT / "build/previews"
            pdir.mkdir(parents=True, exist_ok=True)
            Image.fromarray(img, "RGBA").resize((img.shape[1] * 3, img.shape[0] * 3), Image.Resampling.NEAREST) \
                .save(pdir / f"{self.biome}_tiles_x3.png")


# ======================================================================================= region depth
class EdgeNoise:
    def __init__(self, key: str, amp: float) -> None:
        r = rng("edge", key)
        self.n = {s: edge_noise(r, amp) for s in "NESW"}


def region_depth(open_sides: str, diag: list[str], noise: EdgeNoise, R: float = 0.0,
                 s_edge: float = T) -> tuple[np.ndarray, np.ndarray]:
    """Distance of each pixel from the nearest open side (minus edge noise). Returns (depth, side-label array)."""
    yy, xx = grid()
    cx, cy = xx + 0.5, yy + 0.5
    d: dict[str, np.ndarray] = {}
    if "N" in open_sides:
        d["N"] = cy - noise.n["N"][xx]
    if "S" in open_sides:
        d["S"] = s_edge - cy - noise.n["S"][xx]
    if "W" in open_sides:
        d["W"] = cx - noise.n["W"][yy]
    if "E" in open_sides:
        d["E"] = T - cx - noise.n["E"][yy]
    depth = np.full((T, T), 999.0)
    side = np.full((T, T), "", dtype=object)
    for s, v in d.items():
        m = v < depth
        depth = np.where(m, v, depth)
        side = np.where(m, s, side)
    if R > 0:
        for a, b in (("N", "W"), ("N", "E"), ("S", "W"), ("S", "E")):
            if a in d and b in d:
                da, db = d[a], d[b]
                m = (da < R) & (db < R)
                rd = R - np.sqrt((R - da) ** 2 + (R - db) ** 2)
                depth = np.where(m, np.minimum(depth, rd), depth)
                side = np.where(m & (rd <= depth), a + b, side)
    corners = {"NW": (0, 0), "NE": (T, 0), "SW": (0, T), "SE": (T, T)}
    for dg in diag:
        px, py = corners[dg]
        dist = np.hypot(cx - px, cy - py)
        m = dist < depth
        depth = np.where(m, dist, depth)
        side = np.where(m, "d" + dg, side)
    return depth, side


def piece_specs() -> dict[str, tuple[str, list[str]]]:
    """key -> (open sides, open diagonals)."""
    specs = {k: (v, []) for k, v in KEY_OPEN.items()}
    specs.update({k: ("", [v]) for k, v in INNER_KEYS.items()})
    return specs


SHADOW_SIDES = {"N", "W", "NW", "NE", "SW", "dSE", "dNE", "dSW"}  # the edge that casts a shadow onto the region
NORTHISH = {"N", "NW", "NE", "dS", "dSE", "dSW"}


def is_side(side: np.ndarray, labels: set[str]) -> np.ndarray:
    return np.isin(side, list(labels))


# ==================================================================================== base textures
def grass_tex(key: str, base: str, dark: str, mid: str, tip: str, blades: int, dark_frac: float,
              extra: str = "") -> np.ndarray:
    r = rng("grass", key)
    t = new_tile(P[base])
    f = blob_field(r, 2)
    t[f < dark_frac] = P[dark]
    g = blob_field(r, 1)
    t[(g > 0.93) & (f >= dark_frac)] = P[mid]
    for _ in range(blades):
        x, y = int(r.integers(0, T)), int(r.integers(0, T))
        t[y, x] = P[mid]
        t[(y - 1) % T, x] = P[tip] if r.random() < 0.35 else P[mid]
        t[(y + 1) % T, x] = P[dark]
        if r.random() < 0.4:   # a second blade leaning right
            t[(y - 1) % T, (x + 1) % T] = P[mid]
    if "pebbles" in extra:
        for _ in range(3):
            x, y = int(r.integers(2, 29)), int(r.integers(2, 29))
            t[y, x] = P["SN3"]
            t[y, x + 1] = P["SN2"]
            t[y + 1, x] = P["SN2"]
            t[y + 1, x + 1] = darker(P[base])
    if "twigs" in extra:
        for _ in range(2):
            x, y = int(r.integers(3, 25)), int(r.integers(3, 28))
            for i in range(5):
                t[y + (i // 3), x + i] = P["WD1"]
            t[y - 1, x + 2] = P["WD2"]
    if "soil" in extra:
        h = blob_field(r, 2)
        t[(h < 0.04)] = P["EA0"]
    return t


def dirt_tex(key: str, base: str, dark: str, light: str, stones: int = 4) -> np.ndarray:
    r = rng("dirt", key)
    t = new_tile(P[base])
    f = blob_field(r, 2)
    t[f < 0.13] = P[dark]
    g = blob_field(r, 0)
    t[(g > 0.965)] = P[light]
    t[(g < 0.02)] = P[dark]
    for _ in range(stones):
        x, y = int(r.integers(1, 30)), int(r.integers(1, 30))
        t[y, x] = P["SN3"] if r.random() < 0.5 else P[light]
        t[y + 1, x] = darker(P[base])
        if r.random() < 0.5:
            t[y, x + 1] = P["SN2"]
            t[y + 1, x + 1] = darker(P[dark])
    # faint cart ruts / tread marks: broken darker horizontal dashes
    for _ in range(3):
        x, y = int(r.integers(0, T)), int(r.integers(0, T))
        for i in range(int(r.integers(2, 5))):
            t[y, (x + i) % T] = P[dark]
    return t


def water_tex(key: str, dark: bool = False) -> np.ndarray:
    r = rng("water", key)
    base, deep, glint, spark = ("WA1", "WA0", "WA2", "WA3") if dark else ("WA2", "WA1", "WA3", "WA4")
    t = new_tile(P[base])
    f = lowfreq_field(r, 2)
    b = bayer()
    t[(f < 0.10) & (b < 0.25)] = P[deep]   # only a faint hint of depth variation
    # ripples: short horizontal glints, lit from the upper left
    for _ in range(5):
        x, y = int(r.integers(0, T)), int(r.integers(0, T))
        n = int(r.integers(3, 6))
        for i in range(n):
            t[y, (x + i) % T] = P[glint]
        t[y, x % T] = P[spark]
        for i in range(1, n + 1):
            t[(y + 1) % T, (x + i) % T] = P[deep]
    return t


def slab_floor(key: str, layout: list[tuple[int, int, int, int]], tones: list[str], mortar: str, hi: str,
               lo: str, extra: str = "") -> np.ndarray:
    """Stone slabs; mortar only on x=0 / y=0 and the internal split lines, so any variants tile seamlessly."""
    r = rng("slab", key)
    t = new_tile(P[mortar])
    for (x0, y0, x1, y1) in layout:
        tone = P[tones[int(r.integers(0, len(tones)))]]
        t[y0:y1 + 1, x0:x1 + 1] = tone
        hc = lighter(tone) if hi == "auto" else P[hi]
        b4 = bayer()
        top_m = np.zeros((T, T), bool)
        top_m[y0, x0:x1 + 1] = True
        top_m[y0:y1 + 1, x0] = True
        t[top_m & (b4 < 0.5)] = hc                                           # lit top/left edge (dithered)
        t[y1, x0 + 1:x1 + 1] = darker(tone)                                  # shaded bottom edge
        t[y0 + 1:y1 + 1, x1] = darker(tone)
        # wear specks
        for _ in range((x1 - x0) * (y1 - y0) // 22):
            x, y = int(r.integers(x0 + 1, x1)), int(r.integers(y0 + 1, y1))
            t[y, x] = darker(tone) if r.random() < 0.6 else lighter(tone)
    if "crack" in extra:
        x, y = int(r.integers(6, 12)), int(r.integers(4, 9))
        for i in range(16):
            t[y, x] = P[lo]
            if r.random() < 0.5:
                t[y, x + 1] = lighter(tuple(int(v) for v in t[y, x + 1]))
            y += 1
            x += int(r.integers(-1, 2))
            x = min(max(x, 2), 29)
            if y > 29:
                break
    if "moss" in extra:
        f = blob_field(r, 2)
        mortar_mask = np.all(t == P[mortar], axis=2)
        near = mortar_mask | np.roll(mortar_mask, 1, 0) | np.roll(mortar_mask, 1, 1)
        t[near & (f < 0.35)] = P["FO1"]
        t[near & (f < 0.12)] = P["FO2"]
    return t


# ========================================================================================= terrains
def path_pieces(key: str, outside: np.ndarray, inside: np.ndarray, edge: str, lip: str, tuft: str,
                thr: float = 5.0) -> dict[str, np.ndarray]:
    noise = EdgeNoise(key, 1.6)
    r = rng("pathtuft", key)
    pieces = {}
    for k, (o, dg) in piece_specs().items():
        depth, side = region_depth(o, dg, noise, R=thr + 7)
        t = inside.copy()
        out = depth < thr
        t[out] = outside[out]
        band = (depth >= thr) & (depth < thr + 1)
        shadow = is_side(side, SHADOW_SIDES)
        t[band & shadow] = P[edge]
        t[band & ~shadow] = P[lip]
        band2 = (depth >= thr + 1) & (depth < thr + 2) & shadow & (bayer() < 0.5)
        t[band2] = P[edge]
        # grass tufts poking over the edge
        tuft_mask = (depth >= thr - 1) & (depth < thr + 1.2) & (r.random((T, T)) < 0.18)
        t[tuft_mask] = P[tuft]
        pieces[k] = t
    return pieces


def water_pieces(key: str, outside: np.ndarray, water: np.ndarray, bank: list[str], thr: float = 6.0,
                 reeds: bool = False) -> dict[str, np.ndarray]:
    """bank = [lip, face, face_dark] earth/stone colours."""
    noise = EdgeNoise(key, 1.8)
    r = rng("bank", key)
    pieces = {}
    for k, (o, dg) in piece_specs().items():
        depth, side = region_depth(o, dg, noise, R=thr + 8)
        t = water.copy()
        out = depth < thr
        t[out] = outside[out]
        north = is_side(side, {"N", "NW", "NE", "dSE", "dSW"})   # bank faces the viewer: show the earth face
        west = is_side(side, {"W", "SW", "dNE"})
        rest = ~north & ~west
        d = depth - thr
        t[(d >= 0) & (d < 1) & north] = P[bank[0]]
        t[(d >= 1) & (d < 3) & north] = P[bank[1]]
        t[(d >= 3) & (d < 4) & north] = P[bank[2]]
        t[(d >= 4) & (d < 5) & north] = P["WA1"]
        t[(d >= 0) & (d < 2) & west] = P[bank[1]]
        t[(d >= 2) & (d < 3) & west] = P[bank[2]]
        t[(d >= 3) & (d < 4) & west] = P["WA1"]
        t[(d >= 0) & (d < 1) & rest] = P[bank[2]]
        t[(d >= 1) & (d < 2) & rest] = P["WA4"]
        t[(d >= 2) & (d < 3) & rest & (bayer() < 0.5)] = P["WA3"]
        # bank pebbles
        peb = (d >= -1) & (d < 1.5) & (r.random((T, T)) < 0.06)
        t[peb] = P["SN3"]
        if reeds:
            rm = (d >= -2) & (d < 0) & (r.random((T, T)) < 0.10)
            ys, xs = np.nonzero(rm)
            for y, x in zip(ys, xs):
                t[y, x] = P["FO4"]
                if y > 0:
                    t[y - 1, x] = P["FO3"]
                if y < T - 1:
                    t[y + 1, x] = P["FO1"]
        pieces[k] = t
    return pieces


class WallStyle:
    def __init__(self, name: str, top: np.ndarray, floor: np.ndarray, rim: list[str], face_fn, R: float,
                 noise_amp: float, fy: int = 14, rw: int = 3, threads: bool = False) -> None:
        self.name, self.top, self.floor, self.rim, self.face_fn = name, top, floor, rim, face_fn
        self.R, self.noise_amp, self.fy, self.rw, self.threads = R, noise_amp, fy, rw, threads


def wall_pieces(st: WallStyle, face_variant: int = 0) -> dict[str, np.ndarray]:
    """Top-down wall mass: dark/rock top, a cap rim along every open side, a south face when S is open."""
    noise = EdgeNoise("wall" + st.name, st.noise_amp)
    pieces = {}
    face_full = st.face_fn(face_variant)
    yy, xx = grid()
    for k, (o, dg) in piece_specs().items():
        s_open = "S" in o
        fy = st.fy if s_open else T
        depth, side = region_depth(o, [d for d in dg if d in ("NW", "NE")], noise, R=st.R, s_edge=fy)
        t = st.top.copy()
        rim = (depth >= 0) & (depth < st.rw)
        out = depth < 0
        # rim: outer pixel lit on N/W, mid tone, inner pixel dark
        north = is_side(side, {"N", "W", "NW", "NE", "SW", "dNW", "dNE"})
        t[rim] = P[st.rim[1]]
        t[(depth >= 0) & (depth < 1) & north] = P[st.rim[2]]
        t[(depth >= 0) & (depth < 1) & ~north] = P[st.rim[0]]
        t[(depth >= st.rw - 1) & (depth < st.rw)] = P[st.rim[0]]
        # stone joints in the rim
        joints = rim & ((((xx + 3) % 9 == 0) & is_side(side, {"N", "S"})) | (((yy + 5) % 9 == 0) & is_side(side, {"W", "E"})))
        t[joints] = P[st.rim[0]]
        t[out] = st.floor[out]
        # inner corners on the south side: the neighbour's face meets this tile's corner -> rim strip down to the base
        for dgn, x0 in (("SW", 0), ("SE", T - st.rw)):
            if dgn in dg:
                strip = (xx >= x0) & (xx < x0 + st.rw) & (yy >= st.fy - st.rw)
                t[strip] = P[st.rim[1]]
                edge_x = x0 if dgn == "SW" else T - 1
                t[strip & (xx == edge_x)] = P[st.rim[2]] if dgn == "SW" else P[st.rim[0]]
                t[strip & (xx == (x0 + st.rw - 1 if dgn == "SW" else x0))] = P[st.rim[0]]
        if s_open:
            face = yy >= st.fy
            t[face] = face_full[face]
            t[(yy == st.fy)] = P[st.rim[0]]
            if "W" in o:
                t[face & (xx == 0)] = P[st.rim[1]]
                t[face & (xx == 1)] = darker(P[st.rim[1]])
            if "E" in o:
                t[face & (xx == T - 1)] = P[st.rim[0]]
                t[face & (xx == T - 2)] = darker(P[st.rim[1]])
        if st.threads:   # mycelium strands hanging over the cap and down the face
            r = rng("threads", st.name, k, face_variant)
            n = int(r.integers(2, 4)) if s_open else (1 if k not in ("c", "in_tl", "in_tr", "in_bl", "in_br") else 0)
            for _ in range(n):
                x = int(r.integers(3, 29))
                y = int(st.fy - 2) if s_open else int(r.integers(2, 28))
                L = int(r.integers(6, 18)) if s_open else int(r.integers(4, 9))
                for i in range(L):
                    if 0 <= y < T and 0 <= x < T:
                        t[y, x] = P["N5"] if i < L - 1 else P["N6"]
                        if i % 3 == 1 and x + 1 < T:
                            t[y, x + 1] = P["N3"]
                    y += 1
                    if r.random() < 0.3:
                        x += 1 if r.random() < 0.5 else -1
                if s_open and r.random() < 0.5 and 0 <= y < T:
                    t[min(T - 1, y), max(0, min(T - 1, x))] = P["FX0"]
        pieces[k] = t
    return pieces


# =========================================================================================== trees
def canopy_tree(key: str, ground: np.ndarray, ramp: list[str], lumps: int, trunk: bool = True,
                sparkle: str | None = None) -> np.ndarray:
    r = rng("tree", key)
    t = ground.copy()
    cx, cy, R = 16.0 + r.uniform(-1.2, 1.2), 14.5 + r.uniform(-0.8, 0.8), 13.8 + r.uniform(-0.3, 0.4)
    canopy = Layer()
    base_mask, base_col = sphere_shade(T, T, cx, cy, R, [P[c] for c in ramp])
    canopy.fill(base_mask, (0, 0, 0))
    canopy.col[base_mask] = base_col[base_mask]
    subs = []
    for i in range(lumps):
        a = 2 * math.pi * i / lumps + r.uniform(-0.3, 0.3)
        d = R * r.uniform(0.50, 0.62)
        subs.append((cx + math.cos(a) * d, cy + math.sin(a) * d * 0.92, R * r.uniform(0.42, 0.52)))
    subs.append((cx - 2.5, cy - 3.0, R * 0.5))
    subs.sort(key=lambda s: (s[0] + s[1]), reverse=True)  # lower-right first, upper-left (lit) last
    yy, xx = grid()
    for (sx, sy, sr) in subs:
        m, col = sphere_shade(T, T, sx, sy, sr, [P[c] for c in ramp], bias=0.08)
        # dark crease along the lower-right rim of each lump (leaf clusters read as separate masses)
        ring = ellipse_mask(T, T, sx, sy, sr + 1, sr + 1) & ~m & canopy.on & (((xx - sx) + (yy - sy)) > 0)
        canopy.col[ring] = P[ramp[0]]
        canopy.fill(m, (0, 0, 0))
        canopy.col[m] = col[m]
    # leaf noise
    nz = r.random((T, T))
    for y, x in zip(*np.nonzero(canopy.on & (nz < 0.09))):
        canopy.col[y, x] = darker(tuple(int(v) for v in canopy.col[y, x]))
    for y, x in zip(*np.nonzero(canopy.on & (nz > 0.95))):
        canopy.col[y, x] = lighter(tuple(int(v) for v in canopy.col[y, x]))
    if sparkle:
        for y, x in zip(*np.nonzero(canopy.on & (nz > 0.985) & (xx + yy < 26))):
            canopy.col[y, x] = P[sparkle]
    full = canopy.with_outline(P[ramp[0]])
    # the ground under a crown is in shade (dithered rim), plus the cast shadow to the lower right
    # ground under / between crowns is in deep shade: 1 step everywhere, 2 steps in the corners (dense stands
    # then read as one dark forest floor with crowns on top; a lone tree gets a soft dark halo)
    inner = ellipse_mask(T, T, 16.5, 16, 17.0, 17.0)
    ring = ellipse_mask(T, T, 16.5, 16, 19.5, 19.5) & ~inner & (bayer() < 0.5)
    shade_map(t, inner | ring)
    shade_map(t, ellipse_mask(T, T, 16.5, 16, 16.0, 16.0) & ~ellipse_mask(T, T, 16.5, 16, 13.0, 13.0))
    full.shadow_on(t, 3, 3, 1)
    if trunk:
        tr = Layer()
        tr.fill(rect_mask(T, T, 14, 22, 17, 29), P["WD1"])
        tr.col[22:30, 14] = P["WD2"]
        tr.set(13, 29, P["WD1"])
        tr.set(18, 29, P["WD1"])
        tr = tr.with_outline(P["WD0"])
        tr.shadow_on(t, 2, 1, 1)
        tr.paste_on(t)
    full.paste_on(t)
    return t


def pine_tree(key: str, ground: np.ndarray, ramp: list[str]) -> np.ndarray:
    r = rng("pine", key)
    t = ground.copy()
    yy, xx = grid()
    lay = Layer()
    cx, cy = 16.0, 15.0
    n_layers = len(ramp) - 1
    for i in range(n_layers):
        R = 13.5 - i * (11.0 / n_layers)
        ox, oy = cx - i * 0.7, cy - i * 0.8
        ang = np.arctan2(yy + 0.5 - oy, xx + 0.5 - ox)
        rad = np.hypot(xx + 0.5 - ox, yy + 0.5 - oy)
        phase = r.uniform(0, math.pi)
        shape = R * (0.80 + 0.20 * np.abs(np.cos(4 * ang + phase)))
        m = rad <= shape
        col = P[ramp[i + 1]]
        if i > 0:
            ring = (rad <= shape + 1) & ~m & lay.on
            lay.col[ring] = P[ramp[0]] if i == 1 else P[ramp[i - 1]]
        lay.fill(m, col)
        # needle streaks
        streak = m & (np.abs(np.sin(ang * 9 + phase)) < 0.18) & (rad > shape * 0.55)
        lay.col[streak] = P[ramp[max(1, i)]]
    lay.set(int(cx - n_layers * 0.7), int(cy - n_layers * 0.8), P[ramp[-1]])
    full = lay.with_outline(P[ramp[0]])
    full.shadow_on(t, 3, 3, 1)
    full.paste_on(t)
    return t


# ===================================================================================== prop helpers
def prop_tile(ground: np.ndarray, layers: list[Layer], shadow: tuple[int, int] = (2, 2)) -> np.ndarray:
    t = ground.copy()
    sil = Layer()
    for lay in layers:
        sil.on |= lay.on
    sil.shadow_on(t, shadow[0], shadow[1], 1)
    for lay in layers:
        lay.paste_on(t)
    return t


def shaded_rect(x0: int, y0: int, x1: int, y1: int, ramp: list[str], lay: Layer | None = None) -> Layer:
    """Box lit from the upper left: lightest on the top/left edge, darkest bottom/right."""
    lay = lay or Layer()
    lay.fill(rect_mask(T, T, x0, y0, x1, y1), P[ramp[1]])
    lay.col[y0, x0:x1 + 1] = P[ramp[2]]
    lay.col[y0:y1 + 1, x0] = P[ramp[2]]
    lay.col[y1, x0:x1 + 1] = P[ramp[0]]
    lay.col[y0:y1 + 1, x1] = P[ramp[0]]
    return lay


def bone(lay: Layer, x: int, y: int, length: int, vertical: bool = False) -> None:
    for i in range(length):
        px, py = (x, y + i) if vertical else (x + i, y)
        lay.set(px, py, P["N6"])
    ends = [(x, y), (x, y + length - 1)] if vertical else [(x, y), (x + length - 1, y)]
    for (ex, ey) in ends:
        if vertical:
            lay.set(ex - 1, ey, P["N6"])
            lay.set(ex + 1, ey, P["N5"])
        else:
            lay.set(ex, ey - 1, P["N7"])
            lay.set(ex, ey + 1, P["N5"])


def long_bone(lay: Layer, x0: int, y0: int, x1: int, y1: int) -> None:
    n = max(abs(x1 - x0), abs(y1 - y0))
    for i in range(n + 1):
        x = round(x0 + (x1 - x0) * i / n)
        y = round(y0 + (y1 - y0) * i / n)
        lay.set(x, y, P["N6"])
        lay.set(x, y + 1, P["N5"])
    for (x, y) in ((x0, y0), (x1, y1)):
        lay.set(x - 1, y, P["N7"])
        lay.set(x + 1, y, P["N6"])
        lay.set(x - 1, y + 1, P["N5"])
        lay.set(x + 1, y + 1, P["N5"])


SKULL = ["..aaaa..", ".aabbbb.", "abbbbbbc", "bdbbbdbc", "bddbbddc", ".bbcbbc.", "..b.b.c."]


def skull(lay: Layer, x0: int, y0: int) -> None:
    cols = {"a": P["N7"], "b": P["N6"], "c": P["N5"], "d": P["N1"]}
    for dy, row in enumerate(SKULL):
        for dx, ch in enumerate(row):
            if ch in cols:
                lay.set(x0 + dx, y0 + dy, cols[ch])


def mushrooms(lay: Layer, x: int, y: int, cap: list[str], count: int, r: np.random.Generator, stem: str = "N6") -> None:
    for i in range(count):
        mx = x + int(r.integers(-4, 5))
        my = y + int(r.integers(-3, 4))
        size = int(r.integers(1, 3))
        lay.set(mx, my + 1, P[stem])
        lay.set(mx, my + 2, P["N5"])
        for dx in range(-size, size + 1):
            lay.set(mx + dx, my, P[cap[1]])
        lay.set(mx - size, my, P[cap[2]])
        lay.set(mx, my - 1, P[cap[2]])
        if size > 1:
            lay.set(mx - 1, my - 1, P[cap[2]])
            lay.set(mx + 1, my - 1, P[cap[1]])


# ============================================================================================ VILLAGE
def build_village(sheet: Sheet) -> None:
    g = lambda i, extra="": grass_tex(f"village{i}", "FO2", "FO1", "FO3", "FO4", 17, 0.14, extra)  # noqa: E731
    grounds = [g(0), g(1, "pebbles"), g(2), g(3, "pebbles")]
    sheet.add_list("ground", grounds)
    gbase = grounds[0]

    # --- ground_decor: flowers, clover, leaves
    decor = []
    r = rng("vdecor")
    for kind in ("flowers_white", "flowers_warm", "clover", "leaves"):
        t = grass_tex(f"vd{kind}", "FO2", "FO1", "FO3", "FO4", 18, 0.16)
        lay = Layer()
        if kind.startswith("flowers"):
            petals = ["N7", "N6"] if kind == "flowers_white" else ["GD3", "FX2"]
            for _ in range(7):
                x, y = int(r.integers(3, 28)), int(r.integers(3, 28))
                pc = P[petals[int(r.integers(0, 2))]]
                for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
                    lay.set(x + dx, y + dy, pc)
                lay.set(x, y, P["GD3"] if kind == "flowers_white" else P["RD3"])
                lay.set(x + 1, y + 2, P["FO3"])
        elif kind == "clover":
            for _ in range(9):
                x, y = int(r.integers(3, 28)), int(r.integers(3, 28))
                for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
                    lay.set(x + dx, y + dy, P["FO4"] if (dx + dy) == 0 else P["FO3"])
                if r.random() < 0.3:
                    lay.set(x, y - 1, P["N7"])
        else:
            for _ in range(8):
                x, y = int(r.integers(3, 28)), int(r.integers(3, 28))
                c = [P["GD2"], P["WD3"], P["HW3"]][int(r.integers(0, 3))]
                lay.set(x, y, c)
                lay.set(x + 1, y, darker(c))
                lay.set(x + 1, y + 1, darker(c))
        lay.shadow_on(t, 1, 1)
        lay.paste_on(t)
        decor.append(t)
    sheet.add_list("ground_decor", decor)

    # --- path (dirt road)
    dirt = [dirt_tex(f"vpath{i}", "EA2", "EA1", "EA3") for i in range(3)]
    pp = path_pieces("vpath", gbase, dirt[0], edge="EA1", lip="EA3", tuft="FO3")
    sheet.add_nine("path", pp, {"c": dirt[1:]})

    # --- water (stream + pond, sandy-earth bank, reeds)
    wt = [water_tex(f"vwater{i}") for i in range(3)]
    wp = water_pieces("vwater", gbase, wt[0], ["EA3", "EA2", "EA1"], reeds=True)
    sheet.add_nine("water", wp, {"c": wt[1:]})

    # --- wall = low wooden garden fence (connection based)
    sheet.add_nine("wall", fence_pieces(gbase))

    # --- trees
    trees = [canopy_tree("v0", g(4), ["FO0", "FO1", "FO2", "FO3", "FO4"], 6, sparkle="FO5"),
             canopy_tree("v1", g(5), ["FO0", "FO1", "FO2", "FO3", "FO4"], 7, sparkle="FO5"),
             canopy_tree("v2", g(6), ["FO0", "FO1", "FO2", "FO3", "FO4"], 5)]
    sheet.add_list("tree", trees)

    # --- house + door
    hp, hv = house_pieces(gbase)
    sheet.add_nine("house", hp, hv)
    sheet.add_nine("house_door", door_pieces(gbase))

    # --- bridge (plank bridge over the stream)
    sheet.add_nine("bridge", bridge_pieces("vbridge", wp, "plank"))

    # --- props
    sheet.add_list("prop_obstacle", village_props(g))


def fence_pieces(ground: np.ndarray) -> dict[str, np.ndarray]:
    """'wall' in the village: a low wooden fence. A 9-slice key's open sides = NOT connected."""
    pieces = {}
    for k, (o, dg) in piece_specs().items():
        con = {s for s in "NESW" if s not in o}
        t = ground.copy()
        lay = Layer()
        if k in ("c",) or k.startswith("in_"):
            con = {"E", "W"}  # fallback look: a straight horizontal fence
        if k == "single":
            con = set()
        rails_h = [(11, 12), (17, 18)]
        x_lo = 0 if "W" in con else 15
        x_hi = T - 1 if "E" in con else 16
        if con & {"E", "W"}:
            for (a, b) in rails_h:
                lay.fill(rect_mask(T, T, x_lo, a, x_hi, b), P["WD2"])
                lay.col[a, x_lo:x_hi + 1] = P["WD3"]
        if con & {"N", "S"}:
            y_lo = 0 if "N" in con else 14
            y_hi = T - 1 if "S" in con else 18
            lay.fill(rect_mask(T, T, 14, y_lo, 17, y_hi), P["WD2"])
            lay.col[y_lo:y_hi + 1, 14] = P["WD3"]
            lay.col[y_lo:y_hi + 1, 17] = P["WD1"]
            # plank joints
            for y in range(y_lo + 3, y_hi + 1, 8):
                lay.col[y, 15:17] = P["WD1"]
        # post (front view: lit top cap)
        post = rect_mask(T, T, 13, 7, 18, 22)
        lay.fill(post, P["WD2"])
        lay.col[7:23, 13] = P["WD3"]
        lay.col[7:23, 18] = P["WD1"]
        lay.col[7, 13:19] = P["EA4"]
        lay.col[8, 13:19] = P["WD3"]
        lay.col[22, 13:19] = P["WD1"]
        lay.set(15, 12, P["ST2"])  # nail
        lay.set(16, 18, P["ST2"])
        full = lay.with_outline(P["WD0"])
        full.shadow_on(t, 2, 3, 1)
        full.paste_on(t)
        pieces[k] = t
    return pieces


def thatch_tex(key: str) -> np.ndarray:
    r = rng("thatch", key)
    t = new_tile(P["GD1"])
    jitter = np.round(np.sin(np.arange(T) * 2 * math.pi / T * 3 + 0.7) * 0.8).astype(int)
    tone = r.random((T // 4 + 2, T))
    yy, xx = grid()
    for y in range(T):
        for x in range(T):
            band = (y + jitter[x]) // 4
            ry = (y + jitter[x]) % 4
            v = tone[band % (T // 4), x]
            if ry == 3:
                c = P["GD0"] if v < 0.7 else P["WD1"]
            elif ry == 0:
                c = P["GD3"] if v > 0.82 else P["GD2"]
            else:
                c = P["GD2"] if v > 0.55 else P["GD1"]
            t[y, x] = c
    # broad unevenness of the thatch (keeps big roofs from looking like wallpaper)
    f = lowfreq_field(r, 2)
    shade_map(t, (f < 0.3) & (bayer() < 0.5))
    return t


def house_wall(key: str, ground: np.ndarray, o: str, feature: str) -> np.ndarray:
    """Bottom row of a house (S open): thatch eave, half-timbered plaster wall, stone plinth."""
    t = thatch_tex("roof").copy()
    yy, xx = grid()
    # eave lip and its shadow
    t[4] = P["GD3"]
    t[5] = P["WD0"]
    wall = yy >= 6
    plaster = np.where(bayer() < 0.25, 1, 0)
    t[wall] = P["EA4"]
    t[wall & (plaster == 1) & (yy > 20)] = P["EA3"]
    t[(yy == 6) | (yy == 7)] = P["EA2"]
    t[(yy == 8) & (bayer() < 0.5)] = P["EA3"]
    # plinth
    base = yy >= 26
    t[base] = P["SN2"]
    t[yy == 26] = P["SN1"]
    for y0 in (27, 30):
        off = 0 if y0 == 27 else 4
        for x in range(T):
            if (x + off) % 8 == 0:
                t[y0:min(T, y0 + 3), x] = P["SN1"]
    t[27, (xx[0] % 8) == 1] = P["SN3"]
    t[30, ((xx[0] + 4) % 8) == 1] = P["SN3"]
    t[29] = P["SN1"]
    # timber: posts at the tile seam + middle rail
    t[6:26, 0:3] = P["WD1"]
    t[6:26, 0] = P["WD2"]
    t[16:18, :] = P["WD1"]
    t[16, :] = P["WD2"]
    if feature == "window":
        t[9:20, 10:22] = P["WD0"]
        t[10:19, 11:21] = P["GD3"]
        t[10:12, 11:14] = P["GD4"]
        t[10:19, 15:17] = P["WD1"]
        t[14, 11:21] = P["WD1"]
        t[16:19, 17:21] = P["GD2"]
        t[20, 9:23] = P["WD3"]
        t[21, 9:23] = P["WD0"]
        # flower box
        t[22, 10:22] = P["WD1"]
        for x in range(10, 22, 2):
            t[21, x] = P["FO3"]
        t[21, 12] = P["RD3"]
        t[21, 18] = P["GD3"]
    elif feature == "brace":
        for i in range(10):
            t[6 + i, 4 + int(i * 2.6)] = P["WD1"]
            t[6 + i, 5 + int(i * 2.6)] = P["WD1"]
        for i in range(8):
            t[18 + i, 28 - int(i * 3)] = P["WD1"]
            t[18 + i, 27 - int(i * 3)] = P["WD1"]
    if "W" in o:
        t[6:, 0:2] = ground[6:, 0:2]
        t[6:26, 2:5] = P["WD1"]
        t[6:26, 2] = P["WD2"]
        t[26:, 2:5] = P["SN2"]
        t[26:, 2] = P["SN3"]
        t[4:6, 0] = P["WD0"]
    if "E" in o:
        t[6:, 30:] = ground[6:, 30:]
        t[6:26, 27:30] = P["WD1"]
        t[6:26, 29] = P["WD0"]
        t[26:, 27:30] = P["SN1"]
        t[4:6, 31] = P["WD0"]
    return t


def roof_piece(ground: np.ndarray, o: str, weather: int = 0) -> np.ndarray:
    t = thatch_tex("roof").copy()
    if weather:
        r = rng("weather", weather)
        f = lowfreq_field(r, 4)
        m = (f > 0.80) if weather == 1 else (f < 0.18)
        if weather == 1:   # old, mossy patch
            t[m & (bayer() < 0.35)] = P["FO1"]
            shade_map(t, m & (bayer() >= 0.35) & (bayer() < 0.7))
        else:              # newer, lighter straw patch
            light_map(t, m & (bayer() < 0.4))
    if "N" in o:
        t[0:3] = ground[0:3]
        t[3] = P["WD0"]
        t[4] = P["GD3"]
        t[5] = P["GD2"]
        t[6] = P["GD2"]
        t[7] = P["GD0"]
        for x in range(2, T, 6):   # ridge pegs
            t[5, x] = P["WD1"]
    if "W" in o:
        t[:, 0] = P["WD0"]
        t[:, 1] = P["WD3"]
        t[:, 2] = P["WD2"]
        if "N" in o:
            t[0:3, 0:3] = ground[0:3, 0:3]
    if "E" in o:
        t[:, 31] = P["WD0"]
        t[:, 30] = P["WD1"]
        t[:, 29] = P["WD1"]
        if "N" in o:
            t[0:3, 29:] = ground[0:3, 29:]
    return t


def house_pieces(ground: np.ndarray) -> tuple[dict[str, np.ndarray], dict[str, list[np.ndarray]]]:
    pieces = {}
    for k, (o, dg) in piece_specs().items():
        if k.startswith("in_"):
            continue
        if "S" in o:
            pieces[k] = house_wall(k, ground, o, "window" if k in ("b", "h") else "plain")
            if "N" in o:   # 1-row house: ridge right above the eave
                pieces[k][0:3] = ground[0:3]
                pieces[k][3] = P["WD0"]
        else:
            pieces[k] = roof_piece(ground, o)
    variants = {"b": [house_wall("b_brace", ground, "S", "brace"), house_wall("b_plain", ground, "S", "plain")],
                "c": [roof_piece(ground, "", 1), roof_piece(ground, "", 2)]}
    return pieces, variants


def door_pieces(ground: np.ndarray) -> dict[str, np.ndarray]:
    """house_door: 'b' = door in the front wall (S open), 't' = back door on the roof edge (N open, M1 map: 2 houses)."""
    front = house_wall("door", ground, "S", "plain")
    lay = Layer()
    lay.fill(rect_mask(T, T, 10, 10, 21, 29), P["WD2"])
    for x in range(11, 21, 3):
        lay.col[10:30, x] = P["WD1"]
    lay.col[10:30, 10] = P["WD3"]
    lay.col[10, 10:22] = P["WD3"]
    lay.on[10, 10] = lay.on[10, 21] = False
    lay.col[15, 11:21] = P["WD1"]
    lay.col[24, 11:21] = P["WD1"]
    lay.set(19, 20, P["GD3"])
    lay.set(19, 21, P["GD1"])
    door = lay.with_outline(P["WD0"])
    door.paste_on(front)
    front[30:, 8:24] = P["SN3"]
    front[31, 8:24] = P["SN2"]
    # hanging lantern right of the door
    front[8, 23:27] = P["WD0"]
    lan = Layer()
    lan.fill(rect_mask(T, T, 24, 9, 26, 13), P["GD3"])
    lan.set(25, 10, P["GD4"])
    lan.set(25, 11, P["FX3"])
    lan.col[9, 24:27] = P["GD1"]
    lan.col[13, 24:27] = P["GD1"]
    lan.with_outline(P["GD0"]).paste_on(front)
    for (x, y) in ((22, 12), (28, 12), (24, 16), (26, 16), (23, 10), (27, 10)):
        front[y, x] = P["GD3"] if (x + y) % 2 else P["EA4"]

    back = roof_piece(ground, "N")
    back[0:3, 10:22] = P["SN2"]
    back[0, 10:22] = P["SN3"]
    back[2, 10:22] = P["SN1"]
    back[3:8, 12:20] = P["WD1"]
    back[3, 12:20] = P["WD0"]
    back[4:8, 13:19] = P["WD2"]
    back[4:8, 15] = P["WD1"]
    back[5, 21] = P["GD3"]
    back[4, 21] = P["GD1"]
    back[6, 21] = P["GD1"]
    pieces = {"c": front, "b": front, "t": back}
    for k in ("bl", "br", "h", "h_l", "h_r"):
        pieces[k] = front
    for k in ("tl", "tr"):
        pieces[k] = back
    return pieces


def bridge_pieces(key: str, water: dict[str, np.ndarray], style: str) -> dict[str, np.ndarray]:
    """Bridge crossing a vertical stream west-east. Rails where N/S is open; abutment posts where W/E is open."""
    pieces = {}
    for k, (o, dg) in piece_specs().items():
        wkey = {frozenset(): "c", frozenset("W"): "l", frozenset("E"): "r", frozenset("WE"): "v"}[frozenset(set(o) & {"W", "E"})]
        t = water[wkey].copy()
        y0 = 5 if "N" in o else 0
        y1 = 26 if "S" in o else T - 1
        deck = Layer()
        if style == "plank":
            deck.fill(rect_mask(T, T, 0, y0, T - 1, y1), P["WD2"])
            for x in range(0, T, 4):
                deck.col[y0:y1 + 1, x] = P["WD1"]
                deck.col[y0:y1 + 1, (x + 1) % T] = P["WD3"]
            for x in range(2, T, 8):
                deck.set(x, y0 + 2, P["ST2"])
                deck.set(x, y1 - 2, P["ST2"])
        else:  # logs laid across the travel direction
            deck.fill(rect_mask(T, T, 0, y0, T - 1, y1), P["WD1"])
            for x0 in range(0, T, 8):
                deck.col[y0:y1 + 1, x0] = P["WD0"]
                deck.col[y0:y1 + 1, x0 + 1:x0 + 3] = P["WD3"]
                deck.col[y0:y1 + 1, x0 + 3:x0 + 6] = P["WD2"]
                deck.col[y0:y1 + 1, x0 + 7] = P["WD1"]
            r = rng("logbark", key, k)
            m = deck.on & (r.random((T, T)) < 0.08)
            deck.col[m] = P["FO2"]
        deck.shadow_on(t, 1, 2, 1)
        deck.paste_on(t)
        for (open_side, ry) in (("N", y0), ("S", y1 - 3)):
            if open_side in o:
                rail = Layer()
                rail.fill(rect_mask(T, T, 0, ry, T - 1, ry + 2), P["WD2"])
                rail.col[ry, :] = P["WD3"]
                rail.col[ry + 2, :] = P["WD1"]
                for x in range(3, T, 14):
                    rail.fill(rect_mask(T, T, x, ry - 2, x + 2, ry + 3), P["WD1"])
                    rail.col[ry - 2, x:x + 3] = P["WD3"]
                rail = rail.with_outline(P["WD0"])
                rail.shadow_on(t, 1, 2, 1)
                rail.paste_on(t)
        for (open_side, px) in (("W", 0), ("E", T - 4)):
            if open_side in o:
                post = Layer()
                for (py0, py1) in ((y0, y0 + 6), (y1 - 6, y1)):
                    post.fill(rect_mask(T, T, px, py0, px + 3, py1), P["WD1"])
                    post.col[py0, px:px + 4] = P["WD3"]
                post.with_outline(P["WD0"]).paste_on(t)
        pieces[k] = t
    return pieces


def village_props(g) -> list[np.ndarray]:
    props = []
    # barrel
    lay = Layer()
    body = ellipse_mask(T, T, 16, 18, 7.5, 10) & rect_mask(T, T, 0, 10, 31, 28)
    lay.fill(body, P["WD2"])
    yy, xx = grid()
    lay.col[body & (xx < 12)] = P["WD3"]
    lay.col[body & (xx > 20)] = P["WD1"]
    lay.col[body & (xx % 4 == 1)] = P["WD1"]
    for hy in (13, 24):
        lay.col[body & (yy == hy)] = P["ST2"]
        lay.col[body & (yy == hy) & (xx < 12)] = P["ST3"]
    lid = ellipse_mask(T, T, 16, 10.5, 7.5, 3.2)
    lay.fill(lid, P["WD3"])
    lay.col[lid & (yy == 12)] = P["WD2"]
    lay.col[ellipse_mask(T, T, 16, 10.5, 5.5, 2) & lid] = P["WD2"]
    lay.set(13, 10, P["EA4"])
    props.append(prop_tile(g(7), [lay.with_outline(P["WD0"])]))
    # crate stack
    lay = Layer()
    shaded_rect(5, 14, 20, 27, ["WD1", "WD2", "WD3"], lay)
    lay.col[15:27, 12] = P["WD1"]
    lay.col[20, 6:20] = P["WD1"]
    top = Layer()
    shaded_rect(12, 6, 26, 18, ["WD1", "WD2", "WD3"], top)
    for i in range(12):
        top.set(13 + i, 7 + i, P["WD1"])
    props.append(prop_tile(g(8), [lay.with_outline(P["WD0"]), top.with_outline(P["WD0"])]))
    # haystack
    lay = Layer()
    m, col = sphere_shade(T, T, 16, 18, 11, [P["GD0"], P["GD1"], P["GD2"], P["GD3"]])
    m &= yy < 28
    lay.fill(m, P["GD2"])
    lay.col[m] = col[m]
    r = rng("hay")
    for _ in range(40):
        x, y = int(r.integers(6, 27)), int(r.integers(8, 27))
        if lay.on[y, x] and lay.on[min(31, y + 1), x]:
            lay.col[y, x] = P["GD3"] if y < 18 else P["GD1"]
            lay.col[y + 1, x] = P["GD1"]
    props.append(prop_tile(g(9), [lay.with_outline(P["GD0"])], (3, 2)))
    # lamp post with warm lantern
    lay = Layer()
    lay.fill(rect_mask(T, T, 15, 9, 16, 28), P["WD2"])
    lay.col[9:29, 15] = P["WD3"]
    lay.fill(rect_mask(T, T, 12, 27, 19, 29), P["SN2"])
    lay.col[27, 12:20] = P["SN3"]
    lan = Layer()
    lan.fill(rect_mask(T, T, 13, 3, 18, 9), P["GD3"])
    lan.col[3, 13:19] = P["GD1"]
    lan.col[9, 13:19] = P["GD1"]
    lan.col[4:9, 15:17] = P["GD4"]
    lan.set(15, 6, P["FX3"])
    lan.col[2, 14:18] = P["GD1"]
    t = prop_tile(g(10), [lay.with_outline(P["WD0"]), lan.with_outline(P["GD0"])])
    glow = (ellipse_mask(T, T, 16, 8, 12, 9) & ~ellipse_mask(T, T, 16, 8, 6, 6)) & (bayer() < 0.18)
    for y, x in zip(*np.nonzero(glow)):
        if tuple(t[y, x]) in (P["FO2"], P["FO1"], P["FO3"]):
            t[y, x] = P["FO4"]
    props.append(t)
    # market crate with produce
    lay = Layer()
    shaded_rect(4, 12, 27, 26, ["WD1", "WD2", "WD3"], lay)
    lay.col[12:27, 15] = P["WD1"]
    fruit = Layer()
    r = rng("fruit")
    for i in range(10):
        x, y = 7 + (i % 5) * 4, 14 + (i // 5) * 4
        c = ["RD2", "GD2", "FO3"][int(r.integers(0, 3))]
        fruit.fill(ellipse_mask(T, T, x + 1, y + 1, 1.8, 1.8), P[c])
        fruit.set(x, y, lighter(P[c]))
    props.append(prop_tile(g(11), [lay.with_outline(P["WD0"]), fruit]))
    return props


# ============================================================================================= FOREST
def build_forest(sheet: Sheet) -> None:
    g = lambda i, extra="": grass_tex(f"forest{i}", "FO1", "FO0", "FO2", "FO3", 15, 0.18, extra)  # noqa: E731
    grounds = [g(0, "soil"), g(1, "twigs"), g(2, "soil pebbles"), g(3)]
    sheet.add_list("ground", grounds)
    gbase = grounds[0]

    decor = []
    r = rng("fdecor")
    for kind in ("fern", "leaves", "mushrooms", "roots", "light"):
        t = g(20 + len(decor), "soil")
        lay = Layer()
        if kind == "fern":
            for (cx, cy) in ((12, 14), (21, 20)):
                for a in range(6):
                    ang = -math.pi * 0.9 + a * math.pi * 0.36
                    for i in range(1, 9):
                        x = int(round(cx + math.cos(ang) * i))
                        y = int(round(cy + math.sin(ang) * i * 0.8))
                        lay.set(x, y, P["FO2"] if i < 6 else P["FO3"])
                        if i % 2 == 0:
                            lay.set(x + 1, y + 1, P["FO1"])
        elif kind == "leaves":
            for _ in range(10):
                x, y = int(r.integers(3, 28)), int(r.integers(3, 28))
                c = [P["GD1"], P["WD2"], P["HW2"]][int(r.integers(0, 3))]
                lay.set(x, y, lighter(c))
                lay.set(x + 1, y, c)
                lay.set(x, y + 1, c)
        elif kind == "mushrooms":
            mushrooms(lay, 12, 14, ["FX0", "FX0", "FX1"], 3, r)
            mushrooms(lay, 21, 21, ["RD1", "RD2", "RD3"], 2, r)
        elif kind == "roots":
            for (x0, y0, dx) in ((2, 10, 1), (29, 22, -1)):
                x, y = x0, y0
                for i in range(18):
                    lay.set(x, y, P["WD2"])
                    lay.set(x, y + 1, P["WD1"])
                    x += dx
                    if i % 4 == 3:
                        y += 1 if dx > 0 else -1
        else:  # sun fleck (dithered light patch)
            m = ellipse_mask(T, T, 16, 16, 11, 8)
            m2 = ellipse_mask(T, T, 15, 15, 7, 5)
            light_map(t, m & (bayer() < 0.5) & ~m2)
            light_map(t, m2)
        lay = lay.with_outline(None) if kind == "mushrooms" else lay
        lay.shadow_on(t, 1, 1)
        lay.paste_on(t)
        decor.append(t)
    sheet.add_list("ground_decor", decor)

    dirt = [dirt_tex(f"fpath{i}", "EA2", "EA1", "EA3", 3) for i in range(3)]
    for i_, d_ in enumerate(dirt):   # leaf litter on the forest path
        r_ = rng("litter", i_)
        m = blob_field(r_, 1) > 0.95
        d_[m] = P["GD1"]
    pp = path_pieces("fpath", gbase, dirt[0], edge="EA1", lip="EA3", tuft="FO2")
    sheet.add_nine("path", pp, {"c": dirt[1:]})

    wt = [water_tex(f"fwater{i}", dark=True) for i in range(3)]   # forest water: darker, reflects the canopy
    wp = water_pieces("fwater", gbase, wt[0], ["SN2", "SN1", "EA0"], reeds=True)
    sheet.add_nine("water", wp, {"c": wt[1:]})

    # mossy rock wall around the crypt gate
    def rock_top(seed: int = 0) -> np.ndarray:
        rr = rng("rocktop", seed)
        t = new_tile(P["SN1"])
        f = blob_field(rr, 3)
        t[f > 0.80] = P["SN2"]
        t[f < 0.08] = P["SN0"]
        m = lowfreq_field(rr, 4)
        t[(m > 0.55) & (bayer() < 0.5)] = P["FO1"]
        t[m > 0.62] = P["FO1"]
        t[(m > 0.72) & (f > 0.4)] = P["FO2"]
        t[(m > 0.82) & (f > 0.7)] = P["FO3"]
        return t

    def rock_face(v: int, fy: int = 8) -> np.ndarray:
        """Cliff face: stacked, individually shaded boulders; moss drips from the cap; dark base."""
        rr = rng("rockface", v)
        t = new_tile(P["SN0"])
        y = fy + 1
        row = 0
        while y < 29:
            h = int(rr.integers(4, 9))
            x = -int(rr.integers(0, 6)) if row % 2 else 0
            while x < T:
                w = int(rr.integers(5, 15))
                for yy_ in range(y, min(29, y + h - 1)):
                    for xx_ in range(x, x + w - 1):
                        xm = xx_ % T
                        rel_y, rel_x = yy_ - y, xx_ - x
                        if rel_y == 0 or rel_x == 0:
                            c = P["SN3"] if y < 18 else P["SN2"]
                        elif rel_y >= h - 2 or rel_x >= w - 2:
                            c = P["SN0"] if rel_y >= h - 2 else P["SN1"]
                        else:
                            c = P["SN2"] if y < 16 else P["SN1"]
                        t[yy_, xm] = c
                x += w
            y += h
            row += 1
        t[29:] = P["SN0"]
        t[31] = P["N1"]
        for x in range(T):   # moss hanging over the cap
            L = int(1 + 3 * abs(math.sin(x * 0.7 + v * 1.3)) + (1 if x % 5 == 0 else 0))
            t[fy + 1:fy + 1 + L, x] = P["FO2"] if x % 3 else P["FO1"]
            t[fy + 1, x] = P["FO3"]
        base = (blob_field(rr, 1) < 0.3)
        t[29:31][base[29:31]] = P["FO1"]
        return t

    style = WallStyle("forest", rock_top(), gbase, ["SN0", "SN2", "SN3"], rock_face, R=7.0, noise_amp=1.4, fy=8)
    c_alts = [rock_top(i) for i in (1, 2)]
    sheet.add_nine("wall", wall_pieces(style), {"b": [wall_pieces(style, 1)["b"]], "c": c_alts})

    ramp = ["FO0", "FO1", "FO2", "FO3"]
    trees = [canopy_tree("f0", g(4), ramp, 6),
             canopy_tree("f1", g(5), ramp, 7),
             pine_tree("f2", g(6), ["FO0", "FO0", "FO1", "FO2", "FO3"]),
             canopy_tree("f3", g(7), ramp, 5)]
    sheet.add_list("tree", trees)

    sheet.add_nine("bridge", bridge_pieces("fbridge", wp, "log"))
    sheet.add_list("prop_obstacle", forest_props(g))


def forest_props(g) -> list[np.ndarray]:
    props = []
    yy, xx = grid()
    # mossy boulder
    lay = Layer()
    m, col = sphere_shade(T, T, 16, 17, 11, [P["SN0"], P["SN1"], P["SN2"], P["SN3"]])
    m &= ellipse_mask(T, T, 16, 18, 12, 9.5)
    lay.fill(m, P["SN2"])
    lay.col[m] = col[m]
    moss = m & (blob_field(rng("boulder"), 2) < 0.4) & (yy < 18)
    lay.col[moss] = P["FO2"]
    lay.col[moss & (xx + yy < 26)] = P["FO3"]
    lay.col[m & (yy == 21) & (xx > 12) & (xx < 19)] = P["SN0"]
    props.append(prop_tile(g(8), [lay.with_outline(P["SN0"])], (3, 2)))
    # two small stones
    lay = Layer()
    for (cx, cy, rr) in ((11, 13, 6), (21, 21, 5.5)):
        m, col = sphere_shade(T, T, cx, cy, rr, [P["SN0"], P["SN1"], P["SN2"], P["SN3"]])
        lay.fill(m, (0, 0, 0))
        lay.col[m] = col[m]
        lay.col[m & (yy < cy - 2) & (blob_field(rng("st", cx), 1) < 0.5)] = P["FO3"]
    props.append(prop_tile(g(9), [lay.with_outline(P["SN0"])]))
    # rotten stump (top view rings)
    lay = Layer()
    outer = ellipse_mask(T, T, 16, 16, 10, 9)
    lay.fill(outer, P["WD1"])
    rings = ellipse_mask(T, T, 15.5, 15, 8, 7)
    lay.col[rings] = P["WD3"]
    for rr in (5.5, 3):
        ring = ellipse_mask(T, T, 15.5, 15, rr, rr * 0.88) & ~ellipse_mask(T, T, 15.5, 15, rr - 1, (rr - 1) * 0.88)
        lay.col[ring] = P["WD2"]
    lay.col[outer & ~rings & (xx < 14)] = P["WD2"]
    lay.col[outer & (blob_field(rng("stumpmoss"), 2) < 0.25) & ~rings] = P["FO2"]
    for (x, y) in ((5, 22), (26, 23), (16, 26), (7, 10)):
        lay.fill(rect_mask(T, T, x, y, x + 2, y + 2), P["WD1"])
    props.append(prop_tile(g(10), [lay.with_outline(P["WD0"])]))
    # thorn bush
    lay = Layer()
    m, col = sphere_shade(T, T, 16, 17, 11, [P["FO0"], P["FO1"], P["FO2"], P["FO3"]])
    shape = m & (blob_field(rng("thorn"), 1) > 0.12)
    lay.fill(shape, (0, 0, 0))
    lay.col[shape] = col[shape]
    r = rng("thorns")
    for _ in range(14):
        a = r.uniform(0, 2 * math.pi)
        x, y = int(16 + math.cos(a) * 10), int(17 + math.sin(a) * 10)
        lay.set(x, y, P["EA3"])
        lay.set(int(16 + math.cos(a) * 11), int(17 + math.sin(a) * 11), P["EA4"])
    for _ in range(5):
        x, y = int(r.integers(9, 23)), int(r.integers(10, 24))
        lay.set(x, y, P["RD2"])
        lay.set(x - 1, y - 1, P["RD3"])
    props.append(prop_tile(g(11), [lay.with_outline(P["FO0"])], (3, 2)))
    # mushroom stump (glowing cyan caps - the mycelium is near)
    lay = Layer()
    outer = ellipse_mask(T, T, 15, 18, 8, 7)
    lay.fill(outer, P["WD1"])
    lay.col[ellipse_mask(T, T, 14.5, 17, 6, 5)] = P["WD2"]
    lay.col[ellipse_mask(T, T, 14.5, 17, 3, 2.5)] = P["WD3"]
    caps = Layer()
    mushrooms(caps, 22, 10, ["FX0", "FX0", "FX1"], 3, rng("ms1"))
    mushrooms(caps, 8, 23, ["FX0", "FX0", "FX1"], 2, rng("ms2"))
    t = prop_tile(g(12), [lay.with_outline(P["WD0"]), caps.with_outline(None)])
    glow = ellipse_mask(T, T, 20, 14, 9, 7) & (bayer() < 0.15)
    for y, x in zip(*np.nonzero(glow)):
        if tuple(t[y, x]) in (P["FO1"], P["FO0"]):
            t[y, x] = P["FX0"] if (x + y) % 5 == 0 else P["FO2"]
    props.append(t)
    return props


# ============================================================================================== CRYPT
SLAB_LAYOUTS = [
    [(1, 1, 18, 13), (19, 1, 31, 13), (1, 14, 10, 31), (11, 14, 31, 31)],
    [(1, 1, 31, 10), (1, 11, 21, 31), (22, 11, 31, 31)],
    [(1, 1, 12, 20), (13, 1, 31, 20), (1, 21, 31, 31)],
    [(1, 1, 31, 31)],
    [(1, 1, 23, 31), (24, 1, 31, 17), (24, 18, 31, 31)],
]
FACE_Y = 8   # crypt walls: cap rim above, a brick face of 24 px (~ one tile tall) on the south side


def crypt_face(v: int, threads: bool = False, fy: int = FACE_Y) -> np.ndarray:
    """Brick face of the crypt wall (south side). v: 0 plain, 1 roots, 2 dead lantern, 3 lantern relief."""
    r = rng("cface", v, threads)
    t = new_tile(P["N2"])
    yy, xx = grid()
    rows = list(range(fy, 27, 5))
    for row, y0 in enumerate(rows):
        off = 0 if row % 2 == 0 else 6
        widths = [12, 10, 10] if row % 2 == 0 else [10, 12, 10]
        x = -off
        depth_dark = row >= len(rows) - 2
        for w in widths + [12]:
            tone = P["ST1"] if r.random() < 0.65 else P["SN1"]
            if depth_dark and r.random() < 0.6:
                tone = darker(tone)
            x0, x1 = x + 1, x + w - 1
            for xi in range(x0, x1 + 1):
                xm = xi % T
                t[y0 + 1:y0 + 5, xm] = tone
                t[y0 + 1, xm] = lighter(tone) if not depth_dark else tone
                t[y0 + 4, xm] = darker(tone)
            t[y0 + 1:y0 + 5, x0 % T] = lighter(tone)
            # chipped corner
            if r.random() < 0.3:
                t[y0 + 4, (x1 - 1) % T] = P["N2"]
            x += w
    t[(yy >= rows[-1] + 5)] = P["N1"]
    t[31] = P["N0"]
    # damp moss at the base
    base = (yy >= 27) & (yy < 31) & (blob_field(r, 1) < 0.22)
    t[base] = P["FO1"]
    t[fy + 1, (xx[0] % 3) == 0] = P["N1"]   # shadow under the cap overhang (dither)
    if v == 1:   # roots breaking through
        for x0 in (5, 23):
            x = x0
            for y in range(fy + 1, 30):
                t[y, x] = P["WD1"]
                t[y, x + 1] = P["WD0"]
                if y % 5 == 0:
                    x += 1 if x0 < 16 else -1
                    t[y, x + 2] = P["WD1"]
    if v == 2:   # dead bronze wall lantern
        c = 15
        t[fy + 4:fy + 6, c - 1:c + 2] = P["ST0"]
        t[fy + 6:fy + 13, c - 3:c + 4] = P["GD0"]
        t[fy + 7:fy + 12, c - 2:c + 3] = P["GD1"]
        t[fy + 7, c - 2] = P["GD2"]
        t[fy + 8:fy + 11, c - 1:c + 2] = P["N1"]
        t[fy + 13, c - 2:c + 3] = P["GD0"]
        t[fy + 14:fy + 16, c] = P["GD0"]
    if v == 3:   # carved lantern sigil (the old seals)
        pts = ((15, 0), (16, 0), (14, 1), (17, 1), (13, 2), (18, 2), (13, 3), (18, 3), (13, 4), (18, 4), (14, 5),
               (17, 5), (15, 5), (16, 5), (15, 6), (16, 6), (12, 7), (13, 7), (14, 7), (17, 7), (18, 7), (19, 7),
               (15, 3), (16, 3), (15, 2))
        for (x, dy) in pts:
            y = fy + 4 + dy
            t[y, x] = P["SN3"] if dy < 3 else P["SN2"]
            if (x + 1, dy + 1) not in pts:
                t[y + 1, x + 1] = P["N1"]
    return t


def crypt_top() -> np.ndarray:
    r = rng("ctop")
    t = new_tile(P["N1"])
    f = blob_field(r, 3)
    t[f > 0.93] = P["N2"]
    t[f < 0.05] = P["N0"]
    return t


def build_crypt(sheet: Sheet) -> None:
    tones = ["SN1"]
    floors = [slab_floor("c0", SLAB_LAYOUTS[0], tones, "N2", "auto", "SN0"),
              slab_floor("c1", SLAB_LAYOUTS[1], tones, "N2", "auto", "SN0", "crack"),
              slab_floor("c2", SLAB_LAYOUTS[2], tones, "N2", "auto", "SN0", "moss"),
              slab_floor("c3", SLAB_LAYOUTS[3], tones, "N2", "auto", "SN0"),
              slab_floor("c4", SLAB_LAYOUTS[4], tones, "N2", "auto", "SN0", "moss")]
    sheet.add_list("ground", floors)
    fbase = floors[0]

    decor = []
    for kind in ("bones", "rubble", "glowcaps", "mycelium"):
        r = rng("cdecor", kind)
        t = slab_floor("cd" + kind, SLAB_LAYOUTS[len(decor) % 4], tones, "N2", "auto", "SN0")
        lay = Layer()
        if kind == "bones":
            long_bone(lay, 7, 20, 18, 14)
            long_bone(lay, 9, 11, 16, 23)
            bone(lay, 21, 22, 5)
            skull(lay, 18, 8)
            lay = lay.with_outline(P["N2"])
        elif kind == "rubble":
            for (cx, cy, rr) in ((10, 11, 3.5), (20, 19, 4.5), (13, 23, 2.5), (24, 9, 2)):
                m, col = sphere_shade(T, T, cx, cy, rr, [P["SN0"], P["SN1"], P["SN2"], P["SN3"]])
                lay.fill(m, (0, 0, 0))
                lay.col[m] = col[m]
            lay = lay.with_outline(P["SN0"])
        elif kind == "glowcaps":
            mushrooms(lay, 11, 13, ["FX0", "FX0", "FX1"], 4, r)
            mushrooms(lay, 22, 22, ["FX0", "FX0", "FX1"], 2, r)
            lay = lay.with_outline(None)
            glow = (ellipse_mask(T, T, 12, 15, 10, 8) | ellipse_mask(T, T, 22, 23, 7, 5)) & (bayer() < 0.12)
            t[glow] = P["FX0"]
        else:
            x, y = 0, int(r.integers(8, 24))
            for i in range(T):
                lay.set(x, y, P["N5"])
                if r.random() < 0.3:
                    lay.set(x, y - 1, P["N4"])
                x += 1
                y += int(r.integers(-1, 2))
            for _ in range(3):
                bx, by = int(r.integers(4, 28)), int(r.integers(4, 28))
                for i in range(6):
                    lay.set(bx + i, by + (i // 2), P["N4"])
            lay.set(int(r.integers(6, 26)), y, P["N6"])
        lay.shadow_on(t, 1, 1)
        lay.paste_on(t)
        decor.append(t)
    sheet.add_list("ground_decor", decor)

    style = WallStyle("crypt", crypt_top(), fbase, ["N2", "SN1", "SN2"], crypt_face, R=2.0, noise_amp=0.0,
                      fy=FACE_Y)
    variants = {"b": [wall_pieces(style, v)["b"] for v in (1, 2, 3)]}
    sheet.add_nine("wall", wall_pieces(style), variants)
    sheet.add_list("prop_obstacle", crypt_props(fbase))


def pillar(ground: np.ndarray, wrapped: bool, key: str) -> np.ndarray:
    """Stone column (front view like every prop): square capital, fluted round shaft, plinth; lit from the upper left."""
    yy, xx = grid()
    col = Layer()
    # shaft: cylinder shading across x
    shaft_x = list(range(10, 22))
    ramp = ["SN3", "SN3", "SN2", "SN2", "SN2", "SN2", "SN1", "SN1", "SN1", "SN0", "SN1", "SN0"]
    for i, x in enumerate(shaft_x):
        col.fill(rect_mask(T, T, x, 9, x, 26), P[ramp[i]])
    for x in (12, 15, 18):   # flutes
        col.col[10:26, x] = darker(tuple(int(v) for v in col.col[15, x]))
    col.col[10:26, 11] = P["SN4"]
    # capital
    cap = Layer()
    shaded_rect(7, 3, 24, 9, ["SN0", "SN2", "SN3"], cap)
    cap.col[3, 8:24] = P["SN4"]
    cap.col[8:10, 8:24] = P["SN1"]
    cap.col[9, 8:24] = P["SN0"]
    # plinth
    base = Layer()
    shaded_rect(7, 25, 24, 30, ["SN0", "SN1", "SN2"], base)
    base.col[25, 8:24] = P["SN3"]
    layers = [col.with_outline(P["N1"]), base.with_outline(P["N1"]), cap.with_outline(P["N1"])]
    if wrapped:
        r = rng("wrap", key)
        th = Layer()
        for k in range(3):
            y = int(r.integers(6, 14)) + k * 5
            x = 7
            for i in range(19):
                th.set(x, y, P["N5"] if i % 4 else P["N6"])
                if i % 2 == 0:
                    th.set(x, y + 1, P["N4"])
                x += 1
                if i % 3 == 0:
                    y += 1
        for _ in range(3):   # strands dropping from the capital
            x = int(r.integers(8, 24))
            for y in range(9, 9 + int(r.integers(4, 12))):
                th.set(x, y, P["N5"])
        for _ in range(3):
            x, y = int(r.integers(9, 22)), int(r.integers(10, 25))
            th.set(x, y, P["FX0"])
            th.set(x + 1, y, P["FX1"])
        th.fill(ellipse_mask(T, T, 16, 28, 9, 3) & ~base.on & (yy > 26), P["N5"])
        layers.append(th)
    return prop_tile(ground, layers, (3, 2))


def crypt_props(fbase: np.ndarray) -> list[np.ndarray]:
    yy, xx = grid()
    tones = ["SN1"]
    fl = lambda i: slab_floor(f"cp{i}", SLAB_LAYOUTS[i % 4], tones, "N2", "auto", "SN0")  # noqa: E731
    props = [pillar(fl(0), False, "c")]
    # urn
    lay = Layer()
    body = ellipse_mask(T, T, 16, 19, 8, 8.5)
    lay.fill(body, P["GD1"])
    m, col = sphere_shade(T, T, 16, 19, 8, [P["GD0"], P["GD1"], P["GD2"], P["GD3"]])
    lay.col[m] = col[m]
    lay.fill(rect_mask(T, T, 12, 7, 19, 11), P["GD1"])
    lay.col[7, 12:20] = P["GD2"]
    lay.fill(ellipse_mask(T, T, 15.5, 8, 3, 1.5), P["N0"])
    lay.col[body & (yy == 19)] = P["ST1"]
    lay.col[body & (yy == 19) & (xx < 14)] = P["ST2"]
    props.append(prop_tile(fl(1), [lay.with_outline(P["GD0"])]))
    # fallen block
    lay = Layer()
    shaded_rect(4, 9, 25, 20, ["SN0", "SN1", "SN2"], lay)
    lay.fill(rect_mask(T, T, 4, 21, 25, 26), P["N2"])
    lay.col[21, 4:26] = P["SN1"]
    for i in range(7):
        lay.set(11 + i, 11 + (i // 2), P["SN0"])
    lay.col[11:20, 18] = P["SN0"]
    props.append(prop_tile(fl(2), [lay.with_outline(P["N1"])]))
    # bone pile
    lay = Layer()
    r = rng("bonepile")
    lay.fill(ellipse_mask(T, T, 16, 21, 12, 6), P["N3"])
    lay.col[ellipse_mask(T, T, 15, 20, 9, 4)] = P["N4"]
    for i in range(4):
        x0, y0 = int(r.integers(5, 14)), int(r.integers(16, 25))
        long_bone(lay, x0, y0, x0 + int(r.integers(6, 12)), y0 + int(r.integers(-5, 5)))
    skull(lay, 12, 10)
    props.append(prop_tile(fl(3), [lay.with_outline(P["N3"])]))
    # mushroom-covered pillar
    t = pillar(fl(4), False, "cm")
    caps = Layer()
    mushrooms(caps, 9, 21, ["FX0", "FX0", "FX1"], 3, rng("cm1"))
    mushrooms(caps, 22, 9, ["FX0", "FX0", "FX1"], 2, rng("cm2"))
    caps.with_outline(None).paste_on(t)
    props.append(t)
    return props


# ===================================================================================== CRYPT_SANCTUM
def sanctum_floor(key: str, layout, threads: int, glow: int) -> np.ndarray:
    """Darker slabs overgrown by mycelium: soft violet-grey strands (never brighter than the telegraph colours)."""
    t = slab_floor(key, layout, ["N2", "N2", "ST0", "N2"], "N1", "auto", "N0")
    r = rng("sfloor", key)
    for _ in range(threads):
        x, y = int(r.integers(0, T)), int(r.integers(0, T))
        ang = r.uniform(0, 2 * math.pi)
        for i in range(int(r.integers(12, 26))):
            t[int(y) % T, int(x) % T] = P["N3"] if i % 7 else P["N4"]
            ang += r.uniform(-0.5, 0.5)
            x += math.cos(ang)
            y += math.sin(ang)
    for _ in range(glow):
        x, y = int(r.integers(2, 30)), int(r.integers(2, 30))
        t[y, x] = P["FX0"]
        t[y + 1, x] = P["N3"]
    return t


def build_sanctum(sheet: Sheet) -> None:
    floors = [sanctum_floor("s0", SLAB_LAYOUTS[0], 3, 1), sanctum_floor("s1", SLAB_LAYOUTS[1], 4, 2),
              sanctum_floor("s2", SLAB_LAYOUTS[2], 2, 1), sanctum_floor("s3", SLAB_LAYOUTS[3], 5, 2)]
    sheet.add_list("ground", floors)
    fbase = floors[0]
    decor = []
    for kind in ("knot", "bones", "caps", "spores"):
        r = rng("sdecor", kind)
        t = sanctum_floor("sd" + kind, SLAB_LAYOUTS[len(decor) % 4], 3, 0)
        lay = Layer()
        if kind == "knot":
            for k in range(6):
                a = k * math.pi / 3 + r.uniform(-0.3, 0.3)
                for i in range(3, 13):
                    lay.set(int(16 + math.cos(a) * i), int(16 + math.sin(a) * i * 0.8), P["N3"] if i > 7 else P["N4"])
            lay.fill(ellipse_mask(T, T, 16, 16, 4.5, 3.5), P["N4"])
            lay.fill(ellipse_mask(T, T, 15, 15, 2.5, 2), P["N5"])
            lay.set(14, 14, P["N6"])
            lay.set(17, 17, P["FX0"])
            lay.set(14, 17, P["FX1"])
            lay = lay.with_outline(P["N3"])
        elif kind == "bones":
            long_bone(lay, 6, 19, 17, 15)
            skull(lay, 16, 9)
            for i in range(16):
                lay.set(4 + i, 13 + (i // 4), P["N4"])
            lay = lay.with_outline(P["N1"])
        elif kind == "caps":
            mushrooms(lay, 12, 12, ["FX0", "FX0", "FX1"], 4, r)
            mushrooms(lay, 21, 22, ["VI1", "VI1", "VI2"], 3, r)
            lay = lay.with_outline(None)
        else:
            for _ in range(14):
                x, y = int(r.integers(3, 29)), int(r.integers(3, 29))
                lay.set(x, y, P["FX0"] if r.random() < 0.4 else P["N5"])
            glow = ellipse_mask(T, T, 16, 16, 10, 8) & (bayer() < 0.1)
            t[glow] = P["N3"]
        lay.shadow_on(t, 1, 1)
        lay.paste_on(t)
        decor.append(t)
    sheet.add_list("ground_decor", decor)

    top = crypt_top()
    style = WallStyle("sanctum", top, fbase, ["N1", "N3", "N4"],
                      lambda v: crypt_face(v, threads=True), R=12.0, noise_amp=0.0, fy=FACE_Y, threads=True)
    sheet.add_nine("wall", wall_pieces(style), {"b": [wall_pieces(style, 0 + 10)["b"], wall_pieces(style, 1)["b"]]})
    sheet.add_list("prop_obstacle", [pillar(sanctum_floor("sp0", SLAB_LAYOUTS[0], 2, 0), True, "s0"),
                                     pillar(sanctum_floor("sp1", SLAB_LAYOUTS[3], 2, 0), True, "s1")])


# =============================================================================================== main
BIOMES = {
    "village": (build_village, {"house": ["house_door"], "house_door": ["house"], "water": ["bridge"],
                                "path": ["bridge"]}),
    "forest": (build_forest, {"water": ["bridge"], "path": ["bridge"]}),
    "crypt": (build_crypt, {}),
    "crypt_sanctum": (build_sanctum, {}),
}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("biomes", nargs="*", default=list(BIOMES))
    ap.add_argument("--preview", action="store_true")
    args = ap.parse_args(argv)
    for b in args.biomes:
        fn, connects = BIOMES[b]
        sheet = Sheet(b)
        fn(sheet)
        sheet.save(args.preview, connects)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
