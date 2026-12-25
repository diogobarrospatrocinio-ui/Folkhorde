#!/usr/bin/env python3
"""Paints the glyphs of the damage numbers: assets/ui/number_atlas.png, one row of cells with
0-9, ! and -. Red = the glyph, alpha = the glyph with its thick outline (damage_number.gdshader
colours both). Made from the font of the game (Fredoka, SIL OFL). Needs Pillow. Deterministic.

    python3 tools/generate_number_atlas.py
"""
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
GLYPHS = "0123456789!-"
# A cell is 0.9 em wide and 1.0 em high (DamageNumbers.CELL); the digits stand in its middle.
EM, OVER = 72, 4
CELL = (round(EM * 0.9), EM)
OUTLINE = 0.1

def main():
    font = ImageFont.truetype(os.path.join(ROOT, "assets", "fonts", "fredoka_semibold.ttf"), EM * OVER)
    size = (CELL[0] * OVER, CELL[1] * OVER)
    sheet = Image.new("RGBA", (CELL[0] * len(GLYPHS), CELL[1]))
    for k, glyph in enumerate(GLYPHS):
        layers = []
        for stroke in (0, round(EM * OVER * OUTLINE)):
            cell = Image.new("L", size)
            # Digits go from 0.28 to 1.01 em below the top of the line.
            ImageDraw.Draw(cell).text((size[0] / 2 - font.getlength(glyph) / 2, size[1] * -0.145), glyph, 255, font, stroke_width=stroke)
            layers.append(cell.resize(CELL, Image.LANCZOS))
        full = Image.new("L", CELL, 0)
        sheet.paste(Image.merge("RGBA", (layers[0], full, full, layers[1])), (CELL[0] * k, 0))
    sheet.save(os.path.join(ROOT, "assets", "ui", "number_atlas.png"), optimize=True)
    print("number_atlas.png", sheet.size)


if __name__ == "__main__":
    main()
