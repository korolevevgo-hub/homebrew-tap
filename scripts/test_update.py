"""Offline release fixtures for the tap, without downloads or package installs."""

import hashlib
import io
import json
from pathlib import Path
import re
import tarfile
import tempfile
import unittest
from unittest.mock import patch

import update
import wheels

SHA = "b" * 40


def archive(version="0.2.0", requirements="mcp==2.4.1\ntomlkit==0.15.3\n"):
    data = io.BytesIO()
    files = {
        "extension.json": json.dumps({"version": version}),
        "requirements.txt": requirements,
        "ai_tweaker_mcp.py": f'VERSION = "{version}"\ncommand = sys.executable\n    args = [] if getattr(sys, "frozen", False) else [__file__]',
    }
    with tarfile.open(fileobj=data, mode="w:gz") as bundle:
        for name, value in files.items():
            entry = tarfile.TarInfo(f"AI-Tweaker-{SHA}/extensions/{name}")
            content = value.encode()
            entry.size = len(content)
            bundle.addfile(entry, io.BytesIO(content))
    return data.getvalue()


class SyncTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        root = Path(tmp.name)
        self.cask = root / "cask.rb"
        self.formula = root / "formula.rb"
        # Keep test versions independent of the current production tap.
        self.cask.write_text(re.sub(r'^  version ".+"$', '  version "1.0.1"', update.CASK.read_text(), flags=re.M))
        formula = re.sub(r'^  version ".+"$', '  version "0.2.0"', update.FORMULA.read_text(), flags=re.M)
        formula = re.sub(r'^  # Runtime: .+$', '  # Runtime: mcp==2.4.1 tomlkit==0.15.3', formula, flags=re.M)
        self.formula.write_text(re.sub(r'^  revision \d+\n', '', formula, flags=re.M))
        self.release = dict(tag_name="v1.0.2", published_at="2026-12-30", draft=False,
                            prerelease=False, immutable=True, assets=[], target_commitish="main")
        self.source = f"{update.BASE}/archive/{SHA}.tar.gz"
        self.files = {self.source: archive()}
        for cpu in ("arm64", "x86_64"):
            name = f"ai-tweaker-macos-{cpu}.dmg"
            content = cpu.encode()
            self.add(name, content)
            self.add(name + ".sha256", f"{hashlib.sha256(content).hexdigest()}  {name}\n".encode())
        api = {"releases/latest": self.release, "commits/v1.0.2": {"sha": SHA}}
        for name, obj in (("CASK", self.cask), ("FORMULA", self.formula),
                          ("api", api.__getitem__), ("get", lambda url, limit: self.files[url])):
            mock = patch.object(update, name, obj)
            mock.start()
            self.addCleanup(mock.stop)

    def add(self, name, data):
        url = f"{update.BASE}/releases/download/v1.0.2/{name}"
        self.files[url] = data
        self.release["assets"].append(dict(name=name, state="uploaded", browser_download_url=url,
                                           size=len(data), digest="sha256:" + hashlib.sha256(data).hexdigest()))

    def test_release_and_noop(self):
        update.main()
        self.assertIn('version "1.0.2"', self.cask.read_text())
        for cpu in (b"arm64", b"x86_64"):
            self.assertIn(hashlib.sha256(cpu).hexdigest(), self.cask.read_text())
        result = self.formula.read_text()
        self.assertIn(self.source, result)
        self.assertIn("  revision 1\n", result)
        self.assertIn(hashlib.sha256(self.files[self.source]).hexdigest(), result)
        update.main()
        self.assertEqual(self.formula.read_text(), result)

    def test_new_server_version_resets_revision(self):
        self.files[self.source] = archive("0.3.0")
        update.main()
        self.assertEqual(update.version(self.formula.read_text()), "0.3.0")
        self.assertNotIn("  revision ", self.formula.read_text())

    def test_unstable_or_mutable_release(self):
        for change in (dict(prerelease=True), dict(immutable=False), dict(draft=True),
                       dict(tag_name="v1.0.2-rc.1"), dict(tag_name="v1.0.2/other"), dict(published_at=None)):
            with self.subTest(change=change), self.assertRaises(ValueError):
                update.stable({**self.release, **change})

    def test_no_downgrades(self):
        self.files[self.source] = archive("0.1.0")
        with self.assertRaises(ValueError):
            update.main()
        self.release["tag_name"] = "v0.9.9"
        with self.assertRaises(ValueError):
            update.main()

    def test_no_partial_updates(self):
        old = self.cask.read_text(), self.formula.read_text()
        self.files[self.source] = archive(requirements="mcp==1.0.0\n-e malicious\n")
        with self.assertRaises(ValueError):
            update.main()
        self.assertEqual(old, (self.cask.read_text(), self.formula.read_text()))

    def test_sidecar_must_match_dmg(self):
        item = self.release["assets"].pop()
        self.add(item["name"], b"0" * 64 + b"  ai-tweaker-macos-x86_64.dmg\n")
        with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
            update.main()

    def test_asset_metadata_and_integrity(self):
        assets = self.release["assets"]
        first = assets[0]
        for change in (dict(state="new"), dict(browser_download_url="https://example.org/a"),
                       dict(size=1), dict(digest="sha256:" + "0" * 64)):
            with self.subTest(change=change), self.assertRaises(ValueError):
                assets[0] = {**first, **change}
                update.main()
        assets[0] = first
        assets.append(first)
        with self.assertRaises(ValueError):
            update.main()

    def test_resource_generation(self):
        def resolve(pins, arch):
            return [dict(metadata={"name": name}, download_info={
                "url": f"https://files.pythonhosted.org/packages/aa/bb/{name}-{suffix}.whl",
                "archive_info": {"hashes": {"sha256": "a" * 64}}})
                for name, suffix in (("mcp", "any"), ("tomlkit", "any"), ("core", arch), ("cryptography", arch))]
        with patch.object(wheels, "resolve", resolve):
            self.files[self.source] = archive(requirements="mcp==3.0.0\ntomlkit==0.15.3\n")
            update.main()
        result = self.formula.read_text()
        self.assertIn("mcp==3.0.0", result)
        self.assertEqual(result.count('resource "core"'), 2)
        self.assertNotIn('resource "cryptography"', result)
        self.assertIn("core-arm64.whl", result)
        self.assertIn("core-x86_64.whl", result)

    def test_reject_injected_resource(self):
        with self.assertRaises(ValueError):
            wheels.packages([dict(metadata={"name": "mcp"}, download_info={
                "url": "https://files.pythonhosted.org/packages/aa/bb/#{exec}.whl",
                "archive_info": {"hashes": {"sha256": "a" * 64}}})])
