# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-18 (Early Access Candidate)

First public Early Access desktop release targeting **Warhammer 40,000 11th edition** (pending final human 5-round playtests, two-PC interactive GUI LAN walkthrough, and remote CI confirmation before tagging `v0.1.0`). See [support-matrix.md](docs/project/support-matrix.md) and [QUICKSTART.md](QUICKSTART.md) for verified scope and known boundaries.

### Added

- **23-Faction Standard 11e Catalog & Army Builder:** Consolidated local runtime catalog with `992` selectable profiles across all `23 / 23` standard factions (`>= 2` detachments per faction, `548 / 548` source-reviewed saved-equipment schemas, `444` fixed-equipment profiles), full 11e Army Legality enforcement (`ArmyLegality`), multi-detachment DP composition (`DetachmentState`), 5 core allied contracts (`Freeblades`, `Dreadblades`, `Assigned Agents`, `Daemonic Pact`, `Brood Brothers Auxilia`) plus 9 detachment-scoped ally pools, `.otlist` portable export/import, and fail-closed BattleScribe / New Recruit roster import (`RosterExchange`).
- **Classic Formations & Curated Battles:** `classic-formations-11e-v1` catalog with 8 starter patrols, 27 classic Incursion formations across all 23 factions + 5 Space Marine Chapter forces, 10 Strike Force (2,000 pt) multi-detachment formations, and 18 curated battles launchable directly in Solo vs AI or Hot-Seat.
- **5-Phase Authoritative 11e Combat & Core Rules:** Command, Movement, Shooting, Charge, and Fight progression; oval bases (`BaseGeometry`), labelled curated hull proxies with multi-part `sub_volumes`, 11e Pivot Values, vertical climbing/catwalk traversal, elevated 3D LOS, structured `Plunging Fire`, layered `ModifierPipeline` with explainable combat previews, and `EffectDescriptorEngine` (50/50 authoritative schema v2 descriptors).
- **Chapter Approved 2026–27 Missions & Official 11e Boards:** Exact `5×5` Force Disposition matrix (`25 / 25` primary cards), simultaneous sealed selection, Tactical Secondary deck & Fixed pairs, all 6 Chapter Approved deployment maps, 5 Mission Deck Twists + Underdog CP, and 52 Wave 3 official boards (`official_11e_boards.json`).
- **3D Battlefield Editor & PBR Table Visuals:** Standalone `.otmap` editor with 25 catalog objects, arbitrary-angle convex polygons, configurable 3/6/9" platform heights, live rules validation, 50-step Undo/Redo, symmetry tools, procedural PBR battle mat shaders & architectural terrain props, procedural role-distinct 3D miniature silhouettes, and optional local `ForceOrg.json` + async `.scn` visual loading.
- **Live Faction Actions & Honest Disclosure:** Unified `FactionInteractiveActions` dispatcher wired across all 23 factions and `FactionActionsPanel`, clearly flagging generic recorded-only cards as **`Log only`** so players never confuse CP-logged cards with automated effects.
- **Multiplayer, Solo AI, Saves & Replays:** Deterministic 5-round `SoloAiController` (off-thread `WorkerThreadPool` planning), direct ENet LAN with UDP discovery, mid-decision reconnect & seat release, up to 4 Spectators, Chess Clock, Match Chat & 3D board pings, **Experimental Online (Room Code)** via bring-your-own Noray server, versioned `MatchSave` slots with `.bak` recovery, and `.otreplay` playback.
- **Accessibility, Localization & Diagnostics:** Night-mode slate/gold UI design system, `en` and `pt_BR` localization (`373` keys, `100%`), UI scaling, Reduced motion toggle, procedural audio mixer, `CapabilityInspector`, `F3` perf overlay, `F12` allowlisted bug-report ZIP bundler, and reproducible Windows/Linux/macOS release packaging (`SIL OFL 1.1` and `CC BY 3.0` attributions included).

### Known Early Access Boundaries

- Unsigned binaries (`SHA256SUMS` provided; Windows SmartScreen / macOS Gatekeeper notice documented in [QUICKSTART.md](QUICKSTART.md)).
- Online (Room Code) is labeled Experimental (no bundled default Noray relay; real-NAT separate-machine Docker validation open).
- Physical gamepad hardware pass, human 5-round playtests (`>= 3`), and human interactive two-PC GUI LAN walkthrough remain open external sign-off gates (`v0.1.0` checklist).
- Arbitrary local `ForceOrg.json` meshes are never raycast for LOS (`exact-mesh-visibility` intentionally blocked for LAN determinism).
