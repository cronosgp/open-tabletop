"""Regression checks for M12-C localization tooling and cross-platform release presets."""
import configparser
import importlib.util
from pathlib import Path
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]

loc_spec = importlib.util.spec_from_file_location("localization_tool", ROOT / "tools/localization_tool.py")
localization_tool = importlib.util.module_from_spec(loc_spec)
loc_spec.loader.exec_module(localization_tool)

rel_spec = importlib.util.spec_from_file_location("build_release", ROOT / "tools/build_release.py")
build_release = importlib.util.module_from_spec(rel_spec)
rel_spec.loader.exec_module(build_release)


class ReleaseAndLocalizationToolingTests(unittest.TestCase):
    def test_localization_audit_reports_100_percent_for_en_and_pt_br(self):
        report = localization_tool.audit_catalog()
        self.assertTrue(report["ok"], f"Localization audit reported errors: {report['errors']}")
        self.assertEqual(report["errors"], [])
        self.assertEqual(report["coverage"]["en"]["percent"], 100.0)
        self.assertEqual(report["coverage"]["pt_BR"]["percent"], 100.0)

    def test_extract_keys_finds_zero_missing_script_keys(self):
        report = localization_tool.extract_script_keys(ROOT / "scripts")
        self.assertTrue(report["ok"], f"Missing UI keys referenced in scripts/: {report['missing_keys']}")
        self.assertGreater(report["defined_count"], 150)

    def test_generate_template_creates_contributor_csv(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp) / "es_template.csv"
            localization_tool.generate_template("es", out)
            self.assertTrue(out.is_file())
            lines = out.read_text(encoding="utf-8").splitlines()
            self.assertEqual(lines[0], "keys,en,es")
            self.assertGreater(len(lines), 150)

    def test_export_presets_include_windows_linux_and_macos_with_hygiene_exclusions(self):
        cfg = configparser.RawConfigParser()
        cfg.read(ROOT / "export_presets.cfg", encoding="utf-8")
        self.assertEqual(cfg.get("preset.0", "name").strip('"'), "Windows Demo")
        self.assertEqual(cfg.get("preset.1", "name").strip('"'), "Linux Demo")
        self.assertEqual(cfg.get("preset.2", "name").strip('"'), "macOS Universal")
        self.assertEqual(cfg.get("preset.2", "platform").strip('"'), "macOS")
        for sec in ("preset.0", "preset.1", "preset.2"):
            excl = cfg.get(sec, "exclude_filter").strip('"')
            for forbidden in ("tests/*", "tools/*", "docs/*", "data/imported/*"):
                self.assertIn(forbidden, excl)

    def test_release_workflow_matrix_covers_windows_linux_and_macos(self):
        wf = (ROOT / ".github/workflows/release-builds.yml").read_text(encoding="utf-8")
        for os_name in ("windows-latest", "ubuntu-latest", "macos-latest"):
            self.assertIn(os_name, wf)
        self.assertIn("localization_tool.py audit", wf)
        self.assertIn("build_release.py", wf)

    def test_write_deterministic_targz_is_reproducible_with_zero_mtime(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            sample = tmp_path / "open-tabletop.x86_64"
            sample.write_bytes(b"#!/bin/sh\necho ok\n")
            readme = tmp_path / "README.md"
            readme.write_text("Open Tabletop\n", encoding="utf-8")
            archive_a = tmp_path / "a.tar.gz"
            archive_b = tmp_path / "b.tar.gz"
            entries_a = build_release.write_deterministic_targz(
                [(readme, "README.md"), (sample, "open-tabletop.x86_64")], archive_a
            )
            entries_b = build_release.write_deterministic_targz(
                [(sample, "open-tabletop.x86_64"), (readme, "README.md")], archive_b
            )
            self.assertEqual(entries_a, ["README.md", "open-tabletop.x86_64"])
            self.assertEqual(entries_a, entries_b)
            self.assertEqual(archive_a.read_bytes(), archive_b.read_bytes())

    def test_project_enables_etc2_astc_for_macos_universal_export(self):
        project_txt = (ROOT / "project.godot").read_text(encoding="utf-8")
        self.assertIn("textures/vram_compression/import_etc2_astc=true", project_txt)

    def test_project_branding_version_and_app_icon_are_configured(self):
        project_txt = (ROOT / "project.godot").read_text(encoding="utf-8")
        self.assertIn('config/name="Open Tabletop"', project_txt)
        self.assertNotIn("Prototype", project_txt)
        self.assertIn('config/version="0.1.0"', project_txt)
        self.assertIn('config/icon="res://assets/ui/app_icon.png"', project_txt)
        self.assertTrue((ROOT / "assets/ui/app_icon.png").is_file())

    def test_release_doc_files_include_ofl_and_quickstart(self):
        arc_names = [dest for _, dest in build_release.RELEASE_DOC_FILES]
        for expected in (
            "LICENSE",
            "README.md",
            "QUICKSTART.md",
            "LICENSES/ICONS-ATTRIBUTION.md",
            "LICENSES/FONTS-ATTRIBUTION.md",
            "LICENSES/OFL.txt",
        ):
            self.assertIn(expected, arc_names)
        for rel_src, _ in build_release.RELEASE_DOC_FILES:
            if rel_src.startswith("assets/") or (ROOT / ".git").exists():
                self.assertTrue((ROOT / rel_src).is_file(), f"Missing release doc source: {rel_src}")
        self.assertEqual(len(arc_names), len(set(arc_names)))


if __name__ == "__main__":
    unittest.main()
