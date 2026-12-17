#!/usr/bin/env python3
"""Optional, explicit private upload. There is no release creation or publishing path."""
from pathlib import Path
import hashlib
import http.client
import json
import os
import re
import subprocess
import sys
import zipfile

TAG = "v1.9.0-preview"


def require(ok, reason):
    if not ok:
        raise SystemExit(reason)


def draft(repo):
    records = subprocess.check_output([
        "gh", "api", f"repos/{repo}/releases?per_page=100", "--paginate",
        "--jq", f'.[] | select(.tag_name == "{TAG}") | [.id,.draft] | @tsv'
    ], text=True).strip().splitlines()
    require(len(records) == 1 and re.fullmatch(r"[0-9]+\ttrue", records[0]),
            f"Expected one existing, unpublished {TAG} draft.")
    return int(records[0].split()[0])


def verify_state(repo, identity):
    state = json.loads(subprocess.check_output(["gh", "api", f"repos/{repo}/releases/{identity}"]))
    require(state["tag_name"] == TAG and state["draft"] is True and state["id"] == identity,
            "Draft identity or visibility changed.")
    return state


def upload(repo, identity, path):
    # Address this release ID only. A conflicting asset is an error, never replaced.
    endpoint = f"/repos/{repo}/releases/{identity}/assets?name={path.name}"
    headers = {
        "Authorization": "Bearer " + os.environ["GH_TOKEN"],
        "Content-Type": "video/mp4" if path.suffix == ".mp4" else "application/zip",
        "Content-Length": str(path.stat().st_size),
        "Accept": "application/vnd.github+json",
        "User-Agent": "Dustline-High-Gate",
    }
    client = http.client.HTTPSConnection("uploads.github.com", timeout=120)
    try:
        with path.open("rb") as archive:
            client.request("POST", endpoint, body=archive, headers=headers)
        response = client.getresponse()
        require(response.status == 201, f"Draft attachment failed ({response.status}).")
        return json.loads(response.read())
    finally:
        client.close()


def attach(folder):
    env = os.environ
    require(env["GITHUB_EVENT_NAME"] == "workflow_dispatch" and env["GITHUB_REF"] == "refs/heads/main",
            "A manual main dispatch is required.")
    require(env["REQUESTED_TAG"] == TAG, "Only the preview draft can receive a benchmark.")
    repo, sha = env["GITHUB_REPOSITORY"], env["GITHUB_SHA"]
    require(re.fullmatch(r"[\w.-]+/[\w.-]+", repo) and re.fullmatch(r"[a-f0-9]{40}", sha),
            "Invalid repository or source revision.")
    path = folder / f"Dustline-High-Gate-{sha[:12]}-macOS.zip"
    require(path.is_file() and not path.is_symlink(), "Expected the current build.")
    with zipfile.ZipFile(path) as bundle:
        require(bundle.read("Read me.txt").decode().endswith("Source " + sha + "\n")
                and bundle.testzip() is None, "Corrupt ZIP or wrong revision.")
    expected = hashlib.sha256(path.read_bytes()).hexdigest()
    require(env["EXPECTED_SHA256"] == expected, "Artifact differs from the checked package.")
    identity = draft(repo)
    state = verify_state(repo, identity)
    require(not any(item["name"] == path.name for item in state["assets"]), "Asset already attached.")
    item = upload(repo, identity, path)
    require(item["state"] == "uploaded" and item["name"] == path.name and item["size"] == path.stat().st_size,
            "Unexpected asset response.")
    verify_state(repo, identity)
    # Verify an actual authenticated GitHub download. Draft browser links
    # are restricted to collaborators allowed to read this draft.
    raw = subprocess.check_output(["gh", "api", "-H", "Accept: application/octet-stream",
                                   f"repos/{repo}/releases/assets/{int(item['id'])}"])
    require(hashlib.sha256(raw).hexdigest() == expected, "Downloaded bytes differ.")
    verify_state(repo, identity)
    print("Draft attachment download verified", path.name, expected)


if __name__ == "__main__":
    attach(Path(sys.argv[1]))
