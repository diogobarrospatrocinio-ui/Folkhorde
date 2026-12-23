#!/usr/bin/env python3
"""Draws the icons of the weapons, evolutions, Dons, relics, Totens and Treinar.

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
CREAM, CREAM_D = "#f6e7c4", "#d9bd8c"
GOLD, GOLD_D, GOLD_L = "#ffc53d", "#d98a17", "#fff0a8"
RED, RED_D, RED_L = "#e2402f", "#a4231f", "#ff7a5c"
GREEN, GREEN_D, GREEN_L = "#57b944", "#2f7a34", "#a6e36b"
BLUE, BLUE_D, BLUE_L = "#3aa0e8", "#1f5fa8", "#9fdcff"
TEAL, TEAL_D, TEAL_L = "#2fc4ad", "#13776f", "#a4f5df"
STONE, STONE_D, STONE_L = "#98a2ab", "#5d6772", "#d3dbe0"
FIRE, FIRE_D, FIRE_L = "#ff8a1f", "#e0481a", "#ffdf5e"
SKIN, SKIN_D = "#a9663f", "#7b4327"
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


def feather(i, x, y, angle, length, width, color, shade, tip=None, edge=True):
    """A feather that grows from (x, y); angle 0 = up."""
    shape = [(0, 0), (-width * 0.55, -length * 0.32), (-width * 0.5, -length * 0.72), (0, -length), (width * 0.5, -length * 0.72), (width * 0.55, -length * 0.32)]
    i.poly(turn(shape, angle, (x, y)), color, edge)
    i.poly(turn([(0, 0), (0, -length), (width * 0.5, -length * 0.72), (width * 0.55, -length * 0.32)], angle, (x, y)), shade, False)
    if tip:
        i.poly(turn([(-width * 0.5, -length * 0.72), (0, -length), (width * 0.5, -length * 0.72), (0, -length * 0.62)], angle, (x, y)), tip, False)
    return i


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


# --- weapons ---------------------------------------------------------------------------

@icon("zarabatana")
def _(i):
    i.line([(16, 86), (86, 16)], WOOD, 14)
    i.line([(18, 80), (82, 16)], WOOD_L, 4, False)
    for t in (0.12, 0.42, 0.72):
        x, y = 16 + 70 * t, 86 - 70 * t
        i.line([(x - 5, y - 5), (x + 5, y + 5)], RED_D, 6, False)
    i.line([(80, 10), (92, 22)], WOOD_D, 8)
    i.line([(44, 106), (100, 50)], CREAM, 6)
    i.poly([(92, 46), (116, 34), (104, 58)], STONE_L)
    i.poly([(104, 58), (116, 34), (99, 51)], STONE, False)
    feather(i, 50, 100, 205, 30, 16, RED, RED_D)
    feather(i, 50, 100, 245, 30, 16, BLUE, BLUE_D)


@icon("borduna")
def _(i):
    i.line([(24, 106), (64, 62)], WOOD_D, 13)
    i.poly([(54, 58), (74, 24), (98, 10), (116, 28), (106, 54), (72, 76)], WOOD)
    i.poly([(98, 10), (116, 28), (106, 54), (72, 76), (63, 67)], WOOD_D, False)
    i.poly([(66, 38), (74, 24), (102, 56), (90, 64)], RED, False)
    i.line([(82, 18), (111, 43)], CREAM, 5, False)
    i.line([(60, 47), (82, 70)], CREAM, 4, False)
    i.line([(26, 98), (34, 106)], CREAM, 5, False)
    feather(i, 58, 70, 200, 34, 15, BLUE, BLUE_D)
    feather(i, 62, 74, 165, 32, 15, GOLD, GOLD_D)


@icon("maraca")
def _(i):
    i.line([(60, 66), (24, 106)], WOOD_D, 12)
    i.line([(26, 98), (54, 68)], WOOD_L, 3, False)
    feather(i, 54, 72, 250, 32, 14, RED, RED_D)
    feather(i, 58, 76, 195, 32, 14, GREEN, GREEN_D)
    i.oval(78, 44, 33, 30, FIRE, turn=-45)
    i.path("M55 66 A33 30 -45 0 0 106 28 A40 40 0 0 1 55 66 Z", FIRE_D, False)
    i.line([(52, 38), (62, 46), (64, 34), (76, 42), (78, 28), (90, 34), (92, 20)], CREAM, 5, False)
    i.disc(72, 60, 4, CREAM, False).disc(86, 52, 4, CREAM, False).disc(97, 42, 4, CREAM, False)
    i.line("M112 62 Q120 52 120 42", GOLD, 5)
    i.line("M104 78 Q116 74 122 66", GOLD, 4)


@icon("tambor_de_guerra")
def _(i):
    i.poly([(22, 42), (106, 42), (94, 108), (34, 108)], RED)
    i.poly([(72, 42), (106, 42), (94, 108), (70, 108)], RED_D, False)
    i.line([(25, 56), (40, 100), (52, 58), (64, 102), (76, 58), (88, 100), (103, 56)], CREAM, 4, False)
    i.poly([(32, 98), (96, 98), (94, 110), (34, 110)], WOOD_D)
    i.oval(64, 42, 43, 16, WOOD_D).oval(64, 40, 37, 12, CREAM, False).oval(58, 38, 22, 6, "#fff8e3", False)
    i.line([(74, 38), (108, 12)], WOOD_L, 7)
    i.disc(72, 38, 9, FIRE).disc(70, 36, 4, FIRE_L, False)


@icon("boleadeira")
def _(i):
    for x, y, a, b in ((28, 90, STONE, STONE_D), (78, 104, RED, RED_D), (106, 58, TEAL, TEAL_D)):
        i.line("M58 34 Q%.0f %.0f %.0f %.0f" % ((58 + x) / 2 + 12, (34 + y) / 2 - 8, x, y), WOOD_L, 5)
    for x, y, a, b, c in ((28, 90, STONE, STONE_D, STONE_L), (78, 104, RED, RED_D, RED_L), (106, 58, TEAL, TEAL_D, TEAL_L)):
        i.disc(x, y, 17, a)
        i.path("M%.1f %.1f A17 17 0 0 1 %.1f %.1f A22 22 0 0 0 %.1f %.1f Z" % (x + 12, y - 12, x - 12, y + 12, x + 12, y - 12), b, False)
        i.disc(x - 6, y - 7, 4, c, False)
    i.line("M44 14 Q52 10 58 34", WOOD_L, 6)
    i.disc(58, 34, 9, GOLD).disc(56, 32, 4, GOLD_L, False)


@icon("fogo_de_tocha")
def _(i):
    i.poly([(50, 62), (78, 62), (70, 120), (58, 120)], WOOD)
    i.poly([(66, 62), (78, 62), (70, 120), (65, 120)], WOOD_D, False)
    i.line([(55, 88), (74, 82)], CREAM, 5, False).line([(56, 98), (72, 93)], CREAM, 5, False)
    flame(i, 64, 72, 0.72, FIRE_D, FIRE, FIRE_L)
    i.poly([(44, 60), (84, 60), (80, 76), (48, 76)], WOOD_D)
    i.line([(47, 64), (81, 64)], GOLD, 4, False)


@icon("arco_da_lua")
def _(i):
    i.line([(92, 14), (42, 64), (92, 114)], CREAM, 3)
    i.path("M92 10 A58 58 0 0 1 92 118 A74 74 0 0 0 92 10 Z", "#cfe2ff")
    i.path("M92 10 A58 58 0 0 1 124 64 L108 64 A74 74 0 0 0 92 10 Z", "#ffffff", False)
    i.line([(20, 64), (100, 64)], WOOD_L, 5)
    i.poly([(96, 50), (124, 64), (96, 78), (102, 64)], BLUE_L).poly([(124, 64), (96, 78), (102, 64)], BLUE, False)
    i.poly([(30, 64), (18, 52), (8, 52), (18, 64)], BLUE).poly([(30, 64), (18, 76), (8, 76), (18, 64)], BLUE_D)
    i.disc(113, 24, 4, GOLD_L)


# --- evolutions ------------------------------------------------------------------------

@icon("canto_do_uirapuru")
def _(i):
    i.poly([(40, 84), (10, 108), (30, 112), (54, 98)], RED_D)
    i.path("M22 74 Q34 44 62 44 Q66 22 84 24 Q100 26 100 44 Q100 88 62 100 Q36 104 22 74 Z", RED)
    i.path("M62 100 Q100 88 100 44 Q100 38 97 34 Q92 70 48 100 Z", FIRE, False)
    i.path("M26 72 Q40 52 66 62 Q64 88 40 92 Q30 86 26 72 Z", DARK, False)
    i.path("M34 74 Q46 62 60 68 Q56 82 42 84 Z", DARK_L, False)
    i.poly([(97, 34), (122, 34), (99, 46)], GOLD)
    i.disc(86, 38, 7, "#ffffff", False).disc(88, 38, 4, INK, False)
    i.line([(56, 100), (54, 114)], GOLD_D, 5).line([(68, 98), (70, 112)], GOLD_D, 5)
    i.line([(106, 82), (106, 62), (120, 58), (120, 76)], GOLD, 4)
    i.oval(102, 83, 6, 5, GOLD).oval(116, 78, 6, 5, GOLD)


@icon("dardo_da_coruja")
def _(i):
    i.line([(10, 118), (112, 16)], CREAM, 7)
    i.poly([(98, 12), (122, 6), (116, 30)], STONE_L)
    feather(i, 16, 112, 225, 22, 14, RED, RED_D)
    i.poly([(28, 26), (46, 34), (64, 28), (82, 34), (100, 26), (104, 62), (92, 90), (64, 104), (36, 90), (24, 62)], WOOD)
    i.poly([(64, 28), (82, 34), (100, 26), (104, 62), (92, 90), (64, 104)], WOOD_D, False)
    i.poly([(64, 58), (50, 74), (64, 98), (78, 74)], CREAM, False)
    for x in (45, 83):
        i.disc(x, 58, 19, CREAM, False).disc(x, 58, 14, GOLD, False).disc(x, 58, 7, INK, False).disc(x - 3, 54, 3, "#ffffff", False)
    i.poly([(57, 68), (71, 68), (64, 84)], FIRE, False)


@icon("rede_da_iara")
def _(i):
    i.path("M64 12 Q112 24 116 84 Q90 112 64 100 Q38 112 12 84 Q16 24 64 12 Z", TEAL_D)
    for d in ("M64 12 Q46 56 40 104", "M64 12 Q82 56 88 104", "M64 12 L64 100", "M64 12 Q22 40 22 94", "M64 12 Q106 40 106 94",
              "M38 26 Q64 40 90 26", "M24 46 Q64 68 104 46", "M15 68 Q64 96 113 68"):
        i.line(d, TEAL_L, 4, False)
    for x, y in ((14, 86), (38, 105), (64, 101), (90, 105), (114, 86)):
        i.disc(x, y, 8, GOLD).disc(x - 2, y - 2, 3, GOLD_L, False)
    i.disc(64, 14, 9, WOOD_L)
    i.path("M46 62 Q64 46 80 60 L94 50 L92 78 L80 68 Q64 82 46 62 Z", BLUE_L).disc(56, 61, 3, INK, False)


@icon("tambor_do_lobisomem")
def _(i):
    for k in range(10):
        a = math.tau * k / 10
        i.disc(64 + math.cos(a) * 50, 64 + math.sin(a) * 50, 6, WOOD_L)
    i.disc(64, 64, 49, RED_D).disc(64, 64, 41, CREAM, False)
    i.path("M64 23 A41 41 0 0 1 64 105 A60 60 0 0 0 64 23 Z", CREAM_D, False)
    # The face of the wolf, from the front.
    i.poly([(38, 30), (54, 44), (74, 44), (90, 30), (92, 58), (98, 70), (86, 78), (76, 90), (64, 102), (52, 90), (42, 78), (30, 70), (36, 58)], STONE_D, False)
    i.poly([(64, 44), (74, 44), (90, 30), (92, 58), (98, 70), (86, 78), (76, 90), (64, 102)], DARK_L, False)
    i.poly([(42, 38), (52, 48), (43, 54)], RED_L, False).poly([(86, 38), (76, 48), (85, 54)], RED_L, False)
    i.poly([(64, 62), (76, 74), (72, 90), (64, 100), (56, 90), (52, 74)], CREAM, False)
    i.poly([(42, 60), (57, 66), (46, 70)], GOLD, False).poly([(86, 60), (71, 66), (82, 70)], GOLD, False)
    i.poly([(57, 76), (71, 76), (64, 84)], INK, False).line([(56, 91), (64, 87), (72, 91)], INK, 3, False)


@icon("trilha_do_boitata")
def _(i):
    for x, y, s in ((26, 92, 0.34), (60, 102, 0.34), (92, 84, 0.36), (56, 58, 0.34)):
        flame(i, x, y - 6, s, FIRE_D, FIRE, FIRE_L)
    d = "M16 106 Q36 84 60 104 Q96 122 104 92 Q108 66 72 66 Q36 66 42 40 Q48 24 70 28"
    i.line(d, FIRE_D, 20)
    i.line(d, FIRE, 13, False)
    i.line(d, FIRE_L, 5, False)
    i.poly([(62, 12), (88, 10), (116, 30), (92, 46), (64, 46)], FIRE)
    i.poly([(116, 30), (92, 46), (64, 46), (66, 34)], FIRE_D, False)
    i.disc(84, 24, 6, GOLD_L, False).disc(86, 24, 3, INK, False)
    i.line([(112, 34), (122, 42)], RED, 4)


# --- Dons ------------------------------------------------------------------------------

@icon("aura_ampla")
def _(i):
    i.disc(64, 64, 34, GOLD).disc(64, 64, 26, "#2a3d4c", False).disc(64, 64, 18, TEAL_L, False).disc(64, 64, 11, "#ffffff", False)
    for k in range(4):
        i.poly(turn([(-13, -40), (0, -58), (13, -40), (5, -40), (5, -32), (-5, -32), (-5, -40)], 90 * k, (64, 64)), GOLD_L)
        i.poly(turn([(0, -58), (13, -40), (5, -40), (5, -32), (0, -32)], 90 * k, (64, 64)), GOLD, False)
        i.disc(64 + math.cos(math.radians(45 + 90 * k)) * 52, 64 + math.sin(math.radians(45 + 90 * k)) * 52, 5, TEAL_L)


@icon("bencao_da_fusao")
def _(i):
    for x, y, a, b in ((22, 98, GREEN, GREEN_D), (64, 108, FIRE, FIRE_D), (106, 98, BLUE, BLUE_D)):
        i.line("M%d %d Q%d 74 64 56" % (x, y, x), CREAM, 5)
        i.disc(x, y, 14, a)
        i.path("M%d %d A14 14 0 0 1 %d %d Z" % (x + 10, y - 10, x - 10, y + 10), b, False)
        i.disc(x - 5, y - 1, 2.6, INK, False).disc(x + 5, y - 1, 2.6, INK, False)
    i.poly(star(64, 44, 5, 38, 17), GOLD)
    s = star(64, 44, 5, 38, 17)
    for k in range(5):
        i.poly([(64, 44), s[k * 2], s[(k * 2 + 1) % 10]], GOLD_D if k in (1, 2) else GOLD_L, False)
    i.disc(57, 45, 3.4, INK, False).disc(71, 45, 3.4, INK, False)


@icon("couro_grosso")
def _(i):
    i.poly([(34, 12), (52, 22), (76, 22), (94, 12), (108, 26), (98, 44), (102, 78), (114, 98), (96, 112), (78, 100), (50, 100), (32, 112), (14, 98), (26, 78), (30, 44), (20, 26)], WOOD)
    i.poly([(64, 22), (76, 22), (94, 12), (108, 26), (98, 44), (102, 78), (114, 98), (96, 112), (78, 100), (64, 100)], WOOD_D, False)
    i.poly([(64, 34), (86, 44), (84, 72), (64, 88), (44, 72), (42, 44)], STONE_L)
    i.poly([(64, 34), (86, 44), (84, 72), (64, 88)], STONE, False)
    i.line([(64, 44), (64, 76)], RED, 7, False).line([(52, 57), (76, 57)], RED, 7, False)
    for x, y in ((32, 22), (96, 22), (26, 98), (102, 98)):
        i.disc(x, y, 3.5, CREAM, False)


@icon("elo_da_tribo")
def _(i):
    i.line("M84 34 A26 26 0 1 1 83 34", GOLD, 13)
    i.line("M44 34 A26 26 0 1 1 43 34", TEAL, 13)
    i.line("M62 42 A26 26 0 0 0 60 78", GOLD, 13, False)
    i.line("M66 45 A26 26 0 0 0 58 60", GOLD_L, 4, False)
    i.line("M22 50 A24 24 0 0 1 40 36", TEAL_L, 4, False)
    feather(i, 44, 84, 195, 34, 15, RED, RED_D)
    feather(i, 84, 84, 165, 34, 15, BLUE, BLUE_D)
    i.disc(44, 86, 5, CREAM).disc(84, 86, 5, CREAM)


@icon("fileiras_maiores")
def _(i):
    for x, y, s, a, b in ((30, 74, 0.8, TEAL, TEAL_D), (98, 74, 0.8, TEAL, TEAL_D), (64, 92, 1.12, GOLD, GOLD_D)):
        i.poly([(x - 24 * s, y + 24 * s), (x - 18 * s, y - 6 * s), (x + 18 * s, y - 6 * s), (x + 24 * s, y + 24 * s)], a)
        i.poly([(x, y - 6 * s), (x + 18 * s, y - 6 * s), (x + 24 * s, y + 24 * s), (x, y + 24 * s)], b, False)
        for k in (-1, 0, 1):
            feather(i, x, y - 32 * s, 30 * k, 24 * s, 11 * s, RED if k == 0 else CREAM, RED_D if k == 0 else CREAM_D)
        i.disc(x, y - 20 * s, 14 * s, SKIN)
        i.line([(x - 13 * s, y - 25 * s), (x + 13 * s, y - 25 * s)], CREAM, 5 * s, False)
    i.poly([(96, 10), (106, 10), (106, 20), (116, 20), (116, 30), (106, 30), (106, 40), (96, 40), (96, 30), (86, 30), (86, 20), (96, 20)], GREEN_L)


@icon("passo_ligeiro")
def _(i):
    for y, x in ((44, 12), (66, 6), (88, 16)):
        i.line([(x, y + 10), (x + 30, y)], TEAL_L, 6)
    i.poly(turn([(-13, 38), (-17, 18), (-12, -4), (-18, -22), (-8, -34), (12, -34), (20, -20), (15, 4), (15, 26), (4, 42)], 24, (72, 76)), SKIN)
    i.poly(turn([(0, 40), (4, 42), (15, 26), (15, 4), (20, -20), (12, -34), (6, -34), (8, -10), (4, 14)], 24, (72, 76)), SKIN_D, False)
    for k, (x, y, r) in enumerate(((-14, -44, 8), (-1, -49, 6.5), (9, -47, 5.8), (17, -42, 5.2), (24, -34, 4.8))):
        p = turn([(x, y)], 24, (72, 76))[0]
        i.disc(p[0], p[1], r, SKIN)
    feather(i, 58, 98, -62, 38, 16, GOLD, GOLD_D)
    feather(i, 56, 104, -88, 32, 14, CREAM, CREAM_D)


@icon("sangue_valente")
def _(i):
    i.line([(20, 108), (108, 20)], WOOD_L, 7).line([(108, 108), (20, 20)], WOOD_L, 7)
    i.poly([(100, 12), (120, 8), (116, 28)], STONE_L).poly([(28, 12), (8, 8), (12, 28)], STONE_L)
    i.path("M64 16 Q100 60 98 82 A34 34 0 0 1 30 82 Q28 60 64 16 Z", RED)
    i.path("M64 16 Q100 60 98 82 A34 34 0 0 1 64 116 Q84 80 64 16 Z", RED_D, False)
    i.path("M42 84 Q42 70 50 60 Q48 86 62 100 Q46 100 42 84 Z", RED_L, False)
    i.poly([(68, 58), (52, 82), (62, 82), (56, 102), (78, 76), (67, 76), (76, 58)], GOLD_L, False)


@icon("vigor_do_guardiao")
def _(i):
    i.path("M64 114 Q14 78 14 48 A26 26 0 0 1 64 38 A26 26 0 0 1 114 48 Q114 78 64 114 Z", RED)
    i.path("M64 114 Q114 78 114 48 A26 26 0 0 0 92 23 Q104 60 64 114 Z", RED_D, False)
    i.path("M24 48 A17 17 0 0 1 42 31 Q30 40 32 58 Z", RED_L, False)
    i.poly([(57, 56), (71, 56), (71, 66), (81, 66), (81, 80), (71, 80), (71, 90), (57, 90), (57, 80), (47, 80), (47, 66), (57, 66)], CREAM, False)
    i.line("M64 40 Q64 26 72 16", GREEN_D, 5)
    i.path("M70 20 Q86 2 104 8 Q100 28 70 20 Z", GREEN).path("M70 20 Q88 18 104 8 Q100 28 70 20 Z", GREEN_D, False)
    i.path("M66 28 Q48 24 44 8 Q62 6 66 28 Z", GREEN_L)


# --- relics ----------------------------------------------------------------------------

@icon("casco_do_jabuti")
def _(i):
    for x, y in ((26, 46), (102, 46), (28, 96), (100, 96)):
        i.oval(x, y, 13, 11, GREEN_D)
    i.oval(64, 18, 13, 14, GREEN).disc(59, 14, 2.6, INK, False).disc(69, 14, 2.6, INK, False)
    i.oval(64, 70, 45, 46, WOOD_D)
    i.oval(64, 68, 39, 40, WOOD, False)
    hexagon = [(64 + math.cos(math.radians(60 * k - 90)) * 20, 68 + math.sin(math.radians(60 * k - 90)) * 21) for k in range(6)]
    for k in range(6):
        a = math.radians(60 * k - 90)
        i.line([hexagon[k], (64 + math.cos(a) * 40, 68 + math.sin(a) * 41)], WOOD_D, 5, False)
    i.poly(hexagon, GOLD, False)
    i.poly([hexagon[0], hexagon[1], hexagon[2], hexagon[3]], GOLD_D, False)
    i.line(hexagon + [hexagon[0]], WOOD_D, 5, False)
    i.oval(44, 48, 5, 4, WOOD_L, False).oval(33, 68, 4, 6, WOOD_L, False).oval(44, 90, 5, 4, WOOD_L, False)


@icon("cocar_do_cacique")
def _(i):
    colors = [(BLUE, BLUE_D), (GOLD, GOLD_D), (RED, RED_D), (GOLD, GOLD_D), (BLUE, BLUE_D)]
    for k in (0, 8, 1, 7, 2, 6, 3, 5, 4):
        c = colors[abs(k - 4) if abs(k - 4) < 5 else 4]
        feather(i, 64, 92, -84 + 21 * k, 78 if k % 2 == 0 else 68, 22, c[0], c[1], CREAM)
    i.path("M22 96 Q64 58 106 96 L98 114 Q64 86 30 114 Z", RED_D)
    i.path("M29 98 Q64 68 99 98 L96 104 Q64 77 32 104 Z", CREAM, False)
    for x, y in ((42, 91), (64, 84), (86, 91)):
        i.disc(x, y, 5, TEAL, False)


@icon("coracao_da_mata")
def _(i):
    i.path("M64 116 Q14 80 14 48 A27 27 0 0 1 64 36 A27 27 0 0 1 114 48 Q114 80 64 116 Z", GREEN)
    i.path("M64 116 Q114 80 114 48 A27 27 0 0 0 64 36 Z", GREEN_D, False)
    i.line([(64, 40), (64, 106)], GREEN_L, 5, False)
    for y, x in ((60, 28), (76, 30), (91, 44)):
        i.line([(64, y + 12), (x, y - 8)], GREEN_L, 4, False).line([(64, y + 12), (128 - x, y - 8)], GREEN, 4, False)
    i.disc(64, 62, 15, GOLD).disc(64, 62, 10, GOLD_L, False).disc(61, 59, 4, "#ffffff", False)
    i.line("M64 38 Q62 22 70 12", WOOD_D, 6)


@icon("dente_do_lobisomem")
def _(i):
    i.line("M12 14 Q24 52 58 50 M116 14 Q104 52 70 50", RED_D, 6)
    for x, y in ((20, 32), (33, 44), (108, 32), (95, 44)):
        i.disc(x, y, 6, TEAL)
    i.path("M44 48 Q64 40 84 48 Q92 84 58 120 Q66 90 48 76 Q42 62 44 48 Z", CREAM)
    i.path("M68 45 Q78 46 84 48 Q92 84 58 120 Q80 82 68 45 Z", CREAM_D, False)
    i.path("M42 42 Q64 32 86 42 L84 58 Q64 50 44 58 Z", GOLD)
    i.path("M64 37 Q76 37 86 42 L84 58 Q74 54 64 54 Z", GOLD_D, False)
    i.disc(64, 46, 5, RED, False)


@icon("escama_da_iara")
def _(i):
    for x, y, a, b in ((34, 54, BLUE, BLUE_D), (94, 54, BLUE, BLUE_D)):
        i.path("M%d %d Q%d %d %d %d Q%d %d %d %d Q%d %d %d %d Z" % (x, y - 38, x + 30, y - 22, x + 26, y + 8, x + 18, y + 34, x, y + 38, x - 18, y + 34, x - 26, y + 8), a)
        i.path("M%d %d Q%d %d %d %d Q%d %d %d %d Z" % (x, y - 38, x + 30, y - 22, x + 26, y + 8, x + 18, y + 34, x, y + 38), b, False)
    i.path("M64 18 Q106 38 100 76 Q90 110 64 118 Q38 110 28 76 Q22 38 64 18 Z", TEAL)
    i.path("M64 18 Q106 38 100 76 Q90 110 64 118 Z", TEAL_D, False)
    i.line("M40 58 Q64 34 88 58", TEAL_L, 5, False).line("M36 78 Q64 50 92 78", GOLD_L, 5, False).line("M44 96 Q64 72 84 96", TEAL_L, 5, False)
    i.oval(48, 42, 5, 9, "#ffffff", False, 40)


@icon("fogo_fatuo")
def _(i):
    flame(i, 64, 114, 1.12, BLUE, TEAL, "#eafffb")
    i.oval(55, 84, 4.5, 7, INK, False).oval(73, 84, 4.5, 7, INK, False)
    i.disc(20, 44, 7, TEAL_L).disc(108, 32, 6, TEAL_L).disc(28, 18, 4.5, BLUE_L)


@icon("fogueira_dos_ancestrais")
def _(i):
    flame(i, 64, 96, 0.92, FIRE_D, FIRE, FIRE_L)
    i.line([(22, 110), (98, 88)], WOOD, 14).line([(106, 110), (30, 88)], WOOD_D, 14)
    i.disc(22, 110, 6, WOOD_L, False).disc(106, 110, 6, WOOD_L, False)
    for x, y in ((40, 117), (64, 118), (88, 117)):
        i.oval(x, y, 11, 7, STONE).oval(x - 2, y - 2, 6, 3, STONE_L, False)
    i.disc(24, 48, 4, FIRE_L).disc(102, 40, 4, FIRE_L).disc(96, 16, 3.5, FIRE_L)


@icon("gorro_do_saci")
def _(i):
    i.line("M18 118 Q64 128 104 116", TEAL_L, 5)
    i.line("M30 108 Q64 116 112 104", TEAL_L, 5)
    i.path("M22 92 Q24 40 60 18 Q92 4 112 34 Q118 46 112 56 Q98 40 90 48 Q100 66 104 92 Z", RED)
    i.path("M72 13 Q98 10 112 34 Q118 46 112 56 Q98 40 90 48 Q100 66 104 92 L74 92 Q86 50 72 13 Z", RED_D, False)
    i.path("M34 76 Q38 46 58 32 Q46 54 48 78 Z", RED_L, False)
    i.path("M20 84 Q64 74 106 84 L105 97 Q64 87 21 97 Z", RED_D)
    i.line("M26 90 Q64 82 100 90", GOLD, 3, False)
    i.line("M14 58 Q6 44 20 34 Q34 26 34 40", TEAL_L, 5)


@icon("lua_cheia")
def _(i):
    i.disc(64, 60, 46, "#fff3c9")
    i.path("M92 24 A46 46 0 0 1 38 98 A62 62 0 0 0 92 24 Z", "#e8cf90", False)
    for x, y, r in ((48, 44, 9), (76, 34, 6), (72, 66, 11), (44, 74, 6), (92, 58, 5)):
        i.disc(x, y, r, "#dfc27c", False).disc(x + 1.5, y + 1.5, r * 0.72, "#f1dda0", False)
    i.path("M8 98 Q14 82 32 88 Q42 74 58 86 Q74 80 80 94 Q96 90 100 102 Q100 110 90 110 L18 110 Q8 108 8 98 Z", BLUE_D)
    i.path("M14 98 Q20 88 34 93 Q44 82 57 92 Q68 88 74 98 Z", BLUE, False)
    i.disc(112, 20, 4, GOLD_L).disc(14, 24, 3.5, GOLD_L)


@icon("olho_da_coruja")
def _(i):
    i.poly([(4, 30), (40, 34), (64, 26), (88, 34), (124, 30), (106, 60), (100, 92), (64, 112), (28, 92), (22, 60)], WOOD)
    i.poly([(64, 26), (88, 34), (124, 30), (106, 60), (100, 92), (64, 112)], WOOD_D, False)
    for k in range(12):
        a = math.tau * k / 12
        i.line([(64 + math.cos(a) * 26, 68 + math.sin(a) * 26), (64 + math.cos(a) * 36, 68 + math.sin(a) * 36)], WOOD_L, 5, False)
    i.disc(64, 68, 29, GOLD_D, False).disc(64, 68, 25, GOLD, False)
    i.path("M46 50 A25 25 0 0 1 82 50 A32 32 0 0 0 46 50 Z", FIRE_D, False)
    i.disc(64, 68, 13, INK, False).disc(57, 61, 5, "#ffffff", False).disc(70, 75, 2.6, "#ffffff", False)
    i.poly([(18, 32), (40, 36), (64, 46), (88, 36), (110, 32), (88, 48), (64, 54), (40, 48)], DARK, False)


@icon("pacto_com_a_noite")
def _(i):
    i.poly([(26, 18), (98, 12), (104, 104), (32, 112)], CREAM)
    i.poly([(64, 15), (98, 12), (104, 104), (68, 108)], CREAM_D, False)
    i.line([(18, 18), (104, 10)], WOOD, 11).line([(24, 114), (112, 104)], WOOD_D, 11)
    i.disc(62, 48, 21, "#22315e", False)
    i.path("M68 31 A18 18 0 1 0 78 58 A22 22 0 0 1 68 31 Z", GOLD_L, False)
    i.disc(74, 44, 2.6, "#ffffff", False)
    i.line([(42, 80), (82, 77)], WOOD_D, 4, False).line([(43, 90), (68, 88)], WOOD_D, 4, False)
    i.path("M92 66 Q106 84 105 92 A13 13 0 0 1 79 92 Q79 82 92 66 Z", RED).path("M92 66 Q106 84 105 92 A13 13 0 0 1 92 105 Z", RED_D, False)


@icon("pena_do_uirapuru")
def _(i):
    i.line([(18, 114), (50, 78)], CREAM, 6)
    i.path("M40 92 Q26 60 56 34 Q80 12 112 12 Q116 48 92 72 Q68 98 40 92 Z", RED)
    i.path("M40 92 Q68 60 112 12 Q116 48 92 72 Q68 98 40 92 Z", FIRE, False)
    i.path("M82 20 Q98 12 112 12 Q114 30 106 48 Z", GOLD, False)
    i.line([(40, 92), (100, 24)], CREAM, 4, False)
    i.line([(34, 66), (50, 72)], INK, 4, False).line([(74, 92), (66, 78)], INK, 4, False)
    i.disc(26, 30, 5, GOLD_L).disc(108, 96, 5, GOLD_L).disc(44, 14, 3.5, GOLD_L)


# --- Totens ----------------------------------------------------------------------------

def pole(i, light, dark):
    """The carved post under every head, with the wings of the tribe's colour."""
    i.poly([(44, 74), (84, 74), (80, 118), (48, 118)], WOOD)
    i.poly([(64, 74), (84, 74), (80, 118), (64, 118)], WOOD_D, False)
    i.line([(48, 92), (56, 100), (64, 92), (72, 100), (80, 92)], CREAM, 4, False)
    i.poly([(46, 80), (10, 72), (20, 90), (46, 94)], light)
    i.poly([(82, 80), (118, 72), (108, 90), (82, 94)], dark)
    i.poly([(34, 112), (94, 112), (102, 122), (26, 122)], STONE_D)


@icon("totem_morcego")
def _(i):
    pole(i, WOOD, WOOD_D)
    for side in (-1, 1):
        i.poly([(64 + side * x, y) for x, y in ((18, 78), (30, 58), (44, 50), (60, 52), (56, 66), (58, 82), (46, 78), (42, 92), (32, 84), (18, 96))], FIRE_D if side > 0 else FIRE)
        i.line([(64 + side * 20, 80), (64 + side * 44, 54), (64 + side * 57, 80)], WOOD_D, 3, False)
        i.oval(64 + side * 26, 26, 13, 21, WOOD if side < 0 else WOOD_D, turn=side * 22)
        i.oval(64 + side * 26, 28, 7, 14, RED_L, False, side * 22)
    i.poly([(34, 40), (50, 26), (78, 26), (94, 40), (88, 70), (64, 82), (40, 70)], FIRE)
    i.poly([(64, 26), (78, 26), (94, 40), (88, 70), (64, 82)], FIRE_D, False)
    i.disc(52, 48, 7, GOLD_L, False).disc(76, 48, 7, GOLD_L, False).disc(53, 48, 3, INK, False).disc(75, 48, 3, INK, False)
    i.poly([(50, 64), (78, 64), (64, 72)], INK, False).poly([(54, 64), (60, 64), (57, 73)], "#ffffff", False).poly([(68, 64), (74, 64), (71, 73)], "#ffffff", False)


@icon("totem_onca")
def _(i):
    pole(i, GOLD, GOLD_D)
    i.disc(36, 24, 12, GOLD).disc(92, 24, 12, GOLD_D).disc(36, 24, 6, INK, False).disc(92, 24, 6, INK, False)
    i.poly([(30, 34), (48, 18), (80, 18), (98, 34), (92, 66), (64, 82), (36, 66)], GOLD)
    i.poly([(64, 18), (80, 18), (98, 34), (92, 66), (64, 82)], GOLD_D, False)
    i.poly([(50, 58), (78, 58), (74, 76), (64, 81), (54, 76)], CREAM, False)
    i.disc(50, 44, 6, GREEN_L, False).disc(78, 44, 6, GREEN_L, False).disc(51, 44, 3, INK, False).disc(77, 44, 3, INK, False)
    i.poly([(57, 56), (71, 56), (64, 65)], INK, False)
    for x, y in ((64, 27), (52, 28), (76, 28), (38, 50), (90, 50), (42, 60), (86, 60)):
        i.disc(x, y, 3.4, INK, False)


@icon("totem_sapo")
def _(i):
    pole(i, GREEN, GREEN_D)
    i.disc(40, 26, 15, GREEN).disc(88, 26, 15, GREEN_D)
    i.oval(64, 52, 42, 29, GREEN)
    i.path("M64 23 A42 29 0 0 1 64 81 Q86 52 64 23 Z", GREEN_D, False)
    i.oval(64, 66, 30, 13, GREEN_L, False)
    i.line("M30 54 Q64 70 98 54", INK, 5, False)
    for x in (40, 88):
        i.disc(x, 25, 9, GOLD, False).oval(x, 25, 3, 6, INK, False)
    i.disc(57, 44, 2.4, INK, False).disc(71, 44, 2.4, INK, False)


@icon("totem_saci")
def _(i):
    pole(i, RED, RED_D)
    i.poly([(38, 40), (90, 40), (88, 68), (64, 82), (40, 68)], SKIN_D)
    i.poly([(64, 40), (90, 40), (88, 68), (64, 82)], "#5b2f1c", False)
    i.path("M32 42 Q36 14 62 8 Q92 2 104 24 Q96 22 90 28 Q94 34 96 42 Z", RED)
    i.path("M64 8 Q92 2 104 24 Q96 22 90 28 Q94 34 96 42 L66 42 Z", RED_D, False)
    i.line([(34, 42), (94, 42)], RED_D, 6)
    i.disc(53, 54, 6, "#ffffff", False).disc(75, 54, 6, "#ffffff", False).disc(54, 54, 3, INK, False).disc(76, 54, 3, INK, False)
    i.line("M52 67 Q62 74 74 66", CREAM, 4, False)
    i.line([(76, 70), (100, 70)], WOOD_L, 5).poly([(96, 60), (112, 60), (109, 74), (99, 74)], WOOD)


@icon("totem_curupira")
def _(i):
    pole(i, GREEN, GREEN_D)
    i.poly([(30, 62), (20, 36), (34, 40), (34, 14), (50, 28), (62, 4), (76, 28), (94, 14), (94, 40), (108, 36), (98, 62)], FIRE_D)
    i.poly([(40, 52), (36, 32), (52, 38), (62, 18), (76, 38), (92, 32), (88, 52)], FIRE, False)
    i.poly([(40, 44), (88, 44), (88, 66), (64, 82), (40, 66)], SKIN)
    i.poly([(64, 44), (88, 44), (88, 66), (64, 82)], SKIN_D, False)
    i.poly([(40, 44), (88, 44), (76, 52), (64, 46), (52, 52)], FIRE, False)
    i.disc(53, 58, 5.5, GREEN_L, False).disc(75, 58, 5.5, GREEN_L, False).disc(53, 58, 2.6, INK, False).disc(75, 58, 2.6, INK, False)
    i.line([(55, 71), (73, 71)], INK, 4, False)
    i.poly([(40, 52), (26, 48), (38, 62)], SKIN).poly([(88, 52), (102, 48), (90, 62)], SKIN_D)


@icon("totem_mula")
def _(i):
    pole(i, FIRE, FIRE_D)
    flame(i, 62, 58, 0.62, FIRE_D, FIRE, FIRE_L)
    i.poly([(42, 48), (86, 48), (92, 82), (36, 82)], WOOD_D)
    i.poly([(42, 48), (62, 48), (60, 82), (36, 82)], SKIN, False)
    i.oval(64, 49, 23, 8, FIRE_L).oval(64, 49, 14, 4, "#ffffff", False)
    i.line("M38 66 Q64 78 90 66", GOLD, 6, False)
    i.disc(64, 73, 6, GOLD).disc(62, 71, 2.4, GOLD_L, False)


@icon("treinar")
def _(i):
    i.line([(18, 112), (96, 26)], WOOD_L, 7).line([(110, 112), (32, 26)], WOOD_L, 7)
    i.poly([(90, 24), (110, 8), (104, 34)], STONE_L).poly([(38, 24), (18, 8), (24, 34)], STONE_L)
    for k, (a, b) in enumerate(((GREEN_D, "#235c2a"), (GREEN, GREEN_D), (GREEN_L, GREEN))):
        y = 104 - 24 * k
        i.poly([(64, y - 32), (98, y - 4), (98, y + 12), (64, y - 14), (30, y + 12), (30, y - 4)], a)
        i.poly([(64, y - 32), (98, y - 4), (98, y + 12), (64, y - 14)], b, False)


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
