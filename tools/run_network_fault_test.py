"""Network fault-injection test (industry item #4).

1. Starts a Python UDP echo target and runs it through
   tools/udp_fault_proxy.py with 80ms +/- 30ms latency/jitter, 3% loss,
   5% reorder and a forced mid-stream blackout; asserts delivery/latency/
   blackout behavior from observed packet timings.
2. Runs the existing Godot M11 LAN/RPC suite headless, which asserts
   CommandEnvelope duplicate rejection, ReconnectCoordinator recovery and
   host/guest state-hash equality in-process.

Usage: python tools/run_network_fault_test.py --godot <path>
"""
from __future__ import annotations

import argparse
import os
import socket
import statistics
import subprocess
import sys
import threading
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from udp_fault_proxy import FaultPolicy  # noqa: E402


def free_port() -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
        sock.bind(("127.0.0.1", 0))
        return sock.getsockname()[1]


class EchoServer(threading.Thread):
    def __init__(self, port):
        super().__init__(daemon=True)
        self.sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.sock.bind(("127.0.0.1", port))
        self.sock.settimeout(0.2)
        self.stop_flag = threading.Event()

    def run(self):
        while not self.stop_flag.is_set():
            try:
                data, addr = self.sock.recvfrom(65535)
            except socket.timeout:
                continue
            except OSError:
                return
            self.sock.sendto(data, addr)

    def close(self):
        self.stop_flag.set()
        self.sock.close()


def policy_unit_checks() -> list:
    failures = []
    policy = FaultPolicy(latency_ms=80, jitter_ms=30, loss_pct=0, reorder_pct=0, seed=7)
    for _ in range(20):
        deliver, delay = policy.decide(0.0)
        if not deliver or not (0.04 <= delay <= 0.12):
            failures.append(f"latency policy delay out of range: {delay}")
            break
    blackout = FaultPolicy(loss_pct=0, blackout_at=1.0, blackout_duration=0.5, seed=7)
    if blackout.decide(1.2)[0]:
        failures.append("blackout window must drop packets")
    if not blackout.decide(0.5)[0] or not blackout.decide(2.0)[0]:
        failures.append("packets outside blackout must deliver with 0% loss")
    return failures


def proxy_integration_check() -> dict:
    target_port = free_port()
    listen_port = free_port()
    echo = EchoServer(target_port)
    echo.start()
    duration = 6.0
    cmd = [sys.executable, str(ROOT / "tools" / "udp_fault_proxy.py"),
           "--listen-port", str(listen_port), "--target-port", str(target_port),
           "--latency-ms", "80", "--jitter-ms", "30", "--loss-pct", "3",
           "--reorder-pct", "5", "--blackout-at", "1.0", "--blackout-duration", "0.8",
           "--seed", "42", "--duration", str(duration)]
    proxy_started = time.monotonic()
    proxy = subprocess.Popen(cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    try:
        time.sleep(0.5)
        client = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        client.settimeout(0.05)
        send_times = {}
        replies = {}
        latencies = []
        started = time.monotonic()
        count = 0
        while time.monotonic() - started < 3.5:
            idx = count
            count += 1
            payload = f"pkt-{idx}".encode()
            send_times[idx] = time.monotonic()
            client.sendto(payload, ("127.0.0.1", listen_port))
            time.sleep(0.05)
            # drain replies briefly between sends
            deadline = time.monotonic() + 0.01
            client.settimeout(0.01)
            while time.monotonic() < deadline:
                try:
                    data, _ = client.recvfrom(65535)
                except socket.timeout:
                    break
                text = data.decode(errors="replace")
                if text.startswith("pkt-"):
                    ridx = int(text[4:])
                    if ridx not in replies:
                        replies[ridx] = time.monotonic()
                        latencies.append((time.monotonic() - send_times[ridx]) * 1000.0)
            client.settimeout(0.05)
        time.sleep(0.6)
        client.settimeout(0.05)
        try:
            while True:
                data, _ = client.recvfrom(65535)
                text = data.decode(errors="replace")
                if text.startswith("pkt-"):
                    ridx = int(text[4:])
                    if ridx not in replies:
                        replies[ridx] = time.monotonic()
                        latencies.append((time.monotonic() - send_times[ridx]) * 1000.0)
        except socket.timeout:
            pass
        client.close()
    finally:
        try:
            out, _ = proxy.communicate(timeout=duration + 5)
        except subprocess.TimeoutExpired:
            proxy.kill()
            out, _ = proxy.communicate(timeout=10)
        echo.close()
    offset = started - proxy_started
    blackout_sent = [i for i, t in send_times.items() if 1.0 <= (t - started) + offset < 1.8]
    blackout_delivered = [i for i in blackout_sent if i in replies]
    median_latency = statistics.median(latencies) if latencies else 0.0
    return {
        "sent": count,
        "replies": len(replies),
        "delivery_ratio": round(len(replies) / max(1, count), 3),
        "median_latency_ms": round(median_latency, 1),
        "blackout_sent": len(blackout_sent),
        "blackout_delivered": len(blackout_delivered),
        "proxy_stats_line": out.strip().splitlines()[-1] if out.strip() else "",
    }


def godot_lan_check(godot: str) -> tuple:
    cmd = [godot, "--headless", "--path", str(ROOT), "--script", "res://tests/test_m11_lan_social_rpc_and_ai.gd"]
    proc = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, timeout=1200)
    ok = proc.returncode == 0 and "0 failures" in proc.stdout
    return ok, proc.returncode, (proc.stdout + proc.stderr)[-500:]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    parser.add_argument("--skip-godot", action="store_true")
    args = parser.parse_args()

    failures = policy_unit_checks()
    for failure in failures:
        print(f"policy: FAIL {failure}")
    if not failures:
        print("policy: pass")

    evidence = proxy_integration_check()
    print(f"proxy integration: {evidence}")
    if evidence["median_latency_ms"] < 40.0:
        failures.append(f"median latency {evidence['median_latency_ms']}ms below expected >=40ms (80ms configured)")
    if evidence["delivery_ratio"] < 0.5:
        failures.append(f"delivery ratio {evidence['delivery_ratio']} below 0.5")
    if evidence["blackout_sent"] == 0 or evidence["blackout_delivered"] > max(2, evidence["blackout_sent"] // 4):
        failures.append(f"blackout leaked packets: delivered {evidence['blackout_delivered']} of {evidence['blackout_sent']} sent during blackout")

    if not args.skip_godot:
        ok, code, tail = godot_lan_check(args.godot)
        print(f"godot M11 LAN suite: {'pass' if ok else 'FAIL'} (exit {code})")
        if not ok:
            failures.append(f"M11 LAN suite failed (exit {code}): {tail}")
    else:
        print("godot M11 LAN suite: skipped (--skip-godot)")

    if failures:
        print("network fault test: FAIL")
        for failure in failures:
            print(f"  - {failure}")
        return 1
    print("network fault test: pass")
    return 0


if __name__ == "__main__":
    sys.exit(main())
