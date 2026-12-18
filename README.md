# Open Tabletop

[![CI](https://github.com/cronosgp/open-tabletop/actions/workflows/verify.yml/badge.svg)](https://github.com/cronosgp/open-tabletop/actions/workflows/verify.yml) [![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![Godot 4.7.2](https://img.shields.io/badge/Godot-4.7.2-478cbf)](https://godotengine.org)

An open-source Godot Early Access tabletop client for playing Warhammer 40,000 with user-supplied visuals. The rules target is the **official 11th edition**. Not every faction detachment beyond the baseline, rule clause, or mission interaction is certified.

**Start here:** [quickstart](QUICKSTART.md) · [current support and limitations](docs/project/support-matrix.md) · [roadmap](docs/project/roadmap.md) · [contributing](CONTRIBUTING.md) · [documentation index](docs/README.md)

## Run from a clean checkout

1. Install **Godot 4.7.2 stable, standard edition (no .NET)**.
2. Import `project.godot` in Godot and press **F5**.

On first launch, an optional setup asks for a local `ForceOrg.json` model catalog. Choosing **Continue without models** keeps automatic model downloads off; add the catalog later from Army & Models or enable downloads in New match settings. Compatible miniature files download after a local match's armies are selected, or after you explicitly choose **Prepare all 161 models** in **Training Tools** to open the visual catalog table. The original movement demonstration needs no Python, external data or model downloads. In the local demo, select a miniature's base with the left mouse button and request a move with the right button. Scroll to zoom, middle-drag to orbit, and use W/A/S/D by default to pan; remap camera pan, Focus and Datasheet keys in Settings. **Host LAN** and **Join** support direct LAN/loopback connections. The optional **Online (Room Code · Experimental)** mode uses a user-configured or self-hosted [Noray](docs/guides/online-noray-multiplayer.md) rendezvous/relay server to connect two peers behind home routers over the existing ENet transport; the host remains authoritative and no project-operated game server or default relay is bundled.

The project-owned tactical training profile also starts offline from the current-reference Marine catalog embedded in the runtime; it does not require the historical starter snapshot or a download. Other combat exercises remain separate, and their exact data requirements and rule boundaries are listed in the [support matrix](docs/project/support-matrix.md) and the [documentation index](docs/README.md). An exercise or selectable profile does not by itself certify a legal army or a complete official match.

**Start tactical training** offers two distinct local Marine forces with current abilities, Gladius/Core stratagems and optional tips. Review its [configuration and validation limits](docs/guides/tactical-training.md); the original mirror remains selectable.

## Rules and datasheet sources

The project targets **Warhammer 40,000 11th edition**. Wahapedia's `/wh40k11ed/` Core Rules and faction pages are the project's definitive rules reference. Datasheet facts come from the corresponding local export snapshot:

```text
.tools/wahapedia/11e/<faction>/<snapshot-id>/
```

Record the export URL, edition, retrieval date, snapshot identity, filenames, and SHA-256 hashes alongside each local snapshot. Do not commit or redistribute extracted third-party content. Official Games Workshop material may be used as context, but is not an admission prerequisite and does not override the selected Wahapedia rules. See [agent instructions](AGENTS.md) and the [source policy](docs/data/source-assessment.md).

**Catalog status (18 December 2026):** the consolidated local construction catalog contains **992** selectable profiles across **23 of 23** standard 11th-edition factions (`>= 2` supported detachments per faction) — Space Marines (`185`: `161` standard + `24` labelled Warhammer Legends), Necrons (`51`), Orks (`54`), Chaos Knights (`11`), Imperial Knights (`12`), Leagues of Votann (`22`), Drukhari (`23`), Emperor's Children (`23`), Genestealer Cults (`24`), Grey Knights (`25`), Adeptus Custodes (`27`), Imperial Agents (`29`), Chaos Daemons (`53`), World Eaters (`30`), Thousand Sons (`34`), Death Guard (`36`), Adepta Sororitas (`33`), Adeptus Mechanicus (`34`), T'au Empire (`39`), Tyranids (`50`), Chaos Space Marines (`54`), Aeldari (`74`), and Astra Militarum (`69`) — with **3** explicit exclusions (`convergence-of-dominion/1-models`, `decimus-kill-team/5-models`, `sir-hekhtur`), **548/548** source-reviewed saved-equipment schemas, and **444** fixed-equipment profiles (`0` stale, `0` unclassified). Software and local tooling milestones **M0–M12** are implemented and locally validated (including Solo vs AI with non-blocking off-thread planning, LAN discovery, Experimental Noray Online Room Code P2P/relay with Spectator mode, Chess Clock, Match Chat/3D Pings, `.otlist` roster exchange, Capability Inspector, procedural 3D silhouettes, PBR battle mat/terrain visuals, `Log only` disclosure on recorded-only faction stratagems, async board visual loading, and the native GDScript typing ratchet). Key open boundaries: secondary detachments beyond the M9 baseline, full cross-faction interaction rules beyond the five allied contracts (`Freeblades`, `Dreadblades`, `Assigned Agents`, `Daemonic Pact`, `Brood Brothers Auxilia`), physical miniature sculpt bounds beyond curated hull proxies, miniature mesh parity in `ForceOrg.json`, remote multi-OS CI confirmation on the release candidate, human interactive two-PC GUI LAN walkthrough, separate-machine internet Noray validation, Drukhari/World Eaters/Death Guard declarative-rule source exclusions, human 5-round playtests, and physical gamepad checks remain open. See the [canonical roadmap](docs/project/roadmap.md), [support matrix](docs/project/support-matrix.md), [Army Builder coverage](docs/project/army-builder-coverage.md), [standard faction inventory](docs/data/standard-faction-inventory.md), and the [documentation index](docs/README.md).

## Verify changes

Requirements for project checks: Python 3.10+ and Godot 4.7.2. Python is not needed to launch the clean-checkout movement demo.

```text
python tools/verify.py --godot /path/to/godot --profile demo --network --timeout 300
python tools/verify.py --godot /path/to/godot --profile full --network --timeout 300
python tools/build_demo.py --godot /path/to/godot --timeout 300
```

The demo profile uses synthetic/offline fixtures and local loopback only. The current full profile still depends on the legacy pinned starter snapshot; it is not a Wahapedia data-source check or a rules-certification result. See [verification instructions](docs/verification/verification.md) for Windows executable paths, test isolation, timeouts, and limitations; see [latest recorded results](docs/verification/verification-results.md) for evidence and platform boundaries.

## Project map

- `scripts/edition_11/` — rules and match logic, separated from rendering where implemented.
- `scripts/main.gd` — current main scene, UI, board presentation, and network integration; gradual separation is on the [roadmap](docs/project/roadmap.md).
- `tests/` — Godot headless suites and Python tool tests.
- `tools/` — verification/build helpers and legacy data importers.
- `data/` — project-owned demo data and schema/lock files; imported third-party content is not committed.
- `docs/` — categorized guides, rule boundaries, data policy, architecture, project status, and verification. Start at [docs/README.md](docs/README.md).

## Contributing and content

Read [CONTRIBUTING.md](CONTRIBUTING.md) before changing code or rules. In particular, keep current e11 behavior separate from historical training profiles, use the local Wahapedia export as the only datasheet-data source, and do not describe partial tests as full rules or army legality certification.

The [MIT License](LICENSE) applies to the project's code and original demo content only. Warhammer 40,000 names and marks, extracted community data, and user-supplied visuals remain under their respective owners' terms; downloads do not grant redistribution rights. Third-party content is not bundled or sent to the other player.

Dataslate title-menu icons are by Lorc from [game-icons.net](https://game-icons.net/) under [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). See [icon attribution](assets/ui/icons/dataslate/ATTRIBUTION.md).
