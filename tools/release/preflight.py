"""Read-only checks for Dustline's ad hoc Mac ZIP before Developer ID signing.

Requires Python 3.9+. Nothing is extracted, executed, uploaded or signed.
Run from the exact source checkout used for the reviewed candidate.
"""

import argparse
import ast
import hashlib
from pathlib import Path
import plistlib
import re
import stat
import struct
import sys
import unicodedata
import zipfile

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import verify_macos as mac  # noqa: E402

BUNDLE = "com.rempemat.dustline"
GIB = 1024 ** 3
require = mac.require


def settings(path):
    pairs = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith(("#", ";", "[")) or "=" not in line:
            continue
        key, val = line.split("=", 1)
        key = key.strip()
        require(key not in pairs, f"Duplicate setting {key} in {path.name}")
        pairs[key] = val.strip().strip('"')
    return pairs


def source(version):
    project = settings(mac.ROOT / "project.godot")
    preset = settings(mac.ROOT / "export_presets.cfg")
    require(project["config/name"] == "Dustline", "Changed application or save folder")
    require(project["config/version"] == version == mac.VERSION, "Project, verifier or requested version differs")
    require(project["window/dpi/allow_hidpi"] == "true", "Retina support off")
    require("eight Union depots" not in project.get("config/description", ""), "Old eight-stop app description")
    expected = {
        "application/short_version": version,
        "application/version": version,
        "application/bundle_identifier": BUNDLE,
        "binary_format/architecture": "universal",
        "application/app_category": "strategy-games",
        "codesign/codesign": "1",
        "notarization/notarization": "0",
        "codesign/entitlements/app_sandbox/enabled": "false",
        "script_export_mode": "2",
    }
    for key, value in expected.items():
        require(preset.get(key) == value, f"Expected {key}={value} in the internal Mac preset")
    for key, value in preset.items():
        if key.startswith("codesign/entitlements/"):
            require(value == "false", f"Review new entitlement {key} before distributing")
    require({"GODOT-NOTICES.txt", "art/fonts/*-OFL.txt"} <= set(preset["include_filter"].split(",")),
            "Missing notice filter")
    require("test/*" in preset["exclude_filter"].split(","), "Test files may reach the package")
    require(all(mac.notices().values()), "Empty license notice")
    line = mac.ROOT / "src/regional/line"
    book = (line / "book.gd").read_text(encoding="utf-8")
    ids = ast.literal_eval(re.search(r"(?m)^const IDS\s*:?=\s*(\[.*?\])", book)[1])
    require(len(set(ids)) == len(ids) == 16 and ids[-1] == "taps", "Expected all 16 campaign stops")
    for identifier in ids[4:]:
        district = line.parent / identifier
        require(any((district / file).is_file() for file in ("register.gd", "definition.gd")),
                f"Missing campaign site {identifier}")
    for script in ["ultra.gd", "ultra_panel.gd", "taps_ending.gd"]:
        require((line / script).is_file(), f"Missing {script}")
    print(f"Source OK   Dustline {version}   {BUNDLE}   16 stops   universal   internal ad hoc preset")


def inventory(archive):
    seen = set()
    total = 0
    for obj in archive.infolist():
        name = obj.filename
        folded = unicodedata.normalize("NFC", name.rstrip("/")).casefold()
        require(folded not in seen, f"Aliased ZIP member {name!r}")
        seen.add(folded)
        require(name.startswith(("Dustline.app/", "Licenses/")), f"Unexpected top level {name!r}")
        parts = name.removesuffix("/").split("/")
        require(not set(parts) & {"", ".", ".."} and "\\" not in name and ":" not in name,
                f"Unsafe ZIP member {name!r}")
        require(all(c.isprintable() for c in name), "Unprintable ZIP path")
        kind = stat.S_IFMT(obj.external_attr >> 16)
        require(kind in (0, stat.S_IFREG, stat.S_IFDIR), f"Unexpected file type {name!r}")
        require(not obj.flag_bits & 1, f"Encrypted ZIP entry {name!r}")
        require(not any(part.lower().endswith((".app", ".framework", ".dylib", ".bundle", ".xpc", ".appex"))
                        for part in parts[1:]), f"Review nested code before signing {name!r}")
        total += obj.file_size
        require(total < 2 * GIB, "Unexpected archive expansion over 2 GiB")


def candidate(path, version, expected_hash):
    digest = hashlib.sha256()
    with path.open("rb") as source_file:
        for chunk in iter(lambda: source_file.read(1024 * 1024), b""):
            digest.update(chunk)
    print(f"SHA-256   {digest.hexdigest()}   {path.name}")
    if expected_hash:
        require(digest.hexdigest() == expected_hash.lower(), "Checksum differs from the approved build")
    with zipfile.ZipFile(path) as archive:
        inventory(archive)
        root = mac.CONTENTS
        plist = plistlib.loads(archive.read(root + "Info.plist"))
        require(plist["CFBundleIdentifier"] == BUNDLE, "Unexpected bundle ID")
        require(plist["CFBundleVersion"] == plist["CFBundleShortVersionString"] == version, "Wrong package version")
        require(plist["CFBundlePackageType"] == "APPL", "Expected an application")
        require(plist["CFBundleExecutable"] == plist["CFBundleName"] == "Dustline", "Unexpected app name")
        require(plist["LSApplicationCategoryType"] == "public.app-category.strategy-games",
                "Wrong store category")
        floors = plist.get("LSMinimumSystemVersionByArchitecture", {})
        if floors:
            require(set(floors) == {"arm64", "x86_64"}, "Check deployment targets on both architectures")
        else:
            require(plist.get("LSMinimumSystemVersion"), "Missing macOS deployment target")
        binary = root + "MacOS/" + plist["CFBundleExecutable"]
        record = root + "_CodeSignature/CodeResources"
        allowed = {binary, root + "Info.plist", record, root + "PkgInfo"}
        resources = plistlib.loads(archive.read(record))["files2"]
        observed = {item.filename[len(root):] for item in archive.infolist()
                    if item.filename.startswith(root + "Resources/") and not item.is_dir()}
        require(set(resources) == observed, "Review unsealed or missing app resources")
        privacy = plistlib.loads(archive.read(root + "Resources/PrivacyInfo.xcprivacy"))
        require(privacy.get("NSPrivacyTracking") is False and not privacy.get("NSPrivacyTrackingDomains"),
                "Review new tracking and privacy disclosures")
        allowed.update("Licenses/" + Path(name).name for name in mac.notices())
        for entry in archive.infolist():
            if not entry.is_dir():
                require(entry.filename in allowed or entry.filename.startswith(root + "Resources/"),
                        f"Unexpected payload {entry.filename!r}")
        require(archive.testzip() is None, "Unreadable ZIP member")
        print("Declared macOS minimum   " + str(floors or plist["LSMinimumSystemVersion"]))
        print("Category   " + str(plist.get("LSApplicationCategoryType", "not stated")))
    # Use the game's actual resource seal, Mach-O, PCK and license checks.
    mac.verify(path)
    print("Archive OK   Internal ad hoc build. Apple distribution checks are still required.")


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--version", required=True, help="Expected release version, for example 2.0.0")
    cli.add_argument("--archive", type=Path, help="Ad hoc Mac ZIP built from this checkout")
    cli.add_argument("--sha256", help="Expected digest from a trusted build record")
    args = cli.parse_args()
    if args.sha256 and not args.archive:
        cli.error("--sha256 requires --archive")
    try:
        source(args.version)
        if args.archive:
            candidate(args.archive, args.version, args.sha256)
        else:
            print("No ZIP checked. Pass --archive for the candidate gate.")
    except (AttributeError, IndexError, KeyError, OSError, RuntimeError, SyntaxError, TypeError,
            ValueError, struct.error, zipfile.BadZipFile, plistlib.InvalidFileException) as error:
        sys.exit(f"STOP   {error}")


if __name__ == "__main__":
    main()
