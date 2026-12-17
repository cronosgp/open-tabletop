"""Offline tests for tools/mock_noray_server.py protocol behavior."""
import socket
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from mock_noray_server import MockNorayServer  # noqa: E402


def free_port(kind=socket.SOCK_STREAM):
    sock = socket.socket(socket.AF_INET, kind)
    sock.bind(("127.0.0.1", 0))
    port = sock.getsockname()[1]
    sock.close()
    return port


def recv_line(file_obj, timeout=2.0):
    line = file_obj.readline()
    if not line:
        raise TimeoutError("connection closed")
    return line.decode("utf-8").strip()


def register_host(port):
    sock = socket.create_connection(("127.0.0.1", port), timeout=2.0)
    file_obj = sock.makefile("rb")
    sock.sendall(b"register-host\n")
    oid = recv_line(file_obj).split(" ", 1)[1]
    pid = recv_line(file_obj).split(" ", 1)[1]
    return sock, file_obj, oid, pid


class MockNorayServerTests(unittest.TestCase):
    def _server(self, force_relay=False):
        holders = []
        for kind in (socket.SOCK_STREAM, socket.SOCK_DGRAM, socket.SOCK_DGRAM):
            holder = socket.socket(socket.AF_INET, kind)
            holder.bind(("127.0.0.1", 0))
            holders.append(holder)
        tcp_port = holders[0].getsockname()[1]
        udp_port = holders[1].getsockname()[1]
        start = holders[2].getsockname()[1] + 1
        for holder in holders:
            holder.close()
        server = MockNorayServer(
            port=tcp_port,
            registrar_port=udp_port,
            relay_port_start=start,
            relay_port_end=start + 20,
            force_relay=force_relay,
        )
        server.start()
        self.addCleanup(server.stop)
        return server

    def test_register_host_and_udp_registrar(self):
        server = self._server()
        sock, file_obj, oid, pid = register_host(server.port)
        self.addCleanup(sock.close)
        self.assertTrue(oid.startswith("OT-"))
        self.assertTrue(len(pid) >= 16)
        udp = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.addCleanup(udp.close)
        udp.bind(("127.0.0.1", 0))
        udp.settimeout(2.0)
        udp.sendto(pid.encode("utf-8"), ("127.0.0.1", server.registrar_port))
        response, _ = udp.recvfrom(1024)
        self.assertEqual(response, b"OK")

    def test_nat_connect_exchanges_registered_addresses(self):
        server = self._server()
        host_sock, host_file, host_oid, host_pid = register_host(server.port)
        guest_sock, guest_file, _guest_oid, guest_pid = register_host(server.port)
        self.addCleanup(host_sock.close)
        self.addCleanup(guest_sock.close)
        host_udp = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        guest_udp = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.addCleanup(host_udp.close)
        self.addCleanup(guest_udp.close)
        host_udp.bind(("127.0.0.1", 0))
        guest_udp.bind(("127.0.0.1", 0))
        host_udp.settimeout(2.0)
        guest_udp.settimeout(2.0)
        host_udp.sendto(host_pid.encode(), ("127.0.0.1", server.registrar_port))
        self.assertEqual(host_udp.recvfrom(1024)[0], b"OK")
        guest_udp.sendto(guest_pid.encode(), ("127.0.0.1", server.registrar_port))
        self.assertEqual(guest_udp.recvfrom(1024)[0], b"OK")
        guest_sock.sendall(f"connect {host_oid}\n".encode())
        guest_line = recv_line(guest_file)
        host_line = recv_line(host_file)
        self.assertTrue(guest_line.startswith("connect "))
        self.assertTrue(host_line.startswith("connect "))
        self.assertEqual(guest_line.split(" ", 1)[1], "127.0.0.1:%d" % host_udp.getsockname()[1])
        self.assertEqual(host_line.split(" ", 1)[1], "127.0.0.1:%d" % guest_udp.getsockname()[1])

    def test_force_relay_and_relay_forwarding(self):
        server = self._server(force_relay=True)
        host_sock, host_file, host_oid, host_pid = register_host(server.port)
        guest_sock, guest_file, _guest_oid, guest_pid = register_host(server.port)
        self.addCleanup(host_sock.close)
        self.addCleanup(guest_sock.close)
        host_udp = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        guest_udp = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.addCleanup(host_udp.close)
        self.addCleanup(guest_udp.close)
        host_udp.bind(("127.0.0.1", 0))
        guest_udp.bind(("127.0.0.1", 0))
        host_udp.settimeout(2.0)
        guest_udp.settimeout(2.0)
        host_udp.sendto(host_pid.encode(), ("127.0.0.1", server.registrar_port))
        host_udp.recvfrom(1024)
        guest_udp.sendto(guest_pid.encode(), ("127.0.0.1", server.registrar_port))
        guest_udp.recvfrom(1024)
        guest_sock.sendall(f"connect {host_oid}\n".encode())
        self.assertEqual(recv_line(guest_file), "connect 127.0.0.1:1")
        recv_line(host_file)
        guest_sock.sendall(f"connect-relay {host_oid}\n".encode())
        guest_relay = recv_line(guest_file)
        host_relay = recv_line(host_file)
        self.assertTrue(guest_relay.startswith("connect-relay "))
        self.assertTrue(host_relay.startswith("connect-relay "))
        guest_target_port = int(guest_relay.split(" ", 1)[1])
        host_target_port = int(host_relay.split(" ", 1)[1])
        self.assertNotEqual(guest_target_port, host_target_port)
        # Guest sends to the host's relay port; host should receive from server.
        guest_udp.sendto(b"ping-from-guest", ("127.0.0.1", guest_target_port))
        data, _addr = host_udp.recvfrom(1024)
        self.assertEqual(data, b"ping-from-guest")
        host_udp.sendto(b"pong-from-host", ("127.0.0.1", host_target_port))
        data2, _addr2 = guest_udp.recvfrom(1024)
        self.assertEqual(data2, b"pong-from-host")


if __name__ == "__main__":
    unittest.main()
