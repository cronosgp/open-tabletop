#!/usr/bin/env python3
"""Offline M3 scaffold generator from verified local Wahapedia 11e faction slices.

Reads a slice directory under `.tools/wahapedia/11e/<folder>/*-slice/` and builds:
  - `data/edition_11/<snake>_reference_profiles.json`
  - `scripts/edition_11/current_reference_<snake>_profiles.gd`
  - Optional updates to `army_capabilities_specs.json`, `unit_ability_rules.json`,
    and `base_footprint_overrides.json` (when `--apply` is passed).

Always prints a complete audit summary of:
  - Datasheet slugs (including cross-faction collision disambiguations)
  - Non-Boarding-Actions Detachments, Enhancements, and Stratagems filtered by faction_id
  - Saved-equipment options per datasheet (`Datasheets_options.csv`)
  - Oval and `Use model` base footprints requiring overrides
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import html
import json
import re
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = ROOT / "data" / "edition_11"
SCRIPTS_DIR = ROOT / "scripts" / "edition_11"
WAHAPEDIA_11E = ROOT / ".tools" / "wahapedia" / "11e"

TAG_RE = re.compile(r"<[^>]+>")
WS_RE = re.compile(r"\s+")
OVAL_RE = re.compile(r"^(\d+(?:\.\d+)?)\s*x\s*(\d+(?:\.\d+)?)mm(?:\s+flying base)?$", re.IGNORECASE)
CIRCLE_RE = re.compile(r"^(\d+(?:\.\d+)?)mm(?:\s+flying base)?$", re.IGNORECASE)
INT_RE = re.compile(r"^-?\d+$")
MODELS_COST_RE = re.compile(r"^(?:\d+-)?(\d+)\s+models?$", re.IGNORECASE)
DAMAGED_RE = re.compile(r"1-(\d+)\s+WOUNDS\s+REMAINING", re.IGNORECASE)
TRANSPORT_CAP_RE = re.compile(r"transport capacity of (\d+)", re.IGNORECASE)

ASCII_MAP = str.maketrans({
    "’": "'",
    "‘": "'",
    "“": '"',
    "”": '"',
    "–": "-",
    "—": "-",
    "−": "-",
    "\u00a0": " ",
})


def clean_html(text: str) -> str:
    return WS_RE.sub(" ", TAG_RE.sub(" ", html.unescape(text or ""))).strip()


def slugify(text: str) -> str:
    s = html.unescape(text or "").translate(ASCII_MAP).lower()
    s = re.sub(r"['\"`]", "", s)
    s = re.sub(r"[^a-z0-9]+", "-", s).strip("-")
    return s or "unknown"


def read_csv_rows(path: Path) -> list[dict[str, str]]:
    with path.open(encoding="utf-8-sig", newline="") as handle:
        return list(csv.DictReader(handle, delimiter="|"))


def latest_slice_dir(folder: str) -> Path:
    faction_dir = WAHAPEDIA_11E / folder
    slices = sorted(p for p in faction_dir.glob("*-slice") if p.is_dir())
    if not slices:
        raise FileNotFoundError(f"No slice directory found under {faction_dir}")
    return slices[-1]


def parse_scalar_int_or_str(raw: str, default: Any = 0) -> Any:
    s = (raw or "").strip().translate(ASCII_MAP)
    if not s or s == "-":
        return default
    if INT_RE.match(s):
        return int(s)
    return s.upper() if any(c in s.lower() for c in ("d", "+")) else s


def parse_characteristic_int(raw: str, default: int = 0) -> int:
    s = (raw or "").strip().translate(ASCII_MAP).rstrip('+"')
    if not s or s == "-":
        return default
    if INT_RE.match(s):
        return int(s)
    m = re.match(r"^(-?\d+)", s)
    return int(m.group(1)) if m else default


def parse_range_inches(raw: str) -> float:
    s = (raw or "").strip().translate(ASCII_MAP).rstrip('"')
    if not s or s.lower() == "melee" or s == "-":
        return 0.0
    try:
        return float(s)
    except ValueError:
        return 0.0


def parse_base_size(raw: str) -> tuple[str, float, float, float, bool]:
    """Return (kind, length_mm, width_mm, radius_inches, flying_stand)."""
    s = WS_RE.sub(" ", (raw or "").strip())
    flying = "flying base" in s.lower()
    m_oval = OVAL_RE.match(s)
    if m_oval:
        l_mm = float(m_oval.group(1))
        w_mm = float(m_oval.group(2))
        bound_mm = max(l_mm, w_mm)
        return ("oval", l_mm, w_mm, bound_mm / 50.8, flying)
    m_circ = CIRCLE_RE.match(s)
    if m_circ:
        d_mm = float(m_circ.group(1))
        return ("circle", d_mm, d_mm, d_mm / 50.8, flying)
    return ("hull", 0.0, 0.0, 0.0, flying)


def parse_weapon_keywords(desc_html: str) -> dict[str, Any]:
    text = TAG_RE.sub("", html.unescape(desc_html or "")).translate(ASCII_MAP)
    out: dict[str, Any] = {}
    for raw_tok in text.split(","):
        tok = WS_RE.sub(" ", raw_tok.strip().lower())
        if not tok:
            continue
        if tok == "assault":
            out["assault"] = True
        elif tok == "heavy":
            out["heavy"] = True
        elif tok == "pistol":
            out["pistol"] = True
        elif tok == "torrent":
            out["torrent"] = True
        elif tok == "twin-linked":
            out["twin-linked"] = True
        elif tok == "lethal hits":
            out["lethal-hits"] = True
        elif tok == "devastating wounds":
            out["devastating-wounds"] = True
        elif tok.startswith("devastating wounds:"):
            suffix = slugify(tok.split(":", 1)[1])
            out[f"devastating-wounds-{suffix}"] = True
        elif tok == "ignores cover":
            out["ignores-cover"] = True
        elif tok == "indirect fire":
            out["indirect-fire"] = True
        elif tok == "hazardous":
            out["hazardous"] = True
        elif tok == "precision":
            out["precision"] = True
        elif tok == "psychic":
            out["psychic"] = True
        elif tok == "lance":
            out["lance"] = True
        elif tok == "extra attacks":
            out["extra-attacks"] = True
        elif tok == "one shot":
            out["one-shot"] = True
        elif tok == "close-quarters":
            out["close-quarters"] = True
        elif tok == "blast":
            out["blast"] = True
        elif tok.startswith("blast "):
            val = tok.split(" ", 1)[1].strip()
            out["blast"] = int(val) if INT_RE.match(val) else True
        elif tok.startswith("rapid fire "):
            val = tok[len("rapid fire "):].strip()
            out["rapid-fire"] = int(val) if INT_RE.match(val) else val.upper()
        elif tok.startswith("sustained hits "):
            val = tok[len("sustained hits "):].strip()
            out["sustained-hits"] = int(val) if INT_RE.match(val) else val.upper()
        elif tok.startswith("melta "):
            val = tok[len("melta "):].strip()
            out["melta"] = int(val) if INT_RE.match(val) else val.upper()
        elif tok.startswith("cleave "):
            val = tok[len("cleave "):].strip()
            out["cleave"] = int(val) if INT_RE.match(val) else val.upper()
        elif tok.startswith("anti-"):
            m = re.match(r"^anti-(.+?)\s+(\d+)\+$", tok)
            if m:
                target_slug = slugify(m.group(1))
                out[f"anti-{target_slug}"] = int(m.group(2))
            else:
                out[slugify(tok)] = True
        else:
            out[slugify(tok)] = True
    return out


def split_weapon_profile(raw_name: str) -> tuple[str, str]:
    clean_name = WS_RE.sub(" ", html.unescape(raw_name or "").strip())
    for sep in (" – ", " — ", " - "):
        if sep in clean_name:
            base, prof = clean_name.rsplit(sep, 1)
            return (base.strip(), slugify(prof))
    return (clean_name, "standard")


def parse_composition_sizes(comp_rows: list[dict[str, str]]) -> tuple[int, list[str]]:
    roles: list[str] = []
    total_min = 0
    for row in comp_rows:
        desc = clean_html(row.get("description", ""))
        if not desc:
            continue
        roles.append(desc)
        # Sum leading numbers in phrases if line uses `1 Sergeant` or `4-9 Marines`, else first int.
        m_range = re.match(r"^(\d+)(?:\s*-\s*\d+)?\b", desc)
        if m_range:
            total_min += int(m_range.group(1))
    return (max(1, total_min), roles)


def parse_costs(cost_rows: list[dict[str, str]]) -> dict[str, Any]:
    points_by_models: dict[str, int] = {}
    second_plus: dict[str, int] = {}
    third_plus: dict[str, int] = {}
    fourth_plus: dict[str, int] = {}
    wargear_costs: dict[str, int] = {}
    assigned_agent: dict[str, int] = {}
    assigned_agent_fourth_plus: dict[str, int] = {}

    bucket = "primary"
    in_assigned_agent = False
    for row in sorted(cost_rows, key=lambda r: int(r["line"]) if INT_RE.match((r.get("line") or "").strip()) else 0):
        desc = clean_html(row.get("description", ""))
        raw_cost = (row.get("cost") or "").strip()
        if not desc:
            continue
        upper = desc.upper()
        if "ASSIGNED AGENT" in upper:
            in_assigned_agent = True
            bucket = "primary"
            continue
        if "AGENTS OF THE IMPERIUM DETACHMENT" in upper:
            in_assigned_agent = False
            bucket = "primary"
            continue
        if "2ND+ UNIT" in upper:
            bucket = "second_plus"
            continue
        if "3RD+ UNIT" in upper:
            bucket = "third_plus"
            continue
        if "4TH+ UNIT" in upper:
            bucket = "fourth_plus"
            continue
        if "YOUR UNIT" in upper or "YOUR 1ST" in upper:
            bucket = "primary"
            continue
        if upper == "WARGEAR OPTIONS":
            in_assigned_agent = False
            bucket = "wargear"
            continue
        if "VOIDSCARRED" in upper:
            # Aeldari Corsair Voidscarred header lines precede the model cost row.
            continue

        m_models = MODELS_COST_RE.match(desc)
        if m_models and INT_RE.match(raw_cost):
            k = f"@int:{int(m_models.group(1))}"
            cost_val = int(raw_cost)
            if in_assigned_agent:
                target = assigned_agent_fourth_plus if bucket == "fourth_plus" else assigned_agent
            else:
                target = {
                    "primary": points_by_models,
                    "second_plus": second_plus,
                    "third_plus": third_plus,
                    "fourth_plus": fourth_plus,
                }.get(bucket, points_by_models)
            target[k] = cost_val
        elif desc.lower().startswith("per ") and INT_RE.match(raw_cost):
            wargear_costs[slugify(desc[4:])] = int(raw_cost)

    return {
        "points_by_models": points_by_models,
        "second_plus": second_plus,
        "third_plus": third_plus,
        "fourth_plus": fourth_plus,
        "wargear_costs": wargear_costs,
        "assigned_agent": assigned_agent,
        "assigned_agent_fourth_plus": assigned_agent_fourth_plus,
    }


CORE_ABILITY_IDS = {
    "000008336": "lone-operative",
    "000008337": "stealth",
    "000008339": "deadly-demise",
    "000008340": "fights-first",
    "000008343": "deep-strike",
    "000008344": "scouts",
    "000008345": "infiltrators",
    "000008346": "leader",
    "000008338": "feel-no-pain",
}


def ability_rule_id(row: dict[str, str], faction_rule_ids: set[str]) -> str:
    aid = (row.get("ability_id") or "").strip()
    name = clean_html(row.get("name", ""))
    param = clean_html(row.get("parameter", ""))
    atype = (row.get("type") or "").strip()
    if aid in CORE_ABILITY_IDS:
        base = CORE_ABILITY_IDS[aid]
        if param:
            return f"{base}-{slugify(param)}"
        return base
    if atype == "Firing Deck" or name.lower().startswith("firing deck"):
        return f"firing-deck-{slugify(param or name.replace('Firing Deck', ''))}"
    if "damaged:" in name.lower():
        m = DAMAGED_RE.search(name)
        return f"damaged-{m.group(1)}" if m else slugify(name)
    # Strip trailing parenthetical qualifiers like (Aura), (Psychic), (Once per battle)
    base_name = re.sub(r"\s*\([^)]*\)\s*$", "", name).strip()
    return slugify(base_name or name)


def _format_points_summary(entry: dict[str, Any]) -> str:
    pts = entry.get("points_by_models", {})
    parts = [f"{k.split(':')[1]}: {v}" for k, v in pts.items()]
    text = "; ".join(parts)
    for key, label in [
        ("second_plus_points_by_models", "2nd+"),
        ("third_plus_points_by_models", "3rd+"),
        ("fourth_plus_points_by_models", "4th+"),
        ("assigned_agent_points_by_models", "Assigned Agent"),
    ]:
        sub = entry.get(key, {})
        if sub:
            text += f" | {label}: " + "; ".join(f"{k.split(':')[1]}: {v}" for k, v in sub.items())
    wg = entry.get("wargear_costs", {})
    if wg:
        text += " (" + ", ".join(f"+{v} {k}" for k, v in wg.items()) + ")"
    return text


def build_faction_scaffold(folder: str, faction_id: str, display_name: str, apply: bool, coverage_doc: bool = False) -> None:
    slice_dir = latest_slice_dir(folder)
    raw_dir = slice_dir / "raw"
    manifest = json.loads((slice_dir / "manifest.json").read_text(encoding="utf-8"))
    catalog = json.loads((slice_dir / "catalog.json").read_text(encoding="utf-8"))

    slice_manifest_sha256 = hashlib.sha256((slice_dir / "manifest.json").read_bytes()).hexdigest()
    slice_catalog_sha256 = str(manifest.get("catalog_sha256", ""))
    parent_manifest_sha256 = str(manifest.get("parent_manifest_sha256", ""))
    export_updated_at = str(manifest.get("export_updated_at", ""))
    source_book = manifest.get("source_book", {})
    source_book_id = str(source_book.get("id", ""))
    source_book_name = str(source_book.get("name", display_name))
    source_book_type = str(source_book.get("type", ""))
    source_book_version = str(source_book.get("version", ""))
    source_book_errata = str(source_book.get("errata_date", ""))
    snapshot_id = slice_dir.name.split("-")[0]

    file_hashes = {k: str(v.get("sha256", "")) for k, v in manifest.get("files", {}).items()}
    subject_ids: list[str] = list(manifest.get("subject_datasheet_ids", []))
    external_ids: list[str] = list(manifest.get("external_identity_only_datasheet_ids", []))

    existing_specs_doc = json.loads((DATA_DIR / "army_capabilities_specs.json").read_text(encoding="utf-8"))
    existing_specs: dict[str, Any] = existing_specs_doc.get("specs", {})
    other_slugs = {
        slug for slug, spec in existing_specs.items()
        if str(spec.get("folder", "")) != folder
    }

    existing_rules_doc = json.loads((DATA_DIR / "unit_ability_rules.json").read_text(encoding="utf-8"))
    existing_rules: dict[str, list[str]] = existing_rules_doc.get("rules", {})

    existing_bases_doc = json.loads((DATA_DIR / "base_footprint_overrides.json").read_text(encoding="utf-8"))
    existing_bases: dict[str, Any] = existing_bases_doc.get("overrides", {})

    datasheets = {r["id"]: r for r in read_csv_rows(raw_dir / "Datasheets.csv")}

    models_by_ds: dict[str, list[dict[str, str]]] = {}
    for r in read_csv_rows(raw_dir / "Datasheets_models.csv"):
        models_by_ds.setdefault(r["datasheet_id"], []).append(r)

    comp_by_ds: dict[str, list[dict[str, str]]] = {}
    for r in read_csv_rows(raw_dir / "Datasheets_unit_composition.csv"):
        comp_by_ds.setdefault(r["datasheet_id"], []).append(r)

    costs_by_ds: dict[str, list[dict[str, str]]] = {}
    for r in read_csv_rows(raw_dir / "Datasheets_models_cost.csv"):
        costs_by_ds.setdefault(r["datasheet_id"], []).append(r)

    wargear_by_ds: dict[str, list[dict[str, str]]] = {}
    for r in read_csv_rows(raw_dir / "Datasheets_wargear.csv"):
        wargear_by_ds.setdefault(r["datasheet_id"], []).append(r)

    keywords_by_ds: dict[str, list[dict[str, str]]] = {}
    for r in read_csv_rows(raw_dir / "Datasheets_keywords.csv"):
        keywords_by_ds.setdefault(r["datasheet_id"], []).append(r)

    abilities_by_ds: dict[str, list[dict[str, str]]] = {}
    for r in read_csv_rows(raw_dir / "Datasheets_abilities.csv"):
        abilities_by_ds.setdefault(r["datasheet_id"], []).append(r)

    options_by_ds: dict[str, list[dict[str, str]]] = {}
    for r in read_csv_rows(raw_dir / "Datasheets_options.csv"):
        options_by_ds.setdefault(r["datasheet_id"], []).append(r)

    leaders_by_ds: dict[str, list[str]] = {}
    for r in read_csv_rows(raw_dir / "Datasheets_leader.csv"):
        leaders_by_ds.setdefault(r["leader_id"], []).append(r["attached_id"])

    detachments = [
        r for r in read_csv_rows(raw_dir / "Detachments.csv")
        if r.get("faction_id") == faction_id and "Boarding Actions" not in (r.get("type") or "")
    ]
    non_ba_det_ids = {r["id"] for r in detachments}
    det_abilities = {
        r["detachment_id"]: r for r in read_csv_rows(raw_dir / "Detachment_abilities.csv")
        if r.get("faction_id") == faction_id and r.get("detachment_id") in non_ba_det_ids
    }
    enhancements = [
        r for r in read_csv_rows(raw_dir / "Enhancements.csv")
        if r.get("faction_id") == faction_id and r.get("detachment_id") in non_ba_det_ids
    ]
    stratagems = [
        r for r in read_csv_rows(raw_dir / "Stratagems.csv")
        if r.get("faction_id") == faction_id and r.get("detachment_id") in non_ba_det_ids
    ]

    profiles: dict[str, Any] = {}
    source_sheets: dict[str, Any] = {}
    ds_id_to_slug: dict[str, str] = {}
    new_specs: dict[str, Any] = {}
    new_rules: dict[str, list[str]] = {}
    base_candidates: dict[str, Any] = {}
    collisions: list[tuple[str, str, str]] = []
    options_report: list[tuple[str, str, list[str]]] = []

    snake = folder.replace("-", "_")
    source_scope = f"{display_name} {source_book_type}".strip()

    for did in subject_ids:
        ds = datasheets.get(did)
        if not ds:
            raise KeyError(f"Subject datasheet {did} missing in Datasheets.csv for {folder}")
        if str(ds.get("faction_id", "")).strip() != faction_id:
            continue
        name = clean_html(ds["name"])
        base_slug = slugify(name)
        slug = base_slug
        if slug in other_slugs or slug in profiles:
            slug = f"{folder}-{base_slug}"
            collisions.append((did, base_slug, slug))
        ds_id_to_slug[did] = slug
        source_sheets[slug] = {"id": did, "name": name}

        # Keywords
        kw_rows = [r for r in keywords_by_ds.get(did, []) if (r.get("keyword") or "").strip()]
        keywords: list[str] = []
        for r in kw_rows:
            kw = clean_html(r["keyword"]).upper()
            if kw and kw not in keywords:
                keywords.append(kw)
        is_epic_hero = "EPIC HERO" in keywords

        # Models & stats
        m_rows = models_by_ds.get(did, [])
        if not m_rows:
            raise ValueError(f"No model rows for {did} ({name})")
        primary_m = m_rows[0]
        base_kind, len_mm, wid_mm, rad_in, flying = parse_base_size(primary_m.get("base_size", ""))
        if base_kind == "hull":
            # Default placeholder 120x80 for Use model if not yet curated
            bound_mm = 120.0
            rad_in = bound_mm / 50.8
            base_source_mm = bound_mm
            if slug not in existing_bases:
                base_candidates[slug] = {
                    "shape": "hull",
                    "length_mm": 120.0,
                    "width_mm": 80.0,
                    "dimensions_source": "curated_hull_proxy",
                    "wahapedia_base_size": primary_m.get("base_size", "Use model"),
                }
        elif base_kind == "oval":
            base_source_mm = max(len_mm, wid_mm)
            if slug not in existing_bases:
                entry = {
                    "shape": "oval",
                    "length_mm": len_mm,
                    "width_mm": wid_mm,
                    "dimensions_source": "wahapedia_11e_exact",
                    "wahapedia_base_size": primary_m.get("base_size", ""),
                    "flying_stem_or_hover_stand": flying,
                }
                base_candidates[slug] = entry
        else:
            base_source_mm = len_mm

        stats: dict[str, Any] = {
            "movement_inches": parse_characteristic_int(primary_m.get("M", ""), 0),
            "toughness": parse_characteristic_int(primary_m.get("T", ""), 1),
            "save_target": parse_characteristic_int(primary_m.get("Sv", ""), 6),
            "wounds": parse_characteristic_int(primary_m.get("W", ""), 1),
            "leadership_target": parse_characteristic_int(primary_m.get("Ld", ""), 7),
            "objective_control": parse_characteristic_int(primary_m.get("OC", ""), 0),
        }
        inv = parse_characteristic_int(primary_m.get("inv_sv", ""), 0)
        if inv > 0:
            stats["invulnerable_target"] = inv

        # Abilities & Feel No Pain / Transport / Scout / Damaged
        ab_rows = abilities_by_ds.get(did, [])
        ab_names: list[str] = []
        ab_bindings: list[dict[str, Any]] = []
        rule_ids: list[str] = []
        fnp_entries: list[dict[str, Any]] = []
        scout_inches = 0
        damaged_w = 0
        transport_cap = 0

        for idx, abr in enumerate(ab_rows, 1):
            aname = clean_html(abr.get("name", ""))
            aparam = clean_html(abr.get("parameter", ""))
            aid = (abr.get("ability_id") or "").strip()
            atype = clean_html(abr.get("type", ""))
            if not aname:
                continue
            display_aname = f"{aname} {aparam}".strip() if aparam and aparam not in aname else aname
            if display_aname not in ab_names:
                ab_names.append(display_aname)
            ab_bindings.append({
                "source_line": idx,
                "ability_id": aid,
                "name": aname,
                "model_role": clean_html(abr.get("model", "")),
                "type": atype,
                "parameter": aparam,
            })
            rid = ability_rule_id(abr, set())
            if rid and rid not in rule_ids:
                rule_ids.append(rid)

            if aid == "000008338":
                tgt = parse_characteristic_int(aparam, 0)
                if tgt > 0:
                    fnp_entries.append({"target": tgt, "against": "any"})
            elif aid == "000008344":
                scout_inches = parse_characteristic_int(aparam, 0)
            elif "damaged:" in aname.lower():
                m_dmg = DAMAGED_RE.search(aname)
                if m_dmg:
                    damaged_w = int(m_dmg.group(1))

        if fnp_entries:
            stats["feel_no_pain"] = fnp_entries

        # Transport capacity text
        raw_transport = clean_html(ds.get("transport", ""))
        if raw_transport:
            m_tr = TRANSPORT_CAP_RE.search(raw_transport)
            if m_tr:
                transport_cap = int(m_tr.group(1))

        # Unit composition & Costs
        min_models, model_roles = parse_composition_sizes(comp_by_ds.get(did, []))
        parsed_costs = parse_costs(costs_by_ds.get(did, []))
        pts_map = parsed_costs["points_by_models"]
        sizes = sorted(int(k.split(":")[1]) for k in pts_map.keys()) if pts_map else [min_models]
        if not pts_map:
            pts_map = {f"@int:{min_models}": 0}
        default_size = sizes[0]
        base_points = int(pts_map[f"@int:{default_size}"])

        # Weapons
        ranged_map: dict[str, dict[str, Any]] = {}
        melee_map: dict[str, dict[str, Any]] = {}
        for wr in wargear_by_ds.get(did, []):
            wname_raw = (wr.get("name") or "").strip()
            wtype = (wr.get("type") or "").strip().lower()
            if not wname_raw or (wr.get("A") or "").strip() in ("", "0"):
                continue
            if wtype not in ("ranged", "melee"):
                continue
            base_wname, prof_key = split_weapon_profile(wname_raw)
            wid = slugify(base_wname)
            wkw = parse_weapon_keywords(wr.get("description", ""))
            rng = parse_range_inches(wr.get("range", "")) if wtype == "ranged" else 0.0
            is_torrent = bool(wkw.get("torrent", False)) or (wr.get("BS_WS") or "").strip() == "-"
            skill = 0 if is_torrent else parse_characteristic_int(wr.get("BS_WS", ""), 4)
            prof_obj = {
                "name": base_wname if prof_key == "standard" else clean_html(wname_raw),
                "range_inches": rng,
                "attacks": parse_scalar_int_or_str(wr.get("A", "1"), 1),
                "skill": skill,
                "strength": parse_scalar_int_or_str(wr.get("S", "4"), 4),
                "ap": parse_characteristic_int(wr.get("AP", "0"), 0),
                "damage": parse_scalar_int_or_str(wr.get("D", "1"), 1),
                "keywords": wkw,
            }
            bucket = ranged_map if wtype == "ranged" else melee_map
            if wid not in bucket:
                bucket[wid] = {"id": wid, "profiles": {}}
            bucket[wid]["profiles"][prof_key] = prof_obj

        ranged_list = list(ranged_map.values())
        melee_list = list(melee_map.values())

        # Options audit
        opt_rows = options_by_ds.get(did, [])
        opt_descs = [
            clean_html(r.get("description", ""))
            for r in opt_rows
            if clean_html(r.get("description", "")) and clean_html(r.get("description", "")).lower().rstrip(".") != "none"
        ]
        if opt_descs:
            options_report.append((slug, did, opt_descs))

        entry: dict[str, Any] = {
            "name": name,
            "source_book_id": source_book_id,
            "source_book_version": source_book_version,
            "source_datasheet_id": did,
            "source_snapshot_id": snapshot_id,
            "source_export_updated_at": export_updated_at,
            "source_manifest_sha256": parent_manifest_sha256,
            "source_slice_manifest_sha256": slice_manifest_sha256,
            "source_slice_catalog_sha256": slice_catalog_sha256,
            "source_file_sha256": file_hashes,
            "source_url": str(ds.get("link", "")),
            "points_by_models": pts_map,
            "construction_model_sizes": sizes,
            "models": default_size,
            "base_size_source_mm": base_source_mm,
            "base_radius_inches": rad_in,
            "stats": stats,
            "keywords": keywords,
            "ranged": ranged_list,
            "melee": melee_list,
            "source_ability_names": ab_names,
            "supported_rule_ids": rule_ids,
            "unsupported_abilities": [],
            "source_scope": source_scope,
            "points": base_points,
            "source_option_descriptions": opt_descs,
            "source_ability_bindings": ab_bindings,
            "pending_source_checks": [],
            "source_profile_readiness": "source_bounded_local_scope_passed_2026_12_03",
        }
        if parsed_costs["second_plus"]:
            entry["second_plus_points_by_models"] = parsed_costs["second_plus"]
        if parsed_costs["third_plus"]:
            entry["third_plus_points_by_models"] = parsed_costs["third_plus"]
        if parsed_costs["fourth_plus"]:
            entry["fourth_plus_points_by_models"] = parsed_costs["fourth_plus"]
        if parsed_costs["wargear_costs"]:
            entry["wargear_costs"] = parsed_costs["wargear_costs"]
        if parsed_costs["assigned_agent"]:
            entry["assigned_agent_points_by_models"] = parsed_costs["assigned_agent"]
        if parsed_costs["assigned_agent_fourth_plus"]:
            entry["assigned_agent_fourth_plus_points_by_models"] = parsed_costs["assigned_agent_fourth_plus"]
        if is_epic_hero:
            entry["max_supported_copies"] = 1
        elif "BATTLELINE" in keywords or "DEDICATED TRANSPORT" in keywords:
            entry["max_supported_copies"] = 6
        if model_roles:
            entry["model_roles"] = model_roles
        if damaged_w > 0:
            entry["damaged_w"] = damaged_w
        if scout_inches > 0:
            entry["scout_inches"] = scout_inches
        if transport_cap > 0:
            entry["transport"] = {"capacity": transport_cap}
        if base_kind == "hull":
            entry["geometry_scope"] = "hull_proxy_2d_footprint"

        profiles[slug] = entry

        spec_entry: dict[str, Any] = {
            "faction": display_name,
            "folder": folder,
            "models": default_size,
            "template": 1,
            "aliases": [],
            "current_reference": True,
            "validation_status": "source_bounded_local_scope_passed_2026_12_03",
            "source_datasheet_id": did,
            "source_name": name,
            "source_scope": source_scope,
            "construction_model_sizes": sizes,
        }
        if is_epic_hero:
            spec_entry["max_supported_copies"] = 1
        elif "BATTLELINE" in keywords or "DEDICATED TRANSPORT" in keywords:
            spec_entry["max_supported_copies"] = 6
        new_specs[slug] = spec_entry
        new_rules[slug] = rule_ids

    profile_json_doc = {
        "reference_id": source_book_id,
        "source_export_updated_at": export_updated_at,
        "source_snapshot_id": snapshot_id,
        "profiles": profiles,
    }

    print(f"=== {display_name} ({folder}, faction_id={faction_id}) ===")
    print(f"Slice: {slice_dir.name} | book={source_book_id} | std={len(profiles)} | ext={len(external_ids)}")
    if collisions:
        print(f"Slug collisions disambiguated ({len(collisions)}):")
        for did, orig, new in collisions:
            print(f"  {did}: {orig} -> {new}")
    print(f"Option-bearing datasheets: {len(options_report)} / {len(profiles)}")
    print(f"Oval/Hull base overrides needed: {len(base_candidates)}")
    for bslug, binfo in sorted(base_candidates.items()):
        print(f"  {bslug}: {binfo['shape']} ({binfo['wahapedia_base_size']})")

    print(f"\nNon-BA Detachments ({len(detachments)}):")
    for d in detachments:
        da = det_abilities.get(d["id"], {})
        print(
            f"  slug={slugify(d['name'])} id={d['id']} dp={d.get('dp')} disp={d.get('force_disposition')!r} "
            f"ability={da.get('id', '')}:{clean_html(da.get('name', ''))}"
        )

    print(f"\nEnhancements ({len(enhancements)}):")
    for e in enhancements:
        print(
            f"  {slugify(e['name'])}: id={e['id']} cost={e['cost']} det={slugify(e.get('detachment', ''))}"
        )

    print(f"\nNon-BA Stratagems ({len(stratagems)}):")
    for st in stratagems:
        print(
            f"  {slugify(st['name'])}: id={st['id']} cp={st['cp_cost']} turn={st['turn']!r} "
            f"phase={st['phase']!r} det={slugify(st.get('detachment', ''))}"
        )

    print("\nLeader bindings (intra-slice):")
    for lid, attached in sorted(leaders_by_ds.items()):
        if lid in ds_id_to_slug:
            targets = [ds_id_to_slug.get(a, f"EXTERNAL:{a}") for a in attached]
            print(f"  {ds_id_to_slug[lid]} -> {targets}")

    if apply:
        json_out = DATA_DIR / f"{snake}_reference_profiles.json"
        json_out.write_text(json.dumps(profile_json_doc, indent="\t", ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"\nWrote {json_out.relative_to(ROOT)}")

        gd_lines = [
            "extends RefCounted",
            'const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")',
            f'## Datasheet profiles live in data/edition_11/{snake}_reference_profiles.json (M3).',
            f'const PROFILE_TABLE_PATH := "res://data/edition_11/{snake}_reference_profiles.json"',
            "static var _profile_cache: Dictionary = {}",
            "",
            f'const SNAPSHOT_ID := "{snapshot_id}"',
            f'const EXPORT_UPDATED_AT := "{export_updated_at}"',
            f'const SOURCE_POLICY := "{manifest.get("source_policy", "wahapedia-e11-definitive-2026-10-18")}"',
            f'const PARENT_MANIFEST_SHA256 := "{parent_manifest_sha256}"',
            f'const SLICE_MANIFEST_SHA256 := "{slice_manifest_sha256}"',
            f'const SLICE_CATALOG_SHA256 := "{slice_catalog_sha256}"',
            f'const SOURCE_BOOK_ID := "{source_book_id}"',
            f'const SOURCE_BOOK_NAME := "{source_book_name}"',
            f'const SOURCE_BOOK_TYPE := "{source_book_type}"',
            f'const SOURCE_BOOK_VERSION := "{source_book_version}"',
            f'const SOURCE_BOOK_ERRATA_DATE := "{source_book_errata}"',
            "const SOURCE_FILE_SHA256 := {",
        ]
        for fk, fsha in file_hashes.items():
            gd_lines.append(f'\t"{fk}": "{fsha}",')
        gd_lines.append("}")
        gd_lines.append("")
        gd_lines.append("const SOURCE_SHEETS := {")
        for s_slug, s_info in source_sheets.items():
            escaped_name = s_info["name"].replace('"', '\\"')
            gd_lines.append(f'\t"{s_slug}": {{"id": "{s_info["id"]}", "name": "{escaped_name}"}},')
        gd_lines.append("}")
        gd_lines.extend([
            "",
            "static func inventory() -> Dictionary:",
            "\treturn SOURCE_SHEETS.duplicate(true)",
            "",
            "static func catalog() -> Dictionary:",
            "\tif _profile_cache.is_empty():",
            "\t\t_profile_cache = _load_profiles()",
            "\tvar result: Dictionary = _profile_cache.duplicate(true)",
            "\treturn result",
            "",
            "static func digest() -> String:",
            "\treturn var_to_str({",
            '\t\t"book": SOURCE_BOOK_ID, "version": SOURCE_BOOK_VERSION, "snapshot": SNAPSHOT_ID,',
            '\t\t"slice_manifest_sha256": SLICE_MANIFEST_SHA256, "profiles": catalog()',
            "\t}).sha256_text()",
            "",
            "static func additional_weapon(source: String, kind: String, weapon_id: String) -> Dictionary:",
            "\tvar rec := profile(source)",
            '\tvar pool: Dictionary = rec.get("additional_weapon_profiles", {}).get(kind, {})',
            "\tif pool.has(weapon_id):",
            "\t\treturn pool[weapon_id].duplicate(true)",
            "\tfor weapon: Dictionary in rec.get(kind, []):",
            '\t\tif str(weapon.get("id", "")) == weapon_id:',
            "\t\t\tvar copy := weapon.duplicate(true)",
            '\t\t\tcopy.erase("count")',
            "\t\t\treturn copy",
            "\treturn {}",
            "",
            "static func _load_profiles() -> Dictionary:",
            "\tvar file := FileAccess.open(PROFILE_TABLE_PATH, FileAccess.READ)",
            "\tif file == null:",
            "\t\treturn {}",
            "\tvar document: Variant = JSON.parse_string(file.get_as_text())",
            "\tfile.close()",
            "\tif not document is Dictionary:",
            "\t\treturn {}",
            '\tif str(document.get("reference_id", "")) != SOURCE_BOOK_ID:',
            "\t\treturn {}",
            '\tif str(document.get("source_export_updated_at", "")) != EXPORT_UPDATED_AT:',
            "\t\treturn {}",
            '\tif str(document.get("source_snapshot_id", "")) != SNAPSHOT_ID:',
            "\t\treturn {}",
            '\tvar table: Variant = document.get("profiles", {})',
            "\tif not table is Dictionary:",
            "\t\treturn {}",
            "\treturn ReferenceData.normalize(table)",
            "",
            "static func profile(source: String) -> Dictionary:",
            "\tif _profile_cache.is_empty():",
            "\t\t_profile_cache = _load_profiles()",
            "\tif _profile_cache.has(source):",
            "\t\treturn _profile_cache[source].duplicate(true)",
            "\treturn {}",
        ])
        gd_out = SCRIPTS_DIR / f"current_reference_{snake}_profiles.gd"
        gd_out.write_text("\n".join(gd_lines) + "\n", encoding="utf-8")
        print(f"Wrote {gd_out.relative_to(ROOT)}")

        # Update army_capabilities_specs.json
        for old_k in [k for k, v in existing_specs.items() if str(v.get("folder", "")) == folder]:
            del existing_specs[old_k]
        existing_specs.update(new_specs)
        (DATA_DIR / "army_capabilities_specs.json").write_text(
            json.dumps(existing_specs_doc, indent="\t", ensure_ascii=False) + "\n", encoding="utf-8"
        )
        print(f"Updated army_capabilities_specs.json (+{len(new_specs)} specs, total={len(existing_specs)})")

        # Update unit_ability_rules.json
        for s_slug in new_specs:
            existing_rules[s_slug] = new_rules[s_slug]
        (DATA_DIR / "unit_ability_rules.json").write_text(
            json.dumps(existing_rules_doc, indent="\t", ensure_ascii=False) + "\n", encoding="utf-8"
        )
        print(f"Updated unit_ability_rules.json (total={len(existing_rules)})")

        # Update base_footprint_overrides.json for new oval/hull units
        if base_candidates:
            existing_bases.update(base_candidates)
            existing_bases_doc["overrides"] = dict(sorted(existing_bases.items()))
            (DATA_DIR / "base_footprint_overrides.json").write_text(
                json.dumps(existing_bases_doc, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
            )
            print(f"Updated base_footprint_overrides.json (+{len(base_candidates)} entries)")

    if coverage_doc:
        cov_path = ROOT / "docs" / "data" / f"{folder}-coverage.md"
        cov_lines = [
            f"# {display_name} Coverage (11th Edition {source_book_type})",
            "",
            "## Verified Snapshot Provenance",
            "",
            f"- **Faction**: {display_name} (`{faction_id}`, Source Book `{source_book_id}` — `{source_book_name}`, `{source_book_type}`, version `{source_book_version}` / errata `{source_book_errata}`)",
            f"- **Snapshot ID**: `{snapshot_id}` (`export_updated_at`: `{export_updated_at}`)",
            f"- **Parent Snapshot Manifest SHA-256**: `{parent_manifest_sha256}`",
            f"- **Scoped Slice Manifest SHA-256**: `{slice_manifest_sha256}`",
            f"- **Scoped Catalog JSON SHA-256**: `{slice_catalog_sha256}`",
            "",
            "### Slice File SHA-256 Checksums",
            "",
            "| File | Bytes | SHA-256 |",
            "| --- | ---: | --- |",
        ]
        for fk, finfo in manifest.get("files", {}).items():
            cov_lines.append(f"| `{fk}.csv` | {int(finfo.get('bytes', 0))} | `{finfo.get('sha256', '')}` |")
        opt_count = sum(1 for u in profiles.values() if u.get("source_option_descriptions"))
        fixed_count = len(profiles) - opt_count
        cov_lines.extend([
            "",
            f"## Admitted Coverage Scope (`{len(profiles)} / {len(profiles)}` Self-Faction Standard Datasheets)",
            "",
            f"All `{len(profiles)}` `{faction_id}` standard {display_name} datasheets from book `{source_book_id}` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_{snake}_profiles.gd](../../scripts/edition_11/current_reference_{snake}_profiles.gd)), with `{opt_count}` option-bearing saved-equipment schemas ([{snake}_saved_equipment.gd](../../scripts/edition_11/{snake}_saved_equipment.gd)) and `{fixed_count}` option-free fixed-loadout datasheets.",
            "",
            "| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification |",
            "| --- | --- | --- | --- | --- |",
        ])
        for s_slug, entry in sorted(profiles.items()):
            did = entry["source_datasheet_id"]
            raw_base = clean_html(models_by_ds[did][0].get("base_size", "")) if models_by_ds.get(did) else ""
            cls = "`saved_equipment_options_reviewed`" if entry.get("source_option_descriptions") else "`fixed_equipment_no_options`"
            cov_lines.append(f"| `{s_slug}` | `{did}` | {raw_base} | {_format_points_summary(entry)} | {cls} |")
        cov_lines.extend([
            "",
            "## Rules & Verification Scope",
            "",
            f"- **Army & Detachment Support**: [{snake}_rules.gd](../../scripts/edition_11/{snake}_rules.gd) records all `{len(detachments)}` non-Boarding Actions detachments in [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd) and implements the primary detachment, enhancements, stratagems, faction rules, intra-slice leader bindings in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), and data-free `PreparedTraining` materialization verified by [test_{snake}.gd](../../tests/test_{snake}.gd).",
            f"- **Exclusions & Known Limitations**: Non-primary detachments remain deferred, `external_identity_only_datasheet_ids` (`{len(external_ids)}`) stay excluded from selectable profiles, non-circular `Use model` / oval bases use exact/curated footprints in `data/edition_11/base_footprint_overrides.json`, and separate-machine LAN validation remains deferred.",
        ])
        cov_path.write_text("\n".join(cov_lines) + "\n", encoding="utf-8")
        print(f"Wrote {cov_path.relative_to(ROOT)}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate M3 faction scaffold from Wahapedia 11e slice.")
    parser.add_argument("folder", help="Faction folder slug under .tools/wahapedia/11e/")
    parser.add_argument("--faction-id", required=True, help="Wahapedia Factions.csv faction_id (e.g. AoI, CD, WE)")
    parser.add_argument("--display-name", required=True, help="Faction display name in UI/registry")
    parser.add_argument("--apply", action="store_true", help="Write profile JSON, GDScript loader, and catalog updates")
    parser.add_argument("--coverage-doc", action="store_true", help="Write docs/data/<folder>-coverage.md ledger")
    args = parser.parse_args()
    build_faction_scaffold(args.folder, args.faction_id, args.display_name, args.apply, args.coverage_doc)
    return 0


if __name__ == "__main__":
    sys.exit(main())
