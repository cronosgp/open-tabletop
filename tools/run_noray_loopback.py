#!/usr/bin/env python3
"""Run the offline Noray Room Code loopback suite in a headless Godot project.

Performs a one-time headless import so the real main scene and its UI resources
load cleanly in a fresh CI checkout, then runs the standalone orchestrator which
covers direct NAT punch, spectator admission, Room Code reconnect and forced UDP
relay fallback against tools/mock_noray_server.py.
"""
from __future__ import annotations

import argparse
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    parser.add_argument("--timeout", type=int, default=600)
    args = parser.parse_args()

    import_snapshots = {
        path: path.read_bytes()
        for path in ROOT.rglob("*.import")
        if ".godot" not in path.parts and ".tools" not in path.parts
    }
    uid_snapshots = {
        path for path in ROOT.rglob("*.uid")
        if ".godot" not in path.parts and ".tools" not in path.parts
    }
    try:
        import_run = subprocess.run(
            [args.godot, "--headless", "--path", str(ROOT), "--import"],
            cwd=str(ROOT),
            timeout=args.timeout,
        )
        if import_run.returncode != 0:
            return import_run.returncode
        suite = subprocess.run(
            [
                args.godot,
                "--headless",
                "--path",
                str(ROOT),
                "--script",
                "res://tests/test_noray_transport_network.gd",
            ],
            cwd=str(ROOT),
            timeout=args.timeout,
        )
        return suite.returncode
    finally:
        for path, original in import_snapshots.items():
            if path.is_file() and path.read_bytes() != original:
                path.write_bytes(original)
        for path in ROOT.rglob("*.uid"):
            if ".godot" not in path.parts and ".tools" not in path.parts and path not in uid_snapshots:
                path.unlink(missing_ok=True)


if __name__ == "__main__":
    sys.exit(main())
