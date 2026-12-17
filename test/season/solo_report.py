#!/usr/bin/env python3
"""Read-only retrieval of a completed solo-grey.yml matrix. Pass RUN OUTDIR."""
import argparse
import base64
import gzip
import json
from pathlib import Path
import subprocess

SITES = {"siphon": "09 · The long siphon", "draw": "10 · First draw",
         "registry": "11 · Wind registry", "ferry": "12 · Chain ferry",
         "beds": "13 · Filter beds", "gallery": "14 · Snow gallery",
         "zero": "15 · Kilometre zero", "taps": "16 · Tap street"}
CREWS = dict(repeater="Ratchet", comb="Road comb", mortar="Stovepipe", winch="Tow hook",
             pitch="Pitch pot", flak="Cloudburst", sight="Long sight", rack="Bottle rack",
             watch="Night watch", standpipe="Standpipe", gang="Line gang", decant="Stand scale",
             sorter="Rag picker", scale="Checkweigher", capstan="Mooring post", condenser="Condenser",
             grit="Gritter", blade="Blade crew", nest="Gun nest", ball="Wrecking ball", ferry_hand="Quay runner", bore="Bore gun")


def require(ok, why):
    if not ok:
        raise ValueError(why)


def decode(messages):
    pieces = sorted(m.split() for m in messages if m.startswith("DATA "))
    require(pieces and [int(p[1]) for p in pieces] == list(range(0, len(pieces)*3400, 3400)),
            "Missing or duplicate DATA notice")
    payload = gzip.decompress(base64.b64decode("".join(p[2] for p in pieces), validate=True))
    return [json.loads(line[4:]) for line in payload.splitlines() if line.startswith(b"REF ")]


def fetch(repo, run):
    def api(path):
        return json.loads(subprocess.check_output(["gh", "api", f"repos/{repo}/{path}"]))

    info = api(f"actions/runs/{run}")
    require(info["path"].endswith("/solo-grey.yml") and info["conclusion"] == "success",
            "Expected a completed, successful solo-grey.yml run")
    jobs = api(f"actions/runs/{run}/jobs?per_page=100")["jobs"]
    require(len(jobs) in (16,32) and all(j["conclusion"] == "success" for j in jobs), "Incomplete matrix")
    rows = []
    for job in jobs:
        notes = api(f"check-runs/{job['id']}/annotations?per_page=100")
        rows.extend(decode(n["message"] for n in notes))
    return rows, f"[Run {run}]({info['html_url']}) · `{info['head_sha'][:10]}`"


def render(rows, source, out):
    count = dict(zip(SITES, (19, 20, 20, 21, 21, 22, 22, 22)))
    present = {r["site"] for r in rows}
    sites = [s for s in SITES if s in present]
    require(sites in (list(SITES), list(SITES)[:4], list(SITES)[4:]), "Expected a full chapter")
    keys = [(s, j, b) for s in sites for j in list(CREWS)[:count[s]] for b in "QE"]
    table = {(r["site"], r["job"], r["policy"]):r for r in rows}
    require(len(rows) == len(table) == len(keys) and set(table) == set(keys), "Missing unique legal orders")
    for key, r in table.items():
        posts = r["installed"]
        require(r["phase"] in ("won", "lost") and r["player"] == "solo" and posts
                and r["opening"] + r["income"] + r["sales"] == r["spent"] + r["scrap"]
                and r["paid_opener"] and r["sales"] == 0 and r["spent"] > 0
                and all(p["job"] == key[1] and (p["stage"] < 4 or p["branch"] == int(key[2] == "E"))
                        for p in posts), f"Invalid control {key}")
    for site in sites:
        require(len({r["opening"] for r in rows if r["site"] == site}) == 1, f"Unequal starts at {site}")
    wins = [k for k in keys if table[k]["phase"] == "won"]
    lines = [f"# Single-crew controls · {SITES[sites[0]][:2]} to {SITES[sites[-1]][:2]}", "", f"{source} · [Receipts](Solo.json)", "",
             f"**{len(wins)} of {len(keys)} orders cleared.** No spells, Training, reserve repairs or retries. "
             "Each order pays full price for its first crew from the shared starting budget. The pilot completes "
             "one post at a time and searches for legal ground around blocked sites. A loss only rules out this order.",
             "", "Each pair reads **Q / E**. W gives the wave lost. A clear shows reserve left. A dash means locked.",
             "", "| Crew | " + " | ".join(SITES[site] for site in sites) + " |", "|" + "---|" * (1 + len(sites))]
    def cell(r):
        return f"**Clear, {r['water']} left**" if r["phase"] == "won" else f"W{r['wave']}"
    for j, name in CREWS.items():
        cells = [" / ".join(cell(table[s, j, b]) for b in "QE") if (s, j, "Q") in table else "—" for s in sites]
        lines.append("| " + " | ".join([name] + cells) + " |")
    out.mkdir(parents=True, exist_ok=True)
    (out/"Solo.json").write_text(json.dumps([table[k] for k in keys], indent=2)+"\n")
    (out/"Solo.md").write_text("\n".join(lines)+"\n")
    print(f"{len(wins)}/{len(keys)} clears · {out/'Solo.md'}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("run", type=int)
    ap.add_argument("out", type=Path)
    ap.add_argument("--repo", default="{owner}/{repo}", help="owner/repo, defaults to the current checkout")
    args = ap.parse_args()
    render(*fetch(args.repo, args.run), args.out)
