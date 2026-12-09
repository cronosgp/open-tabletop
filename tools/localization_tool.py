"""Community localization workflow CLI for data/locales/ui_strings.csv (M12-C).

Subcommands:
  audit         Validate key naming, placeholder parity, WH40k rules-term
                preservation, and completion percentages across all locale columns.
  template      Generate a contributor CSV template for a new target locale.
  extract-keys  Scan scripts/ for UiText.t("UI_...") calls and report any
                referenced keys missing from data/locales/ui_strings.csv.
"""
from __future__ import annotations

import argparse
import csv
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "data/locales/ui_strings.csv"
KEY_PATTERN = re.compile(r"^UI_[A-Z0-9_]+$")
FORMAT_PLACEHOLDERS = re.compile(r"%[-+0-9.*]*[sdif]")
UITEXT_CALL_PATTERN = re.compile(r'UiText\.t\(\s*"([A-Z0-9_]+)"')
RULES_TERMS_ENGLISH = ("Warlord", "Combat Doctrine", "Deployment", "Movement", "OC", "CP")


def load_catalog(path: Path = CATALOG_PATH) -> tuple[list[str], list[list[str]]]:
    with path.open("r", encoding="utf-8", newline="") as handle:
        rows = list(csv.reader(handle))
    if not rows or rows[0][0] != "keys":
        raise ValueError(f"Invalid header in {path}: expected leading 'keys' column.")
    return rows[0], rows[1:]


def audit_catalog(path: Path = CATALOG_PATH) -> dict:
    header, rows = load_catalog(path)
    locales = header[1:]
    errors: list[str] = []
    warnings: list[str] = []
    seen: set[str] = set()
    counts = {loc: 0 for loc in locales}

    for line_no, row in enumerate(rows, start=2):
        if len(row) != len(header):
            errors.append(f"Row {line_no}: expected {len(header)} columns, got {len(row)}.")
            continue
        key = row[0]
        if not KEY_PATTERN.match(key):
            errors.append(f"Row {line_no}: invalid key '{key}'.")
        if key in seen:
            errors.append(f"Row {line_no}: duplicate key '{key}'.")
        seen.add(key)

        en_val = row[1]
        if not en_val.strip():
            errors.append(f"Row {line_no}: empty English string for {key}.")
            continue
        en_ph = FORMAT_PLACEHOLDERS.findall(en_val)
        for col_idx, loc in enumerate(locales, start=1):
            val = row[col_idx]
            if not val.strip():
                if loc == "pt_BR":
                    errors.append(f"Row {line_no}: empty {loc} translation for {key}.")
                else:
                    warnings.append(f"Row {line_no}: missing {loc} translation for {key}.")
                continue
            counts[loc] += 1
            if loc != "en":
                ph = FORMAT_PLACEHOLDERS.findall(val)
                if ph != en_ph:
                    errors.append(f"Row {line_no} ({loc}): placeholder mismatch for {key}: {ph} vs en {en_ph}.")
                for term in RULES_TERMS_ENGLISH:
                    if term in en_val and term != "Movement" and term not in val:
                        errors.append(f"Row {line_no} ({loc}): WH40k rules term '{term}' must remain in English for {key}.")

    total = len(rows)
    coverage = {
        loc: {
            "translated": counts[loc],
            "total": total,
            "percent": round((counts[loc] / total) * 100.0, 2) if total else 100.0,
        }
        for loc in locales
    }
    return {
        "ok": len(errors) == 0,
        "total_keys": total,
        "locales": locales,
        "coverage": coverage,
        "errors": errors,
        "warnings": warnings,
    }


def extract_script_keys(scripts_dir: Path = ROOT / "scripts", catalog_path: Path = CATALOG_PATH) -> dict:
    _, rows = load_catalog(catalog_path)
    defined = {row[0] for row in rows if row}
    referenced: set[str] = set()
    for gd in sorted(scripts_dir.rglob("*.gd")):
        text = gd.read_text(encoding="utf-8", errors="replace")
        for match in UITEXT_CALL_PATTERN.finditer(text):
            referenced.add(match.group(1))
    missing = sorted(referenced - defined)
    return {
        "ok": len(missing) == 0,
        "referenced_count": len(referenced),
        "defined_count": len(defined),
        "missing_keys": missing,
    }


def generate_template(locale: str, out_path: Path, catalog_path: Path = CATALOG_PATH) -> Path:
    _, rows = load_catalog(catalog_path)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    with out_path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["keys", "en", locale])
        for row in rows:
            if len(row) >= 2:
                writer.writerow([row[0], row[1], ""])
    return out_path


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="cmd", required=True)
    p_audit = sub.add_parser("audit", help="Audit localization catalog completeness and rules-term integrity.")
    p_audit.add_argument("--catalog", type=Path, default=CATALOG_PATH)

    p_tpl = sub.add_parser("template", help="Generate a contributor CSV translation template for a target locale.")
    p_tpl.add_argument("--locale", required=True)
    p_tpl.add_argument("--out", type=Path, required=True)
    p_tpl.add_argument("--catalog", type=Path, default=CATALOG_PATH)

    p_ext = sub.add_parser("extract-keys", help="Check that all UiText.t() keys referenced in scripts/ exist in catalog.")
    p_ext.add_argument("--catalog", type=Path, default=CATALOG_PATH)

    args = parser.parse_args(argv)
    if args.cmd == "audit":
        report = audit_catalog(args.catalog)
        print(json.dumps(report, indent=2))
        return 0 if report["ok"] else 1
    if args.cmd == "extract-keys":
        report = extract_script_keys(ROOT / "scripts", args.catalog)
        print(json.dumps(report, indent=2))
        return 0 if report["ok"] else 1
    if args.cmd == "template":
        out = generate_template(args.locale, args.out, args.catalog)
        print(f"Wrote localization template for '{args.locale}' -> {out}")
        return 0
    return 1


if __name__ == "__main__":
    sys.exit(main())
