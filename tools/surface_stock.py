"""Bake seamless linear material data for the world and convoy shaders.

R is broad oxidation and compacted dirt, G carries scuffs and runoff,
B is fine pitting. Run with NumPy and SciPy. No input image is required.
"""
from pathlib import Path
from struct import pack
from zlib import compress, crc32
import numpy as np
from scipy.ndimage import gaussian_filter, zoom

BASE = 512
N = 2048


def grain(rng, sigma, size=BASE):
    a = gaussian_filter(rng.standard_normal((size, size)), sigma, mode="wrap")
    return a / a.std()


def refine(base, detail):
    """Retain the original deposits at fit and introduce relief at close zoom."""
    scale = N // BASE

    def enlarge(values):
        # Align texel centres and wrap the cubic filter across both seams.
        return zoom(values, scale, order=3, mode="grid-wrap", grid_mode=True)

    fine = enlarge(base) + detail
    # The old map is now mip 2. Restore its local averages with a smooth
    # correction so the fine pits don't introduce square cell boundaries.
    averages = fine.reshape(BASE, scale, BASE, scale).mean(axis=(1, 3))
    fine += enlarge(base - averages)
    return np.clip(np.rint(127 + 54 * fine), 0, 255).astype(np.uint8)


def chunk(key, value):
    return pack(">I", len(value)) + key + value + pack(">I", crc32(key + value))


def main():
    rng = np.random.default_rng(613)
    soil = .65 * grain(rng, 27) + .54 * grain(rng, 11) + .35 * grain(rng, 4) + .24 * grain(rng, 1.5)
    runoff = .59 * grain(rng, (8, 1.9)) + .51 * grain(rng, 2.6) + .46 * grain(rng, .76)
    pitting = .81 * grain(rng, .51) + .44 * grain(rng, 1.23) + .21 * grain(rng, 3.2)
    raw = np.empty((N, N, 3), dtype=np.uint8)
    raw[:, :, 0] = refine(soil, .085 * grain(rng, 1.4, N))
    raw[:, :, 1] = refine(runoff, .24 * grain(rng, (3.7, .79), N))
    raw[:, :, 2] = refine(pitting, .48 * grain(rng, .66, N))
    stream = b"".join(b"\0" + row.tobytes() for row in raw)
    header = pack(">2I5B", N, N, 8, 2, 0, 0, 0)
    stock = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", compress(stream, 9)) + chunk(b"IEND", b"")
    (Path(__file__).resolve().parents[1] / "art" / "surface.png").write_bytes(stock)


if __name__ == "__main__":
    main()
