#!/usr/bin/env python3
"""Package the four survey sites in their own ad hoc Mac app. No network or publishing.

python3 test/season/package.py . ../Dustline-Field-Survey-macOS.zip
Requires Godot 4.7.2 with its Mac export template, Python 3.10+ and Git.
"""
import argparse
import hashlib
import os
from pathlib import Path
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent
APP = "Dustline Field Survey Preview"
IDENTITY = "com.rempemat.dustline.survey"
SITES = ("siphon", "draw", "registry", "ferry")
README = """Dustline Field Survey Preview   /   Standalone test for macOS

Open Dustline Field Survey Preview.app. Choose a kit with Q, W or E.
The first crew is installed and paid for. The second is a suggestion.
Choose a stop with the arrows and press Enter, click a row or press 1 to 4.
1   The long siphon    2   First draw    3   Wind registry    4   Chain ferry

Press Space to dispatch a wave. Press Esc to pause. To change stops, choose
Leave and confirm. A fresh visit always starts at wave one. No campaign saves,
unlocks or credits carry over in either direction. Settings last for the session.
This test has a local signature. It has no Apple notarisation.
"""


def require(ok, message):
    if not ok:
        raise RuntimeError(message)


def run(editor, cwd, *args):
    result = subprocess.run([editor, "--headless", *args], cwd=cwd, text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=450)
    require(not result.returncode and "ERROR:" not in result.stdout, result.stdout or str(args))
    return result.stdout


def prepare(root, project):
    subprocess.run([sys.executable, root/"tools/film/field.py", project, "--source", root],
                   cwd=project.parent, check=True)
    revision = (project/"test/season/mount.json").read_text()
    # Keep only the selector's dependency tree and the jobs required by each yard.
    # Runtime-shaped load paths still resolve to original filenames in a plain pack.
    shutil.rmtree(project/"tools")
    shutil.rmtree(project/"test")
    from assemble import gd_dependencies
    gd_dependencies(root, project, ["test/season/route.gd", "test/season/yard.gd"] +
                    [str(path.relative_to(root)) for path in (root/"test/season/grey").rglob("*.gd")] +
                    [str(path.relative_to(project)) for path in (project/"src").rglob("*.gd")
                     if "res://test/" in path.read_text()])
    shutil.copyfile(HERE/"survey.gd", project/"survey.gd")
    shutil.copyfile(root/"GODOT-NOTICES.txt", project/"GODOT-NOTICES.txt")
    (project/"main.tscn").write_text("""[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://survey.gd" id="1"]

[node name="FieldSurvey" type="Node"]
script = ExtResource("1")
""")
    settings = (project/"project.godot").read_text()
    require('config/name="Dustline_M3_field_recording"' in settings and
            'run/main_scene=' not in settings, 'Unexpected field layout')
    settings = settings.replace('config/name="Dustline_M3_field_recording"', f'''config/name="{APP}"
config/use_custom_user_dir=true
config/custom_user_dir_name="{APP}"
run/main_scene="res://main.tscn"''')
    settings = re.sub(r'^config/description=.*$', 'config/description="Standalone field stops 09–12."',
                      settings, flags=re.MULTILINE)
    settings = re.sub(r'^config/version=.*$', 'config/version="1.9.0"', settings, flags=re.MULTILINE)
    (project/"project.godot").write_text(settings)
    preset = (root/"export_presets.cfg").read_text().replace('"com.rempemat.dustline"', f'"{IDENTITY}"')
    preset = preset.replace('exclude_filter="test/*"', 'exclude_filter=""').replace(
        "script_export_mode=2", "script_export_mode=0")
    preset = re.sub(r'^application/(short_version|version)=.*$',
                    r'application/\1="1.9.0"', preset, flags=re.MULTILINE)
    require(IDENTITY in preset and 'exclude_filter=""' in preset and 'script_export_mode=0' in preset,
            'Unexpected export preset')
    (project/"export_presets.cfg").write_text(preset)
    return revision


def verify(archive, resource, revision):
    import verify_macos as checker
    notices = checker.notices()
    with zipfile.ZipFile(archive, "a", compression=zipfile.ZIP_DEFLATED) as store:
        store.writestr("Read me.txt", README)
        store.writestr("Field source.json", revision)
        for name, content in notices.items():
            store.writestr("Licenses/"+Path(name).name, content)
        names = store.namelist()
        require(len(names) == len(set(names)), 'Duplicate ZIP entry')
        prefix = APP+".app/Contents/"
        info = store.read(prefix+"Info.plist")
        plist = plistlib.loads(info)
        require(plist['CFBundleIdentifier'] == IDENTITY and plist['NSHighResolutionCapable'],
                'Wrong survey bundle or Retina configuration')
        require(plist["CFBundleShortVersionString"] == plist["CFBundleVersion"] == "1.9.0",
                "Wrong field version number")
        executable = prefix+"MacOS/"+plist["CFBundleExecutable"]
        require(store.getinfo(executable).external_attr >> 16 & 0o111, 'Non-executable app')
        manifest = store.read(prefix+"_CodeSignature/CodeResources")
        checker.check_binary(store.read(executable), info, manifest)
        files = plistlib.loads(manifest)['files2']
        pack, = [name for name in files if name.startswith('Resources/') and name.endswith('.pck')]
        for name, record in files.items():
            data = store.read(prefix+name)
            require(record["hash2"] == hashlib.sha256(data).digest(), "Broken seal for "+name)
            if name == pack:
                checker.check_pack(data, notices)
                resource.write_bytes(data)


def build(source, target):
    require(target.suffix == ".zip" and not target.exists() and not target.is_relative_to(source),
            'Choose a new .zip outside the source project')
    target.parent.mkdir(parents=True, exist_ok=True)
    sys.dont_write_bytecode = True
    sys.path[:0] = [str(source/"test/highgate"), str(source/"tools")]
    editor = os.environ.get("GODOT") or shutil.which("godot")
    with tempfile.TemporaryDirectory(prefix="survey-", dir=target.parent) as scratch:
        temp = Path(scratch)
        project = temp/"project"
        archive = temp/(APP+".zip")
        resource = temp/"field.pck"
        require(editor and run(editor, temp, "--version").startswith("4.7.2.stable."), "Need Godot 4.7.2")
        revision = prepare(source, project)
        print("Importing survey", flush=True)
        run(editor, project, "--import")
        print("Exporting Mac app", flush=True)
        run(editor, project, "--export-release", "macOS", str(archive))
        verify(archive, resource, revision)
        # Run only the extracted, sealed pack with a fresh profile in a separate directory.
        scratch_run = temp/"smoke"
        scratch_run.mkdir()
        for var in ("XDG_DATA_HOME", "XDG_CACHE_HOME", "XDG_CONFIG_HOME", "HOME"):
            os.environ[var] = str(scratch_run)
        print("Checking four packed launch paths", flush=True)
        out = run(editor, scratch_run, "--main-pack", resource, "--", "self-check")
        for site in SITES:
            require("Survey checked "+site+" " in out, out)
        require("Survey checked 4 desks" in out, out)
        print(out.strip())
        archive.replace(target)
    print(hashlib.sha256(target.read_bytes()).hexdigest(), target)


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("campaign", type=Path)
    cli.add_argument("output", type=Path)
    args = cli.parse_args()
    build(args.campaign.resolve(), args.output.resolve())
