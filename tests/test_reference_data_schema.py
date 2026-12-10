"""Schema checks for the JSON reference tables used by the M1-C static-data split.

The tables are exported from the original GDScript dictionaries with
``tools/export_reference_data.gd``. That exporter tags non-string dictionary keys
(``"@int:3"``) so the loader can restore them, and it writes plain string metadata
next to the table so the runtime loader can check provenance before trusting the
data. These checks fail the ``python`` verification step when a re-export drops a
required field, loses the provenance block or changes a value type.
"""

import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data" / "edition_11"
DATASHEET_ID = re.compile(r"^\d{9}$")
TYPED_KEY = re.compile(r"^@(?:int:-?\d+|sn:.+|bin:[0-9a-fA-F]+)$")

NECRON_TABLE = DATA / "necron_remaining_profile_data.json"
NECRON_SHEETS = DATA / "necron_source_sheets.json"
NECRON_PROVENANCE = {
    "source_book_id": "000000029",
    "source_book_version": "1.2",
    "source_scope": "Necrons-App-v1.2",
    "source_export_updated_at": "2026-10-30T22:19:16+03:00",
    "source_snapshot_id": "20261031T053336Z",
}
NECRON_SHEETS_PROVENANCE = {
    "reference_id": "necrons-e11-fixed-reference-2026-10-31-v2",
    "source_export_updated_at": "2026-10-30T22:19:16+03:00",
    "source_snapshot_id": "20261031T053336Z",
}

REQUIRED_ENTRY_FIELDS = {
    "name": str,
    "source_datasheet_id": str,
    "source_url": str,
    "source_role": str,
    "source_is_support": bool,
    "source_leader_relations": list,
    "source_leader_datasheet_ids": list,
    "source_bodyguard_datasheet_ids": list,
    "source_stratagem_ids": list,
    "supported_rule_ids": list,
    "unsupported_abilities": list,
    "pending_source_checks": list,
    "source_profile_readiness": str,
}


def iter_leaves(value, path="root"):
    if isinstance(value, dict):
        for key, item in value.items():
            yield from iter_leaves(item, "%s.%s" % (path, key))
    elif isinstance(value, list):
        for index, item in enumerate(value):
            yield from iter_leaves(item, "%s[%d]" % (path, index))
    else:
        yield path, value


def iter_keys(value, path="root"):
    if isinstance(value, dict):
        for key, item in value.items():
            yield path, key
            yield from iter_keys(item, "%s.%s" % (path, key))
    elif isinstance(value, list):
        for index, item in enumerate(value):
            yield from iter_keys(item, "%s[%d]" % (path, index))


class ReferenceDataSchemaTests(unittest.TestCase):
    def test_tables_are_plain_json_objects(self):
        files = sorted(DATA.glob("*.json"))
        self.assertTrue(files, "no reference tables found under data/edition_11")
        for path in files:
            with self.subTest(table=path.name):
                data = json.loads(path.read_text(encoding="utf-8"))
                self.assertIsInstance(data, dict)
                self.assertTrue(data, path.name + " is empty")

    def test_profile_tables_share_one_contract(self):
        tables = sorted(DATA.glob("*_profiles.json"))
        self.assertTrue(tables, "no faction profile tables found")
        for path in tables:
            with self.subTest(table=path.name):
                data = json.loads(path.read_text(encoding="utf-8"))
                self.assertIsInstance(data, dict)
                self.assertTrue(str(data.get("source_export_updated_at", "")).strip(), path.name)
                self.assertTrue(str(data.get("source_snapshot_id", "")).strip(), path.name)
                if "reference_id" in data:
                    self.assertTrue(str(data["reference_id"]).strip(), path.name)
                profiles = data.get("profiles")
                self.assertIsInstance(profiles, dict, path.name)
                self.assertTrue(profiles, path.name)
                for identity, entry in profiles.items():
                    self.assertIsInstance(entry, dict, "%s.%s" % (path.name, identity))
                    self.assertTrue(str(entry.get("name", "")).strip(), "%s.%s" % (path.name, identity))
                    self.assertRegex(
                        str(entry.get("source_datasheet_id", "")),
                        DATASHEET_ID,
                        "%s.%s" % (path.name, identity),
                    )

    def test_necron_table_records_its_provenance(self):
        self.assertTrue(NECRON_TABLE.is_file(), "necron reference table is missing")
        data = json.loads(NECRON_TABLE.read_text(encoding="utf-8"))
        for key, expected in NECRON_PROVENANCE.items():
            self.assertEqual(str(data.get(key, "")), expected, key)
        self.assertIn("profiles", data)
        self.assertIsInstance(data["profiles"], dict)

    def test_necron_profiles_keep_their_contract(self):
        data = json.loads(NECRON_TABLE.read_text(encoding="utf-8"))["profiles"]
        self.assertEqual(len(data), 19, "the local Necrons v1.2 slice has 19 remaining datasheets")
        for source, entry in data.items():
            with self.subTest(source=source):
                self.assertIsInstance(entry, dict)
                for field, expected in REQUIRED_ENTRY_FIELDS.items():
                    self.assertIn(field, entry, "%s is missing %s" % (source, field))
                    self.assertIsInstance(entry[field], expected, "%s.%s" % (source, field))
                self.assertRegex(entry["source_datasheet_id"], DATASHEET_ID)
                self.assertTrue(entry["name"].strip())

    def test_necron_source_sheets_keep_their_contract(self):
        data = json.loads(NECRON_SHEETS.read_text(encoding="utf-8"))
        for key, expected in NECRON_SHEETS_PROVENANCE.items():
            self.assertEqual(str(data.get(key, "")), expected, key)
        sheets = data.get("sheets")
        self.assertIsInstance(sheets, dict)
        self.assertEqual(len(sheets), 51, "the Necrons v1.2 sheet inventory has 51 entries")
        for slug, entry in sheets.items():
            with self.subTest(slug=slug):
                self.assertIsInstance(entry, dict)
                self.assertRegex(str(entry.get("id", "")), DATASHEET_ID)
                self.assertTrue(str(entry.get("name", "")).strip())

    def test_army_capability_specs_keep_their_contract(self):
        path = DATA / "army_capabilities_specs.json"
        self.assertTrue(path.is_file(), "construction catalog specs are missing")
        data = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(str(data.get("reference_id", "")), "mixed-core-profiles-v109-brutalis-saved-equipment")
        self.assertEqual(str(data.get("source_scope", "")), "army-capabilities-construction-catalog")
        specs = data.get("specs")
        self.assertIsInstance(specs, dict)
        self.assertEqual(len(specs), 993, "the local construction catalog has 993 specs")
        for identity, spec in specs.items():
            with self.subTest(identity=identity):
                self.assertIsInstance(spec, dict)
                self.assertTrue(str(spec.get("faction", "")).strip(), identity)
                self.assertTrue(str(spec.get("folder", "")).strip(), identity)
                self.assertIsInstance(spec.get("models", 0), int, identity)
                self.assertIn("current_reference", spec, identity)

    def test_capability_registry_keeps_its_contract(self):
        path = DATA / "capability_registry.json"
        self.assertTrue(path.is_file(), "capability registry is missing")
        data = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(str(data.get("reference_id", "")), "capability-registry-11e")
        self.assertEqual(str(data.get("source_scope", "")), "capability-registry")
        capabilities = data.get("capabilities")
        self.assertIsInstance(capabilities, dict)
        self.assertEqual(len(capabilities), 2144, "the registry tracks 2144 capabilities")
        categories = {
            "unit_ability", "faction_rule", "detachment", "stratagem",
            "enhancement", "mission", "roster", "geometry", "movement_rule",
            "transport_rule", "attack_rule",
        }
        for capability, entry in capabilities.items():
            with self.subTest(capability=capability):
                self.assertIsInstance(entry, dict)
                self.assertIn(entry.get("category"), categories, capability)
                self.assertTrue(str(entry.get("name", "")).strip(), capability)
                self.assertIsInstance(entry.get("supported"), bool, capability)

    def test_unit_ability_rules_keep_their_contract(self):
        path = DATA / "unit_ability_rules.json"
        self.assertTrue(path.is_file(), "unit ability rules are missing")
        data = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(str(data.get("reference_id", "")), "unit-ability-catalog-11e")
        self.assertEqual(str(data.get("source_scope", "")), "unit-ability-catalog")
        rules = data.get("rules")
        self.assertIsInstance(rules, dict)
        self.assertEqual(len(rules), 993, "the ability catalog has 993 identity rows")
        for identity, abilities in rules.items():
            with self.subTest(identity=identity):
                self.assertIsInstance(abilities, list, identity)
                for ability in abilities:
                    self.assertIsInstance(ability, str, identity)
                    self.assertTrue(ability.strip(), identity)

    def test_enhancement_records_keep_their_contract(self):
        path = DATA / "stormlance_enhancement_records.json"
        self.assertTrue(path.is_file(), "enhancement records are missing")
        data = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(str(data.get("reference_id", "")), "stormlance-enhancements-e11")
        records = data.get("records")
        self.assertIsInstance(records, dict)
        self.assertEqual(len(records), 93, "the Space Marine enhancement set has 93 records")
        for identity, record in records.items():
            with self.subTest(identity=identity):
                self.assertIsInstance(record, dict, identity)
                self.assertEqual(str(record.get("id", "")), identity)
                self.assertTrue(str(record.get("name", "")).strip(), identity)
                self.assertIsInstance(record.get("cost", 0), int, identity)
                self.assertTrue(str(record.get("detachment", "")).strip(), identity)

    def test_base_footprint_overrides_keep_their_contract(self):
        path = DATA / "base_footprint_overrides.json"
        self.assertTrue(path.is_file(), "base footprint overrides are missing")
        data = json.loads(path.read_text(encoding="utf-8"))
        self.assertEqual(str(data.get("reference_id", "")), "base-footprint-overrides-11e-m2a")
        self.assertEqual(str(data.get("source_scope", "")), "wahapedia-11e-exact-ovals-and-curated-hull-proxies")
        for section in ("overrides", "role_overrides"):
            entries = data.get(section)
            self.assertIsInstance(entries, dict, section)
            self.assertTrue(entries, section)
            for slug, entry in entries.items():
                with self.subTest(section=section, slug=slug):
                    self.assertIsInstance(entry, dict, slug)
                    shape = entry.get("shape")
                    self.assertIn(shape, ("oval", "hull", "circle"), slug)
                    self.assertTrue(str(entry.get("dimensions_source", "")).strip(), slug)
                    if shape in ("oval", "hull"):
                        self.assertGreater(float(entry.get("length_mm", 0.0)), 0.0, slug)
                        self.assertGreater(float(entry.get("width_mm", 0.0)), 0.0, slug)
                    else:
                        self.assertGreater(float(entry.get("diameter_mm", 0.0)), 0.0, slug)

    def test_values_stay_json_scalars(self):
        for path in sorted(DATA.glob("*.json")):
            data = json.loads(path.read_text(encoding="utf-8"))
            for location, value in iter_leaves(data):
                with self.subTest(table=path.name, path=location):
                    # null is meaningful here: a weapon characteristic that does not exist
                    # (for example melee-only "skill") is stored as null, as before the move.
                    self.assertIn(type(value), (str, int, float, bool, type(None)), location)
                    if isinstance(value, float):
                        self.assertNotEqual(value, float("inf"), location)

    def test_integer_keys_are_tagged_for_the_loader(self):
        for path in sorted(DATA.glob("*.json")):
            data = json.loads(path.read_text(encoding="utf-8"))
            for location, key in iter_keys(data):
                if not isinstance(key, str):
                    continue
                if key.startswith("@"):
                    self.assertRegex(key, TYPED_KEY, "%s.%s" % (location, key))


if __name__ == "__main__":
    unittest.main()
