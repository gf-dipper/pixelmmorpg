#!/usr/bin/env python3
"""TASK-M1-A4 scale study for the CD: character <-> environment proportions, 4 variants x 2 scenes.

  A - current M1 assets (the real tilesets, props and sprites, placed on a tile map exactly like the game)
  B - environment enlarged, character stays (64x64 canvas, 49 px figure): trees ~2x3 tiles, door ~1.5 tiles, ...
  C - strong oversizing ("fairy-tale, monumental"): trees ~3x4 tiles, bigger houses
  D - smaller character (hand-redrawn ~40 px player, art/source/scale_study/player_small_parts.txt) + moderate
      environment enlargement

Same composition in every variant (anchors = foot points / wall base lines), 640x360 internal resolution.
Ground = the real M1 ground/path tiles (9-slice rule of ART_BIBLE 7.1). B/C/D props are parametric sketches from
tools/art/scale_study_lib.py (base palette, binary alpha, 1 px sel-out) - the SIZE is exact, the finish is sketch level.

Outputs (nothing in game/assets is touched):
  art/source/scale_study/<V>/*.png                  study props per variant (+ player_small.png)
  art/review/scale_study_<V>_<village|forest>.png   1x (640x360)    + *_2x.png (1280x720)
  art/review/scale_study.png                        summary sheet (all variants, 2x crops, size line-ups, labels)
Usage: python3 tools/art/scale_study_build.py
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
import scale_study_lib as L  # noqa: E402
from build_environment_review import Tileset, tile_hash  # noqa: E402
from envlib import PAL, ROOT, T, Layer, bayer, darker, ellipse_mask, load_palette, nine_key, resolve_key  # noqa: E402

P = PAL
SRC = ROOT / "art/source/scale_study"
REV = ROOT / "art/review"
SW, SH = 640, 360
CH = ROOT / "game/assets/characters"
FOL = ["FO0", "FO1", "FO2", "FO3"]
FOL_V = ["FO0", "FO1", "FO2", "FO3", "FO4"]

# ------------------------------------------------------------------------------------------- maps
VILLAGE_GROUND = [
    "..,...........,.....",
    "...........,........",
    ".......,......,.....",
    ".................,..",
    "..........======....",
    "..........======...,",
    "...=......======....",
    "====================",
    "====================",
    "..,.........===.....",
    ".........,..===.....",
    "............===.....",
]
FOREST_GROUND = [
    "....................",
    "....................",
    "....,.....,.........",
    "...,.........,......",
    "...,..............,.",
    "........,...........",
    "====================",
    "====================",
    "..,......,..........",
    "...........,........",
    "......,.............",
    "....................",
]


def overlay(rows: list[str], cells: dict[tuple[int, int], str]) -> list[str]:
    g = [list(r) for r in rows]
    for (x, y), ch in cells.items():
        g[y][x] = ch
    return ["".join(r) for r in g]


def village_map_a() -> list[str]:
    c = {}
    for y in (3, 4):
        for x in range(1, 7):
            c[(x, y)] = "H"
    for x, ch in zip(range(1, 7), "HHDHHH"):
        c[(x, 5)] = ch
    c.update({(7, 5): "0", (8, 5): "3", (17, 5): "3", (0, 6): "1", (9, 9): "4",
              (18, 0): "T", (19, 1): "T", (0, 10): "T", (17, 10): "T"})
    return overlay(VILLAGE_GROUND, c)


def forest_map_a() -> list[str]:
    rows = ["TTTTTTTTTTTTTTTTTTTT", "TTTTTTTTTTTTTTTTTTTT", "TTTT.TTTTTT.TTTTTTTT", ".TT...T..T....TT.T.."]
    m = rows + FOREST_GROUND[4:]
    c = {(17, 9): "T", (2, 9): "0", (16, 4): "2"}
    for x in (0, 1, 17, 18, 19):
        c[(x, 10)] = "T"
    for x in (0, 1, 2, 17, 18, 19):
        c[(x, 11)] = "T"
    return overlay(m, c)


GLYPH = {".": "ground", ",": "ground_decor", "=": "path", "T": "tree", "H": "house", "D": "house_door"}


def render_tiles(biome: str, rows: list[str]) -> np.ndarray:
    """Real M1 tiles with the reference placement rule (build_environment_review.py). Digits = prop_obstacle[n]."""
    ts = Tileset(biome)
    h, w = len(rows), len(rows[0])
    img = Image.new("RGBA", (w * T, h * T))
    names = [[GLYPH.get(ch, "prop_obstacle") for ch in row] for row in rows]
    for y in range(h):
        for x in range(w):
            ch, name = rows[y][x], names[y][x]
            spec = ts.tiles[name]
            if ch.isdigit():
                cell = spec[int(ch)]
            elif isinstance(spec, list):
                cell = spec[tile_hash(x, y) % len(spec)]
            else:
                fam = {name, *ts.connects.get(name, [])}

                def same(dx: int, dy: int) -> bool:
                    nx, ny = x + dx, y + dy
                    return not (0 <= nx < w and 0 <= ny < h) or names[ny][nx] in fam

                key = resolve_key(spec, nine_key({"N": same(0, -1), "S": same(0, 1), "W": same(-1, 0), "E": same(1, 0),
                                                  "NW": same(-1, -1), "NE": same(1, -1), "SW": same(-1, 1),
                                                  "SE": same(1, 1)}))
                opts = ts.variants.get(name, {}).get(key, [spec[key]])
                cell = opts[tile_hash(x, y, 7) % len(opts)]
            img.paste(ts.crop(cell), (x * T, y * T))
    return np.array(img.convert("RGB"))


def tile_crop(biome: str, name: str, idx: int | str = 0) -> np.ndarray:
    ts = Tileset(biome)
    spec = ts.tiles[name]
    cell = spec[idx] if isinstance(spec, list) else spec[idx]
    return np.array(ts.crop(cell))


# ------------------------------------------------------------------------------------- characters
def frame(path: Path, size: int = 64) -> np.ndarray:
    return np.array(Image.open(path).convert("RGBA"))[0:size, 0:size]


def char_prop(name: str, rgba: np.ndarray, rx: float = 9.0) -> L.Prop:
    return L.Prop(name, rgba, (32, 60), [("ellipse", 0, 1, rx, 3.2)])


def small_figures() -> dict[str, np.ndarray]:
    src = SRC / "player_small_parts.txt"
    order = ["legs", "body", "sword", "arm_l", "arm_r"]
    player = L.build_figure(src, order)
    # colour-swap NPC sketches (variant D only): Halvard (white hair, green robe, staff), Edra (auburn, ochre)
    halv = L.build_figure(src, ["legs", "body", "arm_l", "arm_r"],
                          recolor={"N": "N3", "n": "N4", "b": "N5", "h": "N6", "H": "N7",
                                   "D": "FO0", "d": "FO1", "r": "FO2", "R": "FO3"})
    staff = Layer(64, 64)
    for y in range(23, 59):
        staff.set(23, y, P["WD2"])
        staff.set(24, y, P["WD1"])
    for (x, y, c) in ((22, 22, "GD2"), (23, 21, "GD3"), (24, 22, "GD1"), (23, 22, "GD4"), (23, 23, "GD2")):
        staff.set(x, y, P[c])
    staff = staff.with_outline(P["WD0"])
    beard = Layer(64, 64)   # white beard over the chin and the collar
    for y, x0, x1 in ((28, 29, 34), (29, 29, 34), (30, 29, 34), (31, 30, 33), (32, 30, 33), (33, 31, 32)):
        for x in range(x0, x1 + 1):
            beard.set(x, y, P["N6"] if x < 32 else P["N5"])
    beard.set(31, 29, P["SK2"])
    beard.set(32, 29, P["SK2"])
    staff = beard.with_outline(P["N3"]).over(staff)
    hl = Layer(64, 64)
    hl.col[:] = halv[..., :3]
    hl.on[:] = halv[..., 3] > 0
    halv = staff.over(hl).to_rgba()
    edra = L.build_figure(src, ["legs", "body", "arm_l", "arm_r"],
                          recolor={"N": "HW0", "n": "HW1", "b": "HW2", "h": "HW3", "H": "HW4",
                                   "D": "GD0", "d": "GD1", "r": "GD2", "R": "GD3",
                                   "O": "GD0", "o": "GD1", "P": "GD2", "p": "GD3"})
    return {"player": player, "halvard": halv, "edra": edra}


# ---------------------------------------------------------------------------------------- variants
VARIANTS = {
    "B": dict(title="B - Környezet felnagyítva, a karakter marad (64x64 vászon, 49 px)",
              trees_v=[(64, 96, 0.78), (64, 88, 0.76)], trees_f=[(64, 96, 0.78), (64, 88, 0.76), (64, 80, 0.76)],
              pine=(48, 96, 4), house=(224, 64, 76), door=(30, 50), window=(14, 16), lamp=56, barrel=(26, 32),
              crates=(30, 40), market=(40, 24), shrine=1.5, boulder=(40, 28)),
    "C": dict(title="C - Erős túlméretezés: mesés, monumentális (karakter 49 px)",
              trees_v=[(96, 128, 0.78), (96, 120, 0.76)], trees_f=[(96, 128, 0.78), (96, 120, 0.76), (80, 112, 0.76)],
              pine=(64, 128, 5), house=(256, 88, 100), door=(36, 62), window=(16, 20), lamp=72, barrel=(32, 40),
              crates=(38, 52), market=(48, 30), shrine=2.0, boulder=(52, 36)),
    "D": dict(title="D - Kisebb karakter (kézzel újrarajzolva, 40 px) + mérsékelt környezet-nagyítás",
              trees_v=[(64, 80, 0.76), (48, 72, 0.76)], trees_f=[(64, 80, 0.76), (48, 72, 0.76), (64, 76, 0.74)],
              pine=(48, 80, 4), house=(192, 56, 64), door=(24, 42), window=(12, 14), lamp=46, barrel=(22, 28),
              crates=(26, 34), market=(34, 20), shrine=1.25, boulder=(34, 24)),
}


def build_variant_props(v: str) -> dict:
    cfg = VARIANTS[v]
    d = {}
    d["trees_v"] = [L.broadleaf(f"{v}v{i}", w, h, FOL_V, cf, sparkle="FO5") for i, (w, h, cf) in enumerate(cfg["trees_v"])]
    d["trees_f"] = [L.broadleaf(f"{v}f{i}", w, h, FOL, cf) for i, (w, h, cf) in enumerate(cfg["trees_f"])]
    pw, ph, tiers = cfg["pine"]
    d["pine"] = L.pine(f"{v}p", pw, ph, FOL, tiers)
    ww, wh, rh = cfg["house"]
    d["house"] = L.house(v, ww, wh, rh, cfg["door"], 80, cfg["window"], chimney=True)
    dw, dh = cfg["door"]
    dl = L.door_layer(L.up16(dw + 4), L.up16(dh + 4), 2, L.up16(dh + 4) - dh - 1, dw, dh)
    d["door"] = L.Prop(f"door_{dw}x{dh}", dl.to_rgba(), (L.up16(dw + 4) // 2, L.up16(dh + 4) - 2))
    d["lamp"] = L.lamp_post(cfg["lamp"])
    d["barrel"] = L.barrel(*cfg["barrel"])
    d["crates"] = L.crate_stack(*cfg["crates"])
    d["market"] = L.market_crate(*cfg["market"])
    d["shrine"] = L.shrine(cfg["shrine"])
    d["boulder"] = L.boulder(*cfg["boulder"], key=v)
    out = SRC / v
    out.mkdir(parents=True, exist_ok=True)
    for k, val in d.items():
        for i, p in enumerate(val if isinstance(val, list) else [val]):
            Image.fromarray(p.rgba, "RGBA").save(out / f"{p.name}.png", optimize=True)
    return d


def characters(v: str, small: dict[str, np.ndarray]) -> dict[str, L.Prop]:
    if v == "D":
        return {"player": char_prop("player_small", small["player"], 7.5),
                "halvard": char_prop("halvard_small", small["halvard"], 7.5),
                "edra": char_prop("edra_small", small["edra"], 7.5),
                "spore": char_prop("sporeling", frame(CH / "sporeling/sporeling_idle.png"), 9.0)}
    return {"player": char_prop("player", frame(CH / "player/player_idle.png")),
            "halvard": char_prop("halvard", frame(CH / "npc_elder_halvard/npc_elder_halvard_idle.png")),
            "edra": char_prop("edra", frame(CH / "npc_keeper_edra/npc_keeper_edra_idle.png")),
            "spore": char_prop("sporeling", frame(CH / "sporeling/sporeling_idle.png"))}


# ------------------------------------------------------------------------------------------ compose
def shade_ellipse(ground: np.ndarray, cx: float, cy: float, rx: float, ry: float) -> None:
    h, w = ground.shape[:2]
    core = ellipse_mask(w, h, cx, cy, rx, ry)
    rim = ellipse_mask(w, h, cx, cy, rx + 2, ry + 1.2) & ~core & (bayer(h, w) < 0.5)
    for y, x in zip(*np.nonzero(core | rim)):
        ground[y, x] = darker(tuple(int(c) for c in ground[y, x]))


def compose(ground: np.ndarray, placed: list[tuple[L.Prop, int, int]]) -> np.ndarray:
    """placed: (prop, foot_x, foot_y). Shadows first, then the sprites y-sorted by their foot line."""
    img = ground.copy()
    h, w = img.shape[:2]
    for prop, fx, fy in placed:
        for sh in prop.shadows:
            if sh[0] == "ellipse":
                shade_ellipse(img, fx + sh[1], fy + sh[2], sh[3], sh[4])
            else:
                a = prop.rgba[..., 3] > 0
                ox, oy = fx - prop.pivot[0] + sh[1], fy - prop.pivot[1] + sh[2]
                ys, xs = np.nonzero(a)
                m = np.zeros((h, w), dtype=bool)
                ty, tx = ys + oy, xs + ox
                ok = (ty >= 0) & (ty < h) & (tx >= 0) & (tx < w)
                m[ty[ok], tx[ok]] = True
                for y, x in zip(*np.nonzero(m)):
                    img[y, x] = darker(tuple(int(c) for c in img[y, x]))
    out = Image.fromarray(img).convert("RGBA")
    for prop, fx, fy in sorted(placed, key=lambda p: p[2]):
        im = Image.fromarray(prop.rgba, "RGBA")
        x0, y0 = fx - prop.pivot[0], fy - prop.pivot[1]
        layer = Image.new("RGBA", out.size, (0, 0, 0, 0))
        layer.paste(im, (x0, y0))
        out.alpha_composite(layer)
    return np.array(out.convert("RGB"))


def village_scene(v: str, props: dict | None, chars: dict[str, L.Prop]) -> np.ndarray:
    if v == "A":
        ground = render_tiles("village", village_map_a())
        shr = np.array(Image.open(ROOT / "game/assets/props/respawn_shrine/respawn_shrine.png").convert("RGBA"))
        shrine = L.Prop("shrine", shr, (32, 58), [])
        placed = [(shrine, 416, 218)]
        edra_x = 416 + 28 + 18
    else:
        ground = render_tiles("village", VILLAGE_GROUND)
        hs = props["house"]
        wall_w = VARIANTS[v]["house"][0]
        wall_r = 32 + wall_w
        placed = [(hs, 32 + wall_w // 2, 192), (props["barrel"], wall_r + 16, 190), (props["lamp"], wall_r + 48, 188),
                  (props["lamp"], 560, 188), (props["shrine"], 416, 218), (props["crates"], 18, 222),
                  (props["market"], 304, 316),
                  (props["trees_v"][0], 596, 100), (props["trees_v"][1], 636, 136), (props["trees_v"][0], 20, 352),
                  (props["trees_v"][1], 560, 352)]
        edra_x = 416 + props["shrine"].size[0] // 2 + 18
    placed += [(chars["edra"], edra_x, 220), (chars["halvard"], 236, 318), (chars["player"], 352, 282)]
    return compose(ground, placed)[:SH]


def forest_trees(props: dict) -> list[tuple[L.Prop, int, int]]:
    kinds = props["trees_f"] + [props["pine"]]
    W = max(p.size[0] for p in kinds)
    Hm = max(p.size[1] for p in kinds)
    out = []
    r = np.random.default_rng(7)
    y = 124
    row = 0
    while y > -Hm // 3:
        x = -W // 3 + (W * 0.12 if row % 2 else 0)
        while x < SW + W // 2:
            k = kinds[int(r.integers(0, len(kinds)))]
            out.append((k, int(x + r.integers(-4, 5)), int(y + r.integers(-6, 7))))
            x += W * 0.66
        y -= int(Hm * 0.34)
        row += 1
    for (x, y, i) in ((24, 362, 0), (84, 392, 1), (-12, 330, 3), (548, 318, 2), (612, 372, 0), (660, 340, 1)):
        out.append((kinds[i % len(kinds)], x, y))
    return out


def forest_scene(v: str, props: dict | None, chars: dict[str, L.Prop]) -> np.ndarray:
    if v == "A":
        ground = render_tiles("forest", forest_map_a())
        placed = []
    else:
        ground = render_tiles("forest", FOREST_GROUND)
        placed = forest_trees(props) + [(props["boulder"], 150, 300)]
    placed += [(chars["player"], 208, 252), (chars["spore"], 368, 316), (chars["spore"], 464, 284)]
    return compose(ground, placed)[:SH]


# ---------------------------------------------------------------------------------------- metrics
def metrics(v: str, props: dict | None, chars: dict[str, L.Prop]) -> dict:
    meas = json.loads((SRC / "measurements_current.json").read_text(encoding="utf-8"))
    byname = {i["name"]: i for i in meas["items"]}
    if v == "A":
        return {"char": 49, "tree": "31 (1 tile)", "door": byname["house door (leaf + frame)"]["h"],
                "house": f"{byname['house, 3-row (roof 2 + wall 1)']['h']}-{byname['house, 4-row (roof 3 + wall 1)']['h']}"
                         " (fal 26)",
                "lamp": byname["lamp post"]["h"], "barrel": byname["barrel"]["h"],
                "shrine": byname["Everflame (respawn shrine)"]["h"]}
    cfg = VARIANTS[v]
    trees = props["trees_v"] + props["trees_f"] + [props["pine"]]
    hs = [t.size[1] for t in trees]
    return {"char": 40 if v == "D" else 49, "tree": f"{min(hs)}-{max(hs)}",
            "door": props["door"].size[1],
            "house": f"{props['house'].size[1]} (fal {cfg['house'][1]} + tető {cfg['house'][2]} + kémény)",
            "lamp": props["lamp"].size[1], "barrel": props["barrel"].size[1], "shrine": props["shrine"].size[1]}


def metric_line(m: dict) -> str:
    return (f"karakter {m['char']} px | fa {m['tree']} px | ajtó {m['door']} px | ház {m['house']} px | "
            f"lámpa {m['lamp']} px | hordó {m['barrel']} px | Örökmécses {m['shrine']} px")


# ---------------------------------------------------------------------------------------- lineup
def lineup(v: str, props: dict | None, chars: dict[str, L.Prop]) -> np.ndarray:
    """Every element standing on one baseline, over a 32 px grid (1x)."""
    if v == "A":
        items = [chars["player"], chars["halvard"], chars["spore"]]
        tiles = [tile_crop("village", "house_door", "b"), tile_crop("village", "prop_obstacle", 3),
                 tile_crop("village", "prop_obstacle", 0), tile_crop("village", "prop_obstacle", 1),
                 tile_crop("village", "tree", 0), tile_crop("forest", "tree", 2)]
        shr = np.array(Image.open(ROOT / "game/assets/props/respawn_shrine/respawn_shrine.png").convert("RGBA"))
    else:
        items = [chars["player"], chars["halvard"], chars["spore"], props["door"], props["lamp"], props["barrel"],
                 props["crates"], props["trees_v"][0], props["trees_f"][1], props["pine"], props["shrine"]]
        tiles = []
    tallest = max([p.size[1] for p in items] + [64])
    H = int(np.ceil((tallest + 22) / T)) * T + 8
    base = H - 10
    W = 1000
    img = Image.new("RGBA", (W, H), (58, 56, 72, 255))
    d = ImageDraw.Draw(img)
    for gx in range(0, W, T):
        d.line([(gx, 0), (gx, H)], fill=(70, 68, 86, 255))
    for gy in range(base, -1, -T):
        d.line([(0, gy), (W, gy)], fill=(70, 68, 86, 255))
    d.line([(0, base), (W, base)], fill=(150, 146, 170, 255))
    x = 8
    for p in items:
        a = p.rgba[..., 3] > 0
        xs = np.nonzero(a.any(axis=0))[0]
        x0 = x - xs.min()
        img.alpha_composite(Image.fromarray(p.rgba, "RGBA"), (int(x0), base - p.pivot[1]))
        x += xs.max() - xs.min() + 10
    if v == "A":
        for t in tiles:   # tile objects: the tile's bottom edge on the baseline
            img.paste(Image.fromarray(t), (x, base - T + 3))
            x += T + 10
        img.alpha_composite(Image.fromarray(shr, "RGBA"), (x, base - 58))
    if v == "A":
        x += 64
    return np.array(img.convert("RGB"))[:, :min(W, x + 8)]


# ------------------------------------------------------------------------------------------- sheet
def font(size: int, bold: bool = False) -> ImageFont.ImageFont:
    name = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    for p in (Path("/usr/share/fonts/truetype/dejavu") / name,):
        if p.exists():
            return ImageFont.truetype(str(p), size)
    return ImageFont.load_default(size=size)


def check_palette(arr: np.ndarray, what: str) -> None:
    pal = load_palette()
    flat = arr.reshape(-1, arr.shape[-1])
    if arr.shape[-1] == 4:
        flat = flat[flat[:, 3] > 0]
    cols = {tuple(int(c) for c in px) for px in np.unique(flat[:, :3], axis=0)}
    bad = cols - pal
    assert not bad, f"{what}: off-palette colours {sorted(bad)[:5]}"
    if arr.shape[-1] == 4:
        assert set(np.unique(arr[..., 3])) <= {0, 255}, f"{what}: non-binary alpha"


def main() -> int:
    REV.mkdir(parents=True, exist_ok=True)
    small = small_figures()
    SRC.mkdir(parents=True, exist_ok=True)
    for k, a in small.items():
        check_palette(a, k)
        Image.fromarray(a, "RGBA").save(SRC / f"{k}_small.png", optimize=True)
    results = {}
    for v in ("A", "B", "C", "D"):
        props = None if v == "A" else build_variant_props(v)
        if props:
            for k, val in props.items():
                for p in (val if isinstance(val, list) else [val]):
                    check_palette(p.rgba, p.name)
        chars = characters(v, small)
        vil, fo = village_scene(v, props, chars), forest_scene(v, props, chars)
        for scene, arr in (("village", vil), ("forest", fo)):
            check_palette(arr, f"{v}_{scene}")
            im = Image.fromarray(arr)
            im.save(REV / f"scale_study_{v}_{scene}.png", optimize=True)
            im.resize((SW * 2, SH * 2), Image.Resampling.NEAREST).save(REV / f"scale_study_{v}_{scene}_2x.png", optimize=True)
        results[v] = (vil, fo, metrics(v, props, chars), lineup(v, props, chars))
        print(v, metric_line(results[v][2]))

    titles = {"A": "A - Jelenlegi M1 (referencia: a valódi tilesetek, propok és sprite-ok)", **{k: c["title"] for k, c in VARIANTS.items()}}
    pad, gap = 28, 16
    f_h, f_t, f_m, f_s = font(34, True), font(24, True), font(19), font(17)
    head_h, lab_h = 120, 64
    row_h = lab_h + SH + 28
    Wd = pad * 2 + SW * 3 + gap * 2
    Ht = head_h + 4 * row_h + 50 + sum(r[3].shape[0] * 2 + 24 for r in results.values()) + 60
    sheet = Image.new("RGB", (Wd, Ht), (34, 32, 44))
    d = ImageDraw.Draw(sheet)
    d.text((pad, 20), "Méretarány-tanulmány (TASK-M1-A4): karakter <-> környezet, 640x360 belső felbontás",
           fill=(236, 232, 244), font=f_h)
    d.text((pad, 70), "Oszlopok: Lámpásvölgy főtér 1x | Suttogó Rengeteg erdőszél 1x | 2x kivágás (a rózsaszín keret "
           "helye, ahogy 1280x720-on látszik). Tile = 32 px, D-006 marad.", fill=(170, 166, 190), font=f_m)
    y = head_h
    for v in ("A", "B", "C", "D"):
        vil, fo, m, _ = results[v]
        d.text((pad, y), titles[v], fill=(255, 214, 120) if v != "A" else (236, 232, 244), font=f_t)
        d.text((pad, y + 32), metric_line(m), fill=(200, 196, 220), font=f_m)
        sheet.paste(Image.fromarray(vil), (pad, y + lab_h))
        sheet.paste(Image.fromarray(fo), (pad + SW + gap, y + lab_h))
        cx0, cy0 = 90, 120
        crop = Image.fromarray(vil).crop((cx0, cy0, cx0 + 320, cy0 + 180)).resize((SW, SH), Image.Resampling.NEAREST)
        sheet.paste(crop, (pad + 2 * (SW + gap), y + lab_h))
        d.rectangle((pad + cx0, y + lab_h + cy0, pad + cx0 + 320, y + lab_h + cy0 + 180), outline=(255, 158, 199))
        y += row_h
    y += 10
    d.text((pad, y), "Méretsor (2x): minden elem egy talpvonalon, 32 px-es rács. Sorrend: játékos, Halvard, spórás, ajtó, "
           "lámpa, hordó, láda(k), fa, fa, fenyő, Örökmécses (A: a valódi 32x32-es tile-ok).", fill=(236, 232, 244), font=f_m)
    y += 40
    for v in ("A", "B", "C", "D"):
        lu = Image.fromarray(results[v][3])
        d.text((pad, y), v, fill=(255, 214, 120), font=f_h)
        sheet.paste(lu.resize((lu.width * 2, lu.height * 2), Image.Resampling.NEAREST), (pad + 50, y))
        y += lu.height * 2 + 24
    d.text((pad, y), "Vázlatminőségű tanulmány-assetek (art/source/scale_study/), a méretek pontosak. Fény balról-felülről, "
           "alappaletta, bináris alfa. D: az NPC-k a kicsi játékos átszínezett vázlatai; a spórás változatlan (28 px).",
           fill=(170, 166, 190), font=f_s)
    sheet.save(REV / "scale_study.png", optimize=True)
    print((REV / "scale_study.png").relative_to(ROOT))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
