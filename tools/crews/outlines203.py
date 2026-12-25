"""Measure every active pair from compare203.gd -- OUTPUT all, using the same masks as the sheets."""

import argparse
import csv
from itertools import combinations
import json
from pathlib import Path

from sheets203 import silhouette


STAGES = ("I", "II", "III", "L1", "L2", "L3", "R1", "R2", "R3")
PURCHASES = {
    ("I", "II"), ("II", "III"),
    ("III", "L1"), ("L1", "L2"), ("L2", "L3"),
    ("III", "R1"), ("R1", "R2"), ("R2", "R3"),
}


def kind(a, b):
    if (a, b) in PURCHASES:
        return "Purchase"
    if a.startswith("L") and b == "R" + a[1:]:
        return "Branches"
    return "Other"


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("frames", type=Path)
    ap.add_argument("csv", type=Path)
    args = ap.parse_args()
    roster = json.loads((args.frames / "roster.json").read_text())
    rows = []
    for key, name in roster.items():
        for a, b in combinations(STAGES, 2):
            score = silhouette(args.frames, key, (a, b), "100")
            rows.append((score, name, kind(a, b), a, b))
    with args.csv.open("w", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(["Crew", "Comparison", "First", "Second", "Play 100% outline difference (%)", "Below 5%"])
        for score, name, test, a, b in sorted(rows):
            writer.writerow([name, test, a, b, f"{score:.3f}", "Yes" if score < 5 else "No"])
            if score < 5:
                print(f"{name:16} {test:8} {a:3} {b:3} {score:.2f}%")
    print(f"{len(roster)} crews, {len(rows)} pairs, {sum(row[0] < 5 for row in rows)} below 5%")


if __name__ == "__main__":
    main()
