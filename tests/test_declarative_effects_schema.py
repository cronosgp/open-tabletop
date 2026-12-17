"""Schema validation for data/edition_11/declarative_effects.json (v2, item #2)."""
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ALLOWED_TRIGGERS = {
    "hit_modifier", "wound_modifier", "ap_modifier", "grant_keyword",
    "hit_reroll", "wound_reroll", "move_bonus", "oc_bonus", "fnp_grant",
    "strength_modifier", "attacks_modifier", "damage_modifier",
    "critical_hit_threshold", "defender_hit_modifier",
    "defender_wound_modifier", "defender_ap_modifier",
}
ALLOWED_CONDITIONS = {
    "attacker_keywords", "target_keywords", "melee_only", "ranged_only",
    "charged_this_turn", "remained_stationary", "within_range_inches",
    "target_on_objective", "target_below_half_strength", "detachment_id",
    "set_up_this_turn", "advanced_this_turn", "moved_this_turn",
    "attacker_below_half_strength", "attacker_below_starting_strength",
    "attacker_at_starting_strength", "attacker_not_battle_shocked",
    "target_battle_shocked", "attacker_on_objective",
    "attacker_in_terrain_area", "target_in_terrain_area",
    "datasheet_slug", "target_datasheet_slug", "weapon_keywords",
    "weapon_range_profile", "target_has_keyword", "attacker_has_keyword",
    "attacker_keywords_all", "attacker_tags_any", "attacker_model_tags_any",
    "attacker_not_allied", "target_within_squad_distance_inches",
    "active_dread_ability",
    "any_of", "none_of", "phase", "attacker_model_keywords_all",
    "attacker_keywords_none", "normal_moved_this_turn", "disembarked_this_turn",
    "deep_strike_setup_this_turn", "target_visible",
    "target_at_or_below_half_strength", "attacker_wholly_in_power_matrix",
    "attacker_wholly_in_hallowed_ground", "attacker_wholly_in_flow_of_magic",
}
INT_TRIGGERS = {
    "hit_modifier", "wound_modifier", "ap_modifier", "move_bonus", "oc_bonus",
    "fnp_grant", "strength_modifier", "attacks_modifier", "damage_modifier",
    "critical_hit_threshold", "defender_hit_modifier",
    "defender_wound_modifier", "defender_ap_modifier",
}
REROLL_TRIGGERS = {"hit_reroll", "wound_reroll"}
ALLOWED_STATUSES = {"pilot", "authoritative"}


class DeclarativeEffectsSchemaTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = json.loads((ROOT / "data/edition_11/declarative_effects.json").read_text(encoding="utf-8"))

    def test_schema_version_and_provenance(self):
        self.assertEqual(self.data.get("schema_version"), 2)
        self.assertIn("provenance", self.data)
        self.assertEqual(self.data["provenance"].get("edition"), "11e")

    def test_pilot_catalog_size_and_faction_spread(self):
        effects = self.data["effects"]
        self.assertGreaterEqual(len(effects), 42)
        factions = {e["faction"] for e in effects}
        self.assertGreaterEqual(len(factions), 19)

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
                self.assertIn(effect.get("status", "pilot"), ALLOWED_STATUSES)
                if effect["trigger"] in INT_TRIGGERS:
                    self.assertIsInstance(effect.get("value"), int)
                elif effect["trigger"] in REROLL_TRIGGERS:
                    self.assertIn(effect.get("value"), {"ones", "failed", "all", "none"})
                elif effect["trigger"] == "grant_keyword":
                    self.assertIsInstance(effect.get("value"), str)
                self._assert_condition_keys(effect.get("conditions", {}))

    def _assert_condition_keys(self, conditions):
        for key, value in conditions.items():
            self.assertIn(key, ALLOWED_CONDITIONS)
            if key in ("any_of", "none_of"):
                self.assertIsInstance(value, list)
                self.assertTrue(value)
                for group in value:
                    self.assertIsInstance(group, dict)
                    self._assert_condition_keys(group)

    def test_approximation_and_subset_notes_stay_pilot(self):
        for effect in self.data["effects"]:
            note = effect.get("note", "")
            if note.startswith("Approx") or note.startswith("Subset"):
                with self.subTest(descriptor=effect.get("id")):
                    self.assertEqual(effect.get("status", "pilot"), "pilot")

    def test_all_catalog_descriptors_are_authoritative_exact_clauses(self):
        self.assertEqual(len(self.data["effects"]), 50)
        for effect in self.data["effects"]:
            with self.subTest(descriptor=effect.get("id")):
                self.assertEqual(effect.get("status"), "authoritative")
                self.assertNotIn("note", effect)

    def test_wave1_promoted_authoritative_descriptors_are_exact(self):
        by_id = {e["id"]: e for e in self.data["effects"]}
        for descriptor_id in (
            "freeblade-fnp", "techpriest-fnp", "cyberpsalm-move", "cyberpsalm-oc",
            "renegade-raiders-ap", "destroy-daemonic-hit-reroll",
            "destroy-daemonic-wound-reroll", "farseekers-hit",
            "hearthguard-wound-reroll", "ambush-hit-reroll",
            "subterranean-hit-reroll", "crusher-hit", "crusher-wound",
            "crusher-oc", "bridgehead-hit", "moritoi-oc",
            "moritoi-wound-reroll", "moritoi-hit-reroll",
            "honoured-wound-reroll", "ironclad-hit-reroll",
            "ceramite-wound-reroll", "killer-hit-reroll",
            "killer-wound-reroll", "martyrs-hit", "martyrs-wound",
            "tyrannical-oc", "rapid-takeover-oc", "war-horde-sustained",
            "dominus-hit", "harbingers-wound", "hammer-move", "sanctic-move",
            "retaliation-ap", "retaliation-strength",
            "brotherhood-hit-reroll", "brotherhood-wound-reroll",
            "warpbane-hit-reroll", "warpbane-hit-reroll-full",
            "gravis-hit", "canoptek-hit-reroll", "canoptek-hit-reroll-full",
            "loci-oc", "wreckas-hit-reroll", "flow-wound-reroll",
            "flow-wound-bonus", "defend-hit", "mechanised-hit-reroll",
            "mechanised-wound-reroll", "murdertalon-hit-battleshocked",
            "murdertalon-hit-belowhalf",
        ):
            with self.subTest(descriptor=descriptor_id):
                self.assertEqual(by_id[descriptor_id].get("status"), "authoritative")
                self.assertNotIn("note", by_id[descriptor_id])
        self.assertEqual(by_id["destroy-daemonic-hit-reroll"]["conditions"]["detachment_id"], "ordo-malleus-daemon-hunters")
        self.assertEqual(by_id["destroy-daemonic-hit-reroll"]["detachment_id"], "ordo-malleus-daemon-hunters")

    def test_all_plan_triggers_and_conditions_supported(self):
        triggers = {e["trigger"] for e in self.data["effects"]}
        self.assertTrue({
            "hit_modifier", "wound_modifier", "ap_modifier", "grant_keyword",
            "hit_reroll", "wound_reroll", "move_bonus", "oc_bonus", "fnp_grant",
        }.issubset(triggers))
        all_conditions = set()
        for effect in self.data["effects"]:
            all_conditions.update(effect.get("conditions", {}).keys())
        self.assertTrue(all_conditions.issubset(ALLOWED_CONDITIONS))


if __name__ == "__main__":
    unittest.main()
