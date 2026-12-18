# Documentation

Use the root [README](../README.md) for a project overview and clean-checkout start. This index groups maintained guidance by purpose. Update it whenever a document is added or moved. Individual datasheet audits are archived by faction instead of being listed here.

## Guides and gameplay

- [Quickstart (`v0.1.0` Early Access)](../QUICKSTART.md) — launching, controls, Solo vs AI / Classic Battles, LAN & Experimental Online play, unsigned binary notice, and F12 bug bundles.
- [Dataslate menu icon attribution](../assets/ui/icons/dataslate/ATTRIBUTION.md) — Lorc / game-icons.net CC BY 3.0 credit for title-menu icons.
- [Barlow & Barlow Condensed font attribution](../assets/fonts/ATTRIBUTION.md) — SIL OFL 1.1 license, upstream URLs, and SHA-256 provenance for bundled UI typography.
- [UI/UX shell & night-mode design system overhaul](project/roadmap.md#uiux-shell--design-system-overhaul-night-mode-architecture) — blue/black slate tokens, selectable player palettes, modular component kit, `UIRouter`, and compact in-match HUD.
- [In-match UI redesign and stability](project/in-match-ui-redesign.md) — audit, crash evidence, phased implementation and acceptance limits.
- [End-to-end gameplay flow audit](project/gameplay-flow-audit.md) — observed five-round hot-seat run, click tally, friction points and prioritized UX opportunities.
- [Tactical training](guides/tactical-training.md) — distinct Marine forces, optional abilities and stratagems, and configuration boundaries.
- [Classic formations & curated battles](guides/classic-formations-and-battles.md) — 8 starter patrols, 27 classic Incursion formations across all 23 factions, 10 Strike Force formations (2,000 pts, 4 DP, allied contracts) and 18 curated battles from the local catalog.
- [Online P2P multiplayer with Room Codes](guides/online-noray-multiplayer.md) — Noray rendezvous/UDP relay over existing ENet, privacy boundaries, self-hosting and loopback verification.
- [3D combat exercise](guides/3d-combat.md)
- [Army builder](guides/army-builder.md)
- [Battlefield editor & map-object library](guides/battlefield-editor.md)
- [Gameplay UI and player flows](guides/gameplay-ui.md)
- [Initial test scenario](guides/initial-test-scenario.md)
- [Prepared match](guides/prepared-match.md)
- [Reference armies](guides/reference-armies.md)
- [Saved army matches](guides/saved-army-matches.md)
- [Tactical controls](guides/tactical-controls.md)

## Rules, mechanics, and boundaries

- [Actions](rules/actions.md) · [Advanced defense](rules/advanced-defense.md) · [Attack plans](rules/attack-plans.md)
- [Awakened Dynasty](rules/awakened-dynasty.md) · [Chapter Approved mission](rules/chapter-approved-mission.md) · [Close combat](rules/close-combat.md)
- [Combat Doctrines](rules/combat-doctrines.md) · [Contact reachability](rules/contact-reachability.md) · [Core stratagems](rules/core-stratagems.md) · [Crushing Impact / Tank Shock](rules/crushing-impact.md)
- [Shooting at engaged Monsters and Vehicles](rules/shooting-at-engaged-monsters-vehicles.md) — Core Rules §17.03 target eligibility and Hit modifier boundaries.
- [Current Space Marine Chapter admission](rules/current-space-marine-admission.md) — bounded single-Chapter gate for current-reference roster construction.
- [Space Marine roster copy limits](rules/space-marine-copy-limits.md) — source-bounded Incursion and Strike Force per-datasheet caps, including composition-specific EPIC HERO handling.
- [Current unit abilities](rules/current-unit-abilities.md) · [Defender allocation](rules/defender-allocation.md) · [Detachment stratagems](rules/detachment-stratagems.md)
- [Fist of the God-Emperor](rules/fist-of-the-god-emperor.md) — partial Black Templars support for Crusader Squad, Surge moves, enhancements and stratagems.
- [Vow-sworn Crusaders](rules/vow-sworn-crusaders.md) — partial local support for all three Templar Vows.
- [Devastating Wounds](rules/devastating-wounds.md) · [Equipment](rules/equipment.md) · [Escape re-rolls](rules/escape-rerolls.md)
- [Hail of Bolts (historical)](rules/hail-of-bolts.md) · [Hazardous](rules/hazardous.md) · [Implacable Eradication](rules/implacable-eradication.md)
- [Movement types](rules/movement-types.md) · [Multiple units](rules/multiple-units.md) · [Oath of Moment (historical)](rules/oath-of-moment.md)
- [Objective Secured](rules/objective-secured.md) · [Objectives](rules/objectives.md) · [Reanimation Protocols](rules/reanimation-protocols.md)
- [Roster validation](rules/roster-validation.md) · [Full 11e army legality](rules/army-legality.md) · [Terrain](rules/terrain.md) · [Weapon mechanics](rules/weapon-mechanics.md) · [Weapon selection](rules/weapon-selection.md)

## Data and sources

- [Source policy and assessment](data/source-assessment.md) — authoritative local datasheet source, verification boundary, and pipeline status.
- [Standard faction datasheet inventory](data/standard-faction-inventory.md) — current 11e source-book counts and admission status across all 23 standard factions (`992` selectable profiles).
- [Necrons coverage ledger](data/necrons-coverage.md) — local App v1.2 snapshot identity, file hashes, per-profile scope, blockers and validation status.
- [Orks coverage ledger](data/orks-coverage.md) — local App v1.2 snapshot identity, file hashes, per-profile scope, blockers and validation status.
- [Chaos Knights coverage ledger](data/chaos-knights-coverage.md) — local App v1.2 snapshot identity, file hashes, per-profile scope, blockers and validation status.
- [Imperial Knights coverage ledger](data/imperial-knights-coverage.md) — local App v1.2 snapshot identity, file hashes, per-profile scope, `Sir Hekhtur` companion boundary and validation status.
- [Leagues of Votann coverage ledger](data/leagues-of-votann-coverage.md) — local Faction Pack v1.2 snapshot identity, file hashes, per-profile scope, blockers and validation status.
- [Drukhari coverage ledger](data/drukhari-coverage.md) — local App v1.2 snapshot identity, file hashes, per-profile scope, Legends boundary and validation status.
- [Emperor's Children coverage ledger](data/emperors-children-coverage.md) — local App v1.2 snapshot identity, file hashes, per-profile scope, CSM Noise Marines exclusion and validation status.
- [Genestealer Cults coverage ledger](data/genestealer-cults-coverage.md) — local App v1.1 snapshot identity, file hashes, per-profile scope, Support/Leader links and validation status.
- [Grey Knights coverage ledger](data/grey-knights-coverage.md) — local App v1.1 snapshot identity, file hashes, `grey-knights-*` slug disambiguation, Legends exclusions and validation status.
- [Adeptus Custodes coverage ledger](data/adeptus-custodes-coverage.md) — local App snapshot identity, file hashes, Support/Leader links, Legends exclusions and validation status.
- [Imperial Agents coverage ledger](data/imperial-agents-coverage.md) — local Faction Pack v1.3 (`000000259`) snapshot identity, file hashes, `Assigned Agents` allied pricing and saved-equipment coverage.
- [Chaos Daemons coverage ledger](data/chaos-daemons-coverage.md) — local App v1.1 (`000000025`) snapshot identity, file hashes, `Daemonic Pact` coverage and validation status.
- [World Eaters coverage ledger](data/world-eaters-coverage.md) — local App v1.2 (`000000210`) snapshot identity, file hashes and saved-equipment coverage.
- [Thousand Sons coverage ledger](data/thousand-sons-coverage.md) — local App v1.2 (`000000027`) snapshot identity, file hashes and saved-equipment coverage.
- [Death Guard coverage ledger](data/death-guard-coverage.md) — local App v1.2 (`000000014`) snapshot identity, file hashes and saved-equipment coverage.
- [Adepta Sororitas coverage ledger](data/adepta-sororitas-coverage.md) — local Faction Pack v1.4 (`000000112`) snapshot identity, file hashes and saved-equipment coverage.
- [Adeptus Mechanicus coverage ledger](data/adeptus-mechanicus-coverage.md) — local Faction Pack v1.4 (`000000015`) snapshot identity, file hashes and saved-equipment coverage.
- [T'au Empire coverage ledger](data/tau-empire-coverage.md) — local App v1.2 (`000000028`) snapshot identity, file hashes and saved-equipment coverage.
- [Tyranids coverage ledger](data/tyranids-coverage.md) — local Faction Pack v1.3 (`000000020`) snapshot identity, file hashes and saved-equipment coverage.
- [Chaos Space Marines coverage ledger](data/chaos-space-marines-coverage.md) — local App v1.2 (`000000012`) snapshot identity, file hashes, disambiguated slugs and saved-equipment coverage.
- [Aeldari coverage ledger](data/aeldari-coverage.md) — local Faction Pack v1.4 (`000000186`) snapshot identity, file hashes and saved-equipment coverage.
- [Astra Militarum coverage ledger](data/astra-militarum-coverage.md) — local App v1.2 (`000000016`) snapshot identity, file hashes, `Brood Brothers Auxilia` and saved-equipment coverage.
- [Space Marine extended inventory](data/space-marine-extended-inventory.md) — all 193 indexed page entries, including 29 Legends sheets, twenty-four locally admitted Space Marines Legends profiles and two Forge World sheets awaiting separate admission.
- [Space Marines full-faction coverage](space-marines-coverage.md) — provenance, profiles, evidence and readiness across all 161 standard-book datasheets, including the two remaining partial scopes.
- [Space Marines datasheet audit archive](data/audits/space-marines/README.md) — all per-sheet Markdown and machine-readable source/hash audits, moved out of the `docs/` root.
- [Remaining Space Marine Chapter source blockers](space-marine-chapter-source-blockers.md) · [machine-readable evidence and hashes](space-marine-chapter-source-blockers-audit.json) — MFM points mapped; the two compatible mixed formations are admitted, Headtakers-only rows remain blocked by Wahapedia composition, and Talonstrike source reconciliation is resolved.
- [Space Marines catalog and source reconciliation](space-marines-catalog.md) · [Consolidated Space Marines profile records](space-marines-profile-records.md)
- [Space Marine enhancement implementations](stormlance-enhancements.md) — source-linked local enhancement choices and effect boundaries.
- [Datasheet implementation architecture](datasheet-implementation-architecture.md) — admitted-profile structure, equipment boundaries and source-identity rules.
- [Construction catalog policy](construction-catalog-policy.md) — local runtime choices, blocked profiles and legacy list handling.
- [Reference data tables](data/reference-data-tables.md) — M1-C JSON-backed profile tables, provenance metadata, exporter, loader normalisation and schema checks.
- [Data-pack format](data/data-packs.md) — existing format and legacy adapter status.
- [11e starter lab](data/11e-starter.md) — isolated exercise and its legacy sample inputs.
- [Faction catalog](data/faction-catalog.md) · [ForceOrg import](data/forceorg-import.md) · [Model import validation](data/model-import-validation.md)
- [Local model variant database](data/model-variant-database.md) — indexed model/category/weapon inventory, datasheet associations, generated local equipment visuals and recovery of missing saved unit mappings.
- [Wahapedia importer](wahapedia-import.md)
- [Space Marine Chapter gap audit script](../tools/audit_space_marine_chapters.ps1) — verifies the local export manifest and writes an ignored report of missing source identities.
- [Space Marine Chapter Leader/Support audit](../tools/validate_space_marine_chapter_links.ps1) — checks all standard-book attachment links and Support identities against a hash-verified local export.

## Architecture

- [Architecture direction](architecture.md) — target ownership boundaries and migration plan.
- [Army Builder and ForceOrg data flow](architecture/army-builder-forceorg-flow.md) — persistence boundaries, compatibility risks and current implementation phases.
- [Phase, action and decision flow](architecture/phase-action-decision-flow.md) — progression stages, pending decisions, suspension/resume and phase-close gate.
- [11e playthrough and computer-game flow](architecture/11e-playthrough-ux-flow.md) — authoritative 11e sequence vs. digital UX patterns, implemented auto-skips, and Tier 3 ergonomics backlog.
- [Match history](architecture/match-history.md)
- [Match persistence](architecture/match-persistence.md)

## Project status and direction

- [Army Builder coverage inventory](project/army-builder-coverage.md) — every admitted construction profile, detected saved fields and open verification gates.
- [Army Builder source equipment review](project/army-builder-source-review.tsv) — source identity-checked fixed-equipment and saved-schema option-completeness classifications.
- [Army Builder implementation review](project/army-builder-implementation-review.md) — current scope, findings, phase gates and revised implementation order.
- [Army configuration plan completion gates](project/army-configuration-plan-status.md) — all original phases and twelve acceptance tests, with evidence and remaining work.
- [Battle Readiness declaration feedback](project/battle-readiness-ui.md) — required/optional declarations, primary finish action, focused checks and actual Godot captures.
- [Canonical Roadmap](project/roadmap.md) — unified living plan (M0–M12), health scorecard, and active execution queue.
- [Current support matrix](project/support-matrix.md) — living truth table of supported, partial, and open scope.
- [Archived roadmap & support-matrix history (Oct–Nov 2026)](project/archive/roadmap-history-2026-10-to-11.md) · [support-matrix archive](project/archive/support-matrix-history-2026-10-to-11.md) — historical dated checkpoints moved out of the living docs.
- [Current assessment and tactical consolidation plan (archived, 24 Oct 2026)](project/current-assessment.md) — historical snapshot; superseded by the canonical roadmap and support matrix.
- [Tactical training UX audit](project/tactical-training-ux-audit.md) — prioritized feedback on guided layout, decisions, dice readability, movement feedback and combat feel.
- [Tactical training experience correction plan](project/tactical-training-experience-plan.md) — implementation order, screen hierarchy, player agency, combat pacing, symbols and next-playtest gates based on human feedback.
- [Tactical training experience correction progress](project/tactical-training-experience-progress.md) — implementation findings, local evidence and remaining human/integration gates.
- [Selection responsiveness and datasheet review](project/selection-datasheet-review.md) — measured selection delay, projection reuse, compact model card and structured datasheet inspector.
- [Configuration UI redesign](project/ui-redesign.md) — repository audit, phases, implementation boundaries and verification.
- [Design-first UI prompting skill](skills/design-first-ui-prompting/SKILL.md) · [progress screenshots](skills/workflow-progress-screenshots/SKILL.md) · [score-to-target workflow](skills/workflow-score-to-target/SKILL.md)
- [Game development and design skills](skills/game-development-design.md) — selected Godot and cross-engine skills, use guidance and source attribution.

## Verification

- [Tactical training playtest procedure and record](verification/tactical-training-playtest.md) — human comprehension gate; no session claimed.
- [M5 multi-matchup playtest & release build protocol](verification/m5-playtest-protocol.md) — 3-matchup playtest launcher/validator (`tools/run_playtest.py`, `tools/validate_playtest.py`) and reproducible Windows/Linux build procedure (`tools/build_release.py`).
- [Agent playtest review — tactical training](verification/agent-playtest-2026-12-11.md) — agent-driven full-match feeling/flow critique (951 clicks, draw 0–0); explicitly not human-comprehension evidence.
- [Human playtest resume](verification/human-playtest-resume.md) — handover for the human session: agent-verified scope/evidence and the remaining comprehension checklist.
- [Separate-machine LAN validation checklist](verification/lan-validation-checklist.md) — pre-flight firewall/port steps, two-PC launcher commands (`tools/run_lan_validation.py`), and reconnect/replay acceptance criteria.
- [`v0.1.0` release sign-off & hardware checklist](verification/v0.1-release-signoff.md) — consolidated M7-C remote CI, two-PC LAN, 3-matchup playtest, physical gamepad, and tagging gates.
- [`v1.0` release sign-off & cross-platform checklist](verification/v1.0-release-signoff.md) — M12-C local release pack certification, Windows/Linux/macOS matrix, localization audit, and deferred external signing/hardware gates.
- [Automated rules soak, invariant oracle & fuzzing](verification/automated-rules-soak.md) — headless bot-vs-bot soak (`tools/run_rules_soak.py`), per-step invariant oracle, determinism branching, coverage heatmap, failure repro bundles, nightly `soak.yml`.
- [Industry quality & UX tools](verification/industry-quality-and-ux-tools.md) — layered modifier pipeline, declarative effect descriptors, golden masters, visual regression, UDP fault proxy, combat preview UI, playtest telemetry and bug bundles.
- [Three-points roadmap](verification/three-points-roadmap.md) — stabilization (bot loops, test debt, main.gd trim), live faction interactive wiring for all 23 factions, and Chapter Approved 25/25 exact + multi-detachment DP + detachment ally pools.
- [Verification guide](verification/verification.md)
- [Latest recorded verification results](verification/verification-results.md)
- [Runtime performance telemetry and benchmark guide](verification/performance-benchmark.md) — `F3` live overlay, `PerfMetrics`, `tools/run_perf_benchmark.py` budgets, and Windows OpenGL before/after measurements.
- [Army Builder equipment provenance](verification/army-builder-equipment-provenance.md) — reconciled source bindings, local equipment continuity and reproducible checks.
- [Army Builder equipment classification](verification/army-builder-equipment-classification.md) — historical source-classification batch and current empty no-schema migration queue.
- [Talonstrike Kill Team saved equipment](verification/talonstrike-saved-equipment.md) — source-bound final option migration, persistent per-model choices, exact local verification and actual Godot captures.
- [Aggressor Squad saved-equipment source review](verification/aggressor-saved-equipment-source-review.md) — verified local option row matched to the existing stable-model field.
- [Ancient saved-equipment source review](verification/ancient-saved-equipment-source-review.md) — verified local weapon replacement matched to the existing saved-model field.
- [Captain on Bike saved-equipment source review](verification/captain-on-bike-saved-equipment-source-review.md) — both verified local weapon replacements matched to independent saved-model fields.
- [Saved-schema source review batch](verification/saved-schema-source-review-2026-11-15.md) — verified local option rows mapped to five existing Marine saved schemas.
- [Saved-schema source review follow-up](verification/saved-schema-source-review-follow-up-2026-11-15.md) — five further local option rows mapped to existing vehicle schemas, including two explicitly bounded Legends profiles.
- [Matched-profile saved-schema source review](verification/saved-schema-source-review-marine-2026-11-15.md) — Marshal and Nephilim Jetfighter reviewed against their runtime-bound local source; three profiles with missing provenance remain pending.
- [Aircraft and squad saved-schema source review](verification/saved-schema-source-review-aircraft-and-squads-2026-11-15.md) — six option rows across five profiles mapped to existing saved fields, including per-model and Legends boundaries.
- [Dreadnought saved-schema source review](verification/saved-schema-source-review-walkers-2026-11-15.md) — eight option rows across four profiles mapped to existing fields, with conflicting replacement combinations recorded.
- [Squad and Predator saved-schema source review](verification/saved-schema-source-review-squads-and-predators-2026-11-15.md) — twelve option rows across five profiles, including Sergeant, per-model, and Legends choices.
- [Captain and Castellan saved-schema source review](verification/saved-schema-source-review-captains-2026-11-15.md) — fourteen option rows across five character profiles mapped to existing fields.
- [Dreadnought and Death Company saved-schema source review](verification/saved-schema-source-review-dreadnoughts-and-death-company-2026-11-15.md) — eighteen option rows across five profiles mapped to existing equipment schemas.
- [Heavy vehicles and Lieutenant saved-schema source review](verification/saved-schema-source-review-heavy-vehicles-and-lieutenant-2026-11-15.md) — sixteen option rows mapped to existing fields, with duplicate Vindicator wording accounted for.
- [Necron saved-schema source review](verification/saved-schema-source-review-necrons-2026-11-15.md) — eleven options across seven profiles checked against their exact runtime-bound snapshot, with broader export validation limits recorded.
- [Final Marine saved-schema source review](verification/saved-schema-source-review-final-marine-profiles-2026-11-15.md) — the last ten option rows close the then-current 117-schema Marine completeness queue.
- [Saved Space Wolves squad equipment](verification/space-wolves-squad-saved-equipment.md) — Thunderwolf packages/prices, independent Wulfen equipment, source effects, persistence and actual Godot captures.
- [Saved aircraft and heavy transport equipment](verification/large-transport-saved-equipment.md) — complete Corvus/Mastodon groups, legacy paired-launcher correction, persistence and actual Godot captures.
- [Saved Black Templars Gladiator equipment](verification/templar-gladiator-saved-equipment.md) — optional weapons, fixed-pair pricing, accurate Add previews, persistence and actual Godot captures.
- [Saved squad specialist equipment](verification/squad-specialist-saved-equipment.md) — independent Firestrike weapons, one Helix bearer, Sergeant-only Bladeguard pistols, persistence and actual Godot controls.
- [Saved transport equipment](verification/transport-saved-equipment.md) — twelve reviewed transport identities, 126 equipment packages, Chapter-specific choices/prices, persistence and actual Godot captures.
- [Heavy and Space Wolves saved equipment](verification/heavy-saved-equipment.md) — Redemptor pricing, independent Centurion equipment, Battle Leader shield, persistence and actual Godot captures.
- [Character and artillery saved equipment](verification/character-artillery-saved-equipment.md) — Execrator, Phobos Lieutenant, Terminator Chaplain and Rapier source coverage, persistence, setup locks and actual Godot captures.
- [A2 pending-workflow audit](verification/a2-pending-workflow-audit.md) — normalized decision-source inventory and its remaining workflow-level boundary.
- [Mixed Space Wolves saved equipment](verification/mixed-space-wolves-saved-equipment.md) — role-specific Scout/Headtaker equipment, caps, frozen match locks and actual Godot captures.
- [Sergeant/Pack Leader saved squad equipment](verification/sergeant-squad-saved-equipment.md) — Jump Intercessor Plasma limits, Blood Claws/Grey Hunters leader options, saved locks and real Godot captures.
- [Specialist squad saved equipment](verification/specialist-squad-saved-equipment.md) — Eradicator eligibility correction, Desolation Vengor pricing, Sternguard role/cap validation and real Godot captures.
- [Saved Terminator equipment](verification/terminator-saved-equipment.md) — standard/Assault/Wolf Guard role packages, Cyclone/shield pricing, bearer Wounds, frozen locks and real Godot captures.
- [Saved Deathwing unit/model equipment](verification/deathwing-saved-equipment.md) — separate unit Watchers, model weapons, canonical copy identity, refresh preservation and actual Godot captures.
- [Deathwatch saved equipment](verification/deathwatch-saved-equipment.md) — source-audited Veterans/Terminator options, squad caps, Storm Shield/Cyclone pricing and actual Workshop layout captures.
- [Vanguard Veteran saved equipment](verification/vanguard-veteran-saved-equipment.md) — local 11e source option audit, saved model roles/caps, copy prices, match locks and actual Workshop captures.
- [Scout Bike saved equipment](verification/scout-bike-saved-equipment.md) — local Legends source hashes, Sergeant-only choices, per-model Grenade Launchers, saved materialization and actual Workshop captures.
- [Sword Brethren saved equipment](verification/sword-brethren-saved-equipment.md) — verified local source hashes, complete weapon packages, per-four caps, copy prices, save/reopen and actual Workshop captures.
- [Indomitor saved equipment](verification/indomitor-saved-equipment.md) — role-specific saved replacements, squad caps, unchanged copy prices, frozen match setup and actual Workshop captures.
- [Crusader Squad saved equipment](verification/crusader-saved-equipment.md) — source-bounded role options and caps, saved materialization, the Wahapedia/MFM price difference and actual Workshop captures.
- [Decimus Kill Team saved equipment](verification/decimus-saved-equipment.md) — ten-model role options, source caps, saved materialization, the composition/price blockers and actual Workshop captures.
- [Fortis Kill Team saved equipment](verification/fortis-saved-equipment.md) — fixed role sequence, saved source-listed options, local source provenance, match locks and actual Workshop captures.
- [Spectrus Kill Team saved equipment](verification/spectrus-saved-equipment.md) — four source-listed option rows, role-specific saved equipment, source-bound attachment role, match locks and actual Workshop captures.
- [Ravenwing saved equipment](verification/ravenwing-saved-equipment.md) — Black Knight and Command Squad source rows, per-three limits, copy tiers, saved-model materialization and actual Workshop captures.

## Documentation conventions

- The root README is the concise entry point; this page is the documentation map.
- Keep topic detail beside its owning category and prefer links over duplicating long explanations.
- Archive per-datasheet audits under `docs/data/audits/<faction>/` and link the archive index here instead of listing every sheet.
- Mark historical or superseded work as such. Do not promote a historical experiment into current support without source review, implementation, tests, and updated status metadata.
- Keep paths and links relative so they work in a clean clone.
