"""Local UDP fault-injection proxy (industry item #4).

Pure stdlib bidirectional UDP proxy on loopback:
  client --(frontend/listen)--> proxy --(backend)--> target
  client <--(frontend)-------- proxy <--(backend)--- target

Supports seeded latency + jitter, packet loss, reordering (extra delay on a
seeded subset), and a timed blackout window (drop everything), so LAN matches
can be stress-tested locally before two-PC validation. Never binds non-loopback
addresses unless explicitly given a host.

CLI:
  python tools/udp_fault_proxy.py --listen-port 45001 --target-port 45002 \
      --latency-ms 80 --jitter-ms 30 --loss-pct 3 --reorder-pct 5 \
      --blackout-at 5 --blackout-duration 2 --duration 20 --stats-out stats.json
"""
from __future__ import annotations

import argparse
import json
import random
import socket
import sys
import threading
import time
from pathlib import Path


class FaultPolicy:
    """Seeded, deterministic-per-packet fault decisions."""

    def __init__(self, latency_ms=0.0, jitter_ms=0.0, loss_pct=0.0, reorder_pct=0.0,
                 blackout_at=None, blackout_duration=0.0, seed=1):
        self.latency_ms = float(latency_ms)
        self.jitter_ms = float(jitter_ms)
        self.loss_pct = float(loss_pct)
        self.reorder_pct = float(reorder_pct)
        self.blackout_at = None if blackout_at is None else float(blackout_at)
        self.blackout_duration = float(blackout_duration)
        self._rng = random.Random(seed)
        self._lock = threading.Lock()

    def in_blackout(self, elapsed_s: float) -> bool:
        if self.blackout_at is None or self.blackout_duration <= 0:
            return False
        return self.blackout_at <= elapsed_s < self.blackout_at + self.blackout_duration

    def decide(self, elapsed_s: float):
        """Return (deliver: bool, delay_s: float) for one packet."""
        if self.in_blackout(elapsed_s):
            return False, 0.0
        with self._lock:
            roll = self._rng.random() * 100.0
            jitter = self._rng.uniform(-self.jitter_ms, self.jitter_ms) if self.jitter_ms > 0 else 0.0
            reordered = self._rng.random() * 100.0 < self.reorder_pct
        if roll < self.loss_pct:
            return False, 0.0
        delay_ms = max(0.0, self.latency_ms + jitter)
        if reordered:
            delay_ms += 25.0 + (jitter * 2.0 if self.jitter_ms > 0 else 10.0)
        return True, delay_ms / 1000.0


class FaultProxy:
    def __init__(self, listen_port, target_port, target_host="127.0.0.1",
                 listen_host="127.0.0.1", policy=None):
        self.listen_port = int(listen_port)
        self.target = (target_host, int(target_port))
        self.policy = policy or FaultPolicy()
        self.frontend = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.frontend.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        self.frontend.bind((listen_host, self.listen_port))
        self.frontend.settimeout(0.2)
        self.backend = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.backend.bind((listen_host, 0))
        self.backend.settimeout(0.2)
        self._client_addr = None
        self._started = time.monotonic()
        self._stop = threading.Event()
        self.stats = {"forwarded_c2s": 0, "forwarded_s2c": 0, "dropped": 0,
                      "blackout_dropped": 0, "reordered": 0, "bytes_c2s": 0, "bytes_s2c": 0}
        self._lock = threading.Lock()

    def _elapsed(self):
        return time.monotonic() - self._started

    def _send_delayed(self, sock, payload, addr, delay_s):
        def run():
            if delay_s > 0:
                time.sleep(delay_s)
            try:
                sock.sendto(payload, addr)
            except OSError:
                pass
        threading.Thread(target=run, daemon=True).start()

    def _pump(self, src, dst, direction):
        while not self._stop.is_set():
            try:
                payload, addr = src.recvfrom(65535)
            except socket.timeout:
                continue
            except OSError:
                return
            elapsed = self._elapsed()
            if direction == "c2s":
                self._client_addr = addr
                dest = self.target
            else:
                if self._client_addr is None:
                    continue
                dest = self._client_addr
            deliver, delay = self.policy.decide(elapsed)
            with self._lock:
                if not deliver:
                    self.stats["dropped"] += 1
                    if self.policy.in_blackout(elapsed):
                        self.stats["blackout_dropped"] += 1
                    continue
                if delay * 1000.0 > self.policy.latency_ms + self.policy.jitter_ms + 1.0 and self.policy.reorder_pct > 0:
                    self.stats["reordered"] += 1
                self.stats[f"forwarded_{direction}"] += 1
                self.stats[f"bytes_{direction}"] += len(payload)
            self._send_delayed(dst, payload, dest, delay)

    def serve(self, duration_s=None):
        threads = [
            threading.Thread(target=self._pump, args=(self.frontend, self.backend, "c2s"), daemon=True),
            threading.Thread(target=self._pump, args=(self.backend, self.frontend, "s2c"), daemon=True),
        ]
        for t in threads:
            t.start()
        try:
            if duration_s is None:
                while not self._stop.is_set():
                    time.sleep(0.2)
            else:
                self._stop.wait(timeout=float(duration_s))
        except KeyboardInterrupt:
            pass
        finally:
            self.stop()

    def stop(self):
        self._stop.set()
        for sock in (self.frontend, self.backend):
            try:
                sock.close()
            except OSError:
                pass


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--listen-port", type=int, required=True)
    parser.add_argument("--target-port", type=int, required=True)
    parser.add_argument("--target-host", default="127.0.0.1")
    parser.add_argument("--listen-host", default="127.0.0.1")
    parser.add_argument("--latency-ms", type=float, default=0.0)
    parser.add_argument("--jitter-ms", type=float, default=0.0)
    parser.add_argument("--loss-pct", type=float, default=0.0)
    parser.add_argument("--reorder-pct", type=float, default=0.0)
    parser.add_argument("--blackout-at", type=float, default=None)
    parser.add_argument("--blackout-duration", type=float, default=0.0)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--duration", type=float, default=None)
    parser.add_argument("--stats-out", default="")
    args = parser.parse_args()

    policy = FaultPolicy(args.latency_ms, args.jitter_ms, args.loss_pct, args.reorder_pct,
                         args.blackout_at, args.blackout_duration, args.seed)
    proxy = FaultProxy(args.listen_port, args.target_port, args.target_host, args.listen_host, policy)
    print(f"udp_fault_proxy listening {args.listen_host}:{args.listen_port} -> {args.target_host}:{args.target_port}", flush=True)
    proxy.serve(args.duration)
    if args.stats_out:
        Path(args.stats_out).write_text(json.dumps(proxy.stats, indent=2), encoding="utf-8")
    print(json.dumps(proxy.stats), flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
