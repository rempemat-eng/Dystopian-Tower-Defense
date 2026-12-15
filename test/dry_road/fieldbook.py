#!/usr/bin/env python3
"""Rebuild the one-page road register with python3 test/dry_road/fieldbook.py.

Requires ReportLab 4.4 and Pillow. Fonts and the concept plate are in the repo.
The seven rows follow the order, values and issue status in EXPANSION.md.
"""
from pathlib import Path

from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A3
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen.canvas import Canvas


ROOT = Path(__file__).resolve().parents[2]
PLATES = ROOT / "review" / "dry-road"
WIDTH, HEIGHT = A3
LEFT, RIGHT = 29, WIDTH - 29
PAPER, LINEN, INK, DARK = "#f2e8d3", "#eadcc2", "#172529", "#1c3034"
MUTED, RULE, TEAL, CLAY, GOLD = "#465351", "#bcad94", "#255f5c", "#92401f", "#e0aa5d"

# Job, sighting cue, effect, intervention and what remains on the road.
JOBS = [
    ("Runner", "Open fork / cans", "A rider slips past a jam on the shoulder. A clear verge gives it another burst of speed.",
     "Cover the outside bend with Ratchet. Push a rider back with Standpipe.",
     "No wreck. Rides past loose loads."),
    ("Breaker", "Orange buffer", "At the first jam a buffer compresses for one second. It pushes a light car up to 1 m into free road.",
     "Slow the approach with Tow hook. A Spillway call during compression cancels the shove.",
     "No wreck. The buffer cannot crush a load."),
    ("Picker", "High lookout", "Hooks a wreck from behind for 2 seconds, or 3 on Relief. A taut line means it is towing.",
     "Collect while the line hangs slack. Use the Spillway to release a moving tow.",
     "Stopping it drops the original load intact."),
    ("Auger", "Low tracked cab", "Ducks into a covered gallery at the chevrons. Surface crews lose sight of it.",
     "Aim Long sight at the exit. Cross light or Sounding line can expose it there.",
     "No wreck. Crushes salvage only on the surface."),
    ("Bowser", "Tank and sun deck", "A heavy shunts a slow queue forward. It can crush the very load keeping the road blocked.",
     "Use Long sight on the approach or Axle stop at the bend. Lift a threatened wreck first.",
     "One load, 18 to 42 scrap before deductions. No bounty."),
    ("Road boss", "Ivory roof stripe", "The pennant rises for 2 seconds. One escort gets the shoulder past a jam until the next merge.",
     "Stop the car before the escort pulls out. If it gets by, cover the merge with Standpipe.",
     "No wreck. The pass ends at the merge."),
    ("Last Draw", "Two trailer pivots", "Each attached tank adds 8 to the cab’s 4. Shed the rear tank first. The claim falls from 20 to 12, then 4.",
     "Put Bottle rack on the cab to drop both. If time is short, take the rear coupling instead.",
     "Each tank drops once at its axle for 18 scrap. One cab bounty."),
]

# Region, stop count, reserve, active transfer, local jobs, new final machine.
REGIONS = [
    ("Desert", 6, "Water", "Public draw at 05.40", "Mine", "Rail", "Flag", "Breaker and Road boss", "Last Draw"),
    ("Coast", 2, "Fuel", "Tide pumps at the dock", "—", "—", "—", "Tender and sling carrier", "Floating workshop"),
    ("Snow", 1, "Heating oil", "Night boiler charge", "Drift", "—", "—", "Service van", "Travelling boiler"),
    ("City", 1, "Medicine", "First clinic round", "—", "—", "—", "Meter reader", "Register lorry"),
]

CREWS = [
    ("Ratchet", "Runners and Gliders", "Loses pace on a switch."),
    ("Road comb", "Holds a straight queue", "Needs gaps to reset."),
    ("Stovepipe", "A bunched train", "Blind inside 1.65 m."),
    ("Tow hook", "Contested salvage", "Reeling ties up the crew."),
    ("Long sight", "Sustained heavy hits", "Dust breaks focus."),
    ("Pitch pot", "Riders on tight bends", "Can scorch a wreck."),
    ("Cloudburst", "Glider pairs", "Low pass for riders only."),
    ("Bottle rack", "Heavy pairs and plates", "Long reload."),
    ("Night watch", "Marks through dust", "No damage on its own."),
    ("Standpipe", "Pushes riders back", "A surge costs reserve."),
]


def register():
    """Keep balance, names and trial labels tied to the checked-in proposal."""
    records = {}
    for line in (ROOT / "EXPANSION.md").read_text(encoding="utf-8").splitlines():
        if not line.startswith("| "):
            continue
        fields = [field.strip() for field in line.split("|")[1:-1]]
        if len(fields) != 6 or " · " not in fields[0]:
            continue
        job, status = fields[0].split(" · ", 1)
        if status not in ("live", "trial"):
            continue
        speed, hp, draw = fields[1].split(" · ")
        if job == "Last Draw":
            assert hp == "340 cab + 145 per tank" and draw == "4 + 8 per attached tank"
            hp, draw = "340 + 2 × 145", "4 + 2 × 8"
        records[job] = (status, speed, hp, draw)
    assert list(records) == [row[0] for row in JOBS]
    return records


def generate():
    for name, suffix in (("Body", "500"), ("Bold", "condensed"), ("Heavy", "900")):
        pdfmetrics.registerFont(TTFont(name, str(ROOT / "art" / "fonts" / f"barlow-{suffix}.ttf")))
    page = Canvas(str(PLATES / "Fieldbook.pdf"), pagesize=A3, pageCompression=1, invariant=1)
    page.setTitle("Dustline   /   The dry road")
    page.setAuthor("Dustline")
    page.setSubject("Main 06   /   Convoy mechanics and crew assignments")

    def block(x, y, w, h, color):
        page.setFillColor(HexColor(color))
        page.rect(x, HEIGHT - y - h, w, h, fill=1, stroke=0)

    def type_at(x, y, text, font="Body", size=13, color=INK, width=None, align="left"):
        length = pdfmetrics.stringWidth(text, font, size)
        if width is not None and length > width:
            raise ValueError(f"{text!r} exceeds {width} by {length - width:.1f} pt")
        page.setFillColor(HexColor(color))
        page.setFont(font, size)
        pos = x - (length / 2 if align == "centre" else length if align == "right" else 0)
        page.drawString(pos, HEIGHT - y, text)

    def lines(x, y, text, width, count=3, size=13.1):
        row = ""
        for word in text.split():
            if pdfmetrics.stringWidth((row + " " + word).strip(), "Body", size) > width:
                type_at(x, y, row, size=size, width=width)
                row = ""
                count -= 1
                y += size * 1.14
            row = (row + " " + word).strip()
        if count < 1:
            raise ValueError("Too many lines for " + text)
        type_at(x, y, row, size=size, width=width)

    def bar(y, headings):
        block(LEFT, y, RIGHT - LEFT, 22, DARK)
        for x, label in headings:
            type_at(x, y + 15, label, "Bold", 11.5, PAPER)

    def title(y, index, text, note):
        type_at(LEFT, y, index, "Heavy", 17.5, CLAY)
        type_at(LEFT + 30, y, text, "Heavy", 19.5)
        type_at(RIGHT, y - 1, note, "Body", 12, MUTED, align="right")

    block(0, 0, WIDTH, HEIGHT, PAPER)
    block(0, 0, WIDTH, 139, INK)
    # Clip the original illustration to the Last Draw panel. The PDF embeds
    # native source pixels and uses vectors for every label and rule.
    page.saveState()
    frame = page.beginPath()
    frame.rect(380, HEIGHT - 131, WIDTH - 380, 131)
    page.clipPath(frame, stroke=0, fill=0)
    unit = (WIDTH - 380) / 1122
    page.drawImage(str(PLATES / "DryRoad.png"), 380, HEIGHT - (1402 - 1054) * unit,
                   width=1122 * unit, height=1402 * unit)
    page.restoreState()
    block(0, 131, WIDTH, 8, CLAY)
    type_at(LEFT, 28, "DUSTLINE     /     MAIN 06     /     UNION FIELD NOTES", "Bold", 12.6, GOLD)
    type_at(LEFT - 2, 78, "THE DRY ROAD", "Heavy", 48, PAPER, 346)
    type_at(LEFT, 103, "The Haul Board takes its share at the gate.", "Body", 15.3, PAPER)
    type_at(LEFT, 120, "Read the load before you commit the crew.", "Body", 15.3, PAPER)

    title(165, "01", "SEVEN CALLS", "Live figures use Deadwater Pass before wave scaling. Trial figures are proposed.")
    bar(177, [(38, "JOB   /   CUE"), (147, "M/S"), (194, "HP"), (252, "DRAW"),
              (304, "WHAT TO WATCH"), (492, "HOW TO ANSWER"), (685, "WRECK")])
    data = register()
    for i, (name, cue, action, response, wreck) in enumerate(JOBS):
        y = 199 + i * 65
        state, velocity, hp, draw = data[name]
        if i % 2:
            block(LEFT, y, RIGHT - LEFT, 65, LINEN)
        block(LEFT, y + 64.5, RIGHT - LEFT, .5, RULE)
        for x in [137, 296, 484, 677]:
            block(x, y, .45, 65, RULE)
        type_at(38, y + 20, name.upper(), "Heavy", 16, INK, 98)
        type_at(38, y + 36, cue, "Body", 12.2, MUTED, 96)
        type_at(38, y + 54, state.upper(), "Bold", 11.5, TEAL if state == "live" else CLAY)
        for x, value, limit in ((155, velocity, 35), (202, hp, 52), (265, draw, 50)):
            type_at(x, y + 34, value, "Bold", 13.4 if len(value) <= 5 else 11,
                    CLAY if x == 265 else INK, limit, "centre")
        lines(304, y + 16, action, 172, 4)
        lines(492, y + 16, response, 178, 4)
        lines(685, y + 16, wreck, RIGHT - 692, 4)

    title(681, "02", "REGIONAL DUTIES", "Ten stops planned. The original four still defend water.")
    bar(693, [(38, "REGION"), (97, "STOPS"), (142, "RESERVE"), (218, "DELIVERY TO PROTECT"),
              (353, "AUGER"), (406, "BREAKER"), (467, "ROAD BOSS"),
              (538, "LOCAL CALLS"), (678, "NEW FINAL MACHINE")])
    for i, (site, count, stock, aim, auger, breaker, boss, job, last) in enumerate(REGIONS):
        y = 715 + i * 24
        if i % 2:
            block(LEFT, y, RIGHT - LEFT, 24, LINEN)
        type_at(38, y + 16, site, "Bold", 13.5)
        type_at(111, y + 16, str(count), "Bold", 13, TEAL, align="centre")
        type_at(142, y + 16, stock, "Bold", 13, CLAY, 73)
        type_at(218, y + 16, aim, width=128)
        for x, cue in ((367, auger), (425, breaker), (490, boss)):
            type_at(x, y + 16, cue, "Bold", 12, MUTED if cue == "—" else TEAL, align="centre")
        type_at(538, y + 16, job, width=134)
        type_at(678, y + 16, last, width=127)
    type_at(LEFT, 830, "CORE", "Bold", 12.5, TEAL)
    type_at(LEFT + 40, 830, "Only Runner, Picker and Bowser serve all four regions. A dash means absent. Last Draw runs on The long siphon alone.", size=12.8)
    type_at(LEFT, 848, "KIT", "Bold", 12.5, TEAL)
    type_at(LEFT + 40, 848, "The Bowser carries a water tank inland, a drum rack on the coast, an insulated tank in snow and a cold box in town.", size=12.8)
    type_at(LEFT, 866, "ROUTE", "Bold", 12.5, TEAL)
    type_at(LEFT + 40, 866, "Keep the local bosses. A second duty at Low Tide Works opens the fuel berth. The clerk’s original water ticket stays valid.", size=12.8)
    title(897, "03", "CREW ASSIGNMENTS", "Pick five or six crews after reading the dispatch.")
    for group in (0, 1):
        x = LEFT + group * 397
        w = RIGHT - LEFT - 397
        block(x, 909, w, 22, DARK)
        for offset, label in [(8, "CREW"), (92, "BEST USE"), (229, "LIMIT")]:
            type_at(x + offset, 924, label, "Bold", 11.5, PAPER)
        for i, (name, good, limit) in enumerate(CREWS[5 * group:5 * group + 5]):
            y = 931 + i * 30
            if i % 2:
                block(x, y, w, 30, LINEN)
            block(x, y + 29.5, w, .5, RULE)
            type_at(x + 8, y + 19, name, "Bold", 13.2, INK, 82)
            type_at(x + 92, y + 19, good, width=131)
            type_at(x + 229, y + 19, limit, width=w - 235)
    block(LEFT, 1100, 4, 36, CLAY)
    type_at(LEFT + 12, 1113, "AT THE DEPOT", "Heavy", 13.5, CLAY)
    type_at(LEFT + 12, 1131, "Keep one unit for the morning round. Each arrival or emergency call draws on the reserve. From wave seven, spend scrap to recover one unit.", size=13)
    block(0, 1152, WIDTH, HEIGHT - 1152, INK)
    type_at(LEFT, 1176, "FIELD BOOK    /    06     •     VEHICLE STUDY", "Bold", 12, GOLD)
    type_at(RIGHT, 1176, "Last Draw concept illustration     /     Mechanics and regional kit in EXPANSION.md", "Body", 11.8, PAPER, align="right")
    page.showPage()
    page.save()


if __name__ == "__main__":
    generate()
