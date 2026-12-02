# Reference data tables

Status: **complete for the profile, capability and ability tables (M1-C)**. Every prominent
static table now loads its data from `data/edition_11/*.json`:

| Table | Source module | Entries |
|---|---|---|
| `space_marines_full_profiles.json` | `current_reference_marine_profiles.gd` | 185 (base + Legends + chapter vehicles + transports) |
| `necron_remaining_profile_data.json` | `current_reference_necron_remaining_profiles.gd` | 19 |
| `necron_core_reference_profiles.json` | `current_reference_necron_profiles.gd` | 34 |
| `necron_source_sheets.json` | `current_reference_necron_profiles.gd` | 51 sheets |
| `orks_reference_profiles.json` / `orks_remaining_reference_profiles.json` | `current_reference_orks*_profiles.gd` | 27 / 27 |
| `genestealer_cults_reference_profiles.json` | `current_reference_genestealer_cults_profiles.gd` | 24 |
| `votann_reference_profiles.json` | `current_reference_votann_profiles.gd` | 22 |
| `emperors_children_reference_profiles.json` | `current_reference_emperors_children_profiles.gd` | 23 |
| `adeptus_custodes_reference_profiles.json` | `current_reference_adeptus_custodes_profiles.gd` | 27 |
| `grey_knights_reference_profiles.json` | `current_reference_grey_knights_profiles.gd` | 25 |
| `drukhari_reference_profiles.json` | `current_reference_drukhari_profiles.gd` | 23 |
| `imperial_knights_reference_profiles.json` + `imperial_knights_companion_profiles.json` | `current_reference_imperial_knights_profiles.gd` | 12 + 1 companion |
| `chaos_knights_reference_profiles.json` | `current_reference_chaos_knights_profiles.gd` | 11 |
| `stormlance_enhancement_records.json` | `stormlance_enhancements.gd` | 58 enhancement records |
| `army_capabilities_specs.json` | `army_capabilities.gd` | 458 construction specs |
| `capability_registry.json` | `capabilities.gd` | 647 capabilities |
| `unit_ability_rules.json` | `unit_ability_catalog.gd` | 458 identity→ability rows |
| `space_marines_transport_profiles.json` | `current_reference_marine_profiles.gd` | transport set (pre-existing) |

The builder-style modules dropped to roughly 50–130 lines each (about 1,160 lines total for
the eleven files above, down from roughly 5,700).

## Why

Large static profile dictionaries are data, not code. Keeping them as GDScript literals
makes the rules modules thousands of lines long and hides provenance inside source files
that are otherwise logic. M1-C moves those tables into schema-checked data files while
keeping the runtime API unchanged.

## Shape

`data/edition_11/*.json` holds the tables. Each file that the gameplay code depends on
records the identity of the local Wahapedia extraction it was derived from:

```json
{
  "source_book_id": "000000029",
  "source_book_version": "1.2",
  "source_scope": "Necrons-App-v1.2",
  "source_export_updated_at": "2026-10-30T22:19:16+03:00",
  "source_snapshot_id": "20261031T053336Z",
  "profiles": { "annihilation-barge": { "name": "Annihilation Barge", "...": "..." } }
}
```

The loader refuses data whose metadata does not match the constants declared next to it,
so a stale or substituted file fails closed instead of silently serving different rules
facts. The data is still project-generated transcription of the local snapshot; the
snapshot itself and raw CSV exports remain outside Git.

## Exporting

`tools/export_reference_data.gd` dumps one dictionary constant from a GDScript definition
and, optionally, wraps it with provenance metadata:

```powershell
git show HEAD:scripts/edition_11/current_reference_necron_remaining_profiles.gd > $env:TEMP\consts.gd
# write the file as UTF-8 under scripts/edition_11/ before loading it
godot --headless --path . --script tools/export_reference_data.gd -- `
  res://scripts/edition_11/<consts>.gd SOURCE_PROFILE_DATA `
  res://data/edition_11/necron_remaining_profile_data.json `
  profiles source_book_id=000000029 source_book_version=1.2 `
  source_export_updated_at=2026-10-30T22:19:16+03:00 source_snapshot_id=20261031T053336Z
```

Run the export only when the local extraction is re-imported. Afterwards run
`python -m unittest tests.test_reference_data_schema -v`.

## Loading

`scripts/edition_11/reference_data.gd` normalizes a parsed table back to the types the
GDScript literals had:

- JSON has no integer type, so whole floats are converted back to `int`. This keeps string
  formatting and array indexing identical to the previous literals.
- JSON float parsing in Godot is not bit-exact, so floats travel as `"@bin:"` plus the
  hex-encoded `var_to_bytes` payload. The loader decodes them back to the exact double.
  Without this, `1.1811023622047245` came back one ULP away and changed derived values.
- JSON keys are strings, so the exporter tags non-string dictionary keys (`{1: 360}` becomes
  `"@int:1"`, StringName keys become `"@sn:..."`). The loader converts them back. Plain
  strings that start with `@` are escaped as `"@str:..."` so the tags stay unambiguous.
- `null` is preserved; it means the same as before the move (for example a melee-only
  weapon profile has no `skill` characteristic).

The runtime API is unchanged: for example `CurrentNecronsRemaining.SOURCE_PROFILE_DATA`,
`profile(source)` and `catalog()` still behave as before, and callers do not know whether a
table comes from a literal or a JSON file.

## Verification

- `tests/test_reference_data_schema.py` checks provenance metadata, required fields and
  value types for every file under `data/edition_11`, plus one shared contract for all
  `*_profiles.json` tables (provenance, non-empty `profiles`, `name` and a 9-digit
  `source_datasheet_id` per entry).
- The Godot suites that assert datasheet facts continue to run against the loaded tables
  (`test_necron_*`, `test_orks_batch*`, the per-faction suites such as
  `test_adeptus_custodes`, `test_leagues_of_vottan`, `test_imperial_knights`,
  `test_saved_armies`, `test_prepared_match`).

## Migrating another module

1. Export the table from the committed builder (the exporter can call a static function):
   `godot --headless --path . --script tools/export_reference_data.gd -- <temp script> <function|const> <json> profiles key=value…`
2. Replace the builder with a loader that checks `reference_id`,
   `source_export_updated_at` and `source_snapshot_id`, then returns
   `ReferenceData.normalize(table)`.
3. Keep private helpers that tests call directly (for example Imperial Knights
   `_titanic_feet()`); remove only helpers with no remaining reference anywhere in
   `scripts/` or `tests/`.
4. Run the faction's Godot suites, `python -m unittest tests.test_reference_data_schema`,
   and `tools/verify.py` before committing.

### Aliases that cannot stay `const`

A few modules re-exported migrated tables as constants (for example
`unit_abilities.gd` had `const RULES := AbilityCatalog.RULES`). A runtime-loaded table
cannot feed a `const`, so those aliases become a `static var` initialised in
`_static_init()`. Search for `^const .*\.<TABLE>` before migrating a table that other
modules alias.

### Not migrated, and why

`faction_registry.gd` `MODULES` stays a GDScript static var rather than JSON: each entry
holds preloaded script references (`equipment_adapter`, `rules_handler`) and the Space
Marines enhancement records it embeds, so serialising it would replace module wiring with
paths and ids. It is a registry, not a data table.

The remaining dictionaries in rule modules are small per-faction tables (measured with a
literal scanner): faction `DETACHMENTS` 83–132 lines, faction `STRATAGEMS` 50–64 lines,
`leader_catalog.gd` `ATTACHMENTS` 76 lines, `marine_leader_links.gd` `CHAPTER_TARGETS`
54 lines, `reanimation_protocols.gd` `PROFILE_MODEL_COUNTS` 53 lines, and
`current_reference_orks_profiles.gd` `SOURCE_SHEETS` 56 lines. Moving those to JSON would
add roughly as many loader lines as it removes; they stay with their owning rule module
unless they grow.
