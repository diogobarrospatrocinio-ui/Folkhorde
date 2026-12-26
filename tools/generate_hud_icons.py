#!/usr/bin/env python3
"""Draws what the fabric kit of the HUD (assets/ui/fabric, art approved by Diogo) does not have:
the other toys, the Remendados, the pieces of toy, the golden thread, the pictures of 7 Truques and
8 Badaladas, the scissors and the button of the sliders (assets/ui/hud_icons/*.svg), in the style of
icone_sapo.png and truque_icone_chule.png: dark outline, flat colours, readable at 30 px. Also
the purple knitting of the bosses and the felt of the menus. Own art, CC0. Deterministic.

    python3 tools/generate_hud_icons.py     (needs numpy and Pillow)
"""
import math
import os

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "ui", "hud_icons")
FABRIC = os.path.join(ROOT, "assets", "ui", "fabric")
INK = "#23153a"
CREAM, RED, TEAL, YELLOW, ORANGE = "#fff4dc", "#ee4153", "#35b5a8", "#ffd34f", "#ff8a35"


def shape(tag, fill, width=8):
    return "<%s fill='%s' stroke='%s' stroke-width='%s' stroke-linejoin='round' stroke-linecap='round'/>" % (tag, fill, INK, width)


def flat(tag, fill):
    return "<%s fill='%s'/>" % (tag, fill)


def line(d, color=INK, width=7):
    return "<path d='%s' fill='none' stroke='%s' stroke-width='%s' stroke-linecap='round' stroke-linejoin='round'/>" % (d, color, width)


def eye(x, y, r=13, look=(0, 1)):
    return shape("circle cx='%s' cy='%s' r='%s'" % (x, y, r), "#ffffff", 6) + flat("circle cx='%s' cy='%s' r='%s'" % (x + look[0], y + look[1], r * 0.42), INK)


TOYS = {
    # Paper plane.
    "morcego": [
        shape("path d='M10 52 L118 12 L78 106 L56 74 Z'", "#f7fbff"),
        flat("path d='M118 12 L56 74 L78 106 Z'", "#a9d2f2"),
        line("M118 12 L56 74 L78 106"), line("M56 74 L50 102 L66 88", INK, 7),
        line("M34 52 L74 37", "#7db4e6", 5)],
    # Plastic dinosaur.
    "onca": [
        shape("path d='M22 40 L30 14 L46 28 L58 8 L72 26 L88 14 L92 38 Z'", YELLOW),
        shape("path d='M18 60 C18 34 40 26 62 28 C86 28 98 40 100 50 C116 52 120 62 116 76 C112 92 92 98 70 98 C40 102 18 90 18 60 Z'", ORANGE),
        eye(58, 50, 14, (2, 1)), flat("circle cx='103' cy='62' r='4'", INK),
        line("M56 80 C74 88 94 86 110 76", INK, 7),
        flat("path d='M72 85 L78 96 L84 86 Z M90 84 L95 94 L101 81 Z'", "#ffffff")],
    # Spinning top.
    "saci": [
        shape("rect x='56' y='6' width='16' height='28' rx='7'", CREAM),
        shape("path d='M14 48 C20 30 108 30 114 48 C114 74 82 90 64 114 C46 90 14 74 14 48 Z'", RED),
        flat("path d='M18 58 C40 70 88 70 110 58 C106 68 98 76 90 84 C74 90 54 90 38 84 C30 76 22 68 18 58 Z'", YELLOW),
        flat("path d='M42 87 C56 91 72 91 86 87 L64 109 Z'", TEAL),
        line("M30 46 C40 40 52 39 60 39", "#ff9aa0", 6)],
    # Cymbal monkey.
    "curupira": [
        shape("circle cx='20' cy='62' r='14'", "#e9b98a"), shape("circle cx='108' cy='62' r='14'", "#e9b98a"),
        shape("path d='M64 26 C96 26 104 46 104 66 C104 94 86 112 64 112 C42 112 24 94 24 66 C24 46 32 26 64 26 Z'", "#a5623a"),
        flat("path d='M64 54 C72 42 94 44 94 62 C94 70 90 74 90 82 C90 98 78 105 64 105 C50 105 38 98 38 82 C38 74 34 70 34 62 C34 44 56 42 64 54 Z'", "#f6cfa0"),
        shape("path d='M46 30 L50 6 L78 6 L82 30 Z'", RED, 7),
        eye(49, 62, 11), eye(79, 62, 11), line("M46 86 C54 97 74 97 82 86", INK, 7)],
    # Friction car.
    "mula": [
        shape("path d='M32 52 C36 26 44 20 62 20 L74 20 C90 20 94 32 100 52 Z'", "#bfeaf5"),
        line("M66 22 L66 50", INK, 6),
        shape("path d='M10 60 C10 50 18 48 32 48 L100 48 C114 50 120 58 120 72 L118 88 L12 88 Z'", RED),
        flat("rect x='16' y='64' width='98' height='8' rx='3'", CREAM),
        shape("circle cx='38' cy='90' r='18'", "#4a3f63"), shape("circle cx='92' cy='90' r='18'", "#4a3f63"),
        flat("circle cx='38' cy='90' r='7'", YELLOW), flat("circle cx='92' cy='90' r='7'", YELLOW)],
}

def ring(x, y, r, color, width):
    return ("<circle cx='%s' cy='%s' r='%s' fill='none' stroke='%s' stroke-width='%s'/>" % (x, y, r, INK, width + 16)
            + "<circle cx='%s' cy='%s' r='%s' fill='none' stroke='%s' stroke-width='%s'/>" % (x, y, r, color, width))


def rope(d, color, width):
    """A line with a dark edge."""
    return line(d, INK, width + 16) + line(d, color, width)


def turned(angle, x, y, parts):
    return "<g transform='rotate(%s %s %s)'>%s</g>" % (angle, x, y, "".join(parts))


def star(x, y, r, color=YELLOW):
    points = " ".join("%.1f,%.1f" % (x + math.sin(math.pi * k / 5) * r * (1.0 if k % 2 == 0 else 0.48),
                                      y - math.cos(math.pi * k / 5) * r * (1.0 if k % 2 == 0 else 0.48)) for k in range(10))
    return shape("polygon points='%s'" % points, color, 8)


def brick(x, y, w, color):
    return shape("rect x='%s' y='%s' width='%s' height='40' rx='6'" % (x, y, w), color) + line("M%s %s H%s" % (x + 11, y + 11, x + w - 13), "#ffffff66", 6)


def soldier(x, y, k):
    return "<g transform='translate(%s %s) scale(%s)'>" % (x, y, k) + "".join([
        shape("path d='M-26 58 L-26 116 L26 116 L26 58 Z'", RED, 9), line("M-20 64 L20 104", CREAM, 9),
        shape("circle cx='0' cy='42' r='22'", "#ffd6b0", 9), shape("path d='M-24 34 L-22 -8 Q0 -20 22 -8 L24 34 Z'", "#3b4f9c", 9),
        flat("circle cx='0' cy='12' r='7'", YELLOW), flat("circle cx='-8' cy='46' r='3.5'", INK), flat("circle cx='8' cy='46' r='3.5'", INK)]) + "</g>"


# The stinky cloud of the common sock is the ready piece truque_icone_chule.png.
TRICKS = {
    # A sock that stretches and grabs.
    "elastico": [
        rope("M44 140 C44 84 78 78 104 98 C132 120 152 96 152 62", "#ff8fa8", 30),
        line("M42 132 C44 92 74 82 98 98", "#ffc4cf", 7), line("M60 104 l14 14 M88 88 l-2 20 M120 106 l10 -18 M146 86 l-18 -8", "#d85a7d", 6),
        shape("rect x='20' y='134' width='50' height='30' rx='9'", RED, 9),
        shape("path d='M126 52 C124 20 152 10 176 16 C204 22 214 44 206 58 L172 58 L204 74 C196 92 160 92 140 80 C130 74 126 64 126 52 Z'", "#ff8fa8", 9),
        eye(160, 38, 13, (3, 1)), line("M172 58 L200 66", RED, 6)],
    # Whistle of the general: the whole crew charges.
    "atacar": [
        shape("path d='M24 58 L128 58 L128 88 L110 92 C112 128 92 152 64 152 C36 152 16 132 16 104 C16 84 18 70 24 58 Z'", YELLOW, 9),
        shape("circle cx='64' cy='104' r='24'", "#c98a1f", 8), flat("circle cx='70' cy='110' r='10'", CREAM),
        shape("rect x='86' y='44' width='20' height='16' rx='4'", RED, 8),
        line("M150 50 C164 62 164 84 150 96", CREAM, 9), line("M174 34 C198 58 198 88 174 112", CREAM, 9)],
    # A wall of toy blocks with a flag.
    "trincheira": [
        rope("M116 52 V10", CREAM, 7), shape("path d='M120 8 L162 20 L120 34 Z'", RED, 8),
        brick(46, 50, 66, YELLOW), brick(116, 50, 70, "#4aa8f0"),
        brick(20, 94, 58, RED), brick(82, 94, 70, "#7ed957"), brick(156, 94, 56, ORANGE),
        brick(46, 138, 66, "#4aa8f0"), brick(116, 138, 70, YELLOW)],
    # A magnet with two toys on their way.
    "puxao": [
        turned(-90, 130, 92, [
            line("M84 60 V98 A46 46 0 0 0 176 98 V60", INK, 54), line("M84 60 V98 A46 46 0 0 0 176 98 V60", RED, 37),
            line("M84 64 V52 M176 64 V52", INK, 54), "<path d='M84 72 V44 M176 72 V44' fill='none' stroke='%s' stroke-width='37'/>" % CREAM,
            "<path d='M61 74 H107 M153 74 H199' stroke='%s' stroke-width='8'/>" % INK]),
        line("M20 46 H50 M12 92 H36 M20 138 H50", CREAM, 10)],
    # A thread that closes a circle, and its needle.
    "linha_solta": [
        rope("M150 148 C80 182 18 140 26 86 C34 30 120 2 170 40 C196 60 200 92 184 118", RED, 13),
        line("M44 78 C54 48 94 30 128 34", "#ff9aa0", 5),
        line("M196 92 L150 160", INK, 26), line("M196 92 L150 160", "#dfe8f4", 11), line("M190 101 L183 112", INK, 5),
        shape("circle cx='100' cy='96' r='30'", CREAM, 9), flat("circle cx='90' cy='88' r='5'", INK), flat("circle cx='110' cy='88' r='5'", INK),
        flat("circle cx='90' cy='106' r='5'", INK), flat("circle cx='110' cy='106' r='5'", INK)],
    # A sock that rolls: the arrow of the tumble around a ball of wool.
    "cambalhota": [
        line("M46 126 C14 82 50 24 110 24 C152 24 184 50 188 88", INK, 32), line("M46 126 C14 82 50 24 110 24 C152 24 184 50 188 88", YELLOW, 15),
        shape("path d='M158 86 L216 86 L188 124 Z'", YELLOW, 9),
        shape("circle cx='112' cy='106' r='48'", "#7fe0d0", 9),
        line("M76 82 C98 96 112 120 112 150 M94 66 C122 82 140 108 142 138 M70 118 C98 108 130 92 146 74", "#2c9a90", 7)],
    # A pacifier with a burning fuse.
    "chupeta_bomba": [
        ring(116, 138, 26, TEAL, 11),
        shape("path d='M90 84 C78 40 96 18 116 18 C136 18 154 40 142 84 Z'", "#ffd9a8", 9), line("M102 50 C102 38 106 32 112 30", "#fff4dc", 7),
        shape("path d='M36 92 C60 68 172 68 196 92 C186 122 152 116 116 116 C80 116 46 122 36 92 Z'", "#ff8fa8", 9), line("M62 92 C82 84 102 82 118 82", "#ffd0da", 7),
        rope("M140 30 C158 14 174 22 180 36", CREAM, 5), star(194, 46, 25, ORANGE), flat("circle cx='194' cy='47' r='7'", "#fff4dc")],
}

CHIMES = {
    # A frog that grew, beside one that did not.
    "turma_gigante": [
        shape("path d='M22 126 C22 78 60 58 104 58 C148 58 186 78 186 126 C186 168 150 186 104 186 C58 186 22 168 22 126 Z'", "#7ed348", 11),
        shape("circle cx='66' cy='56' r='34'", "#7ed348", 11), shape("circle cx='142' cy='56' r='34'", "#7ed348", 11),
        eye(68, 56, 21, (3, 2)), eye(140, 56, 21, (-3, 2)), line("M62 126 C84 150 124 150 146 126", INK, 10),
        # The size of the others.
        shape("path d='M144 176 C144 156 156 150 172 150 C188 150 200 156 200 176 C200 190 188 194 172 194 C156 194 144 190 144 176 Z'", "#b5ec6a", 8),
        shape("circle cx='160' cy='150' r='11'", "#ffffff", 7), shape("circle cx='184' cy='150' r='11'", "#ffffff", 7), flat("circle cx='160' cy='151' r='4'", INK), flat("circle cx='184' cy='151' r='4'", INK)],
    # Tin soldiers.
    "parada_militar": [soldier(44, 66, 0.86), soldier(164, 66, 0.86), soldier(104, 42, 1.2)],
    # A clock on pause.
    "tempo_parado": [
        shape("path d='M44 32 a22 22 0 0 1 40 -10 Z M164 32 a22 22 0 0 0 -40 -10 Z'", ORANGE, 9), line("M54 166 L38 188 M154 166 L170 188", INK, 18),
        shape("circle cx='104' cy='104' r='82'", "#58b9ef", 11), shape("circle cx='104' cy='104' r='60'", CREAM, 7),
        shape("rect x='76' y='76' width='19' height='56' rx='6'", "#3b6fd0", 8), shape("rect x='113' y='76' width='19' height='56' rx='6'", "#3b6fd0", 8)],
    # An angry sock that stomps.
    "birra": [
        shape("path d='M58 40 L134 40 L132 96 C132 112 176 112 178 138 C180 164 158 166 130 166 L88 166 C64 166 56 150 58 126 Z'", "#ff8fa8", 11),
        shape("rect x='50' y='14' width='92' height='32' rx='11'", RED, 11), eye(80, 84, 14, (3, 2)), eye(116, 84, 14, (-3, 2)),
        line("M62 60 L92 74 M134 60 L104 74", INK, 11), line("M84 122 C94 110 106 110 114 122", INK, 9),
        line("M30 184 H70 M98 190 H134 M160 184 H194", CREAM, 10), star(178, 62, 22, YELLOW)],
    # A washing machine.
    "maquina_de_lavar": [
        shape("rect x='24' y='12' width='160' height='176' rx='20'", CREAM, 11), line("M30 54 H178", "#cdbfae", 8),
        flat("circle cx='54' cy='34' r='10'", RED), flat("circle cx='84' cy='34' r='10'", YELLOW), flat("rect x='120' y='26' width='44' height='16' rx='7'", TEAL),
        shape("circle cx='104' cy='120' r='50'", "#5d6f94", 9), shape("circle cx='104' cy='120' r='34'", "#58b9ef", 6),
        line("M80 124 C84 102 118 98 124 116 C128 132 104 140 100 124", "#ffffff", 8)],
    # The toy chest, upside down.
    "bau_virado": [
        turned(-14, 104, 56, [shape("path d='M40 26 H168 V88 H40 Z'", "#c47a3a", 11), line("M46 48 H162", "#e8a662", 7), shape("rect x='90' y='70' width='28' height='32' rx='6'", YELLOW, 8),
                              shape("rect x='30' y='14' width='148' height='22' rx='8'", "#e29a4c", 10)]),
        shape("circle cx='48' cy='152' r='27'", RED, 9), line("M28 142 C44 154 54 154 70 140", CREAM, 7),
        shape("rect x='90' y='136' width='42' height='42' rx='7'", "#4aa8f0", 9), star(166, 142, 29, YELLOW)],
    # A light bulb.
    "luz_acesa": [
        line("M104 12 V20 M28 36 L40 46 M180 36 L168 46 M12 100 H24 M196 100 H184", INK, 22), line("M104 12 V20 M28 36 L40 46 M180 36 L168 46 M12 100 H24 M196 100 H184", YELLOW, 9),
        shape("path d='M104 34 C146 34 166 64 162 96 C158 122 136 128 134 148 H74 C72 128 50 122 46 96 C42 64 62 34 104 34 Z'", "#ffe37a", 11),
        line("M70 90 C68 72 78 60 92 56", "#ffffff", 9), line("M88 146 L92 104 L104 118 L116 104 L120 146", ORANGE, 8),
        shape("path d='M74 148 H134 V170 Q134 190 104 190 Q74 190 74 170 Z'", "#b9c4d8", 10), line("M80 166 H128", INK, 7)],
    # The paw of a cat.
    "pata_do_gato": [
        shape("path d='M66 10 H142 V82 C180 90 194 120 186 148 C178 180 146 186 104 186 C62 186 30 180 22 148 C14 120 28 90 66 82 Z'", ORANGE, 11),
        line("M72 34 H104 M72 60 H96", "#c65a1c", 12),
        shape("path d='M104 118 C126 118 142 136 138 154 C134 168 118 162 104 162 C90 162 74 168 70 154 C66 136 82 118 104 118 Z'", "#ffb3c4", 7),
        flat("ellipse cx='48' cy='122' rx='12' ry='16'", "#ffb3c4"), flat("ellipse cx='84' cy='98' rx='12' ry='16'", "#ffb3c4"),
        flat("ellipse cx='124' cy='98' rx='12' ry='16'", "#ffb3c4"), flat("ellipse cx='160' cy='122' rx='12' ry='16'", "#ffb3c4")],
}


GOLD, GREEN = "#ffc93c", "#5fc43a"


def sewn(*stitches):
    """The thick golden thread that joins the two halves of a Remendado: (x1, y1, x2, y2) each."""
    d = " ".join("M%s %s L%s %s" % one for one in stitches)
    return line(d, INK, 13) + line(d, GOLD, 7)


def wing(side):
    """A folded paper wing with a red point, at the left (-1) or right (1)."""
    def x(v):
        return 64 + side * v
    return [shape("path d='M%s 62 L%s 26 L%s 50 L%s 84 Z'" % (x(28), x(60), x(62), x(30)), "#f7fbff", 7),
            flat("path d='M%s 30 L%s 28 L%s 49 L%s 57 Z'" % (x(53), x(59), x(60), x(50)), RED)]


def brow(d):
    return line(d, INK, 8)


# The seven Remendados (Mesa de Costura): two toys, one crooked face, golden stitches.
PATCHWORKS = {
    "sapo_bomba": wing(-1) + wing(1) + [
        shape("circle cx='44' cy='34' r='18'", GREEN), shape("circle cx='84' cy='34' r='18'", GREEN),
        shape("path d='M64 36 C94 34 106 56 102 80 C98 104 82 112 64 112 C46 112 30 104 26 80 C22 56 34 34 64 36 Z'", GREEN),
        flat("path d='M33 86 C44 80 84 80 95 86 C92 102 78 107 64 107 C50 107 36 102 33 86 Z'", "#fff0a8"),
        eye(43, 33, 15, (2, 2)), eye(85, 34, 12, (-2, 2)), brow("M30 14 L54 20 M76 20 L98 12"),
        shape("path d='M38 66 C50 72 78 72 92 62 C90 84 78 90 64 90 C50 90 40 82 38 66 Z'", "#7a1f35", 6),
        flat("path d='M52 84 C58 76 72 76 78 83 C70 88 60 88 52 84 Z'", "#ff7d8a"),
        sewn((26, 58, 38, 52), (25, 72, 37, 69), (92, 52, 104, 58), (93, 69, 104, 72))],
    "pterodatilo": wing(-1) + wing(1) + [
        shape("path d='M58 32 L104 6 L86 44 Z'", "#f7fbff", 7), flat("path d='M84 21 L100 11 L91 30 Z'", RED),
        shape("path d='M64 26 C88 26 96 44 94 60 C92 74 82 80 78 88 L64 116 L50 88 C46 80 36 74 34 60 C32 44 40 26 64 26 Z'", ORANGE),
        flat("path d='M50 80 L78 80 L64 108 Z'", YELLOW), line("M48 84 C58 90 70 90 80 84", INK, 6),
        eye(48, 52, 15, (3, 2)), eye(81, 53, 12, (-2, 2)), brow("M33 32 L58 38 M72 38 L95 30"),
        sewn((58, 20, 62, 36), (72, 16, 74, 32), (84, 22, 82, 36))],
    "helicoptero": [
        shape("path d='M6 22 C6 14 40 12 60 18 L60 28 C40 32 6 30 6 22 Z'", "#f7fbff", 6), shape("path d='M122 22 C122 14 88 12 68 18 L68 28 C88 32 122 30 122 22 Z'", "#f7fbff", 6),
        flat("path d='M10 22 C10 18 18 17 28 17 L28 28 C18 28 10 26 10 22 Z M118 22 C118 18 110 17 100 17 L100 28 C110 28 118 26 118 22 Z'", RED),
        shape("rect x='57' y='14' width='14' height='24' rx='6'", GOLD, 6),
        shape("path d='M64 34 C90 34 98 50 96 66 L32 66 C30 50 38 34 64 34 Z'", "#f2c48a"),
        shape("path d='M18 70 C24 60 104 60 110 70 C108 90 80 98 64 118 C48 98 20 90 18 70 Z'", RED),
        flat("path d='M23 78 C44 86 84 86 105 78 C100 86 92 91 85 96 C72 100 56 100 43 96 C36 91 28 86 23 78 Z'", YELLOW),
        flat("path d='M47 98 C58 101 70 101 81 98 L64 113 Z'", GREEN),
        eye(48, 50, 13, (2, 1)), eye(79, 51, 11, (-1, 1)), brow("M34 34 L56 38 M72 38 L92 32"),
        sewn((36, 62, 34, 76), (55, 65, 54, 79), (74, 65, 75, 79), (92, 62, 95, 75))],
    "discoteca": [
        shape("circle cx='28' cy='46' r='12'", "#f6cfa0", 7), shape("circle cx='100' cy='46' r='12'", "#f6cfa0", 7),
        shape("path d='M64 18 C92 18 98 36 96 52 C94 68 80 74 64 74 C48 74 34 68 32 52 C30 36 36 18 64 18 Z'", "#a5623a"),
        flat("path d='M64 38 C74 30 90 34 90 48 C90 62 78 69 64 69 C50 69 38 62 38 48 C38 34 54 30 64 38 Z'", "#f6cfa0"),
        shape("path d='M40 24 C42 6 86 4 90 22 C74 16 54 18 40 24 Z'", RED, 7), shape("circle cx='66' cy='8' r='7'", CREAM, 6),
        eye(50, 44, 12, (1, 1)), eye(79, 45, 10, (0, 1)), line("M52 58 C58 66 72 66 80 56", INK, 7),
        shape("path d='M16 84 C22 72 106 72 112 84 C110 104 86 108 64 120 C42 108 18 104 16 84 Z'", "#dfe8f2"),
        flat("path d='M22 82 L40 78 L42 92 L25 94 Z M60 77 L78 78 L78 92 L60 92 Z M42 92 L60 92 L60 106 L46 104 Z M78 92 L96 90 L88 102 L78 104 Z'", TEAL),
        flat("path d='M40 78 L60 77 L60 92 L42 92 Z M78 78 L98 80 L96 90 L78 92 Z M60 92 L78 92 L78 104 L64 112 L60 106 Z'", YELLOW),
        flat("path d='M25 94 L42 92 L46 104 L32 100 Z M98 80 L107 84 L104 93 L96 90 Z'", "#ff6b6b"),
        sewn((38, 66, 36, 82), (54, 70, 53, 86), (72, 70, 73, 86), (89, 66, 92, 81))],
    "rei_do_barulho": [
        shape("circle cx='106' cy='70' r='14'", "#f6cfa0", 7), shape("path d='M26 50 L4 34 L16 72 Z'", GREEN, 7),
        shape("path d='M64 34 C94 34 104 50 104 72 C104 98 86 114 64 114 C42 114 24 98 24 72 C24 50 34 34 64 34 Z'", ORANGE),
        flat("path d='M64 38 C91 38 100 52 100 72 C100 95 84 110 64 110 Z'", "#a5623a"),
        shape("path d='M34 40 L28 8 L48 24 L64 4 L80 24 L100 8 L94 40 C76 32 52 32 34 40 Z'", YELLOW, 7),
        shape("path d='M38 82 C50 74 78 74 92 80 C92 100 80 107 64 107 C48 107 38 100 38 82 Z'", "#7a1f35", 7),
        flat("path d='M46 81 L53 91 L59 79 Z M70 79 L76 91 L84 80 Z'", "#ffffff"), flat("path d='M50 99 C58 91 72 91 79 98 C72 104 58 104 50 99 Z'", "#ff7d8a"),
        eye(45, 59, 14, (2, 1)), eye(82, 60, 12, (-1, 1)), brow("M29 42 L54 48 M74 48 L98 42"),
        sewn((57, 40, 71, 44), (57, 54, 71, 58), (57, 68, 71, 71))],
    "sapomovel": [
        shape("circle cx='42' cy='26' r='16'", GREEN), shape("circle cx='84' cy='26' r='16'", GREEN),
        shape("path d='M64 28 C92 28 100 46 98 66 L30 66 C28 46 36 28 64 28 Z'", GREEN),
        eye(41, 25, 14, (2, 2)), eye(85, 26, 11, (-2, 2)), brow("M28 8 L52 13 M75 13 L97 6"),
        line("M44 52 C54 60 74 60 86 49", INK, 7),
        shape("path d='M10 74 C10 64 24 62 34 62 L98 62 C112 64 118 72 118 84 L116 98 L12 98 Z'", RED),
        flat("rect x='16' y='82' width='96' height='8' rx='3'", YELLOW),
        shape("circle cx='36' cy='100' r='17'", "#4a3f63"), shape("circle cx='94' cy='100' r='17'", "#4a3f63"),
        flat("circle cx='36' cy='100' r='7'", YELLOW), flat("circle cx='94' cy='100' r='7'", YELLOW),
        sewn((36, 56, 33, 72), (52, 58, 51, 74), (68, 58, 69, 74), (86, 57, 89, 72))],
    "dino_turbo": [
        shape("path d='M96 94 L124 70 L118 88 L126 98 L112 104 Z'", YELLOW, 6),
        shape("path d='M50 26 L62 6 L74 22 L88 8 L96 30 L112 28 L108 52 Z'", GREEN, 7),
        shape("path d='M14 48 C14 24 42 18 62 24 C84 26 104 44 106 68 L34 68 C22 66 14 60 14 48 Z'", ORANGE),
        eye(50, 38, 14, (-2, 1)), flat("circle cx='24' cy='46' r='4'", INK), brow("M34 20 L62 24"), line("M22 58 C32 64 44 62 52 56", INK, 7),
        shape("path d='M8 82 C8 70 20 66 34 66 L98 66 C108 68 112 74 112 86 L110 100 L10 100 Z'", RED),
        flat("path d='M18 88 L64 78 L104 84 L104 90 L18 94 Z'", YELLOW),
        shape("circle cx='32' cy='102' r='16'", "#4a3f63"), shape("circle cx='88' cy='102' r='16'", "#4a3f63"),
        flat("circle cx='32' cy='102' r='6'", YELLOW), flat("circle cx='88' cy='102' r='6'", YELLOW),
        sewn((40, 60, 37, 76), (56, 61, 55, 77), (72, 61, 73, 77), (88, 60, 91, 75))],
}

# The pieces of toy that the holey sock sews onto a weapon.
PARTS = {
    "sapo": [line("M40 104 L88 92 L40 78 L88 64 L40 50 L84 38", INK, 21), line("M40 104 L88 92 L40 78 L88 64 L40 50 L84 38", "#dfe8f2", 8),
             shape("path d='M36 34 C36 14 92 14 92 34 C92 46 36 46 36 34 Z'", GREEN)],
    "morcego": [shape("path d='M14 92 L112 14 L100 84 L62 78 Z'", "#f7fbff"), flat("path d='M112 14 L62 78 L100 84 Z'", "#a9d2f2"),
                shape("path d='M92 30 L112 14 L108 40 Z'", RED, 6), line("M112 14 L62 78", INK, 7)],
    "onca": [shape("path d='M22 26 C44 14 84 14 106 26 C104 48 92 96 82 112 C74 98 70 72 64 56 C58 72 54 98 46 112 C36 96 24 48 22 26 Z'", "#fffaf0"),
             flat("path d='M26 28 C44 18 84 18 102 28 C100 42 28 42 26 28 Z'", ORANGE), line("M24 42 C48 50 80 50 104 42", INK, 7)],
    "saci": [shape("rect x='56' y='6' width='16' height='26' rx='7'", CREAM), shape("path d='M14 46 C20 28 108 28 114 46 C114 72 82 90 64 114 C46 90 14 72 14 46 Z'", RED),
             flat("path d='M18 56 C40 68 88 68 110 56 C106 68 98 76 90 84 C74 90 54 90 38 84 C30 76 22 68 18 56 Z'", YELLOW), flat("path d='M42 88 C56 92 72 92 86 88 L64 109 Z'", TEAL)],
    "curupira": [shape("circle cx='64' cy='60' r='52'", "#ffc84a"), "<circle cx='64' cy='60' r='34' fill='none' stroke='#e09a22' stroke-width='6'/>",
                 shape("circle cx='64' cy='60' r='16'", "#ffe08a", 7), shape("path d='M56 50 C48 34 80 34 72 50 Z'", RED, 7), line("M28 38 C36 24 48 18 58 16", "#fff2c4", 7)],
    "mula": [shape("circle cx='64' cy='60' r='52'", "#4a3f63"), shape("circle cx='64' cy='60' r='30'", YELLOW, 7), shape("circle cx='64' cy='60' r='10'", RED, 6),
             line("M64 34 L64 42 M64 78 L64 86 M38 60 L46 60 M82 60 L90 60", INK, 7), line("M26 40 C32 28 42 20 54 17", "#8577a8", 7)],
}


def knob(rim, face):
    """The sewing button that slides along the tape in the options."""
    return [shape("circle cx='32' cy='32' r='27'", rim, 6), flat("circle cx='32' cy='30' r='20'", face)] + [
        flat("circle cx='%s' cy='%s' r='3.6'" % (32 + x, 30 + y), INK) for x in (-6, 6) for y in (-6, 6)]


EXTRA = {
    # The Linha Dourada: a wooden spool with its needle.
    "linha_dourada": [
        shape("path d='M40 24 L88 24 L88 98 L40 98 Z'", GOLD), line("M42 42 L86 36 M42 56 L86 50 M42 70 L86 64 M42 84 L86 78", "#e8961e", 5),
        shape("rect x='28' y='10' width='72' height='18' rx='8'", "#f2c48a"), shape("rect x='28' y='92' width='72' height='18' rx='8'", "#f2c48a"),
        line("M88 74 C112 70 118 88 108 104", INK, 13), line("M88 74 C112 70 118 88 108 104", GOLD, 6)],
    "agulha": [
        line("M16 108 L92 32", INK, 17), line("M16 108 L92 32", "#eef4fb", 7),
        "<ellipse cx='98' cy='26' rx='17' ry='10' transform='rotate(-45 98 26)' fill='#eef4fb' stroke='%s' stroke-width='7'/>" % INK,
        flat("ellipse cx='98' cy='26' rx='8' ry='3.5' transform='rotate(-45 98 26)'", INK),
        line("M98 26 C120 36 124 60 104 74 C88 84 96 106 116 104", INK, 13), line("M98 26 C120 36 124 60 104 74 C88 84 96 106 116 104", GOLD, 6)],
    "tesoura": [
        line("M46 84 L96 14 M82 84 L32 14", INK, 23), line("M46 84 L96 14 M82 84 L32 14", "#e6eef8", 9),
        flat("circle cx='64' cy='58' r='6'", INK),
        "<circle cx='36' cy='92' r='15' fill='none' stroke='%s' stroke-width='19'/><circle cx='36' cy='92' r='15' fill='none' stroke='%s' stroke-width='8'/>" % (INK, RED),
        "<circle cx='92' cy='92' r='15' fill='none' stroke='%s' stroke-width='19'/><circle cx='92' cy='92' r='15' fill='none' stroke='%s' stroke-width='8'/>" % (INK, RED)],
}


def save(name, size, parts):
    with open(os.path.join(OUT, name + ".svg"), "w", encoding="utf-8", newline="\n") as out:
        out.write("<svg xmlns='http://www.w3.org/2000/svg' width='%d' height='%d' viewBox='0 0 %d %d'>\n%s\n</svg>\n" % (size + size + ("\n".join(parts),)))


def purple_knit():
    """The same stitches as the life of the sock, in the purple of the villain."""
    tile = np.array(Image.open(os.path.join(FABRIC, "vida_trico_azulejo.png")).convert("RGBA")).astype(float)
    light = tile[..., :3].mean(axis=2)
    share = ((light - light.min()) / max(np.ptp(light), 1.0))[..., None]
    tile[..., :3] = np.array([104, 44, 160]) * (1.0 - share) + np.array([186, 104, 246]) * share
    Image.fromarray(tile.round().astype(np.uint8)).save(os.path.join(FABRIC, "chefe_trico_azulejo.png"))


def felt():
    """Fibres of felt as light and shade: a tile laid over any colour."""
    rng = np.random.default_rng(12)
    side = 192
    shade = np.zeros((side, side))
    for _ in range(2600):
        x, y, a = rng.random() * side, rng.random() * side, rng.random() * np.pi
        power, bend = rng.choice([-1.0, 1.0]) * rng.uniform(0.3, 1.0), rng.uniform(-0.12, 0.12)
        for _ in range(rng.integers(5, 14)):
            shade[int(y) % side, int(x) % side] += power
            x, y, a = x + np.cos(a), y + np.sin(a), a + bend
    shade = np.clip(shade / 2.2, -1.0, 1.0)
    out = np.zeros((side, side, 4), np.uint8)
    out[..., :3] = np.where(shade[..., None] > 0.0, 255, 0)
    out[..., 3] = np.abs(shade) * 26
    Image.fromarray(out).save(os.path.join(FABRIC, "feltro_azulejo.png"))


# The doors and the chest between two waves.
BETWEEN = {
    "lua": [shape("path d='M78 10 C40 14 18 40 22 70 C26 100 56 116 84 108 C98 104 108 96 114 84 C84 92 58 76 56 50 C55 34 64 18 78 10 Z'", YELLOW),
            line("M34 62 C36 80 48 94 66 98", "#fff0b0", 6)],
    "etiqueta": [shape("path d='M12 26 L60 14 L116 70 L70 112 L14 58 Z'", TEAL),
                 flat("circle cx='36' cy='38' r='9'", INK), flat("circle cx='36' cy='38' r='5'", CREAM),
                 line("M52 62 L80 88 M66 50 L92 74", CREAM, 8)],
    "presente": [shape("rect x='18' y='52' width='92' height='60' rx='6'", RED), shape("rect x='10' y='34' width='108' height='26' rx='6'", "#ff7480"),
                 flat("rect x='56' y='38' width='16' height='70'", YELLOW),
                 shape("path d='M64 34 C40 34 28 8 46 8 C58 8 62 22 64 34 C66 22 70 8 82 8 C100 8 88 34 64 34 Z'", YELLOW, 7)],
    "bau": [shape("path d='M14 52 C14 18 114 18 114 52 Z'", "#c98a4b"), shape("rect x='12' y='52' width='104' height='58' rx='5'", "#a86a35"),
            flat("path d='M30 27 L42 23 L42 106 L30 106 Z M86 23 L98 27 L98 106 L86 106 Z'", TEAL),
            line("M14 53 L114 53", INK, 8), shape("rect x='50' y='44' width='28' height='30' rx='6'", YELLOW, 7), flat("circle cx='64' cy='60' r='5'", INK)],
}


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for key, parts in TOYS.items():
        save("brinquedo_" + key, (128, 120), parts)
    for key, parts in TRICKS.items():
        save("truque_" + key, (232, 184), parts)
    for key, parts in CHIMES.items():
        save("badalada_" + key, (208, 200), parts)
    save("botao", (64, 64), knob("#f0d3a0", "#fdeccb"))
    save("botao_aceso", (64, 64), knob("#ff8f3c", "#ffb45c"))
    for key, parts in PATCHWORKS.items():
        save("remendado_" + key, (128, 124), parts)
    for key, parts in PARTS.items():
        save("peca_" + key, (128, 120), parts)
    for key, parts in EXTRA.items():
        save(key, (128, 120), parts)
    for key, parts in BETWEEN.items():
        save(key, (128, 120), parts)
    purple_knit()
    felt()
    print("%d icons, 2 tiles" % (len(TOYS) + len(TRICKS) + len(CHIMES) + len(EXTRA) + len(BETWEEN) + 2))
