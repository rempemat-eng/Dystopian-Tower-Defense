"""Print the 35° comparison sheets and audit them with NumPy and Pillow.

blender -b --factory-startup -t 2 --python-exit-code 1 -P test/crew_relight.py -- /tmp/35
godot --windowed --resolution 1920x1080 --audio-driver Dummy -s test/studio_proof.gd -- /tmp/35 full
python3 test/crew_fidelity.py /tmp/35 review/studio --publish
python3 test/crew_fidelity.py /tmp/35 review/union --publish --sites

To recheck existing sheets without Blender or a display, use
CREW_MASKS=/tmp/35 godot --headless -s test/studio_proof.gd
python3 test/crew_fidelity.py /tmp/35 review/studio
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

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
    mask = np.asarray(mask) > 0
    body = window(mask, 1, np.logical_and)
    rim = mask & ~body
    assert body.sum() > 10000 and rim.sum() > 500
    return body, rim


def window(mask, radius, operation):
    # Binary erosion/dilation over the same square window as the original
    # comparison, separable along X and Y to avoid sorting every window.
    for axis in (0, 1):
        pad = [(0, 0), (0, 0)]
        pad[axis] = (radius, radius)
        padded = np.pad(mask, pad, mode="edge")
        mask = operation.reduce(np.lib.stride_tricks.sliding_window_view(
            padded, radius * 2 + 1, axis=axis), axis=-1)
    return mask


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
    # Offline and engine frames share the same axis-aligned silhouette
    # centre, at (490,378) and (370,378) respectively. Use this exact
    # integer offset for every row. No fitting to the two images.
    dx, dy = 120, 0
    a = edge(x)
    a[:, :140] = 0
    # Work in the same world-space support for every measurement.
    cy, cx = np.mgrid[:H, :W]
    cy += dy
    cx += dx
    valid = (cy >= 0) & (cy < x.shape[0]) & (cx >= 140) & (cx < x.shape[1])
    rim &= valid
    body &= valid
    row, col = cy[body], cx[body]
    ref = concept[row, col].astype(np.int16)
    got = engine[body].astype(np.int16)
    contour = window(np.pad(a > 32, 1), 4, np.logical_or)
    hit = contour[cy[rim], cx[rim]].mean()
    r, g = x[row, col], y[body]
    return [100 * hit, abs(got - ref).mean(), np.median(r), np.median(g),
            100 * (r < 20).mean(), 100 * (g < 20).mean()]


def raw(path, w, h):
    pixels = np.fromfile(path, np.uint8).reshape(h, w, 3)
    assert np.std(pixels) > 8, f"Empty capture at {path}"
    return pixels


def blocks(masks, n):
    # Use the first release's type and copy. Only the camera labels and
    # native comparison rectangles are replaced. The staff never appears in play.
    head = raw(masks / "headers.rgb", 2090, 280)
    yield 1380, 95, head[:85, 1380:]
    for left, right in [(40, 890), (930, 1670)]:
        yield left, 223, head[100:167, left:right]
    yield 0, 2649, head[191:262, :1850]
    for slot in range(3):
        stem = f"{n:02d}-{slot}"
        ref = np.asarray(Image.open(masks / f"reference-{stem}.png").convert("RGB"))
        assert ref.shape == (H, 850, 3)
        row = 300 + 785 * slot
        yield 40, row, ref
        yield 930, row, raw(masks / f"{stem}.rgb", W, H)
        yield 1710, row + 260, raw(masks / f"play-{stem}.rgb", 340, 236)


def publish(masks, dest, n):
    sheet = Image.open(Path("review/v1.3/rc") / dest.name).convert("RGB")
    # A write interrupted between plates must leave the last complete one.
    parts = list(blocks(masks, n))
    for x, y, crop in parts:
        sheet.paste(Image.fromarray(crop), (x, y))
    dest.parent.mkdir(exist_ok=True, parents=True)
    temporary = dest.with_suffix(".writing")
    sheet.save(temporary, "PNG", compress_level=4)
    check = np.asarray(Image.open(temporary))
    for x, y, crop in parts:
        h, w, _ = crop.shape
        assert np.array_equal(check[y:y+h, x:x+w], crop)
    temporary.replace(dest)


def main(masks, root, publish_frames=False, subset=()):
    scores = []
    for n, key in enumerate(TYPES, 1):
        if subset and n not in subset:
            continue
        name = "Crew%02d.png" % n
        if publish_frames:
            publish(masks, root / name, n)
        frame = np.asarray(Image.open(root / name).convert("RGB"))
        assert frame.shape == (2720, 2090, 3)
        for slot in range(3):
            row = 300 + slot * 785
            art = frame[row:row + H]
            title = f"[{n:02d} {NAMES[n - 1]}]({name}) {'I' if slot == 0 else ['III A', 'III B'][slot - 1]}"
            result = compare(art[:, 40:890], art[:, 930:1670], masks / (key + str(slot) + ".xy"))
            scores.append([title] + result)
            print(title, np.round(result, 1), flush=True)
    if subset:
        return scores
    write_report(root, scores)


def write_report(root, scores):
    assert len(scores) == 30
    report = """# Thirty matched views at 35°

[Previous 29° sheets and measurements](https://github.com/rempemat-eng/Dystopian-Tower-Defense/blob/850fd9cbf21b7f457e368121bfed7420019e14d3/review/studio/Fidelity.md)

**Blender** shows a fresh Cycles exposure of each original construction using the study's procedural material library. The previous standing figure was available only in the 29° images. A 1.76 m survey staff replaces it. **Engine** uses the live High assembly, paint and shadows on a neutral floor. Both use 35° elevation, 25° azimuth and 142 pixels per study metre. **Play** is a 340 × 236 crop of a 1920 × 1080 High frame on Deadwater Pass at 165% zoom. These crews occupy actual sites and face the crossing. Only the budget and facing are staged and the interface is hidden. All three columns use native pixels, with no resampling or post sharpening.

The table compares the two close views. Play has a different scale and bearing, so it stays outside the score. A five-sample studio exposure retains some visible grain in shadow. The sun, fill light and floor differ from both Godot and the previous study. Use the 29° link to compare the views by eye. A change in the numbers alone cannot isolate the effect of pitch.

The mesh supplies the measurement area. We discard the outside pixel and the staff's margin. The two cameras put the silhouette centre at x = 490 and 370 respectively. The comparison uses this same 120-pixel shift for all 30 pairs without fitting any images. **Edge** counts the percentage of the projected silhouette within four pixels along each axis of a strong contrast in the reference (over 32 levels across two pixels). Wood grain, shadows and noise can also trigger it. **Error** is mean absolute channel difference on the 0–255 scale. **Light** is median display brightness weighted 26% red, 63% green, 11% blue. **Dark** counts body pixels below 20. Paired figures give concept then engine.

These describe geometry and tone. They cannot decide whether a material feels real. The two columns use different renderers, lighting models and amounts of surface detail.

| Crew | Edge % | Error | Light | Dark % |
|---|---:|---:|---:|---:|
"""
    scores.append(["Median"] + list(np.median([s[1:] for s in scores], axis=0)))
    for title, edge_hit, error, ref, game, r_dark, g_dark in scores:
        report += f"| {title} | {edge_hit:.1f} | {error:.1f} | {ref:.1f} / {game:.1f} | {r_dark:.1f} / {g_dark:.1f} |\n"
    report += """
## Reproduce

The [publication script](../../test/crew_fidelity.py) lists both capture commands. For each plate it verifies every embedded source rectangle byte for byte after PNG encoding. The projection check can run separately from Blender and requires no display.
"""
    (root / "Fidelity.md").write_text(report)


def road_crops(masks, root, subset):
    """Save the same Play rectangles separately for side-by-side review."""
    site = root / "play"
    site.mkdir(exist_ok=True, parents=True)
    for n in subset or range(1, len(TYPES) + 1):
        panel = np.asarray(Image.open(root / f"Crew{n:02d}.png").convert("RGB"))
        for slot in range(3):
            key = f"{n:02d}-{slot}"
            data = raw(masks / f"play-{key}.rgb", 340, 236)
            top = 560 + 785 * slot
            assert np.array_equal(data, panel[top:top+236, 1710:2050])
            target = site / (key + ".png")
            Image.fromarray(data).save(target)
            assert np.array_equal(data, np.asarray(Image.open(target)))


if __name__ == "__main__":
    from argparse import ArgumentParser
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("masks", type=Path)
    parser.add_argument("root", type=Path)
    parser.add_argument("--publish", action="store_true", help="Compose sheets from native captures first")
    parser.add_argument("--crew", nargs="+", type=int, choices=range(1, 11), default=[])
    parser.add_argument("--sites", action="store_true", help="Also export the native Play crops")
    args = parser.parse_args()
    main(args.masks, args.root, args.publish, args.crew)
    if args.sites:
        road_crops(args.masks, args.root, args.crew)
