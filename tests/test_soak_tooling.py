"""Stdlib-only unit tests for the Tool 1/4/5 Python soak utilities."""
from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import fuzz_rules_hypothesis  # noqa: E402
import rules_coverage_report  # noqa: E402
import run_rules_soak  # noqa: E402
import soak_repro  # noqa: E402

CATALOG = {
    "Space Marines": ["gladius", "ironstorm-spearhead"],
    "Necrons": ["awakened-dynasty", "canoptek-court"],
    "Orks": ["war-horde", "green-tide"],
}


class TestBuildJobs(unittest.TestCase):
    def test_rotation_is_deterministic_and_seed_stable(self):
        a = run_rules_soak.build_jobs(6, sorted(CATALOG), CATALOG, "mixed", 1000, True, 1500)
        b = run_rules_soak.build_jobs(6, sorted(CATALOG), CATALOG, "mixed", 1000, True, 1500)
        self.assertEqual(a, b)
        self.assertEqual([j["seed"] for j in a], [1000, 1001, 1002, 1003, 1004, 1005])
        for job in a:
            self.assertNotEqual(job["faction_a"], job["faction_b"])
            self.assertIn(job["detachment_a"], CATALOG[job["faction_a"]])
            self.assertIn(job["detachment_b"], CATALOG[job["faction_b"]])
            self.assertTrue(job["determinism_check"])

    def test_bot_pair_rotation_covers_chaos(self):
        bots = [run_rules_soak._bot_pair("mixed", i) for i in range(4)]
        self.assertIn(("chaos", "chaos"), bots)
        self.assertIn(("heuristic", "heuristic"), bots)
        self.assertEqual(run_rules_soak._bot_pair("chaos", 0), ("chaos", "chaos"))
        self.assertEqual(run_rules_soak._bot_pair("heuristic", 3), ("heuristic", "heuristic"))

    def test_detachment_filter(self):
        jobs = run_rules_soak.build_jobs(4, ["Orks", "Necrons"], CATALOG, "heuristic", 7, False, 100,
                                         detachment_filter=["green-tide", "canoptek-court"])
        for job in jobs:
            if job["faction_a"] == "Orks":
                self.assertEqual(job["detachment_a"], "green-tide")


class TestPartitionMerge(unittest.TestCase):
    def test_partition_round_robin(self):
        jobs = [{"match_id": str(i)} for i in range(10)]
        buckets = run_rules_soak.partition_jobs(jobs, 3)
        self.assertEqual(sum(len(b) for b in buckets), 10)
        self.assertEqual(buckets[0][0]["match_id"], "0")
        self.assertEqual(buckets[1][0]["match_id"], "1")
        self.assertEqual(len(run_rules_soak.partition_jobs(jobs, 99)), 10)

    def test_merge_totals(self):
        merged = run_rules_soak.merge_results([
            {"worker": 0, "error": "", "matches": [{"match_id": "a", "status": "pass", "seed": 2},
                                                    {"match_id": "b", "status": "stall", "seed": 1}]},
            {"worker": 1, "error": "boom", "matches": []},
        ])
        self.assertEqual([m["match_id"] for m in merged["matches"]], ["b", "a"])
        self.assertEqual(merged["totals"], {"pass": 1, "stall": 1})
        self.assertEqual(len(merged["worker_errors"]), 1)


class TestCoverage(unittest.TestCase):
    def _summary(self):
        return {
            "run_id": "test-run",
            "catalog": {"factions": CATALOG},
            "matches": [
                {"status": "pass", "faction_a": "Orks", "detachment_a": "war-horde",
                 "faction_b": "Necrons", "detachment_b": "awakened-dynasty",
                 "command_kinds": {"shoot": 3, "advance-phase": 2},
                 "phases": {"shooting": 3},
                 "triggered_capabilities": ["command-re-roll"]},
                {"status": "stall", "faction_a": "Orks", "detachment_a": "green-tide",
                 "faction_b": "Space Marines", "detachment_b": "gladius",
                 "command_kinds": {"shoot": 1},
                 "phases": {"shooting": 1},
                 "triggered_capabilities": ["fire-overwatch"]},
            ],
        }

    def _registry(self):
        return {"capabilities": {
            "command-re-roll": {"supported": True},
            "fire-overwatch": {"supported": True},
            "deep-strike": {"supported": True},
            "blocked-thing": {"supported": False},
        }}

    def test_build_coverage_counts(self):
        cov = rules_coverage_report.build_coverage(self._summary(), self._registry())
        self.assertEqual(cov["factions_exercised"], 3)
        self.assertEqual(cov["factions_total"], 3)
        self.assertEqual(cov["detachments_exercised"], 4)
        self.assertEqual(cov["detachments_total"], 6)
        self.assertEqual(cov["command_kinds"]["shoot"], 4)
        self.assertEqual(cov["capabilities_hit"], ["command-re-roll", "fire-overwatch"])
        self.assertEqual(cov["capabilities_zero_hit_gaps"], ["deep-strike"])
        self.assertEqual(cov["capabilities_blocked"], 1)

    def test_main_writes_reports(self):
        with tempfile.TemporaryDirectory() as tmp:
            run_dir = Path(tmp) / "run1"
            run_dir.mkdir()
            (run_dir / "summary.json").write_text(json.dumps(self._summary()), encoding="utf-8")
            reg = Path(tmp) / "registry.json"
            reg.write_text(json.dumps(self._registry()), encoding="utf-8")
            rc = rules_coverage_report.main(
                ["--run-dir", str(run_dir), "--registry", str(reg)])
            self.assertEqual(rc, 0)
            cov = json.loads((run_dir / "coverage.json").read_text(encoding="utf-8"))
            self.assertEqual(cov["run_id"], "test-run")
            md = (run_dir / "coverage.md").read_text(encoding="utf-8")
            self.assertIn("Zero-hit capability gaps", md)
            self.assertIn("deep-strike", md)


class TestRepro(unittest.TestCase):
    def _repro(self):
        return {"match_id": "match-0007-seed1007", "seed": 1007,
                "faction_a": "Orks", "faction_b": "Necrons",
                "detachment_a": "war-horde", "detachment_b": "awakened-dynasty",
                "bot_a": "chaos", "bot_b": "heuristic", "status": "stall",
                "determinism_check": True, "max_steps": 1500}

    def test_parse_repro_valid_and_invalid(self):
        with tempfile.TemporaryDirectory() as tmp:
            good = Path(tmp) / "repro.json"
            good.write_text(json.dumps(self._repro()), encoding="utf-8")
            self.assertEqual(soak_repro.parse_repro(good)["seed"], 1007)
            bad = Path(tmp) / "bad.json"
            bad.write_text(json.dumps({"match_id": "x"}), encoding="utf-8")
            with self.assertRaises(ValueError):
                soak_repro.parse_repro(bad)

    def test_build_job_shape(self):
        job = soak_repro.build_job(self._repro(), Path("/tmp/failures"))
        spec = job["matches"][0]
        self.assertEqual(spec["faction_a"], "Orks")
        self.assertTrue(spec["determinism_check"])
        self.assertEqual(job["failures_dir"], str(Path("/tmp/failures")))

    def test_promote_test_skeleton(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = soak_repro.generate_regression_test(
                self._repro(), "Orks vs Necrons stall!", Path(tmp))
            self.assertTrue(path.is_file())
            text = path.read_text(encoding="utf-8")
            self.assertIn("match-0007-seed1007", text)
            self.assertIn("extends SceneTree", text)


class TestHypothesisOptional(unittest.TestCase):
    def test_module_import_safe_without_hypothesis(self):
        self.assertIsInstance(fuzz_rules_hypothesis.hypothesis_available(), bool)
        if not fuzz_rules_hypothesis.hypothesis_available():
            self.assertEqual(fuzz_rules_hypothesis.main([]), 0)


if __name__ == "__main__":
    unittest.main()
