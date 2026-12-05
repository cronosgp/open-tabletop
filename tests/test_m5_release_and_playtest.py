"""Tests for M5 release packaging hygiene and multi-matchup playtest tools."""
import importlib.util
from pathlib import Path
import sys
import tempfile
import unittest
import zipfile

ROOT = Path(__file__).resolve().parents[1]
TOOLS_DIR = ROOT / "tools"
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))


def _load(name: str, rel: str):
    spec = importlib.util.spec_from_file_location(name, ROOT / rel)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


build_release = _load("build_release", "tools/build_release.py")
run_playtest = _load("run_playtest", "tools/run_playtest.py")
validate_playtest = _load("validate_playtest", "tools/validate_playtest.py")


class M5ReleaseAndPlaytestTests(unittest.TestCase):
    @staticmethod
    def _valid_record(matchup: str, outcomes=None, crashes: str = "0") -> str:
        outcomes = outcomes or {}
        lines = [
            "# M5 Human Playtest Session Record",
            "",
            "Date: 2026-12-03 22:00:00 UTC",
            "Code revision: abc123def456",
            f"Matchup: {matchup}",
            "Matchup scope: Test scope",
            "Mode: shared computer or direct LAN, human players",
            "OS: Windows 11",
            "Godot version: 4.7.2.stable",
            "Window size: 1920x1080",
            "UI scale: 100%",
            "Locale: en",
            f"Crashes or deadlocks: {crashes}",
            "",
            "| Gate | Outcome | Notes |",
            "|---|---|---|",
        ]
        for gate in run_playtest.REQUIRED_GATES:
            lines.append(f"| {gate} | {outcomes.get(gate, 'pass')} | Verified during 5-round human session |")
        return "\n".join(lines) + "\n"

    def test_deterministic_zip_reproduces_identical_sha256(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            sample = tmp_path / "demo.txt"
            sample.write_text("open tabletop release payload", encoding="utf-8")
            zip_a = tmp_path / "a.zip"
            zip_b = tmp_path / "b.zip"
            entries_a = build_release.write_deterministic_zip([(sample, "demo.txt")], zip_a)
            entries_b = build_release.write_deterministic_zip([(sample, "demo.txt")], zip_b)
            self.assertEqual(entries_a, ["demo.txt"])
            self.assertEqual(entries_b, ["demo.txt"])
            self.assertEqual(build_release.sha256_file(zip_a), build_release.sha256_file(zip_b))
            with zipfile.ZipFile(zip_a, "r") as zf:
                self.assertEqual(zf.namelist(), ["demo.txt"])

    def test_check_staged_hygiene_flags_forbidden_directories(self):
        with tempfile.TemporaryDirectory() as tmp:
            project = Path(tmp)
            (project / "data/imported").mkdir(parents=True)
            violations = build_release.check_staged_hygiene(project)
            self.assertIn("data/imported", violations)

    def test_run_playtest_create_session_writes_all_required_gates(self):
        with tempfile.TemporaryDirectory() as tmp:
            _, record = run_playtest.create_session(
                "marines-vs-necrons-v1",
                run_playtest.PRESET_MATCHUPS["marines-vs-necrons-v1"],
                "4.7.2.stable",
                base_dir=Path(tmp),
            )
            text = record.read_text(encoding="utf-8")
            for gate in run_playtest.REQUIRED_GATES:
                self.assertIn(f"| {gate} | | |", text)

    def test_validate_playtest_milestone_requires_three_distinct_passing_matchups(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for idx, matchup in enumerate(["marine-tactical-training-v1", "marines-vs-necrons-v1"]):
                sub = root / f"s{idx}"
                sub.mkdir()
                (sub / "session-record.md").write_text(self._valid_record(matchup), encoding="utf-8")
            code, msgs = validate_playtest.validate_milestone(root, min_matchups=3)
            self.assertEqual(code, 3)
            self.assertTrue(any("at least 3" in m for m in msgs))

            sub3 = root / "s2"
            sub3.mkdir()
            (sub3 / "session-record.md").write_text(self._valid_record("marines-vs-tyranids-v1"), encoding="utf-8")
            code, msgs = validate_playtest.validate_milestone(root, min_matchups=3)
            self.assertEqual(code, 0)
            self.assertTrue(any("3 distinct matchups passed" in m for m in msgs))

    def test_validate_playtest_rejects_placeholder_notes(self):
        with tempfile.TemporaryDirectory() as tmp:
            record = Path(tmp) / "session-record.md"
            text = self._valid_record("marines-vs-necrons-v1").replace(
                "Verified during 5-round human session", "ok", 1
            )
            record.write_text(text, encoding="utf-8")
            code, msgs, _ = validate_playtest.validate_record(record)
            self.assertEqual(code, 2)
            self.assertTrue(any("concrete" in m or "observed evidence" in m for m in msgs))

    def test_export_presets_include_all_runtime_data_dirs(self):
        import configparser

        parser = configparser.ConfigParser()
        parser.read(ROOT / "export_presets.cfg", encoding="utf-8")
        for section in ("preset.0", "preset.1"):
            self.assertTrue(parser.has_section(section), f"Missing {section} in export_presets.cfg")
            include_filter = parser.get(section, "include_filter").strip('"')
            exclude_filter = parser.get(section, "exclude_filter").strip('"')
            for pattern in (
                "data/packs/demo/*.json",
                "data/edition_11/*.json",
                "data/battlefields/*.json",
                "data/locales/*",
            ):
                self.assertIn(pattern, include_filter, f"{section} missing include_filter {pattern}")
            for pattern in ("tests/*", "tools/*", "docs/*", ".tools/*", "data/imported/*"):
                self.assertIn(pattern, exclude_filter, f"{section} missing exclude_filter {pattern}")


if __name__ == "__main__":
    unittest.main()
