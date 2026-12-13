# Warhammer 40,000 11th Edition Playthrough & Computer-Game Flow

Status: **design reference and UX audit**. Summarizes the authoritative 11th Edition playthrough sequence and compares it against best-practice digital tabletop UX and Open Tabletop's current runtime flow. Exact rule admissions and phase-close invariants live in [Phase, action and decision flow](phase-action-decision-flow.md).

## 1. Authoritative 11th Edition Playthrough Sequence

Verified against [Wahapedia 11e Core Rules](https://wahapedia.ru/wh40k11ed/the-rules/core-rules/) (`§§04–16`, June 2026 core update) and [Wahapedia 11e Mission Deck 2026–27](https://wahapedia.ru/wh40k11ed/the-rules/mission-deck-2026-27/).

### Pre-Game Sequence (Chapter Approved 2026–27, Steps 1–11)

1. **Muster Armies:** Faction, Detachment, DP budget, Warlord, Enhancements.
2. **Determine Mission:** Secretly pick Force Disposition card -> simultaneous reveal -> derive Primary Mission from the 5×5 matrix (or direct override).
3. **Determine Deployment:** Draw Deployment card (and optional Twist by mutual agreement).
4. **Create The Battlefield:** 60" × 44" board; roll D6 for central objective layout (1–5: 1 central objective; 6: 2 central objectives 6" apart); place Terrain Objectives and remaining terrain.
5. **Determine Attacker & Defender:** Roll off; winner chooses Attacker or Defender (and edges).
6. **Select Secondary Missions:** Secretly choose Fixed (2 cards) or Tactical (shuffled deck) -> simultaneous reveal.
7. **Declare Battle Formations:** Secretly note Leaders, Embarked Transports, and Strategic Reserves -> simultaneous reveal.
8. **Deploy Armies:** Alternate setting up units wholly inside deployment zones starting with Defender (`TITANIC` skips next turn).
9. **Redeploy Units:** Alternate redeploy abilities starting with Attacker.
10. **Determine First Turn:** Roll off; winner takes the first turn.
11. **Resolve Pre-battle Rules:** Alternate pre-battle abilities (e.g., Scouts, Teleport Homers, Invictor marks) starting with the first-turn player.

### Battle Round & Turn Loop (`§§07–12`)

```mermaid
flowchart TD
    R0["07.01 Start of Battle Round"] --> T1["Player 1 Turn (7 parts)"]
    T1 --> T2["Player 2 Turn (7 parts)"]
    T2 --> R1["07.03 End of Battle Round (non-mission -> mission)"]
    R1 -->|"Rounds 1-4"| R0
    R1 -->|"After Round 5"| END["13-14. End Battle (no early wipeout end) -> Battle Ready +10VP -> Victor"]
```

Each player turn (`§07.02`) executes seven sequential parts:

1. **Start of Turn Step:** Triggers at start of turn.
2. **Command Phase (`§08`):** Start of Command -> Gain Core CP (+1 CP each) -> Battle-shock step (below half-strength or already shocked; `Insane Bravery` 1 CP *before* rolling, once per battle) -> Command Abilities -> End of Command (Mission primary checkpoints Rounds 2–4).
3. **Movement Phase (`§09`):** Start -> Move Units (Remain Stationary / Normal / Advance +D6 / Fall Back [Ordered Retreat or Desperate Escape Hazard+Battle-shock] / Disembark / Strategic Reserves Ingress; Pivot Values deducted once per move on first rotation) -> End of Movement (`Fire Overwatch` 1 CP / `Rapid Ingress` 1 CP in opponent's turn).
4. **Shooting Phase (`§10`):** Start (`Smokescreen` 1 CP) -> Shoot (`Normal`, `Assault`, `Close-Quarters`, `Indirect Fire`) or Start Action (`§16`) / `Explosives` (1 CP) -> End of Shooting.
5. **Charge Phase (`§11`):** Start -> Charge Step (unengaged within 12", didn't Advance/Fall Back): Declare Charge -> **Roll 2D6 first** -> **Select targets within roll** -> Make Charge Move (`Crushing Impact` 1 CP just after Monster/Vehicle charge move) -> End of Charge (`Heroic Intervention` 1 CP).
6. **Fight Phase (`§12`):**
   - **Start of Fight Phase** triggers.
   - **Pile In (up to 3"):** Active player resolves all eligible units first, then opponent; base-contact models cannot move; must end engaged and closer to closest target.
   - **Fight Step:** Alternate activations — **Fights First** (chargers + innate) starting with active player, then **Remaining Combats** starting with the player who moved the sequence to that stage (`Counteroffensive` 2 CP after enemy attacks; `Epic Challenge` 1 CP on Character selection; `Overrun Fight` if unengaged/newly engaged).
   - **Consolidate (up to 3"):** Active player first, then opponent; base-contact locked; Ongoing while engaged, Engaging (within 3" enemy), or Objective (within 3" objective). Newly contacted enemies that haven't fought become eligible immediately.
   - **End of Fight Phase** triggers.
7. **End of Turn Step:** Coherency casualty removals, turn-end triggers, Secondary scoring & Tactical discard (+1 CP), Round 5 Command-deferred primary scoring.

### 11e Attack Sequence (`§§04–05`)

1. **Select Weapons & Profiles** -> **Select Targets** (ranged: 1 target per weapon; melee: split attacks across engaged targets).
2. **Gather Identical Attack Dice** (grouped per target and per cover status; optional `Command Re-roll` 1 CP on random `A` roll).
3. **Hit Rolls (`§05.01`):** Simultaneous D6 rolls (`Command Re-roll` 1 CP before wounds).
4. **Wound Rolls (`§05.02`):** Simultaneous D6 rolls (`Command Re-roll` 1 CP before saves).
5. **Save Rolls (`§05.03`):** Defender creates CHARACTER / uniform-profile groups and declares **allocation order** (wounded non-Character first, no Character before non-Character, wounded Character before healthy Character), then rolls saves (`Command Re-roll` 1 CP).
6. **Inflict Damage (`§05.04`):** Allocate failed saves/Devastating Wounds in group order -> random `D` (`Command Re-roll` 1 CP) -> Feel No Pain -> Casualties -> Hazardous (`Command Re-roll` 1 CP) & destruction reactions.

## 2. Digital Tabletop Flow Assessment

| Dimension | Best Computer-Game Pattern | Open Tabletop Status |
|---|---|---|
| **Turn vs. Decision Ownership** | Authoritative command service + LIFO frames + independent `priorityPlayerId`. | Implemented (`MatchCommandService`, `ResolutionFrames`, `MatchActor`). |
| **Bookkeeping Auto-Skip** | Auto-skip strictly empty `start_turn`, `charge`, `fight`, and `end_turn` steps without hiding mandatory/optional choices; show non-blocking `RoundReceipt` in Command. | `start_turn`, `charge`, `fight`, and `end_turn` now auto-skip cleanly when `auto_advance_empty_phases` is enabled (`PhaseEligibility`), plus base-contact-locked/no-target `pile_in` and `consolidate` steps. |
| **Squad-Default Attack Planning** | 1-click squad assignment only for ready models that can hit the target; sticky footer always promotes `Declare` as soon as ≥1 legal assignment exists. | Fixed (`eligible_unassigned_entries_for_target`, dynamic count label, `promote_primary_actions` keeps `Declare` primary once valid). |
| **Camera Legibility** | Frame acting army at Movement/phase start and shooter+target in Shooting, strictly clamped to `[CAMERA_MIN_ZOOM, max_zoom(state)]`. | Fixed (`DecisionCamera.plan_points` starts at 14–22" and caps strictly at `max_zoom(state)`, with partial-fit fallback when the tray narrows the board area). |
| **Local Hot-Seat Privacy** | Pass-the-table cover screen only for private pending decisions or deployment/setup; public transitions switch directly. | Implemented (`BoardRefreshPresenter.refresh_local_handoff`). |
| **Squad Formation Move** | Drag-marquee or 1-click whole-squad select with live formation preview, Pivot-aware rotation, and front-to-back batch staging with partial straggler recovery. | Implemented in Movement and Deployment (`MarqueeSelectionOverlay`, `BoardViewController.models_in_screen_rect`/`formation_placements`, `TacticalGuides.preview_batch`, `Combat.move_batch_result`, `Deployment.place_batch_result`, `MatchCommandService.PLACE_MODELS_BATCH`, `Select whole squad` button). |
| **Opt-in Reaction Auto-Pass ("Yield")** | Per-seat HUD toggle (`Off` → `Phase` → `Round`) to auto-decline `0 CP` optional reaction and `Command Re-roll` keep-result windows cleanly without spending CP or touching mandatory choices. | Implemented (`ReactionAutopassController`, `CombatHud` Yield chip + Tools seat toggles, suppressed hot-seat cover screen + toast feedback). |

## 3. Tier 3 Notes & Follow-ups

- **Contact movement (`Charge` / `Pile-In` / `Consolidate`):** Deliberately kept single-model because 11e requires per-model closer/base-to-base checks where rigid translation frequently blocks rear models. Can be added behind an explicit per-model contact-projection assist later if desired.
