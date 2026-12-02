# Reference data tables

Status: **in progress (M1-C)**. Four tables under `data/edition_11/` are JSON-backed today
(`space_marines_reference_profiles.json`, `necron_remaining_profile_data.json`,
`necron_source_sheets.json`, and the older `space_marines_transport_profiles.json`); the
remaining per-faction profile builders in `scripts/edition_11/current_reference_*_profiles.gd`
are migrated one at a time with the same exporter and checks.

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
  value types for every file under `data/edition_11`.
- The Godot suites that assert datasheet facts continue to run against the loaded tables
  (`test_necron_*`, `test_saved_armies`, `test_prepared_match`, and the catalog suites).
