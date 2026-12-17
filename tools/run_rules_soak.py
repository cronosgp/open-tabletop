"""Parallel headless rules-soak orchestrator (Tool 1).

Partitions deterministic bot-vs-bot match jobs across headless Godot batch
workers (`tools/rules_soak_runner.gd`), merges their JSON results into
`.tools/soak-reports/<run-id>/summary.json`, prints a pass/fail table, and
exits non-zero when any match does not pass. Stdlib-only.

Example:
    python tools/run_rules_soak.py --godot /path/to/godot --matches 12 \
        --workers 2 --mode mixed --determinism
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RUNNER = "res://tools/rules_soak_runner.gd"


def reports_dir() -> Path:
    return ROOT / ".tools" / "soak-reports"


def failures_dir() -> Path:
    return ROOT / ".tools" / "soak-failures"


def run_id_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")


def load_catalog(godot: str, cache_path: Path, timeout: int = 300) -> dict:
    """Ask the Godot runner for the authoritative faction/detachment list."""
    cache_path.parent.mkdir(parents=True, exist_ok=True)
    proc = subprocess.run(
        [godot, "--headless", "--path", str(ROOT), "--script", RUNNER, "--",
         "--list-catalog", str(cache_path)],
        capture_output=True, text=True, timeout=timeout,
    )
    if proc.returncode != 0 or not cache_path.is_file():
        raise RuntimeError(
            "catalog dump failed (exit %s): %s%s" % (proc.returncode, proc.stdout[-2000:], proc.stderr[-2000:]))
    data = json.loads(cache_path.read_text(encoding="utf-8"))
    factions = data.get("factions", {})
    if not factions:
        raise RuntimeError("catalog dump returned no factions")
    return factions


def _bot_pair(mode: str, index: int) -> tuple[str, str]:
    if mode == "heuristic":
        return "heuristic", "heuristic"
    if mode == "chaos":
        return "chaos", "chaos"
    # mixed: rotate heuristic/heuristic, heuristic/chaos, chaos/chaos,
    # chaos/heuristic so every controller pairing is exercised.
    return [( "heuristic", "heuristic"), ("heuristic", "chaos"),
            ("chaos", "chaos"), ("chaos", "heuristic")][index % 4]


SCHEDULES = ("faction-round-robin", "detachment-sweep")
ROSTER_MODES = ("cheapest", "diverse")


def _detachment_pairs(pool: list[str], catalog: dict,
                      detachment_filter: list[str] | None) -> list[tuple[str, str]]:
    """All (faction, detachment) pairs for the pool in deterministic order."""
    pairs: list[tuple[str, str]] = []
    for faction in pool:
        for det in catalog.get(faction, []):
            pairs.append((faction, str(det)))
    if detachment_filter:
        filtered = [p for p in pairs if p[1] in detachment_filter]
        if filtered:
            pairs = filtered
    return pairs


def build_jobs(matches: int, pool: list[str], catalog: dict, mode: str,
               seed_start: int, determinism: bool, max_steps: int,
               detachment_filter: list[str] | None = None,
               schedule: str = "faction-round-robin",
               roster_mode: str = "cheapest",
               max_match_seconds: int = 180) -> list[dict]:
    """Deterministic job rotation (same inputs -> same jobs).

    ``schedule="detachment-sweep"`` flattens every (faction, detachment)
    pair in the pool: match ``i`` fields pair ``i % N`` as side A against
    the pair half a cycle away (scanning forward if that lands on the same
    faction), so ``N`` matches field every detachment on both sides.
    """
    if not pool:
        raise ValueError("faction pool is empty")
    if schedule not in SCHEDULES:
        raise ValueError("unknown schedule: %s" % schedule)
    if roster_mode not in ROSTER_MODES:
        raise ValueError("unknown roster_mode: %s" % roster_mode)
    pairs = _detachment_pairs(pool, catalog, detachment_filter) \
        if schedule == "detachment-sweep" else []
    if schedule == "detachment-sweep" and not pairs:
        raise ValueError("no detachments in catalog for the selected pool")
    jobs: list[dict] = []
    for i in range(matches):
        seed = seed_start + i
        if schedule == "detachment-sweep":
            total = len(pairs)
            fa, da = pairs[i % total]
            offset = total // 2 if total >= 2 else 0
            fb, db = pairs[(i + offset) % total]
            if fb == fa and total > 1:
                # Scan forward for the first opposing-faction pair.
                for step in range(1, total):
                    cand_f, cand_d = pairs[(i + offset + step) % total]
                    if cand_f != fa:
                        fb, db = cand_f, cand_d
                        break
        else:
            a_idx = i % len(pool)
            b_idx = (a_idx + 1 + (i // len(pool))) % len(pool)
            if b_idx == a_idx:
                b_idx = (a_idx + 1) % len(pool)
            fa, fb = pool[a_idx], pool[b_idx]

            def pick(faction: str, salt: int) -> str:
                dets = list(catalog.get(faction, []))
                if detachment_filter:
                    dets = [d for d in dets if d in detachment_filter] or dets
                if not dets:
                    return ""
                return dets[(i // len(pool) + salt) % len(dets)]

            da, db = pick(fa, 0), pick(fb, 1)

        bot_a, bot_b = _bot_pair(mode, i)
        jobs.append({
            "match_id": "match-%04d-seed%d" % (i, seed),
            "seed": seed,
            "faction_a": fa, "detachment_a": da,
            "faction_b": fb, "detachment_b": db,
            "bot_a": bot_a, "bot_b": bot_b,
            "determinism_check": bool(determinism),
            "max_steps": int(max_steps),
            "max_match_seconds": int(max_match_seconds),
            "roster_mode": roster_mode,
        })
    return jobs


def shard_jobs(jobs: list[dict], shard_index: int, shard_count: int) -> list[dict]:
    """1-based round-robin shard slice (GH Actions matrix runs one shard each)."""
    if shard_count < 1 or not 1 <= shard_index <= shard_count:
        raise ValueError("invalid shard %s/%s; expected 1 <= index <= count" % (shard_index, shard_count))
    return [job for position, job in enumerate(jobs) if position % shard_count == shard_index - 1]


def partition_jobs(jobs: list[dict], workers: int) -> list[list[dict]]:
    """Round-robin partition into at most `workers` non-empty buckets."""
    workers = max(1, min(workers, len(jobs) or 1))
    buckets: list[list[dict]] = [[] for _ in range(workers)]
    for i, job in enumerate(jobs):
        buckets[i % workers].append(job)
    return [b for b in buckets if b]


def _run_worker(task: dict) -> dict:
    godot = task["godot"]
    run_dir = Path(task["run_dir"])
    index = task["index"]
    job_path = run_dir / "jobs" / ("worker-%d-job.json" % index)
    out_path = run_dir / "jobs" / ("worker-%d-results.json" % index)
    log_path = run_dir / "jobs" / ("worker-%d.log" % index)
    job_path.parent.mkdir(parents=True, exist_ok=True)
    job_path.write_text(json.dumps(
        {"matches": task["jobs"], "failures_dir": str(task["failures_dir"])}, indent=2),
        encoding="utf-8")
    started = time.time()
    # Stream worker output straight to its log so a hard timeout still names
    # the last started match; the runner flushes results after every match,
    # so partial results survive a kill.
    timed_out = False
    returncode = None
    with log_path.open("w", encoding="utf-8") as log:
        log.write("worker %d: %d matches\n" % (index, len(task["jobs"])))
        log.flush()
        proc = subprocess.Popen(
            [godot, "--headless", "--path", str(ROOT), "--script", RUNNER, "--",
             "--job", str(job_path), "--out", str(out_path)],
            stdout=log, stderr=subprocess.STDOUT)
        try:
            returncode = proc.wait(timeout=task["timeout"])
        except subprocess.TimeoutExpired:
            timed_out = True
            proc.kill()
            proc.wait()
        log.write("exit=%s elapsed=%.1fs timed_out=%s\n"
                  % (returncode, time.time() - started, timed_out))
    matches: list[dict] = []
    if out_path.is_file():
        try:
            matches = json.loads(out_path.read_text(encoding="utf-8")).get("matches", [])
        except (OSError, ValueError):
            matches = []
    if timed_out:
        return {"worker": index, "error": "timeout", "matches": matches, "log": str(log_path)}
    if returncode != 0 or not out_path.is_file():
        return {"worker": index, "error": "godot exit %s (see %s)" % (returncode, log_path),
                "matches": matches, "log": str(log_path)}
    return {"worker": index, "error": "", "matches": matches, "log": str(log_path)}


def merge_results(worker_results: list[dict]) -> dict:
    matches: list[dict] = []
    errors: list[str] = []
    for wr in worker_results:
        matches.extend(wr.get("matches", []))
        if wr.get("error"):
            errors.append("worker %s: %s" % (wr.get("worker"), wr["error"]))
    matches.sort(key=lambda m: (m.get("seed", 0), m.get("match_id", "")))
    totals: dict[str, int] = {}
    for m in matches:
        totals[m.get("status", "unknown")] = totals.get(m.get("status", "unknown"), 0) + 1
    return {"matches": matches, "totals": totals, "worker_errors": errors}


def load_classic_battles() -> list[dict]:
    path = ROOT / "data" / "edition_11" / "classic_formations.json"
    doc = json.loads(path.read_text(encoding="utf-8"))
    battles = doc.get("battles", [])
    if not isinstance(battles, list) or not battles:
        raise RuntimeError("classic_formations.json contains no battles")
    return [b for b in battles if isinstance(b, dict)]


def build_classic_battle_jobs(battles: list[dict], tier: str = "all",
                               battle_filter: list[str] | None = None,
                               swapped: bool = False, determinism: bool = False,
                               max_steps: int = 2500, max_match_seconds: int = 180,
                               mode: str = "heuristic") -> list[dict]:
    selected = [b for b in battles if tier == "all" or str(b.get("tier", "")) == tier]
    if battle_filter:
        wanted = {str(item) for item in battle_filter}
        selected = [b for b in selected if str(b.get("id", "")) in wanted]
    if mode == "mixed":
        mode = "heuristic"
    jobs: list[dict] = []
    for index, battle in enumerate(selected):
        battle_id = str(battle.get("id", ""))
        jobs.append({
            "match_id": "classic-%02d-%s" % (index, battle_id),
            "seed": 4200 + index,
            "battle_id": battle_id,
            "tier": str(battle.get("tier", "")),
            "swapped": bool(swapped),
            "bot_a": mode, "bot_b": mode,
            "determinism_check": bool(determinism),
            "max_steps": int(max_steps),
            "max_match_seconds": int(max_match_seconds),
        })
    return jobs


def print_classic_table(summary: dict) -> None:
    print("%-34s %-12s %-42s %-8s %-5s %-6s %-6s %-9s %-8s %-7s" % (
        "battle_id", "tier", "board", "status", "round", "steps", "winner",
        "violations", "determ", "secs"))
    for m in summary["matches"]:
        det = m.get("determinism", {}) if isinstance(m.get("determinism"), dict) else {}
        if det.get("enabled"):
            det_text = "ok" if det.get("completed") and not det.get("error") else "FAIL"
        else:
            det_text = "-"
        violations = len(m.get("violations", [])) if isinstance(m.get("violations"), list) else 0
        print("%-34s %-12s %-42s %-8s %-5s %-6s %-6s %-9d %-8s %-7s" % (
            str(m.get("battle_id", m.get("match_id", "?"))),
            str(m.get("tier", "")),
            str(m.get("terrain_layout", m.get("board", ""))),
            str(m.get("status", "?")),
            str(m.get("round", 0)),
            str(m.get("steps", 0)),
            str(m.get("winner", 0)),
            violations,
            det_text,
            str(m.get("seconds", 0.0)),
        ))
        if m.get("error"):
            print("    error: %s" % str(m.get("error"))[:240])
        if violations:
            print("    violation: %s" % str(m["violations"][0])[:240])
        if det.get("error"):
            print("    determinism: %s" % str(det.get("error"))[:240])
    for err in summary.get("worker_errors", []):
        print("WORKER ERROR: %s" % err)
    print("totals: %s" % json.dumps(summary["totals"], sort_keys=True))


def print_table(summary: dict) -> None:
    for m in summary["matches"]:
        print("%-28s %-8s %s vs %s (%s/%s) steps=%s %s" % (
            m.get("match_id", "?"), m.get("status", "?"),
            m.get("faction_a", "?"), m.get("faction_b", "?"),
            m.get("bot_a", "?"), m.get("bot_b", "?"),
            m.get("steps", "?"),
            ("violations=%s" % m["violations"][0][:110]) if m.get("violations") else
            (("error=%s" % str(m.get("error", ""))[:110]) if m.get("error") else "")))
    for err in summary.get("worker_errors", []):
        print("WORKER ERROR: %s" % err)
    print("totals: %s" % json.dumps(summary["totals"], sort_keys=True))


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"),
                        help="Path to Godot 4.7.2 console binary")
    parser.add_argument("--matches", type=int, default=20)
    parser.add_argument("--workers", type=int, default=2)
    parser.add_argument("--mode", choices=["heuristic", "chaos", "mixed"], default="mixed")
    parser.add_argument("--schedule", choices=list(SCHEDULES), default="faction-round-robin",
                        help="faction-round-robin (default) or detachment-sweep "
                             "(every catalog detachment on both sides in N matches)")
    parser.add_argument("--roster-mode", choices=list(ROSTER_MODES), default="cheapest",
                        help="cheapest (default) or diverse (seeded mixed-role rosters)")
    parser.add_argument("--factions", default="all",
                        help="'all' or comma-separated exact faction names")
    parser.add_argument("--detachments", default="",
                        help="optional comma-separated detachment-id filter")
    parser.add_argument("--seed-start", type=int, default=1000)
    parser.add_argument("--determinism", action="store_true")
    parser.add_argument("--max-steps", type=int, default=1500)
    parser.add_argument("--max-match-seconds", type=int, default=180,
                        help="per-match wall-clock cap in the runner (0 = unlimited)")
    parser.add_argument("--shard-index", type=int, default=1, help="1-based shard index")
    parser.add_argument("--shard-count", type=int, default=1, help="total shard count")
    parser.add_argument("--timeout", type=int, default=1800, help="per-worker timeout seconds")
    parser.add_argument("--run-id", default="")
    parser.add_argument("--classic-battles", action="store_true",
                        help="run curated classic battles from classic_formations.json (one job per battle)")
    parser.add_argument("--tier", choices=["all", "skirmish", "classic", "strike_force"], default="all",
                        help="with --classic-battles: filter curated battles by tier")
    parser.add_argument("--battle", action="append", default=[],
                        help="with --classic-battles: filter to a battle id (repeatable or comma-separated)")
    parser.add_argument("--swap-sides", action="store_true",
                        help="with --classic-battles: launch each battle with swapped sides")
    parser.add_argument("--determinism-every", type=int, default=0,
                        help="enable determinism branch checks for curated AI soak jobs (stored per job)")
    args = parser.parse_args(argv)
    if args.determinism_every < 0:
        print("--determinism-every must be >= 0", file=sys.stderr)
        return 2
    if args.determinism_every > 0:
        args.determinism = True

    if args.matches < 1:
        print("--matches must be >= 1", file=sys.stderr)
        return 2
    if args.max_match_seconds < 0:
        print("--max-match-seconds must be >= 0", file=sys.stderr)
        return 2
    try:
        shard_jobs([], args.shard_index, args.shard_count)
    except ValueError as exc:
        print(str(exc), file=sys.stderr)
        return 2
    run_id = args.run_id or run_id_now()
    run_dir = reports_dir() / run_id
    run_dir.mkdir(parents=True, exist_ok=True)
    catalog: dict = {}
    battle_filter: list[str] = []
    for item in args.battle:
        battle_filter.extend(part.strip() for part in item.split(",") if part.strip())
    if args.classic_battles:
        try:
            battles = load_classic_battles()
        except (OSError, ValueError, RuntimeError) as exc:
            print("classic battle catalog unavailable: %s" % exc, file=sys.stderr)
            return 2
        known = {str(b.get("id", "")) for b in battles}
        unknown = [b for b in battle_filter if b not in known]
        if unknown:
            print("unknown battles: %s\nknown: %s" % (unknown, sorted(known)), file=sys.stderr)
            return 2
        jobs = build_classic_battle_jobs(
            battles, tier=args.tier, battle_filter=battle_filter or None,
            swapped=args.swap_sides, determinism=args.determinism,
            max_steps=args.max_steps, max_match_seconds=args.max_match_seconds,
            mode=args.mode)
        if not jobs:
            print("no curated battles matched tier/battle filter", file=sys.stderr)
            return 2
        pool: list[str] = []
        det_filter = None
    else:
        try:
            catalog = load_catalog(args.godot, run_dir / "catalog.json")
        except (RuntimeError, subprocess.SubprocessError, OSError) as exc:
            print("catalog dump failed: %s\npass --godot /path/to/godot" % exc, file=sys.stderr)
            return 2
        if args.factions.strip().lower() == "all":
            pool = sorted(catalog.keys())
        else:
            pool = [f.strip() for f in args.factions.split(",") if f.strip()]
            unknown_factions = [f for f in pool if f not in catalog]
            if unknown_factions:
                print("unknown factions: %s\nknown: %s" % (unknown_factions, sorted(catalog)), file=sys.stderr)
                return 2
        det_filter = [d.strip() for d in args.detachments.split(",") if d.strip()] or None
        jobs = build_jobs(args.matches, pool, catalog, args.mode, args.seed_start,
                          args.determinism, args.max_steps, det_filter,
                          schedule=args.schedule, roster_mode=args.roster_mode,
                          max_match_seconds=args.max_match_seconds)
    jobs = shard_jobs(jobs, args.shard_index, args.shard_count)
    buckets = partition_jobs(jobs, args.workers)
    tasks = [{"godot": args.godot, "run_dir": str(run_dir), "index": i, "jobs": b,
              "failures_dir": str(failures_dir()), "timeout": args.timeout}
             for i, b in enumerate(buckets)]
    started = time.time()
    with ThreadPoolExecutor(max_workers=max(1, len(tasks))) as pool_ex:
        worker_results = list(pool_ex.map(_run_worker, tasks))
    merged = merge_results(worker_results)
    summary = {
        "run_id": run_id,
        "generated_utc": datetime.now(timezone.utc).isoformat(),
        "elapsed_seconds": round(time.time() - started, 2),
        "config": {"matches": args.matches, "workers": args.workers, "mode": args.mode,
                   "schedule": args.schedule, "roster_mode": args.roster_mode,
                   "factions": pool, "detachments_filter": det_filter,
                   "seed_start": args.seed_start, "determinism": args.determinism,
                   "max_steps": args.max_steps, "max_match_seconds": args.max_match_seconds,
                   "shard_index": args.shard_index, "shard_count": args.shard_count,
                   "shard_matches": len(jobs), "godot": args.godot,
                   "classic_battles": bool(args.classic_battles), "tier": args.tier,
                   "battle_filter": battle_filter, "swap_sides": bool(args.swap_sides)},
        "catalog": {"factions": catalog, "classic_battles": [str(b.get("id", "")) for b in jobs] if args.classic_battles else []},
        "totals": merged["totals"],
        "worker_errors": merged["worker_errors"],
        "matches": merged["matches"],
    }
    summary_path = run_dir / "summary.json"
    summary_path.write_text(json.dumps(summary, indent=2), encoding="utf-8")
    if args.classic_battles:
        print_classic_table(summary)
    else:
        print_table(summary)
    print("summary: %s" % summary_path)
    failed = any(m.get("status") != "pass" for m in merged["matches"]) or merged["worker_errors"]
    if len(merged["matches"]) != len(jobs):
        print("expected %d match results, got %d" % (len(jobs), len(merged["matches"])), file=sys.stderr)
        failed = True
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
