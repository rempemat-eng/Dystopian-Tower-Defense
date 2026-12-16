"""Encode cycle_review.gd's synchronized Issue / Q / E takes and production sounds."""
import argparse
from pathlib import Path
import subprocess

FPS = 25
PIXELS = (1536, 736)
STRIKE = 800


def encode(raw, destination):
    frames, tail = divmod(raw.stat().st_size, 3 * PIXELS[0] * PIXELS[1])
    if tail or frames < FPS:
        raise ValueError(f"Incomplete recording {raw}")
    args = ["ffmpeg", "-hide_banner", "-nostdin", "-loglevel", "error", "-y",
            "-f", "rawvideo", "-framerate", str(FPS), "-video_size", "%dx%d" % PIXELS,
            "-pix_fmt", "rgb24", "-i", str(raw), "-i", str(raw.with_suffix(".wav"))]
    sound = "[1:a]adelay=%d:all=1,apad=whole_dur=6[cue]" % STRIKE
    if raw.stem == "mortar":
        args.extend(["-i", str(raw.with_name("impact.wav"))])
        sound = (f"[1:a]adelay={STRIKE}:all=1[a];[2:a]adelay={STRIKE+420}:all=1[b];"
                 "[a][b]amix=inputs=2:normalize=0,apad=whole_dur=6[cue]")
    if raw.stem == "nest":
        # The monitor plays the three Issue chairs, not all three crews together.
        sound = ("[1:a]asplit=3[q][r][s];"
                 f"[q]adelay={STRIKE}:all=1[a];[r]adelay={STRIKE+84}:all=1[b];"
                 f"[s]adelay={STRIKE+168}:all=1[c];"
                 "[a][b][c]amix=inputs=3:normalize=0,volume=0.72,apad=whole_dur=6[cue]")
    path = destination / (raw.stem + ".mp4")
    subprocess.run(args + ["-filter_complex", sound, "-map", "0:v", "-map", "[cue]",
                           "-t", str(frames / FPS), "-c:v", "libx264", "-crf", "14",
                           "-threads", "2", "-preset", "veryfast", "-pix_fmt", "yuv420p",
                           "-movflags", "+faststart", "-c:a", "aac", "-ar", "44100",
                           "-b:a", "128k", str(path)], check=True)
    print(path, frames, flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("raw", type=Path)
    parser.add_argument("destination", type=Path)
    parser.add_argument("crews", nargs="*")
    args = parser.parse_args()
    args.destination.mkdir(parents=True, exist_ok=True)
    for name in args.crews or sorted(p.stem for p in args.raw.glob("*.rgb")):
        encode(args.raw / (name + ".rgb"), args.destination)
