"""Opt-in attachment to an existing *draft* only. Never create, publish or tag."""
import json
import os
from pathlib import Path
import subprocess
import sys


def require(ok, what):
    if not ok:
        raise SystemExit(what)


def draft(requested, repo):
    data = subprocess.check_output(["gh","release","view",requested,"--repo",repo,
                                    "--json","tagName,isDraft,id"],text=True)
    release = json.loads(data)
    require(release["tagName"] == requested and release["isDraft"] is True,
            "No matching v1.10.0 draft. No public attachment allowed.")
    return release["id"]


def main(folder):
    env = os.environ
    require(env["GITHUB_EVENT_NAME"] == "workflow_dispatch" and env["GITHUB_REF"] == "refs/heads/main",
            "Only an explicit main workflow dispatch can attach study files.")
    tag, repo = "v1.10.0", env["GITHUB_REPOSITORY"]
    require(env["REQUESTED_TAG"] == tag, "Only the 1.10.0 draft may receive return to town footage.")
    numbers = {"beds":"13", "gallery":"14", "zero":"15", "taps":"16"}
    sites = list(numbers) if env["STOP"] == "all" else [env["STOP"]]
    require(set(sites) <= numbers.keys(),"Unrecognised upper line stop.")
    files = []
    for site in sites:
        name = f"M4-{numbers[site]}-{site}"
        root = folder / f"M4-{site}-preview"
        paths = [root / (name+"-"+suffix) for suffix in ["Frames.zip", "Play.mp4", "Proof.json"]]
        require(all(p.is_file() and not p.is_symlink() and p.stat().st_size > 0 for p in paths),
                f"{site} is missing verified preview assets")
        proof = json.loads(paths[-1].read_text())
        require(proof["source"]["project_version"] == "1.10.0" and proof["source"]["commit"] == env["GITHUB_SHA"] and proof["site"] == site
                and proof["seconds"] == 60 and proof["recorded_frames"] == 720 and proof["phase"] == "won",
                "Mismatched build, site or movie length.")
        files.extend(paths)
    identity = draft(tag,repo)
    require(identity and identity == draft(tag,repo),"Release changed. No attachment.")
    subprocess.run(["gh","release","upload",tag,"--repo",repo,"--clobber",*files],check=True)
    require(draft(tag,repo) == identity, "Draft state changed during attachment.")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
