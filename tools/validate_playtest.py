"""Validate M5 human playtest records (single session or >= 3-matchup milestone)."""
from __future__ import annotations

import argparse
from pathlib import Path
import re
import sys

from run_playtest import REQUIRED_GATES

OUTCOMES = {"pass", "partial", "blocked", "not observed"}
PLACEHOLDER_NOTES = {"observed", "n/a", "na", "none", "ok", "done", "pass", "passed", "tbd", "todo"}


def _metadata(text: str, key: str) -> str:
    match = re.search(rf"(?m)^{re.escape(key)}:\s*(.*?)\s*$", text)
    return match.group(1).strip() if match else ""


def _gate_rows(text: str) -> dict[str, tuple[str, str]]:
    rows: dict[str, tuple[str, str]] = {}
    for gate in REQUIRED_GATES:
        pattern = rf"(?m)^\|\s*{re.escape(gate)}\s*\|\s*(.*?)\s*\|\s*(.*?)\s*\|\s*$"
        match = re.search(pattern, text)
        rows[gate] = (match.group(1).strip().lower(), match.group(2).strip()) if match else ("", "")
    return rows


def validate_record(path: Path) -> tuple[int, list[str], str]:
    if not path.is_file():
        return 2, [f"Record not found: {path}"], ""
    text = path.read_text(encoding="utf-8-sig")
    errors: list[str] = []
    warnings: list[str] = []
    matchup = _metadata(text, "Matchup")
    for field in ("Date", "Code revision", "Matchup", "Mode", "Window size", "UI scale", "Crashes or deadlocks"):
        if not _metadata(text, field):
            errors.append(f"{field} is missing.")
    crashes = _metadata(text, "Crashes or deadlocks")
    if crashes and crashes.lower() not in {"0", "none", "no", "zero"}:
        warnings.append(f"Crashes or deadlocks reported: {crashes}.")
    rows = _gate_rows(text)
    outcomes = {gate: row[0] for gate, row in rows.items()}
    for gate, (outcome, notes) in rows.items():
        if not outcome:
            errors.append(f"Outcome is missing: {gate}.")
        elif outcome not in OUTCOMES:
            errors.append(f"Unsupported outcome '{outcome}' for: {gate}.")
        elif not notes:
            errors.append(f"Notes are missing: {gate}.")
        elif notes.casefold() in PLACEHOLDER_NOTES:
            errors.append(f"Notes must describe the observed evidence: {gate}.")
        elif outcome in {"blocked", "partial", "not observed"}:
            warnings.append(f"{outcome.capitalize()} gate: {gate}.")
    if errors:
        return 2, errors + warnings, matchup
    if any(outcome != "pass" for outcome in outcomes.values()) or warnings:
        return 3, warnings, matchup
    return 0, [f"Playtest record passed for matchup '{matchup}'."], matchup


def validate_milestone(directory: Path, min_matchups: int = 3) -> tuple[int, list[str]]:
    if not directory.is_dir():
        return 2, [f"Milestone directory not found: {directory}"]
    records = sorted(directory.rglob("session-record.md"))
    if not records:
        return 2, [f"No session-record.md files found under {directory}"]
    passing_matchups: set[str] = set()
    messages: list[str] = []
    worst_code = 0
    for record in records:
        code, msgs, matchup = validate_record(record)
        worst_code = max(worst_code, code)
        messages.extend(f"[{record.name}] {m}" for m in msgs)
        if code == 0 and matchup:
            passing_matchups.add(matchup)
    if worst_code != 0:
        return worst_code, messages
    if len(passing_matchups) < min_matchups:
        return 3, messages + [f"Need at least {min_matchups} distinct passing matchups; found {len(passing_matchups)} ({sorted(passing_matchups)})."]
    return 0, messages + [f"All {len(passing_matchups)} distinct matchups passed M5 playtest gates."]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("record", nargs="?", type=Path, help="Path to a single session-record.md")
    parser.add_argument("--milestone-dir", type=Path, help="Directory containing >= 3 matchup session records")
    parser.add_argument("--min-matchups", type=int, default=3, help="Minimum distinct passing matchups required")
    args = parser.parse_args()
    if args.milestone_dir is not None:
        code, messages = validate_milestone(args.milestone_dir, args.min_matchups)
    elif args.record is not None:
        code, messages, _ = validate_record(args.record)
    else:
        parser.error("Provide a record path or --milestone-dir")
    for message in messages:
        print(message)
    return code


if __name__ == "__main__":
    sys.exit(main())
