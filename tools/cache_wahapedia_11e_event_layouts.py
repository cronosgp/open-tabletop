#!/usr/bin/env python3
"""Explicitly cache 11e Event Companion preview diagrams locally.

This tool is opt-in. The game never downloads third-party images automatically.
The destination lives under the ignored .tools/ directory and is not packaged.

Manifest retrieved from https://wahapedia.ru/wh40k11ed/the-rules/warhammer-event-companion/
(`WEC_Layouts`, 15 unordered Force Disposition pairs x Layouts A/B/C = 45 PNGs).

Modes:
  (default)      the three Take and Hold mirror diagrams (43-45)
  --mirrors      all 15 symmetric mirror diagrams (01-03, 10-12, 19-21, 28-30, 43-45)
  --pair FD1:FD2 the three diagrams (A/B/C) for one Force Disposition pair
  --all          all 45 Event Companion diagrams
  --files a,b    explicit comma-separated Wahapedia layout PNG filenames
  positional names are also accepted as explicit filenames

Every cached file and its URL, byte size and SHA-256 hash are recorded in
``<output>/manifest.json`` (the directory is git-ignored).
"""
from __future__ import annotations

import argparse
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path
from urllib.request import Request, urlopen

BASE_URL = "https://wahapedia.ru/wh40k11ed/img/maps/layouts/"
SOURCE_PAGE = "https://wahapedia.ru/wh40k11ed/the-rules/warhammer-event-companion/"
RETRIEVED = "2026-12-16"

# Complete WEC_Layouts manifest (pair key -> slot -> filename), transcribed
# from the Event Companion page retrieved 2026-12-16.
WEC_LAYOUTS: dict[str, dict[str, str]] = {
    "Disruption|Disruption": {
        "A": "01_Disruption_vs_Disruption_Layout_A.png",
        "B": "02_Disruption_vs_Disruption_Layout_B.png",
        "C": "03_Disruption_vs_Disruption_Layout_C.png",
    },
    "Disruption|PriorityAssets": {
        "A": "04_Disruption_vs_Priority_Assets_Layout_A.png",
        "B": "05_Disruption_vs_Priority_Assets_Layout_B.png",
        "C": "06_Disruption_vs_Priority_Assets_Layout_C.png",
    },
    "Disruption|Reconnaissance": {
        "A": "07_Disruption_vs_Reconnaissance_Layout_A.png",
        "B": "08_Disruption_vs_Reconnaissance_Layout_B.png",
        "C": "09_Disruption_vs_Reconnaissance_Layout_C.png",
    },
    "PriorityAssets|PriorityAssets": {
        "A": "10_Priority_Assets_vs_Priority_Assets_Layout_A.png",
        "B": "11_Priority_Assets_vs_Priority_Assets_Layout_B.png",
        "C": "12_Priority_Assets_vs_Priority_Assets_Layout_C.png",
    },
    "Disruption|PurgeTheFoe": {
        "A": "13_Purge_the_Foe_vs_Disruption_Layout_A.png",
        "B": "14_Purge_the_Foe_vs_Disruption_Layout_B.png",
        "C": "15_Purge_the_Foe_vs_Disruption_Layout_C.png",
    },
    "PriorityAssets|PurgeTheFoe": {
        "A": "16_Purge_the_Foe_vs_Priority_Assets_Layout_A.png",
        "B": "17_Purge_the_Foe_vs_Priority_Assets_Layout_B.png",
        "C": "18_Purge_the_Foe_vs_Priority_Assets_Layout_C.png",
    },
    "PurgeTheFoe|PurgeTheFoe": {
        "A": "19_Purge_the_Foe_vs_Purge_the_Foe_Layout_A.png",
        "B": "20_Purge_the_Foe_vs_Purge_the_Foe_Layout_B.png",
        "C": "21_Purge_the_Foe_vs_Purge_the_Foe_Layout_C.png",
    },
    "PurgeTheFoe|Reconnaissance": {
        "A": "22_Purge_the_Foe_vs_Reconnaissance_Layout_A.png",
        "B": "23_Purge_the_Foe_vs_Reconnaissance_Layout_B.png",
        "C": "24_Purge_the_Foe_vs_Reconnaissance_Layout_C.png",
    },
    "PriorityAssets|Reconnaissance": {
        "A": "25_Reconnaissance_vs_Priority_Assets_Layout_A.png",
        "B": "26_Reconnaissance_vs_Priority_Assets_Layout_B.png",
        "C": "27_Reconnaissance_vs_Priority_Assets_Layout_C.png",
    },
    "Reconnaissance|Reconnaissance": {
        "A": "28_Reconnaissance_vs_Reconnaissance_Layout_A.png",
        "B": "29_Reconnaissance_vs_Reconnaissance_Layout_B.png",
        "C": "30_Reconnaissance_vs_Reconnaissance_Layout_C.png",
    },
    "Disruption|TakeAndHold": {
        "A": "31_Take_and_Hold_vs_Disruption_Layout_A.png",
        "B": "32_Take_and_Hold_vs_Disruption_Layout_B.png",
        "C": "33_Take_and_Hold_vs_Disruption_Layout_C.png",
    },
    "PriorityAssets|TakeAndHold": {
        "A": "34_Take_and_Hold_vs_Priority_Assets_Layout_A.png",
        "B": "35_Take_and_Hold_vs_Priority_Assets_Layout_B.png",
        "C": "36_Take_and_Hold_vs_Priority_Assets_Layout_C.png",
    },
    "PurgeTheFoe|TakeAndHold": {
        "A": "37_Take_and_Hold_vs_Purge_the_Foe_Layout_A.png",
        "B": "38_Take_and_Hold_vs_Purge_the_Foe_Layout_B.png",
        "C": "39_Take_and_Hold_vs_Purge_the_Foe_Layout_C.png",
    },
    "Reconnaissance|TakeAndHold": {
        "A": "40_Take_and_Hold_vs_Reconnaissance_Layout_A.png",
        "B": "41_Take_and_Hold_vs_Reconnaissance_Layout_B.png",
        "C": "42_Take_and_Hold_vs_Reconnaissance_Layout_C.png",
    },
    "TakeAndHold|TakeAndHold": {
        "A": "43_Take_and_Hold_vs_Take_and_Hold_Layout_A.png",
        "B": "44_Take_and_Hold_vs_Take_and_Hold_Layout_B.png",
        "C": "45_Take_and_Hold_vs_Take_and_Hold_Layout_C.png",
    },
}

MIRROR_PAIRS = ("Disruption|Disruption", "PriorityAssets|PriorityAssets", "PurgeTheFoe|PurgeTheFoe", "Reconnaissance|Reconnaissance", "TakeAndHold|TakeAndHold")
DEFAULT_FILES = tuple(WEC_LAYOUTS["TakeAndHold|TakeAndHold"][slot] for slot in ("A", "B", "C"))

_DISPOSITION_TOKENS = {
    "takeandhold": "TakeAndHold",
    "take-and-hold": "TakeAndHold",
    "take_and_hold": "TakeAndHold",
    "purgethefoe": "PurgeTheFoe",
    "purge-the-foe": "PurgeTheFoe",
    "purge_the_foe": "PurgeTheFoe",
    "disruption": "Disruption",
    "reconnaissance": "Reconnaissance",
    "priorityassets": "PriorityAssets",
    "priority-assets": "PriorityAssets",
    "priority_assets": "PriorityAssets",
}


def _normalize_pair_token(token: str) -> str:
    key = token.strip().lower().replace(" ", "")
    if key not in _DISPOSITION_TOKENS:
        raise SystemExit(f"Unknown Force Disposition {token!r}; expected one of TakeAndHold, PurgeTheFoe, Disruption, Reconnaissance, PriorityAssets")
    return _DISPOSITION_TOKENS[key]


def _resolve_pair(pair: str) -> tuple[str, str]:
    separator_index = -1
    for separator in (":", "|", ",", "/"):
        separator_index = pair.find(separator)
        if separator_index >= 0:
            break
    if separator_index < 0:
        raise SystemExit(f"--pair expects FD1:FD2, got {pair!r}")
    first = _normalize_pair_token(pair[:separator_index])
    second = _normalize_pair_token(pair[separator_index + 1:])
    pair_key = f"{first}|{second}"
    if pair_key in WEC_LAYOUTS:
        return pair_key, pair_key
    reversed_key = f"{second}|{first}"
    if reversed_key in WEC_LAYOUTS:
        return pair_key, reversed_key
    raise SystemExit(f"No WEC layout pair for {pair!r}")


def _manifest_entries_for_pair(pair_key: str) -> list[dict[str, str]]:
    entries: list[dict[str, str]] = []
    canonical = pair_key if pair_key in WEC_LAYOUTS else next((k for k in WEC_LAYOUTS if set(k.split("|")) == set(pair_key.split("|"))), "")
    if not canonical:
        raise SystemExit(f"No WEC layout pair for {pair_key!r}")
    for slot in ("A", "B", "C"):
        filename = WEC_LAYOUTS[canonical][slot]
        entries.append({"pair": pair_key, "slot": slot, "filename": filename})
    return entries


def _resolve_selection(args: argparse.Namespace) -> list[dict[str, str]]:
    selected: list[dict[str, str]] = []
    seen: set[str] = set()

    def add(entry: dict[str, str]) -> None:
        filename = entry["filename"]
        if filename in seen:
            return
        seen.add(filename)
        selected.append(entry)

    if args.all:
        for pair_key in sorted(WEC_LAYOUTS):
            for slot in ("A", "B", "C"):
                add({"pair": pair_key, "slot": slot, "filename": WEC_LAYOUTS[pair_key][slot]})
    if args.mirrors:
        for pair_key in MIRROR_PAIRS:
            for slot in ("A", "B", "C"):
                add({"pair": pair_key, "slot": slot, "filename": WEC_LAYOUTS[pair_key][slot]})
    for raw_pair in args.pair or []:
        requested, _canonical = _resolve_pair(raw_pair)
        for entry in _manifest_entries_for_pair(requested):
            add(entry)
    if args.files:
        for filename in (part.strip() for part in args.files.split(",") if part.strip()):
            add({"pair": "", "slot": "", "filename": filename})
    for filename in args.names:
        add({"pair": "", "slot": "", "filename": filename})
    if not selected:
        for pair_key in ("TakeAndHold|TakeAndHold",):
            for slot in ("A", "B", "C"):
                add({"pair": pair_key, "slot": slot, "filename": WEC_LAYOUTS[pair_key][slot]})
    for entry in selected:
        filename = entry["filename"]
        if "/" in filename or "\\" in filename or ".." in filename or not filename.lower().endswith(".png"):
            raise SystemExit(f"Unsafe or non-PNG layout filename: {filename!r}")
    return selected


def _load_manifest(path: Path) -> dict:
    if path.is_file():
        try:
            parsed = json.loads(path.read_text(encoding="utf-8"))
            if isinstance(parsed, dict):
                return parsed
        except (OSError, ValueError):
            pass
    return {
        "source_page": SOURCE_PAGE,
        "base_url": BASE_URL,
        "manifest_retrieved": RETRIEVED,
        "files": [],
    }


def _write_manifest(path: Path, manifest: dict) -> None:
    manifest["updated_utc"] = datetime.now(timezone.utc).isoformat()
    manifest["files"] = sorted(manifest.get("files", []), key=lambda item: str(item.get("filename", "")))
    path.write_text(json.dumps(manifest, indent=2), encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument(
        "--output",
        type=Path,
        default=Path(".tools/wahapedia-cache/11e-event-layouts"),
        help="local ignored cache directory (default: %(default)s)",
    )
    parser.add_argument("--files", default="", help="comma-separated Wahapedia layout PNG filenames to cache")
    parser.add_argument("--mirrors", action="store_true", help="cache all 15 symmetric mirror diagrams (5 pairs x A/B/C)")
    parser.add_argument("--pair", action="append", default=[], metavar="FD1:FD2", help="cache A/B/C diagrams for one Force Disposition pair (repeatable)")
    parser.add_argument("--all", action="store_true", help="cache all 45 Event Companion diagrams")
    parser.add_argument("--force", action="store_true", help="re-download files that already exist in the cache")
    parser.add_argument("names", nargs="*", help="optional positional PNG filenames to cache")
    args = parser.parse_args()
    entries = _resolve_selection(args)
    args.output.mkdir(parents=True, exist_ok=True)
    manifest_path = args.output / "manifest.json"
    manifest = _load_manifest(manifest_path)
    files_by_name = {str(item.get("filename", "")): item for item in manifest.get("files", []) if isinstance(item, dict)}
    total_bytes = 0
    for entry in entries:
        filename = entry["filename"]
        target = args.output / filename
        url = BASE_URL + filename
        cached_at = datetime.now(timezone.utc).isoformat()
        if target.exists() and not args.force:
            data = target.read_bytes()
            if not data.startswith(b"\x89PNG\r\n\x1a\n"):
                raise RuntimeError(f"Cached file {target} is not a PNG; re-run with --force")
            digest = hashlib.sha256(data).hexdigest()
            print(f"Cached {filename} already present ({target.stat().st_size} bytes, sha256 {digest})")
            cached_at = str(files_by_name.get(filename, {}).get("cached_at", cached_at))
            data_len = target.stat().st_size
        else:
            request = Request(url, headers={"User-Agent": "OpenTabletop local preview cache"})
            with urlopen(request, timeout=30) as response:
                if response.status != 200:
                    raise RuntimeError(f"Could not fetch {filename}: HTTP {response.status}")
                data = response.read()
            if not data.startswith(b"\x89PNG\r\n\x1a\n"):
                raise RuntimeError(f"The response for {filename} is not a PNG image")
            target.write_bytes(data)
            digest = hashlib.sha256(data).hexdigest()
            data_len = len(data)
            print(f"Cached {filename} ({len(data)} bytes, sha256 {digest}) -> {target}")
        total_bytes += data_len
        files_by_name[filename] = {
            "filename": filename,
            "pair": entry.get("pair", ""),
            "slot": entry.get("slot", ""),
            "url": url,
            "bytes": data_len,
            "sha256": digest,
            "cached_at": cached_at,
            "source_page": SOURCE_PAGE,
            "source_retrieved": RETRIEVED,
        }
    manifest["files"] = list(files_by_name.values())
    _write_manifest(manifest_path, manifest)
    print(f"Manifest updated: {manifest_path} ({len(manifest['files'])} cached entries, {total_bytes} bytes processed)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
