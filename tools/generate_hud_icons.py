#!/usr/bin/env python3
"""Draws what the fabric kit of the HUD (assets/ui/fabric, art approved by Diogo) does not have:
the other toys, the other tricks and the scissors (assets/ui/hud_icons/*.svg), in the style of
icone_sapo.png and truque_icone_chule.png: dark outline, flat colours, readable at 30 px. Also
the purple knitting of the bosses and the felt of the menus. Own art, CC0. Deterministic.

    python3 tools/generate_hud_icons.py     (needs numpy and Pillow)
"""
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

TRICKS = {
    # Whistle of the general.
    "chamado": [
        shape("path d='M24 58 L128 58 L128 88 L110 92 C112 128 92 152 64 152 C36 152 16 132 16 104 C16 84 18 70 24 58 Z'", YELLOW, 9),
        shape("circle cx='64' cy='104' r='24'", "#c98a1f", 8), flat("circle cx='70' cy='110' r='10'", CREAM),
        shape("rect x='86' y='44' width='20' height='16' rx='4'", RED, 8),
        line("M150 50 C164 62 164 84 150 96", CREAM, 9), line("M174 34 C198 58 198 88 174 112", CREAM, 9)],
    # A patch sewn over the hole.
    "remendo": [
        shape("path d='M40 34 L160 22 L174 138 L52 152 Z'", RED, 9),
        flat("path d='M44 60 L163 48 L165 70 L47 82 Z M49 106 L168 94 L170 116 L51 128 Z'", "#ff7d7a"),
        line("M58 50 L74 48 M92 46 L108 44 M126 42 L142 40 M66 134 L82 132 M100 130 L116 128 M134 126 L150 124 M56 72 L58 86 M62 102 L63 114 M155 60 L157 74 M159 92 L161 106", CREAM, 7),
        line("M84 66 L132 110 M130 64 L86 112", INK, 15), line("M84 66 L132 110 M130 64 L86 112", CREAM, 7),
        line("M150 154 L212 60", INK, 16), line("M150 154 L212 60", "#dfe8f4", 7)],
    # A sock that rolls: the arrow of the tumble around a ball of wool.
    "cambalhota": [
        line("M46 126 C14 82 50 24 110 24 C152 24 184 50 188 88", INK, 32), line("M46 126 C14 82 50 24 110 24 C152 24 184 50 188 88", YELLOW, 15),
        shape("path d='M158 86 L216 86 L188 124 Z'", YELLOW, 9),
        shape("circle cx='112' cy='106' r='48'", "#7fe0d0", 9),
        line("M76 82 C98 96 112 120 112 150 M94 66 C122 82 140 108 142 138 M70 118 C98 108 130 92 146 74", "#2c9a90", 7)],
}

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
    for key, parts in EXTRA.items():
        save(key, (128, 120), parts)
    purple_knit()
    felt()
    print("%d icons, 2 tiles" % (len(TOYS) + len(TRICKS) + len(EXTRA)))
