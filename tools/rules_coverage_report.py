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


def latest_summary_path(reports: Path | None = None) -> Path:
    base = reports or (ROOT / ".tools" / "soak-reports")
    candidates = sorted(base.glob("*/summary.json"), key=lambda p: p.stat().st_mtime)
    if not candidates:
        raise FileNotFoundError("no soak reports under %s" % base)
    return candidates[-1]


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
    for m in summary.get("matches", []):
        statuses[m.get("status", "unknown")] += 1
        for side in ("a", "b"):
            fname = m.get("faction_%s" % side, "")
            dname = m.get("detachment_%s" % side, "")
            if fname:
                factions.add(fname)
            if fname and dname:
                detachments.add("%s:%s" % (fname, dname))
        command_kinds.update(m.get("command_kinds", {}))
        phases.update(m.get("phases", {}))
        triggered.update(m.get("triggered_capabilities", []))
        admitted.update(m.get("admitted_capabilities", []))
        interactive.update(m.get("interactive_capabilities", []))
        passive.update(m.get("passive_capabilities", []))

    caps = registry.get("capabilities", {})
    supported = {k for k, v in caps.items() if v.get("supported")}
    blocked = {k for k, v in caps.items() if not v.get("supported")}
    hit = sorted(supported & triggered)
    zero_hit = sorted(supported - triggered)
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
    parser.add_argument("--registry", default=str(DEFAULT_REGISTRY))
    parser.add_argument("--out-dir", default="", help="defaults to the summary's directory")
    args = parser.parse_args(argv)

    try:
        if args.summary:
            summary_path = Path(args.summary)
        elif args.run_dir:
            summary_path = Path(args.run_dir) / "summary.json"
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
    print("factions %d/%d, detachments %d/%s, capabilities hit %d/%d supported, zero-hit gaps %d"
          % (coverage["factions_exercised"], coverage["factions_total"],
             coverage["detachments_exercised"], coverage["detachments_total"],
             coverage["capabilities_hit_count"], coverage["capabilities_supported"],
             coverage["capabilities_zero_hit_count"]))
    print("wrote %s and %s" % (out_dir / "coverage.json", out_dir / "coverage.md"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
