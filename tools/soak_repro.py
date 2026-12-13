"""Failure-bundle reproducer and regression-test promoter (Tool 5).

    python tools/soak_repro.py .tools/soak-failures/<id>/repro.json --godot /path/to/godot
    python tools/soak_repro.py .tools/soak-failures/<id>/repro.json --promote-test my-regression

Reproduction rebuilds the exact single-match job (seed, factions,
detachments, bot modes, determinism flag) through the same headless runner
and reports whether the recorded status reproduces. The bundle's sibling
`match.otreplay` (when present) opens in the in-game 3D Replay Viewer.
Stdlib-only.
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RUNNER = "res://tools/rules_soak_runner.gd"
REQUIRED_KEYS = ("match_id", "seed", "faction_a", "faction_b", "bot_a", "bot_b")


def parse_repro(path: Path) -> dict:
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    if not isinstance(data, dict):
        raise ValueError("repro bundle is not a JSON object")
    missing = [k for k in REQUIRED_KEYS if k not in data]
    if missing:
        raise ValueError("repro bundle missing keys: %s" % ", ".join(missing))
    return data


def build_job(repro: dict, failures_dir: Path) -> dict:
    return {
        "matches": [{
            "match_id": repro["match_id"],
            "seed": int(repro["seed"]),
            "faction_a": repro["faction_a"],
            "detachment_a": repro.get("detachment_a", ""),
            "faction_b": repro["faction_b"],
            "detachment_b": repro.get("detachment_b", ""),
            "bot_a": repro["bot_a"],
            "bot_b": repro["bot_b"],
            "determinism_check": bool(repro.get("determinism_check", False)),
            "max_steps": int(repro.get("max_steps", 1500)),
            "max_match_seconds": int(repro.get("max_match_seconds", 180)),
            "roster_mode": str(repro.get("roster_mode", "cheapest")),
        }],
        "failures_dir": str(failures_dir),
    }


def reproduce(repro_path: Path, godot: str, timeout: int = 900) -> dict:
    repro = parse_repro(repro_path)
    work = ROOT / ".tools" / "soak-reports" / ("repro-" + str(repro["match_id"]))
    work.mkdir(parents=True, exist_ok=True)
    job_path = work / "job.json"
    out_path = work / "results.json"
    job_path.write_text(json.dumps(
        build_job(repro, ROOT / ".tools" / "soak-failures"), indent=2), encoding="utf-8")
    proc = subprocess.run(
        [godot, "--headless", "--path", str(ROOT), "--script", RUNNER, "--",
         "--job", str(job_path), "--out", str(out_path)],
        capture_output=True, text=True, timeout=timeout)
    (work / "runner.log").write_text(
        "exit=%s\n--- stdout ---\n%s\n--- stderr ---\n%s" % (proc.returncode, proc.stdout, proc.stderr),
        encoding="utf-8")
    result: dict = {}
    if out_path.is_file():
        payload = json.loads(out_path.read_text(encoding="utf-8"))
        matches = payload.get("matches", [])
        result = matches[0] if matches else {}
    expected = str(repro.get("status", ""))
    reproduced = bool(result) and result.get("status") == expected
    return {
        "expected_status": expected,
        "actual_status": result.get("status", ""),
        "reproduced": reproduced,
        "violations": result.get("violations", []),
        "error": result.get("error", ""),
        "result": result,
        "work_dir": str(work),
    }


def _sanitize(name: str) -> str:
    clean = re.sub(r"[^a-z0-9_]+", "_", name.strip().lower()).strip("_")
    if not clean:
        raise ValueError("test name is empty after sanitizing")
    return clean


def generate_regression_test(repro: dict, name: str, tests_dir: Path) -> Path:
    """Write a SceneTree regression skeleton embedding the failure spec.

    The skeleton validates the embedded bundle and prints the soak_repro
    command; extend its `run()` with the minimized scenario steps (see the
    bundle command-history tail) to turn it into a pinpoint unit test.
    """
    clean = _sanitize(name)
    tests_dir = Path(tests_dir)
    tests_dir.mkdir(parents=True, exist_ok=True)
    path = tests_dir / ("test_soak_regression_%s.gd" % clean)
    embedded = json.dumps(repro, indent=2).replace("\\", "\\\\").replace('"""', '\\"""')
    body = '''extends SceneTree
## GENERATED from a soak failure bundle by tools/soak_repro.py --promote-test.
## Skeleton: validates the embedded repro spec. Extend run() with the
## minimized scenario (bundle keeps the last 500 executed commands) and
## assert the recorded status/violations recur:
##   python tools/soak_repro.py <bundle>/repro.json --godot <path>
## Original status: %s
## Original error: %s

const REPRO_JSON := """
%s
"""

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var parsed: Variant = JSON.parse_string(REPRO_JSON)
	check(parsed is Dictionary, "embedded repro JSON parses")
	if parsed is Dictionary:
		for key: String in ["match_id", "seed", "faction_a", "faction_b", "bot_a", "bot_b"]:
			check(parsed.has(key), "repro spec carries " + key)
	print("soak regression skeleton checks: %%d failures" %% failures)
	quit(0 if failures == 0 else 1)
''' % (str(repro.get("status", "")), str(repro.get("error", "")).replace("\n", " ")[:200], embedded)
    path.write_text(body, encoding="utf-8")
    return path


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("repro", help="path to a failure bundle repro.json")
    parser.add_argument("--godot", default="godot", help="Godot 4.7.2 console binary")
    parser.add_argument("--timeout", type=int, default=900)
    parser.add_argument("--promote-test", default="",
                        help="also generate tests/test_soak_regression_<name>.gd")
    parser.add_argument("--tests-dir", default=str(ROOT / "tests"))
    args = parser.parse_args(argv)

    repro_path = Path(args.repro)
    try:
        repro = parse_repro(repro_path)
    except (OSError, ValueError) as exc:
        print("invalid repro bundle: %s" % exc, file=sys.stderr)
        return 2
    if args.promote_test:
        try:
            written = generate_regression_test(repro, args.promote_test, Path(args.tests_dir))
        except ValueError as exc:
            print(str(exc), file=sys.stderr)
            return 2
        print("promoted regression skeleton: %s" % written)
    if not args.promote_test:
        pass
    outcome = reproduce(repro_path, args.godot, args.timeout)
    print("expected=%s actual=%s reproduced=%s" % (
        outcome["expected_status"], outcome["actual_status"], outcome["reproduced"]))
    for violation in outcome["violations"][:5]:
        print("  violation: %s" % violation)
    if outcome["error"]:
        print("  error: %s" % outcome["error"][:200])
    print("work dir: %s" % outcome["work_dir"])
    bundle_dir = repro_path.parent
    if (bundle_dir / "match.otreplay").is_file():
        print("replay bundle: %s (open in History > Replay Viewer)" % (bundle_dir / "match.otreplay"))
    return 0 if outcome["reproduced"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
