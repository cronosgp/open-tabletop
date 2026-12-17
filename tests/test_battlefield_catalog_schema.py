"""Schema and geometry-separation checks for data/battlefields/map_object_catalog.json."""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "data/battlefields/map_object_catalog.json"
VALID_ID = re.compile(r"^[a-z0-9][a-z0-9_-]*$")


class BattlefieldCatalogSchemaTests(unittest.TestCase):
    def test_catalog_exists_and_separates_rules_from_visual_props(self):
        self.assertTrue(CATALOG.is_file(), f"Missing catalog: {CATALOG}")
        doc = json.loads(CATALOG.read_text(encoding="utf-8"))
        self.assertEqual(doc.get("format"), "opentabletop-map-object-catalog-v1")
        self.assertEqual(doc.get("schema_version"), 1)
        objects = doc.get("objects", [])
        self.assertIsInstance(objects, list)
        self.assertGreaterEqual(len(objects), 10)

        seen_ids = set()
        for obj in objects:
            obj_id = obj.get("id", "")
            self.assertRegex(obj_id, VALID_ID)
            self.assertNotIn(obj_id, seen_ids)
            seen_ids.add(obj_id)
            self.assertIn(obj.get("palette_group"), ("ruins", "barricades", "wreckage", "objectives", "armageddon"))
            self.assertIn(obj.get("category"), ("dense", "light", "exposed"))
            footprint = obj.get("footprint", [])
            self.assertEqual(len(footprint), 2)
            self.assertGreater(footprint[0], 0)
            self.assertGreater(footprint[1], 0)

            gameplay = obj.get("gameplay", {})
            self.assertEqual(gameplay.get("category"), obj.get("category"))
            bounds = gameplay.get("bounds", [])
            self.assertEqual(len(bounds), 4)
            self.assertGreater(bounds[2], 0)
            self.assertGreater(bounds[3], 0)

            features = gameplay.get("features", [])
            self.assertIsInstance(features, list)
            for feat in features:
                fb = feat.get("bounds", [])
                self.assertEqual(len(fb), 4)
                self.assertGreater(fb[2], 0)
                self.assertGreater(fb[3], 0)
                self.assertGreater(feat.get("height", 0), 0)
                self.assertIsInstance(feat.get("blocks_end"), bool)

            for surf in gameplay.get("surfaces", []):
                sb = surf.get("bounds", [])
                self.assertEqual(len(sb), 4)
                self.assertGreater(sb[2], 0)
                self.assertGreater(sb[3], 0)
                self.assertGreater(surf.get("elevation", 0), 0)
                for idx in surf.get("access_features", []):
                    self.assertGreaterEqual(idx, 0)
                    self.assertLess(idx, len(features))

            for prop in obj.get("visual_props", []):
                self.assertIs(prop.get("affects_rules"), False, f"{obj_id} visual_prop must explicitly set affects_rules=false")
                pb = prop.get("bounds", [])
                self.assertEqual(len(pb), 4)
                self.assertGreater(pb[2], 0)
                self.assertGreater(pb[3], 0)
                self.assertGreater(prop.get("height", 0), 0)


if __name__ == "__main__":
    unittest.main()
