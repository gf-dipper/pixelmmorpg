#!/usr/bin/env python3
"""Shared helpers for the environment art pipeline (tilesets, props, environment review).

* PAL: the approved base palette (art/palettes/studio_base.hex) by ramp name, e.g. PAL["FO2"].
* Deterministic noise / dither helpers on 32x32 numpy RGB tiles.
* 9-slice neighbour-key logic (docs/ART_BIBLE.md 7.1) - used by the generator *and* by the review mock, so the
  mock validates the exact placement rule the Lead Programmer implements.

Everything is deterministic: seeds come from crc32 of a text key, never from the clock.
"""
from __future__ import annotations

import math
import zlib
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
T = 32  # tile size (ART_BIBLE 2)

# ------------------------------------------------------------------------------------------- palette
_RAMPS = {
    "N": "0d0b14 1c1826 2e2a3d 4a4560 6e6a85 9d99b0 cfcbdc f4f1f8",
    "SK": "3b2128 6b3a3a a35d4f d68f72 f0b896 fde0c8",
    "HW": "2a1a1f 55302a 8a5233 c4843f e8bd62",
    "HC": "1f1d45 35408a 4f74c4 7fb0e8 b9dcf7",
    "ST": "232633 3e4458 66708a 9aa6bd d3dbe8",
    "GD": "3d2614 7a4f1c b88a2e e6c25a fff0a8",
    "FO": "0f2419 1d4027 2f6633 4f8f3c 80b84a bfe07a",
    "EA": "2b1d17 4d3324 75523a a07a55 c9a77c",
    "SN": "1e2226 383e44 5b636a 848d93 b3bbbe",
    "WD": "2a170f 4f2c19 7a4625 a86a3a",
    "WA": "0c1c3a 14386b 1f61a3 3a93d1 78c6ee c4ecfa",
    "RD": "3a0f1d 70182b b0283a e0513e",
    "VI": "2d1640 53296e 8545a3",
    "FX": "3fd1c4 a8fff2 ff9ec7 ffffff",
}


def _rgb(h: str) -> tuple[int, int, int]:
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)


PAL: dict[str, tuple[int, int, int]] = {}
RAMP_OF: dict[tuple[int, int, int], list[tuple[int, int, int]]] = {}
for _name, _hexes in _RAMPS.items():
    _cols = [_rgb(h) for h in _hexes.split()]
    for _i, _c in enumerate(_cols):
        PAL[f"{_name}{_i}"] = _c
        RAMP_OF.setdefault(_c, _cols)


def load_palette(path: Path | None = None) -> set[tuple[int, int, int]]:
    path = path or ROOT / "art/palettes/studio_base.hex"
    cols = set()
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.split("#", 1)[0].strip()
        if line:
            cols.add(_rgb(line))
    return cols


assert set(PAL.values()) <= load_palette(), "envlib palette drifted from studio_base.hex"


def darker(c: tuple[int, int, int], steps: int = 1) -> tuple[int, int, int]:
    """One step darker inside the colour's ramp (cool shadows: the ramps already shift to blue/violet)."""
    ramp = RAMP_OF[tuple(c)]
    return ramp[max(0, ramp.index(tuple(c)) - steps)]


def lighter(c: tuple[int, int, int], steps: int = 1) -> tuple[int, int, int]:
    ramp = RAMP_OF[tuple(c)]
    return ramp[min(len(ramp) - 1, ramp.index(tuple(c)) + steps)]


# ------------------------------------------------------------------------------------------- random
def rng(*key: object) -> np.random.Generator:
    return np.random.default_rng(zlib.crc32("/".join(map(str, key)).encode("utf-8")))


BAYER4 = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + 0.5) / 16.0


def bayer(h: int = T, w: int = T) -> np.ndarray:
    return np.tile(BAYER4, (h // 4 + 1, w // 4 + 1))[:h, :w]


def blob_field(r: np.random.Generator, smooth: int = 2, size: int = T) -> np.ndarray:
    """Periodic (wrap-around) smoothed noise, rank-normalised to 0..1 (so thresholds are area fractions)."""
    f = r.random((size, size))
    for _ in range(smooth):
        f = (f + np.roll(f, 1, 0) + np.roll(f, -1, 0) + np.roll(f, 1, 1) + np.roll(f, -1, 1)) / 5.0
    ranks = f.ravel().argsort().argsort().reshape(f.shape)
    return ranks / (f.size - 1)


def lowfreq_field(r: np.random.Generator, cells: int = 4, size: int = T) -> np.ndarray:
    """Periodic low-frequency noise (bilinear upsample of a cells x cells grid), 0..1, wraps seamlessly."""
    g = r.random((cells, cells))
    step = size / cells
    yy, xx = np.mgrid[0:size, 0:size]
    fx, fy = (xx + 0.5) / step - 0.5, (yy + 0.5) / step - 0.5
    x0, y0 = np.floor(fx).astype(int), np.floor(fy).astype(int)
    tx, ty = fx - x0, fy - y0
    tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
    a = g[y0 % cells, x0 % cells]
    b = g[y0 % cells, (x0 + 1) % cells]
    c = g[(y0 + 1) % cells, x0 % cells]
    d = g[(y0 + 1) % cells, (x0 + 1) % cells]
    return (a * (1 - tx) + b * tx) * (1 - ty) + (c * (1 - tx) + d * tx) * ty


def edge_noise(r: np.random.Generator, amp: float) -> np.ndarray:
    """Smooth 1-D offsets along a tile edge, ~0 at both tile ends (so any two pieces join seamlessly)."""
    x = np.arange(T) + 0.5
    out = np.zeros(T)
    for k in (1, 2, 3, 5):
        out += r.uniform(-1, 1) * amp / k ** 0.6 * np.sin(math.pi * k * x / T)
    return out


# ---------------------------------------------------------------------------------------- tile ops
def new_tile(colour: tuple[int, int, int], h: int = T, w: int = T) -> np.ndarray:
    t = np.zeros((h, w, 3), dtype=np.uint8)
    t[:, :] = colour
    return t


def put(tile: np.ndarray, mask: np.ndarray, colour: tuple[int, int, int]) -> None:
    tile[mask] = colour


def shade_map(tile: np.ndarray, mask: np.ndarray, steps: int = 1) -> None:
    """Darken the pixels under mask by `steps` inside their own ramp (palette-safe shadow)."""
    ys, xs = np.nonzero(mask)
    for y, x in zip(ys, xs):
        tile[y, x] = darker(tuple(int(v) for v in tile[y, x]), steps)


def light_map(tile: np.ndarray, mask: np.ndarray, steps: int = 1) -> None:
    ys, xs = np.nonzero(mask)
    for y, x in zip(ys, xs):
        tile[y, x] = lighter(tuple(int(v) for v in tile[y, x]), steps)


def grid() -> tuple[np.ndarray, np.ndarray]:
    yy, xx = np.mgrid[0:T, 0:T]
    return yy, xx


# ------------------------------------------------------------------------------- sprite (RGBA) ops
class Layer:
    """A small RGBA drawing layer (colour array + boolean coverage) with sel-out outlining."""

    def __init__(self, w: int = T, h: int = T) -> None:
        self.col = np.zeros((h, w, 3), dtype=np.uint8)
        self.on = np.zeros((h, w), dtype=bool)
        self.w, self.h = w, h

    def set(self, x: int, y: int, c: tuple[int, int, int]) -> None:
        if 0 <= x < self.w and 0 <= y < self.h:
            self.col[y, x] = c
            self.on[y, x] = True

    def fill(self, mask: np.ndarray, c: tuple[int, int, int]) -> None:
        self.col[mask] = c
        self.on |= mask

    def outline(self, colour: tuple[int, int, int] | None = None, diag: bool = False) -> "Layer":
        """Return a new layer: 1 px outline outside the coverage. colour=None -> darkest of the touching ramp."""
        out = Layer(self.w, self.h)
        on = self.on
        shifts = [(0, 1), (0, -1), (1, 0), (-1, 0)] + ([(1, 1), (1, -1), (-1, 1), (-1, -1)] if diag else [])
        for dy, dx in shifts:
            src = np.zeros_like(on)
            ys = slice(max(0, -dy), self.h - max(0, dy))
            yd = slice(max(0, dy), self.h - max(0, -dy))
            xs = slice(max(0, -dx), self.w - max(0, dx))
            xd = slice(max(0, dx), self.w - max(0, -dx))
            src[yd, xd] = on[ys, xs]
            new = src & ~on & ~out.on
            if not new.any():
                continue
            ys_, xs_ = np.nonzero(new)
            for y, x in zip(ys_, xs_):
                if colour is not None:
                    c = colour
                else:
                    c0 = tuple(int(v) for v in self.col[y - dy, x - dx])
                    c = RAMP_OF[c0][0]
                out.set(x, y, c)
        return out

    def over(self, other: "Layer") -> "Layer":
        """self composited over other (returns new)."""
        res = Layer(self.w, self.h)
        res.col[:] = other.col
        res.on[:] = other.on
        res.col[self.on] = self.col[self.on]
        res.on |= self.on
        return res

    def with_outline(self, colour: tuple[int, int, int] | None = None) -> "Layer":
        return self.over(self.outline(colour))

    def paste_on(self, tile: np.ndarray, ox: int = 0, oy: int = 0) -> None:
        h, w = tile.shape[:2]
        ys, xs = np.nonzero(self.on)
        for y, x in zip(ys, xs):
            ty, tx = y + oy, x + ox
            if 0 <= ty < h and 0 <= tx < w:
                tile[ty, tx] = self.col[y, x]

    def shadow_on(self, tile: np.ndarray, dx: int = 2, dy: int = 2, steps: int = 1, ox: int = 0, oy: int = 0) -> None:
        """Cast the layer's silhouette as a ground shadow (light from the upper left -> shadow to the lower right)."""
        h, w = tile.shape[:2]
        ys, xs = np.nonzero(self.on)
        mask = np.zeros((h, w), dtype=bool)
        for y, x in zip(ys, xs):
            ty, tx = y + oy + dy, x + ox + dx
            if 0 <= ty < h and 0 <= tx < w:
                mask[ty, tx] = True
        shade_map(tile, mask, steps)

    def to_rgba(self) -> np.ndarray:
        a = np.zeros((self.h, self.w, 4), dtype=np.uint8)
        a[..., :3] = self.col
        a[..., 3] = np.where(self.on, 255, 0)
        return a


def ellipse_mask(w: int, h: int, cx: float, cy: float, rx: float, ry: float) -> np.ndarray:
    yy, xx = np.mgrid[0:h, 0:w]
    return ((xx + 0.5 - cx) / rx) ** 2 + ((yy + 0.5 - cy) / ry) ** 2 <= 1.0


def rect_mask(w: int, h: int, x0: int, y0: int, x1: int, y1: int) -> np.ndarray:
    """Inclusive rectangle."""
    m = np.zeros((h, w), dtype=bool)
    m[max(0, y0):max(0, y1 + 1), max(0, x0):max(0, x1 + 1)] = True
    return m


def sphere_shade(w: int, h: int, cx: float, cy: float, r: float, ramp: list[tuple[int, int, int]],
                 dither: np.ndarray | None = None, bias: float = 0.0) -> tuple[np.ndarray, np.ndarray]:
    """Lit sphere (light from the upper left, slightly from the front). Returns (mask, rgb array)."""
    yy, xx = np.mgrid[0:h, 0:w]
    dx = (xx + 0.5 - cx) / r
    dy = (yy + 0.5 - cy) / r
    d2 = dx * dx + dy * dy
    mask = d2 <= 1.0
    z = np.sqrt(np.clip(1.0 - d2, 0, 1))
    lx, ly, lz = -0.55, -0.65, 0.52
    lam = np.clip(dx * lx + dy * ly + z * lz, 0, 1) + bias
    n = len(ramp)
    dith = dither if dither is not None else bayer(h, w)
    level = np.clip(lam * (n - 0.01) + (dith - 0.5) * 0.9, 0, n - 1).astype(int)
    out = np.zeros((h, w, 3), dtype=np.uint8)
    for i, c in enumerate(ramp):
        out[level == i] = c
    return mask, out


# ------------------------------------------------------------------------------ 9-slice key logic
# Keys of a 9-slice object and the tile sides that are "open" (the neighbour there is NOT the same family).
KEY_OPEN: dict[str, str] = {
    "c": "", "t": "N", "b": "S", "l": "W", "r": "E",
    "tl": "NW", "tr": "NE", "bl": "SW", "br": "SE",
    # extension keys (docs/ART_BIBLE.md 7.1) - optional for the engine, fallback "c"
    "v": "EW", "h": "NS", "v_t": "NEW", "v_b": "SEW", "h_l": "NSW", "h_r": "NSE", "single": "NESW",
}
INNER_KEYS = {"in_tl": "NW", "in_tr": "NE", "in_bl": "SW", "in_br": "SE"}  # all 4 sides same, one diagonal open
STANDARD_KEYS = ["tl", "t", "tr", "l", "c", "r", "bl", "b", "br"]
EXTENSION_KEYS = ["v", "h", "v_t", "v_b", "h_l", "h_r", "single", "in_tl", "in_tr", "in_bl", "in_br"]
_OPEN_TO_KEY = {frozenset(v): k for k, v in KEY_OPEN.items()}


def nine_key(same: dict[str, bool]) -> str:
    """same: {"N","E","S","W","NW","NE","SW","SE"} -> neighbour is the same family (outside the map counts as same)."""
    opened = frozenset(s for s in "NESW" if not same[s])
    key = _OPEN_TO_KEY[opened]
    if key == "c":
        diag = [d for d in ("NW", "NE", "SW", "SE") if not same[d]]
        if len(diag) == 1:
            return {"NW": "in_tl", "NE": "in_tr", "SW": "in_bl", "SE": "in_br"}[diag[0]]
    return key


def resolve_key(obj: dict, key: str) -> str:
    """Contract fallback: a missing key -> "c"."""
    return key if key in obj else "c"
