# Current Support Matrix

**Last updated:** 30 November 2026  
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

## 2. Admitted Factions & Catalog Scope (`457` Profiles across `11 / 23` Standard Factions)

Source ledger: [army-builder-coverage.md](army-builder-coverage.md) (`260 / 260` source-reviewed saved-equipment schemas, `197` fixed-equipment profiles, `0` awaiting migration, `0` stale, `0` unclassified; `3` explicit exclusions: `convergence-of-dominion/1-models`, `decimus-kill-team/5-models`, `sir-hekhtur`).

| Faction | Source Book | Admitted Profiles | Saved Schemas / Fixed | Primary Runtime Scope | Known Open Limits | Coverage Ledger |
|---|---|---:|---:|---|---|---|
| **Space Marines** | Shared Codex + 5 Chapter books + Legends | **185** (`161` std + `24` Legends) | `110` / `75` | Combat Doctrines, Gladius + partial Chapter/Codex detachments, Leader/Support links, tactical training | `Crusader Squad` & `Wolf Guard Headtakers` partial; `decimus-kill-team/5-models` excluded; Legends require event approval | [space-marines-coverage.md](../space-marines-coverage.md) |
| **Necrons** | App v1.2 (`000000029`) | **51** (`50` full + `1` partial) | `16` / `35` | Reanimation Protocols, Awakened Dynasty, Cryptek Support links | `convergence-of-dominion/1-models` excluded; Silent King mixed Reanimation bounded | [necrons-coverage.md](../data/necrons-coverage.md) |
| **Orks** | App v1.2 (`000000046`) | **54** | `23` / `31` | `Waaagh!`, `War Horde`, `CLEAVE X`, Leader/Support links | `12` Legends & `1` FW excluded; `14` other detachments deferred | [orks-coverage.md](../data/orks-coverage.md) |
| **Chaos Knights** | App v1.2 (`000000070`) | **11** | `8` / `3` | `Harbingers of Dread`, `Traitoris Lance`, `ANTI-TITANIC`, tiered/wargear surcharges | Secondary detachments, Dreadblades/Allies open | [chaos-knights-coverage.md](../data/chaos-knights-coverage.md) |
| **Imperial Knights** | App v1.2 (`000000034`) | **12** (+`Sir Hekhtur` companion) | `10` / `2` | `Code Chivalric`, `Valourstrike Lance`, Bondsman abilities, `Canis Rex` -> `Sir Hekhtur` | `sir-hekhtur` excluded from muster; Freeblades/Allies & secondary detachments open | [imperial-knights-coverage.md](../data/imperial-knights-coverage.md) |
| **Leagues of Votann** | Faction Pack v1.2 (`000000203`) | **22** | `16` / `6` | `Prioritised Efficiency`, `Needgaârd Oathband`, `Grimnyr`/`Iron-master` retinues | Secondary detachments open | [leagues-of-votann-coverage.md](../data/leagues-of-votann-coverage.md) |
| **Drukhari** | App v1.2 (`000000031`) | **23** | `17` / `6` | `Power from Pain`, `Skysplinter Assault`, tiered transport pricing | Legends `Urien Rakarth` excluded; secondary detachments open | [drukhari-coverage.md](../data/drukhari-coverage.md) |
| **Emperor's Children** | App v1.2 (`000000280`) | **23** | `14` / `9` | `Thrill Seekers`, `Pact of Excess`, `Mercurial Host`, `Fulgrim` | CSM cross-ref `Noise Marines` (`000004099`) excluded; secondary detachments open | [emperors-children-coverage.md](../data/emperors-children-coverage.md) |
| **Genestealer Cults** | App v1.1 (`000000053`) | **24** | `8` / `16` | `Cult Ambush`, `Host of Ascension`, `19` Leader + `17` Support links | Secondary detachments & Brood Brothers/Allies open | [genestealer-cults-coverage.md](../data/genestealer-cults-coverage.md) |
| **Grey Knights** | App v1.1 (`000000013`) | **25** | `20` / `5` | `Gate of Infinity`, `Brotherhood Strike`, `8` disambiguated `grey-knights-*` vehicle slugs | Uncosted Legends (`000000373`/`000000377`) excluded; secondary detachments open | [grey-knights-coverage.md](../data/grey-knights-coverage.md) |
| **Adeptus Custodes** | App (`000000024`) | **27** | `18` / `9` | `Martial Ka'tah`, `Lions of the Emperor`, `17` Leader + `3` Support links | `5` uncosted FW/Legends (`000000397`) excluded; secondary detachments open | [adeptus-custodes-coverage.md](../data/adeptus-custodes-coverage.md) |

**Not yet admitted (12 standard factions):** Imperial Agents, World Eaters, Adepta Sororitas, Thousand Sons, Death Guard, Adeptus Mechanicus, T'au Empire, Chaos Daemons, Tyranids, Chaos Space Marines, Aeldari, Astra Militarum. See [standard-faction-inventory.md](../data/standard-faction-inventory.md).

---

## 3. Core Systems & Runtime Capabilities

| System Area | Current Support | Evidence Level | Remaining Boundaries / Open Gaps |
|---|---|---|---|
| **Offline Startup & Demo** | Clean-checkout movement demo and offline Space Marine tactical training (`PreparedTraining` generalized across all 11 factions). | Locally Validated + CI-Gated | Bundled third-party rules/visuals are intentionally excluded. |
| **11e Army Legality (`ArmyLegality`)** | Points caps, Incursion/Strike Force/Onslaught copy limits, Epic Hero uniqueness, Warlord & Supreme Commander rules, 3-Enhancement cap, Chapter/detachment locks, DP budgets, Support-to-Bodyguard, Dedicated Transport seals, 25%/50% Reserves caps, Matched Play vs. Casual/Legends gating. | Locally Validated + CI-Gated | Allies (`allow_allies: false`) not yet supported. See [army-legality.md](../rules/army-legality.md). |
| **Phase & Decision Engine (A2)** | 5-phase progression (`Command`, `Movement`, `Shooting`, `Charge`, `Fight`), `phase_close_gate.gd`, `match_actor.gd`, `match_command_service.gd`, normalized pending-decision projections & LIFO continuations across all 10 registered decision source families. | Locally Validated | Generic event/trigger registry deferred; `unit_actions.gd` still monolithic. See [phase-action-decision-flow.md](../architecture/phase-action-decision-flow.md). |
| **Combat & Core Rules** | Ranged/melee attack plans, defender allocation, weapon abilities/glossary, Core Stratagems, Deadly Demise, Hazardous, Transports & Disembark, Strategic Reserves, Deep Strike, Chapter Approved mission scoring. | Locally Validated | Exact oval/vehicle hull geometry uses disclosed circular proxies; full cross-faction interaction matrix uncertified. |
| **Capability Registry** | `640` supported / `7` explicitly blocked capabilities in `scripts/edition_11/capabilities.gd`, enforcing fail-closed admission. | Locally Validated + CI-Gated | UI shows general partial-support notices rather than a full per-capability inspector. |
| **Multiplayer & Networking** | Direct ENet host/guest (`scripts/network/*`), manifest check, seat handshake, loopback recovery for bounded mirror/tactical profiles. | Loopback Validated (Bounded) | **Separate-machine LAN validation deferred**; unequal local asset caches and internet NAT/relay flows remain open. |
| **Save, Journal & Recovery** | Versioned snapshots, match recovery checkpoints before Deployment, local result browser & schema-v3 JSON export, journal compaction (`48 MiB -> 32 MiB`). | Locally Validated | Compaction lifecycle test, deterministic replay viewer, and cross-version save migration remain open. |
| **UI, UX & Accessibility** | 5-phase in-match HUD redesign, Army Workshop live legality checklist, Field Guide, weapon glossary, recorded dice tray, Settings (100–120% scale, key remapping), local hot-seat decision handoff. | Locally Validated (Partial captures) | Human end-to-end playtesting, physical controller validation, and localization (E2) remain open. |
| **Visuals & ForceOrg Models** | Optional local `ForceOrg.json` catalog import, model variant database, GLB packaging pilot (`149/161` Space Marine profiles in pilot). | Locally Validated (Windows) | Newer factions (`Orks` through `Adeptus Custodes`) lack miniature meshes in the local `ForceOrg.json` shell. |
| **Delivery & CI** | GitHub Actions (`windows-latest` + `ubuntu-latest`) running `verify.py` and `build_demo.py` demo `.pck` export. | CI-Gated | Signed native desktop installers and cross-platform human match validation remain open. |

---

## 4. Reference Links

- **Canonical Roadmap:** [roadmap.md](roadmap.md)
- **Architecture & Boundaries:** [architecture.md](../architecture.md)
- **Verification Instructions & Evidence:** [verification.md](../verification/verification.md) · [verification-results.md](../verification/verification-results.md)
- **Historical Checkpoints (Oct–Nov 2026):** [roadmap-history-2026-10-to-11.md](archive/roadmap-history-2026-10-to-11.md) · [support-matrix-history-2026-10-to-11.md](archive/support-matrix-history-2026-10-to-11.md)
