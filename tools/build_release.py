"""Reproducible release packaging for Windows, Linux, and clean demo packs.

Stages the clean project tree via tools/verify.py (excluding third-party exports,
tests, tools, docs, and local model caches), runs Godot import and tactical smoke
verification, exports the target artifact, packages deterministic archives, and
writes SHA256SUMS.txt + build-manifest.json.
"""
from __future__ import annotations

import argparse
from datetime import datetime, timezone
import gzip
import hashlib
import io
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile
import zipfile

from verify import ROOT, Runner, stage

FORBIDDEN_ARCHIVE_PREFIXES = ("tests/", "tools/", "docs/", ".tools/", "data/imported/")
FIXED_ZIP_TIME = (2026, 1, 1, 0, 0, 0)
RELEASE_DOC_FILES: tuple[tuple[str, str], ...] = (
    ("LICENSE", "LICENSE"),
    ("README.md", "README.md"),
    ("QUICKSTART.md", "QUICKSTART.md"),
    ("assets/ui/icons/dataslate/ATTRIBUTION.md", "LICENSES/ICONS-ATTRIBUTION.md"),
    ("assets/fonts/ATTRIBUTION.md", "LICENSES/FONTS-ATTRIBUTION.md"),
    ("assets/fonts/OFL.txt", "LICENSES/OFL.txt"),
)


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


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


def check_staged_hygiene(project_dir: Path) -> list[str]:
    violations: list[str] = []
    for rel_prefix in ("data/imported", "tests", "tools", "docs", ".tools"):
        candidate = project_dir / rel_prefix
        if rel_prefix == "docs":
            for child in candidate.rglob("*") if candidate.is_dir() else ():
                if child.is_file() and child.relative_to(project_dir).as_posix() != "docs/wahapedia-keyword-context.json":
                    violations.append(child.relative_to(project_dir).as_posix())
        elif rel_prefix == "data/imported" and candidate.exists():
            violations.append("data/imported")
    return violations


def write_deterministic_zip(source_files: list[tuple[Path, str]], archive_path: Path) -> list[str]:
    entries: list[str] = []
    with zipfile.ZipFile(archive_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for src, arcname in sorted(source_files, key=lambda item: item[1]):
            norm_name = arcname.replace("\\", "/")
            info = zipfile.ZipInfo(norm_name, date_time=FIXED_ZIP_TIME)
            info.external_attr = 0o100755 << 16 if norm_name.endswith((".exe", ".x86_64")) else 0o100644 << 16
            zf.writestr(info, src.read_bytes())
            entries.append(norm_name)
    return entries


def write_deterministic_targz(source_files: list[tuple[Path, str]], archive_path: Path) -> list[str]:
    entries: list[str] = []
    with archive_path.open("wb") as raw_file, gzip.GzipFile(
        filename="", mode="wb", compresslevel=6, fileobj=raw_file, mtime=0
    ) as gz_file, tarfile.open(fileobj=gz_file, mode="w") as tf:
        for src, arcname in sorted(source_files, key=lambda item: item[1]):
            norm_name = arcname.replace("\\", "/")
            info = tarfile.TarInfo(norm_name)
            data = src.read_bytes()
            info.size = len(data)
            info.mtime = 0
            info.uid = 0
            info.gid = 0
            info.uname = "root"
            info.gname = "root"
            info.mode = 0o755 if norm_name.endswith(".x86_64") else 0o644
            tf.addfile(info, io.BytesIO(data))
            entries.append(norm_name)
    return entries


def _write_pack_smoke_script(path: Path) -> None:
    path.write_text(
        """extends SceneTree
const UiText = preload("res://scripts/ui/ui_text.gd")
const MapObjectCatalog = preload("res://scripts/edition_11/map_object_catalog.gd")
func _initialize() -> void:
\tcall_deferred("run")
func run() -> void:
\tUiText.set_locale("en")
\tvar en_ok := UiText.t("UI_MENU_NEW_MATCH") == "New match"
\tUiText.set_locale("pt_BR")
\tvar pt_ok := UiText.t("UI_MENU_NEW_MATCH") == "Nova partida" and "Warlord" in UiText.t("UI_DECISION_SETUP_PREP")
\tUiText.set_locale("en")
\tvar catalog_ok := MapObjectCatalog.all_entries().size() >= 12
\tvar game = load("res://scenes/main.tscn").instantiate()
\troot.add_child(game)
\tgame._start_guided_first_session()
\tfor _wait in range(600):
\t\tif game.guided_first_session or game.combat_enabled or game.local_visuals_ready_for_launch: break
\t\tawait process_frame
\tif not game.combat_enabled and game.local_visual_preflight_pending:
\t\tgame.model_imports.automatic_finished.emit(0, 0, "Demo build: no local models to prepare.")
\t\tfor _wait in range(240):
\t\t\tif game.combat_enabled or game.local_visuals_ready_for_launch: break
\t\t\tawait process_frame
\tif not game.combat_enabled and game.local_visuals_ready_for_launch:
\t\tgame._start_saved_match(true, true)
\t\tfor _wait in range(240):
\t\t\tif game.combat_enabled: break
\t\t\tawait process_frame
\tvar ok: bool = en_ok and pt_ok and catalog_ok and bool(game.combat_enabled) and bool(game.guided_first_session)
\tprint("Release pack smoke: %s (en=%s pt_BR=%s map_catalog=%s combat=%s)" % ["PASS" if ok else "FAIL", en_ok, pt_ok, catalog_ok, game.combat_enabled])
\tif game.model_imports != null:
\t\tvar pending_worker: Variant = game.model_imports.preview_worker
\t\tif pending_worker != null and pending_worker.is_started(): pending_worker.wait_to_finish()
\t\tgame.model_imports.preview_worker = null
\t\tgame.model_imports.visual_preparation_busy = false
\t\tawait process_frame
\t\tawait process_frame
\tgame.free()
\tawait process_frame
\tquit(0 if ok else 1)
""",
        encoding="utf-8",
    )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    parser.add_argument("--target", choices=("pack", "windows", "linux", "macos"), default="pack")
    parser.add_argument("--version", default="")
    parser.add_argument("--templates", type=Path, help="Directory containing Godot 4.7.2 native export templates")
    parser.add_argument("--out-dir", type=Path, help="Output directory for release artifacts and checksums")
    parser.add_argument("--sign-cmd", default=os.environ.get("OPENTABLETOP_SIGN_CMD", ""), help="Optional external signing command accepting {artifact} placeholder")
    parser.add_argument("--timeout", type=float, default=300, help="Seconds per Godot invocation")
    args = parser.parse_args()
    if args.timeout <= 0:
        parser.error("--timeout must be positive")
    engine = shutil.which(args.godot)
    if not engine:
        parser.error("Godot not found; pass --godot /path/to/godot")
    version = args.version.strip() or git_revision()
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    work_dir = ROOT / ".tools/verification" / f"release-{args.target}-{stamp}"
    work_dir.mkdir(parents=True, exist_ok=True)
    out_dir = (args.out_dir or work_dir).resolve()
    out_dir.mkdir(parents=True, exist_ok=True)

    project = stage(work_dir, "demo")
    hygiene_violations = check_staged_hygiene(project)
    if hygiene_violations:
        print("Staged hygiene check failed:", hygiene_violations, file=sys.stderr)
        return 1

    runner = Runner(str(Path(engine).resolve()), project, work_dir, args.timeout)
    preset = {"windows": "Windows Demo", "linux": "Linux Demo", "macos": "macOS Universal"}.get(args.target, "Windows Demo")
    if args.target != "pack":
        native = {"windows": "windows_release_x86_64.exe", "linux": "linux_release.x86_64", "macos": "macos.zip"}[args.target]
        if args.templates:
            template = args.templates.resolve() / native
        elif os.name == "nt":
            template = Path(os.environ.get("APPDATA", str(Path.home() / "AppData/Roaming"))) / "Godot/export_templates/4.7.2.stable" / native
        elif sys.platform == "darwin":
            template = (Path.home() / "Library/Application Support/Godot/export_templates/4.7.2.stable") / native
        else:
            template = (Path(os.environ.get("XDG_DATA_HOME", str(Path.home() / ".local/share"))) / "godot/export_templates/4.7.2.stable") / native
        if not template.is_file():
            parser.error(f"Missing {template}; install matching export templates or pass --templates DIRECTORY")
        configuration = project / "export_presets.cfg"
        section = {"windows": "[preset.0.options]", "linux": "[preset.1.options]", "macos": "[preset.2.options]"}[args.target]
        current = ""
        lines = []
        for line in configuration.read_text(encoding="utf-8").splitlines():
            if line.startswith("["):
                current = line
            if current == section and (line.startswith("custom_template/release=") or line.startswith("custom_template/debug=")):
                key = line.split("=", 1)[0]
                line = key + "=" + json.dumps(template.as_posix())
            lines.append(line)
        configuration.write_text("\n".join(lines) + "\n", encoding="utf-8")

    suffix = {"pack": ".pck", "windows": ".exe", "linux": ".x86_64", "macos": ".zip"}[args.target]
    raw_output = work_dir / ("open-tabletop" + suffix)
    runner.run(
        "import",
        [runner.engine, "--headless", "--path", str(project), "--log-file", str(work_dir / "import.engine.log"), "--editor", "--import"],
    )
    if runner.results[-1]["status"] == "passed":
        runner.run("tactical-smoke", runner.command("tactical-smoke", "test_tactical_training"))
    if runner.results[-1]["status"] == "passed":
        runner.run("localization-smoke", runner.command("localization-smoke", "test_ui_localization"))
    if runner.results[-1]["status"] == "passed":
        runner.run(
            "export",
            [
                runner.engine,
                "--headless",
                "--path",
                str(project),
                "--log-file",
                str(work_dir / "export.engine.log"),
                "--export-pack" if args.target == "pack" else "--export-release",
                preset,
                str(raw_output),
            ],
        )
    if runner.results[-1]["status"] == "passed" and raw_output.is_file() and args.target == "pack":
        runner.run(
            "exported-startup",
            [runner.engine, "--headless", "--path", str(project), "--main-pack", str(raw_output), "--log-file", str(work_dir / "exported.engine.log"), "--quit-after", "5"],
        )
        if runner.results[-1]["status"] == "passed":
            smoke_script = work_dir / "release_pack_smoke.gd"
            _write_pack_smoke_script(smoke_script)
            runner.run(
                "release-pack-smoke",
                [runner.engine, "--headless", "--main-pack", str(raw_output), "--script", str(smoke_script), "--log-file", str(work_dir / "release-pack-smoke.engine.log")],
            )

    success = raw_output.is_file() and all(result["status"] == "passed" for result in runner.results)
    final_artifact = raw_output
    archive_entries: list[str] = []
    if success:
        bundle_files: list[tuple[Path, str]] = [(raw_output, raw_output.name)]
        for rel_src, arc_dest in RELEASE_DOC_FILES:
            extra = ROOT / rel_src
            if extra.is_file():
                bundle_files.append((extra, arc_dest))
        if args.target == "windows":
            final_artifact = out_dir / f"open-tabletop-{version}-windows-x86_64.zip"
            archive_entries = write_deterministic_zip(bundle_files, final_artifact)
        elif args.target == "linux":
            final_artifact = out_dir / f"open-tabletop-{version}-linux-x86_64.tar.gz"
            archive_entries = write_deterministic_targz(bundle_files, final_artifact)
        elif args.target == "macos":
            final_artifact = out_dir / f"open-tabletop-{version}-macos-universal.zip"
            if raw_output.resolve() != final_artifact.resolve():
                shutil.copy2(raw_output, final_artifact)
            with zipfile.ZipFile(final_artifact, "a", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
                existing = set(zf.namelist())
                for src, arcname in bundle_files[1:]:
                    norm_name = arcname.replace("\\", "/")
                    if norm_name in existing:
                        continue
                    info = zipfile.ZipInfo(norm_name, date_time=FIXED_ZIP_TIME)
                    info.external_attr = 0o100644 << 16
                    zf.writestr(info, src.read_bytes())
                archive_entries = sorted(zf.namelist())
        else:
            final_artifact = out_dir / f"open-tabletop-{version}-demo.pck"
            if raw_output.resolve() != final_artifact.resolve():
                shutil.copy2(raw_output, final_artifact)
            archive_entries = [final_artifact.name]

    signed = False
    if success and args.sign_cmd.strip():
        sign_cmdline = args.sign_cmd.replace("{artifact}", str(final_artifact))
        rc = subprocess.run(sign_cmdline, shell=True, cwd=out_dir).returncode
        if rc != 0:
            print(f"Release signing command failed (exit {rc}).", file=sys.stderr)
            return 1
        signed = True

    artifact_sha256 = sha256_file(final_artifact) if success and final_artifact.is_file() else ""
    checksums_path = out_dir / f"SHA256SUMS-{args.target}.txt"
    if artifact_sha256:
        checksums_path.write_text(f"{artifact_sha256}  {final_artifact.name}\n", encoding="utf-8")

    manifest = {
        "schema_version": 1,
        "version": version,
        "target": args.target,
        "godot_version": "4.7.2-stable",
        "git_revision": git_revision(),
        "built_at_utc": datetime.now(timezone.utc).isoformat(),
        "artifact": final_artifact.name if success else "",
        "sha256": artifact_sha256,
        "signed": signed,
        "archive_entries": archive_entries,
        "hygiene_clean": not hygiene_violations and not any(e.startswith(FORBIDDEN_ARCHIVE_PREFIXES) for e in archive_entries),
        "results": runner.results,
    }
    manifest_path = out_dir / f"build-manifest-{args.target}.json"
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(("Built release artifact:" if success else "Release build failed:"), final_artifact if success else work_dir)
    return 0 if success and manifest["hygiene_clean"] else 1


if __name__ == "__main__":
    sys.exit(main())
