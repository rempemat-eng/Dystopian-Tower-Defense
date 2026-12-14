"""Bake seamless material data used by the world and convoy shaders.

R is broad oxidation and compacted dirt, G carries scuffs at roughly a
hand's width, B is fine pitting. Values are linear data, never UI colours.
"""
from pathlib import Path
from struct import pack
from zlib import compress, crc32
import numpy as np
from scipy.ndimage import gaussian_filter

N = 512
rng = np.random.default_rng(613)


def grain(sigma):
    a = gaussian_filter(rng.standard_normal((N, N)), sigma, mode="wrap")
    return a / a.std()


def chunk(key, value):
    return pack(">I", len(value)) + key + value + pack(">I", crc32(key + value))


def main():
    soil = .65 * grain(27) + .54 * grain(11) + .35 * grain(4) + .24 * grain(1.5)
    runoff = .59 * grain((8, 1.9)) + .51 * grain(2.6) + .46 * grain(.76)
    pitting = .81 * grain(.51) + .44 * grain(1.23) + .21 * grain(3.2)
    values = np.stack([soil, runoff, pitting], axis=2)
    raw = np.clip(np.rint(127 + 54 * values), 0, 255).astype(np.uint8)
    stream = b"".join(b"\0" + row.tobytes() for row in raw)
    header = pack(">2I5B", N, N, 8, 2, 0, 0, 0)
    stock = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", compress(stream, 9)) + chunk(b"IEND", b"")
    (Path(__file__).resolve().parents[1] / "art" / "surface.png").write_bytes(stock)


if __name__ == "__main__":
    main()
