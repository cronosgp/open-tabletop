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

| Run | Clicks | Handoffs | Board skips | Camera aids | Declarations | Result |
|---|---:|---:|---:|---:|---:|---|
| 11 baseline | 951 | 81 | 72 | 12 | 1 | Draw 0–0, ~112 s to first decision |
| 13 (first fixes) | 1035 | 57 | 51 | 9 | 9 | Draw; prep wait gone (~38 s) |
| Final | 768 | 64 | **2** | 2 | 14 | Draw; no stuck/timeout |

Separate agent exercises, also by real clicks:

- **Melee fixture** (`--melee-fixture`, `.tools/agent-fixture-melee-12`): seeded
  engagement-range duel played Charge → contact placement → pile-in → guided
  melee (Assign-all + amount) → defender retaliation → consolidation decline.
  Both squads fought. Standard naive-tactics runs still rarely reach melee
  (0 melee attacks) — the fixture is the melee evidence.
- **UI probe** (`--ui-probe`, `.tools/agent-uiprobe-1`): Mission overview and Help
  open/close mid-match, Tab focus reaches HUD controls, Menu → Save match to
  slot persists (slot panel shows saved timestamp). Reachability only.

## Game fixes made from the agent findings

Presentation/flow only — no rules, commands, or save-format changes:

- Tactical start respects "Continue without models"; no forced download/catalog
  scan wait. Banner `?` relabelled **Help**.
- Decision footer promotes the next valid action (Assign-all/Assign while the
  plan is invalid, Declare once valid); new **Assign all ready models to
  target** squad default (identical draft entries; validator unchanged).
- `tactics-cancel` classified as a decline, so Responsive-Tactics-class windows
  show a pinned **Decline reaction** beside Confirm.
- Pass-the-table cover only for private pending decisions/deployment; public
  transitions switch seats directly.
- Charge preselects the first eligible unit.
- Camera: army-overview framing at Movement/Shooting starts and after a squad
  acts; shooter + nearest-enemy framing in Shooting; graduated partial fits.

Headless coverage added/extended: `test_contact_flow_ui` (full guided melee
loop incl. multi-model Assign-all), `test_decision_camera` (fallback, overview,
phase-start, acted pull-back). Passing suites include `test_tactical_training`,
`test_guided_attacks`, `test_attack_plan`, `test_close_combat`,
`test_contact_actions`, `test_doctrine_choice_ui`, `test_local_handoff_ui`,
`test_camera_controls` (0 failures each, targeted profile).

## Known remaining items (agent-observed, not yet resolved)

- 2 `shoot-target` skips: clicking a target whose squad differs from the plan
  dropdown's current target while a draft frames the dropdown squad.
- 5 `SHOOT_UNDECLARED`: driver assignments where Declare never enabled
  (eligibility/camera) — check whether the invalid-plan reason is visible.
- Pile-in staging against touching bases produces route-blocked previews;
  Decline is the clean recovery. Needs human feel judgment.
- Pre-existing failures on the clean tree, separate tracks:
  `test_contact_reachability`, `test_attack_plan_network` client variant.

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

- Journals/screenshots: `.tools/agent-run-final/`, `.tools/agent-run-11/`,
  `.tools/agent-fixture-melee-12/`, `.tools/agent-uiprobe-1/` (gitignored)
- Reproduce: `python tools/run_agent_playtest.py --seconds 2400 --out .tools/agent-run-final`
  (add `--melee-fixture` or `--ui-probe` for those exercises)
