"""Offline regression checks for the ad hoc handoff. No app or network needed."""
import io
import stat
import tempfile
import unittest
import zipfile
from contextlib import redirect_stdout
from pathlib import Path

import preflight as gate


def check_entries(entries):
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as writer:
        for key in entries:
            writer.writestr(key, b"data")
    with zipfile.ZipFile(buf) as reader:
        gate.inventory(reader)


class PreflightTest(unittest.TestCase):
    def test_layout(self):
        check_entries(["Dustline.app/", "Dustline.app/Contents/Info.plist",
                       "Dustline.app/Contents/MacOS/Dustline", gate.mac.PACK,
                       "Licenses/GODOT-NOTICES.txt"])

    def test_names(self):
        for name in ["../Dustline.app/Test", "Tools.txt", "/Dustline.app/Info",
                     "Dustline.app/../etc", "Dustline.app/Folder//Item", "Dustline.app/A:fork",
                     "Dustline.app/Foo\\bar", "Dustline.app/PlugIns/Extra.xpc/Runner",
                     "Dustline.app/Contents/Frameworks/lib.dylib"]:
            with self.subTest(path=name), self.assertRaises(ValueError):
                check_entries([name])

    def test_aliases(self):
        with self.assertRaisesRegex(ValueError, "Aliased"):
            check_entries(["Dustline.app/Contents/Group", "Dustline.app/Contents/GROUP"])
        with self.assertRaisesRegex(ValueError, "Aliased"):
            check_entries(["Licenses/é", "Licenses/e\u0301"])

    def test_link(self):
        info = zipfile.ZipInfo("Dustline.app/Contents/Resources/Link")
        info.external_attr = (stat.S_IFLNK | 0o755) << 16
        with self.assertRaisesRegex(ValueError, "file type"):
            check_entries([info])

    def test_digest_before_unpack(self):
        with tempfile.TemporaryDirectory() as temporary:
            archive = Path(temporary) / "example.zip"
            archive.write_bytes(b"synthetic")
            with redirect_stdout(io.StringIO()), self.assertRaisesRegex(ValueError, "Checksum"):
                gate.candidate(archive, gate.mac.VERSION, "0"*64)

    def test_wrong_release(self):
        with self.assertRaisesRegex(ValueError, "version"):
            gate.source("0.0.0")


if __name__ == "__main__":
    unittest.main()
