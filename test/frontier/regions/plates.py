"""Print native engine crops in a Board docket and verify every source pixel."""
import io
import sys
from pathlib import Path

import fitz
from reportlab.lib.colors import HexColor
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen.canvas import Canvas

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "review/frontier/regions"
SOURCE = Path(sys.argv[1])
DUTIES = {
    "Runner": (
        "Slips past the queue. Takes one drum or one boiler charge.",
        ("Pier orders", "A sealed tube keeps the delivery order dry.",
         "Cork guards the fork and the intake sits high."),
        ("Last post", "Felt over the controls. A chain on each rear",
         "tyre keeps the rider moving through cinders.")),
    "Bowser": (
        "Pushes traffic and crushes wrecks. Takes three drums or charges.",
        ("Exchange rack", "Separate saddles secure the three drums.",
         "One handwheel opens the common drain."),
        ("Boiler run", "A cloth jacket keeps the oil moving. Both",
         "sleeves return to the pump behind the cab.")),
    "Picker": (
        "Stops to hook a wreck, then tows it. Takes two drums or charges.",
        ("Stern roller", "The deck hand stows a sling over the drum.",
         "The travelling hook is free to swing."),
        ("Thaw crew", "A hot return feeds the winch hood. The crew",
         "can still work the levers from the open side.")),
}

for family, weight in (("bold", 900), ("regular", 500)):
    pdfmetrics.registerFont(TTFont(family, str(ROOT / f"art/fonts/barlow-{weight}.ttf")))


def compose(job, ordinal, law, water, winter):
    width, height = 1824, 1096
    data = io.BytesIO()
    sheet = Canvas(data, pagesize=(width, height), invariant=1)
    crops = []
    steel, paper = "#162326", "#ede0c5"
    amber, ice = "#e4aa57", "#acc9cb"

    def ink(x, y, label, points, limit, face="bold", colour=paper):
        assert pdfmetrics.stringWidth(label, face, points) <= limit, label
        sheet.setFillColor(HexColor(colour))
        sheet.setFont(face, points)
        sheet.drawString(x, height-y, label)

    def panel(x, y, w, h, tint):
        sheet.setFillColor(HexColor(tint))
        sheet.rect(x, height-y-h, w, h, stroke=0, fill=1)

    def proof(x, y, region, view):
        path = str(SOURCE / f"{job.lower()}-{region}-{view}.png")
        pixels = fitz.Pixmap(path)
        original = fitz.Pixmap(pixels, 0) if pixels.alpha else pixels
        w, h = (286, 190) if view == "play" else (864, 646)
        assert (w, h) == (original.width, original.height)
        sheet.drawImage(path, x, height-y-h, width=w, height=h)
        crops.append((original, fitz.Rect(x, y, x+w, y+h)))

    panel(0, 0, width, height, steel)
    ink(32, 78, job.upper(), 64, 286)
    ink(324, 66, law, 29, 988, face="regular")
    ink(1371, 65, f"HAUL BOARD     /     FIELD ISSUE      0{ordinal}", 26, 430, colour=ice)
    for column, (area, duty, tone, notes) in enumerate([
        ("coast", "COAST     /     FUEL", amber, water),
        ("snow", "SNOW     /     HEATING OIL", ice, winter),
    ]):
        x = 32 + column * 896
        panel(x, 99, 864, 2, tone)
        ink(x, 139, duty, 26, 453, colour=tone)
        ink(x+633, 137, "INSPECTION     /     35°", 23, 231, colour=tone)
        proof(x, 155, area, "detail")
        proof(x, 818, area, "play")
        title, first, second = notes
        ink(x+313, 863, title.upper(), 34, 548)
        ink(x+313, 905, first, 25, 548, "regular")
        ink(x+313, 936, second, 25, 548, "regular")
        ink(x+313, 988, "PLAY      165%     /     ACTUAL PIXELS", 22, 548, colour=tone)
    panel(32, 1029, 1760, 1, "#657471")
    ink(32, 1072, "MAIN 06     /     THE RETURN CONTRACTS", 24, 766, colour=amber)
    ink(928, 1072, "LOW TIDE WORKS     /     MATCHED GODOT CROPS     /     HIGH     /     1920 × 1080",
        23, 866, colour=ice)
    sheet.showPage()
    sheet.save()
    dossier = fitz.open(stream=data.getvalue(), filetype="pdf")
    for source, area in crops:
        assert dossier[0].get_pixmap(clip=area, alpha=False).samples == source.samples
    dossier[0].get_pixmap(alpha=False).save(str(OUT / f"{job}.png"))
    print(job, "matched four source crops")


jobs = {job.capitalize() for job in sys.argv[2:]} or set(DUTIES)
if not jobs <= DUTIES.keys():
    sys.exit("Choose Runner, Bowser or Picker")
for index, (name, content) in enumerate(DUTIES.items(), 1):
    if name in jobs:
        compose(name, index, *content)
