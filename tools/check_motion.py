"""Verify the offline review set. Requires FFmpeg and ffprobe on PATH."""

import array
import json
import re
import subprocess
import sys
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REVIEW = ROOT / "review" / "anim"
FPS = 25
RELEASE = 20
SAMPLE_RATE = 16000


def check(ok, why):
    if not ok:
        raise ValueError(why)


def decode(path, *args):
    return subprocess.check_output([
        "ffmpeg", "-nostdin", "-v", "error", "-xerror", "-threads", "1",
        "-filter_threads", "1", "-i", str(path), *args, "-",
    ])


def sound(path):
    raw = decode(path, "-vn", "-ac", "1", "-ar", str(SAMPLE_RATE), "-f", "s16le")
    pcm = array.array("h", raw)
    if sys.byteorder != "little":
        pcm.byteswap()
    # Leave room for AAC pre-echo, but reject the cue arriving a frame early.
    onset = next((i for i, x in enumerate(pcm) if abs(x) > 128), None)
    check(onset is not None and abs(onset / SAMPLE_RATE - RELEASE / FPS) < 1 / FPS,
          f"{path.name} missing or shifted release cue")
    if path.stem == "mortar":
        at = round((RELEASE / FPS + .42) * SAMPLE_RATE)
        check(max(map(abs, pcm[at:at + 1600]), default=0) > 512, "Missing Stovepipe impact")


def recording(path, family):
    specs = {"crews": (1536, 736, FPS), "maps": (1920, 1080, 15), "fleet": (1536, 500, FPS)}
    w, h, rate = specs[family]
    probe = subprocess.check_output(["ffprobe", "-v", "error", "-show_streams",
                                     "-of", "json", str(path)])
    streams = json.loads(probe)["streams"]
    check([s["codec_type"] for s in streams] ==
          (["video", "audio"] if family == "crews" else ["video"]), f"{path.name} stream order")
    v = streams[0]
    check((v["width"], v["height"], Fraction(v["r_frame_rate"])) == (w, h, rate),
          f"{path.name} size or frame rate")
    frames = int(v["nb_frames"])
    if family == "crews":
        check(frames > RELEASE + 20, f"{path.name} incomplete recovery")
        sound(path)
    else:
        check(frames == (32 if family == "maps" else 78), f"{path.name} shortened take")

    # Decode every frame. Ignore titles, timers, progress bars, the strip and
    # the moving boards when sampling the three post or vehicle silhouettes.
    width = 288
    height = 120 if family == "maps" else 96
    crop = {"crews": "crop=1536:384:0:78,", "fleet": "crop=1536:360:0:66,", "maps": ""}[family]
    raw = decode(path, "-an", "-vf", f"{crop}scale={width}:{height}", "-pix_fmt", "gray", "-f", "rawvideo")
    stride = width * height
    check(len(raw) == frames * stride, f"{path.name} decoder lost frames")
    if family == "maps":
        for i in range(1, frames):
            check(raw[(i-1)*stride:i*stride] != raw[i*stride:(i+1)*stride],
                  f"{path.name} repeated frame {i}")
    else:
        # A hit on a lane dummy alone must never count as crew movement.
        for column in range(3):
            def pose(frame):
                start = frame * stride + column * 96 + 4
                return b"".join(raw[pos:pos + 88] for pos in range(start, start + stride, width))

            base = pose(0)
            peak = max(sum(abs(a - b) > 14 for a, b in zip(base, pose(i)))
                       for i in range(RELEASE - 2, frames, 3))
            check(peak > 4, f"{path.name} column {column + 1} has no visible motion")
    return frames


def main():
    desk = (REVIEW / "Review.html").read_text()
    links = (REVIEW / "README.md").read_text()
    files = 0
    frames = 0
    for family, count in (("crews", 21), ("maps", 8), ("fleet", 1)):
        paths = ([REVIEW / "../roster/Acceleration.mp4"] if family == "fleet"
                 else sorted((REVIEW / family).glob("*.mp4")))
        check(len(paths) == count, f"{family} requires {count} clips")
        for path in paths:
            url = path.relative_to(REVIEW).as_posix()
            check(desk.count(f'"{url}"') == 1, f"Missing or duplicate viewer entry for {url}")
            check(re.search(r"\]\(" + re.escape(url) + r"\)", links), f"Missing checklist link to {url}")
            frames += recording(path, family)
            files += 1
            print("PASS", url, flush=True)
    print(files, "clips,", frames, "decoded frames. Review the motion and intersections by eye.")


if __name__ == "__main__":
    main()
