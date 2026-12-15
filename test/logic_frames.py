#!/usr/bin/env python3
"""Check live grid_capture folders using only Python's standard library."""
import argparse
import hashlib
import json
import math
from pathlib import Path
import re
import struct
import sys
import zlib


SIZE = (1920, 1080)
CELL = 120
PLAY = 1.65
# Pitch and Play north-south magnification relative to the square Fit map.
TILTS = {"Standard": (35, 1.16), "Overhead": (48, 1.30), "Low": (29, 1.10)}
PASS_FOCUS = (-8.85, .75)
FIT_ORIGIN = (960, 505.5)
METRE = 1.5 * 32 / 1.4
VIEWS = {"Fit": (0, 0), "NW": (0, 0), "NE": (1, 0), "SW": (0, 1), "SE": (1, 1)}
GROUPS = ("towers", "enemies", "wrecks")
ROADS = {
    "deadwater": {"approach", "reservoir", "return"},
    "limekiln": {"high grade", "rail grade", "common road"},
    "salt": {"lease", "assay", "manifest"},
    "coast": {"inbound", "low road", "return span"},
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def unique_keys(pairs):
    data = {}
    for key, value in pairs:
        require(key not in data, f"duplicate JSON key {key!r}")
        data[key] = value
    return data


def integer(value, low=0):
    return type(value) is int and value >= low


def number(value):
    return type(value) in (int, float) and math.isfinite(value)


def png(path, expected):
    """Stream PNG chunks, checking the file and image-data hashes without inflating."""
    file_hash = hashlib.sha256()
    pixels = hashlib.sha256()
    with path.open("rb") as src:
        def read(n):
            data = src.read(n)
            require(len(data) == n, f"{path.name} truncated")
            file_hash.update(data)
            return data

        require(read(8) == b"\x89PNG\r\n\x1a\n", f"{path.name} bad signature")
        header = image = finished = False
        stream = b""
        while True:
            length, kind = struct.unpack(">I4s", read(8))
            require(length <= 0x7fffffff and re.fullmatch(rb"[A-Za-z]{4}", kind),
                    f"{path.name} invalid chunk")
            if kind == b"IHDR":
                require(not header and length == 13, f"{path.name} bad IHDR")
                header = True
            else:
                require(header, f"{path.name} missing IHDR")
                if kind == b"IDAT":
                    require(not finished, f"{path.name} split IDAT")
                    image = True
                else:
                    finished = image
                    require(kind in (b"PLTE", b"IEND") or kind[:1].islower(),
                            f"{path.name} unknown critical chunk {kind!r}")
            crc = zlib.crc32(kind)
            left = length
            while left:
                block = read(min(left, 65536))
                crc = zlib.crc32(block, crc)
                left -= len(block)
                if kind == b"IHDR":
                    w, h, depth, colour, compression, filt, interlace = struct.unpack(">IIBBBBB", block)
                    require((w, h) == SIZE and depth == 8 and colour in (2, 6)
                            and (compression, filt, interlace) == (0, 0, 0),
                            f"{path.name} expected native 1920x1080 RGB(A) PNG")
                elif kind == b"IDAT":
                    pixels.update(block)
                    stream += block[:2 - len(stream)]
            require(crc == struct.unpack(">I", read(4))[0], f"{path.name} {kind!r} CRC mismatch")
            if kind == b"IEND":
                require(not length and not src.read(1), f"{path.name} invalid end")
                break
        require(len(stream) == 2 and stream[0] & 15 == 8 and int.from_bytes(stream, "big") % 31 == 0,
                f"{path.name} missing or invalid IDAT header")
    require(file_hash.hexdigest() == expected, f"{path.name} SHA-256 mismatch")
    return pixels.digest()


def busy(data, stop):
    require(stop in ROADS and data["map"] == stop, "folder must match map ID")
    require(data["pixel_size"] == list(SIZE) and data["grid_px"] == CELL, "wrong native size or grid")
    require(data["mode"] == "Standard" and data["preset"] == "High" and data["zoom"] == PLAY,
            "expected Standard, High and 165% Play")
    for key in ("plan", "orders", "dispatch", "renderer", "device", "engine"):
        require(isinstance(data[key], str) and data[key].strip(), f"empty {key}")
    wave, tick = data["wave"], data["tick"]
    require(integer(wave, 8) and wave <= 10 and integer(tick, 120) and not tick % 3,
            "expected a late dispatch and a 50 ms capture boundary")
    require(number(data["seconds"]) and abs(data["seconds"] - tick / 60) < .006
            and number(data["clock"]) and data["clock"] >= tick / 60 - .01, "inconsistent clock")
    history = data["previous_waves"]
    require(isinstance(history, list) and len(history) == wave - 1, "incomplete replay history")
    for i, end in enumerate(history + [data], 1):
        require(end["wave"] == i and integer(end["water"], 1) and integer(end["scrap"]),
                f"invalid wave {i} result")
    require(integer(data["crews"], 4) and integer(data["vehicles"], 8), "quiet frame")
    firing = data["firing"]
    require(isinstance(firing, list) and firing and all(integer(i, 1) for i in firing)
            and len(set(firing)) == len(firing), "expected firing crew IDs")
    roads = data["roads"]
    require(data["missing"] == [] and isinstance(roads, dict) and roads.keys() == ROADS[stop]
            and all(integer(n, 1) for n in roads.values()), "missing traffic on a working road")
    require(sum(roads.values()) == data["ground"] <= data["vehicles"], "road counts disagree")


def landmarks(meta, pitch):
    """Cross-check the Pass tank at its real rim height and a surveyed diagonal."""
    points = meta["landmarks_px"]
    rim = ((-11.9 + 1.54) * METRE + FIT_ORIGIN[0],
           (.75 - 1.31 * math.cos(pitch)) * METRE + FIT_ORIGIN[1])
    radius = .94 * METRE
    for key, dx, dy in [("north", 0, -1), ("south", 0, 1), ("west", -1, 0), ("east", 1, 0)]:
        expected = (rim[0] + dx * radius, rim[1] + dy * radius)
        require(math.dist(expected, points[key]) < .1, f"incorrect tank rim {key}")
    for key, x, z in [("road27", 10.96, -5.81), ("road28", 6.19, -.99)]:
        expected = (FIT_ORIGIN[0] + x * METRE, FIT_ORIGIN[1] + z * METRE)
        require(math.dist(expected, points[key]) < .1, f"incorrect diagonal {key}")


def check_cells(data, views, comparison=False):
    # Reproject each origin to a common ground plane. Early receipts only
    # provided 120-pixel cells, which bound the possible common position.
    projection = data.get("projection")
    survey = projection == "survey-v2"
    depth = survey or projection == "depth-v1"
    require(depth or "projection" not in data, "unsupported projection")
    require(not comparison or survey, "tilt study requires square Fit")
    if survey:
        require(re.fullmatch(r"[0-9a-f]{64}", data["state_sha256"]), "missing traffic hash")
    bounds, feet = {}, {}
    for name, meta in views.items():
        view = meta["view"]
        scale = 1 if view == "Fit" else PLAY
        vertical = scale
        if depth:
            if survey:
                require(comparison or meta["tilt"] == "Standard", "grid must use Standard")
                require(meta["state_sha256"] == data["state_sha256"], f"{name} traffic state changed")
                angle, play_height = TILTS[meta["tilt"]]
                pitch = math.radians(angle)
                vertical = 1 if view == "Fit" else play_height
                ratio = vertical / scale
                if comparison and view == "Fit":
                    landmarks(meta, pitch)
            else:
                # The first corrected survey stretched the Fit depth to 80%.
                angle = 35
                pitch = math.radians(angle)
                ratio = .8 if view == "Fit" else math.sin(pitch)
                vertical = scale * ratio / .8
            for field, actual in (("pitch_deg", angle), ("depth_ratio", ratio),
                                  ("depth_scale", ratio / math.sin(pitch)), ("zoom", scale)):
                require(number(meta[field]) and abs(meta[field] - actual) < .0001,
                        f"{name} wrong {field}")
            origins = meta["origins_px"]
            require(isinstance(origins, dict) and origins.keys() == set(GROUPS), f"{name} missing origin groups")
        else:
            require("origins_px" not in meta and "depth_ratio" not in meta, f"{view} unversioned projection")
        w, h = SIZE[0] / scale, SIZE[1] / vertical
        if view == "Play":
            # The launch framing is clamped by Surveyor at the map edges.
            anchor = [origin + world * METRE for origin, world in zip(FIT_ORIGIN, PASS_FOCUS)]
            x, y = [max(0, min(c - n / 2, limit - n)) for c, n, limit in zip(anchor, (w, h), SIZE)]
            expected = (x, y, w, h)
        else:
            east, south = VIEWS[view]
            expected = (east * (SIZE[0] - w), south * (SIZE[1] - h), w, h)
        rect = meta["fit_pixels"]
        # All four Play views must reach their corner and the centre.
        require(len(rect) == 4 and all(number(a) and abs(a - b) < .01 for a, b in zip(rect, expected)),
                f"{view} incorrect coverage or overlap")
        groups = meta["cells"]
        require(isinstance(groups, dict) and groups.keys() == set(GROUPS), f"{view} missing cell groups")
        for group, entries in groups.items():
            require(isinstance(entries, dict), f"{view} malformed {group} positions")
            if depth:
                require(isinstance(origins[group], dict) and origins[group].keys() == entries.keys(),
                        f"{view} {group} missing pixel coordinates")
            for unit, label in entries.items():
                require(re.fullmatch(r"[1-9][0-9]*", unit) and re.fullmatch(r"[A-I](?:[1-9]|1[0-6])", label),
                        f"{view} invalid {group} cell {unit} {label!r}")
                if depth:
                    point = origins[group][unit]
                    require(isinstance(point, list) and len(point) == 3 and all(number(n) for n in point),
                            f"{view} {group} {unit} invalid origin")
                    x, y, ground_y = point
                    # Cell references describe what a player sees on the model.
                    require(0 <= x < SIZE[0] and 0 <= y < SIZE[1] and
                            label == chr(65 + int(y // CELL)) + str(1 + int(x // CELL)),
                            f"{view} {group} {unit} does not land in {label}")
                    # Compare the foot in Fit pixels, not a raised bridge, wing
                    # or other model origin projected as a point on the road.
                    foot = (rect[0] + x / scale, rect[1] + ground_y / vertical)
                    same = feet.setdefault((group, unit), foot)
                    require(math.dist(foot, same) < .25,
                            f"{view} {group} {unit} ground projection drifts at {label}")
                    continue
                # Historical 29 and 35 degree records use one scalar zoom and
                # provide only cell bounds. Preserve that archival check.
                left = rect[0] + (int(label[1:]) - 1) * CELL / scale
                top = rect[1] + (ord(label[0]) - ord("A")) * CELL / scale
                key = (group, unit)
                x, y, r, b = bounds.get(key, (0, 0, *SIZE))
                bounds[key] = max(x, left), max(y, top), min(r, left + CELL / scale), min(b, top + CELL / scale)
                x, y, r, b = bounds[key]
                require(x <= r + .01 and y <= b + .01, f"{view} inconsistent {group} {unit} at {label}")
    fit = views["StandardFit" if comparison else "Fit"]["cells"]
    for group in GROUPS:
        if comparison:
            for tilt in TILTS:
                full = views[tilt + "Fit"]["cells"][group]
                inset = views[tilt + "Play"]["cells"][group]
                require(full.keys() == fit[group].keys() and inset.keys() <= full.keys(),
                        f"{tilt} inconsistent {group} IDs")
        else:
            combined = set().union(*(v["cells"][group] for name, v in views.items() if name != "Fit"))
            require(combined == fit[group].keys(), f"Fit and Play disagree on visible {group}")
    require(len(fit["towers"]) == data["crews"] and all(str(i) in fit["towers"] for i in data["firing"]),
            "missing crew or firing ID in Fit")
    require(data["ground"] <= len(fit["enemies"]) <= data["vehicles"], "vehicle count outside recorded range")


def verify(folder):
    comparison = (folder / "Tilts.json").is_file()
    manifest = "Tilts.json" if comparison else "Frame.json"
    with (folder / manifest).open(encoding="utf-8") as src:
        data = json.load(src, object_pairs_hook=unique_keys)
    busy(data, "deadwater" if comparison else folder.name)
    if comparison:
        views = {m["tilt"] + m["view"]: m for m in data["views"]}
        keys = {tilt + view for tilt in TILTS for view in ("Fit", "Play")}
    else:
        views = {m["view"]: m for m in data["views"]}
        keys = set(VIEWS)
    require(len(data["views"]) == len(keys) and views.keys() == keys, "missing or duplicate views")
    check_cells(data, views, comparison)
    files, images = set(), {}
    for name, view in views.items():
        expected = {f"{name}.png"} if comparison else {f"{name}-HUD.png", f"{name}-Clear.png"}
        shots = view["shots"]
        require(len(shots) == len(expected) and {s["file"] for s in shots} == expected,
                f"{name} missing or misnamed shots")
        for shot in shots:
            path = folder / shot["file"]
            require(path.is_file() and not path.is_symlink(), f"{path.name} not a regular frame")
            require(shot["sha256"] not in files, f"{path.name} duplicate hash")
            files.add(shot["sha256"])
            payload = png(path, shot["sha256"])
            require(payload not in images, f"{path.name} duplicate image data")
            images[payload] = (path.name, shot["sha256"], data["map"], data.get("state_sha256"))
    expected = {shot["file"] for v in views.values() for shot in v["shots"]}
    if not comparison:
        require({p.name for p in folder.iterdir() if p.suffix.lower() == ".png"} == expected, "extra PNGs")
    print(f"{folder}  W{data['wave']} tick {data['tick']}  {len(files)} native frames verified")
    return images


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", nargs="+", type=Path, help="folder containing Frame.json or Tilts.json")
    seen = {}
    failed = False
    for folder in parser.parse_args().folder:
        try:
            images = verify(folder)
            for digest in seen.keys() & images.keys():
                # The shared reference anchors the two independent Pass runs.
                past, now = seen[digest], images[digest]
                require(past and {past[0], now[0]} == {"Fit-HUD.png", "StandardFit.png"}
                        and past[1:] == now[1:] and now[2] == "deadwater" and now[3],
                        "image repeated in another folder")
                images[digest] = None  # never accept a third copy
            seen.update(images)
        except (OSError, ValueError, TypeError, KeyError, OverflowError) as exc:
            print(f"{folder}  FAIL  {exc}", file=sys.stderr)
            failed = True
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
