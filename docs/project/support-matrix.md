# Current Support Matrix

**Last updated:** 4 December 2026  
**Status:** Living truth table (overwrite in place; do not append dated changelog paragraphs here).  
**Historical checkpoints (Oct–Nov 2026):** [support-matrix-history-2026-10-to-11.md](archive/support-matrix-history-2026-10-to-11.md)

---

## 1. Evidence Levels

Keep these levels strictly separate when describing any feature or faction:

1. **Catalogued:** Identity and verified Wahapedia 11e source metadata exist.
2. **Implemented:** Runtime/host enforces the bounded behavior.
3. **Locally Validated:** Deterministic headless Godot/Python checks pass for the stated scope.
4. **CI-Gated:** Automated checks run on GitHub Actions (`windows-latest` + `ubuntu-latest`).
5. **LAN-Validated:** Separate-machine host/guest play, stale/duplicate rejection, and reconnect recovery pass.
6. **Certified:** Named rosters, mission, battlefield, options, and version boundary were reviewed together.

> A selectable profile or passing unit suite does **not** imply full army legality, separate-machine LAN verification, or visual sculpt parity.

---

## 2. Admitted Factions & Catalog Scope (`992` Profiles across `23 / 23` Standard Factions)

Source ledger: [army-builder-coverage.md](army-builder-coverage.md) (`548 / 548` source-reviewed saved-equipment schemas, `444` fixed-equipment profiles, `0` awaiting migration, `0` stale, `0` unclassified; `3` explicit exclusions: `convergence-of-dominion/1-models`, `decimus-kill-team/5-models`, `sir-hekhtur`).

| Faction | Source Book | Admitted Profiles | Saved Schemas / Fixed | Primary Runtime Scope | Known Open Limits | Coverage Ledger |
|---|---|---:|---:|---|---|---|
| **Space Marines** | Shared Codex + 5 Chapter books + Legends | **185** (`161` std + `24` Legends) | `110` / `75` | Combat Doctrines, Gladius + partial Chapter/Codex detachments, Leader/Support links, tactical training | `Crusader Squad` & `Wolf Guard Headtakers` partial; `decimus-kill-team/5-models` excluded; Legends require event approval | [space-marines-coverage.md](../space-marines-coverage.md) |
| **Necrons** | App v1.2 (`000000029`) | **51** | `16` / `35` | Reanimation Protocols, Awakened Dynasty, Canoptek Court (2 DP), Cryptek Support links | `convergence-of-dominion/1-models` excluded; remaining detachments deferred | [necrons-coverage.md](../data/necrons-coverage.md) |
| **Orks** | App v1.2 (`000000046`) | **54** | `23` / `31` | `Waaagh!`, `War Horde`, `Green Tide` (1 DP), `CLEAVE X`, Leader/Support links | `12` Legends & `1` FW excluded; remaining detachments deferred | [orks-coverage.md](../data/orks-coverage.md) |
| **Chaos Knights** | App v1.2 (`000000070`) | **11** | `8` / `3` | `Harbingers of Dread`, `Traitoris Lance`, `Lords of Dread` (2 DP), `Dreadblades` allies, tiered/wargear surcharges | Remaining secondary detachments open | [chaos-knights-coverage.md](../data/chaos-knights-coverage.md) |
| **Imperial Knights** | App v1.2 (`000000034`) | **12** (+`Sir Hekhtur`) | `10` / `2` | `Code Chivalric`, `Valourstrike Lance`, `Spearhead-at-Arms` (2 DP), `Freeblades` allies, Bondsman | `sir-hekhtur` excluded from muster; remaining secondary detachments open | [imperial-knights-coverage.md](../data/imperial-knights-coverage.md) |
| **Leagues of Votann** | Faction Pack v1.2 (`000000203`) | **22** | `16` / `6` | `Prioritised Efficiency`, `Needgaârd Oathband`, `Grimnyr`/`Iron-master` retinues | Secondary detachments open | [leagues-of-votann-coverage.md](../data/leagues-of-votann-coverage.md) |
| **Drukhari** | App v1.2 (`000000031`) | **23** | `17` / `6` | `Power from Pain`, `Skysplinter Assault`, tiered transport pricing | Legends `Urien Rakarth` excluded; secondary detachments open | [drukhari-coverage.md](../data/drukhari-coverage.md) |
| **Emperor's Children** | App v1.2 (`000000280`) | **23** | `14` / `9` | `Thrill Seekers`, `Pact of Excess`, `Mercurial Host`, `Fulgrim` | CSM cross-ref `Noise Marines` (`000004099`) excluded; secondary detachments open | [emperors-children-coverage.md](../data/emperors-children-coverage.md) |
| **Genestealer Cults** | App v1.1 (`000000053`) | **24** | `8` / `16` | `Cult Ambush`, `Host of Ascension`, `Brood Brothers Auxilia` (with Astra Militarum), `19` Leader + `17` Support links | Secondary detachments open | [genestealer-cults-coverage.md](../data/genestealer-cults-coverage.md) |
| **Grey Knights** | App v1.1 (`000000013`) | **25** | `20` / `5` | `Gate of Infinity`, `Brotherhood Strike`, `8` disambiguated `grey-knights-*` vehicle slugs | Uncosted Legends (`000000373`/`000000377`) excluded; secondary detachments open | [grey-knights-coverage.md](../data/grey-knights-coverage.md) |
| **Adeptus Custodes** | App (`000000024`) | **27** | `18` / `9` | `Martial Ka'tah`, `Lions of the Emperor`, `17` Leader + `3` Support links | `5` uncosted FW/Legends (`000000397`) excluded; secondary detachments open | [adeptus-custodes-coverage.md](../data/adeptus-custodes-coverage.md) |
| **Imperial Agents** | Faction Pack v1.3 (`000000259`) | **29** | `16` / `13` | `At all Costs`, `Imperialis Fleet`, `Assigned Agents` (`1/1/1`, `2/2/1`, `3/3/2` & separate allied costs) | Secondary detachments open | [imperial-agents-coverage.md](../data/imperial-agents-coverage.md) |
| **Chaos Daemons** | App v1.1 (`000000025`) | **53** | `12` / `41` | `The Shadow of Chaos`, `Daemonic Incursion`, `Daemonic Pact` (`250`/`500`/`750` caps & god Battleline ratio) | Secondary detachments open | [chaos-daemons-coverage.md](../data/chaos-daemons-coverage.md) |
| **World Eaters** | App v1.2 (`000000210`) | **30** | `17` / `13` | `Blessings of Khorne`, `Berzerker Warband` (`+2S`/`+1A` charge) | Secondary detachments open | [world-eaters-coverage.md](../data/world-eaters-coverage.md) |
| **Thousand Sons** | App v1.2 (`000000027`) | **34** | `21` / `13` | `Cabal of Sorcerers`, `Grand Coven` (`Kindred Sorcery`) | Secondary detachments open | [thousand-sons-coverage.md](../data/thousand-sons-coverage.md) |
| **Death Guard** | App v1.2 (`000000014`) | **36** | `14` / `22` | `Nurgle's Gift` (Plagues/Afflicted), `Virulent Vectorium` (`Worldblight`) | Secondary detachments open | [death-guard-coverage.md](../data/death-guard-coverage.md) |
| **Adepta Sororitas** | Faction Pack v1.4 (`000000112`) | **33** | `20` / `13` | `Acts of Faith` (Miracle dice), `Hallowed Martyrs` (`+1 Hit`/`+1 Wound`), `Mantle of Ophelia` | Secondary detachments open | [adepta-sororitas-coverage.md](../data/adepta-sororitas-coverage.md) |
| **Adeptus Mechanicus** | Faction Pack v1.4 (`000000015`) | **34** | `19` / `15` | `Doctrina Imperatives` (`Protector`/`Conqueror` + Battleline aura), `Rad-Zone Corps` | Secondary detachments open | [adeptus-mechanicus-coverage.md](../data/adeptus-mechanicus-coverage.md) |
| **T'au Empire** | App v1.2 (`000000028`) | **39** | `28` / `11` | `For the Greater Good` (Observer/Spotted + Markerlight), `Kauyon` (`Patient Hunter`), Kroot Shaper checks | `The Twin Lance` fixed loadout; secondary detachments open | [tau-empire-coverage.md](../data/tau-empire-coverage.md) |
| **Tyranids** | Faction Pack v1.3 (`000000020`) | **50** | `11` / `39` | `Synapse` (`3D6` + `+1S` melee), `Shadow in the Warp`, `Invasion Fleet` (`Hyper-adaptations`), `Adaptive Biology` | `14` `GC` ally-proxy rows excluded; secondary detachments open | [tyranids-coverage.md](../data/tyranids-coverage.md) |
| **Chaos Space Marines** | App v1.2 (`000000012`) | **54** | `29` / `25` | `Dark Pacts` (Lethal/Sustained + Ld test/D3 MW), `Veterans of the Long War` (`Focus of Hatred`) | `21` `CD` + `7` `QT` proxy rows & `24` external IDs excluded; secondary detachments open | [chaos-space-marines-coverage.md](../data/chaos-space-marines-coverage.md) |
| **Aeldari** | Faction Pack v1.4 (`000000186`) | **74** | `47` / `27` | `Battle Focus` tokens & Agile Manoeuvres, `Warhost` (`Martial Grace`), `Psychic Destroyer` | `14` `DRU` ally-proxy rows excluded; secondary detachments open | [aeldari-coverage.md](../data/aeldari-coverage.md) |
| **Astra Militarum** | App v1.2 (`000000016`) | **69** | `54` / `15` | `Voice of Command` Orders, `Combined Arms` (`Born Soldiers` Regiment/Squadron Lethal Hits), `Brood Brothers Auxilia` | `51` `GC` ally-proxy rows excluded; secondary detachments open | [astra-militarum-coverage.md](../data/astra-militarum-coverage.md) |

---

## 3. Core Systems & Runtime Capabilities

| System Area | Current Support | Evidence Level | Remaining Boundaries / Open Gaps |
|---|---|---|---|
| **Offline Startup & Demo** | Clean-checkout movement demo and offline tactical training (`PreparedTraining` generalized across all 23 factions). | Locally Validated + CI-Gated | Bundled third-party rules/visuals are intentionally excluded. |
| **11e Army Legality (`ArmyLegality`)** | Points caps, Incursion/Strike Force/Onslaught copy limits, Epic Hero uniqueness, Warlord & Supreme Commander rules, 3-Enhancement cap, Chapter/detachment locks, DP budgets, Support-to-Bodyguard, Dedicated Transport seals, 25%/50% Reserves caps, Matched Play vs. Casual/Legends gating, plus `allow_allies: true` across all 5 ally contracts (`Freeblades`, `Dreadblades`, `Assigned Agents`, `Daemonic Pact`, `Brood Brothers Auxilia`). | Locally Validated + CI-Gated | Full cross-faction interaction rules beyond primary detachments & allied army-rule exclusions remain uncertified. See [army-legality.md](../rules/army-legality.md). |
| **Phase & Decision Engine (A2)** | 5-phase progression (`Command`, `Movement`, `Shooting`, `Charge`, `Fight`), `phase_close_gate.gd`, `match_actor.gd`, `match_command_service.gd`, normalized pending-decision projections & LIFO continuations across all 10 registered decision source families. | Locally Validated | Generic event/trigger registry deferred; `unit_actions.gd` still monolithic. See [phase-action-decision-flow.md](../architecture/phase-action-decision-flow.md). |
| **Combat & Core Rules** | Ranged/melee attack plans, defender allocation, weapon abilities/glossary, Core Stratagems, Deadly Demise, Hazardous, Transports & Disembark, Strategic Reserves, Deep Strike, full M8 Chapter Approved mission system (11 primaries, 5×5 Force Disposition matrix with `exact`/`bounded_proxy` provenance, simultaneous sealed selection + `public_state` redaction, Fixed custom pairs & Tactical Secondary deck, all 6 CA deployment maps with polygon/circle geometry, 5 Mission Deck Twists + Underdog CP), M2-C secondary detachments (`Canoptek Court`, `Green Tide`, `Spearhead-at-Arms`, `Lords of Dread`), elevated 3D vertical LOS over 1" `light` barricades, oriented oval bases (`wahapedia_11e_exact`), labelled `"Use model"` rectangular hull proxies (`curated_hull_proxy`), 11e Pivot Values (`0"`/`1"`/`2"`), and validated custom `.otmap` battlefields (`BattlefieldMap` / `BattlefieldValidator`). | Locally Validated | `"Use model"` hulls are explicitly labelled curated proxies rather than physical 3D sculpt scans; custom map objects use orthogonal `90°` `Rect2` primitives; bounded-proxy matrix cells map pending specialized primary cards onto implemented 11e cards; secondary detachments beyond the 27 implemented detachments remain open. |
| **Capability Registry** | `672` tracked capability keys (`665` supported / `7` explicitly blocked) in `data/edition_11/capability_registry.json`, enforcing fail-closed admission. | Locally Validated + CI-Gated | UI shows general partial-support notices rather than a full per-capability inspector. |
| **Multiplayer & Networking** | Direct ENet host/guest (`scripts/network/*`), `LanConnectionPanel` (configurable UDP port, local LAN IPv4 discovery, NAT/firewall guide), `LanStatusBanner` & `ReconnectCoordinator` (paused host with confirmed seat release, guest reconnect mid-decision), manifest/unequal-cache parity, and loopback recovery. | Loopback Validated (Bounded) | **Separate-machine physical two-PC LAN validation deferred** to final integration (`docs/verification/lan-validation-checklist.md`); internet NAT traversal requires router port forwarding or mesh VPN. |
| **Save, Journal & Recovery** | Versioned snapshots (`MatchSave.VERSION := 2`) with `v1 -> v2` migration (`MatchSaveMigrations`), 5-slot isolation with `.bak` recovery, journal compaction (`48 MiB -> 32 MiB`) and retired-file pruning, plus deterministic `.otreplay` export and read-only 3D board playback (`MatchReplay` / `MatchReplayController` / `ReplayControlsBar`). | Locally Validated | Rewind/undo of live match progression is intentionally absent; cross-machine save-and-resume remains part of separate-machine LAN validation. |
| **UI, UX & Accessibility** | 5-phase in-match UX overhaul, one-click suggested deployment & no-doctrine default, empty Charge/Fight skip option, Army Workshop legality, Field Guide, `MissionOverview` / `CombatTray` / `WeaponKeywordHelp` / `CombatHud` focus navigation & restoration, Settings (`100–120%` scale, key remapping, `en`/`pt_BR` UI localization preserving WH40k rules terms in English), local hot-seat handoff. | Locally Validated (Native captures + 100–120% scale) | Human 3-matchup playtest sessions (`tools/run_playtest.py`) and physical controller hardware validation remain open. |
| **Visuals & ForceOrg Models** | Optional local `ForceOrg.json` catalog import, model variant database, 23-faction (`992`-profile) identity export (`export_runtime_visual_datasheet_identities.gd`), 23-faction Visual Catalog Table (`ModelShowcase`), and `--faction <name|all>` reconciler (`reconcile_local_model_mappings.gd`). | Locally Validated (Tooling & Data-Free Parity) | User-supplied local `ForceOrg.json` miniature meshes for newer factions (`Orks` through `Astra Militarum`) remain unmapped in local caches. |
| **Battlefield Editor & `.otmap` Library (M6)** | Data-driven 12-object catalog (`data/battlefields/map_object_catalog.json`), strict gameplay-vs-decoration split (`affects_rules: false`), shared 3D `TerrainRenderer`, live `BattlefieldValidator`, 50-step Undo/Redo, symmetry placement, `.otmap` import/export (`user://battlefields/`), and sealed `battlefield_rules_hash` across saves, `.otreplay`, and LAN setup. | Locally Validated (Live OpenGL + Headless) | Orthogonal `90°` rotations only; separate-machine two-PC LAN custom-map playtest remains part of final integration. |
| **Delivery & CI** | GitHub Actions (`windows-latest` + `ubuntu-latest`) running `verify.py` (all 23 factions + M5/M6 UI/i18n/parity), Python schema/architecture/localization checks, `build_demo.py`, plus `tools/build_release.py` and `.github/workflows/release-builds.yml` for deterministic Windows/Linux archives & `SHA256SUMS`. | Locally Validated (Pack) / CI-Configured | Remote GitHub Actions native template build run and signed installers remain open. |

---

## 4. Reference Links

- **Canonical Roadmap:** [roadmap.md](roadmap.md)
- **Architecture & Boundaries:** [architecture.md](../architecture.md)
- **Verification Instructions & Evidence:** [verification.md](../verification/verification.md) · [verification-results.md](../verification/verification-results.md)
- **Historical Checkpoints (Oct–Nov 2026):** [roadmap-history-2026-10-to-11.md](archive/roadmap-history-2026-10-to-11.md) · [support-matrix-history-2026-10-to-11.md](archive/support-matrix-history-2026-10-to-11.md)
