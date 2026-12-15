"""Set regional inspection sheets with ReportLab. Prove the 12 original
Godot crops survive the layout without scaling, sampling or adjustment."""
from pathlib import Path
import io
import sys

import fitz
from reportlab.lib.colors import HexColor
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen.canvas import Canvas

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / 'review/frontier/regions'
STOCK = Path(sys.argv[1])
PAPER, INK, GOLD, DIM = '#eee3ca', '#132427', '#e7af59', '#bccdc6'
JOBS = {
    'runner': (
        'Slips past a queue. Takes 1 drum or 1 boiler charge.',
        ('Dock messenger', 'The rider carries signed orders in a dry roll.',
         'A high intake clears spray. The fork stays open.'),
        ('Chain courier', 'Rear chains bite through wet cinders. Sheepskin',
         'mitts keep the rider’s hands on the levers.')),
    'bowser': (
        'Shoves the queue and crushes wrecks. Takes 3 drums or 3 boiler charges.',
        ('Exchange rack', 'Three fuel drums ride in separate saddles.',
         'The top hand drains all three through one line.'),
        ('Boiler load', 'Canvas jackets keep the oil moving. A wrapped',
         'return runs below the tank to the pump.')),
    'picker': (
        'Stops to hook and tow a wreck. Takes 2 drums or 2 boiler charges.',
        ('Stern roller', 'The rigger feeds a web sling over a dock roller',
         'to lift wet loads without cutting the strap.'),
        ('Heated winch', 'A brake hood and hot return keep the line free.',
         'The lookout still calls wrecks from the top rail.')),
}
for font, weight in [('Heavy', 900), ('Book', 500)]:
    pdfmetrics.registerFont(TTFont(font, str(ROOT / f'art/fonts/barlow-{weight}.ttf')))


def plate(job):
    rule, coast, snow = JOBS[job]
    sheet = io.BytesIO()
    width, height = 1824, 1096
    page = Canvas(sheet, pagesize=(width, height), invariant=1)
    checks = []

    def text(x, baseline, words, pt, ink=PAPER, style='Book', limit=864):
        measured = pdfmetrics.stringWidth(words, style, pt)
        assert measured <= limit, (words, measured, limit)
        page.setFillColor(HexColor(ink))
        page.setFont(style, pt)
        page.drawString(x, height - baseline, words)

    def rect(x, y, w, h, paint):
        page.setFillColor(HexColor(paint))
        page.rect(x, height - y - h, w, h, stroke=0, fill=1)

    def proof(x, y, region, lens, w, h):
        path = STOCK / f'{job}-{region}-{lens}.png'
        art = fitz.Pixmap(str(path))
        assert (art.width, art.height) == (w, h)
        page.drawImage(str(path), x, height - y - h, w, h)
        checks.append((path, fitz.Rect(x, y, x + w, y + h)))

    rect(0, 0, width, height, INK)
    rect(32, 22, width - 64, 2, GOLD)
    text(32, 89, job.upper(), 66, PAPER, 'Heavy')
    text(342, 78, rule, 30, limit=1024)
    text(1394, 75, 'DUSTLINE    /    REGIONAL FITTINGS', 25, DIM, 'Heavy', 400)
    for col, (kit, region, gear) in enumerate([
        ('coast', 'COAST     /     FUEL', coast),
        ('snow', 'SNOW     /     HEATING OIL', snow),
    ]):
        left = 32 + 896 * col
        title, first, second = gear
        text(left, 138, region, 24, GOLD, 'Heavy')
        text(left+679, 138, 'INSPECTION   /   35°', 22, DIM, 'Heavy', 185)
        proof(left, 154, kit, 'detail', 864, 646)
        proof(left, 816, kit, 'play', 286, 190)
        text(left + 310, 874, title.upper(), 35, PAPER, 'Heavy', 554)
        text(left + 310, 916, first, 26, PAPER, 'Book', 554)
        text(left + 310, 947, second, 26, PAPER, 'Book', 554)
        text(left + 310, 991, 'PLAY   /   165%     ·     ACTUAL PIXELS', 22, GOLD, 'Heavy', 554)
    rect(32, 1030, width - 64, 1, '#68807d')
    text(32, 1070, 'HAUL BOARD     /     TRIAL FIT    +    MAIN 06', 23, GOLD, 'Heavy')
    text(928, 1070, 'DEADWATER PASS    /    MATCHED GODOT CROPS    /    HIGH    /    1920 × 1080',
         23, DIM, 'Heavy')
    page.showPage()
    page.save()
    document = fitz.open(stream=sheet.getvalue(), filetype='pdf')
    image = document[0].get_pixmap(alpha=False)
    for path, crop in checks:
        original = fitz.Pixmap(str(path))
        if original.alpha:
            original = fitz.Pixmap(original, 0)
        assert document[0].get_pixmap(clip=crop, alpha=False).samples == original.samples, path
    OUT.mkdir(exist_ok=True, parents=True)
    image.save(str(OUT / f'{job.title()}.png'))
    print(job, 'inspection and Play pairs exact')


for name in sys.argv[2:] or JOBS:
    plate(name)
