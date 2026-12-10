"""Optional Hypothesis property fuzzer + shrinker for the soak suite (Tool 5).

Generates (faction_a, detachment_a, faction_b, detachment_b, seed) match
specs, runs each as a single-match headless soak job, and lets Hypothesis
shrink any failing spec to the smallest reproducing case. `hypothesis` is
OPTIONAL: when it is not installed this tool prints an install hint and
exits 0; the core soak tools never depend on it.

    pip install hypothesis
    python tools/fuzz_rules_hypothesis.py --godot /path/to/godot --max-examples 25
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RUNNER = "res://tools/rules_soak_runner.gd"


def hypothesis_available() -> bool:
    try:
        import hypothesis  # noqa: F401
        return True
    except ImportError:
        return False


def load_catalog(path: Path) -> dict:
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    factions = data.get("factions", data)
    if not isinstance(factions, dict) or not factions:
        raise ValueError("catalog file holds no factions: %s" % path)
    return factions


def ensure_catalog(godot: str, catalog_path: Path, timeout: int = 300) -> dict:
    if catalog_path.is_file():
        return load_catalog(catalog_path)
    catalog_path.parent.mkdir(parents=True, exist_ok=True)
    proc = subprocess.run(
        [godot, "--headless", "--path", str(ROOT), "--script", RUNNER, "--",
         "--list-catalog", str(catalog_path)],
        capture_output=True, text=True, timeout=timeout)
    if proc.returncode != 0 or not catalog_path.is_file():
        raise RuntimeError("catalog dump failed (exit %s)" % proc.returncode)
    return load_catalog(catalog_path)


def run_single(godot: str, spec: dict, timeout: int = 600) -> dict:
    work = ROOT / ".tools" / "soak-reports" / ("hypothesis-" + spec["match_id"])
    work.mkdir(parents=True, exist_ok=True)
    job_path = work / "job.json"
    out_path = work / "results.json"
    job_path.write_text(json.dumps(
        {"matches": [spec], "failures_dir": str(ROOT / ".tools" / "soak-failures")}, indent=2),
        encoding="utf-8")
    proc = subprocess.run(
        [godot, "--headless", "--path", str(ROOT), "--script", RUNNER, "--",
         "--job", str(job_path), "--out", str(out_path)],
        capture_output=True, text=True, timeout=timeout)
    if proc.returncode != 0 or not out_path.is_file():
        return {"status": "runner_error", "error": "exit %s" % proc.returncode}
    payload = json.loads(out_path.read_text(encoding="utf-8"))
    matches = payload.get("matches", [])
    return matches[0] if matches else {"status": "runner_error", "error": "no result"}


def fuzz(godot: str, catalog: dict, max_examples: int, seed_start: int,
         determinism: bool = False, timeout: int = 600) -> int:
    from hypothesis import assume, given, settings
    from hypothesis import strategies as st

    factions = sorted(catalog.keys())
    last_spec: dict = {}

    @settings(max_examples=max_examples, deadline=None, suppress_health_check=True)
    @given(fa=st.sampled_from(factions), fb=st.sampled_from(factions),
           da_idx=st.integers(0, 64), db_idx=st.integers(0, 64),
           seed=st.integers(1, 1_000_000))
    def _check(fa: str, fb: str, da_idx: int, db_idx: int, seed: int) -> None:
        assume(fa != fb)
        dets_a = catalog.get(fa) or [""]
        dets_b = catalog.get(fb) or [""]
        spec = {
            "match_id": "hyp-seed%d" % (seed_start + seed),
            "seed": seed_start + seed,
            "faction_a": fa, "detachment_a": dets_a[da_idx % len(dets_a)],
            "faction_b": fb, "detachment_b": dets_b[db_idx % len(dets_b)],
            "bot_a": "chaos", "bot_b": "chaos",
            "determinism_check": bool(determinism),
            "max_steps": 1500,
        }
        last_spec.clear()
        last_spec.update(spec)
        result = run_single(godot, spec, timeout=timeout)
        assert result.get("status") == "pass", "soak status %r for %r" % (result.get("status"), spec)

    try:
        _check()
    except AssertionError:
        repro = dict(last_spec)
        repro.update({"schema_version": 1, "status": "hypothesis_failure",
                      "error": "shrunk falsifying example; see seed/factions",
                      "violations": []})
        out_dir = ROOT / ".tools" / "soak-failures" / ("hypothesis-" + repro.get("match_id", "case"))
        out_dir.mkdir(parents=True, exist_ok=True)
        (out_dir / "repro.json").write_text(json.dumps(repro, indent=2), encoding="utf-8")
        print("FAILING CASE shrunk to: %s" % json.dumps(repro, sort_keys=True))
        print("minimal repro written to %s" % (out_dir / "repro.json"))
        return 1
    print("hypothesis fuzz passed: %d examples" % max_examples)
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--max-examples", type=int, default=25)
    parser.add_argument("--seed-start", type=int, default=5000)
    parser.add_argument("--determinism", action="store_true")
    parser.add_argument("--catalog", default=str(ROOT / ".tools" / "soak-catalog.json"))
    parser.add_argument("--timeout", type=int, default=600)
    args = parser.parse_args(argv)
    if not hypothesis_available():
        print("hypothesis is not installed; the soak fuzzer is optional.")
        print("install it with: pip install hypothesis")
        print("core tools (run_rules_soak / coverage / repro) need no extra packages.")
        return 0
    try:
        catalog = ensure_catalog(args.godot, Path(args.catalog))
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as exc:
        print("catalog unavailable: %s" % exc, file=sys.stderr)
        return 2
    return fuzz(args.godot, catalog, args.max_examples, args.seed_start,
                determinism=args.determinism, timeout=args.timeout)


if __name__ == "__main__":
    raise SystemExit(main())
