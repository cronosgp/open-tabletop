# Open Tabletop — Canonical Roadmap

**Last updated:** 30 November 2026  
**Status:** Living plan (overwrite in place; do not append dated changelog paragraphs here).  
**Historical checkpoints (Oct–Nov 2026):** [roadmap-history-2026-10-to-11.md](archive/roadmap-history-2026-10-to-11.md)

---

## 1. Product Goal

Open Tabletop is a free, open-source desktop application (Godot 4.7.2) for two players to play **Warhammer 40,000 11th edition** matches with authoritative match state, rules-aware choices and reactions, dice resolution, mission scoring, saved matches, and direct LAN/host connections.

- **No central server or account service:** one player's desktop process is the authoritative host.
- **User-supplied visuals:** players supply their own miniature catalogs/meshes locally; third-party visuals and rules exports are never bundled in Git or transmitted between peers.
- **Single shared battlefield first:** one flexible, data-defined battlefield serves all rules/faction work; the player-facing battlefield editor is the final milestone (**M6**).

---

## 2. Governing Policy & Evidence Tiers

1. **Definitive Rules Reference:** Wahapedia's `/wh40k11ed/` Core Rules, faction pages, and verified local Data Export snapshots (`.tools/wahapedia/11e/...`). Games Workshop publications provide context only and do not override the selected Wahapedia edition. See [source-assessment.md](../data/source-assessment.md).
2. **Consolidated Fail-Closed Catalog:** Army construction uses only the consolidated local runtime catalog (`scripts/implemented_army_catalog.gd`). Pending-validation, uncosted, or unreconciled profiles stay blocked. See [construction-catalog-policy.md](../construction-catalog-policy.md).
3. **Honest Evidence Tiers:** Never collapse these into a single "% complete" number:
   - `Catalogued` → `Implemented` → `Locally Validated` → `CI-Gated` → `LAN-Validated` → `Certified`
   - Loopback checks never count as separate-machine LAN validation. A passing test suite does not certify full army legality or cross-platform release readiness.

---

## 3. Current Health Scorecard (30 November 2026)

| Pillar | Metric | Current State | Next Target |
|---|---|---:|---:|
| **Catalog & Content** | Admitted standard 11e factions | **11 / 23** (`457` profiles, `3` exclusions) | `15 / 23` (after M1-A registry) |
| | Saved-equipment schema hygiene | **260 / 260** reviewed (`197` fixed, `0` stale, `0` unclassified) | Maintain `100%` / `0` stale |
| | Tracked capabilities (`capabilities.gd`) | **640** supported / **7** blocked | Keep 100% of admitted rules registered |
| **Architecture** | Largest scripts (`main.gd` / `unit_actions.gd`) | **3,466 / 1,357 LOC** | **<3,500 / <1,500 LOC** |
| | Rules preload graph cycles (`test_architecture.py`) | **0** | Maintain **0** |
| **Verification & CI** | PR CI coverage vs. total Godot suites | **Tier-1 PR gate** (upgraded in M0) / `519` suites | Tier-1 PR + nightly data-free sweep |
| | Separate-machine LAN validation | **0** (deferred) | ≥1 full 5-round match + reconnect |
| **Playability & UX** | Human 5-round playtest sign-offs | **0** (pending) | 3 matchups with 0 crashes/deadlocks |
| **Geometry & Visuals** | Non-circular base/hull geometry | **Circular proxies** | Oval & vehicle hull collision/measure |

For exact per-faction coverage and runtime boundaries, see [support-matrix.md](support-matrix.md), [army-builder-coverage.md](army-builder-coverage.md), and [standard-faction-inventory.md](../data/standard-faction-inventory.md).

---

## 4. Unified Milestones (M0 – M6)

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
- **Status:** Partial (core phases, A2 pending-decision/continuation contract, and unified 11e *Muster Your Army* legality implemented; geometry, Allies, and secondary detachments open)
- **Scope:**
  - Exact oval base and vehicle/monster hull geometry (replacing disclosed circular interaction proxies).
  - Allies legality and roster rules (`allow_allies: true` for Imperial/Chaos Knights, Imperial Agents, etc.).
  - Secondary detachments beyond each faction's implemented primary detachment.
  - Broader Chapter Approved mission packs and vertical terrain/LOS edge cases.
- **Exit criteria:** Non-circular footprints and hulls work in movement, charge, and LOS; Allies legality enforced; ≥2 missions playable end-to-end with verified scoring.

### M3 — Complete 23-Faction Standard 11e Catalog
- **Status:** **11 / 23 factions admitted** (`457` selectable profiles)
  - **Admitted (11):** Space Marines (`185`: 161 standard + 24 Legends), Necrons (`51`), Orks (`54`), Chaos Knights (`11`), Imperial Knights (`12`), Leagues of Votann (`22`), Drukhari (`23`), Emperor's Children (`23`), Genestealer Cults (`24`), Grey Knights (`25`), Adeptus Custodes (`27`).
  - **Remaining (12, ~650 datasheets):** Imperial Agents (`29`), World Eaters (`31`), Adepta Sororitas (`33`), Thousand Sons (`35`), Death Guard (`37`), Adeptus Mechanicus (`39`), T'au Empire (`39`), Chaos Daemons (`53`), Tyranids (`64`), Chaos Space Marines (`82`), Aeldari (`88`), Astra Militarum (`120`).
- **Exit criteria:** All 23 standard 11e factions admitted through clean slice manifests (`0` structural findings), `100%` saved-equipment schema review hygiene, data-free `PreparedTraining` materialization, and CI smoke coverage.

### M4 — Two-Player LAN, Reconnect & Persistence
- **Status:** Loopback validated for bounded tactical/mirror profiles; separate-machine LAN deferred to integration
- **Scope:**
  - Separate-machine LAN validation (manifest agreement, authoritative command routing, stale/duplicate rejection, RNG continuation).
  - Drop/reconnect seat recovery mid-decision and unequal local asset-cache handling.
  - Direct-host connection UX & NAT guidance (no central server).
  - Journal compaction lifecycle verification (`48 MiB -> 32 MiB`), deterministic replay playback, and save-version migration safety.
- **Exit criteria:** Two separate machines complete a 5-round match, recover cleanly from a disconnect during a pending reaction, and export/replay the resulting journal.

### M5 — Playability, UX, Accessibility & Release Quality
- **Status:** In progress (5-phase in-match UX overhaul, Army Workshop legality presenter, Field Guide, Settings/remapping, and local result browser landed; human playtest and visual parity open)
- **Scope:**
  - Human end-to-end playtesting (3+ distinct matchups) to measure turn pacing, comprehension, and recovery.
  - Close pending layout/focus/keyboard/controller verification for HUD, Mission overview, Dice tray, and Glossary.
  - ForceOrg miniature mesh parity workflow across admitted factions (currently Space Marines partial; newer factions unmapped).
  - Localization string consolidation and reproducible Windows/Linux native builds.
- **Exit criteria:** 3 human-completed 5-round matches with documented friction fixes; keyboard/scale accessibility verified; reproducible Windows + Linux exports.

### M6 — Battlefield Editor & Reusable Map-Object Library *(Final Milestone)*
- **Status:** Deferred (by design until M1–M5 are proven)
- **Scope:** Reusable environment-object catalog (ruins, barricades, wreckage, objectives) with strict separation between visual decoration and project-controlled gameplay terrain geometry, plus in-game authoring, validation, save, and share.
- **Exit criteria:** Players can author, validate, save, and share versioned maps consumed identically by rules and renderer.

---

## 5. Active Execution Queue (Next 4 Increments)

1. **Keep M0 green:** `README.md`, `support-matrix.md`, `roadmap.md`, and the audit archive stay synced; confirm the Tier-1 PR CI workflow runs cleanly on Windows and Linux at its first remote execution.
2. **Continue M1-A (`FactionModule` Registry):** The registry now registers all 11 admitted factions and drives legality, detachment defaults and prepared-training selection. Migrate remaining profile/equipment and unit-action dispatch before adding faction #12 (`Imperial Agents`), so the remaining 12 books (especially Astra Militarum, Aeldari, CSM, and Tyranids) drop in without growing central monoliths.
3. **Run an Early M4/M5 Reality Check:** Complete one human 5-round playtest and one separate-machine LAN test using two admitted factions (e.g., Space Marines vs. Orks or Necrons) to catch real-world UX/sync friction before scaling to 23 factions.
4. **Alternate Depth & Breadth:** Alternate one architecture/rules-depth increment (**M1/M2**: `main.gd` split, oval/hull geometry, Allies) with one faction batch (**M3**: 2–3 factions at a time) so structural debt stays bounded.

---

## 6. Maintenance Rules for This Document

- **Update in place:** When a milestone advances or metrics change, edit the relevant table row or section directly.
- **No inline diaries:** Put per-commit verification evidence in `docs/verification/verification-results.md` and faction-specific datasheet audits in `docs/data/<faction>-coverage.md`.
- **Keep links aligned:** Update [docs/README.md](../README.md) whenever documents are added, moved, or archived.
