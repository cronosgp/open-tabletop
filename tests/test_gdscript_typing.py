"""Static checks for the GDScript strict-typing ratchet and typed boundaries."""
import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RATCHET_PATH = ROOT / "data" / "dev" / "typing_ratchet.json"
FUNC_PATTERN = re.compile(
    r"^(?P<indent>[ \t]*)(?:static\s+)?func\s+(?P<name>[A-Za-z_][A-Za-z0-9_]*)\s*\((?P<params>.*?)\)\s*(?P<ret>->\s*[^:]+)?\s*:",
    re.MULTILINE,
)


def split_top_level(text):
    parts = []
    current = []
    depth = 0
    quote = None
    for char in text:
        if quote:
            current.append(char)
            if char == quote:
                quote = None
            continue
        if char in "\"'":
            quote = char
            current.append(char)
            continue
        if char in "([{":
            depth += 1
        elif char in ")]}":
            depth = max(0, depth - 1)
        if char == "," and depth == 0:
            parts.append("".join(current).strip())
            current = []
        else:
            current.append(char)
    tail = "".join(current).strip()
    if tail:
        parts.append(tail)
    return parts


def untyped_function_signatures(source):
    """Return [(name, issue)] for missing parameter or return annotations.

    Function bodies contain nested lambda `func(...)` syntax, so only
    line-leading declarations are inspected via FUNC_PATTERN.
    """
    issues = []
    for match in FUNC_PATTERN.finditer(source):
        name = match.group("name")
        params = match.group("params").strip()
        ret = match.group("ret")
        if ret is None or ret.strip() in ("->", "->:"):
            issues.append((name, "missing return type"))
        if params:
            for param in split_top_level(params):
                if not param or param in ("/", "*"):
                    continue
                # Parameter names may be prefixed by nothing; annotations need ':'.
                if ":" not in param:
                    issues.append((name, f"untyped parameter '{param}'"))
    return issues


class GdscriptTypingRatchetTests(unittest.TestCase):
    def _ratchet(self):
        return json.loads(RATCHET_PATH.read_text(encoding="utf-8"))

    def test_ratchet_manifest_is_well_formed(self):
        ratchet = self._ratchet()
        self.assertEqual(ratchet.get("version"), 1)
        self.assertIn("legacy_warning_ceiling", ratchet)
        self.assertIsInstance(ratchet["legacy_warning_ceiling"], int)
        self.assertGreaterEqual(ratchet["legacy_warning_ceiling"], 0)
        tracked = ratchet.get("tracked_warnings", [])
        for warning in [
            "untyped_declaration",
            "unsafe_property_access",
            "unsafe_method_access",
            "unsafe_cast",
            "redundant_await",
            "unused_variable",
        ]:
            self.assertIn(warning, tracked)
        strict_paths = ratchet.get("strict_zero_warning_paths", [])
        self.assertIsInstance(strict_paths, list)
        self.assertGreaterEqual(len(strict_paths), 1)
        for path in strict_paths:
            self.assertTrue((ROOT / path).exists(), f"strict path missing: {path}")

    def test_project_godot_enables_native_warning_levels(self):
        source = (ROOT / "project.godot").read_text(encoding="utf-8")
        for warning in [
            "untyped_declaration",
            "unsafe_property_access",
            "unsafe_method_access",
            "unsafe_cast",
            "redundant_await",
            "unused_variable",
        ]:
            self.assertRegex(source, rf"(?m)^gdscript/warnings/{warning}=1$")

    def test_strict_zero_warning_paths_have_typed_function_signatures(self):
        ratchet = self._ratchet()
        for path in ratchet.get("strict_zero_warning_paths", []):
            source = (ROOT / path).read_text(encoding="utf-8")
            with self.subTest(path=path):
                self.assertEqual(untyped_function_signatures(source), [])


if __name__ == "__main__":
    unittest.main()
