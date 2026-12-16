#!/usr/bin/env python3
"""Meter short gameplay clips, with the same windows for the old and new mix.

Run python3 tools/meter_mix.py before.mp4 after.mp4 with NumPy and FFmpeg
installed. Use --check for a busy Play clip at the default levels only.
"""
import argparse
import re
import subprocess

import numpy as np

RATE = 48000
WINDOW = RATE // 20


def meter(path):
    ffmpeg = ["ffmpeg", "-nostats", "-hide_banner", "-i", path, "-vn", "-map", "0:a:0"]
    report = subprocess.run(
        ffmpeg + ["-af", "ebur128=peak=true", "-f", "null", "-"],
        capture_output=True, check=True, text=True,
    ).stderr.split("Summary:")[-1]
    lufs = float(re.search(r"I:\s+(-?[\d.]+) LUFS", report)[1])
    peak = float(re.search(r"Peak:\s+(-?[\d.]+) dBFS", report)[1])
    data = subprocess.check_output(
        ffmpeg + ["-loglevel", "error", "-ac", "2", "-ar", str(RATE), "-f", "f32le", "-"]
    )
    samples = np.frombuffer(data, dtype="<f4").reshape(-1, 2).astype(float)
    n = len(samples)
    if n < WINDOW:
        raise ValueError("At least 50 ms of audio required")

    # Sum channel powers, avoiding phase cancellation when two channels differ.
    spectrum = (abs(np.fft.rfft(samples, axis=0)) ** 2).sum(axis=1)
    freq = np.fft.rfftfreq(n, 1 / RATE)
    power = spectrum.sum()
    if power == 0:
        raise ValueError("Silent audio")
    blocks = samples[:n - n % WINDOW].reshape(-1, WINDOW, 2)
    rms = 10 * np.log10((blocks ** 2).mean(axis=(1, 2)) + 1e-10)
    lift = rms.max() - np.median(rms)
    sample_peak = 20 * np.log10(abs(samples).max())

    print(f"{path} ({n/RATE:.2f} s)")
    print(f"  {lufs:.1f} LUFS integrated | {peak:.1f} dBTP | {sample_peak:.2f} dBFS sample peak")
    print(f"  50 ms RMS median {np.median(rms):.2f} dBFS | loudest {rms.max():.2f} dBFS | lift {lift:.2f} dB")
    for low, high in [(0, 200), (100, 250), (1000, 24000), (2000, 5000)]:
        band = spectrum[(freq >= low) & (freq < high)].sum()
        print(f"  {low}–{high} Hz {100*band/power:.2f}%")
    return -17 <= lufs <= -15 and -2 <= peak <= -.5 and 10 <= lift <= 15


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("clips", nargs="+")
    parser.add_argument("--check", action="store_true",
                        help="Require −16 ±1 LUFS, −2 to −0.5 dBTP and 10 to 15 dB lift")
    args = parser.parse_args()
    passed = [meter(path) for path in args.clips]
    if args.check and not all(passed):
        raise SystemExit("Outside the target mix range")
