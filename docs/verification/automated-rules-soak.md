# Automated Rules Soak, Invariant Oracle & Fuzzing

Headless bot-vs-bot soak suite that exercises the 11e engine across all
23/23 standard factions to catch softlocks, CP leaks, double-fired abilities,
and save/load desyncs without human playtesters. Everything runs with
Python 3.10+ stdlib plus the pinned Godot 4.7.2 binary: **no Godot addons,
no Docker**. Generated reports and failure bundles live only under the
git-ignored `.tools/soak-reports/` and `.tools/soak-failures/`, so they never
pollute Git or exported `.pck` builds.

A passing soak is **locally validated engine exercise**, not rules
certification: matches use `PreparedTraining` training rosters (materialized
from the consolidated local catalog), not checked-roster full army legality,
and separate-machine LAN validation remains deferred as elsewhere.

## The five tools

| Tool | Entry point | What it does |
|---|---|---|
| 1. Soak runner + Chaos bot | `tools/run_rules_soak.py`, `tools/rules_soak_runner.gd`, `scripts/ai/chaos_ai_controller.gd` | Parallel headless batch matches. `SoloAiController` plays heuristically; `ChaosAiController` enumerates `legal_actions(state, player)` over pending decisions, movement modes, shooting/charge/fight pairs, actions and stratagems, then picks weighted-random legal commands (biased to stratagems, reactions, Fall Back, Reserves, Actions) through `MatchCommandService` only. |
| 2. Invariant oracle | `scripts/edition_11/rules_invariant_oracle.gd` | Stateless `check(prev, next, command, result)` after **every** acted step: CP bounds/gain windows, warrant bounds, revision monotonicity, actor liveness, phase regression, once-per-battle stratagem uniqueness, battlefield bounds, sealed-information redaction. |
| 3. Determinism checker | `scripts/edition_11/determinism_checker.gd` | At a mid-match checkpoint: `MatchSave` write/read round-trip hash equality, then branched continuation (live clone vs round-tripped clone, fresh bots, cloned RNG state) hash equality with first-diverging-key reporting. Canonical sorted-key SHA-256 over gameplay state. |
| 4. Coverage heatmap + micro-arenas | `tools/rules_coverage_report.py`, `tests/test_rules_micro_arenas.gd` | `coverage.json`/`coverage.md` per run: factions (`N/23`), detachments, command kinds, stratagem capabilities triggered, and the supported-registry zero-hit gap list. Micro-arenas force Fight-on-Death/Deadly-Demise chains, Desperate Escape, reserves declaration, mixed-defender Devastating Wounds allocation, and mid-decision save round-trips. |
| 5. Reproducer, fuzzer, CI | `tools/soak_repro.py`, `tools/fuzz_rules_hypothesis.py` (optional), `.github/workflows/soak.yml` | Every non-pass match writes `.tools/soak-failures/<match-id>/` with `repro.json` (seed, rosters, bots, command-history tail, invariant diff) plus a real `match.otreplay` exported from the match journal (open it in History → Replay Viewer). `soak_repro.py` replays the exact spec in ~seconds and can promote a failure to a regression-test skeleton. Hypothesis shrinking is optional (`pip install hypothesis`); without it the tool prints a hint and exits 0. |

## Quick start (smoke soak)

```powershell
python tools/run_rules_soak.py --godot C:\Godot\4.7.2\Godot_v4.7.2-stable_win64_console.exe --matches 12 --workers 2 --mode mixed --determinism
python tools/rules_coverage_report.py --latest
```

Exit code is non-zero when any match stalls, violates an invariant, fails
determinism, or cannot be set up. Per-match status is one of
`pass | stall | invariant_violation | determinism_error | setup_error | max_steps`.

## Targeted soaks

```powershell
# Chaos-only exploration across two factions, determinism on:
python tools/run_rules_soak.py --godot <godot> --matches 40 --mode chaos --factions orks,necrons --determinism
# (faction names are exact registry names, e.g. "Adeptus Mechanicus"; "all" rotates all 23)
python tools/run_rules_soak.py --godot <godot> --matches 40 --factions "Adeptus Mechanicus,Orks" --detachments war-horde,green-tide
```

Deterministic rotation: seeds start at `--seed-start` (default 1000) and
faction/detachment pairings rotate deterministically, so a run is exactly
reproducible from its `summary.json` config.

## Reading coverage

`coverage.md` reports factions exercised (`N/23`), detachments exercised,
command kinds with counts, capabilities with hits, and the zero-hit gap list
(first 50 in Markdown, full list in `coverage.json`). Close gaps by running
larger chaos soaks or by adding a micro-arena that forces the mechanic.

## Reproducing and promoting a failure

```powershell
python tools/soak_repro.py .tools/soak-failures/<match-id>/repro.json --godot <godot>
python tools/soak_repro.py .tools/soak-failures/<match-id>/repro.json --promote-test turret-overwatch-decline
```

The second form writes `tests/test_soak_regression_<name>.gd`, a SceneTree
skeleton embedding the failure spec; extend its `run()` with the minimized
scenario (the bundle keeps the last 500 executed commands).

## Optional Hypothesis fuzzing

```powershell
pip install hypothesis
python tools/fuzz_rules_hypothesis.py --godot <godot> --max-examples 25
```

Hypothesis generates faction/seed specs and shrinks any failing case to the
smallest reproducing `repro.json` under `.tools/soak-failures/hypothesis-*/`.

## Nightly CI

`.github/workflows/soak.yml` runs a 200-match mixed soak with determinism on
Windows and Ubuntu with the same pinned Godot 4.7.2 install step as
`nightly.yml`, builds the coverage heatmap, and uploads
`.tools/soak-reports/` and `.tools/soak-failures/` as artifacts. A red soak
job fails the workflow; inspect the uploaded bundle to reproduce locally.

## Implementation notes / honest boundaries

- Matches use `PreparedTraining` training rosters from the consolidated local
  catalog (cheapest admissible Battleline-first entries per faction), **not**
  checked-roster legality certification. Detachment choice is passed through
  the normal per-faction options; recorded detachments are the requested ids.
- `PreparedTraining` materializes squads on a fixed grid, so the runner's
  selection builder rejects entry combinations whose predicted formations
  would overlap (same placement formula as the materializer). Live play after
  setup is fully rules-driven through `MatchCommandService`.
- Determinism uses the real `MatchSave.write/read` binary round-trip (there
  is no JSON serialize API in the project) and a canonical sorted-key hash.
- The soak already caught and fixed real engine gaps, e.g. declining Fire
  Overwatch during a suspended phase-close frame
  (`MatchCommandService` continuation admission) and ingress placement points
  for both bots — stalls found this way are reported, never hidden.
- `Soak` evidence level is **Locally Validated** soak exercise. It does not
  certify rules accuracy, full army legality, or separate-machine LAN play.
