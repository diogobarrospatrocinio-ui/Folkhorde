#!/usr/bin/env python3
"""Paints the tiles of the forest floor (original art, no downloaded image).

  python3 tools/generate_ground.py

Writes assets/textures/ground/: grass, earth, leaves (alpha = the leaf), stones (alpha = a number
per stone, so that the shader can leave some out) and noise. Every tile repeats without a seam.
Deterministic: same code, same pixels. Needs numpy and Pillow.
"""
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "textures", "ground")
SIZE = 512
BIG = SIZE * 3  # painted larger, then reduced: smooth edges


def value_noise(size, cells, seed):
    """Smooth noise that repeats, 0..1."""
    grid = np.random.default_rng(seed).random((cells, cells))
    at = np.arange(size) * cells / size
    low = at.astype(int)
    t = at - low
    t = t * t * (3.0 - 2.0 * t)
    high = (low + 1) % cells
    a = grid[np.ix_(low, low)] * (1 - t)[None, :] + grid[np.ix_(low, high)] * t[None, :]
    b = grid[np.ix_(high, low)] * (1 - t)[None, :] + grid[np.ix_(high, high)] * t[None, :]
    return a * (1 - t)[:, None] + b * t[:, None]


def fbm(size, cells, seed, octaves=4):
    total = np.zeros((size, size))
    weight = 1.0
    amount = 0.0
    for k in range(octaves):
        total += value_noise(size, cells * 2 ** k, seed + k * 17) * weight
        amount += weight
        weight *= 0.5
    total /= amount
    return (total - total.min()) / (total.max() - total.min())


def tones(noise, colors):
    """Flat patches of colour, like the painted low-poly look of the models."""
    colors = np.array(colors, dtype=float)
    at = np.clip(noise * len(colors), 0, len(colors) - 0.001)
    low = at.astype(int)
    # A short blend between two patches instead of a hard line.
    t = np.clip((at - low - 0.8) / 0.2, 0, 1)[..., None]
    high = np.clip(low + 1, 0, len(colors) - 1)
    return colors[low] * (1 - t) + colors[high] * t


class Canvas:
    """Drawing that wraps around the borders of the tile."""

    def __init__(self, image):
        self.image = image
        self.draw = ImageDraw.Draw(image)

    def polygon(self, points, fill):
        xs = [p[0] for p in points]
        ys = [p[1] for p in points]
        for ox in (-BIG, 0, BIG):
            for oy in (-BIG, 0, BIG):
                if max(xs) + ox < 0 or min(xs) + ox > BIG or max(ys) + oy < 0 or min(ys) + oy > BIG:
                    continue
                self.draw.polygon([(x + ox, y + oy) for x, y in points], fill=fill)


def shade(color, k):
    return tuple(int(max(0, min(255, c * k))) for c in color[:3])


def blob(rng, x, y, r, sides, squash=1.0, turn=0.0):
    points = []
    for n in range(sides):
        a = 2 * math.pi * (n + rng.uniform(-0.25, 0.25)) / sides
        d = r * rng.uniform(0.8, 1.1)
        px, py = math.cos(a) * d, math.sin(a) * d * squash
        points.append((x + px * math.cos(turn) - py * math.sin(turn), y + px * math.sin(turn) + py * math.cos(turn)))
    return points


def leaf_shape(x, y, length, width, turn, kind):
    """0 = pointed oval, 1 = lobed, 2 = long."""
    points = []
    steps = 9
    for side in (1, -1):
        row = []
        for n in range(steps + 1):
            t = n / steps
            w = math.sin(math.pi * t ** 0.8) * width * 0.5
            if kind == 1:
                w *= 0.72 + 0.4 * abs(math.sin(t * math.pi * 2.6))
            row.append(((t - 0.5) * length, w * side))
        points += row if side == 1 else row[::-1]
    c, s = math.cos(turn), math.sin(turn)
    return [(x + px * c - py * s, y + px * s + py * c) for px, py in points]


def grass():
    rng = random.Random(11)
    base = tones(fbm(BIG, 4, 21), [(38, 74, 40), (44, 84, 43), (52, 95, 46), (47, 88, 49)])
    image = Image.fromarray(base.astype(np.uint8), "RGB")
    canvas = Canvas(image)
    # Clover and moss in small round patches.
    for _ in range(60):
        x, y = rng.uniform(0, BIG), rng.uniform(0, BIG)
        color = rng.choice([(58, 104, 52), (36, 72, 44), (63, 108, 48)])
        for _ in range(rng.randint(5, 11)):
            canvas.polygon(blob(rng, x + rng.gauss(0, 26), y + rng.gauss(0, 26), rng.uniform(5, 10), 7), color)
    # Tufts: blades that open from one point.
    for _ in range(520):
        x, y = rng.uniform(0, BIG), rng.uniform(0, BIG)
        light = rng.random()
        color = shade((84, 132, 58) if light > 0.62 else ((66, 114, 54) if light > 0.3 else (30, 62, 36)), rng.uniform(0.9, 1.08))
        turn = rng.uniform(0, 2 * math.pi)
        for n in range(rng.randint(3, 6)):
            a = turn + rng.uniform(-0.9, 0.9)
            length = rng.uniform(20, 46)
            w = rng.uniform(2.6, 4.6)
            tip = (x + math.cos(a) * length, y + math.sin(a) * length)
            canvas.polygon([(x - math.sin(a) * w, y + math.cos(a) * w), tip, (x + math.sin(a) * w, y - math.cos(a) * w)], color)
    return image.resize((SIZE, SIZE), Image.LANCZOS)


def earth():
    rng = random.Random(12)
    base = tones(fbm(BIG, 5, 31), [(88, 64, 43), (98, 72, 48), (108, 80, 53), (95, 69, 46)])
    image = Image.fromarray(base.astype(np.uint8), "RGB")
    canvas = Canvas(image)
    for _ in range(90):
        x, y = rng.uniform(0, BIG), rng.uniform(0, BIG)
        canvas.polygon(blob(rng, x, y, rng.uniform(14, 44), 9, rng.uniform(0.35, 0.7), rng.uniform(0, 3.1)), rng.choice([(80, 57, 39), (113, 85, 57), (103, 76, 50)]))
    # Pebbles: a dark foot and a light top.
    for _ in range(150):
        x, y, r = rng.uniform(0, BIG), rng.uniform(0, BIG), rng.uniform(4, 13)
        turn = rng.uniform(0, 3.1)
        grey = rng.choice([(122, 116, 106), (136, 128, 114), (108, 102, 96)])
        canvas.polygon(blob(rng, x + r * 0.2, y + r * 0.3, r * 1.12, 8, 0.8, turn), (66, 48, 34))
        canvas.polygon(blob(rng, x, y, r, 8, 0.8, turn), grey)
        canvas.polygon(blob(rng, x - r * 0.2, y - r * 0.25, r * 0.5, 6, 0.8, turn), shade(grey, 1.16))
    # Twigs.
    for _ in range(26):
        x, y, a = rng.uniform(0, BIG), rng.uniform(0, BIG), rng.uniform(0, 6.3)
        length, w = rng.uniform(40, 90), rng.uniform(2, 3.4)
        tip = (x + math.cos(a) * length, y + math.sin(a) * length)
        canvas.polygon([(x - math.sin(a) * w, y + math.cos(a) * w), tip, (x + math.sin(a) * w, y - math.cos(a) * w)], (64, 45, 32))
    return image.resize((SIZE, SIZE), Image.LANCZOS)


def leaves():
    rng = random.Random(13)
    # The empty part has the colour of a leaf too, so that the smooth border is not dark.
    image = Image.new("RGBA", (BIG, BIG), (122, 86, 42, 0))
    canvas = Canvas(image)
    colors = [(164, 112, 46), (143, 84, 38), (120, 62, 34), (178, 134, 58), (104, 98, 42), (132, 112, 50)]
    for _ in range(230):
        x, y, turn = rng.uniform(0, BIG), rng.uniform(0, BIG), rng.uniform(0, 6.3)
        length = rng.uniform(36, 74)
        width = length * rng.uniform(0.32, 0.55)
        kind = rng.choice([0, 0, 1, 2])
        if kind == 2:
            length *= 1.35
            width *= 0.5
        color = shade(rng.choice(colors), rng.uniform(0.85, 1.12))
        canvas.polygon(leaf_shape(x + 4, y + 6, length, width, turn, kind), (34, 38, 26, 255))
        canvas.polygon(leaf_shape(x, y, length, width, turn, kind), color + (255,))
        # The vein.
        c, s = math.cos(turn), math.sin(turn)
        half = length * 0.44
        canvas.polygon([(x - c * half - s * 1.6, y - s * half + c * 1.6), (x + c * half, y + s * half), (x - c * half + s * 1.6, y - s * half - c * 1.6)], shade(color, 0.72) + (255,))
    return image.resize((SIZE, SIZE), Image.LANCZOS)


def stones():
    """Old paving: rounded slabs with moss in the joints. Alpha = one number per slab."""
    rng = np.random.default_rng(14)
    size = SIZE * 2
    cells = 6
    points = []
    for gy in range(cells):
        for gx in range(cells):
            jitter = rng.uniform(-0.27, 0.27, 2)
            points.append(((gx + 0.5 + jitter[0] + 0.5 * (gy % 2)) / cells * size, (gy + 0.5 + jitter[1]) / cells * size))
    ys, xs = np.mgrid[0:size, 0:size].astype(float)
    wobble = (fbm(size, 8, 41, 3) - 0.5) * 26
    best = np.full((size, size), 1e9)
    second = np.full((size, size), 1e9)
    owner = np.zeros((size, size), dtype=int)
    for n, (px, py) in enumerate(points):
        dx = np.abs(xs + wobble - px % size)
        dy = np.abs(ys + wobble.T - py % size)
        d = np.hypot(np.minimum(dx, size - dx), np.minimum(dy, size - dy))
        closer = d < best
        second = np.where(closer, best, np.minimum(second, d))
        owner = np.where(closer, n, owner)
        best = np.where(closer, d, best)
    edge = second - best
    tone = rng.uniform(0.86, 1.1, len(points))
    warm = rng.uniform(-6, 6, len(points))
    face = np.array([118.0, 122.0, 116.0])
    color = face[None, None, :] * tone[owner][..., None]
    color[..., 0] += warm[owner]
    # Worn patches on the face of the slab, a light rim and a dark joint.
    worn = fbm(size, 9, 43)
    color *= (0.9 + 0.2 * np.round(worn * 4) / 4)[..., None]
    rim = np.clip(1 - np.abs(edge - 26) / 9, 0, 1)
    color *= (1 + 0.12 * rim)[..., None]
    moss = np.array([58.0, 92.0, 46.0]) * (0.85 + 0.3 * fbm(size, 16, 44))[..., None]
    joint = np.clip((edge - 12 - 10 * (fbm(size, 12, 45) - 0.4)) / 6, 0, 1)
    growth = np.clip((fbm(size, 5, 46) - 0.63) / 0.05, 0, 1)
    cover = np.clip(1 - joint + growth * 0.9, 0, 1)[..., None]
    color = color * (1 - cover) + moss * cover
    value = np.linspace(0.02, 0.98, len(points))
    np.random.default_rng(15).shuffle(value)
    alpha = value[owner] * 255
    rgb = Image.fromarray(np.clip(color, 0, 255).astype(np.uint8), "RGB").resize((SIZE, SIZE), Image.LANCZOS)
    number = Image.fromarray(alpha.astype(np.uint8), "L").resize((SIZE, SIZE), Image.NEAREST)
    rgb.putalpha(number)
    return rgb


def noise():
    """r = large patches, g = small ones, b = the light on the water."""
    size = 256
    large = fbm(size, 3, 51, 4)
    small = fbm(size, 12, 52, 3)
    lines = 1 - np.abs(value_noise(size, 7, 53) * 0.6 + value_noise(size, 14, 54) * 0.4 - 0.5) * 2
    lines = (lines - lines.min()) / (lines.max() - lines.min())
    return Image.fromarray((np.stack([large, small, lines ** 3], axis=-1) * 255).astype(np.uint8), "RGB")


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, paint in {"grass": grass, "earth": earth, "leaves": leaves, "stones": stones, "noise": noise}.items():
        path = os.path.join(OUT, name + ".png")
        paint().save(path, optimize=True)
        print("%-8s %d KB" % (name, os.path.getsize(path) // 1024))


if __name__ == "__main__":
    main()
