"""Export Dustline with Godot 4.7.2 Standard and its matching official templates."""

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

from verify_macos import DEFAULT_ZIP, PACK, ROOT, VERSION, notices, require, verify


def godot(*args):
    executable = os.environ.get("GODOT") or shutil.which("godot") or shutil.which("godot4")
    require(executable, "Set GODOT to the Godot 4.7.2 executable or add it to PATH")
    result = subprocess.run(
        [executable, "--headless", *args], cwd=ROOT, text=True,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
    )
    # Godot can report script errors even when the process exits successfully.
    if result.returncode or "ERROR:" in result.stdout:
        sys.exit(result.stdout or f"Godot failed with status {result.returncode}")
    for line in result.stdout.splitlines():
        if "WARNING:" in line:
            print(line, file=sys.stderr)
    return result.stdout


def export(destination):
    require(destination.suffix.lower() == ".zip", "Choose a .zip output path")
    version = godot("--version").splitlines()
    require(any(line.startswith("4.7.2.stable.") for line in version), "Use Godot 4.7.2 Standard")
    preset = (ROOT / "export_presets.cfg").read_text()
    for key in ("short_version", "version"):
        require(f'application/{key}="{VERSION}"' in preset, f"Set application/{key} to {VERSION}")
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=destination.parent) as directory:
        # Stage on the same filesystem so a failed export preserves the last working ZIP.
        build = Path(directory) / "Dustline.zip"
        pack = Path(directory) / "Dustline.pck"
        print("Importing project assets and exporting the macOS release")
        godot("--import")
        godot("--export-release", "macOS", str(build))
        require(build.is_file(), "The macOS preset produced no ZIP")
        with zipfile.ZipFile(build, "a", compression=zipfile.ZIP_DEFLATED) as archive:
            # Keep readable notices alongside the signed app and inside its game pack.
            for name, text in notices().items():
                archive.writestr("Licenses/" + Path(name).name, text)
            pack.write_bytes(archive.read(PACK))
        verify(build)
        godot("--main-pack", str(pack), "--quit-after", "90")
        print("Exported pack completed a 90-frame headless smoke test")
        build.replace(destination)
    print(f"Saved {destination}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", nargs="?", type=Path, default=DEFAULT_ZIP)
    try:
        export(parser.parse_args().archive.absolute())
    except (OSError, ValueError, KeyError, zipfile.BadZipFile) as error:
        sys.exit(f"Export failed: {error}")
