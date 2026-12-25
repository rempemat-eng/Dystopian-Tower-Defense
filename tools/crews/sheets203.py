"""Set paired native-size portraits from compare203.gd on neutral ledger cards."""
from pathlib import Path
import argparse

from PIL import Image, ImageChops, ImageDraw, ImageFont

BASE = Path(__file__).resolve().parents[2]
FONTS = BASE / "art/fonts"
PAPER, LIGHT, INK = "#e6dcc5", "#afc1bb", "#182529"
LINE, PLATE, FIELD = "#425254", "#b0a494", "#8e877b"
ACCENTS = {"salvage": "#93ae85", "road": "#e0a265", "signals": "#91b9ce"}
# Codes and names follow the shift ledger. R is the E key.
CARDS = {
    "comb": ("Road comb", "road", [
        ("I", "Spike strip", "Five larger teeth lead the strip. Two folded links lie across the skid."),
        ("L3", "Both verges", "The high reels are gone. The spares ride in the cradle behind the teeth."),
        ("R3", "Axle stop", "The upright stop board is gone. The low stop roller stays on its two braces.")]),
    "blade": ("Blade crew", "salvage", [
        ("I", "Quarry saw", "The bare swing arm sets the starting silhouette."),
        ("II", "Spare disc rack", "Two spare discs travel upright on the back of the turning bed."),
        ("III", "Coolant tank", "A strapped header tank rises beside the discs.")]),
    "decant": ("Stand scale", "salvage", [
        ("I", "Weigh beam", "The end of the weigh beam stays clear."),
        ("II", "Measure can", "A graduated flask stands on a separate stool."),
        ("III", "Dip pipe", "A tall return pipe bends over the measuring flask.")]),
    "gang": ("Line gang", "road", [
        ("I", "Cable hook", "The crew has a clear working side beside the hook."),
        ("II", "Rope cutter", "A raised shear sits on the side of the frame."),
        ("III", "Crank wheel", "The large reduction wheel projects beyond the shear.")]),
    "capstan": ("Mooring post", "salvage", [
        ("I", "Mooring winch", "The winch and its working cable stay in the open."),
        ("II", "Hemp coil", "A second hawser rides upright in two saddles."),
        ("III", "Bollards", "Two belaying heads rise above the coil.")]),
    "condenser": ("Condenser", "signals", [
        ("III", "Header tank", "The tank leaves the drive wheel and water glass clear."),
        ("R1", "Cold return", "The right refit keeps the return assembly beside the fan."),
        ("R2", "Radiator bank", "An outboard bank of fins widens the machine on its own braced frame.")]),
    "standpipe": ("Standpipe", "road", [
        ("I", "Water cannon", "One nozzle on the same low swivel, with the controls in reach."),
        ("II", "Gauge manifold", "Two pressure gauges sit in a protective frame on the right."),
        ("III", "Charge pump", "The pump extends to the left, with a spoked flywheel at the front."),
        ("L3", "Return main", "Twin stays brace the longer barrel for the return surge."),
        ("R3", "Washdown", "A flared shoe spreads one outlet into a wide, flat sheet of water.")]),
}


def frame(folder, job, tag, view):
    with Image.open(folder / f"{job}-{tag}-{view}.png") as im:
        panel = im.convert("RGBA")
    assert panel.size == ((620, 520) if view == "close" else (224, 192))
    x, y, w, h = panel.getbbox()
    assert x > 0 and y > 0 and w < panel.width and h < panel.height
    return panel


def silhouette(folder, job, tags, view):
    a, b = (frame(folder, job, t, view).getchannel("A").point(lambda i: 255 if i >= 128 else 0) for t in tags)
    diff = ImageChops.difference(a, b).histogram()[255]
    return 100 * diff / ImageChops.lighter(a, b).histogram()[255]


def sheet(index, job, before, after, out):
    name, dept, rows = CARDS[job]
    proposal = job == "standpipe"
    accent = ACCENTS[dept]
    last = 177 + 600 * len(rows) + (476 if proposal else 0)
    canvas = Image.new("RGB", (1840, last + 58), INK)
    pen = ImageDraw.Draw(canvas)

    def label(x, y, s, n=23, color=PAPER, bold=False):
        font = ImageFont.truetype(str(FONTS / f"barlow-{900 if bold else 500}.ttf"), n)
        assert x + pen.textlength(s, font=font) < canvas.width - 18
        pen.text((x, y), s, fill=color, font=font, anchor="lm")

    label(40, 30, "DUSTLINE      /      UNION WORKS      +      2.0.3", 20, LIGHT, True)
    label(40, 78, name.upper(), 54, PAPER, True)
    label(1200, 33, {"road": "ROAD GANG", "salvage": "SALVAGE AND WEIGHING", "signals": "SIGNALS"}[dept], 23, accent, True)
    label(1200, 77, "DESIGN STUDY   /   UNISSUED" if proposal else "CREW EQUIPMENT   /   COMPARISON", 22, LIGHT)
    label(1705, 65, f"{index:02}", 69, accent, True)
    pen.line((40, 118, 1800, 118), fill=LINE, width=2)
    prior = "90dbb9bf   /   STUDY" if proposal else "68ec38ad" if job == "comb" else "1b492540"
    label(40, 146, f"01     BEFORE     /     {prior}", 24, LIGHT, True)
    label(932, 146, "02     PROPOSAL ONLY     /     NOT IN PLAY" if proposal else "02     AFTER     /     WORKING MODEL", 24, accent, True)
    for i, (tag, part, note) in enumerate(rows):
        y = 177 + i * 600
        pen.rectangle((40, y, 1800, y + 50), "#2a393b")
        pen.rectangle((40, y, 113, y + 50), accent)
        label(57, y + 25, tag, 26, INK, True)
        label(132, y + 25, part, 27, PAPER, True)
        label(540, y + 25, note, 23, PAPER)
        for x, folder in [(40, before), (932, after)]:
            for k, view in enumerate(["close", "100", "165"]):
                tile = frame(folder, job, tag, view)
                xx = x if not k else x + 632
                yy = y + 61 + (266 if k == 2 else 0)
                pen.rectangle((xx, yy, xx + (619 if not k else 235), yy + (519 if not k else 253)), FIELD)
                text = "THREE-QUARTER" if not k else f"PLAY    {view}%"
                pen.rectangle((xx, yy, xx + (173 if not k else 235), yy + 34), "#364547")
                label(xx + 12, yy + 16, text, 18, PAPER, True)
                if k:
                    yy += 42
                    xx += 6
                canvas.paste(tile, (xx, yy), tile)
    if proposal:
        y = last - 476
        pen.rectangle((40, y, 1800, y + 50), "#2a393b")
        label(55, y + 25, "L3    /    TRAVERSE", 25, accent, True)
        label(379, y + 25, "The long nozzle turns on its collar. Both levers stay at the operator’s station.", 23)
        for quarter in range(4):
            x = 40 + 444 * quarter
            with Image.open(after / f"turn-{quarter}.png") as tile:
                assert tile.size == (428, 386)
                pen.rectangle((x, y + 61, x + 427, y + 446), FIELD)
                canvas.paste(tile, (x, y + 61), tile)
            pen.rectangle((x, y + 61, x + 73, y + 93), "#364547")
            label(x + 9, y + 78, f"{quarter * 90}°", 19, PAPER, True)
    label(40, last + 20, "STANDARD TILT    /    35°       +       PLAY VIEWS AT NATIVE 1920 × 1080 SCALE       +       COMPARE AT 100% IMAGE SIZE", 19, LIGHT, True)
    canvas.save(out / (name.replace(" ", "-") + ("-study" if proposal else "") + ".png"), compress_level=4)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("before", type=Path)
    ap.add_argument("after", type=Path)
    ap.add_argument("output", type=Path)
    ap.add_argument("jobs", nargs="*")
    args = ap.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for i, job in enumerate(CARDS, 1):
        if args.jobs and job not in args.jobs:
            continue
        sheet(i, job, args.before, args.after, args.output)
        if job == "comb":
            continue
        stages = [row[0] for row in CARDS[job][2]]
        pairs = list(zip(stages, stages[1:]))
        if job == "standpipe":
            pairs.insert(-1, ("III", "R3"))
        else:
            pairs = [(a, b) for a, b in pairs if a != "III"]
        for a, b in pairs:
            nums = [silhouette(d, job, (a, b), v) for v in ("100", "165") for d in (args.before, args.after)]
            print(f"{job} {a} to {b}", *(f"{n:.1f}" for n in nums), flush=True)


if __name__ == "__main__":
    main()
