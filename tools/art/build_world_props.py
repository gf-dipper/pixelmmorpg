#!/usr/bin/env python3
"""Build the B+ world props (GDD D-017, docs/specs/M1_SCALE_BPLUS.md 2, docs/ART_BIBLE.md 7.6).

For every <id> below: game/assets/props/<id>/<id>.json + PNG(s). Variants are separate PNGs of identical size;
animated props / state props are one horizontal strip (`frames` cells). Houses are built by build_houses.py.

The legacy M1 files respawn_shrine.png / respawn_shrine_anim.png (64x64) and victory_portal.png (64x32) are left
untouched (the current WorldProps code and its tests still load them); the B+ assets use new file names that are
listed in the JSON. They can be deleted once the prop system (LP-S) has switched over.

Base palette only, binary alpha, deterministic (byte-identical output).
Usage: python3 tools/art/build_world_props.py [--preview] [id ...]
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import proplib as L  # noqa: E402
from envlib import ROOT  # noqa: E402

OUT = ROOT / "game/assets/props"

OAK_LOBES = [
    (70, 76, [(0.5, 0.52, 0.5, 0.48)]),
    (66, 76, [(0.35, 0.58, 0.35, 0.42), (0.65, 0.47, 0.35, 0.47)]),
    (60, 66, [(0.5, 0.57, 0.5, 0.43), (0.5, 0.31, 0.33, 0.31)]),
]
PINES = [(3, 5, 62), (8, 4, 60), (14, 4, 56)]

# id -> spec. "make" returns a list of (rgba, pivot) - one per variant (or per frame when "frames" > 1).
CATALOGUE: dict[str, dict] = {
    "tree_oak": dict(make=lambda: [L.oak(f"oak{i}", 80, 96, ch, cw, lb) for i, (ch, cw, lb) in enumerate(OAK_LOBES)],
                     footprint=[1, 1], collision=[-8, -6, 16, 8], biomes=["village", "forest"], shadow=[6, -1, 30, 7],
                     note="Broadleaf, 3 variants. Crown up to 76 px wide: placed 2 cells apart they close into a wall."),
    "tree_pine": dict(make=lambda: [L.pine(f"pine{i}", 64, 96, t, n, bw) for i, (t, n, bw) in enumerate(PINES)],
                      footprint=[1, 1], collision=[-7, -6, 14, 8], biomes=["village", "forest"], shadow=[6, -1, 24, 6],
                      note="Conifer, 3 variants."),
    "tree_old": dict(make=lambda: [L.tree_old(0), L.tree_old(1)], footprint=[1, 1], collision=[-14, -8, 28, 10],
                     biomes=["village", "forest"], shadow=[8, -1, 46, 10],
                     note="C-size ancient tree. a: village (lanterns), b: forest (hollow, darker crown)."),
    "lamp_post": dict(make=lambda: [L.lamp_post(i) for i in range(3)], footprint=[1, 1], collision=[-6, -5, 12, 6],
                      biomes=["village"], shadow=[2, -1, 7, 3]),
    "barrel": dict(make=lambda: [L.barrel(i) for i in range(3)], footprint=[1, 1], collision=[-12, -8, 24, 9],
                   biomes=["village"], shadow=[3, -1, 13, 4]),
    "crate": dict(make=lambda: [L.crate(i) for i in range(2)], footprint=[1, 1], collision=[-14, -10, 28, 11],
                  biomes=["village", "forest"], shadow=[3, -1, 15, 4]),
    "crate_stack": dict(make=lambda: [L.crate_stack(i) for i in range(3)], footprint=[1, 1],
                        collision=[-16, -12, 32, 13], biomes=["village"], shadow=[4, -1, 20, 5]),
    "rock": dict(make=lambda: [L.rock(i) for i in range(3)], footprint=[1, 1], collision=[-16, -12, 32, 13],
                 biomes=["village", "forest"], shadow=[3, -1, 19, 5]),
    "produce_crate": dict(make=lambda: [L.produce_crate(i) for i in range(3)], footprint=[1, 1],
                          collision=[-16, -10, 32, 11], biomes=["village"], shadow=[3, -1, 21, 4]),
    "crypt_pillar": dict(make=lambda: [L.crypt_pillar(i) for i in range(3)], footprint=[1, 1],
                         collision=[-16, -32, 32, 32], biomes=["crypt", "crypt_sanctum"], shadow=[3, -1, 13, 4],
                         note="Full-cell collision (cover against the boss projectiles). c = mycelium-wrapped."),
    "crypt_bones": dict(make=lambda: [L.crypt_bones(i) for i in range(2)], footprint=[1, 1],
                        collision=[-16, -10, 32, 11], biomes=["crypt", "crypt_sanctum"], shadow=None),
    "crypt_rubble": dict(make=lambda: [L.crypt_rubble(i) for i in range(2)], footprint=[1, 1],
                         collision=[-16, -14, 32, 15], biomes=["crypt", "crypt_sanctum"], shadow=[3, -1, 20, 4]),
    "respawn_shrine": dict(make=lambda: [L.respawn_shrine(f) for f in range(4)], frames=4, fps=6,
                           file="respawn_shrine_bplus.png", footprint=[3, 2], collision=[-44, -58, 88, 58],
                           biomes=["village"], shadow=None,
                           note="The Everflame, 4 flame frames (strip). Replaces respawn_shrine.png/_anim.png (legacy)."),
    "victory_portal": dict(make=lambda: [L.victory_portal(False), L.victory_portal(True)], frames=2, fps=0,
                           file="victory_portal_bplus.png", footprint=[2, 1], collision=None,
                           biomes=["crypt_sanctum"], shadow=None, walkable=True,
                           note="Frame 0 = inactive, 1 = active. No collision (the W cells are walkable when active)."),
    "crypt_gate": dict(make=lambda: [L.crypt_gate()], footprint=[1, 1], collision=[-12, -8, 24, 8],
                       biomes=["forest"], shadow=None,
                       note="Pivot = foot of the LEFT pillar (props cell). The right pillar stands 4 cells to the "
                            "right on a '#' cell (map collision); the 3-cell opening between them is walkable."),
}


def opaque_height(rgba: np.ndarray, pivot: tuple[int, int]) -> int:
    ys = np.nonzero(rgba[..., 3].any(axis=1))[0]
    return int(pivot[1] - ys.min()) if len(ys) else 0


def check(rgba: np.ndarray) -> None:
    h, w = rgba.shape[:2]
    assert h % 16 == 0 and w % 16 == 0, (w, h)
    assert set(np.unique(rgba[..., 3])) <= {0, 255}


def write_prop(pid: str, spec: dict, out_root: Path = OUT) -> dict:
    items = spec["make"]()
    d = out_root / pid
    d.mkdir(parents=True, exist_ok=True)
    pivots = {p for _, p in items}
    sizes = {a.shape[:2] for a, _ in items}
    assert len(pivots) == 1 and len(sizes) == 1, (pid, pivots, sizes)
    pivot = items[0][1]
    h, w = items[0][0].shape[:2]
    for a, _ in items:
        check(a)
    frames = spec.get("frames", 1)
    if frames > 1:
        strip = np.concatenate([a for a, _ in items], axis=1)
        files = [spec["file"]]
        Image.fromarray(strip, "RGBA").save(d / files[0], optimize=True)
    else:
        files = []
        for i, (a, _) in enumerate(items):
            name = f"{pid}_{'abcdefgh'[i]}.png" if len(items) > 1 else f"{pid}.png"
            Image.fromarray(a, "RGBA").save(d / name, optimize=True)
            files.append(name)
    meta = {
        "id": pid,
        "variants": files,
        "size": [w, h],
        "pivot": [pivot[0], pivot[1]],
        "footprint": spec["footprint"],
        "collision": {"rect": spec["collision"]} if spec["collision"] is not None else None,
        "frames": frames,
        "fps": spec.get("fps", 0),
        "biomes": spec["biomes"],
        "height_px": max(opaque_height(a, pivot) for a, _ in items),
    }
    if spec.get("walkable"):
        meta["walkable"] = True
    if spec.get("shadow"):
        meta["shadow"] = {"ellipse": spec["shadow"]}
    if spec.get("note"):
        meta["note"] = spec["note"]
    (d / f"{pid}.json").write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
    return meta


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("ids", nargs="*")
    ap.add_argument("--preview", action="store_true", help="4x previews in build/previews/props/")
    args = ap.parse_args(argv)
    ids = args.ids or list(CATALOGUE)
    for pid in ids:
        meta = write_prop(pid, CATALOGUE[pid])
        print(f"{pid:15s} size {meta['size']} pivot {meta['pivot']} footprint {meta['footprint']} "
              f"height {meta['height_px']} px, {len(meta['variants'])} file(s), frames {meta['frames']}")
        if args.preview:
            prev = ROOT / "build/previews/props"
            prev.mkdir(parents=True, exist_ok=True)
            for f in meta["variants"]:
                im = Image.open(OUT / pid / f)
                bg = Image.new("RGBA", im.size, (60, 96, 60, 255))
                bg.alpha_composite(im)
                bg.resize((im.width * 4, im.height * 4), Image.Resampling.NEAREST).save(prev / f)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
