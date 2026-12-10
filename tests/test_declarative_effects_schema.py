"""Schema validation for data/edition_11/declarative_effects.json (item #2)."""
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ALLOWED_TRIGGERS = {
    "hit_modifier", "wound_modifier", "ap_modifier", "grant_keyword",
    "hit_reroll", "wound_reroll", "move_bonus", "oc_bonus", "fnp_grant",
}
ALLOWED_CONDITIONS = {
    "attacker_keywords", "target_keywords", "melee_only", "ranged_only",
    "charged_this_turn", "remained_stationary", "within_range_inches",
    "target_on_objective", "target_below_half_strength", "detachment_id",
}
INT_TRIGGERS = {"hit_modifier", "wound_modifier", "ap_modifier", "move_bonus", "oc_bonus", "fnp_grant"}
REROLL_TRIGGERS = {"hit_reroll", "wound_reroll"}


class DeclarativeEffectsSchemaTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads((ROOT / "data/edition_11/declarative_effects.json").read_text(encoding="utf-8"))

    def test_schema_version_and_provenance(self):
        self.assertEqual(self.data.get("schema_version"), 1)
        self.assertIn("provenance", self.data)
        self.assertEqual(self.data["provenance"].get("edition"), "11e")

    def test_pilot_catalog_size_and_faction_spread(self):
        effects = self.data["effects"]
        self.assertGreaterEqual(len(effects), 15)
        factions = {e["faction"] for e in effects}
        self.assertGreaterEqual(len(factions), 5)

    def test_descriptors_well_formed(self):
        ids = set()
        for effect in self.data["effects"]:
            with self.subTest(descriptor=effect.get("id")):
                self.assertTrue(effect.get("id"))
                self.assertNotIn(effect["id"], ids)
                ids.add(effect["id"])
                self.assertTrue(effect.get("source_id"))
                self.assertTrue(effect.get("label"))
                self.assertIn(effect.get("trigger"), ALLOWED_TRIGGERS)
                if effect["trigger"] in INT_TRIGGERS:
                    self.assertIsInstance(effect.get("value"), int)
                elif effect["trigger"] in REROLL_TRIGGERS:
                    self.assertIn(effect.get("value"), {"ones", "failed", "all", "none"})
                elif effect["trigger"] == "grant_keyword":
                    self.assertIsInstance(effect.get("value"), str)
                for key in effect.get("conditions", {}):
                    self.assertIn(key, ALLOWED_CONDITIONS)

    def test_all_plan_triggers_covered(self):
        triggers = {e["trigger"] for e in self.data["effects"]}
        self.assertTrue({
            "hit_modifier", "wound_modifier", "ap_modifier", "grant_keyword",
            "hit_reroll", "wound_reroll", "move_bonus", "oc_bonus", "fnp_grant",
        }.issubset(triggers))


if __name__ == "__main__":
    unittest.main()
