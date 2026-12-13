"""Visual UI regression diffing (industry item #3B).

Captures OpenGL screenshots of key screens at 1280x720 and 1920x1080
(100% and 120% UI scale) via tools/capture_ui_baselines.gd, then compares
them against local baselines in .tools/visual-baselines/ with a pure-stdlib
PNG decoder (no Pillow dependency) and channel-tolerance pixel comparison.
Changed runs write red-highlight diff PNGs to .tools/visual-diffs/<run-id>/.
Baselines stay git-ignored and machine-local; the committed regression
contract is tests/golden/*.json (run_golden_masters.py).

Usage:
  python tools/visual_regression.py --godot <path> --capture-only
  python tools/visual_regression.py --godot <path> --update-baselines
  python tools/visual_regression.py --threshold-pct 0.5   # compare last captures
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import struct
import subprocess
import sys
import zlib
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BASELINES_DIR = ROOT / ".tools" / "visual-baselines"
CAPTURES_DIR = ROOT / ".tools" / "visual-captures"
DIFFS_DIR = ROOT / ".tools" / "visual-diffs"

CAPTURE_MATRIX = [(1280, 720, 1.0), (1280, 720, 1.2), (1920, 1080, 1.0), (1920, 1080, 1.2)]
DEFAULT_SCREENS = "main-menu,match-hud,army-builder,battlefield-editor,mission-overview"
CHANNEL_TOLERANCE = 8


# --- Pure-stdlib PNG codec (8-bit gray/RGB/RGBA, non-interlaced) ---------------

def decode_png(data: bytes):
    if not data.startswith(b"\x89PNG\r\n\x1a\n"):
        raise ValueError("not a PNG")
    pos = 8
    idat = bytearray()
    width = height = bit_depth = color_type = None
    while pos < len(data):
        length = struct.unpack(">I", data[pos:pos + 4])[0]
        kind = data[pos + 4:pos + 8]
        chunk = data[pos + 8:pos + 8 + length]
        if kind == b"IHDR":
            width, height, bit_depth, color_type = struct.unpack(">IIBB", chunk[:10])
        elif kind == b"IDAT":
            idat.extend(chunk)
        elif kind == b"IEND":
            break
        pos += 12 + length
    if width is None or bit_depth != 8:
        raise ValueError(f"unsupported PNG depth/header: depth={bit_depth}")
    channels = {0: 1, 2: 3, 6: 4}.get(color_type)
    if channels is None:
        raise ValueError(f"unsupported color type {color_type}")
    raw = zlib.decompress(bytes(idat))
    stride = width * channels
    rows = []
    prev = bytearray(stride)
    offset = 0
    for _y in range(height):
        filter_type = raw[offset]
        offset += 1
        line = bytearray(raw[offset:offset + stride])
        offset += stride
        if filter_type == 1:
            for i in range(channels, stride):
                line[i] = (line[i] + line[i - channels]) & 0xFF
        elif filter_type == 2:
            for i in range(stride):
                line[i] = (line[i] + prev[i]) & 0xFF
        elif filter_type == 3:
            for i in range(stride):
                left = line[i - channels] if i >= channels else 0
                line[i] = (line[i] + (left + prev[i]) // 2) & 0xFF
        elif filter_type == 4:
            for i in range(stride):
                a = line[i - channels] if i >= channels else 0
                b = prev[i]
                c = prev[i - channels] if i >= channels else 0
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                predictor = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                line[i] = (line[i] + predictor) & 0xFF
        elif filter_type != 0:
            raise ValueError(f"unsupported PNG filter {filter_type}")
        row = []
        for x in range(width):
            base = x * channels
            if channels == 1:
                v = line[base]
                row.append((v, v, v, 255))
            elif channels == 3:
                row.append((line[base], line[base + 1], line[base + 2], 255))
            else:
                row.append((line[base], line[base + 1], line[base + 2], line[base + 3]))
        rows.append(row)
        prev = line
    return width, height, rows


def _png_chunk(kind: bytes, payload: bytes) -> bytes:
    return struct.pack(">I", len(payload)) + kind + payload + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF)


def encode_png(width: int, height: int, rows) -> bytes:
    raw = bytearray()
    for row in rows:
        raw.append(0)
        for r, g, b, a in row:
            raw.extend((r, g, b, a))
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + _png_chunk(b"IHDR", ihdr)
            + _png_chunk(b"IDAT", zlib.compress(bytes(raw), 6))
            + _png_chunk(b"IEND", b""))


def compare_images(expected, actual):
    """Return (changed_pct, diff_rows|None). Rows are (w,h,pixels) triples."""
    ew, eh, epix = expected
    aw, ah, apix = actual
    if (ew, eh) != (aw, ah):
        return 100.0, None
    changed = 0
    total = ew * eh
    diff_rows = []
    for y in range(eh):
        diff_row = []
        for x in range(ew):
            e = epix[y][x]
            a = apix[y][x]
            if max(abs(e[0] - a[0]), abs(e[1] - a[1]), abs(e[2] - a[2])) > CHANNEL_TOLERANCE:
                changed += 1
                diff_row.append((255, 0, 64, 255))
            else:
                diff_row.append((a[0] // 3, a[1] // 3, a[2] // 3, 255))
        diff_rows.append(diff_row)
    return (changed * 100.0 / total if total else 0.0), diff_rows


def capture_run(godot: str, screens: str, stamp: str) -> Path:
    captures = CAPTURES_DIR / stamp
    captures.mkdir(parents=True, exist_ok=True)
    for width, height, scale in CAPTURE_MATRIX:
        out_dir = captures / f"{width}x{height}_scale{int(scale * 100)}"
        # Windowed (not --headless): the dummy headless rendering server has
        # no root framebuffer, so screenshots need a real RenderingServer.
        cmd = [godot, "--path", str(ROOT), "--script",
               "res://tools/capture_ui_baselines.gd", "--",
               "--out", str(out_dir), "--width", str(width), "--height", str(height),
               "--scale", str(scale), "--screens", screens]
        proc = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, timeout=900)
        if proc.returncode != 0:
            raise RuntimeError(f"capture failed ({width}x{height}@{scale}):\n{proc.stdout[-1500:]}\n{proc.stderr[-1500:]}")
    return captures


def latest_captures() -> Path | None:
    if not CAPTURES_DIR.exists():
        return None
    dirs = [p for p in CAPTURES_DIR.iterdir() if p.is_dir() and list(p.rglob("*.png"))]
    return max(dirs, key=lambda p: p.stat().st_mtime) if dirs else None


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    parser.add_argument("--capture-only", action="store_true")
    parser.add_argument("--update-baselines", action="store_true")
    parser.add_argument("--threshold-pct", type=float, default=0.5)
    parser.add_argument("--screens", default=DEFAULT_SCREENS)
    parser.add_argument("--captures", default="", help="existing captures directory to compare")
    args = parser.parse_args()

    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    captures = Path(args.captures) if args.captures else None
    godot_resolvable = Path(args.godot).exists() or shutil.which(args.godot) is not None
    if captures is None and (args.capture_only or not latest_captures() or (args.update_baselines and godot_resolvable)):
        if not godot_resolvable:
            print(f"error: Godot binary not found: {args.godot} (pass --godot)", file=sys.stderr)
            return 2
        captures = capture_run(args.godot, args.screens, stamp)
        print(f"captured -> {captures}")
    if captures is None:
        captures = latest_captures()
    if args.capture_only:
        print("capture-only: done (no comparison performed)")
        return 0

    if args.update_baselines:
        BASELINES_DIR.mkdir(parents=True, exist_ok=True)
        copied = 0
        for png in captures.rglob("*.png"):
            rel = png.relative_to(captures)
            dest = BASELINES_DIR / rel
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(png.read_bytes())
            copied += 1
        print(f"baselines updated: {copied} png(s) -> {BASELINES_DIR}")
        return 0 if copied else 1

    diffs_dir = DIFFS_DIR / stamp
    failures = 0
    compared = 0
    for png in sorted(captures.rglob("*.png")):
        rel = png.relative_to(captures)
        baseline = BASELINES_DIR / rel
        if not baseline.exists():
            print(f"{rel}: MISSING baseline (run with --update-baselines)")
            failures += 1
            continue
        expected = decode_png(baseline.read_bytes())
        actual = decode_png(png.read_bytes())
        pct, diff_rows = compare_images(expected, actual)
        compared += 1
        status = "pass" if pct <= args.threshold_pct else "FAIL"
        print(f"{rel}: {status} changed={pct:.3f}% (threshold {args.threshold_pct}%)")
        if pct > args.threshold_pct:
            failures += 1
            if diff_rows is not None:
                diffs_dir.mkdir(parents=True, exist_ok=True)
                diff_path = diffs_dir / (rel.stem + ".diff.png")
                diff_path.parent.mkdir(parents=True, exist_ok=True)
                diff_path.write_bytes(encode_png(actual[0], actual[1], diff_rows))
                print(f"  diff -> {diff_path}")
    print(f"visual regression: compared={compared} failures={failures}")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
