"""Verify a Dustline macOS ZIP without launching it. Requires Python 3.9+."""

import argparse
import hashlib
import plistlib
import struct
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_ZIP = ROOT / "exports" / "Dustline-macOS.zip"
VERSION = "1.10.0"
BENCHMARK = "1.4.0"
CONTENTS = "Dustline.app/Contents/"
PACK = CONTENTS + "Resources/Dustline.pck"
ARCHITECTURES = {0x0100000C: "arm64", 0x01000007: "x86_64"}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def notices():
    files = [ROOT / "GODOT-NOTICES.txt", *sorted((ROOT / "art/fonts").glob("*-OFL.txt"))]
    require(ROOT / "art/fonts/barlow-condensed-OFL.txt" in files, "Missing Barlow license")
    return {path.relative_to(ROOT).as_posix(): path.read_bytes() for path in files}


def check_pack(pack, licenses, regional=False):
    # Godot 4.7 stores the v4 directory near the end of the unencrypted pack.
    header = struct.unpack_from("<4s5I2Q", pack)
    require(header[:5] == (b"GDPC", 4, 4, 7, 2), "Expected a Godot 4.7.2 pack")
    base, cursor = header[6:]
    count, = struct.unpack_from("<I", pack, cursor)
    cursor += 4
    needed = {"project.binary", "main.tscn.remap", *licenses}
    if regional:
        # The game can reach the title even if one dynamically loaded part
        # is missing. Require every shipping district script and model.
        needed.update({"src/lobby.gdc", "src/rehearsal.gdc", "src/benchmark.gdc",
                       "src/queue_pose.gdc", "art/crew_shift.res"})
        for path in (ROOT / "src" / "regional").rglob("*"):
            if path.is_file() and path.suffix in (".gd", ".res", ".gdshader"):
                relative = path.relative_to(ROOT)
                if path.suffix == ".gd":
                    relative = relative.with_suffix(".gdc")
                needed.add(relative.as_posix())
    for _ in range(count):
        length, = struct.unpack_from("<I", pack, cursor)
        cursor += 4
        name = pack[cursor:cursor+length].rstrip(b"\0").decode()
        cursor += length
        offset, size = struct.unpack_from("<QQ", pack, cursor)
        cursor += 36  # Offset, size, content digest, flags.
        if regional:
            require(not name.startswith(("test/", "review/")), f"Non-game asset in pack: {name}")
        if name in licenses:
            data = pack[base+offset:base+offset+size]
            require(data == licenses[name], f"Changed license in pack: {name}")
        needed.discard(name)
    require(not needed, f"Missing packed resources: {sorted(needed)}")


def check_signature(image, offset, size, info, manifest):
    # LC_CODE_SIGNATURE identifies a SuperBlob of numbered signing slots.
    blob = image[offset:offset+size]
    magic, length, count = struct.unpack_from(">3I", blob)
    require(magic == 0xFADE0CC0 and length <= len(blob), "Invalid signature header")
    slots = {}
    for i in range(count):
        slot, start = struct.unpack_from(">2I", blob, 12 + i*8)
        length, = struct.unpack_from(">I", blob, start + 4)
        slots[slot] = blob[start:start+length]

    code = slots[0]
    magic, _, _, flags, table, _, special, pages, limit, width, kind, _, shift = (
        struct.unpack_from(">9I4B", code)
    )
    require(magic == 0xFADE0C02 and flags & 2, "Expected an ad hoc CodeDirectory")
    # Follow the hash identifier recorded by Godot's built-in signer.
    digest = {1: hashlib.sha1, 2: hashlib.sha256}[kind]
    require(width == digest().digest_size and shift <= 20, "Invalid signature layout")
    block = 1 << shift
    require(limit == offset and pages == (limit+block-1)//block, "Incomplete signature")

    def verify_slot(index, data):
        start = table + index*width
        require(code[start:start+width] == digest(data).digest(), f"Invalid signature slot {index}")

    for i in range(pages):
        verify_slot(i, image[i*block:min((i+1)*block, limit)])
    # Negative slots bind the bundle metadata, resources and entitlements.
    for slot, data in [(1, info), (3, manifest), (5, slots.get(5)), (7, slots.get(7))]:
        if data is not None:
            require(slot <= special, f"Missing special slot {slot}")
            verify_slot(-slot, data)
    if 5 in slots:
        require(not plistlib.loads(bytes(slots[5][8:])), "Unexpected app entitlements")
    return pages


def check_binary(binary, info, manifest):
    require(struct.unpack_from(">II", binary) == (0xCAFEBABE, 2), "Expected a universal binary")
    seen = set()
    for i in range(2):
        cpu, _, start, size, _ = struct.unpack_from(">5I", binary, 8 + 20*i)
        arch = ARCHITECTURES[cpu]
        image = memoryview(binary)[start:start+size]
        require(struct.unpack_from("<II", image) == (0xFEEDFACF, cpu), "Invalid Mach-O slice")
        ncmds, = struct.unpack_from("<I", image, 16)
        cursor = 32
        for _ in range(ncmds):
            cmd, length = struct.unpack_from("<II", image, cursor)
            require(length >= 8, "Invalid Mach-O load command")
            if cmd == 0x1D:  # LC_CODE_SIGNATURE
                offset, length = struct.unpack_from("<II", image, cursor + 8)
                pages = check_signature(image, offset, length, info, manifest)
                seen.add(cpu)
                print(f"{arch} verified {pages} signed pages")
                break
            cursor += length
    require(seen == set(ARCHITECTURES), "Expected signed arm64 and x86_64 slices")


def verify(path, *, allow_benchmark=False):
    with zipfile.ZipFile(path) as archive:
        require(len(archive.namelist()) == len(set(archive.namelist())), "Duplicate ZIP entry")
        info = archive.read(CONTENTS + "Info.plist")
        metadata = plistlib.loads(info)
        require(metadata["CFBundleIdentifier"] == "com.rempemat.dustline", "Wrong bundle ID")
        version = metadata["CFBundleVersion"]
        accepted = (VERSION, BENCHMARK) if allow_benchmark else (VERSION,)
        require(version == metadata["CFBundleShortVersionString"] and version in accepted,
                f"Expected version {VERSION}")
        require(metadata["NSHighResolutionCapable"], "Retina support disabled")
        executable = CONTENTS + "MacOS/" + metadata["CFBundleExecutable"]
        require(archive.getinfo(executable).external_attr >> 16 & 0o111, "Missing executable flag")

        manifest = archive.read(CONTENTS + "_CodeSignature/CodeResources")
        resources = plistlib.loads(manifest)["files2"]
        require("Resources/Dustline.pck" in resources, "Game pack missing from resource seal")
        for name, record in resources.items():
            digest = hashlib.sha256(archive.read(CONTENTS + name)).digest()
            require(digest == record["hash2"], f"Corrupt resource: {name}")
        licenses = notices()
        check_pack(archive.read(PACK), licenses, version == VERSION)
        for name, text in licenses.items():
            require(archive.read("Licenses/" + Path(name).name) == text, f"Missing license: {name}")
        check_binary(archive.read(executable), info, manifest)
    print(f"Dustline {version} passed universal bundle, Retina, pack and license checks")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", nargs="?", type=Path, default=DEFAULT_ZIP)
    try:
        verify(parser.parse_args().archive, allow_benchmark=True)
    except (OSError, ValueError, KeyError, struct.error, zipfile.BadZipFile) as error:
        sys.exit(f"Verification failed: {error}")
