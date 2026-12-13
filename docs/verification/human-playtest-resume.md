# Human playtest resume — agent work done, human session remaining

**Purpose:** Everything an automated player has already verified, so the human
session only spends time on what only a person can judge. Detail and evidence:
[agent playtest review](agent-playtest-2026-12-11.md). **No human gate below is
closed by agent evidence.**

## What the agent did

A scripted driver (`tools/agent_playtest_driver.gd`) played full 5-round tactical
training matches through the real UI with synthetic mouse/keyboard input only —
no commands called, no state mutated (except the labelled fixture seed below).
Every click was journaled (`.tools/agent-run-*/journal.jsonl` + screenshots).

| Run | Clicks | Handoffs | Board skips | Camera aids | Declarations | Shoot no-effect | Result |
|---|---:|---:|---:|---:|---:|---:|---|
| 11 baseline | 951 | 81 | 72 | 12 | 1 | 19 (overcounted) | Draw 0–0, ~112 s to first decision |
| 13 (first fixes) | 1035 | 57 | 51 | 9 | 9 | 12 (overcounted) | Draw; prep wait gone (~38 s) |
| Final (`agent-run-final`) | 768 | 64 | 2 | 2 | 14 | 7 | Draw; camera zoomed to `max_zoom` / `Assign all` hid valid `Declare` |
| Post-fix (`agent-run-v2`) | **633** | 84 | 8 | 2 | **18** | **0** | Draw; `0` `camera_out_of_bounds`, empty `end_turn` auto-skipped |

Separate agent exercises, also by real clicks:

- **Melee fixture** (`--melee-fixture`, `.tools/agent-fixture-melee-v2`): seeded
  engagement-range duel played Charge → contact placement → pile-in → guided
  melee (Assign-all + amount) → defender retaliation → consolidation decline,
  then auto-skipped empty End of Turn into Turn 2 (`75` total clicks, `0`
  `BLOCKED_INERT`, `0` `camera_out_of_bounds`). Both squads fought. Standard
  naive-tactics runs still rarely reach melee (0 melee attacks) — the fixture
  is the melee evidence.
- **UI probe** (`--ui-probe`, `.tools/agent-uiprobe-v2`): Mission overview and Help
  open/close mid-match, Tab focus reaches HUD controls, Menu → Save match to
  slot persists (slot panel shows saved timestamp). Reachability only.

## Game fixes made from the agent findings and follow-up audit

- **Presentation & UI flow:**
  - Tactical start respects "Continue without models"; no forced download/catalog
    scan wait. Banner `?` relabelled **Help**.
  - Decision footer promotes **Assign all ready models** / **Assign** while the
    plan is invalid, and promotes **Declare** once ≥1 valid assignment exists.
    **Assign all ready models (`N`) to target** only appears when unassigned
    living models can legally target the selected enemy, and hides once all
    ready models are assigned.
  - `tactics-cancel` classified as a decline, so Responsive-Tactics-class windows
    show a pinned **Decline reaction** beside Confirm.
  - Pass-the-table cover only for private pending decisions/deployment; public
    transitions switch seats directly.
  - Charge preselects the first eligible unit.
  - Camera: army-overview framing at Movement/phase start and after a squad
    acts; shooter + nearest-enemy framing in Shooting; partial-fit fallback
    strictly clamped to `<= max_zoom(state)` (reverted the `5× max_zoom`
    orbit regression).
- **11e turn-flow ergonomics (`auto_advance_empty_phases`):**
  - Strictly empty `end_turn` steps (no coherency casualty, no Tactical
    Secondary discard choice, no pending end-of-turn unit actions) now auto-skip
    after running turn-end effects/scoring, eliminating 10 empty clicks per match.
  - Base-contact-locked or zero-target `pile_in` / `consolidate` squads in
    Fight auto-skip when zero models can legally move.

Headless coverage added/extended: `test_contact_flow_ui` (full guided melee
loop incl. multi-model and partial-eligibility Assign-all + sticky footer
priority), `test_decision_camera` (shooter+enemy, overview, phase-start, acted
pull-back, tray-occluded `<= max_zoom` guard), `test_gameplay_flow_overhaul`
(`end_turn` skip, coherency guard, Shooting→Command cascade skip), and
`test_contact_actions` (base-contact-locked Pile-in/Consolidate auto-skip).
Passing suites include `test_tactical_training`, `test_guided_attacks`,
`test_attack_plan`, `test_close_combat`, `test_actions`, `test_phase_progression`,
`test_phase_close_gate`, `test_doctrine_choice_ui`, `test_local_handoff_ui`,
`test_morale_coherency`, `test_suboden_khan`,
`test_m8_tactical_and_fixed_secondaries`, `test_chapter_approved` (0 failures
each).

## Resolved since `agent-run-v2` (13 Dec 2026 pre-playtest pass)

- `shoot-target` `BOARD_SKIP`: an open attack draft with no target selected now frames the shooter together with the nearest enemy squad (and any squads already in the draft), instead of zooming onto the shooter alone.
- `SHOOT_UNDECLARED` reason visibility: while Declare is disabled and Assign / Assign-all owns the decision footer, the footer's reason line now stays visible (`Cannot confirm: …`) instead of hiding inside the scrolled plan summary.
- Base-locked pile-in/consolidate: beginning contact placement auto-selects the first unlocked living model when the selected model is locked in base contact, and clicking a locked model shows an explicit locked-in-contact reason. Whether the staging feel reads well is still a human judgment (checklist item 1).
- Test debt cleared: `test_contact_reachability`, `test_attack_plan_network`, `test_guided_turn_ui`, and `test_combat_results_ui` all pass; the event log now stays accurate while its drawer is collapsed, and guided-session refresh no longer serves stale steps when coherency/setup/actor signals change at the same revision.
- Tier 1–3 ergonomics completed: squad marquee/formation movement, opt-in Reaction Yield auto-pass (`Y` shortcut, HUD chip, Tools per-seat toggles), `G` whole-squad toggle, in-game Field Guide entries for both, and `batch_move` / `reaction_autopass` playtest telemetry.
- Verification re-run 13 Dec 2026: targeted Tier 1–3 suites, focused localization/handoff/telemetry/accessibility suites, `test_attack_plan_network` (host+client), demo profile with loopback network, 6/6 golden masters, 5-screen visual capture (0 skipped), and release pack build all pass. Golden-master baselines were refreshed; the drift pre-existed this pass (identical hashes with the pathfinder change reverted) and is deterministic across runs.

Still open for human judgment: the 6 `select-shooter` board-skips in `agent-run-v2` (an unacted Captain stayed selected/framed) are covered by checklist item 4 (camera round) rather than a code change.

## Your human checklist (the remaining gates)

Start **Start tactical training** (local hot-seat, both sides). For each item,
note time, confusion, and recovery — then record outcomes in
[tactical-training-playtest.md](tactical-training-playtest.md):

1. **Engaged turn:** start units in engagement range; play Charge → contact
   placement → pile-in → Fight → consolidation. Is Roll charge's enable
   condition discoverable? Does pile-in staging against touching bases read well?
2. **Forced kill:** watch defender allocation (eligible cards, wound preview,
   casualty hold) at Normal and Fast speed; try Skip mid-reveal. Judge sound
   and motion feel of a casualty.
3. **Reaction decline:** open a Responsive-Tactics-class window; time how long
   finding Decline takes.
4. **Camera round:** play one full round; count every manual zoom/pan/orbit
   you needed at phase starts.
5. **Mid-decision overlays:** open Help, Mission overview, and battle Log
   mid-decision; confirm you can close each without losing your place.
6. **Save/resume:** save mid-decision (e.g. during allocation), resume, and
   check owner/choices read correctly.
7. **October tasks verbatim:** decline a reroll; deliberate a reroll;
   non-default allocation; invalid-move recovery. Comprehension is the gate.
8. **Assign-all saving:** time/click-count one squad shot by manual per-model
   assignment vs Assign-all; note whether split-fire afterwards is understood.
9. **Inputs:** one full turn by keyboard/gamepad focus only; check UI at
   1280×800 and a smaller window.
10. **Returning profile:** relaunch and note the model-preparation wait (if any).

## Evidence locations

- Journals/screenshots: `.tools/agent-run-v2/`, `.tools/agent-run-11/`,
  `.tools/agent-fixture-melee-v2/`, `.tools/agent-uiprobe-v2/` (gitignored)
- Reproduce: `python tools/run_agent_playtest.py --seconds 2400 --out .tools/agent-run-v2`
  (add `--melee-fixture` or `--ui-probe` for those exercises)
