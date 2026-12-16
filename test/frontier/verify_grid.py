"""Verify the isolated stops' native cameras without decoding or editing pixels."""
import argparse
import json
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from logic_frames import png, require, SIZE, VIEWS, PLAY, unique_keys


def check_traffic(state, actors):
    # A true "heavy" flag alone does not prove that the local machine made
    # the photograph. Require its projected origin and every firing post.
    site = state["map"]
    machines = {"canal": "boss", "mill": "press", "dock": "shop", "thaw": "boiler"}
    vehicles = {"bike", "buggy", "hauler", "scrapper", "crawler", "chain", "dray",
                "service", "sling", "flush", "carrier", "bladder", "sled", "raft", "pinch", "breaker",
                "chief", "draw", "tipper", "tender", "flatbed", *machines.values()}
    # Legacy mill captures show the original ground van. The new docket
    # explicitly records its balloon replacement. Never count it as a post.
    sky = set(state.get("aircraft", []))
    require(not sky or (sky == {"service"} and site == "mill"), "Unknown aircraft entry")
    vehicles -= sky
    names = [name.split() for name in actors]
    require(all(len(row) == 2 and row[1].isdigit() for row in names), "Bad model identifier")
    require(sum(job == machines[site] for job, _ in names) == 1, "Local final missing")
    traffic = sum(job in vehicles for job, _ in names)
    counts = state["occupied"]
    # The outer cells can show part of an incoming cab before its centre
    # crosses the ±26 m survey boundary. Only those cells can explain extras.
    fringe = sum(key.split()[0] in vehicles and cell[1:] in ("1", "16") for key, cell in actors.items())
    require(len(counts) == 3 and sum(counts) == state["road_users"], "Road count mismatch")
    require(traffic - fringe <= sum(counts) <= traffic, "Ground vehicles missing from Fit")
    posts = {int(i) for job, i in names if job not in vehicles and job not in sky and job != "kite"}
    require(len(posts) >= 4 and posts.issuperset(state["shooters"]), "Firing post missing")


def verify(directory):
    meta = json.loads((directory / "Frame.json").read_text(), object_pairs_hook=unique_keys)
    state, views = meta["simulation"], meta["views"]
    site = state["map"]
    require(site in {"canal", "mill", "dock", "thaw"} and site == directory.name, "Wrong map")
    require(meta["size"] == list(SIZE) and meta["play"] == PLAY and meta["tilt"] == 35, "Wrong lens")
    require(set(views) == set(VIEWS), "Missing pan")
    require(state["road_users"] >= 8 and min(state["occupied"]) > 0 and state["shooters"], "Quiet dispatch")
    require(state["heavy"] and state["wave"] == 10 and state["tick"] % 3 == 0, "Expected a final machine on duty")
    require(abs(state["tick"] / 60 - state["seconds"]) < .001, "Clock drift")
    require(len(list(directory.glob("*.png"))) == 10, "Missing or stale PNGs")
    check_traffic(state, views["Fit"]["actors"])
    known, pixels = set(), set()
    for name, (right, south) in VIEWS.items():
        view = views[name]
        x, y, w, h = view["fit_bounds"]
        require(0 <= x + .002 and 0 <= y + .002 and x+w < 1280.002 and y+h < 720.002, "Off board")
        require(abs(x-(1280-w)*right) < .002 and abs(y-(720-h)*south) < .002, "Wrong pan stop")
        require(x < 640 < x+w and y < 360 < y+h, "Gap in centre")
        if name == "Fit":
            require(abs(w-1280) < .002 and abs(h-720) < .002, "Fit cropped")
        else:
            require(abs(1280/w-PLAY) < .001 and h < 720, "Wrong Play scale")
            known.update(view["actors"])
        for ref in view["actors"].values():
            require(re.fullmatch(r"[A-I]([1-9]|1[0-6])",ref), "Invalid 120-pixel cell")
        for mode in ("HUD", "Clear"):
            file = f"{name}-{mode}.png"
            digest = png(directory / file, view[file])
            require(digest not in pixels, "Duplicate image")
            pixels.add(digest)
    require(known.issuperset(views["Fit"]["actors"]), "Part of Fit is missing from Play")
    print(f"{site} W10 · {state['order']} · {state['seconds']} seconds · {state['occupied']} · {len(pixels)} native frames")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folders", type=Path, nargs="+")
    for folder in parser.parse_args().folders:
        verify(folder)
