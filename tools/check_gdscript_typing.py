#!/usr/bin/env python3
"""GDScript strict-warning ratchet and typed-boundary gate.

Godot only prints GDScript warnings to the console when they are treated as
errors, so this tool temporarily escalates the tracked warnings in
project.godot, loads every script in one headless manifest run, collects
per-file warning counts, and restores project.godot byte-for-byte.

Tiers (data/dev/typing_ratchet.json):
  * strict_zero_warning_paths: must produce 0 warnings (and pass the typed
    signature static check).
  * legacy_warning_ceiling: total warning count across all other scanned
    scripts must not exceed the recorded ceiling; the ceiling ratchets down
    automatically when the count improves.
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RATCHET_PATH = ROOT / "data" / "dev" / "typing_ratchet.json"
PROJECT_PATH = ROOT / "project.godot"
WARNINGS = [
    "untyped_declaration",
    "unsafe_property_access",
    "unsafe_method_access",
    "unsafe_cast",
    "redundant_await",
    "unused_variable",
]
WARNING_LINE = re.compile(
    r"SCRIPT ERROR: Parse Error: (?P<message>.+?) \(Warning treated as error\.\)"
)
LOCATION_LINE = re.compile(r"at: GDScript::reload \((?P<path>res://[^:]+):(?P<line>\d+)\)")


def _load_ratchet() -> dict:
    if not RATCHET_PATH.exists():
        return {
            "version": 1,
            "tracked_warnings": WARNINGS,
            "strict_zero_warning_paths": [],
            "legacy_warning_ceiling": 0,
        }
    return json.loads(RATCHET_PATH.read_text(encoding="utf-8"))


def _write_ratchet(data: dict) -> None:
    RATCHET_PATH.parent.mkdir(parents=True, exist_ok=True)
    RATCHET_PATH.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")


def _all_script_paths() -> list[str]:
    scripts_dir = ROOT / "scripts"
    return sorted(
        p.relative_to(ROOT).as_posix()
        for p in scripts_dir.rglob("*.gd")
    )


def _escalated_project_text(original: str) -> str:
    text = original
    for name in WARNINGS:
        pattern = re.compile(rf"(?m)^gdscript/warnings/{re.escape(name)}=.*$")
        replacement = f"gdscript/warnings/{name}=2"
        if pattern.search(text):
            text = pattern.sub(replacement, text)
        else:
            text = text.rstrip() + f"\n{replacement}\n"
    # Make sure warnings are enabled in case a profile disabled them.
    if re.search(r"(?m)^gdscript/warnings/enable=", text):
        text = re.sub(r"(?m)^gdscript/warnings/enable=.*$", "gdscript/warnings/enable=true", text)
    else:
        text = text.rstrip() + "\ngdscript/warnings/enable=true\n"
    return text


def _runner_source(paths: list[str]) -> str:
    lines = [
        "extends SceneTree",
        "func _initialize() -> void:",
        "\tvar paths: Array[String] = [",
    ]
    for path in paths:
        lines.append(f"\t\t\"{path}\",")
    lines.extend([
        "\t]",
        "\tfor path: String in paths:",
        "\t\tvar loaded: Resource = load(path)",
        "\t\tif loaded == null:",
        "\t\t\tprinterr(\"TYPING_PROBE_LOAD_FAILED:\" + path)",
        "\tquit(0)",
        "",
    ])
    return "\n".join(lines)


def collect_warnings(godot: str, timeout: int = 300) -> tuple[dict[str, int], list[str]]:
    class_cache = ROOT / ".godot" / "global_script_class_cache.cfg"
    if not class_cache.exists():
        subprocess.run(
            [godot, "--headless", "--path", str(ROOT), "--import", "--quit"],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=timeout,
            check=False,
        )
    paths = _all_script_paths()
    original_bytes = PROJECT_PATH.read_bytes()
    original_text = original_bytes.decode("utf-8")
    runner_text = _runner_source(paths)
    runner_file = Path(tempfile.gettempdir()) / "opentabletop_typing_probe.gd"
    runner_file.write_text(runner_text, encoding="utf-8")
    try:
        PROJECT_PATH.write_text(_escalated_project_text(original_text), encoding="utf-8", newline="")
        proc = subprocess.run(
            [godot, "--headless", "--path", str(ROOT), "--script", str(runner_file)],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=timeout,
        )
        output = (proc.stdout or "") + "\n" + (proc.stderr or "")
    finally:
        PROJECT_PATH.write_bytes(original_bytes)
    counts: dict[str, int] = {}
    hard_errors: list[str] = []
    lines = output.splitlines()
    for index, line in enumerate(lines):
        if "TYPING_PROBE_LOAD_FAILED:" in line:
            hard_errors.append(line.strip())
        if "(Warning treated as error.)" in line:
            # Find the nearest following location line.
            location = None
            for lookahead in range(index + 1, min(index + 4, len(lines))):
                match = LOCATION_LINE.search(lines[lookahead])
                if match:
                    location = match
                    break
            if location is None:
                continue
            path = location.group("path").replace("res://", "")
            counts[path] = counts.get(path, 0) + 1
    # Filter to scripts owned by the repository scan root.
    known = set(paths)
    filtered = {path: count for path, count in counts.items() if path in known}
    return filtered, hard_errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default="godot", help="Path to the Godot 4.7 console executable.")
    parser.add_argument("--no-write", action="store_true", help="Do not ratchet the ceiling file down.")
    parser.add_argument("--json", action="store_true", help="Print machine-readable summary.")
    parser.add_argument("--timeout", type=int, default=300)
    args = parser.parse_args()

    ratchet = _load_ratchet()
    strict_paths: list[str] = list(ratchet.get("strict_zero_warning_paths", []))
    ceiling = int(ratchet.get("legacy_warning_ceiling", 0))
    counts, hard_errors = collect_warnings(args.godot, args.timeout)
    strict_set = set(strict_paths)
    strict_failures = {
        path: count for path, count in sorted(counts.items())
        if path in strict_set and count > 0
    }
    legacy_total = sum(count for path, count in counts.items() if path not in strict_set)
    missing_strict = [path for path in strict_paths if not (ROOT / path).exists()]
    failed = bool(strict_failures or missing_strict or legacy_total > ceiling or hard_errors)
    if not failed and not args.no_write and legacy_total < ceiling:
        ratchet["legacy_warning_ceiling"] = legacy_total
        ratchet["tracked_warnings"] = WARNINGS
        _write_ratchet(ratchet)
        ceiling = legacy_total
    summary = {
        "strict_zero_warning_paths": len(strict_paths),
        "strict_failures": strict_failures,
        "legacy_warning_total": legacy_total,
        "legacy_warning_ceiling": ceiling,
        "missing_strict_paths": missing_strict,
        "hard_errors": hard_errors,
    }
    if args.json:
        print(json.dumps(summary, indent=2))
    else:
        print(f"Strict paths: {len(strict_paths)} (failures: {len(strict_failures)})")
        for path, count in strict_failures.items():
            print(f"  FAIL {path}: {count} warning(s)")
        for path in missing_strict:
            print(f"  FAIL missing strict path: {path}")
        print(f"Legacy warnings: {legacy_total} / ceiling {ceiling}")
        for error in hard_errors:
            print(f"  {error}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
