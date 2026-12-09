#!/usr/bin/env python3
"""Run standardized Godot runtime performance benchmarks and compare against baselines."""
from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
from pathlib import Path

DEFAULT_GODOT_PATHS = [
    r"C:\Godot\4.7.2\Godot_v4.7.2-stable_win64_console.exe",
    r"C:\Godot\Godot_v4.7.2-stable_win64_console.exe",
]


def resolve_godot(explicit: str | None) -> str:
    if explicit:
        return explicit
    for candidate in DEFAULT_GODOT_PATHS:
        if Path(candidate).exists():
            return candidate
    found = shutil.which("godot")
    if found:
        return found
    raise FileNotFoundError("Godot executable not found. Pass --godot <path>.")


def main() -> int:
    parser = argparse.ArgumentParser(description="Run Open Tabletop runtime perf benchmark.")
    parser.add_argument("--godot", default=None, help="Path to Godot 4.7 console executable")
    parser.add_argument("--label", default="run", help="Benchmark run label")
    parser.add_argument("--out", default=None, help="Output JSON path (default .tools/perf-<label>.json)")
    parser.add_argument("--compare", default=None, help="Optional baseline JSON to compare against")
    parser.add_argument("--headless", action="store_true", help="Run headless (CPU-only; skips real OpenGL draws)")
    parser.add_argument("--check-budgets", action="store_true", help="Exit non-zero if p95 frame/process budgets fail")
    args = parser.parse_args()

    godot = resolve_godot(args.godot)
    root = Path(__file__).resolve().parents[1]
    out_path = Path(args.out) if args.out else (root / ".tools" / f"perf-{args.label}.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)

    cmd = [godot, "--path", str(root)]
    if args.headless:
        cmd.append("--headless")
    else:
        cmd.extend(["--rendering-method", "gl_compatibility"])
    cmd.extend(["--script", "tools/profile_runtime.gd", "--", f"--label={args.label}", f"--out={out_path}"])

    print("Running:", " ".join(cmd))
    proc = subprocess.run(cmd, cwd=root, text=True, capture_output=True, timeout=180)
    print(proc.stdout)
    if proc.stderr.strip():
        print(proc.stderr, file=sys.stderr)
    if proc.returncode != 0:
        return proc.returncode

    data = json.loads(out_path.read_text(encoding="utf-8"))
    if args.compare:
        base = json.loads(Path(args.compare).read_text(encoding="utf-8"))
        print("\n=== Comparison vs", args.compare, "===")
        for sc_name, cur in data.get("scenarios", {}).items():
            prev = base.get("scenarios", {}).get(sc_name, {})
            if not prev:
                continue
            cur_f = cur.get("frame_time", {}).get("p95_ms", 0.0)
            prev_f = prev.get("frame_time", {}).get("p95_ms", 0.0)
            cur_p = cur.get("process_time", {}).get("p95_ms", 0.0)
            prev_p = prev.get("process_time", {}).get("p95_ms", 0.0)
            cur_d = cur.get("monitors", {}).get("draw_calls", 0)
            prev_d = prev.get("monitors", {}).get("draw_calls", 0)
            print(
                f"{sc_name:24s} | frame p95: {prev_f:6.2f} -> {cur_f:6.2f} ms"
                f" | _process p95: {prev_p:6.2f} -> {cur_p:6.2f} ms"
                f" | draws: {prev_d} -> {cur_d}"
            )

    if args.check_budgets:
        failures = []
        budgets = {
            "ui_button_hover": ("process_time", 2.0),
            "camera_wasd_qe": ("process_time", 2.5),
            "board_hover_movement": ("process_time", 4.0),
        }
        for sc_name, (metric, limit_ms) in budgets.items():
            val = data["scenarios"][sc_name][metric]["p95_ms"]
            if val > limit_ms:
                failures.append(f"{sc_name}.{metric}.p95_ms={val:.2f} > {limit_ms:.2f}")
        cam = data["scenarios"]["camera_wasd_qe"]
        if cam.get("pan_distance", 0.0) < 1.0:
            failures.append(f"camera pan_distance={cam.get('pan_distance', 0.0):.2f} < 1.0")
        if cam.get("orbit_radians", 0.0) < 0.2:
            failures.append(f"camera orbit_radians={cam.get('orbit_radians', 0.0):.3f} < 0.2")
        if failures:
            print("BUDGET FAILURES:", "; ".join(failures), file=sys.stderr)
            return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
