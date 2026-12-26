#!/usr/bin/env python3
"""Draws the icons of the weapons, evolutions, stitches, finds, posters, attributes and Treinar
(toys and things of a bedroom; the file names are the ids of the data, which never change).

Own art of the project (CC0, see CREDITS.md): every icon is a small set of flat shapes, with a
light and a dark tone of each colour and one dark line around the whole drawing, like the
models of the game. Writes assets/icons/<id>.svg. Deterministic.

    python3 tools/generate_icons.py            all of them
    python3 tools/generate_icons.py --sheet F  also a contact sheet (PNG, needs cairosvg)
"""
import math
import os
import sys

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "icons")
SIDE = 160
INK = "#160d1c"
WOOD, WOOD_D, WOOD_L = "#a86b3a", "#754522", "#d09a5c"
ORANGE_WOOD = "#e08a3c"
CREAM, CREAM_D = "#f6e7c4", "#d9bd8c"
GOLD, GOLD_D, GOLD_L = "#ffc53d", "#d98a17", "#fff0a8"
RED, RED_D, RED_L = "#e2402f", "#a4231f", "#ff7a5c"
GREEN, GREEN_D, GREEN_L = "#57b944", "#2f7a34", "#a6e36b"
BLUE, BLUE_D, BLUE_L = "#3aa0e8", "#1f5fa8", "#9fdcff"
TEAL, TEAL_D, TEAL_L = "#2fc4ad", "#13776f", "#a4f5df"
STONE, STONE_D, STONE_L = "#98a2ab", "#5d6772", "#d3dbe0"
FIRE, FIRE_D, FIRE_L = "#ff8a1f", "#e0481a", "#ffdf5e"
PINK, PINK_D, PINK_L = "#ff8fa3", "#d4566f", "#ffc9d0"
WOOL, WOOL_D, WOOL_L = "#e9ddc6", "#c2b08e", "#fffaf0"
PAPER, PAPER_D = "#fdfaf0", "#cfd6e2"
DARK, DARK_L = "#2b2233", "#54465f"


class Icon:
    """Shapes from the back to the front. [edge] shapes are part of the dark line around it."""

    def __init__(self):
        self.edge, self.body = [], []

    def _add(self, tag, fill, edge):
        if edge:
            self.edge.append("<%s fill='%s' stroke='%s' stroke-width='9' stroke-linejoin='round'/>" % (tag, INK, INK))
        self.body.append("<%s fill='%s'/>" % (tag, fill))
        return self

    def poly(self, points, fill, edge=True):
        return self._add("polygon points='%s'" % " ".join("%.1f,%.1f" % tuple(p) for p in points), fill, edge)

    def path(self, d, fill, edge=True):
        return self._add("path d='%s'" % d, fill, edge)

    def disc(self, x, y, r, fill, edge=True):
        return self._add("circle cx='%.1f' cy='%.1f' r='%.1f'" % (x, y, r), fill, edge)

    def oval(self, x, y, rx, ry, fill, edge=True, turn=0.0):
        spin = " transform='rotate(%.1f %.1f %.1f)'" % (turn, x, y) if turn else ""
        return self._add("ellipse cx='%.1f' cy='%.1f' rx='%.1f' ry='%.1f'%s" % (x, y, rx, ry, spin), fill, edge)

    def line(self, d, color, width, edge=True):
        """[d] = list of points or a path."""
        if not isinstance(d, str):
            d = "M" + " L".join("%.1f %.1f" % tuple(p) for p in d)
        tag = "<path d='%s' fill='none' stroke='%s' stroke-width='%.1f' stroke-linecap='round' stroke-linejoin='round'/>"
        if edge:
            self.edge.append(tag % (d, INK, width + 9))
        self.body.append(tag % (d, color, width))
        return self

    def svg(self):
        return ("<svg xmlns='http://www.w3.org/2000/svg' width='%d' height='%d' viewBox='0 0 128 128'>\n%s\n%s\n</svg>\n"
                % (SIDE, SIDE, "\n".join(self.edge), "\n".join(self.body)))


def turn(points, angle, at=(0.0, 0.0), scale=1.0):
    a = math.radians(angle)
    return [(at[0] + (x * math.cos(a) - y * math.sin(a)) * scale, at[1] + (x * math.sin(a) + y * math.cos(a)) * scale) for x, y in points]


def star(x, y, tips, outer, inner, start=-90.0):
    return [(x + math.cos(math.radians(start + 180.0 * k / tips)) * (outer if k % 2 == 0 else inner),
             y + math.sin(math.radians(start + 180.0 * k / tips)) * (outer if k % 2 == 0 else inner)) for k in range(tips * 2)]


def flame(i, x, y, scale, outer, middle, inner, edge=True):
    """A flame that stands on (x, y)."""
    def at(points):
        return [(x + px * scale, y + py * scale) for px, py in points]
    i.poly(at([(0, 0), (-24, -10), (-32, -34), (-20, -56), (-15, -42), (-6, -62), (2, -92), (14, -64), (18, -50), (27, -62), (32, -34), (24, -10)]), outer, edge)
    i.poly(at([(0, -2), (-17, -11), (-21, -30), (-11, -44), (-6, -34), (2, -64), (13, -40), (20, -30), (16, -10)]), middle, False)
    i.poly(at([(0, -5), (-9, -13), (-9, -25), (1, -42), (9, -24), (8, -12)]), inner, False)
    return i


ICONS = {}


def icon(name):
    def keep(draw):
        ICONS[name] = draw
        return draw
    return keep


def button(i, x, y, r, color, dark, holes=4, edge=True):
    """A sewing button."""
    i.disc(x, y, r, color, edge).disc(x, y, r * 0.72, dark, False).disc(x, y + r * 0.05, r * 0.62, color, False)
    for k in range(holes):
        a = math.pi * 2 * (k + 0.5) / holes
        i.disc(x + math.cos(a) * r * 0.27, y + math.sin(a) * r * 0.27, r * 0.13, INK, False)
    return i


def needle(i, a, b, width=6):
    i.line([a, b], STONE_L, width)
    ex, ey = a[0] + (b[0] - a[0]) * 0.1, a[1] + (b[1] - a[1]) * 0.1
    i.line([(ex, ey), (ex + (b[0] - a[0]) * 0.08, ey + (b[1] - a[1]) * 0.08)], INK, width * 0.4, False)
    return i


def at(x, y, scale, points, angle=0.0):
    return turn(points, angle, (x, y), scale)


def sock(i, x, y, s, color, dark, cuff=RED, turned=0.0):
    """A sock standing on its toe, about 90 units tall at scale 1; (x, y) = its middle."""
    i.poly(at(x, y, s, [(-22, -44), (18, -44), (17, 4), (38, 18), (40, 34), (28, 44), (2, 42), (-20, 22)], turned), color)
    i.poly(at(x, y, s, [(6, -44), (18, -44), (17, 4), (38, 18), (40, 34), (28, 44), (22, 24), (4, 10)], turned), dark, False)
    i.poly(at(x, y, s, [(-25, -50), (21, -50), (21, -31), (-25, -31)], turned), cuff)
    return i


def patch(i, x, y, r, color, dark, angle=0.0):
    i.poly(at(x, y, r, [(-1, -1), (1, -1), (1, 1), (-1, 1)], angle), color)
    for k in range(4):
        for t in (-0.5, 0.5):
            p = turn([(t, -1.18), (t, -0.78)], angle + 90 * k, (x, y), r)
            i.line(p, dark, 3.5, False)
    return i


def shine(i, places, color=GOLD_L):
    for x, y, r in places:
        i.poly(star(x, y, 4, r, r * 0.36), color)
    return i


def spark_star(i, x, y, r, color=GOLD, dark=GOLD_D):
    i.poly(star(x, y, 5, r, r * 0.46), color)
    i.poly([(x, y)] + star(x, y, 5, r, r * 0.46)[0:5] + [(x, y)], dark, False)
    return i


def drum(i, body, body_d, rim=GOLD, lace=CREAM):
    i.poly([(22, 48), (106, 48), (106, 104), (22, 104)], body)
    i.poly([(72, 48), (106, 48), (106, 104), (72, 104)], body_d, False)
    i.line([(26, 60), (42, 94), (56, 60), (72, 94), (86, 60), (102, 94)], lace, 4, False)
    i.poly([(18, 94), (110, 94), (108, 110), (20, 110)], rim)
    i.oval(64, 48, 46, 17, rim).oval(64, 46, 39, 12, WOOL_L, False)
    return i


# --- heads of the six toys (posters) ---------------------------------------------------

def frog(i, x, y, s):
    i.oval(x, y + 6 * s, 32 * s, 24 * s, GREEN).oval(x, y + 15 * s, 25 * s, 12 * s, GREEN_L, False)
    for side in (-1, 1):
        i.disc(x + 17 * side * s, y - 16 * s, 12 * s, GREEN).disc(x + 17 * side * s, y - 16 * s, 8 * s, WOOL_L, False).disc(x + 17 * side * s, y - 15 * s, 4 * s, INK, False)
    i.line([(x - 18 * s, y + 9 * s), (x, y + 14 * s), (x + 18 * s, y + 9 * s)], INK, 3.5 * s, False)


def plane(i, x, y, s):
    i.poly(at(x, y, s, [(-38, 6), (38, -26), (2, 30), (-6, 12)]), PAPER)
    i.poly(at(x, y, s, [(38, -26), (2, 30), (-6, 12)]), PAPER_D, False)
    i.line(at(x, y, s, [(-22, 6), (18, -12)]), BLUE_L, 2.6 * s, False)
    i.disc(x + 4 * s, y - 2 * s, 5 * s, INK, False)


def dino(i, x, y, s):
    for k in range(4):
        px, py = x + (-28 + 13 * k) * s, y - (12 + 7 * min(k, 2)) * s
        i.poly([(px - 7 * s, py + 5 * s), (px - 2 * s, py - 11 * s), (px + 8 * s, py + 1 * s)], FIRE)
    i.poly(at(x, y, s, [(-34, 26), (-34, -6), (-14, -26), (16, -26), (36, -14), (38, 6), (10, 10), (32, 14), (30, 25), (-6, 28)]), GREEN)
    i.poly(at(x, y, s, [(-34, 26), (-34, 8), (-6, 14), (32, 14), (30, 25), (-6, 28)]), GREEN_D, False)
    i.poly(at(x, y, s, [(12, 9), (17, 16), (22, 8), (27, 15), (32, 7)]), WOOL_L, False)
    i.disc(x + 9 * s, y - 13 * s, 6 * s, GOLD_L, False).disc(x + 10 * s, y - 13 * s, 3 * s, INK, False)


def top(i, x, y, s):
    i.line([(x, y - 34 * s), (x, y - 14 * s)], STONE_L, 7 * s)
    i.poly(at(x, y, s, [(-34, -8), (0, -20), (34, -8), (22, 14), (5, 32), (-5, 32), (-22, 14)]), RED)
    i.poly(at(x, y, s, [(-29, 1), (29, 1), (22, 14), (-22, 14)]), GOLD, False)
    i.oval(x, y - 9 * s, 33 * s, 9 * s, RED_L, False)
    for side in (-1, 1):
        i.disc(x + 9 * side * s, y + 7 * s, 5 * s, INK, False)


def monkey(i, x, y, s):
    for side in (-1, 1):
        i.disc(x + 28 * side * s, y, 10 * s, WOOD).disc(x + 28 * side * s, y, 6 * s, WOOD_L, False)
    i.disc(x, y, 27 * s, WOOD).oval(x, y + 9 * s, 20 * s, 15 * s, CREAM, False)
    i.oval(x, y - 5 * s, 19 * s, 9 * s, CREAM, False)
    for side in (-1, 1):
        i.disc(x + 9 * side * s, y - 5 * s, 5 * s, INK, False)
    i.line([(x - 11 * s, y + 13 * s), (x, y + 18 * s), (x + 11 * s, y + 13 * s)], INK, 3.5 * s, False)
    i.poly(at(x, y, s, [(-15, -24), (15, -24), (11, -40), (-11, -40)]), RED)
    i.line([(x - 15 * s, y - 25 * s), (x + 15 * s, y - 25 * s)], GOLD, 5 * s, False)


def car(i, x, y, s, body=RED, dark=RED_D):
    i.poly(at(x, y, s, [(-18, -6), (-10, -24), (12, -24), (22, -6)]), BLUE_L)
    i.poly(at(x, y, s, [(-38, 14), (-38, -4), (-18, -8), (22, -8), (38, 0), (38, 14)]), body)
    i.poly(at(x, y, s, [(-38, 14), (-38, 6), (38, 6), (38, 14)]), dark, False)
    i.disc(x + 34 * s, y + 2 * s, 4 * s, GOLD_L, False)
    for side in (-1, 1):
        i.disc(x + 21 * side * s, y + 15 * s, 11 * s, DARK).disc(x + 21 * side * s, y + 15 * s, 5 * s, STONE_L, False)


# --- weapons ---------------------------------------------------------------------------

@icon("zarabatana")
def _(i):
    i.line([(64, 116), (64, 78)], WOOD, 14)
    i.line("M64 80 Q34 66 30 30", WOOD, 13).line("M64 80 Q94 66 98 30", WOOD_D, 13)
    i.line([(30, 32), (54, 52)], RED, 6).line([(98, 32), (74, 52)], RED, 6)
    button(i, 64, 50, 19, BLUE, BLUE_D)
    i.line([(64, 88), (64, 108)], GOLD, 5, False)


@icon("borduna")
def _(i):
    i.poly([(10, 92), (92, 10), (118, 36), (36, 118)], GOLD)
    i.poly([(23, 105), (105, 23), (118, 36), (36, 118)], GOLD_D, False)
    for k in range(8):
        x, y = 18 + 10 * k, 84 - 10 * k
        n = 15 if k % 2 == 0 else 9
        i.line([(x, y), (x + n, y + n)], WOOD_D, 4, False)
    i.disc(34, 102, 5, INK, False)


@icon("maraca")
def _(i):
    i.line([(58, 70), (30, 98)], CREAM, 12)
    i.disc(24, 104, 13, BLUE).disc(24, 104, 6, DARK, False)
    i.disc(80, 46, 33, PINK)
    i.path("M57 70 A33 33 0 0 0 113 40 A44 44 0 0 1 57 70 Z", PINK_D, False)
    i.line("M52 34 Q82 44 104 24", BLUE_L, 9, False)
    spark_star(i, 78, 58, 12)
    i.oval(68, 26, 9, 5, PINK_L, False, -30)


@icon("tambor_de_guerra")
def _(i):
    drum(i, RED, RED_D)
    i.line([(60, 44), (100, 12)], WOOD_L, 7).line([(56, 40), (22, 14)], WOOD_L, 7)
    i.disc(60, 44, 7, WOOL_L).disc(48, 36, 7, WOOL_L)


@icon("boleadeira")
def _(i):
    i.line("M60 62 Q58 28 34 16 Q16 10 12 26", CREAM, 5)
    i.disc(72, 76, 38, BLUE).disc(72, 76, 29, BLUE_D, False).disc(72, 76, 23, BLUE_L, False)
    spark_star(i, 72, 77, 19)
    i.disc(13, 28, 8, CREAM).disc(13, 28, 3, INK, False)


@icon("fogo_de_tocha")
def _(i):
    i.poly([(44, 62), (84, 62), (84, 112), (44, 112)], PINK)
    for y in (70, 88, 106):
        i.poly([(44, y + 8), (84, y - 8), (84, y), (44, y + 16 if y < 100 else 112)], WOOL_L, False)
    i.oval(64, 62, 20, 7, PINK_L)
    i.oval(64, 114, 34, 8, WOOL_L)
    flame(i, 64, 60, 0.6, FIRE, GOLD, GOLD_L)


@icon("arco_da_lua")
def _(i):
    i.line("M30 32 Q2 60 34 74 Q74 88 56 110 Q44 122 24 108", RED, 6)
    needle(i, (22, 22), (108, 108), 9)
    shine(i, [(92, 36, 15), (110, 62, 8)])


@icon("tesoura")
def _(i):
    i.poly([(60, 70), (92, 8), (106, 16), (72, 78)], STONE_L).poly([(60, 78), (26, 14), (40, 8), (74, 70)], STONE)
    for k in range(4):
        i.poly([(66 + 7 * k, 60 - 13 * k), (72 + 7 * k, 58 - 13 * k), (68 + 7 * k, 50 - 13 * k)], STONE_D, False)
        i.poly([(62 - 7 * k, 60 - 13 * k), (56 - 7 * k, 58 - 13 * k), (60 - 7 * k, 50 - 13 * k)], STONE_D, False)
    i.disc(66, 72, 6, GOLD)
    i.line("M60 78 Q30 70 26 92 Q26 114 46 110 Q62 104 60 78 Z", RED, 11).line("M72 78 Q102 70 106 92 Q106 114 86 110 Q70 104 72 78 Z", RED_D, 11)


@icon("alfineteiro")
def _(i):
    for a, b, c in (((58, 60), (30, 22), RED), ((66, 56), (66, 12), GOLD), ((76, 60), (104, 26), BLUE), ((46, 68), (12, 50), TEAL), ((86, 70), (118, 58), PINK)):
        i.line([a, b], STONE_L, 5).disc(b[0], b[1], 9, c)
    i.path("M14 88 Q16 54 66 52 Q114 54 116 88 Q112 116 66 116 Q18 116 14 88 Z", GREEN)
    i.path("M66 52 Q114 54 116 88 Q112 116 66 116 Q96 90 66 52 Z", GREEN_D, False)
    i.line("M66 54 Q44 84 62 114", GREEN_L, 5, False)


@icon("cabide")
def _(i):
    i.line("M64 50 V38 Q82 34 78 20 Q72 8 58 14 Q50 18 52 28", STONE_L, 7)
    i.path("M64 46 L118 88 Q122 100 108 100 H20 Q6 100 10 88 Z M64 64 L34 87 H94 Z", ORANGE_WOOD)
    i.line([(26, 93), (102, 93)], WOOD_L, 4, False)
    i.line("M14 62 Q18 40 38 30", GOLD_L, 6, False).line("M114 62 Q110 40 92 30", GOLD_L, 6, False)


@icon("corneta")
def _(i):
    i.poly([(18, 92), (30, 108), (96, 70), (66, 34)], TEAL)
    i.poly([(30, 81), (42, 100), (56, 92), (42, 69)], GOLD, False).poly([(54, 56), (72, 83), (86, 75), (62, 40)], RED, False)
    i.oval(81, 52, 13, 26, CREAM, True, -40).oval(81, 52, 7, 18, DARK, False, -40)
    i.line([(16, 88), (30, 112)], WOOL_L, 9)
    i.line("M98 26 Q110 18 108 6", GOLD, 6).line("M106 46 Q118 46 122 36", RED, 6).line("M100 74 Q112 80 122 74", BLUE_L, 6)


@icon("geleca")
def _(i):
    i.path("M22 44 H106 L98 112 Q64 122 30 112 Z", BLUE_L).path("M70 44 H106 L98 112 Q84 118 66 118 Z", BLUE, False)
    i.path("M14 44 Q10 22 34 26 Q40 6 64 14 Q88 4 94 26 Q118 24 114 46 Q112 72 102 70 Q94 68 94 56 Q88 54 86 66 Q86 96 76 96 Q66 96 66 72 Q64 58 54 62 Q46 64 46 76 Q44 88 36 86 Q28 84 28 62 Q16 60 14 44 Z", GREEN)
    i.disc(46, 32, 8, GREEN_L, False).disc(66, 26, 5, GREEN_L, False).disc(88, 40, 6, GREEN_D, False)


@icon("fita_metrica")
def _(i):
    i.poly([(58, 74), (122, 52), (126, 70), (62, 96)], GOLD)
    for k in range(5):
        i.line([(72 + 11 * k, 71 - 3.8 * k), (74 + 11 * k, (78 if k % 2 else 82) - 3.8 * k)], INK, 3, False)
    i.poly([(118, 48), (126, 46), (130, 74), (122, 76)], STONE)
    i.disc(46, 72, 38, TEAL).path("M46 34 A38 38 0 0 1 46 110 Q66 72 46 34 Z", TEAL_D, False)
    i.disc(46, 72, 20, CREAM, False).disc(46, 72, 8, TEAL_D, False)
    i.line([(30, 46), (22, 58)], TEAL_L, 5, False)


@icon("bolinhas_de_gude")
def _(i):
    for x, y, r, c, d, l in ((44, 48, 31, BLUE, BLUE_D, BLUE_L), (92, 62, 27, FIRE, FIRE_D, FIRE_L), (56, 98, 24, GREEN, GREEN_D, GREEN_L)):
        i.disc(x, y, r, c)
        i.path("M%d %d Q%d %d %d %d Q%d %d %d %d Z" % (x - r * 0.7, y + r * 0.5, x, y - r * 0.5, x + r * 0.7, y + r * 0.1, x + r * 0.1, y + r * 0.9, x - r * 0.7, y + r * 0.5), d, False)
        i.disc(x - r * 0.35, y - r * 0.42, r * 0.22, l, False)
    i.line("M100 104 Q112 104 120 96", CREAM, 5).line("M92 116 Q110 118 122 110", CREAM, 5)


@icon("caixinha_de_musica")
def _(i):
    i.poly([(18, 66), (30, 20), (104, 20), (112, 66)], TEAL_D).poly([(32, 60), (40, 28), (94, 28), (100, 60)], TEAL_L, False)
    i.line([(66, 74), (66, 50)], CREAM, 7).poly([(42, 68), (66, 46), (90, 68)], GOLD_L).disc(66, 36, 9, CREAM).disc(66, 26, 5, WOOD_D)
    i.line([(58, 48), (46, 34)], CREAM, 5).line([(74, 48), (88, 36)], CREAM, 5)
    i.poly([(14, 72), (118, 72), (112, 114), (20, 114)], RED).poly([(66, 72), (118, 72), (112, 114), (66, 114)], RED_D, False)
    i.line([(18, 74), (114, 74)], GOLD, 7).disc(66, 94, 9, GOLD)
    i.line("M110 98 H124 V86", STONE_L, 6)


@icon("pistola_de_agua")
def _(i):
    i.line("M108 40 Q120 36 126 26", BLUE_L, 7).disc(120, 48, 6, BLUE).disc(112, 18, 5, BLUE_L)
    i.poly([(36, 62), (62, 62), (54, 112), (28, 112)], FIRE_D)
    i.poly([(12, 34), (86, 34), (92, 50), (84, 68), (22, 70), (10, 56)], FIRE).poly([(14, 56), (90, 54), (84, 68), (22, 70)], FIRE_D, False)
    i.poly([(84, 38), (106, 40), (106, 54), (84, 58)], GREEN)
    i.oval(44, 26, 26, 17, BLUE).oval(38, 21, 12, 6, BLUE_L, False)
    i.line("M62 74 Q74 76 70 88 L58 90", GOLD, 6)


@icon("dardo_da_coruja")
def _(i):
    i.line([(10, 104), (38, 58), (62, 100), (88, 46)], GOLD_L, 6)
    button(i, 92, 40, 28, TEAL, TEAL_D)
    i.disc(62, 104, 7, GOLD).disc(37, 54, 7, GOLD).disc(12, 104, 6, GOLD)


@icon("trilha_do_boitata")
def _(i):
    flame(i, 26, 74, 0.55, FIRE_D, FIRE, FIRE_L)
    i.poly([(44, 28), (60, 28), (58, 50), (46, 50)], DARK_L)
    i.poly([(38, 48), (112, 48), (112, 88), (38, 88)], FIRE)
    i.poly([(76, 26), (112, 26), (112, 60), (76, 60)], RED).poly([(84, 34), (104, 34), (104, 52), (84, 52)], GOLD_L, False)
    i.poly([(38, 74), (112, 74), (112, 88), (38, 88)], RED_D, False)
    i.disc(38, 66, 8, GOLD_L)
    for x in (54, 78, 102):
        i.disc(x, 96, 13, DARK).disc(x, 96, 6, GOLD, False)
    flame(i, 52, 28, 0.28, FIRE, GOLD, GOLD_L)


@icon("canto_do_uirapuru")
def _(i):
    i.path("M78 14 A44 44 0 1 0 108 82 A36 36 0 1 1 78 14 Z", GOLD)
    i.path("M36 80 A44 44 0 0 0 108 82 A42 42 0 0 1 36 80 Z", GOLD_D, False)
    i.line([(88, 74), (88, 38), (112, 30), (112, 64)], BLUE_L, 6)
    i.oval(80, 76, 9, 7, BLUE_L).oval(104, 66, 9, 7, BLUE_L)
    i.line("M46 58 Q52 64 58 58", INK, 4, False)


@icon("rede_da_iara")
def _(i):
    for x, c in ((24, PINK), (104, PINK_D)):
        i.oval(x, 64, 13, 46, c)
    lines = [((26, 26), (102, 102)), ((26, 102), (102, 26)), ((26, 50), (102, 78)), ((26, 78), (102, 50)), ((26, 26), (102, 26)), ((26, 102), (102, 102))]
    for a, b in lines:
        i.line([a, b], TEAL_L, 5)
    i.poly(star(64, 64, 4, 15, 7), GOLD)


@icon("tambor_do_lobisomem")
def _(i):
    drum(i, WOOD, WOOD_D, WOOD_D, GOLD)
    for side in (-1, 1):
        i.disc(64 + 17 * side, 22, 9, WOOD).disc(64 + 17 * side, 22, 4, PINK, False)
    i.disc(64, 34, 20, WOOD).oval(64, 42, 10, 7, CREAM, False).disc(64, 39, 4, INK, False)
    button(i, 56, 30, 5, GOLD, GOLD_D, 2).line([(68, 26), (76, 34)], INK, 3, False).line([(76, 26), (68, 34)], INK, 3, False)


# --- stitches (level-up) ---------------------------------------------------------------

@icon("aura_ampla")
def _(i):
    for k in range(7):
        a = math.radians(-160 + 140 * k / 6.0)
        i.line([(64 + math.cos(a) * 46, 62 + math.sin(a) * 46), (64 + math.cos(a) * 58, 62 + math.sin(a) * 58)], GOLD_L, 6)
    i.poly([(46, 24), (82, 24), (102, 70), (26, 70)], GOLD).poly([(66, 24), (82, 24), (102, 70), (72, 70)], GOLD_D, False)
    i.line([(64, 72), (64, 102)], WOOD, 9)
    i.oval(64, 108, 26, 8, WOOD_D)


@icon("fileiras_maiores")
def _(i):
    i.poly([(30, 60), (22, 30), (50, 24), (56, 60)], GREEN)
    i.disc(82, 40, 17, RED).path("M65 40 A17 17 0 0 1 99 40 Z", WOOL_L, False)
    i.poly([(14, 58), (114, 58), (106, 112), (22, 112)], BLUE).poly([(64, 58), (114, 58), (106, 112), (64, 112)], BLUE_D, False)
    i.poly([(10, 50), (118, 50), (118, 64), (10, 64)], BLUE_L)
    spark_star(i, 64, 88, 17)


@icon("sangue_valente")
def _(i):
    for x in (38, 90):
        i.disc(x, 34, 24, GOLD).disc(x, 34, 11, INK, False)
    i.poly([(46, 24), (82, 24), (82, 46), (46, 46)], GOLD)
    i.poly([(56, 44), (72, 44), (72, 112), (56, 112)], GOLD_D)
    i.poly([(72, 84), (90, 84), (90, 110), (72, 110)], GOLD_D)
    i.line([(60, 48), (60, 108)], GOLD_L, 4, False)


@icon("couro_grosso")
def _(i):
    i.poly([(18, 22), (110, 22), (110, 106), (18, 106)], BLUE).poly([(64, 22), (110, 22), (110, 106), (64, 106)], BLUE_D, False)
    for x in (52, 76):
        for k in range(5):
            i.line([(x, 30 + 16 * k), (x, 38 + 16 * k)], GOLD_L, 6, False)


@icon("elo_da_tribo")
def _(i):
    i.poly([(14, 18), (114, 18), (114, 110), (14, 110)], WOOD).poly([(22, 26), (106, 26), (106, 102), (22, 102)], CREAM, False)
    for x, y, c, d in ((43, 46, RED, RED_D), (85, 46, BLUE, BLUE_D), (43, 82, GREEN, GREEN_D)):
        button(i, x, y, 14, c, d)
    i.disc(85, 82, 13, CREAM_D, False)


@icon("bencao_da_fusao")
def _(i):
    patch(i, 54, 72, 34, RED, CREAM, -12)
    for a in (-24, 0, 24):
        i.disc(54 + a * 0.7, 72 + a * 0.5, 5, CREAM, False)
    needle(i, (112, 14), (74, 62), 7)
    i.line("M108 20 Q124 48 96 60 Q84 66 88 84", GOLD, 4)


@icon("passo_ligeiro")
def _(i):
    i.poly([(12, 48), (104, 48), (116, 62), (104, 74), (12, 74)], TEAL).poly([(12, 62), (116, 62), (104, 74), (12, 74)], TEAL_D, False)
    for x in (34, 88):
        i.disc(x, 86, 17, RED).disc(x, 86, 8, CREAM, False)
    i.line([(16, 30), (62, 30)], WOOL_L, 6).line([(34, 16), (90, 16)], WOOL_L, 6)


@icon("vigor_do_guardiao")
def _(i):
    i.disc(62, 62, 46, WOOL)
    for k in range(4):
        i.line("M%d %d Q64 %d %d %d" % (24 + 4 * k, 40 + 14 * k, 10 + 24 * k, 104 - 4 * k, 40 + 14 * k), WOOL_D, 5, False)
    i.line("M40 96 Q60 70 100 84", WOOL_L, 6, False)
    i.line("M94 94 Q112 104 100 116 Q84 120 60 114", WOOL, 7)
    i.path("M44 50 C32 34 56 26 62 40 C68 26 92 34 80 50 L62 72 Z", RED)


@icon("chama_que_convida")
def _(i):
    i.poly([(12, 16), (116, 16), (116, 34), (106, 34), (106, 112), (22, 112), (22, 34), (12, 34)], RED).poly([(36, 48), (92, 48), (92, 112), (36, 112)], INK, False)
    for y in (46, 66, 86, 104):
        i.line([(23, y), (35, y)], RED_D, 4, False).line([(93, y), (105, y)], RED_D, 4, False)
    i.poly([(12, 16), (116, 16), (116, 28), (12, 28)], WOOD_L)
    flame(i, 64, 110, 0.6, FIRE_D, FIRE, FIRE_L, False)


@icon("laco_da_caipora")
def _(i):
    i.poly([(58, 62), (28, 114), (48, 108), (60, 116), (68, 66)], RED_D).poly([(66, 62), (78, 116), (88, 106), (106, 110), (76, 60)], RED_D)
    i.poly([(64, 54), (14, 20), (12, 84)], RED).poly([(64, 54), (114, 20), (116, 84)], RED)
    i.poly([(56, 54), (24, 40), (24, 66)], RED_D, False).poly([(72, 54), (104, 40), (104, 66)], RED_D, False)
    i.disc(64, 54, 15, RED_L)


@icon("maos_de_cacador")
def _(i):
    i.line("M20 92 Q20 16 64 16 Q108 16 108 92", CREAM_D, 4)
    for x, y, c, l in ((28, 50, RED, RED_L), (64, 20, GOLD, GOLD_L), (100, 50, BLUE, BLUE_L)):
        i.disc(x, y, 16, c).disc(x - 5, y - 5, 5, l, False)
    for side in (-1, 1):
        x = 64 + 42 * side
        i.poly([(x - 16, 116), (x - 18, 90), (x - 8, 98), (x, 84), (x + 8, 98), (x + 18, 90), (x + 16, 116)], WOOL)


@icon("sangue_antigo")
def _(i):
    i.poly([(18, 34), (110, 34), (110, 108), (18, 108)], TEAL).poly([(18, 78), (110, 78), (110, 108), (18, 108)], TEAL_D, False)
    i.oval(64, 34, 46, 13, TEAL_L).oval(64, 34, 34, 7, INK, False)
    i.path("M64 100 C30 76 44 52 64 68 C84 52 98 76 64 100 Z", CREAM, False)
    needle(i, (84, 8), (74, 36), 5)
    button(i, 52, 26, 11, RED, RED_D)


@icon("mesa_farta")
def _(i):
    i.poly(at(50, 74, 1, [(-24, 36), (-30, 0), (-22, -38), (-8, -40), (2, -20), (22, -30), (30, -18), (18, 20), (4, 38)], 14), WOOL)
    i.poly(at(80, 78, 1, [(24, 36), (30, 0), (22, -38), (8, -40), (-2, -20), (-22, -30), (-26, -14), (-16, 22), (-4, 38)], -10), GOLD)
    for a, b in (((64, 26), (64, 8)), ((36, 26), (24, 12)), ((94, 26), (106, 12))):
        i.line([a, b], RED_L, 7)


@icon("caca_solitaria")
def _(i):
    i.line([(10, 22), (118, 22)], CREAM_D, 5)
    sock(i, 62, 68, 0.98, TEAL, TEAL_D, CREAM)
    i.poly([(50, 10), (62, 10), (62, 34), (50, 34)], WOOD_L)
    patch(i, 58, 66, 9, GOLD, INK, 14)


@icon("brasa_viva")
def _(i):
    needle(i, (16, 112), (80, 48), 10)
    i.poly(star(90, 38, 8, 34, 13), FIRE).poly(star(90, 38, 8, 22, 9), GOLD, False).disc(90, 38, 8, GOLD_L, False)
    i.disc(52, 36, 5, FIRE).disc(104, 82, 5, FIRE).disc(72, 88, 4, GOLD)


@icon("um_por_todos")
def _(i):
    for a, c, d in ((0, RED, RED_D), (120, BLUE, BLUE_D), (240, GREEN, GREEN_D)):
        p = turn([(0, -34)], a, (64, 66))[0]
        i.line([(64, 66), p], CREAM, 9)
        button(i, p[0], p[1], 21, c, d)
    spark_star(i, 64, 68, 17)


# --- finds (relics) --------------------------------------------------------------------

@icon("altar_portatil")
def _(i):
    i.poly([(12, 26), (116, 26), (116, 110), (12, 110)], WOOD_L).poly([(24, 38), (104, 38), (104, 98), (24, 98)], INK, False)
    i.path("M24 38 H52 Q48 72 24 90 Z", RED, False).path("M104 38 H76 Q80 72 104 90 Z", RED_D, False)
    i.poly([(12, 18), (116, 18), (116, 34), (12, 34)], RED)
    spark_star(i, 64, 76, 17)
    i.poly([(12, 98), (116, 98), (116, 112), (12, 112)], WOOD)


@icon("berrante")
def _(i):
    i.path("M20 44 H108 V64 H84 A32 32 0 1 1 30 58 L20 58 Z", GOLD)
    i.path("M84 64 A32 32 0 0 1 28 86 A40 40 0 0 0 80 50 H108 V64 Z", GOLD_D, False)
    i.disc(56, 76, 13, INK, False).disc(56, 78, 7, RED, False)
    i.line([(62, 30), (58, 12)], RED_L, 6).line([(80, 30), (88, 12)], RED_L, 6).line([(44, 30), (30, 16)], RED_L, 6)


@icon("brasa_de_angico")
def _(i):
    i.path("M30 92 Q14 114 44 114 H92 Q112 112 96 94 Z", RED_D)
    i.poly(at(66, 58, 1, [(-15, 42), (-15, -30), (-6, -48), (6, -48), (15, -30), (15, 42)], 20), RED)
    i.poly(at(66, 58, 1, [(-15, 24), (-15, -18), (15, -18), (15, 24)], 20), CREAM, False)
    i.poly(at(66, 58, 1, [(-15, 16), (-15, -10), (15, -10), (15, 16)], 20), RED_L, False)
    i.oval(62, 105, 18, 5, RED_L, False)


@icon("cachimbo_do_saci")
def _(i):
    i.line([(64, 56), (64, 118)], WOOD_L, 7)
    for k, (c, d) in enumerate(((RED, RED_D), (GOLD, GOLD_D), (BLUE, BLUE_D), (GREEN, GREEN_D))):
        i.poly(at(64, 50, 1, [(0, 0), (0, -44), (30, -30), (22, -8)], 90 * k), c)
        i.poly(at(64, 50, 1, [(0, 0), (0, -44), (12, -22)], 90 * k), d, False)
    i.disc(64, 50, 7, CREAM)


@icon("casco_do_jabuti")
def _(i):
    i.path("M30 100 L40 36 Q64 8 88 36 L98 100 Z", STONE_L).path("M66 18 Q80 22 88 36 L98 100 H70 Z", STONE, False)
    for r in range(3):
        for k in range(4):
            i.disc(47 + 11 * k + (r % 2) * 3, 42 + 14 * r, 3.4, STONE_D, False)
    i.poly([(24, 88), (104, 88), (106, 106), (22, 106)], GOLD)


@icon("cesto_de_palha")
def _(i):
    i.poly(at(64, 64, 1, [(-50, -28), (50, -28), (50, -10), (40, 0), (50, 10), (50, 28), (-50, 28), (-50, 10), (-40, 0), (-50, -10)], -14), RED)
    i.line(at(64, 64, 1, [(-20, 14), (18, -16)], -14), CREAM, 7, False)
    for x, y in ((-16, -9), (16, 10)):
        p = at(64, 64, 1, [(x, y)], -14)[0]
        i.disc(p[0], p[1], 9, CREAM, False).disc(p[0], p[1], 4, RED, False)


@icon("cipo_trancado")
def _(i):
    i.line("M24 44 C10 100 60 120 88 104 C122 84 116 24 76 22 C44 20 34 30 24 44", GREEN, 11)
    i.line("M26 50 C20 94 60 110 84 98", GREEN_L, 4, False)
    i.line("M52 66 Q66 52 86 66", GREEN, 9)


@icon("cocar_do_cacique")
def _(i):
    i.poly([(64, 12), (106, 84), (22, 84)], PAPER).poly([(64, 12), (106, 84), (64, 84)], PAPER_D, False)
    i.poly([(8, 82), (120, 82), (104, 108), (24, 108)], PAPER)
    for y, a, b in ((44, 50, 60), (54, 45, 60), (64, 40, 60), (74, 34, 60)):
        i.line([(a, y), (b, y)], DARK_L, 3, False)
    i.line([(26, 92), (102, 92)], DARK_L, 3, False).line([(30, 100), (74, 100)], DARK_L, 3, False)
    i.poly([(74, 50), (88, 74), (74, 74)], RED, False)


@icon("colar_de_dentes")
def _(i):
    i.line("M20 18 Q18 92 64 98 Q110 92 108 18", RED, 4)
    for k, c in enumerate((GOLD, BLUE, FIRE, GREEN, GOLD, PINK, BLUE)):
        a = math.radians(180 - 30 * k)
        x, y = 64 + math.cos(a) * 44, 52 + math.sin(a) * 46
        i.poly(at(x, y, 1, [(-13, -8), (13, -5), (13, 5), (-13, 8)], 90 - 30 * k), c)


@icon("coracao_da_mata")
def _(i):
    shine(i, [(64, 14, 14), (30, 18, 8), (100, 16, 8)])
    i.poly([(28, 22), (38, 18), (74, 74), (62, 82)], STONE_L).poly([(100, 22), (90, 18), (54, 74), (66, 82)], STONE)
    i.disc(64, 66, 6, GOLD)
    for x in (42, 86):
        i.disc(x, 96, 20, GOLD).disc(x, 96, 10, INK, False)


@icon("coracao_de_brasa")
def _(i):
    i.path("M64 10 A38 38 0 0 1 84 80 V90 H44 V80 A38 38 0 0 1 64 10 Z", GOLD_L)
    i.path("M64 10 A38 38 0 0 1 84 80 V90 H70 Q96 50 64 10 Z", GOLD, False)
    i.line([(54, 88), (50, 54), (60, 62), (68, 52), (78, 62), (74, 88)], FIRE_D, 5, False)
    i.poly([(46, 90), (82, 90), (78, 114), (50, 114)], STONE).line([(47, 98), (81, 98)], STONE_D, 4, False).line([(48, 106), (80, 106)], STONE_D, 4, False)


@icon("corda_de_tucum")
def _(i):
    i.line([(64, 58), (64, 114)], STONE, 13).line([(61, 62), (61, 110)], STONE_L, 4, False)
    i.oval(36, 40, 26, 22, STONE_L).oval(92, 40, 26, 22, STONE_L).oval(36, 40, 11, 9, INK, False).oval(92, 40, 11, 9, INK, False)
    i.disc(64, 44, 15, STONE).disc(64, 44, 6, STONE_D, False)


@icon("corrente_da_mula")
def _(i):
    i.poly([(40, 30), (88, 30), (88, 114), (40, 114)], GREEN).poly([(40, 30), (88, 30), (88, 58), (40, 58)], GOLD, False)
    i.poly([(72, 30), (88, 30), (88, 114), (72, 114)], INK, False)
    i.poly([(54, 16), (74, 16), (74, 30), (54, 30)], STONE_L)
    i.poly([(64, 48), (44, 82), (60, 82), (54, 106), (78, 70), (62, 70)], GOLD_L)
    i.line("M22 90 Q12 74 22 62", FIRE, 6).line("M106 90 Q116 74 106 62", FIRE, 6)


@icon("cuia_de_farinha")
def _(i):
    i.poly([(24, 58), (104, 58), (110, 112), (18, 112)], BLUE).poly([(70, 58), (104, 58), (110, 112), (72, 112)], BLUE_D, False)
    for x, y, r in ((34, 48, 18), (62, 32, 22), (92, 46, 19), (62, 54, 18)):
        i.disc(x, y, r, WOOL_L)
    i.disc(62, 52, 18, WOOL_L, False).disc(78, 50, 14, WOOL, False).disc(44, 46, 14, WOOL_L, False)
    i.path("M64 104 C44 90 52 74 64 84 C76 74 84 90 64 104 Z", RED_L, False)


@icon("curare")
def _(i):
    for x, y, c in ((40, 30, RED), (64, 18, GOLD), (88, 30, GREEN)):
        i.line([(x, y), (64 + (x - 64) * 0.7, 66)], STONE_L, 5)
        i.disc(x, y, 9, c)
    i.poly([(16, 60), (112, 60), (104, 112), (24, 112)], PINK).poly([(64, 60), (112, 60), (104, 112), (64, 112)], PINK_D, False)
    i.poly([(12, 54), (116, 54), (116, 68), (12, 68)], PINK_L)
    i.poly([(40, 80), (88, 80), (88, 100), (40, 100)], WOOL_L, False).line([(50, 90), (76, 90)], STONE_D, 4, False).disc(78, 90, 4, RED, False)


@icon("dente_do_lobisomem")
def _(i):
    i.disc(64, 82, 34, WOOD).oval(64, 90, 18, 14, PINK, False)
    for x, y in ((32, 50), (52, 36), (76, 36), (96, 50)):
        i.poly([(x - 9, y + 4), (x + (x - 64) * 0.22, y - 28), (x + 9, y + 4)], STONE_L)
        i.disc(x, y + 6, 12, WOOD)
    i.line([(40, 104), (52, 112)], CREAM, 4, False).line([(50, 100), (42, 114)], CREAM, 4, False)


@icon("escama_da_iara")
def _(i):
    i.line("M18 30 Q50 6 62 40 Q74 76 104 48", TEAL, 17)
    i.line("M18 30 Q50 6 62 40 Q74 76 104 48", TEAL_L, 6, False)
    i.disc(52, 88, 27, TEAL).disc(52, 88, 14, INK, False).disc(52, 88, 21, TEAL_L, False).disc(52, 88, 11, INK, False)
    shine(i, [(104, 84, 15), (92, 18, 10)])


@icon("espelho_dagua")
def _(i):
    i.line([(64, 78), (64, 114)], PINK_D, 14)
    i.oval(64, 46, 36, 38, PINK).oval(64, 46, 27, 29, BLUE_L, False)
    i.poly([(46, 60), (72, 24), (80, 28), (54, 68)], PAPER, False)
    i.disc(64, 6 + 6, 6, GOLD)


@icon("esteira_de_palha")
def _(i):
    for k in range(10):
        a = math.radians(36 * k)
        i.disc(64 + math.cos(a) * 40, 64 + math.sin(a) * 40, 14, WOOL_L)
    i.disc(64, 64, 40, WOOL_L, False)
    for k in range(10):
        a = math.radians(36 * k)
        i.disc(64 + math.cos(a) * 40, 64 + math.sin(a) * 40, 5, INK, False)
        i.poly(at(64, 64, 1, [(0, -14), (-6, -24), (0, -32), (6, -24)], 36 * k), DARK_L, False)
    i.disc(64, 64, 9, PINK, False)


@icon("figa_de_guine")
def _(i):
    i.line("M64 66 Q70 96 88 114", GREEN_D, 7)
    for k in range(4):
        p = turn([(0, -27)], 45 + 90 * k, (64, 54))[0]
        i.path("M64 54 C%.0f %.0f %.0f %.0f %.0f %.0f C%.0f %.0f %.0f %.0f 64 54 Z" % tuple(v for q in turn([(-34, -14), (-20, -44), (0, -32), (20, -44), (34, -14)], 45 + 90 * k, (64, 54)) for v in q), GREEN if k % 2 else GREEN_L)
        i.line([(64, 54), p], GREEN_D, 3, False)


@icon("fogo_fatuo")
def _(i):
    i.line([(16, 114), (62, 62)], STONE, 6)
    for k in range(12):
        a = math.radians(30 * k)
        i.line([(72 + math.cos(a) * 16, 50 + math.sin(a) * 16), (72 + math.cos(a) * (44 if k % 2 else 34), 50 + math.sin(a) * (44 if k % 2 else 34))], GOLD if k % 2 else FIRE, 5)
    i.poly(star(72, 50, 8, 24, 11), GOLD_L)


@icon("fogueira_dos_ancestrais")
def _(i):
    i.poly([(52, 10), (76, 10), (78, 30), (50, 30)], DARK_L)
    i.path("M50 28 H78 Q106 32 104 66 Q104 112 88 114 H40 Q24 112 24 66 Q22 32 50 28 Z", RED)
    i.path("M78 28 Q106 32 104 66 Q104 112 88 114 H72 Q92 70 74 28 Z", RED_D, False)
    i.path("M62 92 C36 74 48 54 62 66 C76 54 88 74 62 92 Z", CREAM, False)


@icon("gorro_do_saci")
def _(i):
    i.path("M22 88 Q24 26 70 20 Q112 20 112 66 L98 64 Q90 46 80 50 Q100 72 98 88 Z", BLUE)
    i.path("M70 20 Q112 20 112 66 L98 64 Q90 46 80 50 Q76 30 70 20 Z", BLUE_D, False)
    for x, y in ((44, 66), (62, 42), (72, 70)):
        i.poly(star(x, y, 5, 8, 4), GOLD_L, False)
    i.poly([(14, 84), (106, 84), (106, 106), (14, 106)], WOOL_L)
    i.disc(106, 72, 13, WOOL_L)


@icon("lua_cheia")
def _(i):
    i.line([(38, 100), (28, 114)], STONE_D, 9).line([(90, 100), (100, 114)], STONE_D, 9)
    for x, a in ((34, -35), (94, 35)):
        i.oval(x, 26, 18, 13, GOLD, True, a)
    i.disc(64, 68, 40, RED).disc(64, 68, 30, WOOL_L, False)
    i.line([(64, 68), (64, 46)], INK, 6, False).line([(64, 68), (80, 76)], INK, 6, False).disc(64, 68, 5, RED, False)


@icon("lua_nova")
def _(i):
    i.poly([(10, 96), (118, 96), (118, 112), (10, 112)], WOOD)
    i.path("M22 34 H104 Q114 34 114 46 V96 H84 V66 H46 V74 H22 Z", TEAL)
    i.path("M84 66 H46 V74 H22 V60 H114 V96 H84 Z", TEAL_D, False)
    i.line([(34, 76), (34, 94)], STONE_L, 5)
    i.poly([(52, 16), (74, 16), (74, 34), (52, 34)], RED).line([(53, 25), (73, 25)], RED_L, 4, False)
    i.disc(104, 50, 9, GOLD).line("M52 24 Q34 28 34 74", RED, 3, False)


@icon("mascara_da_caipora")
def _(i):
    i.path("M20 42 H50 A13 13 0 1 1 74 42 H104 V70 A13 13 0 1 0 104 94 V114 H20 Z", GREEN)
    i.path("M62 42 H104 V70 A13 13 0 1 0 104 94 V114 H62 Z", GREEN_D, False)
    i.disc(44, 72, 7, INK, False).disc(72, 72, 7, INK, False).line("M44 92 Q58 102 72 92", INK, 5, False)


@icon("moeda_de_malasartes")
def _(i):
    i.disc(64, 64, 46, GOLD_D).disc(64, 62, 43, GOLD, False).disc(64, 62, 34, GOLD_D, False).disc(64, 63, 32, GOLD, False)
    i.poly([(42, 48), (54, 54), (44, 64)], GOLD_D, False).poly([(86, 48), (74, 54), (84, 64)], GOLD_D, False)
    i.oval(64, 70, 17, 13, GOLD_L, False).oval(58, 70, 3, 5, GOLD_D, False).oval(70, 70, 3, 5, GOLD_D, False)


@icon("muiraquita")
def _(i):
    i.poly([(38, 8), (62, 8), (72, 50), (54, 54)], RED).poly([(90, 8), (66, 8), (56, 50), (74, 54)], BLUE)
    i.disc(64, 78, 35, WOOD_L).disc(64, 78, 26, CREAM_D, False)
    spark_star(i, 64, 80, 21)


@icon("olho_da_coruja")
def _(i):
    i.line([(78, 78), (110, 110)], WOOD_D, 15)
    i.disc(52, 52, 40, GOLD_D).disc(52, 52, 31, BLUE_L, False)
    button(i, 52, 54, 17, RED, RED_D, 4, False)
    i.line("M30 48 Q34 32 48 28", PAPER, 6, False)


@icon("olho_do_boitata")
def _(i):
    i.poly([(56, 44), (120, 14), (120, 104), (56, 76)], GOLD_L).poly([(56, 56), (120, 44), (120, 76), (56, 64)], PAPER, False)
    i.poly([(10, 40), (46, 28), (46, 92), (10, 80)], DARK_L).oval(50, 60, 15, 34, GOLD).oval(52, 60, 9, 25, GOLD_L, False)
    i.line([(18, 84), (18, 110)], STONE_D, 8).line([(8, 110), (40, 110)], STONE_D, 8)


@icon("osso_dos_antigos")
def _(i):
    button(i, 64, 64, 46, "#f3ecf4", "#bfd6dc")
    i.line("M30 52 Q38 32 58 28", PINK_L, 6, False).line("M98 76 Q90 96 70 100", TEAL_L, 6, False)


@icon("pacto_com_a_noite")
def _(i):
    i.poly([(62, 34), (118, 8), (118, 92), (74, 62)], GOLD_L)
    i.poly(at(44, 74, 1, [(-34, -13), (14, -13), (24, -24), (36, -24), (36, 24), (24, 24), (14, 13), (-34, 13)], -45), RED)
    i.poly(at(44, 74, 1, [(-34, 2), (14, 2), (24, 2), (36, 2), (36, 24), (24, 24), (14, 13), (-34, 13)], -45), RED_D, False)
    i.line(at(44, 74, 1, [(-18, -3), (-4, -3)], -45), CREAM, 7, False)


@icon("pele_de_sucuri")
def _(i):
    i.poly([(14, 40), (104, 26), (114, 92), (24, 108)], RED)
    for a, b in (((36, 37), (46, 104)), ((80, 30), (90, 97)), ((17, 62), (107, 48)), ((21, 86), (111, 72))):
        i.line([a, b], RED_D, 11, False)
    for a, b in (((58, 33), (68, 101)), ((19, 74), (109, 60))):
        i.line([a, b], GOLD, 5, False)
    i.poly([(14, 40), (104, 26), (106, 40), (16, 54)], CREAM)


@icon("pena_do_uirapuru")
def _(i):
    i.poly([(20, 84), (108, 84), (108, 114), (20, 114)], RED).poly([(20, 84), (108, 84), (108, 92), (20, 92)], GOLD, False)
    i.line([(64, 84), (64, 58)], PINK_L, 5)
    i.line("M50 14 Q44 34 60 40", WOOL, 5).line("M78 14 Q84 34 68 40", WOOL, 5)
    i.poly([(64, 38), (30, 62), (46, 68), (64, 64), (82, 68), (98, 62)], PINK).poly([(64, 38), (98, 62), (82, 68), (66, 64)], PINK_D, False)
    i.disc(64, 28, 9, CREAM).path("M55 26 A9 9 0 0 1 73 26 Z", WOOD_D, False).disc(64, 17, 5, WOOD_D)


@icon("pimenta_malagueta")
def _(i):
    i.poly([(34, 58), (10, 36), (18, 62), (8, 88)], GREEN_L).poly([(94, 58), (118, 36), (110, 62), (120, 88)], GREEN_L)
    i.oval(64, 62, 36, 30, GREEN)
    i.path("M44 38 Q74 58 52 89 L70 92 Q92 60 62 32 Z", GOLD_L, False)
    i.line([(48, 108), (42, 118)], GOLD, 5).line([(64, 106), (64, 120)], GOLD, 5).line([(80, 108), (86, 118)], GOLD, 5)


@icon("presa_de_onca")
def _(i):
    i.path("M34 24 Q64 10 94 24 Q96 74 58 116 Q34 74 34 24 Z", WOOL_L).path("M74 18 L94 24 Q96 74 58 116 Q80 66 74 18 Z", WOOL_D, False)
    i.poly([(28, 16), (100, 16), (98, 40), (30, 40)], GREEN).poly([(64, 16), (100, 16), (98, 40), (64, 40)], GREEN_D, False)


@icon("seiva_de_jatoba")
def _(i):
    i.line("M46 28 Q38 18 48 8", WOOL_L, 6).line("M70 28 Q62 18 72 8", WOOL_L, 6)
    i.line("M90 58 Q118 56 112 78 Q106 92 88 90", BLUE, 10)
    i.poly([(20, 44), (94, 44), (88, 112), (28, 112)], BLUE).poly([(66, 44), (94, 44), (88, 112), (68, 112)], BLUE_D, False)
    i.oval(57, 44, 37, 12, WOOD_D).oval(46, 42, 10, 6, WOOL_L, False).oval(66, 45, 10, 6, WOOL_L, False)
    i.path("M54 96 C38 84 46 70 54 78 C62 70 70 84 54 96 Z", RED_L, False)


@icon("tacho_de_barro")
def _(i):
    i.line([(88, 66), (118, 48)], DARK, 11)
    i.poly([(14, 52), (92, 52), (84, 104), (22, 104)], RED).poly([(62, 52), (92, 52), (84, 104), (60, 104)], RED_D, False)
    i.oval(53, 52, 40, 12, RED_L).oval(53, 52, 32, 8, FIRE, False)
    i.disc(42, 50, 5, GOLD_L, False).disc(62, 53, 4, GOLD_L, False)
    i.line("M36 32 Q28 22 38 12", WOOL_L, 6).line("M64 32 Q56 22 66 12", WOOL_L, 6)


@icon("ticao")
def _(i):
    i.poly([(34, 40), (94, 40), (94, 88), (34, 88)], BLUE_L).path("M40 88 Q50 56 64 66 Q80 74 88 46 L94 40 V88 Z", DARK_L, False)
    i.line([(38, 64), (56, 64)], STONE, 5, False).line([(74, 64), (90, 64)], STONE, 5, False)
    i.poly([(26, 24), (102, 24), (102, 44), (26, 44)], STONE_L).poly([(26, 84), (102, 84), (102, 104), (26, 104)], STONE)
    i.poly(star(64, 62, 6, 17, 7), FIRE_L)


@icon("voto_de_silencio")
def _(i):
    i.path("M26 10 H102 V118 H26 Z", RED).disc(64, 34, 17, INK, False).poly([(26, 32), (54, 26), (54, 40), (26, 40)], INK, False)
    i.path("M68 64 A20 20 0 1 0 86 94 A17 17 0 1 1 68 64 Z", GOLD_L, False)
    i.line([(80, 60), (94, 60), (80, 74), (94, 74)], CREAM, 5, False)


# --- posters and Treinar ---------------------------------------------------------------

def poster(i, back, dark, draw):
    i.poly([(14, 12), (114, 12), (114, 116), (14, 116)], back)
    i.poly([(114, 90), (114, 116), (88, 116)], CREAM, False)
    i.poly([(14, 96), (92, 96), (74, 116), (14, 116)], dark, False)
    for x in (24, 104):
        i.disc(x, 18, 6, GOLD)
    draw(i, 64, 62, 1.05)


@icon("totem_sapo")
def _(i):
    poster(i, TEAL_L, TEAL, frog)


@icon("totem_morcego")
def _(i):
    poster(i, BLUE, BLUE_D, plane)


@icon("totem_onca")
def _(i):
    poster(i, GOLD_L, GOLD, dino)


@icon("totem_saci")
def _(i):
    poster(i, BLUE_L, BLUE, top)


@icon("totem_curupira")
def _(i):
    poster(i, GREEN_L, GREEN, monkey)


@icon("totem_mula")
def _(i):
    poster(i, FIRE_L, FIRE, car)


@icon("treinar")
def _(i):
    i.poly([(20, 48), (76, 20), (112, 40), (112, 92), (58, 116), (20, 94)], BLUE)
    i.poly([(20, 48), (58, 68), (58, 116), (20, 94)], BLUE_L, False).poly([(20, 48), (76, 20), (112, 40), (58, 68)], WOOL_L, False)
    i.poly([(76, 88), (76, 70), (68, 72), (84, 48), (100, 58), (92, 62), (92, 80)], GOLD_L)


# --- attributes ------------------------------------------------------------------------

@icon("folego")
def _(i):
    needle(i, (12, 14), (92, 94), 7)
    needle(i, (116, 14), (36, 94), 7)
    i.poly([(22, 48), (106, 48), (106, 112), (22, 112)], RED)
    for y in (56, 72, 88, 104):
        for x in range(32, 104, 16):
            i.line([(x - 6, y - 5), (x, y + 3), (x + 6, y - 5)], RED_L, 4.5, False)


@icon("couro_curtido")
def _(i):
    sock(i, 58, 60, 1.05, WOOL, WOOL_D, GREEN)
    i.poly([(37, 78), (62, 96), (90, 98), (98, 82), (100, 102), (88, 114), (58, 112), (34, 90)], WOOD)


@icon("pes_leves")
def _(i):
    sock(i, 70, 58, 0.95, TEAL, TEAL_D, CREAM, 8)
    i.line([(8, 112), (118, 112)], BLUE_L, 6)
    for x, y in ((8, 52), (4, 72), (10, 92)):
        i.line([(x + 4, y), (x + 28, y)], WOOL_L, 6)


@icon("braco_forte")
def _(i):
    i.poly([(26, 64), (90, 64), (84, 116), (32, 116)], RED)
    for x in (42, 58, 74):
        i.line([(x, 70), (x, 110)], RED_D, 5, False)
    i.poly([(22, 26), (34, 14), (88, 14), (104, 30), (100, 66), (24, 66)], WOOL).poly([(24, 48), (102, 48), (100, 66), (24, 66)], WOOL_D, False)
    for x in (44, 62, 80):
        i.line([(x, 18), (x, 42)], WOOL_D, 4, False)
    i.line([(98, 40), (72, 44)], WOOL, 13)


@icon("mao_ligeira")
def _(i):
    i.path("M40 114 L34 74 L24 34 Q32 24 38 34 L48 62 L48 20 Q56 10 62 20 L64 60 L76 24 Q86 18 90 28 L80 68 L98 56 Q108 58 104 68 L82 98 L80 114 Z", WOOL)
    i.path("M40 114 L38 98 L82 98 L80 114 Z", BLUE, False)
    i.line([(6, 62), (22, 62)], GOLD_L, 6).line([(4, 80), (24, 80)], GOLD_L, 6).line([(8, 98), (28, 98)], GOLD_L, 6)


@icon("olho_certeiro")
def _(i):
    i.path("M6 64 Q64 4 122 64 Q64 124 6 64 Z", WOOL_L)
    button(i, 64, 64, 29, DARK, DARK_L)
    i.oval(54, 50, 7, 4, STONE_L, False, -30)


@icon("sopro_de_brasa")
def _(i):
    i.line("M18 24 Q64 48 110 24", FIRE, 24).line("M18 24 Q64 48 110 24", GOLD, 6, False)
    i.poly([(70, 34), (96, 32), (102, 100), (74, 104)], FIRE)
    for y in (52, 72, 90):
        i.line([(73, y), (98, y - 2)], GOLD, 6, False)
    for x in (78, 88, 98):
        i.line([(x, 104), (x, 114)], FIRE_D, 5)
    flame(i, 38, 112, 0.6, FIRE_D, FIRE, FIRE_L)


@icon("manha")
def _(i):
    i.line("M6 64 H42 Q88 64 84 40 Q78 22 60 34 Q40 50 56 82 Q72 108 88 92 Q100 74 70 64 H122", GOLD, 12)
    i.line("M6 64 H42 Q88 64 84 40", GOLD_L, 4, False)


@icon("fe_da_mata")
def _(i):
    i.poly([(18, 110), (18, 58), (32, 58), (32, 72), (52, 72), (52, 40), (76, 40), (76, 72), (96, 72), (96, 58), (110, 58), (110, 110)], WOOD_L)
    i.path("M54 110 V92 Q64 80 74 92 V110 Z", WOOD_D, False)
    i.line([(64, 40), (64, 12)], WOOD_D, 5)
    i.poly([(64, 12), (92, 20), (64, 30)], RED)
    i.line([(22, 84), (44, 84)], RED, 5, False).line([(84, 84), (106, 84)], BLUE, 5, False)
    shine(i, [(24, 34, 11), (106, 38, 9)])


@icon("uniao")
def _(i):
    sock(i, 38, 60, 0.8, RED, RED_D, CREAM)
    i.poly(at(88, 60, 0.8, [(22, -44), (-18, -44), (-17, 4), (-38, 18), (-40, 34), (-28, 44), (-2, 42), (20, 22)]), BLUE)
    i.poly(at(88, 60, 0.8, [(25, -50), (-21, -50), (-21, -31), (25, -31)]), CREAM)
    i.path("M64 118 C34 96 48 76 64 90 C80 76 94 96 64 118 Z", GOLD)


@icon("bravura")
def _(i):
    i.path("M64 12 L108 26 Q110 86 64 116 Q18 86 20 26 Z", RED).path("M64 12 L108 26 Q110 86 64 116 Z", RED_D, False)
    for t in range(5):
        i.line([(30, 34 + 12 * t), (38, 36 + 12 * t)], CREAM, 4, False).line([(98, 34 + 12 * t), (90, 36 + 12 * t)], CREAM, 4, False)
    spark_star(i, 64, 62, 25)


@icon("linhagem")
def _(i):
    i.line("M34 32 Q10 6 40 10", RED, 5)
    i.poly([(20, 40), (42, 18), (112, 64), (84, 112)], CREAM).disc(40, 40, 6, INK, False)
    i.line([(56, 50), (92, 74)], WOOD_D, 5, False).line([(50, 62), (84, 84)], WOOD_D, 5, False).line([(48, 74), (68, 88)], WOOD_D, 5, False)


@icon("colheita")
def _(i):
    i.poly([(42, 46), (34, 18), (56, 26), (66, 46)], GOLD).poly([(62, 46), (76, 12), (92, 46)], TEAL)
    i.path("M18 42 H110 V82 Q108 112 64 116 Q20 112 18 82 Z", BLUE).path("M64 42 H110 V82 Q108 112 64 116 Z", BLUE_D, False)
    i.poly([(18, 42), (110, 42), (110, 56), (18, 56)], BLUE_L)
    for k in range(6):
        i.line([(27 + 2 * k, 64 + 8 * k), (28 + 3 * k, 68 + 8 * k)], GOLD_L, 4, False).line([(101 - 2 * k, 64 + 8 * k), (100 - 3 * k, 68 + 8 * k)], GOLD_L, 4, False)
    i.path("M64 100 C44 86 52 70 64 80 C76 70 84 86 64 100 Z", RED_L, False)


@icon("cabo_de_guerra")
def _(i):
    i.line("M10 52 Q64 70 118 52", CREAM, 13).line("M10 52 Q64 70 118 52", CREAM_D, 4, False)
    i.poly([(56, 60), (74, 60), (80, 108), (64, 96), (50, 108)], RED).disc(64, 60, 13, RED_L)
    i.disc(18, 53, 13, TEAL).disc(110, 53, 13, ORANGE_WOOD)


@icon("corda_de_pular")
def _(i):
    i.line("M30 40 C10 130 118 130 98 40", GOLD, 9)
    i.line([(30, 42), (26, 14)], RED, 15).line([(98, 42), (102, 14)], RED, 15)
    i.line([(29, 34), (27, 22)], RED_L, 5, False).line([(99, 34), (101, 22)], RED_L, 5, False)


@icon("bandeirinha")
def _(i):
    i.line([(34, 120), (34, 10)], WOOD_L, 9).disc(34, 12, 8, GOLD)
    i.path("M38 20 Q66 8 86 22 Q102 32 116 22 V74 Q100 86 84 74 Q62 62 38 74 Z", RED)
    i.path("M74 30 l5 11 12 1 -9 8 3 12 -11 -6 -11 6 3 -12 -9 -8 12 -1 Z", GOLD_L, False)


@icon("soldadinho_de_chumbo")
def _(i):
    i.path("M44 66 H84 L90 108 H38 Z", RED).poly([(34, 106), (94, 106), (98, 120), (30, 120)], GREEN_D)
    i.disc(64, 50, 17, CREAM_D).path("M46 44 V16 Q64 4 82 16 V44 Z", DARK).line([(46, 42), (82, 42)], GOLD, 5, False)
    i.line([(48, 68), (80, 104)], WOOL_L, 6, False).line([(80, 68), (48, 104)], WOOL_L, 6, False)
    i.line([(98, 104), (98, 34)], STONE, 6).disc(58, 51, 3, INK, False).disc(71, 51, 3, INK, False)


@icon("linha_magica")
def _(i):
    i.poly([(30, 22), (98, 22), (90, 38), (38, 38)], WOOD_L).poly([(38, 92), (90, 92), (98, 108), (30, 108)], WOOD_L)
    i.poly([(40, 38), (88, 38), (88, 92), (40, 92)], GOLD)
    for y in (48, 60, 72, 84):
        i.line([(41, y), (87, y - 6)], GOLD_L, 4, False)
    i.line("M88 80 Q118 84 108 58 Q104 40 116 26", GOLD, 5).path("M22 58 l4 9 9 4 -9 4 -4 9 -4 -9 -9 -4 9 -4 Z", GOLD_L)


@icon("buraco_sem_fundo")
def _(i):
    i.path("M14 26 Q64 10 114 26 L108 108 Q64 122 20 108 Z", STONE)
    i.oval(64, 64, 34, 30, DARK).oval(64, 68, 22, 18, INK, False)
    for x1, y1, x2, y2 in ((28, 46, 40, 52), (62, 26, 63, 38), (100, 46, 88, 52), (28, 86, 40, 80), (100, 86, 88, 80), (64, 104, 64, 92)):
        i.line([(x1, y1), (x2, y2)], GOLD, 5, False)
    i.disc(56, 62, 5, GOLD_L, False).disc(74, 66, 4, GOLD_L, False)


@icon("chupeta")
def _(i):
    i.line("M42 84 A26 26 0 1 0 86 84", TEAL, 10)
    i.path("M52 58 Q44 10 64 10 Q84 10 76 58 Z", CREAM_D).oval(64, 66, 48, 17, PINK).oval(64, 64, 14, 7, PINK_L, False)


@icon("mamadeira")
def _(i):
    i.path("M54 30 Q54 8 64 8 Q74 8 74 30 Z", CREAM_D).poly([(42, 30), (86, 30), (86, 44), (42, 44)], TEAL)
    i.path("M40 44 H88 Q94 64 92 110 Q64 124 36 110 Q34 64 40 44 Z", PAPER).path("M38 70 H91 L90 107 Q64 118 38 107 Z", WOOL_L, False)
    for y in (58, 74, 90):
        i.line([(76, y), (91, y)], BLUE, 4, False)
    i.path("M56 100 C38 86 46 72 56 81 C66 72 74 86 56 100 Z", RED_L, False)


# --- The Truques ---

@icon("chule")
def _(i):
    i.path("M22 92 Q6 78 22 64 Q22 42 46 46 Q58 24 80 36 Q104 32 104 56 Q124 66 110 86 Q104 106 82 98 Q64 114 48 102 Q30 108 22 92 Z", GREEN_L)
    i.path("M34 88 Q24 78 36 70 Q40 56 54 60 Q66 46 78 56 Q94 54 92 70 Q98 84 82 86 Q66 96 54 88 Q42 94 34 88 Z", GREEN, False)
    sock(i, 64, 72, 0.62, CREAM, CREAM_D, RED, 12.0)
    for x in (30, 98):
        i.line("M%d 30 q-8 -8 0 -14 q8 -6 0 -14" % x, GREEN, 5)


@icon("elastico")
def _(i):
    i.line("M16 98 Q40 60 62 74 Q84 86 104 38", PINK_D, 17).line("M16 98 Q40 60 62 74 Q84 86 104 38", PINK, 9, False)
    i.poly(at(104, 36, 1.0, [(-16, 8), (-14, -16), (16, -18), (18, 6), (4, 16)]), CREAM).disc(100, 28, 4, INK, False).disc(112, 28, 4, INK, False)
    i.poly([(8, 88), (28, 100), (20, 116), (4, 108)], RED)
    for x, y in ((52, 40), (38, 50), (68, 32)):
        i.line([(x, y), (x + 14, y - 12)], GOLD_L, 5)


@icon("atacar")
def _(i):
    i.line([(30, 116), (30, 14)], WOOD_L, 7).path("M34 18 Q58 8 78 20 Q94 28 114 18 L108 62 Q92 72 76 62 Q56 52 34 62 Z", RED)
    i.poly(star(72, 40, 5, 17, 8), GOLD, False)
    for y in (82, 98, 114):
        i.poly([(52, y - 6), (88, y - 6), (88, y - 11), (106, y), (88, y + 11), (88, y + 6), (52, y + 6)], GOLD_L if y != 98 else GOLD)


@icon("trincheira")
def _(i):
    for y, xs in ((96, (24, 64, 104)), (70, (44, 84)), (44, (24, 64, 104))):
        for x in xs:
            i.poly(at(x, y, 1.0, [(-19, -11), (19, -11), (19, 12), (-19, 12)]), (BLUE, RED, GOLD, GREEN, ORANGE_WOOD)[(x // 20 + y // 26) % 5])
            i.disc(x - 9, y - 14, 5, WOOL_L, False).disc(x + 9, y - 14, 5, WOOL_L, False)
    i.poly([(56, 6), (72, 6), (72, 24), (56, 24)], STONE_L)


@icon("puxao")
def _(i):
    for a in range(0, 360, 60):
        x, y = 64 + 52 * math.cos(math.radians(a)), 64 + 52 * math.sin(math.radians(a))
        i.line([(x, y), (64 + 24 * math.cos(math.radians(a)), 64 + 24 * math.sin(math.radians(a)))], BLUE_L, 6)
        i.poly(turn([(0, 0), (15, -9), (15, 9)], a, (64 + 17 * math.cos(math.radians(a)), 64 + 17 * math.sin(math.radians(a)))), BLUE)
    i.disc(64, 64, 13, GOLD).disc(64, 64, 6, GOLD_L, False)


@icon("linha_solta")
def _(i):
    i.line("M20 100 Q10 40 60 24 Q116 14 112 66 Q108 112 62 104 Q36 98 34 84", RED, 8)
    i.line("M62 50 l18 34 M80 50 l-18 34", STONE_L, 7).disc(58, 92, 8, RED_D).disc(84, 92, 8, RED_D)
    needle(i, (14, 112), (40, 74), 5)


@icon("cambalhota")
def _(i):
    i.line("M20 92 Q10 34 62 22 Q108 16 112 58", GOLD, 9).poly([(98, 54), (124, 50), (114, 78)], GOLD)
    i.disc(62, 76, 34, CREAM).path("M34 62 Q62 40 92 62 L88 74 Q62 54 38 76 Z", PINK, False)
    i.disc(52, 82, 5, INK, False).disc(74, 82, 5, INK, False).path("M54 94 Q63 102 74 94", PINK_D, False)


@icon("chupeta_bomba")
def _(i):
    i.line("M76 34 Q88 12 106 22", WOOD_L, 6).poly(star(108, 22, 6, 17, 7), FIRE_L).disc(108, 22, 5, FIRE, False)
    i.line("M44 92 A22 22 0 1 0 82 92", TEAL, 9)
    i.path("M46 56 Q34 26 63 26 Q92 26 80 56 Z", DARK_L).oval(63, 66, 44, 15, PINK).oval(63, 63, 13, 6, PINK_L, False)


# --- The Badaladas ---

@icon("turma_gigante")
def _(i):
    i.disc(64, 52, 38, GREEN).disc(42, 20, 14, GREEN_L).disc(86, 20, 14, GREEN_L).disc(42, 20, 7, INK, False).disc(86, 20, 7, INK, False)
    i.path("M34 60 Q64 92 94 60 Q64 72 34 60 Z", CREAM)
    for x in (22, 106):
        i.disc(x, 106, 10, GREEN).disc(x - 5, 97, 4, GREEN_L).disc(x + 5, 97, 4, GREEN_L)
    i.poly([(64, 90), (80, 108), (70, 108), (70, 122), (58, 122), (58, 108), (48, 108)], GOLD)


@icon("parada_militar")
def _(i):
    for x, s in ((26, 0.8), (102, 0.8), (64, 1.05)):
        i.poly(at(x, 74, s, [(-17, -8), (17, -8), (15, 34), (-15, 34)]), RED).disc(x, 74 - 20 * s, 13 * s, "#f8c79a")
        i.poly(at(x, 74, s, [(-14, -27), (14, -27), (13, -56), (-13, -56)]), DARK)
        i.line(at(x, 74, s, [(-15, -6), (13, 24)]), WOOL_L, 5 * s, False)
        i.disc(x, 74 - 40 * s, 4 * s, GOLD, False)


@icon("tempo_parado")
def _(i):
    i.disc(64, 64, 52, BLUE).disc(64, 64, 42, PAPER, False)
    for k in range(12):
        a = math.pi * k / 6
        i.disc(64 + 35 * math.cos(a), 64 + 35 * math.sin(a), 4 if k % 3 == 0 else 2.5, INK, False)
    i.poly([(48, 44), (59, 44), (59, 84), (48, 84)], BLUE_D, False).poly([(69, 44), (80, 44), (80, 84), (69, 84)], BLUE_D, False)


@icon("birra")
def _(i):
    sock(i, 60, 50, 1.0, PINK, PINK_D, RED)
    i.disc(54, 36, 6, INK, False).disc(72, 36, 6, INK, False).line([(46, 26), (60, 32)], INK, 5, False).line([(80, 26), (68, 32)], INK, 5, False)
    for x1, y1, x2, y2 in ((14, 112, 34, 102), (50, 118, 50, 106), (82, 118, 80, 106), (116, 110, 100, 102)):
        i.line([(x1, y1), (x2, y2)], GOLD, 7)
    i.poly(star(108, 24, 5, 14, 6), FIRE)


@icon("maquina_de_lavar")
def _(i):
    i.poly([(16, 10), (112, 10), (112, 118), (16, 118)], PAPER).poly([(16, 10), (112, 10), (112, 32), (16, 32)], STONE_L, False)
    i.disc(34, 21, 6, RED, False).disc(52, 21, 6, BLUE, False)
    i.disc(64, 74, 36, STONE_D).disc(64, 74, 29, BLUE, False)
    i.line("M42 74 Q48 54 66 56 Q86 60 80 78 Q74 90 62 84 Q56 76 66 72", BLUE_L, 7, False).disc(82, 58, 5, PAPER, False).disc(48, 90, 4, PAPER, False)


@icon("bau_virado")
def _(i):
    i.poly(at(64, 34, 1.0, [(-42, -20), (42, -20), (36, 18), (-36, 18)], 172), ORANGE_WOOD).poly(at(64, 34, 1.0, [(-42, -20), (42, -20), (40, -8), (-40, -8)], 172), WOOD, False)
    i.poly(at(64, 32, 1.0, [(-6, -10), (6, -10), (6, 6), (-6, 6)], 172), GOLD, False)
    i.disc(34, 84, 14, RED).disc(34, 84, 5, WOOL_L, False)
    i.poly(at(68, 94, 1.0, [(-13, -13), (13, -13), (13, 13), (-13, 13)], 18), BLUE)
    i.poly(star(100, 80, 5, 18, 8), GOLD).line([(48, 66), (46, 58)], GOLD_L, 5, False).line([(84, 68), (86, 60)], GOLD_L, 5, False)


@icon("luz_acesa")
def _(i):
    for k in range(8):
        a = math.pi * k / 4
        i.line([(64 + 42 * math.cos(a), 52 + 42 * math.sin(a)), (64 + 56 * math.cos(a), 52 + 56 * math.sin(a))], GOLD, 7)
    i.path("M36 50 A28 28 0 1 1 92 50 Q90 68 78 76 L78 86 L50 86 L50 76 Q38 68 36 50 Z", FIRE_L).disc(56, 42, 9, WOOL_L, False)
    i.poly([(50, 86), (78, 86), (74, 112), (54, 112)], STONE).line([(52, 95), (76, 93)], STONE_D, 4, False).line([(53, 104), (75, 102)], STONE_D, 4, False)


@icon("pata_do_gato")
def _(i):
    i.path("M46 6 H86 L88 54 Q112 62 108 90 Q104 114 66 114 Q26 114 22 88 Q20 62 44 54 Z", ORANGE_WOOD)
    for y in (18, 34):
        i.path("M46 %d Q66 %d 86 %d L86 %d Q66 %d 46 %d Z" % (y, y + 10, y, y + 7, y + 17, y + 7), WOOD, False)
    i.oval(65, 92, 17, 12, PINK, False)
    for x, y in ((38, 78), (55, 68), (76, 68), (93, 78)):
        i.oval(x, y, 7, 9, PINK, False)
    for x in (30, 52, 80, 102):
        i.poly([(x - 5, 110), (x + 5, 110), (x, 124)], WOOL_L)


# --- The attributes that had no picture of their own ---

@icon("atributo_truque")
def _(i):
    i.line("M34 104 Q18 92 34 82 Q96 86 94 72 Q30 74 34 60 Q96 62 94 48 Q34 50 38 34", STONE_L, 9)
    i.poly(star(84, 26, 5, 22, 10), GOLD).poly([(20, 104), (108, 104), (108, 118), (20, 118)], RED)


@icon("atributo_alcance")
def _(i):
    i.poly([(8, 76), (120, 76), (120, 108), (8, 108)], GOLD).line([(24, 92), (104, 92)], INK, 4, False)
    for x in range(22, 118, 14):
        i.line([(x, 78), (x, 88 if x % 28 else 84)], INK, 4, False)
    i.line([(18, 44), (98, 44)], TEAL, 10).poly([(92, 24), (120, 44), (92, 64)], TEAL)


@icon("atributo_luz")
def _(i):
    i.poly([(40, 30), (88, 30), (106, 78), (22, 78)], FIRE_L).poly([(64, 30), (88, 30), (106, 78), (64, 78)], GOLD, False)
    i.line([(64, 78), (64, 108)], WOOD, 9).oval(64, 114, 28, 8, WOOD_L)
    i.line([(20, 94), (12, 106)], GOLD_L, 6).line([(108, 94), (116, 106)], GOLD_L, 6).disc(64, 20, 7, RED)


@icon("meia_trocada")
def _(i):
    sock(i, 40, 60, 0.95, ORANGE_WOOD, WOOD, CREAM)
    sock(i, 86, 70, 0.95, TEAL, TEAL_D, RED, 180.0)
    i.line("M46 16 Q64 4 82 16", GOLD, 7).poly([(78, 6), (92, 22), (74, 24)], GOLD)
    i.line("M82 114 Q64 126 46 114", GOLD, 7).poly([(50, 124), (36, 108), (54, 106)], GOLD)


@icon("linha_infinita")
def _(i):
    i.line("M64 64 Q40 28 22 48 Q8 64 22 80 Q40 100 64 64 Q88 28 106 48 Q120 64 106 80 Q88 100 64 64", GOLD, 14)
    i.line("M64 64 Q40 28 22 48 Q8 64 22 80 Q40 100 64 64 Q88 28 106 48 Q120 64 106 80 Q88 100 64 64", GOLD_L, 4, False)
    needle(i, (86, 116), (118, 84), 7)


@icon("relogio_adiantado")
def _(i):
    i.poly([(46, 6), (82, 6), (78, 34), (50, 34)], RED).poly([(46, 122), (82, 122), (78, 94), (50, 94)], RED)
    i.disc(64, 64, 38, GOLD).disc(64, 64, 29, PAPER, False)
    i.line([(64, 64), (64, 44)], INK, 6, False).line([(64, 64), (78, 56)], RED, 5, False).disc(64, 64, 4, INK, False)
    i.poly([(100, 44), (120, 62), (100, 80)], TEAL).poly([(88, 44), (106, 62), (88, 80)], TEAL_L)


@icon("cartola")
def _(i):
    i.oval(64, 98, 54, 16, DARK).poly([(34, 24), (94, 24), (90, 96), (38, 96)], DARK)
    i.poly([(35, 74), (92, 74), (91, 90), (37, 90)], RED, False).oval(64, 24, 30, 9, DARK_L)
    i.line([(84, 20), (112, 6)], WOOL_L, 8).poly(star(108, 40, 5, 14, 6), GOLD)


@icon("ima_de_geladeira")
def _(i):
    i.line("M34 104 V58 A30 30 0 0 1 94 58 V104", RED, 26)
    i.line([(34, 92), (34, 104)], STONE_L, 26).line([(94, 92), (94, 104)], STONE_L, 26)
    i.line("M34 56 A30 30 0 0 1 60 29", RED_L, 6, False)
    for x in (64,):
        i.line([(x, 78), (x, 86)], GOLD, 6).line([(x - 10, 98), (x - 14, 104)], GOLD, 6).line([(x + 10, 98), (x + 14, 104)], GOLD, 6)


@icon("coroa_de_papel")
def _(i):
    i.poly([(14, 34), (38, 62), (50, 22), (64, 58), (78, 22), (90, 62), (114, 34), (106, 102), (22, 102)], GOLD)
    i.poly([(20, 84), (108, 84), (106, 102), (22, 102)], GOLD_D, False)
    for x, c in ((38, RED), (64, TEAL), (90, RED)):
        i.disc(x, 78, 7, c, False)
    i.poly([(84, 88), (112, 84), (114, 96), (86, 100)], "#dfe8f2", False)


@icon("oculos_raio_x")
def _(i):
    i.line([(12, 46), (26, 58)], RED, 9).line([(116, 46), (102, 58)], RED, 9)
    i.poly([(10, 46), (118, 46), (118, 58), (10, 58)], RED)
    for x in (36, 92):
        i.disc(x, 68, 26, RED).disc(x, 68, 19, GREEN_L, False)
        for r in (13, 7):
            i.line("M%d 68 A%d %d 0 1 1 %d 68" % (x - r, r, r, x + r), GREEN_D, 4, False)


@icon("capa_de_heroi")
def _(i):
    i.path("M36 24 Q64 40 92 24 L118 108 Q100 98 84 114 Q64 98 44 114 Q28 98 10 108 Z", RED)
    i.path("M64 34 Q80 32 92 24 L118 108 Q100 98 84 114 Q74 106 64 106 Z", RED_D, False)
    i.poly(star(64, 72, 5, 20, 9), GOLD, False).disc(42, 24, 8, GOLD).disc(86, 24, 8, GOLD).line("M42 24 Q64 38 86 24", GOLD_D, 5)


@icon("fone_de_ouvido")
def _(i):
    i.line("M24 78 V64 A40 40 0 0 1 104 64 V78", DARK_L, 12)
    for x, s in ((24, 1), (104, -1)):
        i.oval(x, 86, 15, 24, TEAL).oval(x + 9 * s, 86, 8, 18, TEAL_D, False)
    i.line("M60 70 V96 M60 70 L78 64 V90", GOLD, 6).disc(54, 98, 8, GOLD).disc(72, 92, 8, GOLD)


@icon("medalha_do_cofrinho")
def _(i):
    i.poly([(30, 6), (56, 6), (74, 48), (50, 56)], RED).poly([(98, 6), (72, 6), (54, 48), (78, 56)], BLUE)
    i.disc(64, 80, 38, GOLD).disc(64, 80, 29, GOLD_L, False)
    i.oval(64, 84, 18, 14, PINK, False).oval(64, 88, 8, 6, PINK_D, False).disc(61, 88, 2, INK, False).disc(67, 88, 2, INK, False)
    i.disc(54, 78, 3, INK, False).disc(74, 78, 3, INK, False).poly([(48, 66), (58, 70), (48, 78)], PINK_D, False).poly([(80, 66), (70, 70), (80, 78)], PINK_D, False)


@icon("buzina_de_bicicleta")
def _(i):
    i.disc(28, 92, 22, RED).disc(22, 84, 6, RED_L, False)
    i.line("M46 80 Q70 74 66 56", GOLD_D, 10)
    i.poly([(56, 60), (74, 48), (118, 58), (90, 10)], GOLD).oval(104, 34, 28, 10, GOLD_L, True, 60)
    i.oval(104, 34, 20, 6, INK, False, 60)


@icon("travesseiro_de_penas")
def _(i):
    i.path("M16 44 Q64 30 112 44 Q104 72 114 100 Q64 112 14 100 Q24 72 16 44 Z", BLUE_L)
    i.path("M24 86 Q64 98 106 84 Q108 92 114 100 Q64 112 14 100 Z", BLUE, False)
    for x in (38, 64, 90):
        i.line([(x, 46), (x, 94)], PAPER, 5, False)
    i.path("M78 30 Q90 4 110 8 Q108 28 84 34 Z", PAPER).line([(78, 34), (102, 14)], STONE, 3, False)


@icon("sapo_catador")
def _(i):
    frog(i, 58, 74, 0.95)
    i.poly([(76, 14), (112, 20), (106, 54), (72, 48)], RED).line([(80, 22), (104, 26), (100, 48), (78, 44), (80, 22)], CREAM, 3, False)


@icon("bolso_fundo")
def _(i):
    i.path("M18 26 H110 V82 Q110 116 64 120 Q18 116 18 82 Z", BLUE).poly([(18, 26), (110, 26), (110, 44), (18, 44)], BLUE_D, False)
    i.line("M28 54 V82 Q30 106 64 110 Q98 106 100 82 V54", GOLD_L, 4, False)
    i.poly([(36, 6), (62, 10), (58, 32), (34, 30)], RED).poly([(66, 12), (90, 6), (92, 30), (68, 32)], TEAL)
    button(i, 64, 72, 12, GOLD, GOLD_D)


@icon("vassourinha")
def _(i):
    i.line([(104, 10), (62, 62)], WOOD, 10)
    i.poly([(50, 54), (74, 74), (56, 116), (12, 84)], GOLD).line([(46, 62), (68, 80)], RED, 8, False)
    for a, b in (((40, 74), (22, 90)), ((48, 82), (34, 100)), ((58, 88), (48, 108))):
        i.line([a, b], GOLD_D, 4, False)
    i.poly([(84, 98), (102, 94), (106, 112), (88, 116)], TEAL)


@icon("luneta_de_papelao")
def _(i):
    i.poly([(14, 78), (44, 60), (58, 84), (28, 102)], ORANGE_WOOD).poly([(42, 56), (78, 34), (96, 66), (60, 88)], WOOD_L)
    i.poly([(76, 28), (100, 14), (122, 54), (98, 68)], ORANGE_WOOD).oval(111, 34, 9, 22, BLUE_L, True, -30)
    i.line([(54, 60), (68, 82)], WOOD, 4, False).line([(60, 92), (52, 118)], WOOD_D, 8).line([(64, 90), (80, 116)], WOOD_D, 8)


def main():
    os.makedirs(OUT, exist_ok=True)
    drawn = {}
    for name, draw in ICONS.items():
        i = Icon()
        draw(i)
        drawn[name] = i.svg()
        with open(os.path.join(OUT, name + ".svg"), "w", encoding="utf-8", newline="\n") as f:
            f.write(drawn[name])
    print("%d icons" % len(drawn))
    if "--sheet" in sys.argv:
        import io
        import cairosvg
        from PIL import Image
        columns, side = 9, 170
        sheet = Image.new("RGB", (columns * side, math.ceil(len(drawn) / columns) * side), (24, 18, 40))
        for n, data in enumerate(drawn.values()):
            picture = Image.open(io.BytesIO(cairosvg.svg2png(bytestring=data.encode(), output_width=150))).convert("RGBA")
            sheet.paste(picture, ((n % columns) * side + 10, (n // columns) * side + 10), picture)
        sheet.save(sys.argv[sys.argv.index("--sheet") + 1])


if __name__ == "__main__":
    main()
