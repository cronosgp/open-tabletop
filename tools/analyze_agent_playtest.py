"""Summarize an agent playtest journal (tools/agent_playtest_driver.gd).

Reads journal.jsonl and prints Markdown-ready statistics: clicks by
intent, phase timeline, handoffs, board clicks, stuck events, and the
button texts offered at each phase change. Evidence only; interpretation
belongs in the written report.
"""
from __future__ import annotations

import argparse
import json
from collections import Counter
from pathlib import Path


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("journal", help="Path to journal.jsonl")
    args = parser.parse_args()

    rows = [json.loads(line) for line in Path(args.journal).read_text(encoding="utf-8").splitlines() if line.strip()]
    events = Counter(r.get("event", "?") for r in rows)
    print("# Agent playtest journal summary")
    print()
    print("Events:", dict(events))
    print()

    clicks = [r for r in rows if r.get("event") in ("CLICK", "BOARD_CLICK")]
    print(f"Total player clicks: {len(clicks)}")
    by_intent = Counter(r.get("intent", "?") for r in clicks)
    print()
    print("## Clicks by intent")
    print()
    for intent, n in by_intent.most_common():
        print(f"- `{intent}`: {n}")
    print()

    print("## Diagnostics")
    print()
    skips = [r for r in rows if r.get("event") == "BOARD_SKIP"]
    if skips:
        print(f"- BOARD_SKIP by intent: {dict(Counter(r.get('intent', '?') for r in skips))}")
    cmd_clicks = []
    current_phase = ""
    for r in rows:
        if r.get("event") == "PHASE":
            current_phase = str(r.get("phase", ""))
        elif r.get("event") == "CLICK" and current_phase in ("command", "start_turn"):
            cmd_clicks.append(r)
    if cmd_clicks:
        texts = Counter(str(r.get("text", ""))[:44] for r in cmd_clicks)
        print(f"- Command/start_turn clicks: {len(cmd_clicks)}; top texts: {texts.most_common(8)}")
    marquee_counts = Counter(str(r.get("via", "?")) for r in rows if r.get("event") == "MARQUEE_SELECT")
    if marquee_counts:
        print(f"- MARQUEE_SELECT by via: {dict(marquee_counts)}; total {events.get('MARQUEE_SELECT', 0)}")
    batch_moves = [r for r in rows if r.get("event") == "BATCH_MOVE"]
    if batch_moves:
        print(f"- BATCH_MOVE count: {len(batch_moves)}; squads: {dict(Counter(r.get('squad', '?') for r in batch_moves))}")
    yield_rows = [r for r in rows if r.get("event") == "YIELD_TOGGLE"]
    for yr in yield_rows:
        print(f"- YIELD_TOGGLE: before={yr.get('before')!r} after={yr.get('after')!r} auto_pass_toast={yr.get('auto_pass_toast')}")
    for kind in ("FIXTURE_SEED", "FIXTURE_COMPLETE"):
        for r in rows:
            if r.get("event") == kind:
                print(f"- {kind}: {json.dumps({k: v for k, v in r.items() if k not in ('event', 'seq', 't_ms')})}")
    print()

    phases = [r for r in rows if r.get("event") == "PHASE"]
    print("## Phase timeline")
    print()
    prev_t = 0
    for p in phases:
        t = int(p.get("t_ms", 0))
        print(f"- t={t/1000:.1f}s (+{(t-prev_t)/1000:.1f}s) round={p.get('round')} turn={p.get('turn')} "
              f"phase={p.get('phase')} actor={p.get('actor')} shot={p.get('shot','')}")
        prev_t = t
    print()

    for kind in ("STUCK", "PROBE", "HANDOFF", "BOARD_SKIP", "CAMERA_AID", "CAMERA_OUT_OF_BOUNDS", "SHOOT_NO_EFFECT", "SHOOT_UNDECLARED", "SHOOT_NO_TARGET", "AI_TURN", "TITLE_WAIT", "TIMEOUT", "ABORT", "MARQUEE_SELECT", "BATCH_MOVE", "YIELD_TOGGLE", "BLOCKED_INERT", "CONTACT_NO_EFFECT", "CONTACT_NO_TARGET"):
        hits = [r for r in rows if r.get("event") == kind]
        if hits:
            print(f"## {kind} ({len(hits)})")
            print()
            for h in hits[:20]:
                slim = {k: v for k, v in h.items() if k not in ("event", "seq")}
                text = json.dumps(slim)
                print(f"- {text[:400]}")
            print()

    end = next((r for r in reversed(rows) if r.get("event") == "END"), None)
    if end:
        print("## End")
        print()
        print(json.dumps(end, indent=2)[:2000])
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
