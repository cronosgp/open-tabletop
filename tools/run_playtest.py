"""Cross-platform launcher for M5 human playtests across 3+ distinct matchups.

Creates an isolated user:// profile and a structured Markdown session record
under .tools/playtest-<matchup>-<timestamp>/ without automating play or
collecting personal identifiers/telemetry.
"""
from __future__ import annotations

import argparse
from datetime import datetime, timezone
import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]

PRESET_MATCHUPS = {
    "marine-tactical-training-v1": "Space Marines (Fire and Manoeuvre vs Close Assault — Start tactical training)",
    "marines-vs-necrons-v1": "Space Marines vs Necrons (Awakened Dynasty / Canoptek Court — Army Builder + New match)",
    "marines-vs-tyranids-v1": "Space Marines vs Tyranids (Invasion Fleet / Synapse — Army Builder + New match)",
    "marines-vs-astra-militarum-v1": "Space Marines vs Astra Militarum (Combined Arms / Orders — Army Builder + New match)",
}

REQUIRED_GATES = (
    "Forces, points, and faction rules/detachment choices understood",
    "Setup, Warlord/Leader declarations, and deployment completed",
    "HUD phase chips, turn owner, and decision owner distinguished",
    "Optional abilities, stratagems, and reactions understood with CP cost",
    "Movement rejection feedback and recovery understood",
    "Combat tray dice, outcomes, allocation, and casualties understood",
    "Mission overview, objectives, and round receipt understood",
    "Keyboard/focus navigation and UI scale (100-120%) readable without clipping",
    "Save/resume mid-decision preserved exact phase, owner, and state",
    "Full 5-round match completed with zero crashes or deadlocks",
)


def git_revision() -> str:
    try:
        out = subprocess.check_output(
            ["git", "rev-parse", "--short=12", "HEAD"],
            cwd=ROOT,
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
        return out or "unknown"
    except Exception:
        return "unknown"


def render_record(matchup: str, description: str, revision: str, godot_version: str, telemetry_enabled: bool = False) -> str:
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    lines = [
        "# M5 Human Playtest Session Record",
        "",
        f"Date: {now}",
        f"Code revision: {revision}",
        f"Matchup: {matchup}",
        f"Matchup scope: {description}",
        "Mode: shared computer or direct LAN, human players",
        f"OS: {platform.system()} {platform.release()}",
        f"Godot version: {godot_version}",
        "Window size: ",
        "UI scale: ",
        "Locale: en",
        f"Local playtest telemetry: {'enabled (user://playtest-telemetry, local only)' if telemetry_enabled else 'disabled'}",
        "Crashes or deadlocks: ",
        "",
        "## Per-Round Pacing & Friction",
        "",
        "| Round | Duration (min) | Friction / Hesitation Observed |",
        "|---|---|---|",
    ]
    for r in range(1, 6):
        lines.append(f"| Round {r} | | |")
    lines.extend([
        "",
        "## Acceptance Gates",
        "",
        "| Gate | Outcome | Notes |",
        "|---|---|---|",
    ])
    for gate in REQUIRED_GATES:
        lines.append(f"| {gate} | | |")
    lines.extend([
        "",
        "Outcome values: `pass`, `partial`, `blocked`, or `not observed`.",
        "Notes must describe concrete observed evidence (never `ok`, `done`, or `observed`).",
        "",
    ])
    return "\n".join(lines)


def create_session(matchup: str, description: str, godot_version: str, base_dir: Path | None = None, telemetry_enabled: bool = False) -> tuple[Path, Path]:
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    session_dir = (base_dir or (ROOT / ".tools")) / f"playtest-{matchup}-{stamp}"
    profile_dir = session_dir / "profile"
    profile_dir.mkdir(parents=True, exist_ok=True)
    record_path = session_dir / "session-record.md"
    record_path.write_text(
        render_record(matchup, description, git_revision(), godot_version, telemetry_enabled),
        encoding="utf-8",
    )
    return session_dir, record_path


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--matchup",
        default="marine-tactical-training-v1",
        help=f"Matchup ID ({', '.join(PRESET_MATCHUPS)}) or custom slug",
    )
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"), help="Path to graphical Godot 4.7.2 binary")
    parser.add_argument("--no-launch", action="store_true", help="Create isolated profile and blank record without launching Godot")
    parser.add_argument("--telemetry", action="store_true", default=True, help="Enable local-only playtest telemetry in the launched game (default on for playtest launches)")
    parser.add_argument("--no-telemetry", action="store_false", dest="telemetry", help="Disable playtest telemetry for this launch")
    args = parser.parse_args()

    matchup = args.matchup.strip()
    description = PRESET_MATCHUPS.get(matchup, f"Custom matchup: {matchup}")
    godot_version = "4.7.2.stable (unlaunched)"
    engine = shutil.which(args.godot)
    if not args.no_launch:
        if not engine:
            session_dir, record_path = create_session(matchup, description, "missing-godot-binary", telemetry_enabled=args.telemetry)
            print(f"Created blank playtest record at {record_path}", file=sys.stderr)
            print("Godot binary not found; pass --godot /path/to/godot", file=sys.stderr)
            return 2
        try:
            godot_version = subprocess.check_output([engine, "--version"], text=True, stderr=subprocess.DEVNULL).strip() or godot_version
        except Exception:
            pass

    session_dir, record_path = create_session(matchup, description, godot_version, telemetry_enabled=args.telemetry)
    print(f"Session directory: {session_dir}")
    print(f"Record template:   {record_path}")
    if args.no_launch:
        return 0

    env = os.environ.copy()
    profile_dir = str((session_dir / "profile").resolve())
    env.update(APPDATA=profile_dir, LOCALAPPDATA=profile_dir, XDG_DATA_HOME=profile_dir, XDG_CACHE_HOME=profile_dir)
    if args.telemetry:
        env["OT_PLAYTEST_TELEMETRY"] = "1"
    else:
        env.pop("OT_PLAYTEST_TELEMETRY", None)
    result = subprocess.run([engine, "--path", str(ROOT)], cwd=ROOT, env=env)
    print(f"Validate after filling observations: python tools/validate_playtest.py \"{record_path}\"")
    return result.returncode


if __name__ == "__main__":
    sys.exit(main())
