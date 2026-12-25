"""Lay out native crops from plates203.gd without filtering or enlargement."""
from argparse import ArgumentParser
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

from sheets203 import FONTS, INK, LIGHT, LINE, PAPER, PLATE

ROWS = (
    ("repeater", "Ratchet", "Gunnery", "III", 1, "#a45641"),
    ("gang", "Line gang", "Road gang", "L2", 2, "#d48843"),
    ("blade", "Blade crew", "Salvage and weighing", "R3", 3, "#749354"),
    ("watch", "Night watch", "Signals", "L3", 1, "#6497b9"),
)


def sheet(before, after, output):
    canvas = Image.new("RGB", (1920, 1152), INK)
    pen = ImageDraw.Draw(canvas)

    def words(x, y, s, size, ink=PAPER, heavy=False):
        font = ImageFont.truetype(str(FONTS / f"barlow-{900 if heavy else 500}.ttf"), size)
        assert x + pen.textlength(s, font=font) <= 1880
        pen.text((x, y), s, fill=ink, font=font, anchor="lm")

    words(40, 30, "DUSTLINE      /      UNION WORKS      +      2.0.3", 20, LIGHT, True)
    words(40, 76, "DEPARTMENT PLATES", 50, PAPER, True)
    words(936, 44, "The job stencil stays. Read the stage on the tab to its right.", 26)
    words(936, 82, "Short dashes below the stencil show permanent Training ranks.", 24, LIGHT)
    pen.line((40, 118, 1880, 118), fill=LINE, width=2)

    for x, label in ((280, "01     BEFORE     /     90dbb9bf"), (1092, "02     AFTER     /     GLYPH + TRAINING")):
        words(x, 144, label, 23, LIGHT, True)
        for dx, w, title in ((0, 224, "PLAY    100%"), (234, 224, "PLAY    165%"), (468, 320, "CASTING    /    CLOSE")):
            pen.rectangle((x + dx, 168, x + dx + w - 1, 207), "#364547")
            words(x + dx + 12, 187, title, 19, PAPER, True)

    for i, (key, name, dept, step, rank, stripe) in enumerate(ROWS):
        y = 216 + 220 * i
        pen.rectangle((40, y, 267, y + 207), "#2a393b")
        pen.rectangle((40, y, 45, y + 207), stripe)
        words(60, y + 37, dept, 19, LIGHT)
        words(60, y + 76, name, 30, PAPER, True)
        words(60, y + 143, f"Stage    {step}", 21)
        words(60, y + 175, f"Training    {rank}", 21, LIGHT)
        for dx, zoom, width in ((0, 100, 224), (234, 165, 224), (468, 0, 320)):
            tiles = []
            for x, root in ((280, before), (1092, after)):
                with Image.open(root / f"{key}-{zoom}.png") as raw:
                    assert raw.size == (width, 208)
                    card = Image.new("RGB", raw.size, PLATE)
                    card.paste(raw, mask=raw.getchannel("A"))
                    canvas.paste(card, (x + dx, y))
                    tiles.append(card)
            delta = ImageChops.difference(*tiles).getbbox()
            assert delta, f"No change in {key} {zoom}"
            # Both close cameras are fixed on the centre of the casting.
            # Changes must stay in its left margin, clear of the glyph and dashes.
            if not zoom:
                assert delta[2] < 100 and delta[3] < 150, f"Stencil or Training changed on {key}"
            else:
                filename = f"ticks-{key}-{zoom}.png"
                with Image.open(before / filename) as old, Image.open(after / filename) as new:
                    assert old.size == new.size == (24, 23)
                    assert old.tobytes() == new.tobytes(), f"Colour-blind tab changed on {key}"
    words(40, 1118, "STANDARD TILT    /    35°     •     PLAY AT NATIVE 1920 × 1080 SCALE", 20, LIGHT, True)
    words(1020, 1118, "The close camera isolates the metal plate and its markings.", 22, LIGHT)
    canvas.save(output)


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("output", type=Path)
    sheet(**vars(parser.parse_args()))
