"""Launch the agent playtest driver in an isolated user:// profile.

Mirrors tools/run_playtest.py isolation (APPDATA/LOCALAPPDATA redirection,
local-only telemetry) but runs tools/agent_playtest_driver.gd, which plays
a full tactical-training match via synthetic mouse/keyboard input only.
Nothing is downloaded; no personal data leaves the machine.
"""
from __future__ import annotations

import argparse
import os
from datetime import datetime, timezone
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT", r"C:\Godot\4.7.2\Godot_v4.7.2-stable_win64.exe"),
                        help="Path to graphical Godot 4.7.2 binary")
    parser.add_argument("--out", default="", help="Output directory (default .tools/agent-playtest-<timestamp>)")
    parser.add_argument("--seed", default="20261211")
    parser.add_argument("--seconds", default="1500", help="Driver deadline in seconds")
    parser.add_argument("--probe", action="store_true", help="Probe title/start flow only, then quit")
    parser.add_argument("--melee-fixture", action="store_true", help="Seed an engagement-range duel and drive Charge -> Fight by clicks")
    parser.add_argument("--ui-probe", action="store_true", help="After match start, probe Mission/Help/keyboard/save UI by clicks, then quit")
    parser.add_argument("--use-yield", action="store_true", help="Cycle Yield Off->Phase via the real Y key once per match")
    args = parser.parse_args()

    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    out_dir = Path(args.out) if args.out else ROOT / ".tools" / f"agent-playtest-{stamp}"
    out_dir.mkdir(parents=True, exist_ok=True)
    profile_dir = out_dir / "profile"
    profile_dir.mkdir(parents=True, exist_ok=True)

    engine = shutil.which(args.godot) or (args.godot if Path(args.godot).exists() else None)
    if not engine:
        print(f"Godot binary not found: {args.godot}", file=sys.stderr)
        return 2

    env = os.environ.copy()
    env.update(APPDATA=str(profile_dir.resolve()), LOCALAPPDATA=str(profile_dir.resolve()),
               XDG_DATA_HOME=str(profile_dir.resolve()), XDG_CACHE_HOME=str(profile_dir.resolve()))
    env["OT_PLAYTEST_TELEMETRY"] = "1"

    cmd = [engine, "--path", str(ROOT), "--script", "res://tools/agent_playtest_driver.gd", "--",
           "--out", str(out_dir.resolve()), "--seed", str(args.seed),
           "--seconds", str(args.seconds), "--probe", "1" if args.probe else "0",
           "--melee-fixture", "1" if args.melee_fixture else "0",
           "--ui-probe", "1" if args.ui_probe else "0",
           "--use-yield", "1" if args.use_yield else "0"]
    print("Launching:", " ".join(cmd))
    print("Output dir:", out_dir)
    result = subprocess.run(cmd, cwd=ROOT, env=env)
    print("Driver exit code:", result.returncode)
    print("Journal:", out_dir / "journal.jsonl")
    return result.returncode


if __name__ == "__main__":
    sys.exit(main())
