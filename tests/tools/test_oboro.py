"""Tests for tools/oboro.py.   python -m unittest discover -s tests/tools"""

import io
import json
import shutil
import sys
import tarfile
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import oboro  # noqa: E402

TEMPLATE = ROOT / "docs" / "extension-template"


class ToolTest(unittest.TestCase):
    def setUp(self):
        self.temp = Path(tempfile.mkdtemp())
        oboro.PACKAGES = self.temp / "packages"
        oboro.mojo_version = lambda: "1.2"

    def tearDown(self):
        shutil.rmtree(self.temp)

    def run_tool(self, *args):
        out, err = io.StringIO(), io.StringIO()
        with redirect_stdout(out), redirect_stderr(err):
            code = oboro.main(list(args))
        return code, out.getvalue() + err.getvalue()

    def extension(self, name="oboro_weather", **changes):
        """Make a small extension repository, like someone's GitHub repo."""
        folder = Path(tempfile.mkdtemp(dir=self.temp)) / "repo"
        shutil.copytree(TEMPLATE, folder)
        shutil.move(folder / "oboro_hello", folder / name)
        text = (folder / "oboro.toml").read_text(encoding="utf-8").replace('"oboro_hello"', f'"{name}"')
        for key, value in changes.items():
            lines = [l for l in text.splitlines() if not l.startswith(f"{key} ")]
            if value is not None:
                lines.append(f"{key} = {value}")
            text = "\n".join(lines) + "\n"
        (folder / "oboro.toml").write_text(text, encoding="utf-8")
        return folder

    def test_add_list_remove(self):
        code, out = self.run_tool("add", str(self.extension()))
        self.assertEqual(code, 0, out)
        target = oboro.PACKAGES / "oboro_weather"
        self.assertTrue((target / "__init__.mojo").is_file())
        self.assertTrue((target / "oboro.toml").is_file())
        self.assertTrue((target / "README.md").is_file())
        self.assertFalse((target / "tests").exists())  # only the code folder is copied
        self.assertEqual(json.loads((target / oboro.RECORD).read_text())["version"], "0.1.0")

        code, out = self.run_tool("list")
        self.assertIn("oboro_weather 0.1.0", out)
        self.assertIn("oboro_screen", out)

        code, out = self.run_tool("add", str(self.extension()))
        self.assertEqual(code, 1)
        self.assertIn("already added", out)

        self.assertEqual(self.run_tool("remove", "oboro_weather")[0], 0)
        self.assertFalse(target.exists())
        self.assertIn("not added", self.run_tool("remove", "oboro_weather")[1])

    def test_template_is_a_good_extension(self):
        code, out = self.run_tool("check", str(TEMPLATE))
        self.assertEqual(code, 0, out)

    def test_official_ones_are_protected(self):
        code, out = self.run_tool("add", str(self.extension("oboro_screen")))
        self.assertIn("already part of Oboro", out)
        self.assertIn("cannot be removed", self.run_tool("remove", "oboro_ai")[1])

    def test_bad_manifests(self):
        cases = {
            "version": (None, '"version" is missing'),
            "authors": ('"me"', '"authors" must be a list'),
            "needs": ('["vr"]', 'unknown "vr"'),
        }
        for key, (value, message) in cases.items():
            with self.subTest(key=key):
                folder = self.extension(**{key: value})
                code, out = self.run_tool("add", str(folder))
                self.assertEqual(code, 1)
                self.assertIn(message, out)
                self.assertFalse(oboro.PACKAGES.exists() and any(oboro.PACKAGES.iterdir()))
                shutil.rmtree(folder)

    def test_bad_names_and_folders(self):
        folder = self.extension("weather")
        self.assertIn('must look like "oboro_something"', self.run_tool("add", str(folder))[1])
        shutil.rmtree(folder)
        folder = self.extension()
        shutil.move(folder / "oboro_weather", folder / "code")
        self.assertIn("must be in a folder named oboro_weather/", self.run_tool("add", str(folder))[1])
        self.assertIn("no oboro.toml", self.run_tool("check", str(self.temp))[1])
        self.assertIn("not a folder", self.run_tool("add", "no/such/place/at/all/x")[1])

    def test_other_mojo_version_warns(self):
        code, out = self.run_tool("add", str(self.extension(mojo='"0.9"')))
        self.assertEqual(code, 0, out)
        self.assertIn("Made for Mojo 0.9", out)

    def test_github_addresses(self):
        for text, expected in {
            "https://github.com/a/oboro_x": ("a", "oboro_x", None),
            "https://github.com/a/oboro_x.git": ("a", "oboro_x", None),
            "a/oboro_x@v1.0": ("a", "oboro_x", "v1.0"),
            "https://github.com/a-b/c.d@main": ("a-b", "c.d", "main"),
        }.items():
            found = oboro.GITHUB.match(text)
            self.assertEqual((found["owner"], found["repo"], found["ref"]), expected)
        self.assertIsNone(oboro.GITHUB.match("https://evil.example.com/a/b"))

    def test_download_from_github(self):
        """A fake GitHub: one commit, and its files as a .tar.gz."""
        repo = self.extension()
        archive = io.BytesIO()
        with tarfile.open(fileobj=archive, mode="w:gz") as tar:
            tar.add(repo, arcname="oboro_weather-abc")
        commit = "1234567890" * 4

        def fake_fetch(url, accept=None, limit=0):
            if "api.github.com" in url:
                self.assertTrue(url.endswith("/commits/v1"))
                return commit.encode()
            self.assertTrue(url.endswith(commit))
            return archive.getvalue()

        real, oboro.fetch = oboro.fetch, fake_fetch
        try:
            code, out = self.run_tool("add", "someone/oboro_weather@v1")
        finally:
            oboro.fetch = real
        self.assertEqual(code, 0, out)
        record = json.loads((oboro.PACKAGES / "oboro_weather" / oboro.RECORD).read_text())
        self.assertEqual(record["commit"], commit)
        self.assertEqual(record["source"], "https://github.com/someone/oboro_weather")

    def test_download_cannot_write_outside(self):
        archive = io.BytesIO()
        with tarfile.open(fileobj=archive, mode="w:gz") as tar:
            data = b"oops"
            info = tarfile.TarInfo("../../escaped.txt")
            info.size = len(data)
            tar.addfile(info, io.BytesIO(data))
        real = oboro.fetch
        oboro.fetch = lambda url, accept=None, limit=0: ("1" * 40).encode() if "api." in url else archive.getvalue()
        try:
            code, out = self.run_tool("add", "someone/oboro_bad")
        finally:
            oboro.fetch = real
        self.assertNotEqual(code, 0)
        self.assertFalse(any(self.temp.parent.glob("escaped.txt")))


if __name__ == "__main__":
    unittest.main()
