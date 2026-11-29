#!/usr/bin/env python3
"""Character sprite sheet metrics (QA, docs/qa/M1_TEST_PLAN.md - area GFX).

Reads a character metadata JSON (e.g. game/assets/characters/player/player.json), opens every animation
sheet it references and measures each 64x64 frame against the Art Bible (docs/ART_BIBLE.md 2. and 6.):

  * opaque bounding box per frame (alpha > 0 counts as opaque),
  * character height in px (bottom - top + 1),
  * foot offset: lowest opaque row minus pivot y (pivot default (32, 60)),
  * horizontal centre offset: bbox centre minus pivot x,
  * jitter: how much each bbox edge moves between the frames of one animation row,
  * empty frames,
  * left <-> right mirror consistency (report only),
  * sheet size vs. the size implied by the JSON (frames x frame width, directions x frame height).

Hard rules (exit code 1):  sheet size mismatch, missing/unreadable sheet, empty frame,
|foot offset| > 2 px, height outside the allowed range.

Height range is data-driven (TASK-M1-Q2): tools/qa/sprite_metrics_rules.json (or --rules FILE).
  * "default": humanoid range (40..56 px), used by every id without an override (e.g. future npc_*),
  * "ids": {"<id>": {"height": [min, max], "reason": ...}}  per-character override,
  * "exceptions": [{"id", "animation", "frames": [i, ...], "height", "reason"}]  explicit per-frame ranges.
  Precedence: exception > id override > default. The character id is the metadata "id" key, else the file stem.
  Foot offset, empty frame and sheet size checks are NOT configurable. The report shows the rule used per frame.
  A malformed rules file is a usage error (exit 2).
Soft findings (warnings, exit code 0): centre offset > 4 px, bottom-edge jitter > 1 px, other jitter > 3 px.

Accepted metadata (key aliases are tolerated so the tool works with the Art Director's final schema):
  {
    "frame_size": [64, 64]            | "frame_width"/"frame_height" | "frame_size": 64,
    "pivot": [32, 60]                 | {"x": 32, "y": 60}            (default [32, 60]),
    "directions": ["down", "left", "right", "up"]                     (default: this order),
    "animations": {                    # or a list of objects with a "name" key
      "idle": {"file": "player_idle.png", "frames": 4, "fps": 6},   # "sheet"/"path"/"texture"/"image",
      "walk": {"file": "player_walk.png", "frames": 6}               # "frame_count"/"columns"
    }
  }
Sheet paths are resolved relative to the JSON file, then the repo root; "res://" maps to game/.

Usage:
  python3 tools/qa/sprite_metrics.py game/assets/characters/player/player.json [more.json ...] [--json]
  python3 tools/qa/sprite_metrics.py            # scans game/assets/characters/*/*.json (effects are not scanned)
  python3 tools/qa/sprite_metrics.py --rules my_rules.json ...
Exit code 0 = no hard violation, 1 = hard violation, 2 = usage/metadata error.
"""
from __future__ import annotations

import argparse
import json
import sys
from dataclasses import asdict, dataclass, field
from pathlib import Path

try:
    from PIL import Image
except ImportError:  # pragma: no cover - environment problem
    print("ERROR: Pillow is required (pip install Pillow)", file=sys.stderr)
    sys.exit(2)

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_DIRECTIONS = ["down", "left", "right", "up"]
DEFAULT_PIVOT = (32, 60)
DEFAULT_FRAME = (64, 64)

# Hard limits (task TASK-M1-Q1, ART_BIBLE 2./6.)
FOOT_TOLERANCE = 2
HEIGHT_MIN, HEIGHT_MAX = 40, 56  # built-in humanoid default, used when no rules file is given to analyse()
DEFAULT_RULES = Path(__file__).resolve().parent / "sprite_metrics_rules.json"
# Soft limits (warnings only)
CENTER_WARN = 4
BOTTOM_JITTER_WARN = 1
EDGE_JITTER_WARN = 3


class MetadataError(Exception):
    pass


class RulesError(Exception):
    pass


# ----------------------------------------------------------------------------- height rules


@dataclass(frozen=True)
class HeightRule:
    label: str  # e.g. "default", "id:sporeling", "exc:player/death[4]"
    min: int
    max: int
    reason: str = ""


@dataclass(frozen=True)
class HeightException:
    id: str
    animation: str
    frames: tuple[int, ...]
    rule: HeightRule


def _height_range(value: object, where: str) -> tuple[int, int]:
    if not (isinstance(value, list) and len(value) == 2
            and all(isinstance(v, int) and not isinstance(v, bool) for v in value)):
        raise RulesError(f"{where}: 'height' must be [min, max] integers, got {value!r}")
    lo, hi = value
    if not 1 <= lo <= hi:
        raise RulesError(f"{where}: 'height' needs 1 <= min <= max, got {value!r}")
    return lo, hi


def _reason(entry: dict, where: str, required: bool = True) -> str:
    reason = entry.get("reason", "")
    if not isinstance(reason, str) or (required and not reason.strip()):
        raise RulesError(f"{where}: a non-empty 'reason' string is required")
    return reason


def _check_keys(entry: object, allowed: set[str], required: set[str], where: str) -> dict:
    if not isinstance(entry, dict):
        raise RulesError(f"{where}: must be an object")
    unknown = set(entry) - allowed
    if unknown:
        raise RulesError(f"{where}: unknown key(s) {sorted(unknown)}")
    missing = required - set(entry)
    if missing:
        raise RulesError(f"{where}: missing key(s) {sorted(missing)}")
    return entry


class HeightRules:
    """Height range lookup: explicit exception > id override > default."""

    def __init__(self, default: HeightRule, ids: dict[str, HeightRule] | None = None,
                 exceptions: list[HeightException] | None = None, source: str = "built-in") -> None:
        self.default = default
        self.ids = ids or {}
        self.exceptions = exceptions or []
        self.source = source

    @classmethod
    def builtin(cls) -> "HeightRules":
        return cls(HeightRule("default", HEIGHT_MIN, HEIGHT_MAX, "built-in humanoid range"))

    @classmethod
    def from_dict(cls, data: object, source: str = "<dict>") -> "HeightRules":
        top = _check_keys(data, {"schema_version", "_comment", "default", "ids", "exceptions"},
                          {"schema_version", "default"}, "rules")
        if top["schema_version"] != 1:
            raise RulesError(f"rules: unsupported schema_version {top['schema_version']!r} (expected 1)")
        d = _check_keys(top["default"], {"height", "reason", "_comment"}, {"height"}, "default")
        lo, hi = _height_range(d["height"], "default")
        default = HeightRule("default", lo, hi, _reason(d, "default", required=False))

        ids: dict[str, HeightRule] = {}
        raw_ids = top.get("ids", {})
        if not isinstance(raw_ids, dict):
            raise RulesError("ids: must be an object {id: {height, reason}}")
        for cid, entry in raw_ids.items():
            where = f"ids.{cid}"
            e = _check_keys(entry, {"height", "reason", "_comment"}, {"height", "reason"}, where)
            lo, hi = _height_range(e["height"], where)
            ids[cid] = HeightRule(f"id:{cid}", lo, hi, _reason(e, where))

        exceptions: list[HeightException] = []
        seen: dict[tuple[str, str, int], int] = {}
        raw_exc = top.get("exceptions", [])
        if not isinstance(raw_exc, list):
            raise RulesError("exceptions: must be a list")
        for n, entry in enumerate(raw_exc):
            where = f"exceptions[{n}]"
            e = _check_keys(entry, {"id", "animation", "frames", "height", "reason", "_comment"},
                            {"id", "animation", "frames", "height", "reason"}, where)
            if not (isinstance(e["id"], str) and e["id"] and isinstance(e["animation"], str) and e["animation"]):
                raise RulesError(f"{where}: 'id' and 'animation' must be non-empty strings")
            frames = e["frames"]
            if not (isinstance(frames, list) and frames
                    and all(isinstance(i, int) and not isinstance(i, bool) and i >= 0 for i in frames)):
                raise RulesError(f"{where}: 'frames' must be a non-empty list of frame indices (no wildcard)")
            for i in frames:
                key = (e["id"], e["animation"], i)
                if key in seen:
                    raise RulesError(f"{where}: {e['id']}/{e['animation']}[{i}] already covered by "
                                     f"exceptions[{seen[key]}]")
                seen[key] = n
            lo, hi = _height_range(e["height"], where)
            label = f"exc:{e['id']}/{e['animation']}[{','.join(str(i) for i in frames)}]"
            exceptions.append(HeightException(e["id"], e["animation"], tuple(frames),
                                              HeightRule(label, lo, hi, _reason(e, where))))
        return cls(default, ids, exceptions, source)

    @classmethod
    def load(cls, path: Path) -> "HeightRules":
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError, ValueError) as exc:
            raise RulesError(f"{path}: {exc}") from exc
        try:
            return cls.from_dict(data, str(path))
        except RulesError as exc:
            raise RulesError(f"{path}: {exc}") from exc

    def lookup(self, char_id: str, animation: str, index: int) -> HeightRule:
        for exc in self.exceptions:
            if exc.id == char_id and exc.animation == animation and index in exc.frames:
                return exc.rule
        return self.ids.get(char_id, self.default)

    def stale_exceptions(self, char_id: str, animations: dict[str, int]) -> list[str]:
        """Exceptions for char_id that name an animation/frame the metadata does not have."""
        out = []
        for exc in self.exceptions:
            if exc.id != char_id:
                continue
            n = animations.get(exc.animation)
            if n is None:
                out.append(f"{exc.rule.label}: animation '{exc.animation}' not in metadata")
            elif any(i >= n for i in exc.frames):
                out.append(f"{exc.rule.label}: frame index out of range (animation has {n} frames)")
        return out


@dataclass
class FrameMetrics:
    animation: str
    direction: str
    index: int
    empty: bool
    bbox: list[int] | None = None  # [left, top, right, bottom], inclusive
    height: int | None = None
    width: int | None = None
    foot_offset: int | None = None
    center_offset: float | None = None
    height_rule: str | None = None  # label of the height rule applied to this frame
    height_range: list[int] | None = None  # [min, max] of that rule


@dataclass
class RowJitter:
    animation: str
    direction: str
    left: int
    top: int
    right: int
    bottom: int
    height: int


@dataclass
class MirrorReport:
    animation: str
    frames_compared: int
    identical_frames: int
    pixel_match_ratio: float
    bbox_mirrored_frames: int


@dataclass
class SheetReport:
    metadata: str
    character_id: str = ""
    rules_source: str = ""
    errors: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)
    frames: list[FrameMetrics] = field(default_factory=list)
    jitter: list[RowJitter] = field(default_factory=list)
    mirror: list[MirrorReport] = field(default_factory=list)

    @property
    def ok(self) -> bool:
        return not self.errors


# ----------------------------------------------------------------------------- metadata


def _pair(value: object, what: str) -> tuple[int, int]:
    if isinstance(value, int):
        return value, value
    if isinstance(value, (list, tuple)) and len(value) == 2 and all(isinstance(v, int) for v in value):
        return int(value[0]), int(value[1])
    if isinstance(value, dict):
        for a, b in (("x", "y"), ("w", "h"), ("width", "height")):
            if isinstance(value.get(a), int) and isinstance(value.get(b), int):
                return int(value[a]), int(value[b])
    raise MetadataError(f"cannot read {what}: {value!r}")


def _first(d: dict, keys: tuple[str, ...]) -> object:
    for k in keys:
        if k in d:
            return d[k]
    return None


def parse_metadata(meta: dict) -> dict:
    """Normalise the metadata into {frame, pivot, directions, animations: [(name, file, frames)]}."""
    if not isinstance(meta, dict):
        raise MetadataError("metadata root must be an object")
    if "frame_size" in meta:
        frame = _pair(meta["frame_size"], "frame_size")
    elif "frame_width" in meta or "frame_height" in meta:
        frame = (int(meta.get("frame_width", DEFAULT_FRAME[0])), int(meta.get("frame_height", DEFAULT_FRAME[1])))
    else:
        frame = DEFAULT_FRAME
    pivot = _pair(meta["pivot"], "pivot") if "pivot" in meta else DEFAULT_PIVOT
    directions = meta.get("directions", DEFAULT_DIRECTIONS)
    if not (isinstance(directions, list) and directions and all(isinstance(d, str) for d in directions)):
        raise MetadataError(f"directions must be a non-empty list of strings: {directions!r}")

    raw = meta.get("animations")
    if isinstance(raw, dict):
        items = [(name, spec) for name, spec in raw.items()]
    elif isinstance(raw, list):
        items = [(spec.get("name"), spec) for spec in raw if isinstance(spec, dict)]
    else:
        raise MetadataError("metadata has no 'animations' object/list")
    if not items:
        raise MetadataError("'animations' is empty")

    animations: list[tuple[str, str, int]] = []
    for name, spec in items:
        if not isinstance(name, str) or not isinstance(spec, dict):
            raise MetadataError(f"bad animation entry: {name!r}")
        file = _first(spec, ("file", "sheet", "path", "texture", "image"))
        frames = _first(spec, ("frames", "frame_count", "columns"))
        if isinstance(frames, list):  # list of frame indices / durations
            frames = len(frames)
        if not isinstance(file, str) or not isinstance(frames, int) or frames <= 0:
            raise MetadataError(f"animation '{name}' needs a sheet file and a positive frame count")
        animations.append((name, file, frames))
    char_id = meta.get("id")
    if char_id is not None and not (isinstance(char_id, str) and char_id):
        raise MetadataError(f"'id' must be a non-empty string: {char_id!r}")
    return {"frame": frame, "pivot": pivot, "directions": directions, "animations": animations, "id": char_id}


def resolve_sheet(file: str, meta_path: Path, root: Path) -> Path:
    if file.startswith("res://"):
        return root / "game" / file[len("res://"):]
    candidate = meta_path.parent / file
    if candidate.exists():
        return candidate
    return root / file


# ----------------------------------------------------------------------------- measuring


def opaque_bbox(frame: Image.Image) -> tuple[int, int, int, int] | None:
    """Inclusive (left, top, right, bottom) of pixels with alpha > 0, or None if empty."""
    alpha = frame.getchannel("A").point(lambda a: 255 if a > 0 else 0)
    box = alpha.getbbox()
    if box is None:
        return None
    return box[0], box[1], box[2] - 1, box[3] - 1


def _pixels(img: Image.Image) -> list:
    """Flat pixel list; Pillow >= 12.1 renamed getdata() to get_flattened_data()."""
    getter = getattr(img, "get_flattened_data", None) or img.getdata
    return list(getter())


def mirror_compare(left: Image.Image, right: Image.Image) -> tuple[bool, float]:
    """(identical, matching pixel ratio) between the left frame and the horizontally flipped right frame."""
    flipped = right.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    a, b = _pixels(left), _pixels(flipped)
    # Treat every fully transparent pixel as equal regardless of its RGB.
    same = sum(1 for p, q in zip(a, b) if p == q or (p[3] == 0 and q[3] == 0))
    return same == len(a), same / len(a)


def analyse(meta_path: Path, root: Path = ROOT, rules: HeightRules | None = None) -> SheetReport:
    rules = rules or HeightRules.builtin()
    report = SheetReport(metadata=str(meta_path), rules_source=rules.source)
    try:
        meta = parse_metadata(json.loads(meta_path.read_text(encoding="utf-8")))
    except (OSError, json.JSONDecodeError, MetadataError, TypeError, ValueError) as exc:
        raise MetadataError(f"{meta_path}: {exc}") from exc
    char_id = meta["id"] or meta_path.stem
    report.character_id = char_id
    for stale in rules.stale_exceptions(char_id, {name: n for name, _, n in meta["animations"]}):
        report.warnings.append(f"unused height exception {stale}")
    fw, fh = meta["frame"]
    px, py = meta["pivot"]
    directions: list[str] = meta["directions"]

    for name, file, nframes in meta["animations"]:
        sheet_path = resolve_sheet(file, meta_path, root)
        try:
            with Image.open(sheet_path) as img:
                sheet = img.convert("RGBA")
        except (OSError, ValueError) as exc:
            report.errors.append(f"{name}: cannot open sheet {sheet_path}: {exc}")
            continue
        expected = (nframes * fw, len(directions) * fh)
        if sheet.size != expected:
            report.errors.append(
                f"{name}: sheet {sheet_path.name} is {sheet.size[0]}x{sheet.size[1]}, metadata implies "
                f"{expected[0]}x{expected[1]} ({nframes} frames x {len(directions)} directions of {fw}x{fh})")
            continue

        crops: dict[str, list[Image.Image]] = {}
        for row, direction in enumerate(directions):
            row_metrics: list[FrameMetrics] = []
            crops[direction] = []
            for col in range(nframes):
                crop = sheet.crop((col * fw, row * fh, (col + 1) * fw, (row + 1) * fh))
                crops[direction].append(crop)
                box = opaque_bbox(crop)
                tag = f"{name}/{direction}[{col}]"
                if box is None:
                    fm = FrameMetrics(name, direction, col, empty=True)
                    report.errors.append(f"{tag}: empty frame")
                else:
                    l, t, r, b = box
                    fm = FrameMetrics(name, direction, col, empty=False, bbox=[l, t, r, b],
                                      height=b - t + 1, width=r - l + 1, foot_offset=b - py,
                                      center_offset=(l + r + 1) / 2 - px)
                    if abs(fm.foot_offset) > FOOT_TOLERANCE:
                        report.errors.append(f"{tag}: foot row y={b}, pivot y={py} -> offset {fm.foot_offset:+d} px "
                                             f"(limit +-{FOOT_TOLERANCE})")
                    rule = rules.lookup(char_id, name, col)
                    fm.height_rule, fm.height_range = rule.label, [rule.min, rule.max]
                    if not rule.min <= fm.height <= rule.max:
                        report.errors.append(f"{tag}: character height {fm.height} px outside "
                                             f"{rule.min}..{rule.max} (rule {rule.label})")
                    if abs(fm.center_offset) > CENTER_WARN:
                        report.warnings.append(f"{tag}: horizontal centre offset {fm.center_offset:+.1f} px "
                                               f"(> {CENTER_WARN})")
                row_metrics.append(fm)
                report.frames.append(fm)

            boxes = [fm.bbox for fm in row_metrics if fm.bbox]
            heights = [fm.height for fm in row_metrics if fm.height]
            if len(boxes) >= 2:
                spread = [max(bx[i] for bx in boxes) - min(bx[i] for bx in boxes) for i in range(4)]
                jit = RowJitter(name, direction, *spread, height=max(heights) - min(heights))
                report.jitter.append(jit)
                if jit.bottom > BOTTOM_JITTER_WARN:
                    report.warnings.append(f"{name}/{direction}: foot row jitters {jit.bottom} px across frames "
                                           f"(> {BOTTOM_JITTER_WARN})")
                for edge in ("left", "top", "right"):
                    if getattr(jit, edge) > EDGE_JITTER_WARN:
                        report.warnings.append(f"{name}/{direction}: bbox {edge} edge jitters "
                                               f"{getattr(jit, edge)} px (> {EDGE_JITTER_WARN})")

        if "left" in crops and "right" in crops:
            identical = mirrored = 0
            ratios: list[float] = []
            for i, (lf, rf) in enumerate(zip(crops["left"], crops["right"])):
                same, ratio = mirror_compare(lf, rf)
                identical += same
                ratios.append(ratio)
                lb, rb = opaque_bbox(lf), opaque_bbox(rf)
                if lb and rb and lb[1] == rb[1] and lb[3] == rb[3] and lb[0] == fw - 1 - rb[2] and lb[2] == fw - 1 - rb[0]:
                    mirrored += 1
            report.mirror.append(MirrorReport(name, len(ratios), identical,
                                              round(sum(ratios) / len(ratios), 4) if ratios else 0.0, mirrored))
    return report


# ----------------------------------------------------------------------------- output


def format_report(rep: SheetReport) -> str:
    lines = [f"== {rep.metadata}", f"id: {rep.character_id}   height rules: {rep.rules_source}"]
    lines.append(f"{'frame':<26} {'bbox (l,t,r,b)':<18} {'h':>3} {'w':>3} {'foot':>5} {'cx':>6}  "
                 f"{'h range':<8} height rule")
    for fm in rep.frames:
        tag = f"{fm.animation}/{fm.direction}[{fm.index}]"
        if fm.empty:
            lines.append(f"{tag:<26} {'EMPTY':<18}")
            continue
        bbox = ",".join(str(v) for v in fm.bbox or [])
        hr = "..".join(str(v) for v in fm.height_range or [])
        lines.append(f"{tag:<26} {bbox:<18} {fm.height:>3} {fm.width:>3} {fm.foot_offset:>+5d} "
                     f"{fm.center_offset:>+6.1f}  {hr:<8} {fm.height_rule}")
    if rep.jitter:
        lines.append("")
        lines.append(f"{'jitter (px spread)':<22} {'left':>5} {'top':>5} {'right':>5} {'bottom':>6} {'height':>6}")
        for j in rep.jitter:
            lines.append(f"{j.animation + '/' + j.direction:<22} {j.left:>5} {j.top:>5} {j.right:>5} {j.bottom:>6} {j.height:>6}")
    for m in rep.mirror:
        lines.append("")
        lines.append(f"mirror left<->right [{m.animation}]: {m.identical_frames}/{m.frames_compared} frames identical, "
                     f"pixel match {m.pixel_match_ratio:.1%}, bbox mirrored {m.bbox_mirrored_frames}/{m.frames_compared} "
                     f"(info only)")
    for w in rep.warnings:
        lines.append(f"WARN  {w}")
    for e in rep.errors:
        lines.append(f"FAIL  {e}")
    lines.append(f"RESULT: {'OK' if rep.ok else 'FAILED'} ({len(rep.errors)} errors, {len(rep.warnings)} warnings)")
    return "\n".join(lines)


def to_dict(rep: SheetReport) -> dict:
    data = asdict(rep)
    data["ok"] = rep.ok
    return data


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("metadata", nargs="*", type=Path, help="character metadata JSON file(s)")
    parser.add_argument("--json", action="store_true", help="machine-readable output")
    parser.add_argument("--root", type=Path, default=ROOT, help="repository root (for path resolution)")
    parser.add_argument("--rules", type=Path, default=DEFAULT_RULES,
                        help=f"height rules JSON (default: {DEFAULT_RULES.relative_to(ROOT)})")
    args = parser.parse_args(argv)

    try:
        rules = HeightRules.load(args.rules)
    except RulesError as exc:
        print(f"ERROR: bad height rules: {exc}", file=sys.stderr)
        return 2

    files: list[Path] = list(args.metadata)
    if not files:
        files = sorted((args.root / "game/assets/characters").glob("*/*.json"))
        if not files:
            msg = "no character metadata found under game/assets/characters/*/*.json - nothing to check"
            print(json.dumps({"reports": [], "ok": True, "note": msg}) if args.json else msg)
            return 0

    reports: list[SheetReport] = []
    try:
        for f in files:
            reports.append(analyse(f, args.root, rules))
    except MetadataError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2

    ok = all(r.ok for r in reports)
    if args.json:
        print(json.dumps({"reports": [to_dict(r) for r in reports], "ok": ok, "rules": rules.source}, indent=2))
    else:
        print("\n\n".join(format_report(r) for r in reports))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
