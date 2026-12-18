# Battlefield Editor & Map-Object Library (M6)

Open Tabletop includes an in-game **3D Battlefield Editor** and a data-driven **Map-Object Library** for authoring, validating, saving, sharing (`.otmap`), and playing on custom 11th-edition battlefields.

## Design principles

1. **Authoritative gameplay geometry vs. visual decoration:**
   - Every placeable object in [map_object_catalog.json](../../data/battlefields/map_object_catalog.json) — the 13 legacy objects, the 8-object `armageddon` palette (7×11.5" home/expansion ruins, 8×11.5" chamfered polygon AB ruin, 6×4" generator/light corner, 10×2.5" pipe barricade, 6×2" Dense/Light barricades), plus 4 expanded thematic kit objects (`munitorum-container-5x2_5`, `crater-field-6x4`, `gothic-archway-6x4`, `promethium-silos-6x4`, 25 total) — separates its `gameplay` footprint (`bounds` / optional convex `polygon`, blocking `features` with `category: dense|light|exposed`, and elevated `surfaces`) from cosmetic `visual_props` (explicitly marked `affects_rules: false`).
   - `scripts/edition_11/` rules modules read only compiled gameplay `areas`. Changing an object's label, author metadata, `.otmap` `board_theme` (`ferrocrete_ruins`, `tactical_slate`, `ash_wastes`, `desert_outpost`, `tomb_world`), or per-piece `visual_style` (`imperial_stone`, `forged_iron`, `ashen_ruin`, `desert_sandstone`, `tomb_world`, `sector_mechanicus`) never changes the battlefield's `rules_hash`.
   - Procedural PBR battle mat (`battle_mat.gdshader`) and terrain surface (`terrain_surface.gdshader`) shaders plus procedural `ArrayMesh` architecture/props (`TerrainPropMeshes`) render crisp walls, pilasters, pipes, craters, gothic archways, tomb obelisks, and diegetic objective beacons directly from catalog semantics with zero external textures. The editor provides `Board Theme`, `Apply All`, and `Grid` (100% / 50% / Off) controls alongside `Decorations` visibility toggles.
2. **Single shared 3D renderer:**
   - Both live matches and the Battlefield Editor render through [terrain_renderer.gd](../../scripts/ui/terrain_renderer.gd) using the exact compiled convex-polygon geometry evaluated by [terrain.gd](../../scripts/edition_11/terrain.gd) for movement, cover, Hidden, Obscuring, vertical access, and 3D sightlines. Dense features render in slate-green stone, Light features in ochre/amber, merged `area_group_id` perimeters are outlined, and optional tilted territory lines are dashed.
   - Rotations accept any finite angle (`0.5°` normalization, `0–359°` Inspector SpinBox); `Q`/`E` rotate in `15°` steps and `Shift+Q`/`Shift+E` in `90°` steps. Rotated box meshes preserve their local footprint and polygon rules geometry exactly.
   - The catalog includes a `Catwalk Bridge (6x2")` elevated connector and the Armageddon kit, and the Inspector exposes exact `0–359°` rotation plus per-floor platform heights (`3"`, `6"`, `9"` presets; validated 1–12 inches) that compile into the canonical `rules_hash` and are rechecked by `BattlefieldValidator`.
3. **Self-contained saves, replays, and LAN parity:**
   - Matches started on a custom map embed the compiled gameplay terrain and `battlefield_map` definition inside the match state and seal `battlefield_rules_hash` inside `state.match_manifest`.
   - Saved matches (`MatchSave`), read-only replays (`.otreplay`), and LAN guests continue working without external `.otmap` dependencies and reject mismatched or invalid terrain configurations.

## Using the Battlefield Editor

Open **Battlefields** from the title screen's bottom toolbar (or **Open Battlefield Editor…** inside **New match → Advanced match options**).

### Controls

- **Place an object:** Choose a category (`All Terrain`, `Armageddon (11e Official)`, `Ruins (Dense)`, `Barricades (Light)`, `Wreckage & Rubble`, `Objectives`) in the left **Objects** tab, click an object, then left-click on the 3D board. Right-click or `Esc` cancels placement mode.
- **Select & move:** Left-click any placed object to select it, or drag it across the board with snap (`0.5"` or `1.0"`).
- **Rotate:** Press `Q` (`-15°`) or `E` / `R` (`+15°`), hold `Shift` for `90°` steps, use the Inspector `Rotation` SpinBox (`0–359°`), or click the `0° / 90° / 180° / 270°` quick buttons.
- **Camera:** `W/A/S/D` or Arrow keys to pan, middle-drag to orbit, mouse wheel to zoom.
- **Undo / Redo:** `Ctrl+Z` / `Ctrl+Y` (or top-bar buttons), up to 50 steps.
- **Delete:** `Delete` / `Backspace` or the Inspector **Remove** button.
- **Rules Overlay & Decorations:** Toggle **Rules Overlay** to inspect exact polygon area/feature/surface rules boundaries and blocking walls (including rotated chamfered footprints and terrain-objective outlines), and toggle **Decorations** to preview gameplay geometry with or without cosmetic trims.

### Validation gates

The right dock runs [battlefield_validator.gd](../../scripts/edition_11/battlefield_validator.gd) live on every change:

- **Hard errors (`BLOCKED`, prevents match start and `.otmap` export):**
  - Unknown catalog ID, invalid non-finite rotation, duplicate object UID, or > 64 objects.
  - Footprint extends outside the board (`60×44"` for Hammer and Anvil / Dawn of War, `43×43"` for Incursion Sandbox).
  - Overlapping `dense` footprints or intersecting solid blocking walls (`blocks_end: true`).
  - Solid wall or barricade (`blocks_end: true`) overlapping the `1.5"` center clearance radius of any official objective anchor (Terrain Area mats themselves are allowed to enclose objectives); two dense areas sharing the same non-empty `area_group_id` may touch along their merged seam, while literal wall overlaps still fail.
  - Solid terrain obstructing more than 60% of a deployment zone.
- **Warnings (`PLAYABLE WITH WARNINGS`):**
  - Narrow corridor (`< 4.5"`) between tall blocking walls.
  - Asymmetry when a symmetry mode (`rotational_180`, `mirror_x`, `mirror_z`) is enabled.
  - Overall terrain coverage below 8% or above 45%.

Click any issue row in the **Rules Validation** list to select the offending object and focus the camera on it.

## `.otmap` Storage & Sharing

- Local maps are stored as formatted JSON under `user://battlefields/<slug>.otmap` with atomic `.tmp` + `.bak` writes via [battlefield_library.gd](../../scripts/battlefield_library.gd) (512 KiB max).
- Use **Export `.otmap`** and **Import `.otmap`** to share maps out of band.
- Only validated maps with compatible Chapter Approved deployment geometry (any of the six 60×44" CA maps) appear in **New match → 11e Event Companion / Custom terrain** as `[Custom] <Name>`. The grouped **Clone built-in preset** picker exposes all 52 official v2 boards (15 Event Companion mirror boards + 30 asymmetric cross-pair boards covering all 45 Force Disposition matrix cells across Take & Hold, Purge the Foe, Disruption, Reconnaissance and Priority Assets, the six official deployment-map layouts, and `skirmish-incursion-dense-v2`) plus the legacy `v1` proxies for comparison.
