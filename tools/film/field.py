#!/usr/bin/env python3
"""Mount the detached field renderer into a *new* scratch tree. No release hooks."""
import argparse
import hashlib
import json
import re
from pathlib import Path
import shutil
import subprocess

parser = argparse.ArgumentParser()
parser.add_argument("destination", type=Path)
parser.add_argument("--source", type=Path, default=Path.cwd())
parser.add_argument("--local", action="store_true", help="Use the existing art and import cache read-only. Do not reimport.")
args = parser.parse_args()
overlay = Path(__file__).resolve().parents[2]
source = args.source.resolve()
stage = args.destination.resolve()
if source == stage or source in stage.parents or stage.exists():
    parser.error("Use a new directory outside the checkout")
stage.mkdir(parents=True)
for name in ["src", "test", "tools/film"]:
    shutil.copytree(source/name, stage/name)
shutil.copytree(overlay/"tools/film", stage/"tools/film", dirs_exist_ok=True)
season = stage / "test/season"
shutil.copytree(overlay/"test/season", season, dirs_exist_ok=True)
shutil.copytree(season/"grey", stage/"src/regional", dirs_exist_ok=True)
subprocess.run(["git", "apply", "--unidiff-zero", "test/season/siege.diff"], cwd=stage, check=True)
shutil.copy2(season/"live_field.gd", stage/"test/frontier/line/live_film.gd")
shutil.copy2(source/"main.tscn", stage/"main.tscn")
project = (source/"project.godot").read_text()
project = project.replace('config/name="Dustline"', 'config/name="Dustline_M3_field_recording"')
project = project.replace('run/main_scene="res://main.tscn"', '')
(stage/"project.godot").write_text(project)
if args.local:
    imported = source/".godot/imported"
    if not imported.is_dir():
        parser.error("--local needs a previously imported game")
    (stage/"art").symlink_to(source/"art", target_is_directory=True)
    (stage/".godot").mkdir()
    (stage/".godot/imported").symlink_to(imported, target_is_directory=True)
else:
    shutil.copytree(source/"art", stage/"art")
checksum = hashlib.sha256()
for sub in ("src", "test/season", "tools/film"):
    for p in sorted((stage/sub).rglob("*")):
        if p.is_file() and p.suffix not in [".uid", ".import"]:
            checksum.update(str(p.relative_to(stage)).encode() + b"\0" + p.read_bytes())
metadata = {
    "commit": subprocess.check_output(["git","rev-parse","HEAD"],cwd=source,text=True).strip(),
    "project_version": re.search(r'^config/version="([^"]+)"$',project,re.M).group(1),
    "content_sha256": checksum.hexdigest(),
    "capture": "M3 preview, detached from campaign"
}
(stage/"test/season/mount.json").write_text(json.dumps(metadata,indent=2)+"\n")
print(stage, metadata, flush=True)
