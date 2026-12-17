"""Copy only verified native study assets. Never writes to a release."""
import json
import os
from pathlib import Path
import shutil
import sys

number = {"siphon":"09", "draw":"10", "registry":"11", "ferry":"12"}
stop, origin, destination = sys.argv[1:]
prefix = f"M3-{number[stop]}-{stop}"
folder, preview = Path(origin), Path(destination)
proof = json.loads((folder/"Field.json").read_text())
duration = 4 if os.environ.get("PROBE") == "true" else 60
assert proof["site"] == stop and proof["phase"] == "won"
assert proof["recorded_frames"] == duration * 12 and proof["seconds"] == duration
assert proof["source"]["commit"] == os.environ.get("GITHUB_SHA",proof["source"]["commit"])
assert proof["start_s"] + duration <= proof["ledger"][proof["wave"]-1]["seconds"]
print(f"::notice::{prefix} W{proof['wave']} at {proof['start_s']} s for {duration} s, shots {proof['stills']}")
if duration == 60:
    preview.mkdir()
    for source, suffix in [(f"{stop}-Play.mp4","Play.mp4"),(f"{stop}-Frames.zip","Frames.zip"),("Field.json","Proof.json")]:
        shutil.copy2(folder/source, preview/f"{prefix}-{suffix}")
