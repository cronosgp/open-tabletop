"""Unit + loopback integration tests for tools/udp_fault_proxy.py (item #4)."""
import socket
import sys
import threading
import time
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from udp_fault_proxy import FaultPolicy, FaultProxy  # noqa: E402


def free_port():
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
        sock.bind(("127.0.0.1", 0))
        return sock.getsockname()[1]


class FaultPolicyTests(unittest.TestCase):
    def test_seeded_decisions_are_reproducible(self):
        a = FaultPolicy(latency_ms=10, jitter_ms=5, loss_pct=50, reorder_pct=20, seed=99)
        b = FaultPolicy(latency_ms=10, jitter_ms=5, loss_pct=50, reorder_pct=20, seed=99)
        seq_a = [a.decide(0.0) for _ in range(50)]
        seq_b = [b.decide(0.0) for _ in range(50)]
        self.assertEqual(seq_a, seq_b)

    def test_full_loss_drops_everything(self):
        policy = FaultPolicy(loss_pct=100, seed=1)
        self.assertTrue(all(not policy.decide(0.0)[0] for _ in range(20)))

    def test_latency_bounds_with_jitter(self):
        policy = FaultPolicy(latency_ms=80, jitter_ms=30, seed=3)
        for _ in range(100):
            deliver, delay = policy.decide(0.0)
            self.assertTrue(deliver)
            self.assertGreaterEqual(delay, 0.05)
            self.assertLessEqual(delay, 0.11)

    def test_blackout_window(self):
        policy = FaultPolicy(blackout_at=2.0, blackout_duration=1.0, seed=1)
        self.assertTrue(policy.decide(1.0)[0])
        self.assertFalse(policy.decide(2.5)[0])
        self.assertTrue(policy.decide(3.5)[0])


class FaultProxyIntegrationTests(unittest.TestCase):
    def test_loopback_echo_through_lossless_proxy(self):
        target_port = free_port()
        listen_port = free_port()
        echo = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        echo.bind(("127.0.0.1", target_port))
        echo.settimeout(0.2)
        stop = threading.Event()

        def serve_echo():
            while not stop.is_set():
                try:
                    data, addr = echo.recvfrom(4096)
                except socket.timeout:
                    continue
                echo.sendto(data, addr)

        thread = threading.Thread(target=serve_echo, daemon=True)
        thread.start()
        policy = FaultPolicy(latency_ms=5, seed=5)
        proxy = FaultProxy(listen_port, target_port, policy=policy)
        server_thread = threading.Thread(target=proxy.serve, kwargs={"duration_s": 3.0}, daemon=True)
        server_thread.start()
        time.sleep(0.3)
        client = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        client.settimeout(1.0)
        received = []
        try:
            for i in range(5):
                client.sendto(f"hello-{i}".encode(), ("127.0.0.1", listen_port))
            deadline = time.time() + 2.0
            while time.time() < deadline and len(received) < 5:
                try:
                    data, _ = client.recvfrom(4096)
                    received.append(data.decode())
                except socket.timeout:
                    break
        finally:
            client.close()
            proxy.stop()
            stop.set()
            echo.close()
        self.assertEqual(sorted(received), [f"hello-{i}" for i in range(5)])
        self.assertEqual(proxy.stats["forwarded_c2s"], 5)
        self.assertEqual(proxy.stats["forwarded_s2c"], 5)


if __name__ == "__main__":
    unittest.main()
