#!/usr/bin/env python3
"""M1 balance model (TASK-M1-Q3, BAL-001 - BAL-005) straight from the data files.

Reads game/data/player.json and game/data/world/creatures.json and computes, with the same timing rules
as the game (docs/ARCHITECTURE.md 9.5: player cooldown = start-to-start, creature attack_cooldown =
recovery end -> next windup):

  * time-to-kill in hits and seconds for every creature (continuous attacks),
  * the player's survival against each creature with passive play (hits and seconds),
  * the expected Spore Mother fight length (optimal and "average" 60 % utilisation),
  * slam escapability (can the player walk out of the ring during the windup, also mid-attack),
  * spore-volley gap width (lateral window between two orbs) by distance,
  * dodge i-frames vs the active hitboxes,
and compares them with the target ranges of docs/qa/M1_TEST_PLAN.md 5. The real-simulation measurements
(game/tests/unit/test_balance_m1.gd, test_e2e_playthrough.gd) confirm these numbers to +-1-2 ticks.

Usage:
  python3 tools/qa/balance_sim.py                # markdown report
  python3 tools/qa/balance_sim.py --json         # machine-readable
  python3 tools/qa/balance_sim.py --player P --creatures C
Exit code: 0 (report only; deviations are tuning findings, not errors), 2 = unreadable data.
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PLAYER_JSON = ROOT / "game/data/player.json"
CREATURES_JSON = ROOT / "game/data/world/creatures.json"
TICK = 1.0 / 60.0

# docs/qa/M1_TEST_PLAN.md 5. (QA proposal, not a locked decision).
TARGETS = {
    "enemy_ttk_hits": (3, 5),
    "elite_ttk_hits": (5, 8),
    "player_survival_hits": (6, 10),
    "boss_fight_s": (60.0, 120.0),
    "enemy_telegraph_s": (0.3, math.inf),
    "boss_telegraph_s": (0.5, math.inf),
}
# Player geometry (player.tscn / player.json): hurtbox w x h above the feet, feet collider 14x8.
AVERAGE_UTILISATION = 0.6
# Closest standing offsets (player feet relative to the boss feet) used by the slam escape check
# (boss feet collider r16 at (0,-12), player feet collider 14x8): same as test_balance_m1.gd.
SLAM_CONTACT = {"down": (0.0, 30.0), "up": (0.0, -38.0), "left": (-26.0, 0.0), "right": (26.0, 0.0)}


def load_json(path: Path) -> dict:
    with path.open(encoding="utf-8") as fh:
        return json.load(fh)


def creatures_by_id(doc: dict) -> dict[str, dict]:
    return {str(e["id"]): e for e in doc.get("entries", [])}


def attack_of(creature: dict, pattern: str) -> dict | None:
    for attack in creature.get("attacks", []):
        if attack.get("pattern") == pattern:
            return attack
    return None


def ticks(seconds: float) -> int:
    """Seconds -> whole physics ticks (the game counts ticks of 1/60 s)."""
    return int(math.ceil(seconds / TICK - 1e-6))


# --- core formulas ------------------------------------------------------------------------------

def player_stats(player: dict) -> dict:
    a = player["attack"]
    busy = a["windup"] + a["active_time"] + a["recovery"]
    return {
        "damage": a["damage"],
        "cooldown_s": a["cooldown"],
        "busy_s": round(busy, 3),
        "dps": round(a["damage"] / a["cooldown"], 2),
        "move_speed": player["move_speed"],
        "max_hp": player["max_hp"],
        "hurtbox": player.get("hurtbox_size", [12, 20]),
        "dodge_iframe_s": player["dodge"]["duration"],
        "dodge_distance": round(player["dodge"]["speed"] * player["dodge"]["duration"], 1),
    }


def time_to_kill(hp: int, player: dict) -> dict:
    a = player["attack"]
    hits = math.ceil(hp / a["damage"])
    seconds = a["windup"] + (hits - 1) * a["cooldown"]
    return {"hits": hits, "seconds": round(seconds, 2)}


def creature_cycle(creature: dict, attack: dict) -> float:
    """Seconds between two hits on a passive player in reach (windup start to next windup start)."""
    return attack["windup"] + attack.get("active_time", 0.0) + attack.get("recovery", 0.0) + creature["attack_cooldown"]


def passive_survival(creature: dict, attack: dict, player: dict) -> dict:
    hits = math.ceil(player["max_hp"] / attack["damage"])
    cycle = creature_cycle(creature, attack)
    seconds = attack["windup"] + (hits - 1) * cycle
    return {"attack": attack["id"], "hits": hits, "cycle_s": round(cycle, 2), "seconds": round(seconds, 2),
            "dps_vs_passive": round(attack["damage"] / cycle, 2)}


def boss_fight(boss: dict, player: dict) -> dict:
    """Expected Spore Mother fight length when the player stays in melee (every attack = slam).

    Per slam cycle the player can hit during the boss pause (attack_cooldown) and recovery, plus the
    early part of the windup that still leaves time to finish the own attack and walk out of the ring;
    walking back in costs the same time again.
    """
    slam = attack_of(boss, "slam_aoe")
    stats = player_stats(player)
    escape = slam_escape(boss, player)
    walk_out = max(row["travel_s"] for row in escape["cases"] if not row["attack_first"])
    cycle = creature_cycle(boss, slam)
    usable_windup = max(0.0, slam["windup"] - stats["busy_s"] - walk_out)
    window = boss["attack_cooldown"] + slam["recovery"] + usable_windup - walk_out
    utilisation = max(0.0, min(1.0, window / cycle))
    ideal = time_to_kill(boss["hp"], player)["seconds"]
    optimal = ideal / utilisation if utilisation > 0 else math.inf
    average = optimal / AVERAGE_UTILISATION
    low, high = TARGETS["boss_fight_s"]
    dps_eff = stats["dps"] * utilisation * AVERAGE_UTILISATION
    return {
        "hp": boss["hp"],
        "slam_cycle_s": round(cycle, 2),
        "attack_window_s": round(window, 2),
        "utilisation": round(utilisation, 3),
        "pure_dps_ttk_s": ideal,
        "optimal_s": round(optimal, 1),
        "average_s": round(average, 1),
        "hp_for_target_low": int(round(low * dps_eff)),
        "hp_for_target_mid": int(round((low + high) / 2 * dps_eff)),
        "hp_for_target_high": int(round(high * dps_eff)),
    }


def _rect_circle_overlap(feet: tuple[float, float], hurt: tuple[float, float], c: tuple[float, float], r: float) -> bool:
    w, h = hurt
    x0, x1 = feet[0] - w / 2, feet[0] + w / 2
    y0, y1 = feet[1] - h, feet[1]
    nx = min(max(c[0], x0), x1)
    ny = min(max(c[1], y0), y1)
    return (nx - c[0]) ** 2 + (ny - c[1]) ** 2 < r * r


def slam_escape(boss: dict, player: dict) -> dict:
    """Walking time from the closest standing points out of the slam circle (boss feet, radius r)."""
    slam = attack_of(boss, "slam_aoe")
    radius = float(slam["hitbox"]["size"][0])
    speed = float(player["move_speed"])
    hurt = tuple(player.get("hurtbox_size", [12, 20]))
    busy = player_stats(player)["busy_s"]
    vectors = {"down": (0, 1), "up": (0, -1), "left": (-1, 0), "right": (1, 0)}
    cases = []
    for name, start in SLAM_CONTACT.items():
        dx, dy = vectors[name]
        travel = 0.0
        pos = start
        while _rect_circle_overlap(pos, hurt, (0.0, 0.0), radius):
            pos = (pos[0] + dx * speed * TICK, pos[1] + dy * speed * TICK)
            travel += TICK
        for attack_first in (False, True):
            needed = travel + (busy if attack_first else 0.0)
            cases.append({"direction": name, "attack_first": attack_first, "travel_s": round(travel, 3),
                          "needed_s": round(needed, 3), "windup_s": slam["windup"],
                          "margin_s": round(slam["windup"] - needed, 3), "escapable": needed < slam["windup"]})
    return {"radius": radius, "cases": cases,
            "worst_margin_s": min(c["margin_s"] for c in cases),
            "all_escapable": all(c["escapable"] for c in cases)}


def volley_gaps(boss: dict, player: dict, distances: tuple[float, ...] = (96, 110, 130, 150, 200, 288)) -> dict:
    """Lateral side-step windows (px from the aim line) that dodge a fan of `projectile_count` orbs.

    The player is `distance` px away along the aim line; the hurtbox extends `along` px towards the boss
    (20 px when the orbs travel vertically, 12 px horizontally) and `across` px wide. An orb at angle a
    off the aim line is `(distance - along) * tan(a)` px aside at the near edge of the hurtbox.
    """
    volley = attack_of(boss, "projectile")
    count = int(volley["projectile_count"])
    spread = math.radians(float(volley["spread_deg"]))
    r = float(volley["hitbox"]["size"][0])
    step = spread / max(count - 1, 1)
    w, h = player.get("hurtbox_size", [12, 20])
    rows = []
    for orientation, along, across in (("vertical", h, w), ("horizontal", w, h)):
        for distance in distances:
            low = r + across / 2  # clear the centre orb
            high = (distance - along) * math.tan(step) - r - across / 2  # stay inside the next orb
            outside = distance * math.tan(spread / 2) + r + across / 2  # clear the whole fan
            rows.append({"orientation": orientation, "distance": distance,
                         "between_orbs_px": [round(low, 1), round(high, 1)] if high > low else None,
                         "gap_width_px": round(max(0.0, high - low), 1),
                         "outside_fan_px": round(outside, 1),
                         "outside_fan_s": round(outside / player["move_speed"], 2),
                         "orb_arrival_s": round(max(distance - along - 28.0, 0.0) / volley["projectile_speed"], 2)})
    min_gap = {}
    for orientation, along, across in (("vertical", h, w), ("horizontal", w, h)):
        # (d - along) * tan(step) - 2r - across = 0
        min_gap[orientation] = round(along + (2 * r + across) / math.tan(step), 1)
    return {"count": count, "spread_deg": volley["spread_deg"], "orb_radius": r,
            "use_when_distance": volley.get("use_when_distance"), "rows": rows,
            "min_distance_for_gap": min_gap}


def iframe_check(player: dict, creatures: dict[str, dict]) -> dict:
    iframe = player["dodge"]["duration"]
    rows = []
    for creature in creatures.values():
        for attack in creature.get("attacks", []):
            if attack["pattern"] == "projectile":
                continue
            rows.append({"attack": attack["id"], "active_s": attack["active_time"],
                         "covered_by_iframes": iframe >= attack["active_time"]})
    return {"dodge_iframe_s": iframe, "rows": rows}


def status(value: float, low: float, high: float) -> str:
    if value < low:
        return "LOW"
    if value > high:
        return "HIGH"
    return "OK"


def analyse(player: dict, creature_doc: dict) -> dict:
    creatures = creatures_by_id(creature_doc)
    stats = player_stats(player)
    rows = []
    for cid, c in creatures.items():
        role = c.get("role", "enemy")
        ttk = time_to_kill(int(c["hp"]), player)
        surv = [passive_survival(c, a, player) for a in c.get("attacks", [])]
        target_key = {"enemy": "enemy_ttk_hits", "elite": "elite_ttk_hits"}.get(role)
        telegraph_min = min(a["windup"] for a in c.get("attacks", [])) if c.get("attacks") else 0.0
        tele_key = "boss_telegraph_s" if role == "boss" else "enemy_telegraph_s"
        rows.append({
            "id": cid, "role": role, "hp": c["hp"], "ttk": ttk,
            "ttk_status": status(ttk["hits"], *TARGETS[target_key]) if target_key else "n/a",
            "passive_survival": surv,
            "survival_status": status(min(s["hits"] for s in surv), *TARGETS["player_survival_hits"]) if role != "boss" else "n/a",
            "min_telegraph_s": telegraph_min,
            "telegraph_status": status(telegraph_min, *TARGETS[tele_key]),
        })
    boss = next((c for c in creatures.values() if c.get("role") == "boss"), None)
    result = {"player": stats, "creatures": rows, "iframes": iframe_check(player, creatures), "targets": {
        k: [v[0], None if v[1] == math.inf else v[1]] for k, v in TARGETS.items()}}
    if boss is not None:
        fight = boss_fight(boss, player)
        fight["status"] = status(fight["average_s"], *TARGETS["boss_fight_s"])
        result["boss_fight"] = fight
        result["slam_escape"] = slam_escape(boss, player)
        result["volley"] = volley_gaps(boss, player)
    return result


# --- report ----------------------------------------------------------------------------------------

def markdown(result: dict) -> str:
    p = result["player"]
    out = [f"# M1 balance model (from the data files)\n",
           f"Player: {p['damage']} dmg / {p['cooldown_s']} s start-to-start = **{p['dps']} DPS**, "
           f"busy {p['busy_s']} s per attack, {p['move_speed']} px/s, {p['max_hp']} HP, "
           f"dodge {p['dodge_distance']} px with {p['dodge_iframe_s']} s i-frames.\n",
           "| Creature | HP | TTK hits | TTK s | target | Passive survival (hits / s) | target | Min telegraph s |",
           "|---|---|---|---|---|---|---|---|"]
    for r in result["creatures"]:
        surv = ", ".join(f"{s['attack']}: {s['hits']} / {s['seconds']}" for s in r["passive_survival"])
        out.append(f"| {r['id']} | {r['hp']} | {r['ttk']['hits']} | {r['ttk']['seconds']} | {r['ttk_status']} | "
                   f"{surv} | {r['survival_status']} | {r['min_telegraph_s']} ({r['telegraph_status']}) |")
    if "boss_fight" in result:
        b = result["boss_fight"]
        out += ["", "## Spore Mother fight",
                f"- slam cycle {b['slam_cycle_s']} s, player attack window {b['attack_window_s']} s "
                f"(utilisation {b['utilisation']:.0%})",
                f"- pure DPS {b['pure_dps_ttk_s']} s, optimal ~{b['optimal_s']} s, average (60 %) ~{b['average_s']} s "
                f"-> **{b['status']}** vs {TARGETS['boss_fight_s'][0]:.0f}-{TARGETS['boss_fight_s'][1]:.0f} s",
                f"- boss HP for an average fight of 60 / 90 / 120 s: {b['hp_for_target_low']} / "
                f"{b['hp_for_target_mid']} / {b['hp_for_target_high']}"]
        s = result["slam_escape"]
        out += ["", f"## Slam escape (ring radius {s['radius']} px, windup "
                f"{s['cases'][0]['windup_s']} s)", "| from | mid-attack | walk s | needed s | margin s |", "|---|---|---|---|---|"]
        for c in s["cases"]:
            out.append(f"| {c['direction']} | {'yes' if c['attack_first'] else 'no'} | {c['travel_s']} | {c['needed_s']} | {c['margin_s']} |")
        v = result["volley"]
        out += ["", f"## Spore volley ({v['count']} orbs, {v['spread_deg']} deg, orb r {v['orb_radius']} px, "
                f"used at {v['use_when_distance']} px)",
                f"Between-orb gap exists from {v['min_distance_for_gap']['vertical']} px (vertical approach) / "
                f"{v['min_distance_for_gap']['horizontal']} px (horizontal).",
                "| approach | distance | between orbs (px aside) | gap px | clear the fan (px / s) | orb arrival s |",
                "|---|---|---|---|---|---|"]
        for row in v["rows"]:
            gap = row["between_orbs_px"] if row["between_orbs_px"] else "none"
            out.append(f"| {row['orientation']} | {row['distance']} | {gap} | {row['gap_width_px']} | "
                       f"{row['outside_fan_px']} / {row['outside_fan_s']} | {row['orb_arrival_s']} |")
    i = result["iframes"]
    out += ["", f"## Dodge i-frames ({i['dodge_iframe_s']} s) vs active hitboxes"]
    for row in i["rows"]:
        out.append(f"- {row['attack']}: active {row['active_s']} s -> {'covered' if row['covered_by_iframes'] else 'NOT covered'}")
    return "\n".join(out) + "\n"


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--player", type=Path, default=PLAYER_JSON)
    parser.add_argument("--creatures", type=Path, default=CREATURES_JSON)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args(argv)
    try:
        player = load_json(args.player)
        creature_doc = load_json(args.creatures)
        result = analyse(player, creature_doc)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        print(f"ERROR: cannot analyse the data: {exc}", file=sys.stderr)
        return 2
    print(json.dumps(result, indent=1, ensure_ascii=False) if args.json else markdown(result))
    return 0


if __name__ == "__main__":
    sys.exit(main())
