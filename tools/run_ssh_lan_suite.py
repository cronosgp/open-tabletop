"""Automated two-PC LAN validation orchestrator over SSH.

Synchronizes the clean working tree (never transferring third-party/legacy data)
to a remote peer over SSH/SCP, verifies Godot 4.7.2 binary parity, runs fail-fast
UDP pre-flight probes (ENet port + LAN discovery broadcast), executes cross-machine
LAN suites with isolated profiles, collects logs/reports/replays, and writes a
consolidated evidence summary.

Usage:
  python tools/run_ssh_lan_suite.py ^
    --remote barba@192.168.101.12 ^
    --ssh-key C:\\Users\\Warmachine\\.ssh\\id_ed25519_codex_lan ^
    --local-godot C:\\Godot\\4.7.2\\Godot_v4.7.2-stable_win64_console.exe
"""
from __future__ import annotations

import argparse
import base64
from datetime import datetime, timezone
import hashlib
import io
import json
import os
from pathlib import Path
import platform
import re
import shutil
import socket
import subprocess
import sys
import tarfile
import tempfile
import threading
import time

ROOT = Path(__file__).resolve().parents[1]
FINAL_HASH_RE = re.compile(r"FINAL STATE SHA-256 \(canonical\):\s*([0-9a-fA-F]{64})")
DISCOVERY_RE = re.compile(r"LAN_DISCOVERY_STATUS:\s*observed=(true|false)", re.IGNORECASE)
REPLAY_EXPORT_RE = re.compile(r"REPLAY_EXPORTED:\s*(.+)")
CHAOS_RESULT_RE = re.compile(
    r"CHAOS_SOAK_RESULT:\s*steps=(\d+)\s+revision=(\d+)\s+oracle_violations=(\d+)\s+rejected=(\d+)\s+duplicates=(\d+)"
)

# Targeted two-PC LAN chaos soak (WS5B): 3 curated matchups; only the first
# runs over udp_fault_proxy.py with duplicate-envelope stress.
CHAOS_MATCHUPS = (
    {
        "name": "chaos-sm-necrons-fault",
        "faction_a": "Space Marines",
        "faction_b": "Necrons",
        "seed": 20261214,
        "fault_proxy": True,
        "duplicate_envelope_rate": 0.25,
    },
    {
        "name": "chaos-tyranids-aeldari",
        "faction_a": "Tyranids",
        "faction_b": "Aeldari",
        "seed": 20261215,
        "fault_proxy": False,
        "duplicate_envelope_rate": 0.0,
    },
    {
        "name": "chaos-daemons-astra",
        "faction_a": "Chaos Daemons",
        "faction_b": "Astra Militarum",
        "seed": 20261216,
        "fault_proxy": False,
        "duplicate_envelope_rate": 0.0,
    },
)

EXCLUDED_PREFIXES = (
    ".git/",
    ".godot/",
    ".tools/",
    "builds/",
    "data/imported/",
    ".agents/",
)

ALL_SUITES = ("mirror", "tactical", "reconnect", "m11", "reverse-mirror")


def detect_lan_ipv4(remote_ip: str = "") -> str:
    if remote_ip:
        try:
            with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
                sock.connect((remote_ip, 9))
                ip = sock.getsockname()[0]
                if not ip.startswith(("127.", "0.", "169.254.")):
                    return ip
        except OSError:
            pass
    try:
        hostname = socket.gethostname()
        for info in socket.getaddrinfo(hostname, None, socket.AF_INET):
            ip = info[4][0]
            if not ip.startswith(("127.", "0.", "169.254.")):
                return ip
    except OSError:
        pass
    return "127.0.0.1"


def resolve_remote_ip(remote: str) -> str:
    host_part = remote.split("@", 1)[-1].strip()
    try:
        return socket.gethostbyname(host_part)
    except OSError:
        return host_part


def git_revision_label() -> str:
    try:
        rev = subprocess.check_output(
            ["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, text=True, stderr=subprocess.DEVNULL
        ).strip()
        dirty = subprocess.check_output(
            ["git", "status", "--porcelain"], cwd=ROOT, text=True, stderr=subprocess.DEVNULL
        ).strip()
        return f"{rev}-dirty" if dirty else rev
    except (OSError, subprocess.CalledProcessError):
        return "unknown"


def clean_tracked_files() -> list[Path]:
    raw = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
        cwd=ROOT, stderr=subprocess.DEVNULL,
    )
    files: list[Path] = []
    for entry in raw.split(b"\0"):
        if not entry:
            continue
        rel = entry.decode("utf-8", errors="replace").replace("\\", "/")
        if any(rel.startswith(prefix) for prefix in EXCLUDED_PREFIXES):
            continue
        if rel.startswith("docs/") and rel != "docs/wahapedia-keyword-context.json":
            continue
        if rel.endswith(".pyc") or "/__pycache__/" in rel or rel == "ForceOrg.json":
            continue
        full = ROOT / rel
        if full.is_file():
            files.append(Path(rel))
    files.sort(key=lambda p: p.as_posix())
    return files


def build_clean_bundle(files: list[Path], out_tgz: Path) -> tuple[str, int]:
    hasher = hashlib.sha256()
    with tarfile.open(out_tgz, "w:gz") as tar:
        for rel in files:
            posix = rel.as_posix()
            full = ROOT / rel
            data = full.read_bytes()
            file_hash = hashlib.sha256(data).hexdigest()
            hasher.update(f"{posix}:{file_hash}\n".encode("utf-8"))
            tar.add(full, arcname=posix)
    return hasher.hexdigest(), len(files)


def ssh_base(ssh_key: str) -> list[str]:
    cmd = ["ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=10", "-o", "ServerAliveInterval=15"]
    if ssh_key:
        cmd.extend(["-i", ssh_key])
    return cmd


def scp_base(ssh_key: str) -> list[str]:
    cmd = ["scp", "-o", "BatchMode=yes", "-o", "ConnectTimeout=10"]
    if ssh_key:
        cmd.extend(["-i", ssh_key])
    return cmd


def run_ssh(remote: str, ssh_key: str, remote_cmd: str, timeout: int = 60, check: bool = True) -> subprocess.CompletedProcess[str]:
    proc = subprocess.run(
        ssh_base(ssh_key) + [remote, remote_cmd],
        stdin=subprocess.DEVNULL,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=timeout,
    )
    if check and proc.returncode != 0:
        raise RuntimeError(f"SSH command failed ({proc.returncode}): {remote_cmd}\nstdout:\n{proc.stdout}\nstderr:\n{proc.stderr}")
    return proc


def run_scp_to(remote: str, ssh_key: str, local_path: Path, remote_path: str, timeout: int = 120) -> None:
    proc = subprocess.run(
        scp_base(ssh_key) + [str(local_path), f"{remote}:{remote_path}"],
        stdin=subprocess.DEVNULL,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=timeout,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"SCP upload failed ({proc.returncode}) to {remote_path}:\n{proc.stdout}\n{proc.stderr}")


def run_scp_from(remote: str, ssh_key: str, remote_path: str, local_path: Path, timeout: int = 120) -> None:
    local_path.parent.mkdir(parents=True, exist_ok=True)
    proc = subprocess.run(
        scp_base(ssh_key) + [f"{remote}:{remote_path}", str(local_path)],
        stdin=subprocess.DEVNULL,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=timeout,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"SCP download failed ({proc.returncode}) from {remote_path}:\n{proc.stdout}\n{proc.stderr}")


def encode_remote_py(script: str) -> str:
    payload = base64.b64encode(script.encode("utf-8")).decode("ascii")
    return f'python -c "import base64;exec(base64.b64decode(\'{payload}\').decode())"'


def ensure_remote_godot(remote: str, ssh_key: str, remote_dir: str, local_godot: str) -> tuple[str, str, str]:
    local_ver = subprocess.check_output([local_godot, "--version"], text=True, timeout=20).strip()
    remote_godot_dir = f"{remote_dir}\\godot"
    remote_godot_exe = f"{remote_godot_dir}\\Godot_v4.7.2-stable_win64_console.exe"
    py_script = "\n".join([
        "import os, zipfile, subprocess, socket, platform",
        f"exe = r'{remote_godot_exe}'",
        r"z = r'C:\Users\barba\Downloads\Godot_v4.7.2-stable_win64.exe.zip'",
        f"d = r'{remote_godot_dir}'",
        "os.makedirs(d, exist_ok=True)",
        "if not os.path.exists(exe) and os.path.exists(z):",
        "    zipfile.ZipFile(z).extractall(d)",
        "assert os.path.exists(exe), f'Missing remote Godot console binary: {exe}'",
        "ver = subprocess.check_output([exe, '--version'], text=True).strip()",
        "print(f'{socket.gethostname()}|{platform.platform()}|{ver}')",
    ])
    res = run_ssh(remote, ssh_key, encode_remote_py(py_script), timeout=90)
    parts = res.stdout.strip().splitlines()[-1].split("|", 2)
    remote_host, remote_plat, remote_ver = parts[0], parts[1], parts[2]
    if local_ver != remote_ver:
        raise RuntimeError(f"Godot version mismatch: local={local_ver!r}, remote={remote_ver!r}")
    return remote_godot_exe, remote_host, f"{remote_plat} | Godot {remote_ver}"


def sync_repo_to_remote(remote: str, ssh_key: str, remote_dir: str, remote_godot: str) -> tuple[str, int, str]:
    files = clean_tracked_files()
    with tempfile.TemporaryDirectory(prefix="ot-lan-sync-") as tmp:
        tgz = Path(tmp) / "repo_bundle.tar.gz"
        local_tree_hash, count = build_clean_bundle(files, tgz)
        remote_repo = f"{remote_dir}\\repo"
        remote_tgz = f"{remote_dir}\\repo_bundle.tar.gz"
        run_ssh(remote, ssh_key, encode_remote_py(f"import os; os.makedirs(r'{remote_dir}', exist_ok=True)"))
        run_scp_to(remote, ssh_key, tgz, remote_tgz.replace("\\", "/"), timeout=120)
        verify_py = "\n".join([
            "import os, shutil, subprocess, hashlib",
            f"repo = r'{remote_repo}'",
            f"tgz = r'{remote_tgz}'",
            "shutil.rmtree(repo, ignore_errors=True)",
            "os.makedirs(repo, exist_ok=True)",
            "ex = subprocess.run(['tar', '-xzf', tgz, '-C', repo], capture_output=True, text=True)",
            "assert ex.returncode == 0, f'tar extract failed ({ex.returncode}): {ex.stderr}'",
            "h = hashlib.sha256()",
            "rels = sorted(os.path.relpath(os.path.join(dp, fn), repo).replace(os.sep, '/') for dp, _, fns in os.walk(repo) for fn in fns)",
            "for r in rels:",
            "    with open(os.path.join(repo, r), 'rb') as f:",
            "        h.update(f'{r}:{hashlib.sha256(f.read()).hexdigest()}\\n'.encode())",
            "print(f'{h.hexdigest()}|{len(rels)}')",
        ])
        res = run_ssh(remote, ssh_key, encode_remote_py(verify_py), timeout=120)
        remote_hash, _remote_count = res.stdout.strip().splitlines()[-1].split("|", 1)
        if remote_hash != local_tree_hash:
            raise RuntimeError(f"Tree SHA-256 mismatch after sync: local={local_tree_hash}, remote={remote_hash}")
        import_py = "\n".join([
            "import subprocess",
            f"repo = r'{remote_repo}'",
            f"godot = r'{remote_godot}'",
            "imp = subprocess.run([godot, '--headless', '--path', repo, '--import', '--quit'], cwd=repo, capture_output=True, text=True)",
            "assert imp.returncode == 0, f'Remote Godot --import failed ({imp.returncode}): {imp.stdout[-1000:]} {imp.stderr[-1000:]}'",
            "print('REMOTE_IMPORT_OK')",
        ])
        run_ssh(remote, ssh_key, encode_remote_py(import_py), timeout=160)
        return local_tree_hash, count, remote_repo


def udp_unicast_probe(local_is_listener: bool, remote: str, ssh_key: str, target_ip: str, port: int) -> dict:
    """Tests bidirectional UDP packet delivery between Machine A and Machine B."""
    listener_code = "\n".join([
        "import socket, time",
        "s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)",
        "s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)",
        f"s.bind(('0.0.0.0', {port}))",
        "s.settimeout(0.25)",
        "print('LISTENING', flush=True)",
        "end = time.monotonic() + 8.0",
        "seen = 0",
        "while time.monotonic() < end:",
        "    try:",
        "        data, addr = s.recvfrom(4096)",
        "        s.sendto(b'ACK:' + data, addr)",
        "        seen += 1",
        "    except socket.timeout:",
        "        pass",
        "s.close()",
        "print(f'SEEN={seen}', flush=True)",
    ])
    sender_code = "\n".join([
        "import socket, time",
        "s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)",
        "s.settimeout(1.2)",
        "rtts = []",
        "for i in range(8):",
        "    t0 = time.perf_counter()",
        f"    s.sendto(f'PROBE-{{i}}'.encode(), ('{target_ip}', {port}))",
        "    try:",
        "        data, _ = s.recvfrom(4096)",
        "        rtts.append((time.perf_counter() - t0) * 1000.0)",
        "    except socket.timeout:",
        "        pass",
        "    time.sleep(0.25)",
        "s.close()",
        "avg = round(sum(rtts)/len(rtts), 2) if rtts else -1",
        "print(f'REPLIES={len(rtts)} AVG_MS={avg}', flush=True)",
    ])
    if local_is_listener:
        listener_proc = subprocess.Popen(
            [sys.executable, "-c", listener_code],
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True
        )
        assert listener_proc.stdout is not None
        first_line = listener_proc.stdout.readline().strip()
        if first_line != "LISTENING":
            listener_proc.kill()
            raise RuntimeError(f"Local UDP probe listener failed to bind {port}: {first_line}")
        time.sleep(0.3)
        try:
            res = run_ssh(remote, ssh_key, encode_remote_py(sender_code), timeout=25)
        finally:
            _out, _ = listener_proc.communicate(timeout=12)
        text = res.stdout.strip()
    else:
        remote_listener = subprocess.Popen(
            ssh_base(ssh_key) + [remote, encode_remote_py(listener_code)],
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True
        )
        assert remote_listener.stdout is not None
        first_line = remote_listener.stdout.readline().strip()
        if first_line != "LISTENING":
            remote_listener.kill()
            raise RuntimeError(f"Remote UDP probe listener failed to bind {port}: {first_line}")
        time.sleep(0.3)
        try:
            res = subprocess.run([sys.executable, "-c", sender_code], capture_output=True, text=True, timeout=25)
            text = res.stdout.strip()
        finally:
            out, _ = remote_listener.communicate(timeout=12)
    m = re.search(r"REPLIES=(\d+)\s+AVG_MS=([-\d.]+)", text)
    replies = int(m.group(1)) if m else 0
    avg_ms = float(m.group(2)) if m else -1.0
    return {"port": port, "target_ip": target_ip, "replies": replies, "avg_rtt_ms": avg_ms, "ok": replies >= 3}


def udp_discovery_broadcast_probe(remote: str, ssh_key: str, discovery_port: int = 24562) -> dict:
    listener_code = "\n".join([
        "import socket, time",
        "s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)",
        "s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)",
        f"s.bind(('0.0.0.0', {discovery_port}))",
        "s.settimeout(0.25)",
        "print('LISTENING', flush=True)",
        "end = time.monotonic() + 5.0",
        "count = 0",
        "src = ''",
        "while time.monotonic() < end:",
        "    try:",
        "        data, addr = s.recvfrom(4096)",
        "    except socket.timeout:",
        "        continue",
        "    if data == b'OT_DISCO_PROBE':",
        "        count += 1",
        "        src = addr[0]",
        "        break",
        "s.close()",
        "print(f'BCAST={count} SRC={src}', flush=True)",
    ])
    remote_listener = subprocess.Popen(
        ssh_base(ssh_key) + [remote, encode_remote_py(listener_code)],
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True
    )
    assert remote_listener.stdout is not None
    first_line = remote_listener.stdout.readline().strip()
    if first_line != "LISTENING":
        remote_listener.kill()
        return {"port": discovery_port, "ok": False, "error": first_line}
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_BROADCAST, 1)
    for _ in range(4):
        try:
            sock.sendto(b"OT_DISCO_PROBE", ("255.255.255.255", discovery_port))
        except OSError:
            pass
        time.sleep(0.25)
    sock.close()
    out, _ = remote_listener.communicate(timeout=10)
    m = re.search(r"BCAST=(\d+)\s+SRC=(\S*)", out)
    count = int(m.group(1)) if m else 0
    return {"port": discovery_port, "ok": count > 0, "packets": count, "src": m.group(2) if m else ""}


def build_remote_runner_command(
    remote_godot: str,
    remote_repo: str,
    profile_dir: str,
    log_path: str,
    script_res: str,
    extra_args: list[str],
) -> str:
    runner_py = "\n".join([
        "import os, subprocess, sys",
        "sys.stdout.reconfigure(encoding='utf-8', errors='replace')",
        f"p = r'{profile_dir}'",
        "os.makedirs(p, exist_ok=True)",
        "env = dict(os.environ)",
        "env['PYTHONUTF8'] = '1'",
        "env['PYTHONIOENCODING'] = 'utf-8'",
        "env['APPDATA'] = os.path.join(p, 'appdata')",
        "env['LOCALAPPDATA'] = os.path.join(p, 'localappdata')",
        "os.makedirs(env['APPDATA'], exist_ok=True)",
        "os.makedirs(env['LOCALAPPDATA'], exist_ok=True)",
        f"os.makedirs(os.path.dirname(r'{log_path}'), exist_ok=True)",
        f"cmd = [r'{remote_godot}', '--headless', '--path', r'{remote_repo}', '--log-file', r'{log_path}', '--script', r'{script_res}', '--'] + {extra_args!r}",
        f"proc = subprocess.Popen(cmd, cwd=r'{remote_repo}', env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding='utf-8', errors='replace')",
        "for line in proc.stdout:",
        "    print(line, end='', flush=True)",
        "sys.exit(proc.wait())",
    ])
    return encode_remote_py(runner_py)


def spawn_local_godot(
    local_godot: str,
    profile_dir: Path,
    log_path: Path,
    script_res: str,
    extra_args: list[str],
    windowed: bool = False,
) -> tuple[subprocess.Popen[str], list[str], threading.Thread]:
    env = dict(os.environ)
    env["APPDATA"] = str(profile_dir / "appdata")
    env["LOCALAPPDATA"] = str(profile_dir / "localappdata")
    Path(env["APPDATA"]).mkdir(parents=True, exist_ok=True)
    Path(env["LOCALAPPDATA"]).mkdir(parents=True, exist_ok=True)
    log_path.parent.mkdir(parents=True, exist_ok=True)
    cmd = [local_godot]
    if not windowed:
        cmd.append("--headless")
    cmd += [
        "--path", str(ROOT),
        "--log-file", str(log_path), "--script", script_res, "--", *extra_args
    ]
    proc = subprocess.Popen(
        cmd, cwd=ROOT, env=env, stdin=subprocess.DEVNULL,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        text=True, encoding="utf-8", errors="replace",
    )
    lines: list[str] = []

    def _drain() -> None:
        assert proc.stdout is not None
        for line in proc.stdout:
            lines.append(line)

    t = threading.Thread(target=_drain, daemon=True)
    t.start()
    return proc, lines, t


def spawn_remote_godot(
    remote: str,
    ssh_key: str,
    remote_godot: str,
    remote_repo: str,
    profile_dir: str,
    log_path: str,
    script_res: str,
    extra_args: list[str],
) -> tuple[subprocess.Popen[str], list[str], threading.Thread]:
    cmd = ssh_base(ssh_key) + ["-n", remote,
        build_remote_runner_command(remote_godot, remote_repo, profile_dir, log_path, script_res, extra_args),
    ]
    proc = subprocess.Popen(
        cmd, stdin=subprocess.DEVNULL,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        text=True, encoding="utf-8", errors="replace",
    )
    lines: list[str] = []

    def _drain() -> None:
        assert proc.stdout is not None
        for line in proc.stdout:
            lines.append(line)

    t = threading.Thread(target=_drain, daemon=True)
    t.start()
    return proc, lines, t


def extract_hash(text: str) -> str:
    matches = FINAL_HASH_RE.findall(text)
    return matches[-1] if matches else ""


def wait_for_host_udp_bind(
    host_on_local: bool, remote: str, ssh_key: str, port: int, host_proc: subprocess.Popen[str], max_wait_s: int = 120
) -> bool:
    deadline = time.monotonic() + max_wait_s
    check_py = (
        "import subprocess; "
        "ns = subprocess.check_output(['netstat', '-ano', '-p', 'UDP'], text=True); "
        f"print('BOUND' if any(':{port} ' in l or l.rstrip().endswith(':{port}') for l in ns.splitlines()) else 'WAIT')"
    )
    while time.monotonic() < deadline:
        if host_proc.poll() is not None:
            return False
        try:
            if host_on_local:
                ns = subprocess.check_output(["netstat", "-ano", "-p", "UDP"], text=True, timeout=5)
                if any(f":{port} " in l or l.rstrip().endswith(f":{port}") for l in ns.splitlines()):
                    return True
            else:
                res = run_ssh(remote, ssh_key, encode_remote_py(check_py), timeout=15, check=False)
                if "BOUND" in res.stdout:
                    return True
        except Exception:
            pass
        time.sleep(2.5)
    return False


def kill_remote_godot_under_dir(remote: str, ssh_key: str, remote_dir: str) -> None:
    ps = (
        f"Get-CimInstance Win32_Process -Filter \"Name LIKE 'Godot%'\" | "
        f"Where-Object {{ $_.CommandLine -like '*{remote_dir}*' }} | "
        f"ForEach-Object {{ Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }}"
    )
    encoded_ps = base64.b64encode(ps.encode("utf-16-le")).decode("ascii")
    try:
        run_ssh(remote, ssh_key, f"powershell -NoProfile -EncodedCommand {encoded_ps}", timeout=20, check=False)
    except Exception:
        pass


def run_pair_suite(
    name: str,
    script_res: str,
    host_on_local: bool,
    local_ip: str,
    remote_ip: str,
    port: int,
    host_args: list[str],
    client_args: list[str],
    spectator_args: list[str] | None,
    timeout_s: int,
    ctx: dict,
    windowed_host: bool = False,
) -> dict:
    run_dir: Path = ctx["run_dir"]
    suite_dir = run_dir / name
    suite_dir.mkdir(parents=True, exist_ok=True)
    local_godot: str = ctx["local_godot"]
    remote: str = ctx["remote"]
    ssh_key: str = ctx["ssh_key"]
    remote_godot: str = ctx["remote_godot"]
    remote_repo: str = ctx["remote_repo"]
    remote_runs: str = f"{ctx['remote_dir']}\\runs\\{ctx['stamp']}\\{name}"

    started = time.monotonic()
    procs: list[tuple[str, subprocess.Popen[str], list[str], threading.Thread]] = []
    remote_logs: list[tuple[str, str]] = []

    with tempfile.TemporaryDirectory(prefix=f"ot-lan-{name}-") as local_tmp:
        local_profile = Path(local_tmp)
        try:
            if host_on_local:
                h_log = suite_dir / "host.engine.log"
                p_h, lines_h, th_h = spawn_local_godot(local_godot, local_profile / "host", h_log, script_res, host_args, windowed=windowed_host)
                procs.append(("host", p_h, lines_h, th_h))
                print(f"     Waiting for local host to bind UDP {port}...", flush=True)
                wait_for_host_udp_bind(True, remote, ssh_key, port, p_h, max_wait_s=120)

                c_rlog = f"{remote_runs}\\client.engine.log"
                p_c, lines_c, th_c = spawn_remote_godot(
                    remote, ssh_key, remote_godot, remote_repo,
                    f"{remote_runs}\\profile_client", c_rlog, script_res, client_args,
                )
                procs.append(("client", p_c, lines_c, th_c))
                remote_logs.append(("client.engine.log", c_rlog))

                if spectator_args is not None:
                    time.sleep(2.0)
                    s_rlog = f"{remote_runs}\\spectator.engine.log"
                    p_s, lines_s, th_s = spawn_remote_godot(
                        remote, ssh_key, remote_godot, remote_repo,
                        f"{remote_runs}\\profile_spectator", s_rlog, script_res, spectator_args,
                    )
                    procs.append(("spectator", p_s, lines_s, th_s))
                    remote_logs.append(("spectator.engine.log", s_rlog))
            else:
                h_rlog = f"{remote_runs}\\host.engine.log"
                p_h, lines_h, th_h = spawn_remote_godot(
                    remote, ssh_key, remote_godot, remote_repo,
                    f"{remote_runs}\\profile_host", h_rlog, script_res, host_args,
                )
                procs.append(("host", p_h, lines_h, th_h))
                remote_logs.append(("host.engine.log", h_rlog))
                print(f"     Waiting for remote host ({remote_ip}) to bind UDP {port} (max 62s lead before client boot)...", flush=True)
                wait_for_host_udp_bind(False, remote, ssh_key, port, p_h, max_wait_s=62)

                c_log = suite_dir / "client.engine.log"
                p_c, lines_c, th_c = spawn_local_godot(local_godot, local_profile / "client", c_log, script_res, client_args)
                procs.append(("client", p_c, lines_c, th_c))

            seen_done: set[str] = set()
            deadline = time.monotonic() + timeout_s
            while time.monotonic() < deadline:
                for label, p, _, _ in procs:
                    if label not in seen_done and p.poll() is not None:
                        seen_done.add(label)
                        print(f"     [{name}] {label} exited rc={p.returncode} at {time.monotonic() - started:.1f}s", flush=True)
                if len(seen_done) == len(procs):
                    break
                time.sleep(0.3)

            timed_out = any(p.poll() is None for _, p, _, _ in procs)
            if timed_out:
                for _, p, _, _ in procs:
                    if p.poll() is None:
                        p.kill()
                kill_remote_godot_under_dir(remote, ssh_key, ctx["remote_dir"])

            outputs: dict[str, str] = {}
            codes: dict[str, int] = {}
            for label, p, lines, th in procs:
                th.join(timeout=5.0)
                code = p.wait(timeout=5) if p.poll() is None else p.returncode
                codes[label] = int(code)
                out_text = "".join(lines)
                outputs[label] = out_text
                (suite_dir / f"{label}.stdout.log").write_text(out_text, encoding="utf-8")

            for local_name, remote_path in remote_logs:
                try:
                    run_scp_from(remote, ssh_key, remote_path.replace("\\", "/"), suite_dir / local_name, timeout=30)
                except Exception:
                    pass

        except Exception:
            for _, p, _, _ in procs:
                if p.poll() is None:
                    p.kill()
            kill_remote_godot_under_dir(remote, ssh_key, ctx["remote_dir"])
            raise

    host_hash = extract_hash(outputs.get("host", ""))
    client_hash = extract_hash(outputs.get("client", ""))
    hash_match = bool(host_hash) and host_hash == client_hash
    all_zero = all(c == 0 for c in codes.values()) and not timed_out
    passed = all_zero and hash_match

    result = {
        "suite": name,
        "script": script_res,
        "host_machine": ctx["local_hostname"] if host_on_local else ctx["remote_hostname"],
        "client_machine": ctx["remote_hostname"] if host_on_local else ctx["local_hostname"],
        "host_ip": local_ip if host_on_local else remote_ip,
        "port": port,
        "duration_s": round(time.monotonic() - started, 2),
        "timed_out": timed_out,
        "exit_codes": codes,
        "host_final_state_sha256": host_hash,
        "client_final_state_sha256": client_hash,
        "hash_match": hash_match,
        "passed": passed,
        "outputs": outputs,
    }
    return result


def run_replay_verification_on_remote(suite_res: dict, local_replay_path: Path, ctx: dict) -> dict:
    run_dir: Path = ctx["run_dir"]
    suite_dir = run_dir / "m11"
    remote: str = ctx["remote"]
    ssh_key: str = ctx["ssh_key"]
    remote_runs: str = f"{ctx['remote_dir']}\\runs\\{ctx['stamp']}\\m11"
    remote_replay = f"{remote_runs}\\transferred.otreplay"
    expected_hash = suite_res["host_final_state_sha256"]

    run_scp_to(remote, ssh_key, local_replay_path, remote_replay.replace("\\", "/"), timeout=60)
    rlog = f"{remote_runs}\\replay.engine.log"
    extra = [
        f"--verify-replay={remote_replay.replace(chr(92), '/')}",
        f"--expected-hash={expected_hash}",
    ]
    p_r, lines_r, th_r = spawn_remote_godot(
        remote, ssh_key, ctx["remote_godot"], ctx["remote_repo"],
        f"{remote_runs}\\profile_replay", rlog,
        "res://tests/test_lan_m11_and_replay_network.gd", extra,
    )
    code = p_r.wait(timeout=90)
    th_r.join(timeout=5.0)
    out_text = "".join(lines_r)
    (suite_dir / "replay.stdout.log").write_text(out_text, encoding="utf-8")
    replay_hash = extract_hash(out_text)
    return {
        "exit_code": int(code),
        "replay_final_state_sha256": replay_hash,
        "matches_host": bool(replay_hash) and replay_hash == expected_hash,
        "passed": int(code) == 0 and bool(replay_hash) and replay_hash == expected_hash,
    }


def run_gui_replay_verification_on_remote(suite_res: dict, local_replay_path: Path, ctx: dict) -> dict:
    """Transfer the UI-exported .otreplay to Machine B and scrub it through
    ReplayControlsBar (--verify-replay-ui role of the GUI checklist suite)."""
    run_dir: Path = ctx["run_dir"]
    suite_dir = run_dir / "gui-checklist"
    remote: str = ctx["remote"]
    ssh_key: str = ctx["ssh_key"]
    remote_runs: str = f"{ctx['remote_dir']}\\runs\\{ctx['stamp']}\\gui-checklist"
    remote_replay = f"{remote_runs}\\transferred.otreplay"
    expected_hash = suite_res["host_final_state_sha256"]

    run_scp_to(remote, ssh_key, local_replay_path, remote_replay.replace("\\", "/"), timeout=60)
    rlog = f"{remote_runs}\\replay-ui.engine.log"
    extra = [
        f"--verify-replay-ui={remote_replay.replace(chr(92), '/')}",
        f"--expected-hash={expected_hash}",
    ]
    p_r, lines_r, th_r = spawn_remote_godot(
        remote, ssh_key, ctx["remote_godot"], ctx["remote_repo"],
        f"{remote_runs}\\profile_replay_ui", rlog,
        "res://tests/test_lan_gui_checklist_network.gd", extra,
    )
    code = p_r.wait(timeout=180)
    th_r.join(timeout=5.0)
    out_text = "".join(lines_r)
    (suite_dir / "replay-ui.stdout.log").write_text(out_text, encoding="utf-8")
    replay_hash = extract_hash(out_text)
    return {
        "exit_code": int(code),
        "replay_final_state_sha256": replay_hash,
        "matches_host": bool(replay_hash) and replay_hash == expected_hash,
        "passed": int(code) == 0 and bool(replay_hash) and replay_hash == expected_hash,
    }


def parse_chaos_result(output: str) -> dict:
    m = CHAOS_RESULT_RE.search(output or "")
    if not m:
        return {}
    return {
        "steps": int(m.group(1)),
        "revision": int(m.group(2)),
        "oracle_violations": int(m.group(3)),
        "rejected": int(m.group(4)),
        "duplicates": int(m.group(5)),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--remote", required=True, help="SSH user@host, e.g. barba@192.168.101.12")
    parser.add_argument("--ssh-key", default=str(Path.home() / ".ssh" / "id_ed25519_codex_lan"))
    parser.add_argument("--local-godot", default=os.environ.get("GODOT", r"C:\Godot\4.7.2\Godot_v4.7.2-stable_win64_console.exe"))
    parser.add_argument("--remote-dir", default=r"C:\Users\barba\opentabletop-lan")
    parser.add_argument("--port", type=int, default=24560)
    parser.add_argument("--suites", default=",".join(ALL_SUITES))
    parser.add_argument("--include-fault-stress", action="store_true")
    parser.add_argument("--include-gui-checklist", action="store_true",
                        help="Run the Section 2 LAN GUI widget checklist (test_lan_gui_checklist_network.gd) + remote ReplayControlsBar scrubbing")
    parser.add_argument("--windowed-host-captures", action="store_true",
                        help="With --include-gui-checklist: run the Machine A host windowed (OpenGL) and save --capture-dir screenshots")
    parser.add_argument("--include-lan-chaos", action="store_true",
                        help="Run the 3 targeted cross-faction LAN chaos soak matchups (1 over udp_fault_proxy.py)")
    parser.add_argument("--chaos-only", default="",
                        help="Comma-separated subset of CHAOS_MATCHUPS names to run with --include-lan-chaos (default: all)")
    parser.add_argument("--skip-sync", action="store_true")
    parser.add_argument("--skip-preflight", action="store_true")
    args = parser.parse_args()

    selected_suites = [s.strip() for s in args.suites.split(",") if s.strip()]
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    run_dir = ROOT / ".tools" / f"lan-ssh-{stamp}"
    run_dir.mkdir(parents=True, exist_ok=True)

    remote_ip = resolve_remote_ip(args.remote)
    local_ip = detect_lan_ipv4(remote_ip)
    local_hostname = socket.gethostname()
    local_platform = platform.platform()

    print(f"[0/4] Provisioning remote {args.remote} ({remote_ip}) from {local_hostname} ({local_ip})...", flush=True)
    remote_godot, remote_hostname, remote_env = ensure_remote_godot(args.remote, args.ssh_key, args.remote_dir, args.local_godot)
    print(f"      Remote verified: {remote_hostname} | {remote_env}", flush=True)

    if args.skip_sync:
        tree_hash = "skipped"
        synced_count = 0
        remote_repo = f"{args.remote_dir}\\repo"
    else:
        print("[1/4] Syncing clean tracked repository tree (no third-party/legacy data)...", flush=True)
        tree_hash, synced_count, remote_repo = sync_repo_to_remote(args.remote, args.ssh_key, args.remote_dir, remote_godot)
        print(f"      Synced {synced_count} files; matching tree_sha256={tree_hash}", flush=True)

    preflight: dict = {}
    needs_a_host = (
        any(s in ("mirror", "tactical", "reconnect", "m11") for s in selected_suites)
        or args.include_fault_stress or args.include_gui_checklist or args.include_lan_chaos
    )
    if not args.skip_preflight:
        print(f"[2/4] Running UDP pre-flight probes (ENet {args.port} + Discovery 24562)...", flush=True)
        if needs_a_host:
            a_host_probe = udp_unicast_probe(True, args.remote, args.ssh_key, local_ip, args.port)
            print(f"      Machine A listening UDP {args.port} <- Machine B: {a_host_probe}", flush=True)
            if not a_host_probe["ok"]:
                print(
                    f"\nBLOCKED: Inbound UDP {args.port} to {local_ip} failed! "
                    "Allow UDP 24560 & 24562 on Machine A firewall before running LAN suites.",
                    file=sys.stderr,
                )
                return 2
        else:
            a_host_probe = {"skipped": True}
        if "reverse-mirror" in selected_suites or "reverse-reconnect" in selected_suites:
            b_host_probe = udp_unicast_probe(False, args.remote, args.ssh_key, remote_ip, args.port)
            print(f"      Machine B listening UDP {args.port} <- Machine A: {b_host_probe}", flush=True)
            if not b_host_probe["ok"]:
                print(
                    f"\nBLOCKED: Inbound UDP {args.port} to {remote_ip} failed for reverse-mirror!",
                    file=sys.stderr,
                )
                return 2
        else:
            b_host_probe = {"skipped": True}
        disco_probe = udp_discovery_broadcast_probe(args.remote, args.ssh_key, 24562)
        print(f"      LAN Discovery UDP 24562 broadcast: {disco_probe}", flush=True)
        preflight = {"a_host": a_host_probe, "b_host": b_host_probe, "discovery": disco_probe}
    else:
        disco_probe = {"ok": False}

    ctx = {
        "stamp": stamp,
        "run_dir": run_dir,
        "local_godot": args.local_godot,
        "local_hostname": local_hostname,
        "remote": args.remote,
        "remote_hostname": remote_hostname,
        "ssh_key": args.ssh_key,
        "remote_dir": args.remote_dir,
        "remote_godot": remote_godot,
        "remote_repo": remote_repo,
    }

    print("[3/4] Executing separate-machine LAN suites...", flush=True)
    suite_results: list[dict] = []

    for suite in selected_suites:
        print(f"  -> Running suite '{suite}'...", flush=True)
        if suite == "mirror":
            res = run_pair_suite(
                "mirror", "res://tests/test_current_reference_match_network.gd",
                True, local_ip, remote_ip, args.port,
                ["--host-test", "--cross-machine-test", f"--port={args.port}"],
                ["--client-test", "--cross-machine-test", f"--host-address={local_ip}", f"--port={args.port}"],
                None, 360, ctx,
            )
        elif suite == "tactical":
            res = run_pair_suite(
                "tactical", "res://tests/test_current_reference_match_network.gd",
                True, local_ip, remote_ip, args.port,
                ["--host-test", "--cross-machine-test", "--tactical-profile-test", f"--port={args.port}"],
                ["--client-test", "--cross-machine-test", "--tactical-profile-test", f"--host-address={local_ip}", f"--port={args.port}"],
                None, 360, ctx,
            )
        elif suite == "reconnect":
            res = run_pair_suite(
                "reconnect", "res://tests/test_lan_reconnect_mid_decision_network.gd",
                True, local_ip, remote_ip, args.port,
                ["--host-test", "--cross-machine-test", f"--port={args.port}"],
                ["--client-test", "--cross-machine-test", f"--host-address={local_ip}", f"--port={args.port}"],
                None, 240, ctx,
            )
        elif suite == "m11":
            local_replay = (run_dir / "m11" / "host.otreplay").resolve()
            c_args = ["--client-test", "--cross-machine-test", f"--host-address={local_ip}", f"--port={args.port}"]
            if disco_probe.get("ok"):
                c_args.append("--require-discovery")
            res = run_pair_suite(
                "m11", "res://tests/test_lan_m11_and_replay_network.gd",
                True, local_ip, remote_ip, args.port,
                [
                    "--host-test", "--cross-machine-test",
                    f"--host-address={local_ip}", f"--port={args.port}",
                    f"--export-replay={local_replay.as_posix()}",
                ],
                c_args,
                ["--spectator-test", "--cross-machine-test", f"--host-address={local_ip}", f"--port={args.port}"],
                240, ctx,
            )
            disco_match = DISCOVERY_RE.search(res["outputs"].get("client", ""))
            res["discovery_observed"] = bool(disco_match and disco_match.group(1).lower() == "true")
            if res["passed"] and local_replay.is_file():
                rep_check = run_replay_verification_on_remote(res, local_replay, ctx)
                res["remote_replay_check"] = rep_check
                res["passed"] = res["passed"] and rep_check["passed"]
        elif suite == "reverse-mirror":
            res = run_pair_suite(
                "reverse-mirror", "res://tests/test_current_reference_match_network.gd",
                False, local_ip, remote_ip, args.port,
                ["--host-test", "--cross-machine-test", f"--port={args.port}"],
                ["--client-test", "--cross-machine-test", f"--host-address={remote_ip}", f"--port={args.port}"],
                None, 360, ctx,
            )
        elif suite == "reverse-reconnect":
            res = run_pair_suite(
                "reverse-reconnect", "res://tests/test_lan_reconnect_mid_decision_network.gd",
                False, local_ip, remote_ip, args.port,
                ["--host-test", "--cross-machine-test", f"--port={args.port}"],
                ["--client-test", "--cross-machine-test", f"--host-address={remote_ip}", f"--port={args.port}"],
                None, 240, ctx,
            )
        else:
            raise ValueError(f"Unknown suite: {suite}")

        compact = {k: v for k, v in res.items() if k != "outputs"}
        suite_results.append(compact)
        print(f"     {'PASS' if res['passed'] else 'FAIL'} ({res['duration_s']}s) exits={res['exit_codes']} hash_match={res['hash_match']}", flush=True)

    if args.include_fault_stress:
        print("  -> Running suite 'fault-stress' via udp_fault_proxy.py...", flush=True)
        proxy_port = args.port + 1
        stats_path = run_dir / "fault-stress" / "proxy_stats.json"
        stats_path.parent.mkdir(parents=True, exist_ok=True)
        proxy_cmd = [
            sys.executable, str(ROOT / "tools" / "udp_fault_proxy.py"),
            "--listen-host", local_ip, "--listen-port", str(proxy_port),
            "--target-host", local_ip, "--target-port", str(args.port),
            "--latency-ms", "40", "--jitter-ms", "20", "--loss-pct", "2",
            "--reorder-pct", "3", "--blackout-at", "25", "--blackout-duration", "1.5",
            "--seed", "2026", "--stats-out", str(stats_path),
        ]
        proxy_proc = subprocess.Popen(proxy_cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        try:
            time.sleep(1.0)
            res = run_pair_suite(
                "fault-stress", "res://tests/test_lan_reconnect_mid_decision_network.gd",
                True, local_ip, remote_ip, proxy_port,
                ["--host-test", "--cross-machine-test", f"--port={args.port}"],
                ["--client-test", "--cross-machine-test", f"--host-address={local_ip}", f"--port={proxy_port}"],
                None, 240, ctx,
            )
        finally:
            proxy_proc.terminate()
            try:
                proxy_proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                proxy_proc.kill()
        if stats_path.is_file():
            res["proxy_stats"] = json.loads(stats_path.read_text(encoding="utf-8"))
        compact = {k: v for k, v in res.items() if k != "outputs"}
        suite_results.append(compact)
        print(f"     {'PASS' if res['passed'] else 'FAIL'} ({res['duration_s']}s) exits={res['exit_codes']} hash_match={res['hash_match']}", flush=True)

    if args.include_gui_checklist:
        print("  -> Running suite 'gui-checklist' (Section 2 LAN GUI widgets)...", flush=True)
        gui_replay = (run_dir / "gui-checklist" / "host.otreplay").resolve()
        gui_captures = run_dir / "gui-checklist" / "captures"
        gui_captures.mkdir(parents=True, exist_ok=True)
        host_args = [
            "--host-test", "--cross-machine-test",
            f"--host-address={local_ip}", f"--port={args.port}",
            f"--export-replay={gui_replay.as_posix()}",
        ]
        if args.windowed_host_captures:
            host_args.append(f"--capture-dir={gui_captures.resolve().as_posix()}")
        res = run_pair_suite(
            "gui-checklist", "res://tests/test_lan_gui_checklist_network.gd",
            True, local_ip, remote_ip, args.port,
            host_args,
            ["--client-test", "--cross-machine-test", f"--host-address={local_ip}", f"--port={args.port}"],
            None, 420, ctx,
            windowed_host=args.windowed_host_captures,
        )
        disco_match = DISCOVERY_RE.search(res["outputs"].get("client", ""))
        res["discovery_observed"] = bool(disco_match and disco_match.group(1).lower() == "true")
        res["screenshots"] = sorted(p.name for p in gui_captures.glob("*.png"))
        res["windowed_host_captures"] = bool(args.windowed_host_captures)
        if res["passed"] and gui_replay.is_file():
            rep_check = run_gui_replay_verification_on_remote(res, gui_replay, ctx)
            res["remote_replay_ui_check"] = rep_check
            res["passed"] = res["passed"] and rep_check["passed"]
        compact = {k: v for k, v in res.items() if k != "outputs"}
        suite_results.append(compact)
        print(f"     {'PASS' if res['passed'] else 'FAIL'} ({res['duration_s']}s) exits={res['exit_codes']} hash_match={res['hash_match']} discovery={res.get('discovery_observed')} screenshots={res.get('screenshots')}", flush=True)

    if args.include_lan_chaos:
        chaos_subset = [s.strip() for s in args.chaos_only.split(",") if s.strip()]
        for matchup in CHAOS_MATCHUPS:
            if chaos_subset and matchup["name"] not in chaos_subset:
                continue
            print(f"  -> Running suite '{matchup['name']}' ({matchup['faction_a']} vs {matchup['faction_b']})...", flush=True)
            common = [
                "--cross-machine-test",
                f"--faction-a={matchup['faction_a']}",
                f"--faction-b={matchup['faction_b']}",
                f"--seed={matchup['seed']}",
                "--max-steps=4000",
                f"--duplicate-envelope-rate={matchup['duplicate_envelope_rate']}",
            ]
            proxy_proc = None
            client_port = args.port
            stats_path = run_dir / matchup["name"] / "proxy_stats.json"
            try:
                if matchup["fault_proxy"]:
                    client_port = args.port + 1
                    stats_path.parent.mkdir(parents=True, exist_ok=True)
                    proxy_cmd = [
                        sys.executable, str(ROOT / "tools" / "udp_fault_proxy.py"),
                        "--listen-host", local_ip, "--listen-port", str(client_port),
                        "--target-host", local_ip, "--target-port", str(args.port),
                        "--latency-ms", "40", "--jitter-ms", "20", "--loss-pct", "2",
                        "--reorder-pct", "3", "--blackout-at", "25", "--blackout-duration", "1.5",
                        "--seed", "2026", "--stats-out", str(stats_path),
                    ]
                    proxy_proc = subprocess.Popen(proxy_cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
                    time.sleep(1.0)
                res = run_pair_suite(
                    matchup["name"], "res://tests/test_lan_chaos_soak_network.gd",
                    True, local_ip, remote_ip, args.port,
                    ["--host-test", f"--port={args.port}", *common],
                    ["--client-test", f"--host-address={local_ip}", f"--port={client_port}", *common],
                    None, 900, ctx,
                )
            finally:
                if proxy_proc is not None:
                    proxy_proc.terminate()
                    try:
                        proxy_proc.wait(timeout=5)
                    except subprocess.TimeoutExpired:
                        proxy_proc.kill()
            res["chaos_result"] = parse_chaos_result(res["outputs"].get("host", ""))
            res["chaos_result_client"] = parse_chaos_result(res["outputs"].get("client", ""))
            res["fault_proxy"] = bool(matchup["fault_proxy"])
            res["duplicate_envelope_rate"] = matchup["duplicate_envelope_rate"]
            if matchup["fault_proxy"] and stats_path.is_file():
                res["proxy_stats"] = json.loads(stats_path.read_text(encoding="utf-8"))
            compact = {k: v for k, v in res.items() if k != "outputs"}
            suite_results.append(compact)
            print(f"     {'PASS' if res['passed'] else 'FAIL'} ({res['duration_s']}s) exits={res['exit_codes']} hash_match={res['hash_match']} chaos={res.get('chaos_result')}", flush=True)

    all_passed = all(r["passed"] for r in suite_results)
    summary = {
        "utc_completed": datetime.now(timezone.utc).isoformat(),
        "git_revision": git_revision_label(),
        "tree_sha256": tree_hash,
        "synced_file_count": synced_count,
        "machine_a": {"hostname": local_hostname, "ip": local_ip, "platform": local_platform, "godot": args.local_godot},
        "machine_b": {"hostname": remote_hostname, "ip": remote_ip, "env": remote_env, "godot": remote_godot},
        "preflight": preflight,
        "suites": suite_results,
        "all_passed": all_passed,
    }
    summary_path = run_dir / "summary.json"
    summary_path.write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print(f"\n[4/4] Saved consolidated LAN report: {summary_path}", flush=True)
    print(f"      OVERALL RESULT: {'PASS' if all_passed else 'FAIL'}", flush=True)
    return 0 if all_passed else 1


if __name__ == "__main__":
    sys.exit(main())
