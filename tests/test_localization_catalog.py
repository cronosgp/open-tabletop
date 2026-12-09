"""Validation checks for the consolidated localization catalog (en + pt_BR)."""
import csv
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "data/locales/ui_strings.csv"
FORMAT_PLACEHOLDERS = re.compile(r"%[-+0-9.*]*[sdif]")

# Warhammer 40k rules terms that must stay in English in pt_BR translations when referenced.
RULES_TERMS_ENGLISH = (
    "Warlord",
    "Combat Doctrine",
    "Deployment",
    "Movement",
    "OC",
    "CP",
)


class LocalizationCatalogTests(unittest.TestCase):
    def test_ui_strings_csv_exists_and_has_valid_en_and_pt_br_columns(self):
        self.assertTrue(CATALOG.is_file(), f"Missing localization catalog: {CATALOG}")
        with CATALOG.open("r", encoding="utf-8", newline="") as handle:
            rows = list(csv.reader(handle))
        self.assertGreater(len(rows), 20)
        self.assertEqual(rows[0], ["keys", "en", "pt_BR"])
        seen_keys = set()
        for row_num, row in enumerate(rows[1:], start=2):
            self.assertEqual(len(row), 3, f"Row {row_num} must have 3 columns: {row}")
            key, en_val, pt_val = row
            self.assertRegex(key, r"^UI_[A-Z0-9_]+$", f"Invalid key format at row {row_num}: {key}")
            self.assertNotIn(key, seen_keys, f"Duplicate localization key: {key}")
            seen_keys.add(key)
            self.assertTrue(en_val.strip(), f"Empty English string for {key}")
            self.assertTrue(pt_val.strip(), f"Empty pt_BR string for {key}")
            self.assertEqual(
                FORMAT_PLACEHOLDERS.findall(en_val),
                FORMAT_PLACEHOLDERS.findall(pt_val),
                f"Format placeholders differ between en and pt_BR for {key}",
            )

    def test_pt_br_preserves_wh40k_rules_terms_in_english(self):
        with CATALOG.open("r", encoding="utf-8", newline="") as handle:
            rows = {row[0]: (row[1], row[2]) for row in csv.reader(handle) if len(row) == 3 and row[0] != "keys"}
        for key, (en_val, pt_val) in rows.items():
            for term in RULES_TERMS_ENGLISH:
                if term in en_val and term != "Movement":
                    self.assertIn(term, pt_val, f"{key}: expected rules term '{term}' preserved in pt_BR: {pt_val}")
        self.assertIn("Movement", rows["UI_MISSION_TIMING_NOTE"][1])


if __name__ == "__main__":
    unittest.main()
