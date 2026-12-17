"""Rule-coverage heatmap for soak runs (Tool 4).

Consumes a soak `summary.json` plus `data/edition_11/capability_registry.json`
and emits `coverage.json` + `coverage.md` next to the summary: factions and
detachments exercised, MatchCommandService command kinds, stratagem
capabilities triggered, and the registry capabilities with zero hits.
Stdlib-only.

    python tools/rules_coverage_report.py --latest
    python tools/rules_coverage_report.py --summary .tools/soak-reports/<id>/summary.json
"""
from __future__ import annotations

import argparse
import json
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_REGISTRY = ROOT / "data" / "edition_11" / "capability_registry.json"
DEFAULT_DECLARATIVE = ROOT / "data" / "edition_11" / "declarative_effects.json"


def declarative_coverage(path: Path = DEFAULT_DECLARATIVE) -> dict:
    """Summarize declarative descriptor migration status and catalog health."""
    data = json.loads(path.read_text(encoding="utf-8"))
    effects = data.get("effects", [])
    errors: list[str] = []
    if data.get("schema_version") != 2:
        errors.append("declarative_effects.json must use schema_version 2")
    ids: set[str] = set()
    by_status: Counter = Counter()
    by_trigger: Counter = Counter()
    authoritative_sources: list[str] = []
    pilot_sources: list[str] = []
    for effect in effects:
        descriptor_id = effect.get("id", "")
        if not descriptor_id or descriptor_id in ids:
            errors.append(f"duplicate or missing descriptor id: {descriptor_id!r}")
        ids.add(descriptor_id)
        if not effect.get("source_id"):
            errors.append(f"{descriptor_id}: missing source_id")
        status = effect.get("status", "pilot")
        if status not in ("pilot", "authoritative"):
            errors.append(f"{descriptor_id}: invalid status {status!r}")
        note = effect.get("note", "")
        if status == "authoritative" and (note.startswith("Approx") or note.startswith("Subset")):
            errors.append(f"{descriptor_id}: approximation/subset note cannot be authoritative")
        by_status[status] += 1
        by_trigger[effect.get("trigger", "")] += 1
        if status == "authoritative":
            authoritative_sources.append(str(effect.get("source_id", descriptor_id)))
        else:
            pilot_sources.append(str(effect.get("source_id", descriptor_id)))
    total = len(effects)
    return {
        "schema_version": data.get("schema_version"),
        "total": total,
        "authoritative_count": by_status["authoritative"],
        "pilot_count": by_status["pilot"],
        "authoritative_percent": round((by_status["authoritative"] / total) * 100.0, 2) if total else 0.0,
        "by_trigger": dict(sorted(by_trigger.items())),
        "authoritative_source_ids": sorted(set(authoritative_sources)),
        "pilot_source_ids_count": len(set(pilot_sources)),
        "errors": errors,
    }


def merge_summaries(summaries: list[dict]) -> dict:
    """Combine per-shard soak summaries into one for coverage reporting."""
    if not summaries:
        raise ValueError("no summaries to merge")
    matches: list[dict] = []
    totals: Counter = Counter()
    for summary in summaries:
        for match in summary.get("matches", []):
            matches.append(match)
            totals[match.get("status", "unknown")] += 1
    return {
        "run_id": "+".join(str(s.get("run_id", "shard")) for s in summaries),
        "catalog": summaries[0].get("catalog", {}),
        "totals": dict(totals),
        "matches": matches,
    }


def latest_summary_path(reports: Path | None = None) -> Path:
    base = reports or (ROOT / ".tools" / "soak-reports")
    candidates = sorted(base.glob("*/summary.json"), key=lambda p: p.stat().st_mtime)
    if not candidates:
        raise FileNotFoundError("no soak reports under %s" % base)
    return candidates[-1]


def _faction_slug_candidates(name: str) -> set[str]:
    lowered = name.lower()
    return {lowered, lowered.replace(" ", "-"), lowered.replace(" ", ""),
            lowered.replace(" ", "_")}


def build_coverage(summary: dict, registry: dict) -> dict:
    catalog_factions = summary.get("catalog", {}).get("factions", {})
    total_factions = len(catalog_factions) or 23
    total_detachments = sum(len(v) for v in catalog_factions.values())

    factions: set[str] = set()
    detachments: set[str] = set()
    command_kinds: Counter = Counter()
    phases: Counter = Counter()
    triggered: set[str] = set()
    admitted: set[str] = set()
    interactive: set[str] = set()
    passive: set[str] = set()
    statuses: Counter = Counter()
    # Unfiltered heatmap telemetry (additive; absent in older summaries).
    datasheets: set[str] = set()
    interactive_fired: Counter = Counter()
    modifier_sources: set[str] = set()
    # Per-faction rows: matches/pass/fail, detachments, datasheets (side
    # lists when present, else slug-segment attribution), interactive
    # actions attributed to the acting faction (side counts when present,
    # else match-level distinct ids), modifier sources (match-level).
    per_faction: dict[str, dict] = {}

    def faction_row(name: str) -> dict:
        return per_faction.setdefault(name, {
            "faction": name, "matches": 0, "pass": 0, "fail": 0,
            "detachments": set(), "datasheets": set(),
            "interactive_actions": set(), "modifier_sources": set(),
        })

    for m in summary.get("matches", []):
        statuses[m.get("status", "unknown")] += 1
        match_factions: list[str] = []
        for side in ("a", "b"):
            fname = m.get("faction_%s" % side, "")
            dname = m.get("detachment_%s" % side, "")
            if fname:
                factions.add(fname)
                match_factions.append(fname)
                row = faction_row(fname)
                if dname:
                    detachments.add("%s:%s" % (fname, dname))
                    row["detachments"].add(dname)
        for fname in set(match_factions):
            row = faction_row(fname)
            row["matches"] += 1
            if m.get("status") == "pass":
                row["pass"] += 1
            else:
                row["fail"] += 1
            row["modifier_sources"].update(m.get("modifier_sources", []) or [])
        command_kinds.update(m.get("command_kinds", {}))
        phases.update(m.get("phases", {}))
        triggered.update(m.get("triggered_capabilities", []))
        admitted.update(m.get("admitted_capabilities", []))
        interactive.update(m.get("interactive_capabilities", []))
        passive.update(m.get("passive_capabilities", []))
        # Datasheets: combined list always; per-faction via side lists or
        # the faction slug segment in ids like "40kdc:11e:orks:warboss".
        combined_sheets = m.get("rostered_datasheets", []) or []
        datasheets.update(combined_sheets)
        side_sheets = {"a": m.get("rostered_datasheets_a"), "b": m.get("rostered_datasheets_b")}
        for side in ("a", "b"):
            fname = m.get("faction_%s" % side, "")
            if not fname:
                continue
            sheets = side_sheets[side]
            if sheets is None:
                sheets = [s for s in combined_sheets
                          if len(str(s).split(":")) >= 3
                          and str(s).split(":")[2] in _faction_slug_candidates(fname)]
            faction_row(fname)["datasheets"].update(sheets or [])
        # Interactive actions fired, unfiltered: full counts when present,
        # else each listed capability counts once (older summaries).
        counts = m.get("interactive_action_counts") or {}
        if counts:
            interactive_fired.update({str(k): int(v) for k, v in counts.items()})
        else:
            interactive_fired.update(m.get("interactive_capabilities", []) or [])
        modifier_sources.update(m.get("modifier_sources", []) or [])
        # Per-faction interactive attribution via runner side counts.
        for side in ("a", "b"):
            fname = m.get("faction_%s" % side, "")
            side_counts = m.get("interactive_action_counts_%s" % side) or {}
            if fname and side_counts:
                faction_row(fname)["interactive_actions"].update(
                    str(k) for k in side_counts.keys())

    caps = registry.get("capabilities", {})
    supported = {k for k, v in caps.items() if v.get("supported")}
    blocked = {k for k, v in caps.items() if not v.get("supported")}
    hit = sorted(supported & triggered)
    zero_hit = sorted(supported - triggered)
    zero_hit_by_category: Counter = Counter(
        str(caps.get(k, {}).get("category") or "unknown") for k in zero_hit)
    faction_rows = []
    for name in sorted(per_faction):
        row = per_faction[name]
        # Fallback attribution when the runner emitted no side counts:
        # credit the faction with every distinct action fired in its matches.
        attributed = row["interactive_actions"]
        if not attributed:
            for m in summary.get("matches", []):
                if name in (m.get("faction_a", ""), m.get("faction_b", "")):
                    attributed.update(interactive_fired.keys())
                    break
        faction_rows.append({
            "faction": name,
            "matches": row["matches"],
            "pass": row["pass"],
            "fail": row["fail"],
            "detachments_hit": len(row["detachments"]),
            "datasheets_fielded": len(row["datasheets"]),
            "interactive_actions": len(attributed),
            "modifier_sources": len(row["modifier_sources"]),
        })
    return {
        "run_id": summary.get("run_id", ""),
        "matches": len(summary.get("matches", [])),
        "statuses": dict(statuses),
        "factions_exercised": len(factions),
        "factions_total": total_factions,
        "factions": sorted(factions),
        "detachments_exercised": len(detachments),
        "detachments_total": total_detachments or None,
        "detachments": sorted(detachments),
        "command_kinds": dict(command_kinds.most_common()),
        "phases": dict(phases.most_common()),
        "capabilities_tracked": len(caps),
        "capabilities_supported": len(supported),
        "capabilities_blocked": len(blocked),
        "capabilities_hit": hit,
        "capabilities_hit_count": len(hit),
        "capabilities_zero_hit_count": len(zero_hit),
        "capabilities_zero_hit_gaps": zero_hit,
        # Milestone B tiers: admitted (enabled for the match) vs passively
        # triggered by hooks vs interactively activated through
        # FactionInteractiveActions. Older summaries lack the new fields.
        "capabilities_admitted": sorted(supported & admitted),
        "capabilities_admitted_count": len(supported & admitted),
        "capabilities_interactive": sorted(supported & interactive),
        "capabilities_interactive_count": len(supported & interactive),
        "capabilities_passive": sorted(supported & passive),
        "capabilities_passive_count": len(supported & passive),
        # Unfiltered heatmap sections (additive). Interactive actions are
        # counted without intersecting the registry, so detachment
        # stratagem slugs (e.g. "overrun") are never dropped.
        "datasheets_fielded": sorted(datasheets),
        "datasheets_fielded_count": len(datasheets),
        "interactive_actions_fired": dict(interactive_fired.most_common()),
        "interactive_actions_distinct_count": len(interactive_fired),
        "interactive_actions_total": int(sum(interactive_fired.values())),
        "modifier_sources_fired": sorted(modifier_sources),
        "modifier_sources_count": len(modifier_sources),
        "per_faction": faction_rows,
        "zero_hit_gaps_by_category": dict(sorted(zero_hit_by_category.items())),
        "declarative_coverage": declarative_coverage(),
    }


def render_markdown(coverage: dict) -> str:
    lines = [
        "# Rules soak coverage — %s" % (coverage.get("run_id") or "unknown run"),
        "",
        "- Matches: `%d` (`%s`)" % (coverage["matches"], json.dumps(coverage["statuses"], sort_keys=True)),
        "- Factions exercised: **%d / %d**" % (coverage["factions_exercised"], coverage["factions_total"]),
        "- Detachments exercised: **%d / %s**" % (
            coverage["detachments_exercised"],
            coverage["detachments_total"] if coverage["detachments_total"] is not None else "?"),
        "- Registry capabilities hit: **%d / %d supported** (%d tracked, %d blocked)"
        % (coverage["capabilities_hit_count"], coverage["capabilities_supported"],
           coverage["capabilities_tracked"], coverage["capabilities_blocked"]),
        "- Capability tiers: admitted **%d**, passively triggered **%d**, interactively activated **%d** (supported only)"
        % (coverage.get("capabilities_admitted_count", 0),
           coverage.get("capabilities_passive_count", 0),
           coverage.get("capabilities_interactive_count", 0)),
        "- Datasheets fielded: **%d**" % coverage.get("datasheets_fielded_count", 0),
        "- Interactive actions fired (unfiltered): **%d** executions across **%d** distinct actions"
        % (coverage.get("interactive_actions_total", 0),
           coverage.get("interactive_actions_distinct_count", 0)),
        "- Modifier sources fired: **%d**" % coverage.get("modifier_sources_count", 0),
        "",
        "## Command kinds exercised",
        "",
    ]
    if coverage["command_kinds"]:
        lines += ["- `%s`: %d" % (k, v) for k, v in coverage["command_kinds"].items()]
    else:
        lines.append("- none recorded")
    lines += ["", "## Factions", ""]
    lines += ["- %s" % f for f in coverage["factions"]] or ["- none"]
    lines += ["", "## Capabilities with hits", ""]
    lines += ["- `%s`" % c for c in coverage["capabilities_hit"]] or ["- none"]
    lines += ["", "## Interactively activated capabilities (%d)" % coverage.get("capabilities_interactive_count", 0), ""]
    lines += ["- `%s`" % c for c in coverage.get("capabilities_interactive", [])] or ["- none"]
    lines += ["", "## Interactive actions fired (unfiltered)", "",
              "Every FactionInteractiveActions execution, including detachment "
              "stratagem slugs that are not top-level registry keys.", ""]
    fired = coverage.get("interactive_actions_fired", {})
    lines += ["- `%s`: %d" % (k, v) for k, v in list(fired.items())[:50]] or ["- none recorded"]
    if len(fired) > 50:
        lines.append("- … and %d more (see coverage.json)" % (len(fired) - 50))
    lines += ["", "## Modifier sources fired", ""]
    lines += ["- `%s`" % s for s in coverage.get("modifier_sources_fired", [])] or ["- none recorded"]
    lines += ["", "## Per-faction breakdown", "",
              "Interactive actions are attributed to the acting faction; "
              "modifier sources are match-level and shared by both rows.", "",
              "| Faction | Matches | Pass | Fail | Detachments hit | Datasheets fielded | Interactive actions | Modifier sources |",
              "| --- | --- | --- | --- | --- | --- | --- | --- |"]
    for row in coverage.get("per_faction", []):
        lines.append("| %s | %d | %d | %d | %d | %d | %d | %d |" % (
            row["faction"], row["matches"], row["pass"], row["fail"],
            row["detachments_hit"], row["datasheets_fielded"],
            row["interactive_actions"], row["modifier_sources"]))
    if not coverage.get("per_faction"):
        lines.append("| none | 0 | 0 | 0 | 0 | 0 | 0 | 0 |")
    declarative = coverage.get("declarative_coverage", {})
    if declarative:
        lines += ["", "## Declarative effect descriptors (schema v%d)" % int(declarative.get("schema_version") or 0), "",
                  "- Descriptors: **%d** total (%d authoritative / %d pilot, %.2f%% authoritative)" % (
                      declarative.get("total", 0), declarative.get("authoritative_count", 0),
                      declarative.get("pilot_count", 0), declarative.get("authoritative_percent", 0.0)),
                  "- Authoritative source IDs: %s" % (", ".join("`%s`" % s for s in declarative.get("authoritative_source_ids", [])) or "none"),
                  "- Schema/status validation errors: %d" % len(declarative.get("errors", []))]
        if declarative.get("by_trigger"):
            lines += ["- By trigger: " + ", ".join("`%s`=%d" % (k, v) for k, v in declarative["by_trigger"].items())]
        for error in declarative.get("errors", []):
            lines.append("- ERROR: %s" % error)
    lines += ["", "## Zero-hit gaps by category", ""]
    by_category = coverage.get("zero_hit_gaps_by_category", {})
    lines += ["- `%s`: %d" % (k, v) for k, v in by_category.items()] or ["- none"]
    lines += ["", "## Zero-hit capability gaps (%d)" % coverage["capabilities_zero_hit_count"], "",
              "Supported registry capabilities never triggered by this soak. "
              "Close gaps with targeted micro-arenas or larger chaos soaks; "
              "the full list is in `coverage.json`.", ""]
    gaps = coverage["capabilities_zero_hit_gaps"][:50]
    lines += ["- `%s`" % c for c in gaps] or ["- none"]
    if coverage["capabilities_zero_hit_count"] > len(gaps):
        lines.append("- … and %d more (see coverage.json)" % (coverage["capabilities_zero_hit_count"] - len(gaps)))
    lines.append("")
    return "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--summary", default="", help="path to a soak summary.json")
    group.add_argument("--run-dir", default="", help="soak run directory containing summary.json")
    group.add_argument("--latest", action="store_true", help="newest run under .tools/soak-reports")
    group.add_argument("--merge-summaries", nargs="+", default=None,
                       help="merge several shard summary.json files before reporting")
    parser.add_argument("--registry", default=str(DEFAULT_REGISTRY))
    parser.add_argument("--out-dir", default="", help="defaults to the summary's directory")
    args = parser.parse_args(argv)

    try:
        if args.merge_summaries:
            summary_path = Path(args.merge_summaries[0])
            summary = merge_summaries([
                json.loads(Path(path).read_text(encoding="utf-8"))
                for path in args.merge_summaries])
        elif args.summary:
            summary_path = Path(args.summary)
            summary = json.loads(summary_path.read_text(encoding="utf-8"))
        elif args.run_dir:
            summary_path = Path(args.run_dir) / "summary.json"
            summary = json.loads(summary_path.read_text(encoding="utf-8"))
        else:
            summary_path = latest_summary_path()
            summary = json.loads(summary_path.read_text(encoding="utf-8"))
        registry = json.loads(Path(args.registry).read_text(encoding="utf-8"))
    except (OSError, ValueError) as exc:
        print("coverage report failed: %s" % exc, file=sys.stderr)
        return 2
    coverage = build_coverage(summary, registry)
    out_dir = Path(args.out_dir) if args.out_dir else summary_path.parent
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "coverage.json").write_text(json.dumps(coverage, indent=2), encoding="utf-8")
    (out_dir / "coverage.md").write_text(render_markdown(coverage), encoding="utf-8")
    declarative = coverage.get("declarative_coverage", {})
    print("factions %d/%d, detachments %d/%s, capabilities hit %d/%d supported, zero-hit gaps %d, declarative %d/%d authoritative"
          % (coverage["factions_exercised"], coverage["factions_total"],
             coverage["detachments_exercised"], coverage["detachments_total"],
             coverage["capabilities_hit_count"], coverage["capabilities_supported"],
             coverage["capabilities_zero_hit_count"],
             declarative.get("authoritative_count", 0), declarative.get("total", 0)))
    print("wrote %s and %s" % (out_dir / "coverage.json", out_dir / "coverage.md"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
