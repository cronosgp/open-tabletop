"""UX Friction Report for local playtest telemetry (industry item #6).

Reads JSONL records produced by scripts/ui/playtest_telemetry.gd and prints
a concise Markdown report: slowest phases, top repeated illegal-action
reasons, decision-cancel hotspots, and preview-inspection counts.

Usage:
  python tools/summarize_playtest_telemetry.py <session.jsonl> [...] [--out report.md]
"""
from __future__ import annotations

import argparse
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path


def load_records(paths):
    records = []
    skipped = 0
    for raw_path in paths:
        path = Path(raw_path)
        for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
            line = line.strip()
            if not line:
                continue
            try:
                record = json.loads(line)
            except json.JSONDecodeError:
                skipped += 1
                continue
            if isinstance(record, dict):
                records.append(record)
            else:
                skipped += 1
    return records, skipped


def _avg(values):
    return round(sum(values) / len(values), 1) if values else 0.0


def summarize(records):
    phase_durations = defaultdict(list)
    phase_clicks = defaultdict(list)
    illegal = Counter()
    cancels = Counter()
    cancel_dwell = defaultdict(list)
    previews = Counter()
    batch_moves = []
    autopass = Counter()
    kinds = Counter()
    for record in records:
        kind = str(record.get("kind", "unknown"))
        kinds[kind] += 1
        if kind == "phase_transition":
            phase = str(record.get("phase", "unknown"))
            phase_durations[phase].append(float(record.get("duration_ms", 0) or 0))
            phase_clicks[phase].append(float(record.get("clicks", 0) or 0))
        elif kind == "illegal_action_attempt":
            illegal[f"{record.get('action_kind', record.get('kind', '?'))} / {record.get('reason_code', '?')}"] += 1
        elif kind == "decision_cancelled":
            window = str(record.get("window_kind", "unknown"))
            cancels[window] += 1
            cancel_dwell[window].append(float(record.get("dwell_ms", 0) or 0))
        elif kind == "preview_inspected":
            previews[str(record.get("weapon_id", "unknown"))] += 1
        elif kind == "batch_move":
            batch_moves.append(record)
        elif kind == "reaction_autopass":
            autopass[f"{record.get('mode', '?')} / {record.get('source', record.get('kind', '?'))} / {record.get('phase', '?')}"] += 1
    # Note: illegal_action_attempt records carry their own inner "kind" field
    # for the attempted action; the outer record kind is the telemetry kind.
    lines = [
        "# Playtest UX Friction Report",
        "",
        f"- Records analyzed: {len(records)}",
        f"- Record kinds: {dict(sorted(kinds.items()))}",
        "",
        "## Slowest phases (avg duration)",
        "",
        "| Phase | Samples | Avg ms | Avg clicks |",
        "|---|---|---|---|",
    ]
    for phase, durations in sorted(phase_durations.items(), key=lambda kv: -_avg(kv[1])):
        lines.append(f"| {phase} | {len(durations)} | {_avg(durations)} | {_avg(phase_clicks[phase])} |")
    if not phase_durations:
        lines.append("| (none recorded) | 0 | 0 | 0 |")
    lines += ["", "## Top repeated illegal-action reasons", ""]
    if illegal:
        for reason, count in illegal.most_common(10):
            lines.append(f"- {reason}: {count}")
    else:
        lines.append("- (none recorded)")
    lines += ["", "## Decision-cancel hotspots", ""]
    if cancels:
        for window, count in cancels.most_common(10):
            lines.append(f"- {window}: {count} cancels (avg dwell {_avg(cancel_dwell[window])} ms)")
    else:
        lines.append("- (none recorded)")
    lines += ["", "## Combat preview inspections", ""]
    lines.append(f"- Total previews: {sum(previews.values())}")
    for weapon, count in previews.most_common(10):
        lines.append(f"- {weapon}: {count}")
    lines += ["", "## Batch formation moves", ""]
    if batch_moves:
        lines.append(f"- Batch moves: {len(batch_moves)}")
        lines.append(f"- Requested: {sum(int(r.get('requested', 0) or 0) for r in batch_moves)}")
        lines.append(f"- Moved: {sum(int(r.get('moved', 0) or 0) for r in batch_moves)}")
        lines.append(f"- Blocked: {sum(int(r.get('blocked', 0) or 0) for r in batch_moves)}")
        by_phase = Counter(str(r.get("phase", "unknown")) for r in batch_moves)
        for phase, count in by_phase.most_common(10):
            lines.append(f"- {phase}: {count}")
    else:
        lines.append("- (none recorded)")
    lines += ["", "## Reaction auto-pass (Yield)", ""]
    if autopass:
        for key, count in autopass.most_common(10):
            lines.append(f"- {key}: {count}")
    else:
        lines.append("- (none recorded)")
    lines.append("")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("inputs", nargs="+", help="telemetry .jsonl file(s)")
    parser.add_argument("--out", default="", help="also write the Markdown report here")
    args = parser.parse_args()
    records, skipped = load_records(args.inputs)
    if skipped:
        print(f"warning: skipped {skipped} malformed line(s)", file=sys.stderr)
    report = summarize(records)
    print(report)
    if args.out:
        Path(args.out).write_text(report, encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
