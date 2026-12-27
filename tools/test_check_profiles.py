"""Run with python3 -m unittest discover -s tools."""

import copy
from contextlib import redirect_stderr, redirect_stdout
import io
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from check_profiles import LIMIT, ProfileError, main, validate

EXAMPLES = Path(__file__).resolve().parents[1] / "examples"


class CheckProfilesTests(unittest.TestCase):
    def setUp(self):
        self.doc = json.loads((EXAMPLES / "quick-copy.json").read_bytes())
        self.profile = self.doc["profiles"][0]

    def reject(self, message):
        with self.assertRaisesRegex(ProfileError, message):
            validate(json.dumps(self.doc).encode("utf-8"))

    def test_examples(self):
        names = {"quick-copy": 2, "reading": 4, "browser-tabs": 3}
        for filename, count in names.items():
            with self.subTest(filename):
                data = (EXAMPLES / (filename + ".json")).read_bytes()
                self.assertEqual(validate(data), (1, count))

    def test_bundle(self):
        for name in ("reading", "browser-tabs"):
            other = json.loads((EXAMPLES / (name + ".json")).read_bytes())
            self.doc["profiles"].extend(other["profiles"])
        self.assertEqual(validate(json.dumps(self.doc).encode()), (3, 9))

    def test_unsupported_documents(self):
        for raw in (b"null", b"[]", b"5", b"{", b"\xff", b"{}",
                    b'{"version":1,"version":1}', b"[" * 3000 + b"]" * 3000):
            with self.subTest(raw=raw[:20]), self.assertRaises(ProfileError):
                validate(raw)

    def test_size_limit(self):
        data = json.dumps(self.doc).encode().ljust(LIMIT)
        self.assertEqual(validate(data), (1, 2))
        with self.assertRaisesRegex(ProfileError, "exceeds"):
            validate(data + b" ")

    def test_version_must_be_an_integer(self):
        for value in (True, False, 1.0, "1", 0, 2):
            with self.subTest(value=value):
                self.doc["version"] = value
                self.reject("integer 1")

    def test_profile_count(self):
        for count in (0, 101):
            self.doc["profiles"] = [self.profile] * count
            self.reject("1–100")

    def test_duplicate_id(self):
        duplicate = copy.deepcopy(self.profile)
        duplicate["id"] = duplicate["id"].lower()
        self.doc["profiles"].append(duplicate)
        self.reject("duplicate profile ID")

    def test_malformed_profile(self):
        for key, value in (("id", "fake"), ("id", {}), ("id", []),
                           ("name", "   "), ("name", "x" * 81), ("name", "\ud800"),
                           ("bindings", []), ("holdModes", []), ("applicationIDs", [1]),
                           ("applicationIDs", ["with spaces"]), ("applicationIDs", ["a.b"] * 51)):
            with self.subTest(field=key, value=value):
                old = self.profile[key]
                self.profile[key] = value
                self.reject(key)
                self.profile[key] = old

    def test_duplicate_application(self):
        self.profile["applicationIDs"] = ["com.apple.Preview"] * 2
        self.reject("already assigned")

    def test_binding_slot_collision(self):
        self.profile["bindings"][1]["trigger"] = "singleClick"
        self.reject("duplicate button")

    def test_nested_fields_have_useful_paths(self):
        binding = self.profile["bindings"][0]
        for key, value in (("button", ["up"]), ("trigger", 0), ("configured", {}),
                           ("configured", {"action": "unknown"}), ("configured", None)):
            with self.subTest(key=key):
                old = binding[key]
                binding[key] = value
                self.reject(r"bindings\[0\]\." + key)
                binding[key] = old

    def test_additional_fields_are_not_portable(self):
        self.doc["workflows"] = []
        self.reject("unsupported field")
        del self.doc["workflows"]
        self.profile["bindings"][0]["configured"]["shortcut"] = "unshared"
        self.reject("unsupported field")

    def test_hold_mode(self):
        self.profile["holdModes"] = {"ok": "unknown"}
        self.reject("holdModes")

    def test_cli_reports_errors_and_continues(self):
        with TemporaryDirectory() as tmp:
            bad = Path(tmp) / "bad.json"
            bad.write_bytes(b'{"profile":"example private value"}')
            out, err = io.StringIO(), io.StringIO()
            good = EXAMPLES / "quick-copy.json"
            with redirect_stdout(out), redirect_stderr(err):
                self.assertEqual(main([str(bad), str(good), tmp, str(bad) + ".missing"]), 1)
                self.assertEqual(main([str(good)]), 0)
            self.assertEqual(out.getvalue().count("OK "), 2)
            self.assertEqual(err.getvalue().count("ERROR "), 3)
            self.assertNotIn("example private value", err.getvalue())


if __name__ == "__main__":
    unittest.main()
