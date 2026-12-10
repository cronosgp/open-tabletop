# Industry Quality & UX Tools (7-item engineering plan)

Seven systems landed on top of the automated rules soak
([automated-rules-soak.md](automated-rules-soak.md)), in dependency order.
All GDScript suites are SceneTree tests run headless; all Python tools are
stdlib-only unless noted.

## 1. Layered modifier pipeline (`scripts/edition_11/modifier_pipeline.gd`)

Zero-preload utility enforcing the 11e order
`Base → Set → Multiply → Divide → Add/Sub → Clamp`, deterministic tie-break
by `source_id`/`label`. `evaluate()` returns
`{stat, base, raw_delta, clamped_delta, final, clamped, ignored, entries}`.
`AttackPlan` attaches `context["modifier_breakdown"]`
(`hit/wound/ap/strength/damage/save/keywords/rerolls`) to every prepared
batch and every preview record. Finals always mirror the resolved
context/profile, so attribution never changes numeric outcomes
(`tests/test_attack_plan.gd` unchanged and passing).

```powershell
godot --headless --path . --script res://tests/test_modifier_pipeline.gd
```

## 2. Declarative effect descriptors

`data/edition_11/declarative_effects.json` (schema v1) holds a 19-effect
pilot catalog across factions; `scripts/edition_11/effect_descriptor_engine.gd`
validates and evaluates descriptors (triggers: `hit_modifier`,
`wound_modifier`, `ap_modifier`, `grant_keyword`, `hit_reroll`,
`wound_reroll`, `move_bonus`, `oc_bonus`, `fnp_grant`; keyword conditions
use any-of semantics) and registers int handlers on `RuleTriggerRegistry`.

Migration is **opt-in per match** (`state["declarative_effects_enabled"]`),
so the existing GDScript rules keep 100% numeric parity until each pilot
effect is migrated individually under golden-master coverage.

```powershell
godot --headless --path . --script res://tests/test_declarative_effects.gd
python -m unittest tests.test_declarative_effects_schema tests.test_architecture
```

## 3A. Rules golden masters

`tools/run_golden_masters.py` + `tools/golden_master_runner.gd` play six
fixed-seed scenarios and diff per-round VP/CP/living-model snapshots,
sampled modifier-breakdown traces and the final canonical hash against
`tests/golden/*.json`.

```powershell
python tools/run_golden_masters.py --godot <godot>            # verify
python tools/run_golden_masters.py --godot <godot> --update   # refresh baselines (rules changed on purpose)
```

The Necrons scenario uses the seeded chaos bot for player 1: under the
heuristic bot it loops in the round-2 command phase (see soak follower
report; no invariant/determinism fault).

## 3B. Visual regression

`tools/visual_regression.py` (pure-stdlib PNG codec/diff) +
`tools/capture_ui_baselines.gd`. Captures run **windowed** (the headless
dummy rendering server has no root framebuffer) at 1280×720/1920×1080 and
100%/120% scale into `.tools/visual-captures/`; baselines live in git-ignored
`.tools/visual-baselines/`; diffs go to `.tools/visual-diffs/<run-id>/`.

```powershell
python tools/visual_regression.py --godot <godot> --capture-only
python tools/visual_regression.py --update-baselines   # from latest captures
python tools/visual_regression.py                      # compare, threshold 0.5%
```

Current capture coverage: `main-menu` at all four size/scale combinations.
Other screens are requested by default but reported as skipped in
`manifest.json` when the main scene exposes no navigation method for them —
they are not silently faked.

## 4. UDP fault proxy

`tools/udp_fault_proxy.py` is a seeded loopback UDP proxy (latency/jitter,
loss, reorder, timed blackout). `tools/run_network_fault_test.py` exercises
it with 80 ms ± 30 ms, 3% loss and a blackout, then runs the Godot M11 LAN
suite (envelope duplicates, reconnect, hash equality).

```powershell
python tools/run_network_fault_test.py --godot <godot>
python -m unittest tests.test_udp_fault_proxy tests.test_visual_regression
```

## 5. Explainable combat preview UI

`scripts/ui/combat_preview_strip.gd` shows pre-commit odds
(`Hit 2+ (83%) · Wound 4+ · Save 3+ · Exp. dmg …`) plus Critical/Lethal/
Devastating/Sustained/Twin-linked callouts, and `ScopeBadge` modifier chips
built from `AttackPlan.preview_from_batch(...)`. It is embedded above the
confirm action in the attack-plan panel (`board_refresh_presenter.gd`
`refresh_damage_preview`) and in the `CombatTray` post-roll receipt.
`AttackPlan.preview_breakdown(...)` is the pure analytical API behind it
(expected hits/wounds/damage accounting for rerolls, lethal/sustained,
devastating, twin-linked, anti-*, invulnerable saves and FNP targets).

```powershell
godot --headless --path . --script res://tests/test_combat_preview_ui.gd
python tools/localization_tool.py audit
```

## 6. Local playtest telemetry

`scripts/ui/playtest_telemetry.gd` is opt-in (Settings toggle
`playtest_telemetry_enabled`, default off, or `OT_PLAYTEST_TELEMETRY=1` set
by `tools/run_playtest.py --telemetry`, default on for playtest launches).
Records (allowlisted fields only) flush to
`user://playtest-telemetry/session-*.jsonl`. Nothing is transmitted.

```powershell
python tools/summarize_playtest_telemetry.py <session.jsonl>
godot --headless --path . --script res://tests/test_playtest_telemetry.gd
```

## 7. One-click bug bundle

`scripts/bug_report_bundler.gd` writes `user://bug-reports/ot-bug-<ts>.zip`
via `ZIPPacker` with a strict allowlist (`manifest.json`, `match.otreplay`,
`snapshot.json`, `godot_log_tail.txt` with home paths redacted,
`telemetry.jsonl`). Wahapedia/ForceOrg/baked-model paths are refused.
Trigger: **F12** (`MainScreenFlow.export_bug_report`) or programmatically.

```powershell
godot --headless --path . --script res://tests/test_bug_report_bundler.gd
```

## Boundaries

- `tests/test_architecture.py` remains at **0 preload cycles**
  (`modifier_pipeline.gd` / `effect_descriptor_engine.gd` are leaves).
- New UI lives in `scripts/ui/` helpers; `scripts/main.gd` gained only
  declarations, telemetry configuration and the F12 hook.
- Telemetry is local-only and opt-in; bug bundles use a strict allowlist.
- Known pre-existing failure (verified on the clean base tree):
  `tests/test_guided_attacks.gd` — "Editing and review do not mutate combat
  state" (lazy `state.votann` creation during preview refresh). Unrelated
  to this plan; tracked separately.
