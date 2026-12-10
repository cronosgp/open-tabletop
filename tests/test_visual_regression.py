"""Unit tests for the pure-stdlib PNG codec/diff in tools/visual_regression.py (#3B)."""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from visual_regression import compare_images, decode_png, encode_png  # noqa: E402


def solid(width, height, pixel):
    return (width, height, [[pixel] * width for _ in range(height)])


class PngCodecTests(unittest.TestCase):
    def test_roundtrip_rgba(self):
        rows = [[(255, 0, 0, 255), (0, 255, 0, 128)], [(0, 0, 255, 255), (9, 8, 7, 0)]]
        encoded = encode_png(2, 2, rows)
        width, height, decoded = decode_png(encoded)
        self.assertEqual((width, height), (2, 2))
        self.assertEqual(decoded, rows)

    def test_identical_images_zero_change(self):
        image = solid(4, 4, (10, 20, 30, 255))
        pct, _diff = compare_images(image, solid(4, 4, (10, 20, 30, 255)))
        self.assertEqual(pct, 0.0)

    def test_changed_pixels_counted(self):
        expected = solid(4, 4, (0, 0, 0, 255))
        actual_rows = [[(0, 0, 0, 255)] * 4 for _ in range(4)]
        actual_rows[1][2] = (255, 255, 255, 255)
        pct, diff_rows = compare_images(expected, (4, 4, actual_rows))
        self.assertAlmostEqual(pct, 100.0 / 16.0)
        self.assertEqual(diff_rows[1][2], (255, 0, 64, 255))

    def test_small_noise_within_tolerance(self):
        expected = solid(2, 2, (100, 100, 100, 255))
        actual = solid(2, 2, (104, 97, 103, 255))
        pct, _diff = compare_images(expected, actual)
        self.assertEqual(pct, 0.0)

    def test_dimension_mismatch_is_full_change(self):
        pct, diff_rows = compare_images(solid(2, 2, (0, 0, 0, 255)), solid(3, 2, (0, 0, 0, 255)))
        self.assertEqual(pct, 100.0)
        self.assertIsNone(diff_rows)


if __name__ == "__main__":
    unittest.main()
