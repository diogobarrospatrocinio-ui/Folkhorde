#!/usr/bin/env python3
"""Draws what the fabric kit of the HUD (assets/ui/fabric, art approved by Diogo) does not have:
the other toys, the pictures of 7 Truques and 8 Badaladas, the scissors and the button of the sliders (assets/ui/hud_icons/*.svg), in the style of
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


def knob(rim, face):
    """The sewing button that slides along the tape in the options."""
    return [shape("circle cx='32' cy='32' r='27'", rim, 6), flat("circle cx='32' cy='30' r='20'", face)] + [
        flat("circle cx='%s' cy='%s' r='3.6'" % (32 + x, 30 + y), INK) for x in (-6, 6) for y in (-6, 6)]


EXTRA = {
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
    for key, parts in EXTRA.items():
        save(key, (128, 120), parts)
    purple_knit()
    felt()
    print("%d icons, 2 tiles" % (len(TOYS) + len(TRICKS) + len(CHIMES) + len(EXTRA) + 2))
