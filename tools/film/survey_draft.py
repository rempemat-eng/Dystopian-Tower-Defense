"""Copy only one matching set of verified previews to an existing review draft."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import zipfile

sys.path.insert(0, str(Path(__file__).resolve().parents[2]/"test/highgate"))
from draft import require, upload

repo = os.environ["GITHUB_REPOSITORY"]
base = f"repos/{repo}/releases"


def api(suffix, binary=False):
    fmt = ["-H", "Accept: application/octet-stream"] if binary else []
    raw = subprocess.check_output(["gh", "api", *fmt, base+suffix])
    return raw if binary else json.loads(raw)


def download(asset):
    data=api("/assets/"+str(asset["id"]), True)
    require("sha256:"+hashlib.sha256(data).hexdigest()==asset["digest"],asset["name"])
    return data


def stage(folder):
    require(os.environ["GITHUB_REF"]=="refs/heads/main" and
            os.environ["GITHUB_EVENT_NAME"]=="workflow_dispatch", "Manual review from main only")
    sha = os.environ["FIELD_SHA"]
    require(re.fullmatch("[a-f0-9]{40}",sha),"Invalid review commit")
    drafts = {r["tag_name"]:r for r in api("?per_page=25") if r["draft"] and r["prerelease"]}
    source = drafts["v1.9.0-preview"]
    target = drafts["v1.9.0-field2"]
    require(target["target_commitish"]==sha, "The draft points at a different field build")
    existing = {a["name"]:a for a in target["assets"]}
    assets = {a["name"]:a for a in source["assets"] if a["state"]=="uploaded"}
    app=folder/"Dustline-Field-Survey-1.9.0-preview-macOS.zip"
    with zipfile.ZipFile(app) as bundle:
        mount=json.loads(bundle.read("Field source.json"))
        require(bundle.testzip() is None and mount["commit"]==sha,"Wrong survey build")
    queue=[app]
    for i,stop in enumerate(["siphon","draw","registry","ferry"],9):
        prefix=f"M3-{i:02d}-{stop}-"
        record=json.loads(download(assets[prefix+"Proof.json"]))
        require(record["site"]==stop and record["recorded_frames"]==720 and
                record["source"]==mount and record["phase"]=="won","Stale footage for "+stop)
        queue.append(folder/(prefix+"Play.mp4"))
    gate=folder/("Dustline-High-Gate-"+sha[:12]+"-macOS.zip")
    queue.append(gate)
    for path in queue[1:]:
        path.write_bytes(download(assets[path.name]))
    with zipfile.ZipFile(gate) as bundle:
        require(bundle.testzip() is None and bundle.read("Read me.txt").decode().endswith("Source "+sha+"\n"),"Stale High test")
    require(set(existing)<=set(p.name for p in queue),"Unexpected assets")
    for path in queue:
        digest = "sha256:"+hashlib.sha256(path.read_bytes()).hexdigest()
        state=api("/"+str(target["id"]))
        require(state["tag_name"]=="v1.9.0-field2" and state["draft"],"Review draft changed")
        item=existing.get(path.name) or upload(repo,target["id"],path)
        require(item["state"]=="uploaded" and item["digest"]==digest,"Wrong asset checksum")
        print(path.name,digest,flush=True)


if __name__=="__main__":
    stage(Path(sys.argv[1]))
