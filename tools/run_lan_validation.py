"""Isolated helper for running the cross-machine LAN validation exercise on two computers."""
import argparse
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import platform
import re
import shutil
import socket
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
FINAL_HASH_RE = re.compile(r"FINAL STATE SHA-256 \(canonical\):\s*([0-9a-fA-F]{64})")


def detect_lan_ipv4() -> list[str]:
    candidates: list[str] = []
    try:
        hostname = socket.gethostname()
        for info in socket.getaddrinfo(hostname, None, socket.AF_INET):
            ip = info[4][0]
            if not ip.startswith(("127.", "0.", "169.254.")) and ip not in candidates:
                candidates.append(ip)
    except OSError:
        pass
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
            sock.connect(("192.0.2.1", 80))
            ip = sock.getsockname()[0]
            if not ip.startswith(("127.", "0.", "169.254.")) and ip not in candidates:
                candidates.insert(0, ip)
    except OSError:
        pass
    return candidates


def git_revision() -> str:
    try:
        out = subprocess.check_output(
            ["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, text=True, stderr=subprocess.DEVNULL
        )
        return out.strip()
    except (OSError, subprocess.CalledProcessError):
        return "unknown"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--role", choices=("host", "client"), required=True)
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    parser.add_argument("--host-address", default="", help="Host LAN IPv4 address (required for --role client)")
    parser.add_argument("--tactical", action="store_true", help="Run tactical profile instead of mirror")
    parser.add_argument("--output", default="", help="Optional JSON report path")
    args = parser.parse_args()

    if args.role == "client" and not args.host_address.strip():
        parser.error("--host-address is required when --role client")

    lan_ips = detect_lan_ipv4()
    if args.role == "host":
        suggested_ip = lan_ips[0] if lan_ips else "<host-lan-ip>"
        print(f"Detected LAN IPv4: {', '.join(lan_ips) if lan_ips else 'none'}")
        tactical_flag = " --tactical" if args.tactical else ""
        print(
            "On Machine B (client), run:\n"
            f"  python tools/run_lan_validation.py --role client --godot <path-to-godot> --host-address {suggested_ip}{tactical_flag}"
        )
        print("Ensure UDP port 24560 is allowed inbound on this host's firewall.", flush=True)

    with tempfile.TemporaryDirectory(prefix=f"opentabletop-lan-{args.role}-") as tmp_dir:
        profile_root = Path(tmp_dir)
        env = dict(os.environ)
        env["APPDATA"] = str(profile_root / "appdata")
        env["LOCALAPPDATA"] = str(profile_root / "localappdata")
        env["XDG_DATA_HOME"] = str(profile_root / "xdg_data")
        env["XDG_CONFIG_HOME"] = str(profile_root / "xdg_config")
        for key in ("APPDATA", "LOCALAPPDATA", "XDG_DATA_HOME", "XDG_CONFIG_HOME"):
            Path(env[key]).mkdir(parents=True, exist_ok=True)

        log_dir = ROOT / ".tools"
        log_dir.mkdir(parents=True, exist_ok=True)
        stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
        engine_log = log_dir / f"lan-validation-{args.role}-{stamp}.engine.log"

        cmd = [
            args.godot,
            "--headless",
            "--path",
            str(ROOT),
            "--log-file",
            str(engine_log),
            "--script",
            "tests/test_current_reference_match_network.gd",
            "--",
            "--host-test" if args.role == "host" else "--client-test",
            "--cross-machine-test",
        ]
        if args.role == "client":
            cmd.append(f"--host-address={args.host_address.strip()}")
        if args.tactical:
            cmd.append("--tactical-profile-test")

        proc = subprocess.Popen(cmd, cwd=ROOT, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        captured: list[str] = []
        assert proc.stdout is not None
        for line in proc.stdout:
            print(line, end="", flush=True)
            captured.append(line)
        code = proc.wait()
        output_text = "".join(captured)
        hash_match = FINAL_HASH_RE.search(output_text)
        final_hash = hash_match.group(1) if hash_match else ""

        report = {
            "role": args.role,
            "utc_completed": datetime.now(timezone.utc).isoformat(),
            "hostname": socket.gethostname(),
            "platform": platform.platform(),
            "git_revision": git_revision(),
            "godot_executable": args.godot,
            "tactical_profile": args.tactical,
            "host_address": args.host_address.strip() if args.role == "client" else (lan_ips[0] if lan_ips else ""),
            "exit_code": code,
            "final_state_sha256": final_hash,
            "engine_log": str(engine_log),
        }
        report_path = Path(args.output) if args.output else (log_dir / f"lan-validation-{args.role}-{stamp}.json")
        report_path.parent.mkdir(parents=True, exist_ok=True)
        report_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
        print(f"\nSaved LAN validation report: {report_path}")
        if final_hash:
            print(f"Compare FINAL STATE SHA-256 across both machines: {final_hash}")
        return code


if __name__ == "__main__":
    sys.exit(main())
