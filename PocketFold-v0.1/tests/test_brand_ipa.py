import importlib.util
import plistlib
from pathlib import Path
import tempfile
import unittest
import zipfile

spec = importlib.util.spec_from_file_location("brand_ipa", Path(__file__).parents[1] / "tools" / "brand_ipa.py")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class BrandingTests(unittest.TestCase):
    def test_only_main_plist_changes(self):
        with tempfile.TemporaryDirectory() as d:
            src, dst = Path(d) / "in.ipa", Path(d) / "out.ipa"
            app = "Payload/Test.app/"
            metadata = {"CFBundleIdentifier": "example.test", "CFBundleExecutable": "Test", "CFBundleDisplayName": "Test"}
            with zipfile.ZipFile(src, "w") as archive:
                archive.writestr(app + "Info.plist", plistlib.dumps(metadata, fmt=plistlib.FMT_BINARY))
                binary = zipfile.ZipInfo(app + "Test")
                binary.external_attr = 0o100755 << 16
                archive.writestr(binary, b"fixture, not an actual executable")
                archive.writestr(app + "PlugIns/Helper.appex/Info.plist", plistlib.dumps({"CFBundleDisplayName": "Helper"}))
            self.assertEqual(module.brand(src, dst, "PocketFold"), "example.test")
            with zipfile.ZipFile(src) as original, zipfile.ZipFile(dst) as output:
                self.assertEqual(original.namelist(), output.namelist())
                manifest = plistlib.loads(output.read(app + "Info.plist"))
                self.assertEqual(manifest, {**metadata, "CFBundleDisplayName": "PocketFold"})
                for filename in output.namelist():
                    if filename != app + "Info.plist":
                        self.assertEqual(output.read(filename), original.read(filename))
                        self.assertEqual(output.getinfo(filename).external_attr, original.getinfo(filename).external_attr)
                self.assertTrue(output.read(app + "Info.plist").startswith(b"bplist"))

    def test_invalid_archive_does_not_replace_existing_destination(self):
        with tempfile.TemporaryDirectory() as d:
            src, dst = Path(d) / "in.ipa", Path(d) / "out.ipa"
            dst.write_bytes(b"existing")
            with zipfile.ZipFile(src, "w") as archive:
                archive.writestr("not-app.txt", "test")
            with self.assertRaises(ValueError):
                module.brand(src, dst, "PocketFold")
            self.assertEqual(dst.read_bytes(), b"existing")

    def test_rejects_same_input_and_output(self):
        with tempfile.TemporaryDirectory() as d:
            p = Path(d) / "in.ipa"
            with self.assertRaises(ValueError):
                module.brand(p, p, "PocketFold")


if __name__ == "__main__":
    unittest.main()
