"""Schema and provenance checks for data/edition_11/classic_formations.json.

Every formation slug, model size and battle reference is cross-checked
against the consolidated local runtime catalog (army_capabilities_specs.json
plus the per-faction *_reference_profiles.json tables). Equipment-inclusive
point totals are enforced by the Godot suite (tests/test_classic_formations.gd);
this suite asserts the base points_by_models totals fit the tier limits.
"""

import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data" / "edition_11"
CATALOG = DATA / "classic_formations.json"


def _load_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def _points_by_models(profile):
    source = profile.get("source_roster_points", profile)
    if not isinstance(source, dict):
        source = profile
    raw = source.get("points_by_models", profile.get("points_by_models", {}))
    result = {}
    if isinstance(raw, dict):
        for key, value in raw.items():
            text = str(key)
            if text.startswith("@int:"):
                text = text[len("@int:"):]
            try:
                result[int(text)] = int(value)
            except (TypeError, ValueError):
                continue
    return result


class ClassicFormationsSchemaTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = _load_json(CATALOG)
        cls.specs = _load_json(DATA / "army_capabilities_specs.json")["specs"]
        cls.profiles = {}
        for path in sorted(DATA.glob("*.json")):
            try:
                document = _load_json(path)
            except (OSError, ValueError):
                continue
            if not isinstance(document, dict):
                continue
            profiles = document.get("profiles")
            if isinstance(profiles, dict):
                for slug, profile in profiles.items():
                    if isinstance(profile, dict) and slug not in cls.profiles:
                        cls.profiles[slug] = profile
        cls.formations = cls.catalog.get("formations", [])
        cls.battles = cls.catalog.get("battles", [])
        cls.by_id = {item.get("id"): item for item in cls.formations if isinstance(item, dict)}
        cls.boards_doc = _load_json(ROOT / "data" / "battlefields" / "official_11e_boards.json")
        cls.boards = {item.get("id"): item for item in cls.boards_doc.get("boards", []) if isinstance(item, dict)}

    def _construction_sizes(self, slug, profile):
        spec = self.specs.get(slug, {})
        declared = spec.get("construction_model_sizes")
        if isinstance(declared, list) and declared:
            points = _points_by_models(profile)
            return {int(size) for size in declared if int(size) in points}
        return set(_points_by_models(profile).keys())

    def test_catalog_structure_and_provenance(self):
        self.assertEqual(self.catalog.get("schema_version"), 1)
        self.assertEqual(self.catalog.get("catalog_id"), "classic-formations-11e-v1")
        provenance = self.catalog.get("provenance", {})
        self.assertTrue(str(provenance.get("source", "")).strip())
        self.assertIn("Legality Checked", str(provenance.get("scope", "")))
        self.assertIsInstance(self.formations, list)
        self.assertIsInstance(self.battles, list)

    def test_counts_and_unique_ids(self):
        formation_ids = [item.get("id") for item in self.formations]
        battle_ids = [item.get("id") for item in self.battles]
        self.assertEqual(len(formation_ids), len(set(formation_ids)))
        self.assertEqual(len(battle_ids), len(set(battle_ids)))
        starters = [f for f in self.formations if f.get("tier") == "starter"]
        classics = [f for f in self.formations if f.get("tier") == "classic"]
        skirmish = [b for b in self.battles if b.get("tier") == "skirmish"]
        classic_battles = [b for b in self.battles if b.get("tier") == "classic"]
        self.assertEqual(len(starters), 8)
        self.assertEqual(len(classics), 27)
        strike_forces = [f for f in self.formations if f.get("tier") == "strike_force"]
        skirmish = [b for b in self.battles if b.get("tier") == "skirmish"]
        classic_battles = [b for b in self.battles if b.get("tier") == "classic"]
        strike_battles = [b for b in self.battles if b.get("tier") == "strike_force"]
        self.assertEqual(len(strike_forces), 10)
        self.assertEqual(len(skirmish), 5)
        self.assertEqual(len(classic_battles), 8)
        self.assertEqual(len(strike_battles), 5)
        self.assertEqual(len(starters) + len(classics) + len(strike_forces), len(self.formations))
        self.assertEqual(len(self.battles), 18)

    def test_faction_coverage(self):
        standard_factions = {str(spec.get("faction")) for spec in self.specs.values()}
        self.assertEqual(len(standard_factions), 23)
        classic_factions = {f.get("faction") for f in self.formations if f.get("tier") == "classic"}
        self.assertEqual(classic_factions, standard_factions)
        starter_factions = [f.get("faction") for f in self.formations if f.get("tier") == "starter"]
        self.assertEqual(len(starter_factions), len(set(starter_factions)))

    def test_tier_limits(self):
        for formation in self.formations:
            with self.subTest(formation=formation.get("id")):
                if formation.get("tier") == "starter":
                    self.assertEqual(formation.get("category"), "custom")
                    self.assertEqual(formation.get("points_limit"), 500)
                elif formation.get("tier") == "strike_force":
                    self.assertEqual(formation.get("category"), "strike_force")
                    self.assertEqual(formation.get("points_limit"), 2000)
                    detachment_ids = formation.get("detachment_ids", [])
                    self.assertIsInstance(detachment_ids, list)
                    self.assertGreaterEqual(len(detachment_ids), 1)
                    self.assertLessEqual(len(detachment_ids), 4)
                    self.assertEqual(formation.get("detachment_id"), detachment_ids[0])
                else:
                    self.assertEqual(formation.get("category"), "incursion")
                    self.assertEqual(formation.get("points_limit"), 1000)
                self.assertTrue(str(formation.get("detachment_id", "")).strip())
                self.assertTrue(str(formation.get("name", "")).strip())

    def test_entries_reference_admitted_profiles(self):
        for formation in self.formations:
            entries = formation.get("entries", [])
            self.assertTrue(entries, formation.get("id"))
            for entry in entries:
                slug = entry.get("slug")
                entry_faction = entry.get("faction", formation.get("faction"))
                with self.subTest(formation=formation.get("id"), slug=slug):
                    self.assertIn(slug, self.specs)
                    self.assertEqual(self.specs[slug].get("faction"), entry_faction)
                    if entry_faction != formation.get("faction"):
                        self.assertEqual(formation.get("tier"), "strike_force")
                        self.assertTrue(formation.get("allow_allies"))
                    self.assertNotEqual(self.specs[slug].get("source_scope"), "Warhammer Legends")
                    self.assertIn(slug, self.profiles)
                    profile = self.profiles[slug]
                    self.assertIn(int(entry.get("models", 0)), self._construction_sizes(slug, profile))
                    self.assertGreaterEqual(int(entry.get("copies", 0)), 1)
                    points = _points_by_models(profile)
                    self.assertGreater(points.get(int(entry.get("models", 0)), 0), 0)

    def test_base_points_fit_tier_limit(self):
        for formation in self.formations:
            total = 0
            for entry in formation.get("entries", []):
                profile = self.profiles[entry["slug"]]
                total += _points_by_models(profile)[int(entry["models"])] * int(entry.get("copies", 1))
            with self.subTest(formation=formation.get("id")):
                self.assertLessEqual(total, int(formation.get("points_limit", 0)))

    def test_warlord_and_leader_attachments(self):
        for formation in self.formations:
            slugs = [entry.get("slug") for entry in formation.get("entries", [])]
            with self.subTest(formation=formation.get("id")):
                warlord = formation.get("warlord_slug")
                self.assertIn(warlord, slugs)
                keywords = [str(k).upper() for k in self.profiles[warlord].get("keywords", [])]
                self.assertIn("CHARACTER", keywords)
                for attachment in formation.get("leader_attachments", []):
                    self.assertIn(attachment.get("leader_slug"), slugs)
                    self.assertIn(attachment.get("target_slug"), slugs)
                    target_models = int(attachment.get("target_models", 0))
                    if target_models > 0:
                        self.assertTrue(
                            any(entry.get("slug") == attachment.get("target_slug") and int(entry.get("models", 0)) == target_models
                                for entry in formation.get("entries", []))
                        )

    def test_battles_reference_matching_tier_formations(self):
        for battle in self.battles:
            with self.subTest(battle=battle.get("id")):
                first = self.by_id.get(battle.get("player1_formation_id"))
                second = self.by_id.get(battle.get("player2_formation_id"))
                self.assertIsNotNone(first)
                self.assertIsNotNone(second)
                expected_tier = "starter" if battle.get("tier") == "skirmish" else ("strike_force" if battle.get("tier") == "strike_force" else "classic")
                expected_limit = 500 if expected_tier == "starter" else (2000 if expected_tier == "strike_force" else 1000)
                self.assertEqual(first.get("tier"), expected_tier)
                self.assertEqual(second.get("tier"), expected_tier)
                self.assertEqual(first.get("points_limit"), expected_limit)
                self.assertEqual(second.get("points_limit"), expected_limit)
                self.assertNotEqual(first.get("faction"), second.get("faction"))

    def test_battles_declare_boards_and_deployments(self):
        expected_boards = {
            "battle:skirmish-pariah-nexus": ("skirmish-incursion-dense-v2", None),
            "battle:skirmish-hive-ambush": ("skirmish-incursion-dense-v2", None),
            "battle:skirmish-green-tide": ("skirmish-incursion-dense-v2", None),
            "battle:skirmish-black-crusade": ("skirmish-incursion-dense-v2", None),
            "battle:skirmish-damocles-clash": ("skirmish-incursion-dense-v2", None),
            "battle:classic-indomitus": ("ca-2026-27-take-and-hold-mirror-a-v2", "tipping-point"),
            "battle:classic-macragge": ("ca-2026-27-hammer-and-anvil-official-v2", "hammer-and-anvil"),
            "battle:classic-armageddon": ("ca-2026-27-take-and-hold-mirror-b-v2", "dawn-of-war"),
            "battle:classic-cadia": ("ca-2026-27-dawn-of-war-official-v2", "dawn-of-war"),
            "battle:classic-plague-wars": ("ca-2026-27-crucible-of-battle-official-v2", "crucible-of-battle"),
            "battle:classic-fenris": ("ca-2026-27-take-and-hold-mirror-c-v2", "search-and-destroy"),
            "battle:classic-baal": ("ca-2026-27-sweeping-engagement-official-v2", "sweeping-engagement"),
            "battle:classic-webway": ("ca-2026-27-tipping-point-official-v2", "tipping-point"),
            "battle:sf-crusade-indomitus": ("ca-2026-27-take-and-hold-mirror-a-v2", "tipping-point"),
            "battle:sf-fall-of-cadia": ("ca-2026-27-purge-the-foe-mirror-a-v2", "search-and-destroy"),
            "battle:sf-plague-wars-strike": ("ca-2026-27-priority-assets-vs-take-and-hold-c-v2", "dawn-of-war"),
            "battle:sf-octarius-war": ("ca-2026-27-purge-the-foe-mirror-b-v2", "tipping-point"),
            "battle:sf-webway-insurrection": ("ca-2026-27-priority-assets-vs-reconnaissance-c-v2", "sweeping-engagement"),
        }
        self.assertEqual({battle.get("id") for battle in self.battles}, set(expected_boards))
        for battle in self.battles:
            battle_id = battle.get("id")
            with self.subTest(battle=battle_id):
                expected_board, expected_deployment = expected_boards[battle_id]
                self.assertEqual(battle.get("terrain_layout"), expected_board)
                board = self.boards.get(expected_board)
                self.assertIsNotNone(board, f"missing official board {expected_board}")
                if battle.get("tier") == "skirmish":
                    self.assertEqual(board.get("board_size"), [43.0, 43.0])
                    self.assertEqual(len(board.get("objects", [])), 8)
                    self.assertNotIn("deployment_map_id", battle)
                else:
                    self.assertIn(battle.get("tier"), {"classic", "strike_force"})
                    self.assertEqual(board.get("board_size"), [60.0, 44.0])
                    self.assertEqual(len(board.get("objects", [])), 16)
                    self.assertEqual(battle.get("deployment_map_id"), expected_deployment)
                    self.assertEqual(board.get("deployment_map_id"), expected_deployment)
                    self.assertTrue(str(battle.get("primary_mission", "")).strip())
                    self.assertTrue(str(battle.get("secondary_pair", "")).strip())


if __name__ == "__main__":
    unittest.main()
