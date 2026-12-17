#!/usr/bin/env python3
"""Stdlib-only mock Noray server for offline loopback tests.

Implements the newline-delimited TCP control protocol and UDP remote
registration/relay behavior of foxssake/noray (MIT):
  * register-host -> set-oid <oid> + set-pid <pid>
  * connect <oid> -> connect <address>:<port> to both parties
  * connect-relay <oid> -> connect-relay <relay_port> to both parties
  * UDP registrar: packet containing PID -> "OK"

--force-relay makes connect return an unreachable loopback NAT endpoint so
clients deterministically exercise the relay fallback path.
"""
from __future__ import annotations

import argparse
import secrets
import selectors
import signal
import socket
import sys
import threading
import time

OID_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"


class MockNorayServer:
    def __init__(
        self,
        host: str = "127.0.0.1",
        port: int = 8890,
        registrar_port: int = 8809,
        relay_port_start: int = 49152,
        relay_port_end: int = 49252,
        force_relay: bool = False,
    ) -> None:
        self.host = host
        self.port = port
        self.registrar_port = registrar_port
        self.relay_port_start = relay_port_start
        self.relay_port_end = relay_port_end
        self.force_relay = force_relay

        self._lock = threading.RLock()
        self._send_locks: dict[socket.socket, threading.Lock] = {}
        self._hosts_by_oid: dict[str, dict] = {}
        self._hosts_by_pid: dict[str, dict] = {}
        self._hosts_by_socket: dict[socket.socket, dict] = {}
        self._relay_entries: dict[int, dict] = {}
        self._relay_by_identity: dict[tuple[str, int], dict] = {}
        self._next_relay_port = relay_port_start
        self._relay_sockets: dict[int, socket.socket] = {}
        self._stop = threading.Event()
        self._threads: list[threading.Thread] = []
        self._tcp_socket: socket.socket | None = None
        self._udp_registrar: socket.socket | None = None
        self._relay_thread: threading.Thread | None = None

    # -- lifecycle ---------------------------------------------------------
    def start(self) -> None:
        self._tcp_socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        self._tcp_socket.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        self._tcp_socket.bind((self.host, self.port))
        self._tcp_socket.listen(32)
        self._tcp_socket.settimeout(0.25)
        self.port = self._tcp_socket.getsockname()[1]

        self._udp_registrar = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self._udp_registrar.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        self._udp_registrar.bind((self.host, self.registrar_port))
        self._udp_registrar.settimeout(0.25)
        self.registrar_port = self._udp_registrar.getsockname()[1]

        for target in (self._accept_loop, self._registrar_loop, self._relay_loop):
            thread = threading.Thread(target=target, daemon=True)
            thread.start()
            self._threads.append(thread)

    def stop(self) -> None:
        self._stop.set()
        for sock in [self._tcp_socket, self._udp_registrar]:
            if sock is not None:
                try:
                    sock.close()
                except OSError:
                    pass
        with self._lock:
            sockets = list(self._relay_sockets.values())
            self._relay_sockets.clear()
        for sock in sockets:
            try:
                sock.close()
            except OSError:
                pass
        for thread in self._threads:
            thread.join(timeout=1.0)

    # -- helpers -----------------------------------------------------------
    def _send_line(self, sock: socket.socket, line: str) -> None:
        data = (line + "\n").encode("utf-8")
        lock = self._send_locks.get(sock)
        if lock is None:
            lock = threading.Lock()
            self._send_locks[sock] = lock
        try:
            with lock:
                sock.sendall(data)
        except OSError:
            pass

    def _new_oid(self) -> str:
        while True:
            raw = "".join(secrets.choice(OID_ALPHABET) for _ in range(8))
            oid = f"OT-{raw[:4]}-{raw[4:]}"
            if oid not in self._hosts_by_oid:
                return oid

    def _new_pid(self) -> str:
        while True:
            pid = secrets.token_hex(16)
            if pid not in self._hosts_by_pid:
                return pid

    def _find_host_by_socket(self, sock: socket.socket) -> dict | None:
        with self._lock:
            return self._hosts_by_socket.get(sock)

    def _stringify(self, host: dict) -> str:
        return f"{host['remote_address']}:{host['remote_port']}"

    def _relay_for(self, host: dict) -> int:
        with self._lock:
            existing = host.get("relay_port")
            if existing is not None:
                return int(existing)
            while True:
                port = self._next_relay_port
                self._next_relay_port += 1
                if port > self.relay_port_end:
                    raise RuntimeError("No free relay ports configured")
                if port in self._relay_sockets:
                    continue
                sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
                try:
                    sock.bind((self.host, port))
                except OSError:
                    sock.close()
                    continue
                sock.setblocking(False)
                self._relay_sockets[port] = sock
                identity = (str(host["remote_address"]), int(host["remote_port"]))
                entry = {
                    "port": port,
                    "identity": identity,
                    "address": identity[0],
                    "remote_port": identity[1],
                }
                self._relay_entries[port] = entry
                host["relay_port"] = port
                if identity not in self._relay_by_identity:
                    self._relay_by_identity[identity] = entry
                return port

    # -- threads -----------------------------------------------------------
    def _accept_loop(self) -> None:
        assert self._tcp_socket is not None
        while not self._stop.is_set():
            try:
                client, addr = self._tcp_socket.accept()
            except socket.timeout:
                continue
            except OSError:
                break
            client.settimeout(0.25)
            host = {
                "socket": client,
                "oid": "",
                "pid": "",
                "remote_address": None,
                "remote_port": None,
                "relay_port": None,
            }
            with self._lock:
                self._hosts_by_socket[client] = host
                self._send_locks[client] = threading.Lock()
            threading.Thread(target=self._client_loop, args=(client, host), daemon=True).start()

    def _client_loop(self, client: socket.socket, host: dict) -> None:
        buffer = b""
        try:
            while not self._stop.is_set():
                try:
                    chunk = client.recv(4096)
                except socket.timeout:
                    continue
                except OSError:
                    break
                if not chunk:
                    break
                buffer += chunk
                while b"\n" in buffer:
                    raw_line, buffer = buffer.split(b"\n", 1)
                    line = raw_line.decode("utf-8", errors="replace").strip()
                    if line:
                        self._handle_command(client, host, line)
        finally:
            with self._lock:
                self._hosts_by_socket.pop(client, None)
                self._hosts_by_oid.pop(host.get("oid", ""), None)
                self._hosts_by_pid.pop(host.get("pid", ""), None)
                self._send_locks.pop(client, None)
            try:
                client.close()
            except OSError:
                pass

    def _handle_command(self, client: socket.socket, host: dict, line: str) -> None:
        parts = line.split(" ", 1)
        command = parts[0]
        arg = parts[1].strip() if len(parts) > 1 else ""
        if command == "register-host":
            with self._lock:
                oid = self._new_oid()
                pid = self._new_pid()
                host["oid"] = oid
                host["pid"] = pid
                self._hosts_by_oid[oid] = host
                self._hosts_by_pid[pid] = host
            self._send_line(client, f"set-oid {oid}")
            self._send_line(client, f"set-pid {pid}")
        elif command == "connect":
            self._handle_connect(client, host, arg)
        elif command == "connect-relay":
            self._handle_connect_relay(client, host, arg)
        else:
            self._send_line(client, f"{command} unknown-command")

    def _handle_connect(self, client: socket.socket, host: dict, oid: str) -> None:
        with self._lock:
            target = self._hosts_by_oid.get(oid)
            if target is None:
                self._send_line(client, f"connect Unknown host oid: {oid}")
                return
            if host.get("remote_address") is None or target.get("remote_address") is None:
                self._send_line(client, "connect Host has not registered a UDP port.")
                return
            if self.force_relay:
                self._send_line(client, "connect 127.0.0.1:1")
                if target["socket"] is not client:
                    self._send_line(target["socket"], "connect 127.0.0.1:1")
                return
            self._send_line(client, f"connect {self._stringify(target)}")
            if target["socket"] is not client:
                self._send_line(target["socket"], f"connect {self._stringify(host)}")

    def _handle_connect_relay(self, client: socket.socket, host: dict, oid: str) -> None:
        with self._lock:
            target = self._hosts_by_oid.get(oid)
            if target is None:
                self._send_line(client, f"connect-relay Unknown host oid: {oid}")
                return
            if host.get("remote_address") is None or target.get("remote_address") is None:
                self._send_line(client, "connect-relay Host has not registered a UDP port.")
                return
            try:
                target_port = self._relay_for(target)
                client_port = self._relay_for(host)
            except RuntimeError as error:
                self._send_line(client, f"connect-relay {error}")
                return
            self._send_line(client, f"connect-relay {target_port}")
            if target["socket"] is not client:
                self._send_line(target["socket"], f"connect-relay {client_port}")

    def _registrar_loop(self) -> None:
        assert self._udp_registrar is not None
        while not self._stop.is_set():
            try:
                data, addr = self._udp_registrar.recvfrom(4096)
            except socket.timeout:
                continue
            except OSError:
                break
            pid = data.decode("utf-8", errors="replace").strip()
            with self._lock:
                host = self._hosts_by_pid.get(pid)
                if host is None:
                    response = f"Unknown host pid: {pid}"
                else:
                    if host.get("remote_address") is None:
                        host["remote_address"] = addr[0]
                        host["remote_port"] = addr[1]
                    response = "OK"
            try:
                self._udp_registrar.sendto(response.encode("utf-8"), addr)
            except OSError:
                pass

    def _relay_loop(self) -> None:
        selector = selectors.DefaultSelector()
        registered: set[int] = set()
        while not self._stop.is_set():
            with self._lock:
                current = {port: sock for port, sock in self._relay_sockets.items()}
            for port, sock in current.items():
                if port not in registered:
                    try:
                        selector.register(sock, selectors.EVENT_READ, port)
                        registered.add(port)
                    except OSError:
                        pass
            try:
                events = selector.select(0.05)
            except OSError:
                continue
            for key, _mask in events:
                port = int(key.data)
                sock: socket.socket = key.fileobj
                try:
                    data, addr = sock.recvfrom(65535)
                except OSError:
                    continue
                self._relay_packet(port, data, addr)

    def _relay_packet(self, incoming_port: int, data: bytes, sender_addr: tuple[str, int]) -> None:
        with self._lock:
            target_entry = self._relay_entries.get(incoming_port)
            sender_entry = self._relay_by_identity.get((sender_addr[0], sender_addr[1]))
            if target_entry is None or sender_entry is None or target_entry is sender_entry:
                return
            out_socket = self._relay_sockets.get(int(sender_entry["port"]))
            destination = (str(target_entry["address"]), int(target_entry["remote_port"]))
            if out_socket is None:
                return
            try:
                out_socket.sendto(data, destination)
            except OSError:
                pass


def main() -> int:
    parser = argparse.ArgumentParser(description="Mock Noray server for Open Tabletop loopback tests.")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=8890)
    parser.add_argument("--registrar-port", type=int, default=8809)
    parser.add_argument("--relay-port-start", type=int, default=49152)
    parser.add_argument("--relay-port-end", type=int, default=49252)
    parser.add_argument("--force-relay", action="store_true")
    args = parser.parse_args()
    server = MockNorayServer(
        host=args.host,
        port=args.port,
        registrar_port=args.registrar_port,
        relay_port_start=args.relay_port_start,
        relay_port_end=args.relay_port_end,
        force_relay=args.force_relay,
    )
    server.start()
    print(
        f"MOCK_NORAY_READY tcp={args.host}:{server.port} udp={args.host}:{server.registrar_port} force_relay={args.force_relay}",
        flush=True,
    )
    stop_event = threading.Event()

    def _handle_signal(_signum, _frame):
        stop_event.set()

    for sig in (getattr(signal, "SIGINT", None), getattr(signal, "SIGTERM", None)):
        if sig is not None:
            try:
                signal.signal(sig, _handle_signal)
            except (ValueError, OSError):
                pass
    try:
        while not stop_event.is_set():
            time.sleep(0.2)
    except KeyboardInterrupt:
        pass
    finally:
        server.stop()
    return 0


if __name__ == "__main__":
    sys.exit(main())
