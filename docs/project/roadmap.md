# Open Tabletop — Canonical Roadmap

**Last updated:** 4 December 2026  
**Status:** Living plan (overwrite in place; do not append dated changelog paragraphs here).  
**Historical checkpoints (Oct–Nov 2026):** [roadmap-history-2026-10-to-11.md](archive/roadmap-history-2026-10-to-11.md)

---

## 1. Product Goal

Open Tabletop is a free, open-source desktop application (Godot 4.7.2) for two players to play **Warhammer 40,000 11th edition** matches with authoritative match state, rules-aware choices and reactions, dice resolution, mission scoring, saved matches, and direct LAN/host connections.

- **No central server or account service:** one player's desktop process is the authoritative host.
- **User-supplied visuals:** players supply their own miniature catalogs/meshes locally; third-party visuals and rules exports are never bundled in Git or transmitted between peers.
- **Single shared battlefield first:** one flexible, data-defined battlefield served M1–M5 rules/faction work before introducing the player-facing battlefield editor (**M6**) and post-M6 release/depth milestones (**M7–M12**).

---

## 2. Governing Policy & Evidence Tiers

1. **Definitive Rules Reference:** Wahapedia's `/wh40k11ed/` Core Rules, faction pages, and verified local Data Export snapshots (`.tools/wahapedia/11e/...`). Games Workshop publications provide context only and do not override the selected Wahapedia edition. See [source-assessment.md](../data/source-assessment.md).
2. **Consolidated Fail-Closed Catalog:** Army construction uses only the consolidated local runtime catalog (`scripts/implemented_army_catalog.gd`). Pending-validation, uncosted, or unreconciled profiles stay blocked. See [construction-catalog-policy.md](../construction-catalog-policy.md).
3. **Honest Evidence Tiers:** Never collapse these into a single "% complete" number:
   - `Catalogued` → `Implemented` → `Locally Validated` → `CI-Gated` → `LAN-Validated` → `Certified`
   - Loopback checks never count as separate-machine LAN validation. A passing test suite does not certify full army legality or cross-platform release readiness.

---

## 3. Current Health Scorecard (4 December 2026)

| Pillar | Metric | Current State | Next Target |
|---|---|---:|---:|
| **Catalog & Content** | Admitted standard 11e factions | **23 / 23** (`992` profiles, `3` exclusions) | Complete (secondary detachments ongoing) |
| | Saved-equipment schema hygiene | **548 / 548** reviewed (`444` fixed, `0` stale, `0` unclassified) | Maintain `100%` / `0` stale |
| | Tracked capabilities (`capability_registry.json`) | **672** tracked (`665` supported / **7** blocked) | Expand with secondary detachments |
| **Architecture** | Largest scripts (`main.gd` / `unit_actions.gd`) | **3,158 / 1,360 LOC** | Keep `main.gd` **<3,200 LOC** / `unit_actions.gd` **<1,500 LOC** |
| | Rules preload graph cycles (`test_architecture.py`) | **0** | Maintain **0** |
| **Verification & CI** | PR CI coverage vs. total Godot suites | **Tier-1 PR gate + Nightly data-free (`336` suites)** / `535` `.gd` suites | Confirm remote GitHub Actions runs |
| | Separate-machine LAN validation | **0** (deferred) | ≥1 full 5-round match + reconnect |
| **Playability & UX** | Human 5-round playtest sign-offs | **0** (harness ready; human sessions open) | 3 matchups with 0 crashes/deadlocks |
| **Geometry & Visuals** | Non-circular base/hull geometry | **M2-A..D + M3 23-Faction + M5-C Parity + M6 Battlefield Editor** | **M4** LAN & **M5** human playtest sign-off |

For exact per-faction coverage and runtime boundaries, see [support-matrix.md](support-matrix.md), [army-builder-coverage.md](army-builder-coverage.md), and [standard-faction-inventory.md](../data/standard-faction-inventory.md).

---

## 4. Unified Milestones (M0 – M12)

### M0 — Documentation, Metrics & CI Baseline
- **Status:** Complete (30 Nov–1 Dec 2026): canonical docs synced, per-sheet Space Marine audits consolidated under `docs/data/audits/space-marines/`, and the Tier-1 CI gate configured. First remote GitHub Actions execution remains to be confirmed.
- **Scope:** Separate living docs from historical logs; eliminate status contradictions across `README.md`, `roadmap.md`, and `support-matrix.md`; enforce Tier-1 PR checks in `.github/workflows/verify.yml` (demo + architecture + catalog + legality + per-faction smoke suites); optionally consolidate legacy `docs/marine-*` per-sheet audits under `docs/data/audits/space-marines/`.
- **Exit criteria:** Zero contradictory status numbers across top-level docs; living `roadmap.md` and `support-matrix.md` stay concise (<250 lines); every admitted faction has a CI-gated smoke check.

### M1 — Engine Modularization & Faction Platform
- **Status:** **Complete for the stated exit criteria** (network transport/handshake/session and `scripts/ui/*` extracted; `faction_registry.gd` owns faction identity, detachment defaults, enhancement ownership and equipment-adapter resolution; `main.gd` 3,466 LOC; `unit_actions.gd` 1,357 LOC; preload graph acyclic). M1-C migrated every datasheet/profile table plus the construction-catalog specs, the capability registry and the unit-ability rule table to schema-checked JSON; their modules now load data at runtime, and aliases that previously copied a table into a `const` are lazy static vars.
- **Scope:**
  - **M1-A (`FactionModule` Registry):** **Complete for current dispatchers.** `faction_registry.gd` registers all 11 admitted factions and drives army-legality admission, enhancement ownership/eligibility, detachment defaults/tables, prepared-training detachment selection and saved-equipment adapter resolution. `unit_actions.gd` has no faction-name dispatch to migrate; remaining profile rows are data, not switchboards.
  - **M1-B (Monolith Decomposition):** Split `scripts/main.gd` (7.8k LOC) into Board / HUD / MatchFlow / thin RPC shell; split faction-specific handlers out of `unit_actions.gd` (7.6k LOC) and `detachment_stratagems.gd` (3.7k LOC); modularize `army_builder_panel.gd` (4.4k LOC). **Landed slices:** board primitives, control bindings, local visual variants, saved-list equipment summary, one-shot UI construction, whole-screen match refresh, unit-action window refresh, saved-match loading, the action-group/attack-plan/command-reaction refreshes, the contact-flow/defense-steps/dice/decision refreshes, the saved-army review/start flow and the settings apply/revert cluster now live outside the controller; `main.gd` keeps thin wrappers. The unit-action switchboard tail and the 150 loadout/ingress/attachment helpers it calls now live in `unit_action_dispatch.gd`; `unit_actions.gd` is down to 1,357 LOC (target met) and re-exports the helpers other callers use. The forty zero-argument `_refresh_*` entry points now live in `board_refresh_presenter.gd`, taking `main.gd` from 7,195 to 6,486 LOC. The remaining board/HUD/panel construction now lives in `main_control_builder.gd`, taking `main.gd` to 5,869 LOC. The `_apply_*`/`_toggle_*`/`_set_*`/`_handle_*` command handlers now live in `main_command_actions.gd`, taking `main.gd` to 5,530 LOC. The screen and match-entry flow (starts, screen/help/history opening, save/restore helpers, `_selected_*` lookups, board/local-visual sync, model preparation, `_unhandled_input`) now lives in `main_screen_flow.gd`, taking `main.gd` to 4,271 LOC. The saved-army preparation, session entry (`_host`/`_join`/rematch), dice and attack-assistance flow now lives in `main_match_flow.gd`, taking `main.gd` to **3,466 LOC (target met)**. The army-builder workshop rendering (profile/draft summaries, saved warlord/leader controls, sergeant loadout controls and summary, predator equipment rows, appearance labels) now lives in `army_builder_workshop.gd`, taking `army_builder_panel.gd` from 4,427 to 3,478 LOC; lambda-bearing construction stays in the panel so the module script is not retained by test scenes. The faction-family detachment handlers (Dark Angels, Phobos, Gauntlet, Templar vows, Ironstorm, Medusa) now live in `detachment_stratagem_families.gd`, taking `detachment_stratagems.gd` from 3,734 to 3,090 LOC with all call sites unchanged.
  - **M1-C (Static Data Separation):** Move large static datasheet/profile dictionaries out of hand-edited `.gd` files into schema-validated data definitions where policy permits. **Landed:** `data/edition_11/*.json` is the source of truth for migrated tables, `scripts/edition_11/reference_data.gd` restores GDScript literal types (whole floats to `int`, `@int:`-tagged dictionary keys to integer keys), `tools/export_reference_data.gd` re-exports them with provenance metadata, and `tests/test_reference_data_schema.py` enforces that metadata together with required fields and value types. `current_reference_necron_remaining_profiles.gd` now loads its 19-datasheet table from JSON and dropped from 7,355 to 66 lines; `current_reference_necron_profiles.gd` loads its 51-sheet inventory and 34 core profiles from JSON; and `current_reference_marine_profiles.gd` now loads the complete 185-profile runtime catalog (base datasheets, Legends, chapter vehicles and transport profiles) from `space_marines_full_profiles.json`, going from 4,956 to 1,787 LOC with a byte-exact round trip and the builders deleted. The remaining faction builders (`orks`, `orks_remaining`, `genestealer_cults`, `votann`, `emperors_children`, `adeptus_custodes`, `grey_knights`, `drukhari`, `imperial_knights` with its companion table, `chaos_knights`) now load their tables from JSON as well: those eleven modules total about 1,160 LOC, down from roughly 5,700. `tools/export_reference_data.gd`, `scripts/edition_11/reference_data.gd`, `tests/test_reference_data_schema.py` and `docs/data/reference-data-tables.md` document and enforce the pipeline. The same migration now covers the three remaining large static dictionaries: `army_capabilities.gd` `SPECS` (1,491 → 1,050 LOC), `capabilities.gd` `KNOWN` (758 → 120 LOC) and `unit_ability_catalog.gd` `RULES` (574 → 137 LOC), with byte-exact round trips and a `unit_abilities.gd` alias changed from `const` to a lazy static var. The Space Marine enhancement records (`stormlance_enhancements.gd` `RECORDS`, 58 entries) also moved, which turned `faction_registry.gd` `MODULES` into a static var because it embeds that table and preloaded script references.
- **Exit criteria:** Adding a new faction requires registering one module without editing central switchboards; `main.gd` <3,500 LOC; `unit_actions.gd` <1,500 LOC; preload graph remains acyclic. **Evidence (2 December 2026):** `main.gd` 3,466 / `unit_actions.gd` 1,357 LOC; `faction_registry.gd` registers all 11 admitted factions; `tests.test_architecture` reports no preload cycles (`11 tests OK`) and the full Python suite reports `131 tests OK`. Release-level M4/M5 evidence (two-machine LAN, human playtests) is still outstanding and is not implied by these checks.

### M2 — Core 11th-Edition Rules Depth
- **Status:** **Complete for M2-A..D (Implemented & Locally Validated, 3 Dec 2026)**; tier-1 CI execution and separate-machine LAN validation remain open.
- **Scope:**
  - **M2-A (Exact Oval Base & Vehicle/Monster Hull Geometry — Complete / Locally Validated):** `BaseGeometry` 2D GJK/analytic footprint engine, `base_footprint_overrides.json` across admitted profiles (`wahapedia_11e_exact` ovals + labelled `curated_hull_proxy` rectangles), 11e Pivot Values (`0"`/`1"`/`2"` once per move), optional `facing` commands/RPCs, 3D oval/hull rendering, `Q`/`E` + HUD rotation controls, and oriented tactical guides. Verified via `test_base_geometry.gd`, `test_oval_hull_combat.gd`, `test_architecture.py`, `test_reference_data_schema.py`, and `verify.py --profile demo`.
  - **M2-B (Allies Legality & Roster Rules — Complete / Locally Validated):** `scripts/edition_11/ally_rules.gd` admits `Freeblades` (`Imperial Knights`, up to 1 `TITANIC` or 3 `ARMIGER` models) alongside `IMPERIUM` armies and `Dreadblades` (`Chaos Knights`, up to 1 `TITANIC` or 3 `WAR DOG` models) alongside `CHAOS` armies under `allow_allies: true`; enforces non-Warlord, zero Enhancements, and exclusion from `Code Chivalric` / `Harbingers of Dread`; defines fail-closed `catalog_admitted: false` M3 contracts for `Assigned Agents` (`000008452`), `Brood Brothers Auxilia`, and `Daemonic Pact` (`000008434`); adds `Allow 11e allies` builder controls. Verified via `test_allies_legality.gd`, `test_army_legality.gd`, `test_imperial_knights.gd`, `test_chaos_knights.gd`, and `test_emperors_children.gd`.
  - **M2-C (Secondary Detachments — Complete / Locally Validated):** Added Wahapedia-11e-verified secondary detachments `Canoptek Court` (`Necrons`, `000000816`, 2 DP), `Green Tide` (`Orks`, `000000856`, 1 DP), `Spearhead-at-Arms` (`Imperial Knights`, `000001109`, 2 DP), and `Lords of Dread` (`Chaos Knights`, `000001076`, 2 DP) with enhancements, stratagems, `Battleline` grants, multi-Bondsman targeting, and per-faction detachment selectors in setup UI. Verified via `test_secondary_detachments.gd`.
  - **M2-D (Chapter Approved Missions & Vertical Terrain/LOS — Complete / Locally Validated):** Added `Dawn of War` deployment map & objectives (`ChapterApproved.DEPLOYMENT_MAPS` + `Terrain.DAWN_OF_WAR_LAYOUTS` `ca-2026-27-dawn-of-war-a-v1`), `Terrain.all_event_layout_options()` / `Terrain.deployment_map_for_layout()`, fixed `Terrain._elevated_sightline_clear` so elevated rays clear `1"` `light` barricades, and verified `MONSTER` oval/hull traversal + Plunging Fire. Verified via `test_chapter_approved_maps.gd`, `test_chapter_approved.gd`, `test_vertical_terrain_los.gd`, and `test_terrain.gd`.
- **Exit criteria:** Non-circular footprints and hulls work in movement, charge, and LOS (met locally); Allies legality enforced for Freeblades/Dreadblades with fail-closed M3 ally stubs (met locally); `Hammer and Anvil` and `Dawn of War` maps + 4 secondary detachments playable and verified locally.

### M3 — Complete 23-Faction Standard 11e Catalog
- **Status:** **Complete & Locally Validated (3 Dec 2026) — 23 / 23 standard factions admitted** (`992` selectable profiles + `3` intentional exclusions; `548/548` saved-equipment schemas reviewed, `444` fixed-equipment profiles, `0` stale, `0` unclassified; `main.gd` 3,499 LOC; all 5 ally contracts unlocked: `Freeblades`, `Dreadblades`, `Assigned Agents`, `Daemonic Pact`, `Brood Brothers Auxilia`).
  - **M1–M2 Baseline (11 factions, `457` profiles):** Space Marines (`185`), Necrons (`51`), Orks (`54`), Chaos Knights (`11`), Imperial Knights (`12`), Leagues of Votann (`22`), Drukhari (`23`), Emperor's Children (`23`), Genestealer Cults (`24`), Grey Knights (`25`), Adeptus Custodes (`27`).
  - **M3 Waves 1–5 (12 factions, `+535` self-faction profiles):** Imperial Agents (`29`), Chaos Daemons (`53`), World Eaters (`30`), Thousand Sons (`34`), Death Guard (`36`), Adepta Sororitas (`33`), Adeptus Mechanicus (`34`), T'au Empire (`39`), Tyranids (`50`), Chaos Space Marines (`54`), Aeldari (`74`), Astra Militarum (`69`).
- **Exit criteria:** All 23 standard 11e factions admitted through clean slice manifests (`0` structural findings), `100%` saved-equipment schema review hygiene, data-free `PreparedTraining` materialization, and CI smoke coverage (met locally; remote GitHub Actions execution confirmation pending push).

### M4 — Two-Player LAN, Reconnect & Persistence
- **Status:** **Implemented & Loopback Validated (3 Dec 2026)**; separate-machine two-PC LAN validation deferred to final integration
- **Scope:**
  - **M4-A (Direct-Host LAN UX & NAT Guidance — Implemented & Locally Validated):** `LanConnectionInfo` (non-loopback LAN IPv4 discovery, `IP:Port` normalization, UDP port validation `1024..65535`, NAT/VPN guide), `LanConnectionPanel` in setup UI, `LanStatusBanner` for paused host / dropped guest, and `MatchSession.release_reserved_seat`.
  - **M4-B (Mid-Decision Reconnect & Unequal-Cache Parity — Implemented & Loopback Validated):** `ReconnectCoordinator` + live mid-decision drop/reconnect without restarting host, stale-revision command rejection, host-confirmed Seat 2 release behind `ConfirmationDialog`, and unequal local asset-cache parity (`test_lan_reconnect_mid_decision_network`).
  - **M4-C (Journal Compaction, 5-Slot Isolation & Save Migration — Implemented & Locally Validated):** Configurable `MatchJournal` compaction (`48 MiB -> 32 MiB`), 5-slot journal isolation & `.bak`-safe retired-file pruning fix (`test_journal_compaction_slots`), and `MatchSave.VERSION := 2` / `MatchSaveMigrations` deterministic `v1 -> v2` migration (`test_save_migration`).
  - **M4-D (Deterministic `.otreplay` Export & Read-Only Playback — Implemented & Locally Validated):** `MatchReplay` integrity-checked `.otreplay` export (Line-1 JSON header + compressed keyframes/entries), read-only `MatchReplayController` + `ReplayControlsBar` scrubber, and UI entry points in History, Match Result, and Saved Results Browser (`test_match_replay`).
  - **M4-E (Two-Machine LAN Harness & Docs — Harness Ready / Execution Deferred):** `tools/run_lan_validation.py` and [lan-validation-checklist.md](../verification/lan-validation-checklist.md) ready for separate-machine execution.
- **Exit criteria:** Local/loopback persistence, migration, compaction, `.otreplay` playback, and mid-decision LAN drop/reconnect suites pass; two-machine physical LAN playtest + 5-round separate-machine execution remains the final integration gate before marking `LAN-Validated`.

### M5 — Playability, UX, Accessibility & Release Quality
- **Status:** **Software & Tooling Complete (Locally Validated, 3 Dec 2026)**; physical gamepad hardware, remote Windows/Linux template export confirmation, and 3 human 5-round playtest sessions remain the final human/integration exit gates.
- **Scope:**
  - **M5-A (Flow Friction Fixes — Complete & Locally Validated):** One-click `DEPLOYMENT_DEPLOY_SUGGESTED`, one-click `DoctrinePanel` no-doctrine default, `PhaseEligibility.can_auto_skip` for strictly empty Charge/Fight phases, `DecisionFooter`, `RoundReceipt`, and explicit reaction owner/cost copy (`test_gameplay_flow_overhaul`).
  - **M5-B (Accessibility, Focus & Scale — Complete & Locally Validated):** Deterministic focus entry, vertical/horizontal focus neighbors, and `ui_cancel`/tray-collapse focus restoration across `CombatHud`, `MissionOverview`, `CombatTray`, and `WeaponKeywordHelp`, verified across `1280×720`–`2560×1080` at `100%–120%` UI scale (`test_m5_accessibility_ui` + native `1280×720 @ 120%` capture). Physical controller hardware check remains open.
  - **M5-C (23-Faction ForceOrg Parity Workflow — Complete & Locally Validated):** `tools/export_runtime_visual_datasheet_identities.gd`, `ModelShowcase.admitted_profiles()` + 23-faction showcase selector, and `tools/reconcile_local_model_mappings.gd --faction <name|all>` generalized across all **23 factions (`992` profiles)** (`test_forceorg_23_faction_parity`). Actual local mesh files in user `ForceOrg.json` remain user-supplied.
  - **M5-D (Localization Foundation `en` + `pt_BR` — Complete & Locally Validated):** Consolidated `data/locales/ui_strings.csv` (`en` default + `pt_BR` preserving WH40k game rules terms in English), `UiText`, live Settings Language selector + persistence (`ui_settings.cfg`), and automated catalog/UI verification (`test_localization_catalog.py`, `test_ui_localization`).
  - **M5-E (Reproducible Builds & Multi-Matchup Playtest Harness — Complete & Locally Validated):** `tools/build_release.py` (deterministic archives, `SHA256SUMS`, `build-manifest.json`, clean-tree hygiene), `.github/workflows/release-builds.yml` (`windows-latest` + `ubuntu-latest`), `tools/run_playtest.py`, `tools/validate_playtest.py`, and [m5-playtest-protocol.md](../verification/m5-playtest-protocol.md).
- **Exit criteria:** Automated flow, focus/scale, 23-faction ForceOrg tooling, `en`/`pt_BR` localization, and clean-pack release build pass locally; 3 human-completed 5-round playtests + remote GitHub Actions native Windows/Linux export confirmation remain open.

### M6 — Battlefield Editor & Reusable Map-Object Library
- **Status:** **Implemented & Locally Validated (4 Dec 2026)**; remote CI confirmation & separate-machine two-PC LAN validation remain open with M7 final integration gates.
- **Scope:**
  - **M6-A (Reusable Map-Object Library):** `data/battlefields/map_object_catalog.json` (12 reusable pieces across `ruins`, `barricades`, `wreckage`, `objectives`) and `scripts/edition_11/map_object_catalog.gd` (0°/90°/180°/270° local-to-world `Rect2` compiler) with strict separation between gameplay `areas` and cosmetic `visual_props` (`affects_rules: false`).
  - **M6-B (Versioned `.otmap` Schema, Validator & Library):** `BattlefieldMap` (canonical `rules_hash` excluding cosmetic edits, built-in preset cloning), `BattlefieldValidator` (board bounds, wall/dense overlaps, 1-central and 2-central CA objective clearance, deployment obstruction cap, tight-corridor & symmetry warnings), and `BattlefieldLibrary` (atomic `.tmp`/`.bak` storage under `user://battlefields/*.otmap` + import/export).
  - **M6-C (Shared Renderer, Rules, Save/Replay & LAN Parity):** `TerrainRenderer` shared identically by live matches and the editor; `Terrain`, `ChapterApproved`, `PreparedTraining`, `MatchManifest` (`battlefield_rules_hash`), `MatchLoader`, and `NetworkStateReceiver` integration so saved matches, `.otreplay` bundles, and LAN guests work self-contained.
  - **M6-D (In-Game 3D Battlefield Editor):** Standalone `BattlefieldEditor` (`EDITOR_LAYER := 4`) + docked `BattlefieldEditorPanel` (Objects/My Maps tabs, Inspector, live Rules Validation + click-to-focus, Rules Overlay & Decorations toggles, 50-step Undo/Redo, symmetry placement, `Battlefields` entry on `MainMenu`, and `en`/`pt_BR` localization).
- **Exit criteria:** Players can author, validate, save, export/import `.otmap`, and play on custom versioned maps consumed identically by rules and renderer (`test_battlefield_catalog_schema.py`, `test_map_object_catalog.gd`, `test_battlefield_validator.gd`, `test_battlefield_library_io.gd`, `test_custom_battlefield_match.gd`, `test_battlefield_editor_ui.gd`, plus live OpenGL captures at `1280×720`–`1600×900` / `100%–120%`).

### M7 — `v0.1` Stabilization, Release Sign-Off & Tech-Debt Clearance
- **Status:** **Software & Local Verification Complete (5 Dec 2026)**; remote GitHub Actions confirmation, separate-machine two-PC LAN validation, 3+ human 5-round playtests, and physical gamepad hardware verification remain open external/human gates before tagging `v0.1.0`.
- **Scope:**
  - **M7-A (CI & Nightly Sweep — Workflow Configured Locally):** Added `--profile nightly` (`336` data-free suites + `LEGACY_RUNTIME_LAUNCHERS` exclusion) to `tools/verify.py` (`test_verification.py` updated, `147` Python tests OK) and `.github/workflows/nightly.yml` (`windows-latest` + `ubuntu-latest`); remote GitHub Actions confirmation of `verify.yml`, `release-builds.yml`, and `nightly.yml` remains pending push.
  - **M7-B (Test Debt, Export Packaging & `main.gd` Headroom — Complete & Locally Validated):** Fixed `export_presets.cfg` missing `data/battlefields/*.json` (+ `MapObjectCatalog` pack smoke guard), resolved all 3 recorded pre-existing failures (`test_marine_category_copy_limits`, `test_session_recovery_network`, `test_current_reference_match_network`), `test_network` handshake sync, 5 stale UI/async tests, and 14 `nightly` sweep findings (including `movement_pathfinder.gd`, `leader_catalog.gd` Lazarus link, `detection_rules.gd` Darkshroud aura edge distance, `test_current_reference_match_network.gd` doctrine priority, and 7 base-footprint/stacked-picker tests). Extracted `BoardViewController` and official/visual helpers into `MainScreenFlow`, reducing `scripts/main.gd` from `3,496` to **`3,158 LOC`** (`< 3,200 LOC`).
  - **M7-C (Real-World Sign-Off Gates — Harness Ready / Execution Open):** Consolidated checklist at [v0.1-release-signoff.md](../verification/v0.1-release-signoff.md) covering separate-machine two-PC LAN validation (`tools/run_lan_validation.py` + [lan-validation-checklist.md](../verification/lan-validation-checklist.md)), `3+` human 5-round playtests (`tools/run_playtest.py` + `tools/validate_playtest.py`), and physical gamepad navigation.
- **Exit criteria:** Remote CI green on Windows & Linux (pending push); `0` known failing suites across Tier-1 PR CI gates, release `.pck` smoke, and resolved nightly/network regressions (**met locally**); `main.gd` `< 3,200 LOC` (**met: `3,158`**); `≥ 1` physical two-PC 5-round LAN run + reconnect recorded (open); `≥ 3` validated human playtest records (open) → **`v0.1.0` tagged**.

### M8 — Complete 11th-Edition Chapter Approved Mission System
- **Status:** **Implemented & Locally Validated (5 Dec 2026)**; separate-machine LAN playtest & full certification remain separate.
- **Scope:**
  - **M8-A (Full 5×5 Force Disposition Matrix & LAN Hidden Selection):** Implemented all 25 Force Disposition matchup cells across all 5 stances (`Take and Hold`, `Purge the Foe`, `Reconnaissance`, `Disruption`, `Priority Assets` + `Unstoppable Force` primary, distinguishing `exact` vs `bounded_proxy` provenance) plus simultaneous sealed selection (`force-disposition-sealed`, `public_state` opponent redaction, `MatchCommandService` concurrent admission).
  - **M8-B (Tactical Secondary Deck & Free Fixed Pairs):** Implemented deterministic host-shuffled Tactical Secondary play (`MissionDeck`: draw 2 at Command start, Round-1 `Defend Stronghold` deferral, no-target redraws, `A Tempting Target` draw prompt, 1 CP `New Orders` once per battle, end-turn score+discard, end-turn discard for +1 CP, `public_state` draw-pile redaction) and arbitrary legal 2-card Fixed Secondary combinations.
  - **M8-C (Remaining Deployment Maps & Event Companion Presets):** Implemented `Search and Destroy`, `Crucible of Battle`, `Sweeping Engagement`, and `Tipping Point` (`DeploymentGeometry` polygon/exclusion-circle zones, 5 objective anchors, 6-area proxy layouts, cloneable M6 editor presets, and 3D `TerrainRenderer` zone outlines).
  - **M8-D (Twists & Underdog Catch-Up):** Implemented 5 Mission Deck Twists (`Mirrored World`, `Scrambled Communications`, `Martial Pride`, `Nowhere to Hide`, `Blood and Glory`) and `Underdog` (+1 CP in Rounds 3–5 when trailing by 6+ VP) behind opt-in setup controls and backward-compatible `match_manifest` keys.
- **Exit criteria:** Tactical and arbitrary Fixed Secondary matches play end-to-end (local, LAN, save/replay); all standard 11e deployment maps work in live matches and the M6 Battlefield Editor.

### M9 — Detachment Breadth, Blocked Rules & Trigger-Registry Architecture
- **Status:** **Implemented & Locally Validated (5 Dec 2026)**; separate-machine LAN playtest & full certification remain separate.
- **Scope:**
  - **M9-A (Secondary Detachments Across All 23 Factions):** Expanded all 18 previously single-detachment factions with a Wahapedia-11e-verified secondary detachment (`hearthband`, `realspace-raiders`, `peerless-bladesmen`, `biosanctic-broodsurge`, `warpbane-task-force`, `auric-champions`, `ordo-malleus-daemon-hunters`, `blood-legion`, `vessels-of-wrath`, `hexwarp-thrallband`, `flyblown-host`, `bringers-of-flame`, `skitarii-hunter-cohort`, `montka`, `crusher-stampede`, `renegade-raiders`, `windrider-host`, `mechanised-assault`), including detachment rules, Enhancements, Stratagems, DP costs, Force Dispositions, and capability admissions, bringing all `23 / 23` standard factions to `≥ 2` supported detachments.
  - **M9-B (Blocked Capabilities & Partial Datasheets):** Validated `vanguard-ambushers` (`000011195`, Phobos Shock Force Movement-end Hidden mark & Wound re-roll 1s) via `RuleTriggerRegistry`, `AttackPlan`, and dedicated headless checks.
  - **M9-C (Generic Event/Trigger Registry & Monolith Cleanup):** Introduced `rule_trigger_registry.gd` (`RuleTriggerRegistry`) wired into `faction_registry.gd` and `phase_resolution.gd`; decomposed `detachment_stratagems.gd` (`3,087 -> 1,399` LOC) and `army_builder_panel.gd` (`3,481 -> 1,665` LOC, `< 2,000` LOC) with `implemented_army_catalog.gd` caching while keeping `main.gd` at `3,160` LOC and an acyclic preload graph.
- **Exit criteria:** Every standard faction has `≥ 2` playable detachments with CI smoke coverage; `detachment_stratagems.gd` `< 1,500 LOC`; `army_builder_panel.gd` `< 2,000 LOC`; preload graph remains acyclic.

### M10 — Tabletop Aids, Audio & Game Feel
- **Status:** **Implemented & Locally Validated (5 Dec 2026)**; human feel/hardware validation remains open.
- **Scope:**
  - **M10-A (Audio System & SFX Pack):** Added `AudioManager` (`scripts/audio/audio_manager.gd`) establishing `Master`, `SFX`, `UI`, and `Ambience` buses routed cleanly via `AudioServer`, procedural 16-bit PCM `AudioStreamWAV` SFX/ambience cues (`dice_roll`, `ranged_fire`, `melee_clash`, `impact_hit`, `casualty`, `deadly_demise`, `phase_advance`, `stratagem_alert`, `ui_click`, `ui_confirm`, `ambience_hum`), and Settings mixer sliders + Mute checkboxes (`SettingsController` -> `user://ui_settings.cfg`).
  - **M10-B (Tabletop Measurement & Tactical Overlays):** Added `TabletopAids` (`scripts/ui/tabletop_aids.gd`) providing free-form 3D measuring tape (point-to-point & base-edge via `BaseGeometry`), toggleable `9"` Deep Strike screening rings, aura/movement/advance/charge threat rings, and a 3D true-LOS checker backed 1:1 by `Terrain.pair`, wired into `CombatHud` Tools and `BoardViewController`.
  - **M10-C (Combat & Board Visual Feedback):** Added `CombatVfx` (`scripts/ui/combat_vfx.gd`) for ranged tracers, melee clashes, Deadly Demise shockwave rings, floating damage/save callouts, and 3D squad status badges (`SHOCKED`/`CHARGED`/`ADV`/`FB`), trauma-based decaying camera shake (`TableCameraMotion`), and a persisted **Reduced motion** toggle suppressing shake, flashes, and tracer motion.
- **Exit criteria:** Audio bus routing + Settings sliders verified; measuring tape, screening rings, and 3D LOS preview match `terrain.gd` / `base_geometry.gd` 1:1; reduced-motion toggle cleanly disables shake/flashes.

### M11 — Competitive LAN Social Tools, RPC Hardening & Solo Practice AI
- **Status:** Planned
- **Scope:**
  - **M11-A (Competitive & Social Multiplayer UX):** Add a configurable per-player chess clock / turn timer (auto-switching on active actor and reaction windows), in-match text chat + 3D board pings, UDP LAN auto-discovery lobby, and a read-only **Spectator** seat.
  - **M11-B (Network Architecture Hardening):** Implement the shared command envelope, idempotency token policy, and versioned RPC endpoint negotiation from [architecture.md](../architecture.md).
  - **M11-C (Solo Practice AI Opponent):** Build a deterministic heuristic AI controller submitting strictly legal commands through `MatchCommandService` so solo players can practice armies and test custom `.otmap` maps without hot-seating both sides.
- **Exit criteria:** Chess clock, chat/pings, LAN discovery, and Spectator seat pass loopback + two-PC LAN checks; Solo AI completes full 5-round matches without deadlocks or illegal commands.

### M12 — Roster Ecosystem, Visual Parity & `v1.0` Release
- **Status:** Planned
- **Scope:**
  - **M12-A (Army List Import/Export):** Support portable `.otlist` roster sharing, human-readable printable/clipboard roster export, and a fail-closed importer for common 40k list-builder text/JSON exports into the 992-profile local catalog.
  - **M12-B (Capability Provenance Inspector & Visual Parity):** Add an in-game per-capability provenance inspector backed by `capability_registry.json`; upgrade default procedural silhouettes/tokens for users without `ForceOrg.json`; streamline local `ForceOrg.json` mesh mapping across all 23 factions.
  - **M12-C (`v1.0` Cross-Platform Distribution):** Evaluate macOS builds alongside Windows/Linux, add signed/checksummed release bundles, community localization tooling (`en`, `pt_BR`, + additional locales), and run a final `v1.0` certification pass.
- **Exit criteria:** Roster import/export validated across factions; in-game capability inspector live; clean cross-platform `v1.0` release packages published with full verification evidence.

---

## 5. Active Execution Queue (Next 5 Increments)

1. **M7-A/C (`v0.1` Remote CI & Real-World Sign-Off):** Push and verify `.github/workflows/verify.yml`, `.github/workflows/release-builds.yml`, and `.github/workflows/nightly.yml` remotely on `windows-latest` + `ubuntu-latest`; execute physical two-PC LAN validation (`tools/run_lan_validation.py`), `3+` human 5-round playtests (`tools/run_playtest.py` + `tools/validate_playtest.py`), and physical gamepad verification → tag **`v0.1.0`**.
2. **M8 (Complete 11e Chapter Approved Missions):** Build Tactical Secondary deck, full 5×5 Force Disposition matrix (+ LAN sealed selection), remaining deployment maps, and Twists.
3. **M9 (Detachments, Blocked Rules & Trigger-Registry Architecture):** Expand secondary detachments across the 18 single-detachment factions, clear remaining blocked rules, and introduce the declarative trigger registry (`detachment_stratagems.gd` `< 1,500 LOC`, `army_builder_panel.gd` `< 2,000 LOC`).
4. **M10 (Tabletop Aids, Audio & Game Feel):** Add Godot audio buses + SFX pack, 3D measuring tape, `9"` screening rings, interactive 3D true-LOS checker, and combat visual polish.
5. **M11–M12 (Competitive LAN/Solo AI & `v1.0`):** Add chess clock, chat/pings, LAN discovery, Spectator seat, versioned RPC envelope, and Solo AI (**M11**), then `.otlist` import/export, capability inspector, and `v1.0` release (**M12**).

---

## 6. Maintenance Rules for This Document

- **Update in place:** When a milestone advances or metrics change, edit the relevant table row or section directly.
- **No inline diaries:** Put per-commit verification evidence in `docs/verification/verification-results.md` and faction-specific datasheet audits in `docs/data/<faction>-coverage.md`.
- **Keep links aligned:** Update [docs/README.md](../README.md) whenever documents are added, moved, or archived.
