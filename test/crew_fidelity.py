"""Audit the two matched columns. Requires NumPy, Pillow and no display.

CREW_MASKS=/tmp/crews godot --headless -s test/studio_proof.gd
python3 test/crew_fidelity.py /tmp/crews review/studio
"""
from pathlib import Path
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

TYPES = ("repeater", "pitch", "mortar", "sight", "rack", "flak", "comb", "winch", "standpipe", "watch")
NAMES = ("Ratchet", "Pitch pot", "Stovepipe", "Long sight", "Bottle rack", "Cloudburst",
         "Road comb", "Tow hook", "Standpipe", "Night watch")
H, W = 756, 740


def coverage(path):
    # Rasterize Godot's projected triangles at twice the sample rate to
    # retain ladder rungs. Ignore tiny gaps around the silhouette in both.
    xy = np.fromfile(path, "<f4").reshape(-1, 6)
    assert xy.shape[0] and np.isfinite(xy).all()
    mask = Image.new("L", (W * 2, H * 2))
    draw = ImageDraw.Draw(mask)
    for triangle in (xy * 2).round().astype(int).tolist():
        draw.polygon(triangle, fill=255)
    mask = mask.resize((W, H), Image.Resampling.BOX).point(lambda p: 255 if p >= 128 else 0)
    body = np.asarray(mask.filter(ImageFilter.MinFilter(3))) > 0
    rim = (np.asarray(mask) > 0) & ~body
    assert body.sum() > 10000 and rim.sum() > 500
    return body, rim


def light(rgb):
    r, g, b = rgb.astype(np.float32).transpose(2, 0, 1)
    return .26 * r + .63 * g + .11 * b


def edge(y):
    # Two-pixel differences suppress isolated path-tracing noise.
    return np.maximum(abs(y[2:, 1:-1] - y[:-2, 1:-1]), abs(y[1:-1, 2:] - y[1:-1, :-2]))


def compare(concept, engine, coverage_path):
    body, rim = coverage(coverage_path)
    x = light(concept)
    y = light(engine)
    # Solve only an integer translation in native pixels. Neither the
    # orientation nor magnification nor colour is fitted to the picture.
    a = edge(x)
    b = edge(y)
    a[:, :188] = 0  # The standing figure occupies the left margin.
    fft = lambda v: np.fft.rfft2(np.clip(v - 12, 0, 50), (1024, 1024), axes=(0, 1))
    score = np.fft.irfft2(fft(a) * np.conj(fft(b)))
    low = -95
    best = score[np.arange(low, 96)[:, None], np.arange(30, 200)]
    iy, ix = np.unravel_index(np.argmax(best), best.shape)
    dy, dx = int(iy) + low, int(ix) + 30
    # Work in the same world-space support for every measurement.
    cy, cx = np.mgrid[:H, :W]
    cy += dy
    cx += dx
    valid = (cy >= 0) & (cy < x.shape[0]) & (cx >= 188) & (cx < x.shape[1])
    rim &= valid
    body &= valid
    row, col = cy[body], cx[body]
    ref = concept[row, col].astype(np.int16)
    got = engine[body].astype(np.int16)
    contour = Image.fromarray(np.pad(a > 32, 1).astype("uint8")).filter(ImageFilter.MaxFilter(9))
    hit = np.asarray(contour)[cy[rim], cx[rim]].mean()
    r, g = x[row, col], y[body]
    return [dx, dy, 100 * hit, abs(got - ref).mean(), np.median(r), np.median(g),
            100 * (r < 20).mean(), 100 * (g < 20).mean()]


def main(masks, root):
    scores = []
    for n, key in enumerate(TYPES, 1):
        name = "Crew%02d.png" % n
        frame = np.asarray(Image.open(root / name).convert("RGB"))
        assert frame.shape == (2720, 2090, 3)
        assert np.array_equal(frame[300:2626, :900], np.asarray(Image.open("review/v1.3/rc/" + name).convert("RGB"))[300:2626, :900])
        for slot in range(3):
            row = 300 + slot * 785
            art = frame[row:row + H]
            title = f"[{n:02d} {NAMES[n - 1]}]({name}) {'I' if slot == 0 else ['III A', 'III B'][slot - 1]}"
            result = compare(art[:, 40:890], art[:, 930:1670], masks / (key + str(slot) + ".xy"))
            scores.append([title] + result)
            print(title, np.round(result, 1), flush=True)
    report = """# Thirty matched views

Each left crop is checked against its original plate. The centre uses the live High mesh at 29° elevation, 25° azimuth and 142 pixels per study metre. The right-hand play view has a different scale and is excluded.

The mesh supplies the measurement area. We discard the outside pixel and the scale figure's margin, align by whole-pixel translation alone, then compare the remaining bodywork. **Edge** counts the percentage of the projected silhouette within four pixels along each axis of a strong contrast in the reference (over 32 levels across two pixels). Wood grain, shadows and noise can also trigger it. **Error** is mean absolute channel difference on the 0–255 scale. **Light** is median display brightness weighted 26% red, 63% green, 11% blue. **Dark** counts body pixels below 20. Paired figures give concept then engine.

These describe geometry and tone. They cannot decide whether a material feels real. The two columns use different renderers, lighting models and amounts of surface detail.

| Crew | Δx | Δy | Edge % | Error | Light | Dark % |
|---|---:|---:|---:|---:|---:|---:|
"""
    scores.append(["Median"] + list(np.median([s[1:] for s in scores], axis=0)))
    for title, dx, dy, edge_hit, error, ref, game, r_dark, g_dark in scores:
        report += f"| {title} | {dx:g} | {dy:g} | {edge_hit:.1f} | {error:.1f} | {ref:.1f} / {game:.1f} | {r_dark:.1f} / {g_dark:.1f} |\n"
    (root / "Fidelity.md").write_text(report)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
