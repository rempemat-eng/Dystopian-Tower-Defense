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
        ("I", "Spike strip", "Five hinged teeth on a low launch rail. The return drum sits below the points."),
        ("L3", "Both verges", "The spare links sit in a shallow cradle behind the strip."),
        ("R3", "Axle stop", "The arresting chain returns through the braced rear roller.")]),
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
        ("I", "Water cannon", "One swivel, one long monitor tip and one shut-off wheel. The pressure dial faces the operator.")]),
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
    last = 177 + 600 * len(rows)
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
    label(40, 146, "01     BEFORE     /     1b492540", 24, LIGHT, True)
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
        if job in ("comb", "standpipe"):
            continue
        stages = [row[0] for row in CARDS[job][2]]
        for a, b in zip(stages, stages[1:]):
            if a == "III":
                continue
            nums = [silhouette(d, job, (a, b), v) for v in ("100", "165") for d in (args.before, args.after)]
            print(f"{job} {a} to {b}", *(f"{n:.1f}" for n in nums), flush=True)


if __name__ == "__main__":
    main()
