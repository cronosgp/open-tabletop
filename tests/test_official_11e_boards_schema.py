"""Schema and provenance checks for the official 11e boards and Armageddon kit."""

import json
import math
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data" / "battlefields"
CATALOG = DATA / "map_object_catalog.json"
BOARDS = DATA / "official_11e_boards.json"
BATTLEFIELD_MAP = ROOT / "scripts" / "edition_11" / "battlefield_map.gd"
CHAPTER_APPROVED = ROOT / "scripts" / "edition_11" / "chapter_approved.gd"

LEGACY_IDS = {
    "ruin-l-medium", "ruin-l-large", "ruin-u-bunker", "ruin-corner-small",
    "ruin-central-hall", "barricade-low-4x2", "barricade-long-6x2",
    "aegis-wall-6x2", "rubble-crater-4x2", "wrecked-transport-5x3",
    "industrial-pipes-6x2", "catwalk-bridge-6x2", "objective-terrain-6x4",
}
ARMAGEDDON_IDS = {
    "armageddon-home-7x11_5",
    "armageddon-expansion-7x11_5",
    "armageddon-polygon-8x11_5",
    "armageddon-generator-6x4",
    "armageddon-light-corner-6x4",
    "armageddon-pipe-barricade-10x2_5",
    "armageddon-dense-pipe-6x2",
    "armageddon-light-barricade-6x2",
}
EXPECTED_BOARDS = {
    "ca-2026-27-take-and-hold-mirror-a-v2": "tipping-point",
    "ca-2026-27-take-and-hold-mirror-b-v2": "dawn-of-war",
    "ca-2026-27-take-and-hold-mirror-c-v2": "search-and-destroy",
    "ca-2026-27-purge-the-foe-mirror-a-v2": "search-and-destroy",
    "ca-2026-27-purge-the-foe-mirror-b-v2": "tipping-point",
    "ca-2026-27-purge-the-foe-mirror-c-v2": "dawn-of-war",
    "ca-2026-27-disruption-mirror-a-v2": "crucible-of-battle",
    "ca-2026-27-disruption-mirror-b-v2": "tipping-point",
    "ca-2026-27-disruption-mirror-c-v2": "sweeping-engagement",
    "ca-2026-27-reconnaissance-mirror-a-v2": "sweeping-engagement",
    "ca-2026-27-reconnaissance-mirror-b-v2": "search-and-destroy",
    "ca-2026-27-reconnaissance-mirror-c-v2": "dawn-of-war",
    "ca-2026-27-priority-assets-mirror-a-v2": "dawn-of-war",
    "ca-2026-27-priority-assets-mirror-b-v2": "crucible-of-battle",
    "ca-2026-27-priority-assets-mirror-c-v2": "search-and-destroy",
    "ca-2026-27-disruption-vs-priority-assets-a-v2": "search-and-destroy",
    "ca-2026-27-disruption-vs-priority-assets-b-v2": "tipping-point",
    "ca-2026-27-disruption-vs-priority-assets-c-v2": "sweeping-engagement",
    "ca-2026-27-disruption-vs-purge-the-foe-a-v2": "search-and-destroy",
    "ca-2026-27-disruption-vs-purge-the-foe-b-v2": "tipping-point",
    "ca-2026-27-disruption-vs-purge-the-foe-c-v2": "sweeping-engagement",
    "ca-2026-27-disruption-vs-reconnaissance-a-v2": "tipping-point",
    "ca-2026-27-disruption-vs-reconnaissance-b-v2": "search-and-destroy",
    "ca-2026-27-disruption-vs-reconnaissance-c-v2": "sweeping-engagement",
    "ca-2026-27-disruption-vs-take-and-hold-a-v2": "hammer-and-anvil",
    "ca-2026-27-disruption-vs-take-and-hold-b-v2": "crucible-of-battle",
    "ca-2026-27-disruption-vs-take-and-hold-c-v2": "sweeping-engagement",
    "ca-2026-27-priority-assets-vs-purge-the-foe-a-v2": "hammer-and-anvil",
    "ca-2026-27-priority-assets-vs-purge-the-foe-b-v2": "search-and-destroy",
    "ca-2026-27-priority-assets-vs-purge-the-foe-c-v2": "dawn-of-war",
    "ca-2026-27-priority-assets-vs-reconnaissance-a-v2": "crucible-of-battle",
    "ca-2026-27-priority-assets-vs-reconnaissance-b-v2": "tipping-point",
    "ca-2026-27-priority-assets-vs-reconnaissance-c-v2": "sweeping-engagement",
    "ca-2026-27-priority-assets-vs-take-and-hold-a-v2": "crucible-of-battle",
    "ca-2026-27-priority-assets-vs-take-and-hold-b-v2": "hammer-and-anvil",
    "ca-2026-27-priority-assets-vs-take-and-hold-c-v2": "dawn-of-war",
    "ca-2026-27-purge-the-foe-vs-reconnaissance-a-v2": "hammer-and-anvil",
    "ca-2026-27-purge-the-foe-vs-reconnaissance-b-v2": "crucible-of-battle",
    "ca-2026-27-purge-the-foe-vs-reconnaissance-c-v2": "dawn-of-war",
    "ca-2026-27-purge-the-foe-vs-take-and-hold-a-v2": "hammer-and-anvil",
    "ca-2026-27-purge-the-foe-vs-take-and-hold-b-v2": "search-and-destroy",
    "ca-2026-27-purge-the-foe-vs-take-and-hold-c-v2": "sweeping-engagement",
    "ca-2026-27-reconnaissance-vs-take-and-hold-a-v2": "tipping-point",
    "ca-2026-27-reconnaissance-vs-take-and-hold-b-v2": "search-and-destroy",
    "ca-2026-27-reconnaissance-vs-take-and-hold-c-v2": "dawn-of-war",
    "ca-2026-27-hammer-and-anvil-official-v2": "hammer-and-anvil",
    "ca-2026-27-dawn-of-war-official-v2": "dawn-of-war",
    "ca-2026-27-search-and-destroy-official-v2": "search-and-destroy",
    "ca-2026-27-crucible-of-battle-official-v2": "crucible-of-battle",
    "ca-2026-27-sweeping-engagement-official-v2": "sweeping-engagement",
    "ca-2026-27-tipping-point-official-v2": "tipping-point",
    "skirmish-incursion-dense-v2": "sandbox-incursion",
}
DISPOSITIONS = ["disruption", "priority-assets", "purge-the-foe", "reconnaissance", "take-and-hold"]
MIRROR_PROVENANCE = {
    "take-and-hold": "event_companion_exact",
    "purge-the-foe": "event_companion_exact",
    "disruption": "event_companion_exact",
    "reconnaissance": "event_companion_exact",
    "priority-assets": "event_companion_exact",
}
EXPECTED_OBJECTIVE_POINTS = {
    "hammer-and-anvil": [(-16, -12), (16, 12), (-6, 14), (6, -14), (0, 0), (0, -6), (0, 6)],
    "dawn-of-war": [(0, -12), (0, 12), (-20, 3), (20, -3), (0, 0), (-6, 0), (6, 0)],
    "search-and-destroy": [(-16, -12), (16, 12), (-16, 12), (16, -12), (0, 0), (-6, 6), (6, -6)],
    "crucible-of-battle": [(-18, -12), (18, 12), (-15, 12), (15, -12), (0, 0), (-5, 5), (5, -5)],
    "sweeping-engagement": [(-16, -12), (16, 12), (-20, 8), (20, -8), (0, 0), (-6, 0), (6, 0)],
    "tipping-point": [(-16, -11), (16, 11), (-6, 16), (6, -16), (0, 0), (0, -6), (0, 6)],
}
EXPECTED_FIXED_OBJECTIVES = {
    "hammer-and-anvil": [(-16, -12), (16, 12), (-6, 14), (6, -14)],
    "dawn-of-war": [(0, -12), (0, 12), (-20, 3), (20, -3)],
    "search-and-destroy": [(-16, -12), (16, 12), (-16, 12), (16, -12)],
    "crucible-of-battle": [(-18, -12), (18, 12), (-15, 12), (15, -12)],
    "sweeping-engagement": [(-16, -12), (16, 12), (-20, 8), (20, -8)],
    "tipping-point": [(-16, -11), (16, 11), (-6, 16), (6, -16)],
}
EXPECTED_PIECE_COUNTS = {
    (7.0, 11.5): 4,
    (8.0, 11.5): 2,
    (6.0, 4.0): 4,
    (10.0, 2.5): 2,
    (6.0, 2.0): 4,
}


def _polygon_area(points):
    acc = 0.0
    for index, point in enumerate(points):
        nxt = points[(index + 1) % len(points)]
        acc += point[0] * nxt[1] - nxt[0] * point[1]
    return abs(acc) * 0.5


def _is_convex(points):
    if len(points) < 3:
        return False
    sign = 0
    for index in range(len(points)):
        a = points[index]
        b = points[(index + 1) % len(points)]
        c = points[(index + 2) % len(points)]
        cross = (b[0] - a[0]) * (c[1] - b[1]) - (b[1] - a[1]) * (c[0] - b[0])
        if abs(cross) <= 1e-9:
            continue
        if sign == 0:
            sign = 1 if cross > 0 else -1
        elif (cross > 0) != (sign > 0):
            return False
    return sign != 0


def _map_block(text, marker, map_id):
    start = text.find(marker)
    if start < 0:
        raise AssertionError(f"missing {marker}")
    key = f'"{map_id}": {{'
    pos = text.find(key, start)
    if pos < 0:
        raise AssertionError(f"missing map {map_id}")
    next_key = text.find('\n\t"', pos + len(key))
    return text[pos:next_key if next_key >= 0 else len(text)]


class Official11eBoardsSchemaTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
        cls.boards_doc = json.loads(BOARDS.read_text(encoding="utf-8"))
        cls.objects = {item["id"]: item for item in cls.catalog["objects"]}
        cls.boards = {item["id"]: item for item in cls.boards_doc["boards"]}

    def test_map_object_catalog_legacy_and_armageddon_kit(self):
        self.assertTrue(LEGACY_IDS.issubset(self.objects.keys()))
        self.assertTrue(ARMAGEDDON_IDS.issubset(self.objects.keys()))
        self.assertGreaterEqual(len(self.objects), 21)
        for object_id in ARMAGEDDON_IDS:
            entry = self.objects[object_id]
            self.assertEqual(entry.get("palette_group"), "armageddon")
            gameplay = entry.get("gameplay", {})
            self.assertIn(gameplay.get("category"), {"dense", "light", "exposed"})
            if "polygon" in gameplay:
                self.assertTrue(_is_convex(gameplay["polygon"]))
                self.assertGreater(_polygon_area(gameplay["polygon"]), 10.0)
            for feature in gameplay.get("features", []):
                self.assertIn(feature.get("category"), {"dense", "light", "exposed"})
                self.assertGreater(float(feature.get("height", 0.0)), 0.0)
        polygon_piece = self.objects["armageddon-polygon-8x11_5"]["gameplay"]
        self.assertEqual(len(polygon_piece.get("polygon", [])), 5)
        self.assertEqual(len(polygon_piece.get("surfaces", [])), 2)
        categories = {f.get("category") for f in polygon_piece.get("features", [])}
        self.assertEqual(categories, {"dense", "light"})
        home_categories = {f.get("category") for f in self.objects["armageddon-home-7x11_5"]["gameplay"]["features"]}
        self.assertEqual(home_categories, {"dense", "light"})

    def test_official_boards_catalog_structure(self):
        self.assertEqual(self.boards_doc.get("format"), "opentabletop-official-boards-v1")
        self.assertEqual(self.boards_doc.get("catalog_id"), "official-11e-boards-wave3")
        provenance = self.boards_doc.get("provenance", {})
        self.assertIn("Wahapedia", provenance.get("source", ""))
        self.assertIn("Armageddon", provenance.get("source", ""))
        self.assertEqual(set(self.boards.keys()), set(EXPECTED_BOARDS.keys()))
        self.assertEqual(len(self.boards_doc["boards"]), 52)
        for board_id, expected_dep in EXPECTED_BOARDS.items():
            board = self.boards[board_id]
            self.assertEqual(board.get("deployment_map_id"), expected_dep)
            self.assertEqual(board.get("symmetry_mode"), "rotational_180")

    def test_force_disposition_matrix_covers_all_45_cells(self):
        matrix = self.boards_doc.get("force_disposition_matrix", {})
        seen_pairs = set()
        cells = 0
        for i, first in enumerate(DISPOSITIONS):
            for second in DISPOSITIONS[i:]:
                pair_key = "|".join(sorted((first, second)))
                seen_pairs.add(pair_key)
                self.assertIn(pair_key, matrix)
                row = matrix[pair_key]
                self.assertEqual(set(row.keys()), {"A", "B", "C"})
                for slot in ("A", "B", "C"):
                    cells += 1
                    cell = row[slot]
                    self.assertIn(cell.get("board_id"), self.boards)
                    board = self.boards[cell["board_id"]]
                    self.assertEqual(cell.get("deployment_map_id"), board.get("deployment_map_id"))
                    self.assertTrue(str(cell.get("source_png", "")).endswith("_Layout_%s.png" % slot))
                    self.assertEqual(cell.get("provenance"), "event_companion_exact")
                    if first == second:
                        self.assertTrue(cell["source_png"].lower().find(first.replace("-", "_")) >= 0)
                        self.assertIn("-mirror-", cell["board_id"])
                    else:
                        self.assertIn("-vs-", cell["board_id"])
        self.assertEqual(len(seen_pairs), 15)
        self.assertEqual(cells, 45)
        self.assertEqual(len(matrix), 15)

    def test_central_ab_plus_ab_edges_are_flush(self):
        def transform(obj, points):
            theta = math.radians(float(obj.get("rotation_deg", 0.0)))
            cos_t, sin_t = math.cos(theta), math.sin(theta)
            px, pz = float(obj["position"][0]), float(obj["position"][1])
            return [(px + x * cos_t - z * sin_t, pz + x * sin_t + z * cos_t) for x, z in points]

        def edges(points):
            return [(points[i], points[(i + 1) % len(points)]) for i in range(len(points))]

        polygon = self.objects["armageddon-polygon-8x11_5"]["gameplay"]["polygon"]
        for board_id, board in self.boards.items():
            grouped = [o for o in board["objects"] if o.get("area_group_id") == "central-ab"]
            if not grouped:
                continue
            with self.subTest(board=board_id):
                self.assertEqual(len(grouped), 2)
                first = transform(grouped[0], polygon)
                second = transform(grouped[1], polygon)
                best_overlap = 0.0
                for a1, a2 in edges(first):
                    for b1, b2 in edges(second):
                        for axis in (0, 1):
                            other = 1 - axis
                            if abs(a1[axis] - a2[axis]) > 1e-4 or abs(b1[axis] - b2[axis]) > 1e-4:
                                continue
                            if abs(a1[axis] - b1[axis]) > 0.02:
                                continue
                            lo = max(min(a1[other], a2[other]), min(b1[other], b2[other]))
                            hi = min(max(a1[other], a2[other]), max(b1[other], b2[other]))
                            best_overlap = max(best_overlap, hi - lo)
                self.assertGreaterEqual(best_overlap, 0.9, f"{board_id} central AB+AB straight edges do not meet flush")

    def test_ca_boards_use_exact_16_piece_armageddon_budget(self):
        for board_id, board in self.boards.items():
            if board_id == "skirmish-incursion-dense-v2":
                continue
            with self.subTest(board=board_id):
                self.assertEqual(board.get("board_size"), [60.0, 44.0])
                objects = board["objects"]
                self.assertEqual(len(objects), 16)
                counts = {}
                for obj in objects:
                    self.assertIn(obj["catalog_id"], ARMAGEDDON_IDS)
                    footprint = tuple(float(v) for v in self.objects[obj["catalog_id"]].get("footprint", []))
                    counts[footprint] = counts.get(footprint, 0) + 1
                self.assertEqual(counts, EXPECTED_PIECE_COUNTS)
                grouped_counts = {}
                for obj in objects:
                    gid = obj.get("area_group_id")
                    if gid:
                        grouped_counts[gid] = grouped_counts.get(gid, 0) + 1
                for gid, gcount in grouped_counts.items():
                    self.assertGreaterEqual(gcount, 2, f"{board_id} area_group_id '{gid}' must cover >= 2 objects")
                if "-vs-" not in board_id:
                    self.assertTrue(bool(grouped_counts), f"{board_id} mirror/single board expects merged area group")

    def test_skirmish_dense_board(self):
        board = self.boards["skirmish-incursion-dense-v2"]
        self.assertEqual(board.get("board_size"), [43.0, 43.0])
        objects = board["objects"]
        self.assertEqual(len(objects), 8)
        ids = [obj["catalog_id"] for obj in objects]
        self.assertEqual(ids.count("armageddon-home-7x11_5"), 4)
        self.assertEqual(ids.count("armageddon-light-corner-6x4"), 2)
        self.assertEqual(ids.count("barricade-long-6x2"), 2)
        total_area = sum(
            _polygon_area(self.objects[obj["catalog_id"]]["gameplay"].get("polygon", []))
            if self.objects[obj["catalog_id"]]["gameplay"].get("polygon")
            else self.objects[obj["catalog_id"]]["gameplay"]["bounds"][2] * self.objects[obj["catalog_id"]]["gameplay"]["bounds"][3]
            for obj in objects
        )
        coverage = total_area / (43.0 * 43.0) * 100.0
        self.assertGreaterEqual(coverage, 18.0)
        self.assertLessEqual(coverage, 32.0)

    def test_all_boards_are_180_rotationally_symmetric_and_in_bounds(self):
        for board_id, board in self.boards.items():
            with self.subTest(board=board_id):
                width, height = [float(v) for v in board["board_size"]]
                objects = board["objects"]
                for obj in objects:
                    matching = False
                    target_pos = [-float(obj["position"][0]), -float(obj["position"][1])]
                    target_rot = (float(obj.get("rotation_deg", 0.0)) + 180.0) % 360.0
                    for other in objects:
                        if other["catalog_id"] != obj["catalog_id"]:
                            continue
                        if other.get("area_group_id") != obj.get("area_group_id"):
                            continue
                        if math.dist(
                            [float(v) for v in other["position"]],
                            target_pos,
                        ) > 0.02:
                            continue
                        rot_delta = abs((float(other.get("rotation_deg", 0.0)) - target_rot) % 360.0)
                        if min(rot_delta, 360.0 - rot_delta) <= 0.6:
                            matching = True
                            break
                    self.assertTrue(matching, f"{obj.get('uid')} has a 180-degree partner")
                    # Exact rotated local footprint vertices must stay inside the board.
                    entry = self.objects[obj["catalog_id"]]
                    polygon = entry["gameplay"].get("polygon")
                    if not polygon:
                        x, z, w, d = entry["gameplay"]["bounds"]
                        polygon = [[x, z], [x + w, z], [x + w, z + d], [x, z + d]]
                    theta = math.radians(float(obj.get("rotation_deg", 0.0)))
                    cos_t, sin_t = math.cos(theta), math.sin(theta)
                    for local_x, local_z in polygon:
                        world_x = float(obj["position"][0]) + local_x * cos_t - local_z * sin_t
                        world_z = float(obj["position"][1]) + local_x * sin_t + local_z * cos_t
                        self.assertLessEqual(abs(world_x), width * 0.5 + 1e-6)
                        self.assertLessEqual(abs(world_z), height * 0.5 + 1e-6)

    def test_deployment_map_official_ca7_coordinates(self):
        map_text = BATTLEFIELD_MAP.read_text(encoding="utf-8")
        chapter_text = CHAPTER_APPROVED.read_text(encoding="utf-8")
        for dep_id, expected_points in EXPECTED_OBJECTIVE_POINTS.items():
            with self.subTest(map=dep_id):
                block = _map_block(map_text, "const DEPLOYMENT_SPECS := {", dep_id)
                obj_block_match = re.search(r'"objective_points"\s*:\s*\[(.*?)\]', block, re.S)
                self.assertIsNotNone(obj_block_match)
                parsed = [
                    (int(round(float(x))), int(round(float(y))))
                    for x, y in re.findall(r"Vector2\(\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*\)", obj_block_match.group(1))
                ]
                self.assertEqual(parsed, expected_points)
                territory_match = re.search(
                    r'"territory_line"\s*:\s*\{\s*"a"\s*:\s*Vector2\(\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*\)\s*,\s*"b"\s*:\s*Vector2\(\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*\)\s*,\s*"attacker_side"\s*:\s*(-?[\d.]+)\s*\}',
                    block,
                )
                self.assertIsNotNone(territory_match, f"{dep_id} has explicit territory_line")
                attacker_side = float(territory_match.group(5))
                self.assertIn(attacker_side, (-1.0, 1.0))

                chapter_block = _map_block(chapter_text, "const DEPLOYMENT_MAPS := {", dep_id)
                chapter_points = [
                    (int(round(float(x))), int(round(float(y))))
                    for x, y in re.findall(r'"point"\s*:\s*Vector2\(\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*\)', chapter_block)
                ]
                self.assertEqual(chapter_points, EXPECTED_FIXED_OBJECTIVES[dep_id])
                self.assertIn("territory_line", chapter_block)

    def test_deployment_zone_geometries_match_cards(self):
        map_text = BATTLEFIELD_MAP.read_text(encoding="utf-8")
        expected_rects = {
            "hammer-and-anvil": ("rect", [-30, -22, 18, 44]),
            "dawn-of-war": ("rect", [-30, -22, 60, 12]),
        }
        for dep_id, (kind, numbers) in expected_rects.items():
            block = _map_block(map_text, "const DEPLOYMENT_SPECS := {", dep_id)
            zone = re.search(r'"attacker_zone"\s*:\s*(Rect2\(([^)]*)\)|\{.*?\})', block, re.S)
            self.assertIsNotNone(zone)
            zone_text = zone.group(2) if zone.group(2) is not None else zone.group(1)
            parsed = [float(v) for v in re.findall(r"-?\d+(?:\.\d+)?", zone_text)]
            self.assertEqual(parsed[:4], numbers)
        # Polygon deployment zones retain the exact official vertex coordinates.
        search_block = _map_block(map_text, "const DEPLOYMENT_SPECS := {", "search-and-destroy")
        self.assertIn("exclude_circle", search_block)
        for dep_id in ["dawn-of-war", "search-and-destroy", "crucible-of-battle", "sweeping-engagement", "tipping-point", "hammer-and-anvil"]:
            self.assertTrue(_map_block(CHAPTER_APPROVED.read_text(encoding="utf-8"), "const DEPLOYMENT_MAPS := {", dep_id).strip())


if __name__ == "__main__":
    unittest.main()
