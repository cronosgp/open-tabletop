"""Tests for tools/summarize_playtest_telemetry.py (item #6 report)."""
import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from summarize_playtest_telemetry import load_records, summarize  # noqa: E402


def record(**kw):
    base = {"kind": "phase_transition"}
    base.update(kw)
    return base


class SummarizeTelemetryTests(unittest.TestCase):
    def test_report_groups_friction_signals(self):
        records = [
            record(kind="phase_transition", phase="movement", duration_ms=9000, clicks=12),
            record(kind="phase_transition", phase="movement", duration_ms=7000, clicks=10),
            record(kind="phase_transition", phase="command", duration_ms=1000, clicks=2),
            record(kind="illegal_action_attempt", action_kind="shoot", reason_code="out_of_range", phase="shooting"),
            record(kind="illegal_action_attempt", action_kind="shoot", reason_code="out_of_range", phase="shooting"),
            record(kind="decision_cancelled", window_kind="attack-plan", dwell_ms=4000),
            record(kind="preview_inspected", weapon_id="bolt-rifle", chip_count=3),
        ]
        report = summarize(records)
        self.assertIn("UX Friction Report", report)
        self.assertIn("movement", report)
        self.assertIn("out_of_range", report)
        self.assertIn("attack-plan", report)
        self.assertIn("bolt-rifle", report)
        # Slowest phase (movement) must be listed before command.
        self.assertLess(report.index("movement"), report.index("command"))

    def test_empty_records_report(self):
        report = summarize([])
        self.assertIn("Records analyzed: 0", report)
        self.assertIn("(none recorded)", report)

    def test_load_records_skips_malformed_lines(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "session.jsonl"
            path.write_text(
                json.dumps(record(phase="fight", duration_ms=5)) + "\nnot json\n\n"
                + json.dumps(record(kind="preview_inspected", weapon_id="x")) + "\n",
                encoding="utf-8",
            )
            records, skipped = load_records([path])
        self.assertEqual(len(records), 2)
        self.assertEqual(skipped, 1)


if __name__ == "__main__":
    unittest.main()
