# Battlefield Editor & Map-Object Library (M6)

Open Tabletop includes an in-game **3D Battlefield Editor** and a data-driven **Map-Object Library** for authoring, validating, saving, sharing (`.otmap`), and playing on custom 11th-edition battlefields.

## Design principles

1. **Authoritative gameplay geometry vs. visual decoration:**
   - Every placeable object in [map_object_catalog.json](../../data/battlefields/map_object_catalog.json) separates its `gameplay` footprint (`bounds`, blocking `features`, and elevated `surfaces`) from cosmetic `visual_props` (explicitly marked `affects_rules: false`).
   - `scripts/edition_11/` rules modules read only compiled gameplay `areas`. Changing an object's label, author metadata, or `visual_style` (`imperial_stone`, `forged_iron`, `ashen_ruin`, `desert_sandstone`) never changes the battlefield's `rules_hash`.
2. **Single shared 3D renderer:**
   - Both live matches and the Battlefield Editor render through [terrain_renderer.gd](../../scripts/ui/terrain_renderer.gd) using the exact compiled `Rect2` geometry evaluated by [terrain.gd](../../scripts/edition_11/terrain.gd) for movement, cover, Hidden, Obscuring, vertical access, and 3D sightlines.
   - Rotations are orthogonal (`0° / 90° / 180° / 270°`) so placed terrain footprints stay exact axis-aligned rectangles matching the rules engine 1:1.
3. **Self-contained saves, replays, and LAN parity:**
   - Matches started on a custom map embed the compiled gameplay terrain and `battlefield_map` definition inside the match state and seal `battlefield_rules_hash` inside `state.match_manifest`.
   - Saved matches (`MatchSave`), read-only replays (`.otreplay`), and LAN guests continue working without external `.otmap` dependencies and reject mismatched or invalid terrain configurations.

## Using the Battlefield Editor

Open **Battlefields** from the title screen's bottom toolbar (or **Open Battlefield Editor…** inside **New match → Advanced match options**).

### Controls

- **Place an object:** Choose a category (`Ruins`, `Barricades`, `Wreckage`, `Objectives`) in the left **Objects** tab, click an object, then left-click on the 3D board. Right-click or `Esc` cancels placement mode.
- **Select & move:** Left-click any placed object to select it, or drag it across the board with snap (`0.5"` or `1.0"`).
- **Rotate:** Press `Q` (`-90°`) or `E` / `R` (`+90°`), or click `0° / 90° / 180° / 270°` in the right Inspector.
- **Camera:** `W/A/S/D` or Arrow keys to pan, middle-drag to orbit, mouse wheel to zoom.
- **Undo / Redo:** `Ctrl+Z` / `Ctrl+Y` (or top-bar buttons), up to 50 steps.
- **Delete:** `Delete` / `Backspace` or the Inspector **Remove** button.
- **Rules Overlay & Decorations:** Toggle **Rules Overlay** to inspect exact `Rect2` rules boundaries and blocking walls, and toggle **Decorations** to preview gameplay geometry with or without cosmetic trims.

### Validation gates

The right dock runs [battlefield_validator.gd](../../scripts/edition_11/battlefield_validator.gd) live on every change:

- **Hard errors (`BLOCKED`, prevents match start and `.otmap` export):**
  - Unknown catalog ID, invalid rotation, duplicate object UID, or > 64 objects.
  - Footprint extends outside the board (`60×44"` for Hammer and Anvil / Dawn of War, `43×43"` for Incursion Sandbox).
  - Overlapping `dense` footprints or intersecting solid blocking walls (`blocks_end: true`).
  - Solid wall or barricade overlapping any official objective area (checked across both 1-central and 2-central D6 configurations).
  - Solid terrain obstructing more than 60% of a deployment zone.
- **Warnings (`PLAYABLE WITH WARNINGS`):**
  - Narrow corridor (`< 4.5"`) between tall blocking walls.
  - Asymmetry when a symmetry mode (`rotational_180`, `mirror_x`, `mirror_z`) is enabled.
  - Overall terrain coverage below 8% or above 45%.

Click any issue row in the **Rules Validation** list to select the offending object and focus the camera on it.

## `.otmap` Storage & Sharing

- Local maps are stored as formatted JSON under `user://battlefields/<slug>.otmap` with atomic `.tmp` + `.bak` writes via [battlefield_library.gd](../../scripts/battlefield_library.gd) (512 KiB max).
- Use **Export `.otmap`** and **Import `.otmap`** to share maps out of band.
- Only validated maps with compatible `hammer-and-anvil` or `dawn-of-war` deployment geometry appear in **New match → 11e Event Companion / Custom terrain** as `[Custom] <Name>`.
