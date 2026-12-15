"""Verify and measure the native plates from test/crew_proof.gd.

Run with Pillow and NumPy. These samples include some ground and framing
changes, so they describe the rendered frames, not the materials in isolation.
"""
from pathlib import Path

import numpy as np
from PIL import Image

REVIEW = Path(__file__).resolve().parents[1] / "review"


def read(path):
    with Image.open(path) as image:
        if image.size != (2090, 2720):
            raise ValueError(f"Unexpected plate size in {path}")
        return np.asarray(image.convert("RGB"))


def sample(frame, x, y, side):
    box = frame[y - side // 2:y + side // 2, x - side // 2:x + side // 2]
    luma = box[:, :, 0] * .2126 + box[:, :, 1] * .7152 + box[:, :, 2] * .0722
    low, high = np.percentile(luma, [10, 90])
    return low, high, high - low


def main():
    # Every pixel outside the six live slots must match the offline study.
    fixed = np.ones((2720, 2090), dtype=bool)
    for row in range(3):
        y = 785 * row
        fixed[353 + y:1003 + y, 930:1670] = False
        fixed[560 + y:796 + y, 1710:2050] = False

    engines, plays, studies = [], [], []
    for number in range(1, 11):
        name = f"Crew{number:02d}.png"
        old = read(REVIEW / "v1.3/rc" / name)
        new = read(REVIEW / "angle" / name)
        if (old != new)[fixed].any():
            raise ValueError(f"Offline study or caption changed in {name}")
        for row in range(3):
            y = 678 + 785 * row
            studies.append(sample(new, 465, y, 360))
            engines.append([sample(frame, 1300, y, 220) for frame in (old, new)])
            # The new first Play slot excludes a clipped spill marker.
            plays.append([sample(old, 1880, y, 60), sample(new, 1880, y - (27 if row == 0 else 0), 60)])

    print("Medians across thirty samples in 8-bit luma units, P10 / P90 / P90−P10")
    print("Study", np.median(studies, axis=0))
    for name, data in (("Engine", engines), ("Play", plays)):
        before, after = np.median(data, axis=0)
        higher = sum(new[2] > old[2] for old, new in data)
        print(f"{name} {before} to {after}, wider span in {higher}/30")


if __name__ == "__main__":
    main()
