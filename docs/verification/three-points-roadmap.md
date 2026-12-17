# Three-Points Roadmap — Stabilization, Live Interactive Rules & 11e Polish

Implemented in dependency order on top of the automated rules soak
([automated-rules-soak.md](automated-rules-soak.md)) and the industry quality
suite ([industry-quality-and-ux-tools.md](industry-quality-and-ux-tools.md)).
All evidence below is from headless Godot 4.7.2 runs on this machine plus
windowed OpenGL captures for the HUD panel.

## Milestone A — Stabilization & debt

- **Chaos bot movement loop (`match-0034-seed1034`) fixed.**
  `ChaosAiController` tracks placements per movement window
  (round/turn/squad + first-seen revision): a model placed once in a window
  is never offered another `PLACE_MODEL` in that window; once placements
  reach `maxi(3, living)` only `FINISH_MOVEMENT (cancel: false)` is offered,
  with `cancel: true` as the step-level fallback if finishing errors.
  Evidence: `tools/soak_repro.py` on the preserved failure bundle now
  reports `expected=max_steps actual=pass reproduced=False`.
- **Necrons heuristic loop fixed.** `SoloAiController` gained a no-progress
  guard (identical turn/phase/revision three steps running forces clean
  progression), turn-scoped tried-option keys that do not depend on
  regenerating decision IDs (projected option IDs hash the list index and
  shift between resolutions), a Reanimation resolution fallback that tries
  nearby return points then same-model `unplaceable`/confirm/pass instead of
  stalling or re-placing previewed models forever, raw `CoreReactions`
  choices when `unit_choices` projects none (Fire Overwatch windows), and
  Heroic Intervention chargers rolling charge regardless of the heuristic
  9" gate. The Necrons golden scenario is back on the heuristic bot for both
  players and completes in 218 steps.
- **Full soak:** 46/46 pass (all 23 factions ×2, mixed bots, determinism
  branching on); coverage factions 23/23.
- **Pre-existing test debt cleared:**
  - `tests/test_stratagems.gd`: bare `assert()` replaced with `check()` +
    explicit quit codes and isolated save storage (it previously hung
    headless on failure).
  - `tests/test_guided_attacks.gd`: fixed at the source — Votann read-only
    queries (`_read_state`) no longer materialise a lazy `state.votann`
    block during preview refresh; `ensure_state` only creates the block
    when a Votann player is actually present, and phase hooks
    (`end_command`/`end_turn`) plus `consume_stratagem_cp_discount` and
    `ordered_retreat_active` are guarded accordingly.
  - Save isolation via `MatchSave.set_storage_dir_override(...)` applied to
    `test_stratagems`, `test_awakened_dynasty`, `test_tactical_training`,
    `test_saved_match_interruption`, `test_saved_mission_pair_resume`, and
    `test_chapter_approved` (the last also failed on developer machines with
    all five real save slots occupied).
  - `test_configuration_workspaces` (2 failures): profile store isolated to
    a per-process temp file instead of the developer's real profile store.
  - `test_workshop_ui` (1 failure): placeholder-caption assertion made
    environment-independent (machines with downloaded local models correctly
    say "Imported local model" — the labeling logic itself was correct).
  - Two latent bugs found and fixed along the way:
    `Main._offline` set `status.text` before `_refresh()` overwrote it, and
    `match_loader` dereferenced `recovery_offer.pid` on an empty offer when
    the active slot was 0.
- **`scripts/main.gd` trimmed 3,361 → 3,193 LOC (< 3,200)** by moving the
  `_setup_*` / `_unit_choice_*` / `_awakened_*` wrapper clusters into
  `MainScreenFlow` / `MainCommandActions` / `BoardRefreshPresenter` and
  rewriting callers (including tests). All root `@rpc` paths unchanged.

## Milestone B — Live interactive Track A/B wiring (all 23 factions)

- **New `scripts/edition_11/faction_interactive_actions.gd`** —
  `available_actions(state, player)` auto-discovers detachment stratagems
  from every active faction module's `STRATAGEMS` table (filtered by
  detachment, phase, turn ownership, CP, once-per-phase ledger, eligible
  friendly squad) and surfaces `interactive_actions(state, player)` hooks;
  `execute(...)` validates revision/CP/availability, dispatches through the
  module's own `activate_stratagem` / `apply_stratagem` / `use_stratagem`
  entry point (argument shapes adapted by parameter name/type), charges CP
  exactly once, records `state["capability_activations"]` + ledger, and
  advances `state.revision` deterministically. Modules with catalog data
  but no activator yet (e.g. Tyranids, T'au) execute through a generic
  CP-costed recorded path with a visible squad marker until their hook lands.
- **`MatchCommandService.FACTION_INTERACTIVE_ACTION`** routes strictly
  through the dispatcher, giving Hot-Seat, Solo AI, Chaos AI, save/load,
  `.otreplay`, and LAN parity (client submits via the new
  `request_faction_interactive_action` rpc).
- **`FactionRegistry.interactive_actions_for_player`** (lazy-loaded to keep
  the preload graph acyclic) and `faction_for_module` helpers added.
- **Bots:** Chaos AI offers up to two faction actions per step with high
  exploration weight (rotated by revision for coverage diversity); Solo AI
  makes one selective affordable activation per (turn, phase) before its
  phase handler.
- **Coverage reporting:** soak runner records admitted / passive /
  interactive capability tiers per match; `tools/rules_coverage_report.py`
  reports all three tiers (46-match run: admitted 1,323, interactive
  activations via `faction-interactive-action` commands: 389 executions
  covering 65 distinct stratagems; only 2 of those slugs intersect the
  registry's supported set, whose stratagem coverage is Space-Marine-centric).
- **HUD:** new collapsible `scripts/ui/faction_actions_panel.gd` in the
  command column (Detachment Stratagems / Faction Abilities sections with
  CP costs), refreshed from `BoardRefreshPresenter.refresh_unit_actions`,
  submitting through `MainCommandActions.apply_faction_interactive_action`;
  `en`/`pt_BR` strings added (localization audit clean). Windowed captures
  at 1280×720/1920×1080 × 100%/120% are in the visual-regression set
  (`match-hud` screen) and compared 0.000% against refreshed baselines.

## Milestone C — Standard 11e rules polish

- **C1 Chapter Approved 25/25 exact.** The full Force Disposition matrix was
  verified against the live Wahapedia 11e Mission Deck 2026-27 page
  (retrieved 2026-12-10; opponent column order cross-checked against the
  previously verified exact cells). All 25 cells are now `exact`; the 14
  remaining primary cards (Determined Acquisition → Vanguard Operation) are
  implemented with scoring checkpoints and their objective actions
  (Booby Trap, Decoy, Sensor Sweep, Triangulate, Surveil the Foe, Extract
  Intelligence, Maintain Control, Vanguard Operation) through the generic
  mission-action plumbing in `actions.gd` / `unit_action_dispatch.gd`.
  Kill attribution is exact via the engine destruction ledger
  (`state.destruction_ledger` at attack commit); remaining bounds
  (documented in [chapter-approved-mission.md](../rules/chapter-approved-mission.md)):
  non-attack deaths are not ledgered, and terrain-area markers map onto
  objective terrain areas.
- **C2 Multi-detachment DP composition.** `detachments: Array[String]`
  supported backward-compatibly alongside legacy `detachment_id: String` in
  `ArmyLegality` (context → selection array → legacy string), MatchSave
  (list-form saves gain derived `detachments_all`; legacy saves load
  byte-identical), and PreparedTraining (options recorded into saved setup
  and enabled for all selected detachments via
  `FactionRegistry.enable_faction_rules`, accumulating capability
  admission). DP budget + duplicate rejection via
  `DetachmentCatalog.dp_error`; exclusivity tags (DYNASTY, HYPERCRYPT,
  HEARTHGUARD, WAR DOGS, ARMIGERS — all present in catalog data) reject
  armies whose detachments share a tag. Enhancements validate against the
  union of selected detachments. Army Builder gained a multi-select
  detachment checklist with live DP counter and tag-conflict warnings
  (`army_builder_panel.gd`), persisted on the draft.
- **C3 Detachment-scoped ally pools.** `DETACHMENT_ALLY_CONTRACTS` in
  `ally_rules.gd` for iconoclast-fiefdom (DAMNED ≤500), questor-forgepact
  (Adeptus Mechanicus ≤500), khorne-daemonkin / carnival-of-excess /
  tallyband-summoners / changehost-of-deceit / shadow-legion
  (god-aligned pools, 500/1000/1500 by battle size), final-day
  (VANGUARD INVADER Tyranids excl. AIRCRAFT/BROODLORD/GENESTEALERS,
  500/1000/1500, verified on the live Genestealer Cults page), and
  devoted-of-ynnead (YNNARI Drukhari, uncapped, Yvraine/Yncarne must be
  included — verified on the live Aeldari page). Detachment contracts take
  precedence over core contracts when their detachment is selected; all
  prohibit allied Warlords/Enhancements. Caps are enforced in both
  `AllyRules.evaluate_allies` (new optional `detachments` argument) and
  `ArmyLegality` (passes selected detachment ids).

## Verification evidence

- `test_stratagems`, `test_guided_attacks`, `test_awakened_dynasty`,
  `test_tactical_training`, `test_saved_match_interruption`,
  `test_saved_mission_pair_resume`, `test_configuration_workspaces`,
  `test_workshop_ui`, `test_faction_interactive_actions`,
  `test_multi_detachment_legality`, `test_allies_legality`,
  `test_army_legality`, `test_chapter_approved`,
  `test_m8_force_disposition_matrix`, `test_fist_force_dispositions`,
  `test_eliminators`, `test_battle_readiness_ui`,
  `test_unit_choice_help_ui`: **0 failures**.
- Golden masters verify **6/6 pass** (Necrons on heuristic bots, 218 steps).
- Soak repro `match-0034-seed1034`: **actual=pass** (fixed).
- 46-match mixed soak with determinism: **46/46 pass**; factions 23/23.
- Visual regression: 8 captures compared (main-menu + match-hud × 4
  size/scale combos), 0 failures; other screens honestly reported skipped.
- `python -m unittest tests.test_architecture`: OK (0 preload cycles).
- `python tools/localization_tool.py audit`: clean.

## Follow-up completion (activators, exact attribution, populated panel)

- **Real activators for all generic-path factions.** Tyranids, T'au,
  Chaos Space Marines, Thousand Sons, Adepta Sororitas, Adeptus
  Mechanicus, Aeldari, Astra Militarum, Death Guard, and World Eaters now
  expose `activate_stratagem` mirroring the established pattern: detachment/
  squad/CP validation (with each module's own CP-discount hook), exactly-once
  CP deduction, and recording into the module bucket
  (`state.<faction>.active_stratagems`) that existing combat hooks consume —
  e.g. Death Guard *Disgustingly Resilient* damage reduction and World
  Eaters *Hack and Slash* AP are live through their pre-existing hooks.
  Tyranids' Invasion Fleet cards are wired from the verified live texts:
  *Rapid Regeneration* Feel No Pain 6+/5+ in Synapse Range, *Adrenal Surge*
  Critical Hits on 5+ in the Fight phase (AttackPlan crit threshold), and
  *Endless Swarm* returning D3+3 destroyed models immediately. Cards in
  other detachments whose effects have no consuming hook yet still record a
  real CP-costed activation in the bucket.
- **Explicit interactive hooks.** Tyranids expose Shadow in the Warp and
  Protean Purpose; Thousand Sons expose Warpmeld Sacrifice (offence/
  defence) — both through `interactive_actions` /
  `execute_interactive_action` on the unified dispatcher.
- **Space Marines in the dispatcher.** `DetachmentStratagems` gained
  `activate_stratagem` delegating to its live `apply` path, and the
  dispatcher discovers Gladius/Protocol/family rules gated by the
  authoritative `DetachmentStratagems.error()` validator.
- **Exact kill attribution.** `state.destruction_ledger` is recorded at
  every attack commit (`_commit_finished_attack`) with victim/killer squads
  and objectives in range at kill time; Purge and Secure (b) and Consecrate
  now consume it exactly (no proxies). Non-attack deaths (Deadly Demise,
  stratagem mortal wounds) remain outside the ledger by design.
- **Populated panel capture.** The `match-hud` visual fixture now enters an
  early Shooting phase window and scrolls the Faction Actions list into
  frame; the 1920×1080 capture shows live Detachment Stratagem buttons with
  CP costs. Gates re-run after these changes: soak 46/46, golden 6/6,
  Python suite 185 OK, visual regression 8/8, chapter-attack suites green.

## Completion follow-up 2 — consuming hooks, interactive coverage, ledger extension

- **Consuming combat-effect hooks for the remaining cards.** A generic
  consumption layer (`stratagem_effects.gd`, leaf module) reads every
  module bucket plus a per-module `STRATAGEM_EFFECTS` table generated from
  the verified live Wahapedia card texts (all ten generic-path faction
  pages fetched 2026-12-10; 236 of 528 cards classify into supported
  primitives: hit/wound modifiers, reroll modes, crit thresholds,
  AP/strength/damage/attacks modifiers, weapon keywords, FNP, damage
  reduction, invulnerable saves, AP worsening, hit/wound penalties against).
  Wired into AttackPlan (profile + context), DefenderGroups (invulnerable),
  UnitPrevention (FNP entries), and UnitAbilities (damage reduction).
  Cards whose effects are positional/immediate (moves, redeploy,
  return-model-then-fight, battle-shock swings) still record real
  CP-costed bucket activations without a consuming hook; Tyranids'
  *Endless Swarm* return is the exception, implemented immediately in its
  activator.
- **Interactive hooks across modules.** Orks (War Cry via
  `OrksWaaagh.call_war_cry`, Visions of Violence, Dreadherder), Adeptus
  Mechanicus (Doctrina Imperative select in Command phase), Astra
  Militarum (Voice of Command orders via `issue_order`), Chaos Space
  Marines (Dark Pact lethal/sustained with Leadership roll), World Eaters
  (Blessings of Khorne, Brazen Fury) join Tyranids and Thousand Sons.
  T'au, Sororitas, Aeldari, and Death Guard expose no discrete trigger
  function — their interactive elements are decision-driven systems
  (Observer/Guided, Acts of Faith, Battle Focus/Fate dice, contagion)
  already live through unit choices, so no hook was invented for them.
- **Ledger extension.** `record_destroyed` now ledgers every wiped squad
  reaching the common death hook (Deadly Demise, hazard, stratagem mortal
  wounds, transport deaths), attributed from the pending attack when
  present and unattributed otherwise; attack-commit entries dedupe against
  them. Terrain-area markers still map onto objective terrain areas (the
  engine's objective areas are terrain features); booby-trap style actions
  targeting non-objective terrain remain the one documented bound.
- **Movement/battle-shock consumption (follow-up 3).** Movement-class cards
  now consume through eligibility hooks: shoot/charge after Fall Back,
  charge after Advance, and Move bonuses are read from per-module
  `STRATAGEM_FLAGS` tables (68 flagged cards) at the central checks in
  `combat_doctrines.gd` and `combat_scenario.movement_remaining`.
  Battle-shock immediates (Photon Grenades class) resolve in the dispatcher
  via `Morale.roll_battle_shock` against the nearest/target enemy squad.
  Interactive hooks now also cover Orks (War Cry, Visions of Violence,
  Dreadherder), Adeptus Mechanicus (Doctrina select), Astra Militarum
  (Voice of Command orders), Chaos Space Marines (Dark Pacts), and World
  Eaters (Blessings of Khorne, Brazen Fury); T'au/Sororitas/Aeldari/Death
  Guard gained hooks over their existing datasheet trigger functions
  (Nova Charge, Acts-of-Faith triggers, Flickerjump/Blitz/Hand of Asuryan,
  Blinding Spray/Inflamed Infections/Blight Bombardment/Virulent
  Blessing). Gates re-run green: FIA suite (incl. Photon Grenades
  battle-shock and Feigned Retreat flag assertions), golden 6/6, soak
  46/46, Python 185 OK, visual 8/8.
- **Immediate-effect consumption (follow-up 4).** Positional/immediate
  cards now resolve in the dispatcher post-activation through per-module
  `STRATAGEM_IMMEDIATES` tables (32 cards after audit): return a destroyed
  unit to Strategic Reserves at full strength with a once-per-battle
  ledger (*Reinforcements!*, *Unending Waves*, *Join the Hunt* class),
  redeploy a living unit to Strategic Reserves (*Wall of Mirrors*,
  *Invisible Hunter*, *Exit the Stage* class), return destroyed models
  (*Blessed Transmutations*, *Endless Swarm* — the Tyranid activator's own
  return takes precedence), heal lost wounds (*Rapacious Hunger*,
  *Skinshift* class), and mortal-wound auras (*Litany of the
  Electromancer*). A clean re-extraction audit (first EFFECT segment per
  card, truncated at FAQ/errata/crusade tails) removed 12 false-positive
  immediates caused by duplicated page sections overwriting clean
  segments, and the same duplicate check removed polluted
  `STRATAGEM_EFFECTS`/`STRATAGEM_FLAGS` entries for
  *Synaptic Goading*, *Opportunistic Raiders*, *Kaleidoscopic Tempest*,
  *Auto-divinatory Targeting* (now consumes both ignores-cover ranged and the
  Set BS 3+ clause through the modifier pipeline), *Summoned by Slaughter*, and the false
  shoot-after-fallback on *Relentless Terror*; *Touched by Tzeentch*
  gained its missing advance flags. FIA suite now asserts all three
  immediate classes end-to-end (return-unit reserves + once-per-battle
  ledger, redeploy reserves, return-models).

- **Setup-positioning immediates (follow-up 5).** Reserves-arrival cards
  now consume through placement plumbing in the dispatcher
  (`_apply_setup_placement`): the target reserves squad is resolved
  (payload squad first, then a keyword-preferring reserves search), an
  explicit payload position is tried first, and otherwise a deterministic
  scan picks the legal formation centre maximising the minimum enemy
  base-edge distance. Legality uses engine geometry — whole bases on the
  board, no base overlap, more than the card's exclusion from every enemy
  model, and wholly-within-range of the destroyed anchor model for anchor
  cards. *Twisted Mirage* (>6", >8" for MONSTER, no charge), *Through the
  Veil* (>6"; its Flow of Magic / Deep Strike-grant clauses are bounded
  out), *Summoned by Slaughter* (within 9" of the destroyed model, >6"
  exclusion, once per battle round), *Rapid Manifestation* and *The
  Shortened Blade* (>6", no charge), and *Daring Riders* (>6", no charge
  only when set up within 8") are wired; charge restrictions reuse the
  shared `cannot_charge_until_turn` flag. *Override Instincts* was audited
  out as a false positive (its real effect is shoot/charge after Fall
  Back). Surge/Normal-move-after-fighting cards and *Aggressive
  Disembarkation* remain bucket-only: they need movement-window and
  transport-disembark plumbing respectively, not setup placement. FIA
  suite asserts the Twisted Mirage explicit-point placement with charge
  restriction and the Summoned by Slaughter anchor placement with its
  once-per-round ledger.

- **Move immediates and disembarkation (follow-up 6).** Surge /
  Normal-move-after-fighting cards now consume through formation
  translation in the dispatcher (`_apply_move_immediate`): the rolled
  allowance (D6/D3 variants and fixed values) is applied toward or away
  from the nearest enemy model (explicit payload direction wins), stepping
  down to two-thirds/one-third when the full move would leave the board or
  overlap a base; away moves must end out of Engagement Range. Wired
  cards include the reaction moves (*Hypersensory Scillia*, *Millennia of
  Experience*, *Predatory Pursuit*, *Relentless Pursuit*, *Snare of Fire*,
  *Ethereal Phantasm*, *Analytical Divination*, *Draw Them Out*,
  *Triggered Alerts*, *Swift Interception*, *Weaving Stride*), surge
  retaliations (*Momentum Feedback*, *Devout Fanaticism*, *Stirred to
  Action*, *Goaded to Fury*, *To the Favoured the Spoils*, *Vengeful
  Sorrow*), post-shooting moves (*Burst of Speed*, *Rapid Dispersal*,
  *Unrelenting Advance*, *Into the Breach*, *Overflight*), and the
  hit-and-run class moving away with the no-charge restriction (*Fire and
  Fade*, *Nomads of the Hidden Way*, *Phantasmal Mirage*, *Deceptive
  Feint*). *Aggressive Disembarkation* and *Fury Unleashed* resolve through
  the setup-placement helpers anchored on the transport model (wholly
  within 6", engagement allowed), clearing `embarked_in`; *Fury Unleashed*
  then surges the disembarked unit. Audited out as false positives:
  *Massive Impact* and *Accuracy Under Pressure* (no move in their real
  effects); *Overrun* stays bucket-only (consolidate-conditional). The
  polluted *Momentum Feedback* FNP/move-bonus entries were removed.
  Bounded: path/terrain traversal and per-card trigger conditions beyond
  phase/turn gating are not modelled; disembark placement is auto-resolved
  rather than opening the transport placement window. FIA suite asserts
  Fire and Fade (away + no-charge), Momentum Feedback (surge toward), and
  Aggressive Disembarkation (within 6" of the Rhino, embarked cleared).

- **Terrain-area targets and consolidation-conditional moves (follow-up
  7).** Booby Trap and Vanguard Operation now accept terrain-area targets
  from the battlefield layout (`state.terrain.areas`) in addition to
  objectives: non-cover areas within 3" of the acting unit are offered
  (`terrain_area_targets`), Booby Trap traps the area immediately (the
  existing Death Trap scoring counts it), Vanguard Operation completes at
  end of turn only when no enemy model is inside the area bounds.
  Dispatch offers terrain choices (`value = "terrain:<index>"`) and
  mission-action choices now execute through `UnitActions.apply` instead
  of being rejected as unknown mission choices. *Overrun* (Tyranids)
  consumes at consolidation time: `begin_contact_move` adds the bucket's
  consolidation allowance (+3" while engaged; the 6" Normal-move total
  instead while unengaged in Synapse Range) via
  `StratagemEffects.consolidate_allowance_bonus`. Chapter Approved suite
  asserts terrain trap + scoring, Vanguard completion/interruption, and
  the FIA suite asserts the Overrun reader branches.

## Boundaries

- Separate-machine two-PC LAN validation and human 5-round playtests remain
  explicit external gates; nothing here claims them as passed.
- Stratagems in non-default detachments of the activator modules record
  real CP-costed activations in their module buckets; combat effects apply
  where a consuming hook exists (listed above). The 15 December 2026
  remaining-points pass added the `Set` skill primitive (`set_ballistic_skill`
  / `set_weapon_skill` through `ModifierPipeline`) and extended generic
  `StratagemEffects` consumption to Chaos Daemons, Drukhari and Imperial
  Agents cards whose verified local card text maps to supported primitives,
  plus Necron/Votann immediate hooks and non-Skysplinter Drukhari stratagem
  validation. Clauses still lacking a supported primitive remain bounded
  (for example Flow of Magic set-up areas, exact dice-table lookups and
  bespoke fight-on-death/triggered effects). Auto-placement/auto-movement for
  immediates chooses deterministically (safest legal spot / nearest-enemy
  direction, step-down on illegality); a human placement choice is honoured
  when a payload position/direction is supplied, and immediate movement/setup
  placements now reject blocking walls and impassable ground-level terrain
  footprints for non-passing models.
