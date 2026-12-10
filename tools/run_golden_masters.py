"""Rules Golden-Master runner (industry item #3A).

Runs fixed-seed bot-vs-bot scenarios through tools/golden_master_runner.gd
and diffs per-round snapshots (VP/score, CP, living models, sampled modifier
breakdown) plus the final canonical state hash against checked-in baselines
in tests/golden/. Stdlib only.

Usage:
  python tools/run_golden_masters.py --godot <path>
  python tools/run_golden_masters.py --godot <path> --update   # refresh baselines
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GOLDEN_DIR = ROOT / "tests" / "golden"

SCENARIOS = [
    {"scenario_id": "marines_gladius_vs_orks_war_horde", "seed": 4101,
     "faction_a": "Space Marines", "detachment_a": "gladius",
     "faction_b": "Orks", "detachment_b": "war-horde"},
    {"scenario_id": "necrons_awakened_vs_custodes_lions", "seed": 4102,
     "faction_a": "Necrons", "detachment_a": "awakened-dynasty",
     "faction_b": "Adeptus Custodes", "detachment_b": "lions-of-the-emperor",
     "bot_a": "heuristic", "bot_b": "heuristic"},
    {"scenario_id": "tyranids_invasion_vs_astra_combined", "seed": 4103,
     "faction_a": "Tyranids", "detachment_a": "invasion-fleet",
     "faction_b": "Astra Militarum", "detachment_b": "combined-arms"},
    {"scenario_id": "chaos_knights_traitoris_vs_imperial_knights_valourstrike", "seed": 4104,
     "faction_a": "Chaos Knights", "detachment_a": "traitoris-lance",
     "faction_b": "Imperial Knights", "detachment_b": "valourstrike-lance"},
    {"scenario_id": "aeldari_warhost_vs_thousand_sons_grand_coven", "seed": 4105,
     "faction_a": "Aeldari", "detachment_a": "warhost",
     "faction_b": "Thousand Sons", "detachment_b": "grand-coven"},
    {"scenario_id": "votann_needgaard_vs_drukhari_skysplinter", "seed": 4106,
     "faction_a": "Leagues of Votann", "detachment_a": "needgaard-oathband",
     "faction_b": "Drukhari", "detachment_b": "skysplinter-assault"},
]


def diff_values(expected, actual, path="", out=None, limit=40):
    if out is None:
        out = []
    if len(out) >= limit:
        return out
    if isinstance(expected, dict) and isinstance(actual, dict):
        for key in sorted(set(expected) | set(actual), key=str):
            child = f"{path}.{key}" if path else str(key)
            if key not in expected:
                out.append(f"{child}: unexpected in actual")
            elif key not in actual:
                out.append(f"{child}: missing in actual")
            else:
                diff_values(expected[key], actual[key], child, out, limit)
    elif isinstance(expected, list) and isinstance(actual, list):
        if len(expected) != len(actual):
            out.append(f"{path}: length {len(expected)} != {len(actual)}")
        for i, (e, a) in enumerate(zip(expected, actual)):
            diff_values(e, a, f"{path}[{i}]", out, limit)
    elif expected != actual:
        out.append(f"{path}: expected {expected!r} != actual {actual!r}")
    return out


def run_scenarios(godot: str, scenarios, timeout: int) -> dict:
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    run_dir = ROOT / ".tools" / "golden-runs" / stamp
    run_dir.mkdir(parents=True, exist_ok=True)
    job = {"matches": [dict(s, bot_a=s.get("bot_a", "heuristic"), bot_b=s.get("bot_b", "heuristic"), max_steps=int(s.get("max_steps", 1500))) for s in scenarios]}
    job_path = run_dir / "job.json"
    out_path = run_dir / "snapshots.json"
    job_path.write_text(json.dumps(job, indent=2), encoding="utf-8")
    cmd = [godot, "--headless", "--path", str(ROOT), "--script", "res://tools/golden_master_runner.gd",
           "--", "--job", str(job_path), "--out", str(out_path)]
    started = time.time()
    proc = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, timeout=timeout)
    elapsed = time.time() - started
    if proc.returncode != 0:
        raise RuntimeError(f"golden runner exited {proc.returncode}:\n{proc.stdout[-2000:]}\n{proc.stderr[-2000:]}")
    payload = json.loads(out_path.read_text(encoding="utf-8"))
    return {"scenarios": payload["scenarios"], "run_dir": run_dir, "elapsed_s": round(elapsed, 1)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    parser.add_argument("--update", action="store_true", help="refresh tests/golden baselines")
    parser.add_argument("--scenarios", default="", help="comma-separated scenario_id filter")
    parser.add_argument("--timeout", type=int, default=1800)
    args = parser.parse_args()

    scenarios = SCENARIOS
    if args.scenarios:
        wanted = set(args.scenarios.split(","))
        scenarios = [s for s in SCENARIOS if s["scenario_id"] in wanted]
        if not scenarios:
            print("no matching scenarios", file=sys.stderr)
            return 2

    result = run_scenarios(args.godot, scenarios, args.timeout)
    snapshots = {s["scenario_id"]: s for s in result["scenarios"]}
    print(f"run dir: {result['run_dir']} ({result['elapsed_s']}s)")

    failures = 0
    for scenario in scenarios:
        sid = scenario["scenario_id"]
        actual = snapshots.get(sid)
        if actual is None:
            print(f"{sid}: MISSING from runner output")
            failures += 1
            continue
        if actual.get("status") != "pass":
            print(f"{sid}: FAIL status={actual.get('status')} error={actual.get('error', '')}")
            failures += 1
            continue
        baseline_path = GOLDEN_DIR / f"{sid}.json"
        if args.update:
            GOLDEN_DIR.mkdir(parents=True, exist_ok=True)
            baseline_path.write_text(json.dumps(actual, indent=2, sort_keys=True) + "\n", encoding="utf-8")
            print(f"{sid}: baseline updated ({baseline_path.name}) rounds={len(actual.get('rounds', []))} hash={str(actual.get('final_hash', ''))[:12]}")
            continue
        if not baseline_path.exists():
            print(f"{sid}: MISSING baseline {baseline_path} (run with --update)")
            failures += 1
            continue
        expected = json.loads(baseline_path.read_text(encoding="utf-8"))
        diffs = diff_values(expected, actual)
        if diffs:
            failures += 1
            print(f"{sid}: DRIFT ({len(diffs)} shown)")
            for line in diffs:
                print(f"  {line}")
        else:
            print(f"{sid}: pass rounds={len(actual.get('rounds', []))} steps={actual.get('steps')} winner={actual.get('winner')}")
    if failures:
        print(f"golden masters: {failures} failure(s)")
        return 1
    print("golden masters: all pass" if not args.update else "golden masters: baselines updated")
    return 0


if __name__ == "__main__":
    sys.exit(main())
