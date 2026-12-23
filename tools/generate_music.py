#!/usr/bin/env python3
"""Composes and renders the whole soundtrack of Folkhorde into assets/audio/music/.

Original music written for the game: nothing here quotes or samples anything. CC0, like the
sounds. Rhythms from the Northeast of Brazil (maracatu, baião, ijexá) in D minor/dorian.

The run has four layers of exactly the same length, played together (AudioConfig):
  run_1_base        alfaias, berimbau and a dark drone
  run_2_percussion  caixa, gonguê, abê and answers of the high drums
  run_3_melody      pífano (bamboo flute), marimba and rabeca
  run_4_festive     choir, brass, agogô, triangle, claps and surdo
Other tracks: menu, boss, cuca (loops); boss_entrance, victory, defeat (stingers).

Run from the project root: python3 tools/generate_music.py [name ...]
Needs numpy and ffmpeg. Deterministic.
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import audio_kit as kit  # noqa: E402
from audio_kit import RATE, Track, note  # noqa: E402

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "music")
## Samples of a sixteenth note: 104 beats per minute.
STEP = 6360
BAR = STEP * 16
BARS = 24
## Small Brazilian swing: where each sixteenth of a beat really falls (part of a step).
SWING = (0.0, 0.05, -0.02, -0.09)


class Score:
    """Places instruments on the grid of a loop."""

    def __init__(self, bars, step=STEP, seed=1, loop=True, tail=0.0):
        self.step = step
        self.rng = np.random.default_rng(seed)
        self.track = Track(bars * 16 * step + int(tail * RATE), loop)
        self.cache = {}

    def at(self, bar, position):
        """Sample of a position in sixteenths (from 0) of a bar (from 0)."""
        whole = int(position)
        swing = SWING[whole % 4] if position == whole else 0.0
        return (bar * 16 + position + swing) * self.step

    def variants(self, key, make, count=4):
        """A few takes of the same hit, so repeated notes are never identical."""
        if key not in self.cache:
            self.cache[key] = [make() for _ in range(count)]
        takes = self.cache[key]
        return takes[self.rng.integers(len(takes))]

    def hit(self, sound, bar, position, gain=1.0, pan=0.0, loose=0.004):
        shift = self.rng.uniform(-loose, loose) * RATE
        self.track.add(sound, max(self.at(bar, position) + shift, 0.0) if not self.track.loop else self.at(bar, position) + shift,
                       gain * self.rng.uniform(0.92, 1.05), pan)

    def pattern(self, text, bar, levels, play):
        """[text] has one character per sixteenth; play(position, level) for each one in levels."""
        for position, char in enumerate(text.replace(" ", "")):
            if char in levels:
                play(bar, position, levels[char])


## Chord of every bar of the run (root first).
CHORDS = {
    "Dm": ("D", "F", "A"), "C": ("C", "E", "G"), "Bb": ("Bb", "D", "F"), "Gm": ("G", "Bb", "D"),
    "A": ("A", "C#", "E"), "F": ("F", "A", "C"), "G": ("G", "B", "D"), "Eb": ("Eb", "G", "Bb"),
}
RUN_CHORDS = ("Dm Dm C Dm  Dm G Bb A  Dm Dm C Dm  Dm G C Dm  Gm Gm Dm Dm  Bb C Dm A").split()


def voicing(name, octaves):
    return [note(p + str(o)) for p, o in zip(CHORDS[name], octaves)]


# --- The run: four layers ---

def run_base():
    s = Score(BARS, seed=11)
    r = s.rng

    def drum(freq, gain, pan):
        return lambda bar, pos, lv: s.hit(s.variants(("alfaia", freq, lv), lambda: kit.alfaia(r, freq, lv)), bar, pos, gain, pan)

    low, mid, high = drum(note("D2"), 0.95, 0.0), drum(note("A2"), 0.62, -0.3), drum(note("D3"), 0.5, 0.32)
    lv = {"X": 1.0, "x": 0.72, "o": 0.42}
    #          1 e & a  2 e & a  3 e & a  4 e & a
    low_a = "X...  ..x.  ..X.  ..x."
    low_b = "X..x  ..X.  ..x.  x..."
    mid_a = "...x  ....  .x..  x..."
    mid_b = "....  .x..  ...x  ..x."
    high_a = "....  x...  ....  ..xo"
    high_b = "..o.  ....  x..x  ...."
    for bar in range(BARS):
        odd = bar % 2 == 1
        s.pattern(low_b if odd else low_a, bar, lv, low)
        s.pattern(mid_b if odd else mid_a, bar, lv, mid)
        s.pattern(high_b if odd else high_a, bar, lv, high)
        if bar % 8 == 7:
            # The drums roll into the next part.
            s.pattern(".... .... oo.o xoxx", bar, lv, mid)
            s.pattern(".... .... .... ..xx", bar, lv, low)
        elif bar % 4 == 3:
            s.pattern(".... .... .... oxox", bar, lv, high)
    # Berimbau: "tch tch dong, ding", one call every two bars.
    for bar in range(BARS):
        phrase = "cc.L ..H.  .L.. H..." if bar % 2 == 0 else "cc.L ..H.  H.L. ...."
        if bar >= 16:
            phrase = "cc.H ..L.  .... cc.L"
        for pos, char in enumerate(phrase.replace(" ", "")):
            if char == "c":
                s.hit(s.variants("tch", lambda: kit.berimbau(r, note("Eb3"), 0.5, 0.3, True)), bar, pos, 0.42, 0.22)
            elif char == "L":
                s.hit(s.variants("dong", lambda: kit.berimbau(r, note("D3"), 1.0, 1.1)), bar, pos, 0.62, 0.22)
            elif char == "H":
                s.hit(s.variants("ding", lambda: kit.berimbau(r, note("E3"), 0.9, 0.9)), bar, pos, 0.54, 0.22)
    # Soft ganzá that breathes with the beat.
    for bar in range(BARS):
        s.pattern("x.o.x.o.x.o.x.oo", bar, {"x": 0.7, "o": 0.45},
                  lambda b, p, l: s.hit(s.variants(("ganza", l), lambda: kit.shaker(r, l, 5200.0)), b, p, 0.42, -0.4))
    seconds = s.track.samples / RATE
    drone = kit.pad([note("D2"), note("A2"), note("D3")], seconds, 6, 0.85, 640.0)
    s.track.add(drone[: s.track.samples], 0, 0.5, -0.15)
    s.track.reverb(np.random.default_rng(5), 1.7, 0.2)
    return s.track


def run_percussion():
    s = Score(BARS, seed=23)
    r = s.rng
    caixa_a = "X.ox ooxo  XoxO ooxo"
    caixa_b = "XoXo oxoo  xoXo oxox"
    fill = "XoXo XoXo  xxxx XXXX"
    lv = {"X": 1.0, "O": 0.75, "x": 0.6, "o": 0.26}
    for bar in range(BARS):
        text = fill if bar % 8 == 7 else (caixa_b if bar % 2 else caixa_a)
        s.pattern(text, bar, lv, lambda b, p, l: s.hit(s.variants(("caixa", l), lambda: kit.caixa(r, l), 5), b, p, 0.42, 0.12, 0.003))
        # Gonguê: the bell that holds the maracatu together.
        s.pattern("L..H ..H.  L.H. .HH." if bar % 2 == 0 else "L..H ..H.  L.HH ..H.", bar, {"L": 1.0, "H": 0.8},
                  lambda b, p, l: s.hit(s.variants(("gongue", l), lambda: kit.bell(note("A4") if l == 1.0 else note("D5"), l, 0.16)), b, p, 0.24, -0.5))
        s.pattern("o.xo o.xo  o.xo o.xo", bar, {"x": 0.95, "o": 0.42},
                  lambda b, p, l: s.hit(s.variants(("abe", l), lambda: kit.shaker(r, l, 7600.0)), b, p, 0.3, 0.55))
        # Answers of the high drums.
        if bar % 4 == 1:
            s.pattern(".... .... .... x.xx", bar, {"x": 0.7}, lambda b, p, l: s.hit(s.variants("rep", lambda: kit.alfaia(r, note("G3"), l, 0.4)), b, p, 0.42, 0.4))
        if bar % 4 == 3:
            s.pattern(".... ..x. xx.x ....", bar, {"x": 0.7}, lambda b, p, l: s.hit(s.variants("rep2", lambda: kit.alfaia(r, note("F3"), l, 0.4)), b, p, 0.42, -0.35))
    s.track.reverb(np.random.default_rng(6), 1.1, 0.14, 300.0, 5200.0)
    return s.track


## The tune of the run: (bar, sixteenth, note, length in sixteenths).
MELODY = (
    # A: the call.
    (0, 0, "D5", 3), (0, 3, "F5", 3), (0, 6, "A5", 5), (0, 12, "G5", 2), (0, 14, "F5", 2),
    (1, 0, "E5", 3), (1, 3, "F5", 3), (1, 6, "D5", 7),
    (2, 0, "C5", 3), (2, 3, "E5", 3), (2, 6, "G5", 5), (2, 12, "F5", 2), (2, 14, "E5", 2),
    (3, 0, "D5", 9),
    (4, 0, "A5", 2), (4, 3, "A5", 2), (4, 6, "C6", 4), (4, 10, "B5", 2), (4, 12, "A5", 4),
    (5, 0, "G5", 3), (5, 3, "A5", 3), (5, 6, "B5", 2), (5, 8, "G5", 6),
    (6, 0, "F5", 3), (6, 3, "D5", 3), (6, 6, "F5", 4), (6, 10, "G5", 2), (6, 12, "F5", 4),
    (7, 0, "E5", 6), (7, 6, "C#5", 6),
    # A': the same call, closing in the dark.
    (8, 0, "D5", 3), (8, 3, "F5", 3), (8, 6, "A5", 5), (8, 12, "G5", 2), (8, 14, "F5", 2),
    (9, 0, "E5", 3), (9, 3, "F5", 3), (9, 6, "D5", 7),
    (10, 0, "C5", 3), (10, 3, "E5", 3), (10, 6, "G5", 5), (10, 12, "F5", 2), (10, 14, "E5", 2),
    (11, 0, "D5", 9),
    (12, 0, "A5", 2), (12, 3, "C6", 2), (12, 6, "D6", 5), (12, 12, "C6", 2), (12, 14, "A5", 2),
    (13, 0, "B5", 3), (13, 3, "G5", 3), (13, 6, "B5", 2), (13, 8, "A5", 6),
    (14, 0, "G5", 3), (14, 3, "E5", 3), (14, 6, "G5", 4), (14, 10, "F5", 2), (14, 12, "E5", 4),
    (15, 0, "D5", 10),
    # B: long notes over the forest.
    (16, 0, "Bb5", 8), (16, 8, "A5", 4), (16, 12, "G5", 4),
    (17, 0, "D5", 3), (17, 3, "G5", 10),
    (18, 0, "A5", 8), (18, 8, "G5", 4), (18, 12, "F5", 4),
    (19, 0, "D5", 12),
    (20, 0, "D5", 3), (20, 3, "F5", 3), (20, 6, "Bb5", 6), (20, 12, "A5", 4),
    (21, 0, "G5", 3), (21, 3, "E5", 3), (21, 6, "G5", 5), (21, 12, "C6", 4),
    (22, 0, "A5", 3), (22, 3, "F5", 3), (22, 6, "D5", 8),
    (23, 4, "E5", 3), (23, 7, "F5", 3), (23, 10, "E5", 2), (23, 12, "C#5", 3),
)


def third_below(name):
    """The note two steps down in D dorian (second voice)."""
    scale = ["C", "D", "E", "F", "G", "A", "B"]
    letter, octave = name[0], int(name[-1])
    k = scale.index(letter) - 2
    return scale[k % 7] + str(octave + (k // 7))


def run_melody():
    s = Score(BARS, seed=37)
    r = s.rng
    length = STEP / RATE
    previous = 0.0
    for bar, pos, name, steps in MELODY:
        freq = note(name)
        slide = previous if previous and abs(np.log2(freq / previous)) < 0.26 and steps < 6 else 0.0
        s.hit(kit.flute(r, freq, steps * length * 0.94, 0.9, slide), bar, pos, 0.36, -0.12, 0.006)
        previous = freq
        if 8 <= bar < 16 and "#" not in name and "b" not in name:
            s.hit(kit.flute(r, note(third_below(name)), steps * length * 0.92, 0.75), bar, pos, 0.2, 0.3, 0.01)
        if bar >= 16:
            s.hit(kit.rabeca(r, freq * 0.5, steps * length * 0.96, 0.8), bar, pos, 0.24, 0.35, 0.01)
    # Marimba: a rolling figure that follows the chords.
    figure = (0, 2, 1, 2, 3, 2, 1, 2)
    for bar in range(BARS):
        tones = voicing(RUN_CHORDS[bar], (3, 4 if RUN_CHORDS[bar] not in ("A",) else 4, 4))
        tones = sorted(tones) + [2.0 * sorted(tones)[0]]
        for k in range(16):
            if k % 16 in (1, 5, 9, 13):
                continue
            freq = tones[figure[(k // 2 + (k % 2) * 3) % 8]]
            level = 0.9 if k % 4 == 0 else 0.55
            s.hit(s.variants(("mar", round(freq, 1), level), lambda: kit.marimba(freq, level), 1), bar, k, 0.2, 0.42 if k % 2 else -0.42)
    # Low plucked string on the roots.
    for bar in range(BARS):
        root = note(CHORDS[RUN_CHORDS[bar]][0] + ("2" if CHORDS[RUN_CHORDS[bar]][0] not in ("A", "Bb", "G") else "1"))
        for pos, gain, factor in ((0, 1.0, 1.0), (6, 0.7, 1.0), (10, 0.8, 1.5), (12, 0.6, 1.0)):
            s.hit(s.variants(("bass", round(root * factor, 1)), lambda: kit.band(kit.pluck(r, root * factor, 0.9, 0.25, 0.994), 30.0, 900.0)), bar, pos, 0.44 * gain, 0.0)
    s.track.reverb(np.random.default_rng(7), 2.0, 0.26, 260.0, 4800.0)
    return s.track


def run_festive():
    s = Score(BARS, seed=41)
    r = s.rng
    length = STEP / RATE
    for bar in range(BARS):
        chord = RUN_CHORDS[bar]
        # Agogô of the ijexá.
        s.pattern("H.H. L.LL  .H.H L.L." if bar % 2 == 0 else "H.H. L.LL  .H.L .LH.", bar, {"H": 1.0, "L": 0.85},
                  lambda b, p, l: s.hit(s.variants(("agogo", l), lambda: kit.bell(note("D6") if l == 1.0 else note("A5"), l, 0.13, 0.45)), b, p, 0.15, 0.6))
        # Triangle of the baião: closed, closed, open.
        for pos in range(0, 16):
            open_hit = pos % 4 == 2
            if pos % 4 == 3:
                continue
            s.hit(s.variants(("tri", open_hit), lambda: kit.triangle(r, 1.0 if open_hit else 0.6, open_hit)), bar, pos, 0.2, -0.62)
        # Surdo and claps push the party.
        for pos, gain in ((4, 0.75), (12, 1.0), (14, 0.5)):
            s.hit(s.variants(("surdo", gain), lambda: kit.surdo(r, note("G1") * 1.12, gain)), bar, pos, 0.34, 0.0)
        for pos in (4, 7, 12):
            s.hit(s.variants("clap", lambda: kit.clap(r), 6), bar, pos, 0.24, 0.25 if pos == 7 else -0.2, 0.006)
        # Brass stabs on the off-beat.
        for pos, steps, power in ((0, 2.0, 0.9), (3, 1.4, 0.75), (10, 1.4, 0.7)) if bar % 4 != 3 else ((0, 2.0, 0.9), (6, 1.4, 0.8), (8, 1.4, 0.85), (12, 3.4, 1.0)):
            for k, freq in enumerate(voicing(chord, (3, 3, 3))):
                s.hit(s.variants(("br", round(freq, 1), steps, power), lambda: kit.brass(r, freq, steps * length, power), 2), bar, pos, 0.16, (-0.35, 0.0, 0.35)[k], 0.004)
    # The choir answers the flute: "ô-ô-ô".
    answers = {
        1: ((10, 2, "A"), (12, 2, "C"), (14, 2, "D")), 3: ((6, 3, "D"), (9, 3, "C"), (12, 4, "A")),
        5: ((10, 2, "B"), (12, 2, "A"), (14, 2, "G")), 7: ((4, 4, "E"), (8, 4, "C#"), (12, 4, "A")),
    }
    octave = {"A": 3, "B": 3, "C": 4, "C#": 4, "D": 4, "E": 4, "G": 3}
    for start in (0, 8):
        for bar, line in answers.items():
            if start + bar == 15:
                # This time the tune rests on D minor.
                line = ((4, 4, "C"), (8, 4, "A"), (12, 4, "D"))
            for pos, steps, name in line:
                freq = note(name + str(octave[name]))
                for part, gain, pan in ((1.0, 0.6, -0.3), (2.0, 0.34, 0.3)):
                    s.hit(kit.choir(r, freq * part, steps * length * 0.92, 1.0, "o", 5, 0.04, 0.16), start + bar, pos, gain, pan, 0.006)
    for bar in range(16, 24):
        # Held "ah" chords under the long notes of part B.
        for k, freq in enumerate(voicing(RUN_CHORDS[bar], (3, 4, 4) if RUN_CHORDS[bar] not in ("A", "Bb", "Gm") else (3, 4, 4))):
            s.hit(kit.choir(r, freq, 13.5 * length, 1.0, "a", 4, 0.16, 0.35), bar, 0, 0.28, (-0.45, 0.45, 0.0)[k], 0.01)
    s.track.reverb(np.random.default_rng(8), 1.8, 0.24, 260.0, 5200.0)
    return s.track


# --- Other loops ---

def crickets(s, amount, seed):
    """Night of the forest: crickets and a frog, far away."""
    r = np.random.default_rng(seed)
    seconds = s.track.samples / RATE
    for freq, pan, rate, gain in ((4350.0, -0.8, 0.82, 0.5), (4720.0, 0.75, 1.13, 0.4), (3980.0, 0.3, 1.71, 0.25)):
        count = int(seconds / rate)
        for k in range(count):
            t = kit.axis(0.34)
            chirp = np.sin(kit.TAU * freq * t) * np.maximum(np.sin(kit.TAU * 27.0 * t), 0.0) ** 2 * kit.gate(t, 0.06, 0.22, 0.1)
            s.track.add(chirp, (k * seconds / count + r.uniform(-0.05, 0.05)) * RATE, gain * amount * r.uniform(0.6, 1.0), pan)
    for k in range(int(seconds / 5.7)):
        t = kit.axis(0.22)
        croak = kit.tone(170.0 + 60.0 * np.exp(-t * 14.0), t) * (0.5 + 0.5 * np.sin(kit.TAU * 46.0 * t)) * kit.envelope(t, 0.02, 0.07)
        at = (k * 5.7 + r.uniform(0.0, 2.0)) * RATE
        for again in range(r.integers(1, 3)):
            s.track.add(kit.band(croak, 150.0, 1400.0), at + again * 0.3 * RATE, 0.9 * amount, -0.5)


def menu():
    """Title: the forest at night. Berimbau, marimba and a lonely flute, slow."""
    step = 8700  # 76 beats per minute
    s = Score(16, step, seed=53)
    r = s.rng
    length = step / RATE
    chords = "Dm Dm Bb C  Dm Dm Gm A  Bb F Gm Dm  Bb C Dm Dm".split()
    for bar in range(16):
        tones = sorted(voicing(chords[bar], (3, 4, 4)))
        order = (0, 1, 2, 1, 0, 2, 1, 2)
        for k in range(8):
            freq = tones[order[k]] * (2.0 if k == 5 else 1.0)
            s.hit(s.variants(("m", round(freq, 1), k == 0), lambda: kit.marimba(freq, 0.9 if k == 0 else 0.6, 1.6), 1), bar, k * 2, 0.3, 0.4 if k % 2 else -0.4, 0.008)
        root = note(CHORDS[chords[bar]][0] + ("2" if CHORDS[chords[bar]][0] in ("D", "C", "F") else "1"))
        s.hit(kit.alfaia(r, note("D2"), 0.55, 1.1), bar, 0, 0.42, 0.0)
        if bar % 2 == 1:
            s.hit(kit.alfaia(r, note("A2"), 0.4, 0.8), bar, 10, 0.3, -0.25)
        s.hit(kit.band(kit.pluck(r, root, 2.4, 0.2, 0.997), 30.0, 700.0), bar, 0, 0.4)
        for pos, name in ((3, "D3"), (6, "E3"), (11, "D3")) if bar % 2 == 0 else ((3, "D3"), (8, "E3")):
            s.hit(kit.berimbau(r, note(name), 0.8, 1.3), bar, pos, 0.17, 0.5)
        s.pattern("x...o...x...o.o.", bar, {"x": 0.6, "o": 0.35}, lambda b, p, l: s.hit(kit.shaker(r, l, 5000.0), b, p, 0.16, -0.5))
        for k, freq in enumerate(voicing(chords[bar], (3, 3, 4))):
            s.hit(kit.choir(r, freq, 14.5 * length, 0.8, "u", 3, 0.5, 0.7), bar, 0, 0.13, (-0.5, 0.0, 0.5)[k])
    tune = (
        (2, 0, "D5", 4), (2, 4, "F5", 4), (2, 8, "A5", 7), (3, 0, "G5", 4), (3, 4, "E5", 10),
        (4, 0, "F5", 4), (4, 4, "E5", 4), (4, 8, "D5", 8), (5, 4, "A4", 4), (5, 8, "C5", 4), (5, 12, "D5", 4),
        (6, 0, "Bb4", 6), (6, 6, "D5", 4), (6, 10, "G5", 6), (7, 0, "E5", 8), (7, 8, "C#5", 6),
        (10, 0, "D5", 4), (10, 4, "G5", 4), (10, 8, "Bb5", 7), (11, 0, "A5", 6), (11, 6, "F5", 9),
        (12, 0, "D5", 4), (12, 4, "F5", 4), (12, 8, "Bb5", 4), (12, 12, "A5", 4), (13, 0, "G5", 6), (13, 6, "E5", 8),
        (14, 0, "D5", 14),
    )
    for bar, pos, name, steps in tune:
        s.hit(kit.flute(r, note(name), steps * length * 0.95, 0.8), bar, pos, 0.3, 0.1, 0.012)
    crickets(s, 0.05, 71)
    s.track.reverb(np.random.default_rng(9), 2.8, 0.36, 200.0, 4200.0)
    return s.track


def boss():
    """Lobisomem and Boitatá: every drum together, low brass and the growl of the cuíca."""
    step = 5700  # 116 beats per minute
    s = Score(16, step, seed=61)
    r = s.rng
    length = step / RATE
    roots = "D D Eb D  D D F Eb  D D Eb D  Bb C Eb D".split()
    lv = {"X": 1.0, "x": 0.75, "o": 0.4}
    for bar in range(16):
        fill = bar % 4 == 3
        s.pattern("X..X ..X.  X..X x.xx" if fill else "X..X ..X.  ..X. X...", bar, lv, lambda b, p, l: s.hit(s.variants(("a1", l), lambda: kit.alfaia(r, note("D2"), l)), b, p, 0.8, 0.0, 0.003))
        s.pattern("x..x ..x.  oxox xxxx" if fill else "x..x ..x.  .ox. x.oo", bar, lv, lambda b, p, l: s.hit(s.variants(("a2", l), lambda: kit.alfaia(r, note("A2"), l, 0.6)), b, p, 0.46, 0.35))
        s.pattern("XoxX oxXo  xoXo Xoxo", bar, {"X": 0.9, "x": 0.55, "o": 0.25}, lambda b, p, l: s.hit(s.variants(("c", l), lambda: kit.caixa(r, l), 5), b, p, 0.32, -0.15, 0.003))
        s.pattern("L.HH .H.H  L.H. HH.H", bar, {"L": 1.0, "H": 0.8}, lambda b, p, l: s.hit(s.variants(("g", l), lambda: kit.bell(note("A4") if l == 1.0 else note("Eb5"), l, 0.13)), b, p, 0.24, -0.55))
        root = roots[bar]
        for pos, steps, up in ((0, 2.4, 1.0), (3, 2.0, 1.0), (6, 1.6, 1.0), (10, 3.0, 1.0594 if not fill else 1.5)):
            for octave, gain in ((2, 0.24), (3, 0.17)):
                freq = note(root + (str(octave) if root != "Bb" else str(octave - 1))) * up
                s.hit(s.variants(("br", round(freq, 1), steps), lambda: kit.brass(r, freq, steps * length, 0.95), 2), bar, pos, gain, -0.2 if octave == 2 else 0.25)
        if bar % 2 == 1:
            s.hit(s.variants("cu1", lambda: kit.cuica(230.0, 420.0, 0.2)), bar, 11, 0.16, 0.6)
            s.hit(s.variants("cu2", lambda: kit.cuica(420.0, 210.0, 0.3)), bar, 13, 0.16, 0.6)
    chant = ((8, 0, "D4", 6), (8, 6, "Eb4", 6), (9, 0, "D4", 12), (10, 0, "G4", 6), (10, 6, "F4", 6), (11, 0, "D4", 12),
             (12, 0, "F4", 6), (12, 6, "D4", 6), (13, 0, "E4", 6), (13, 6, "G4", 8), (14, 0, "Bb4", 6), (14, 6, "G4", 6), (15, 0, "D4", 12))
    for bar, pos, name, steps in chant:
        for part, gain, pan in ((0.5, 0.46, -0.25), (1.0, 0.44, 0.25)):
            s.hit(kit.choir(r, note(name) * part, steps * length * 0.94, 1.0, "o", 5, 0.05, 0.16), bar, pos, gain, pan)
    drone = kit.pad([note("D2"), note("Eb3"), note("A2")], s.track.samples / RATE, 4, 0.8, 380.0)
    s.track.add(drone[: s.track.samples], 0, 0.32)
    s.track.reverb(np.random.default_rng(10), 1.5, 0.2)
    return s.track


def cuca():
    """The Cuca: a wicked lullaby on a music box over the drums of the last night."""
    step = 6100  # 108 beats per minute
    s = Score(24, step, seed=67)
    r = s.rng
    length = step / RATE
    lv = {"X": 1.0, "x": 0.72, "o": 0.4}
    roots = "D D Eb Eb  D D C C#  D D Eb Eb  F Eb D D  G G Eb Eb  F Eb C# C#".split()
    chords = {"D": ("D", "F", "A"), "Eb": ("Eb", "G", "Bb"), "C": ("C", "Eb", "G"), "C#": ("C#", "E", "G"), "F": ("F", "Ab", "C"), "G": ("G", "Bb", "D")}
    for bar in range(24):
        fill = bar % 8 == 7
        s.pattern("X... ..X.  ..x. X.xx" if fill else ("X... ..X.  ...x ..x." if bar % 2 == 0 else "X..x ....  X.x. ...."), bar, lv,
                  lambda b, p, l: s.hit(s.variants(("a", l), lambda: kit.alfaia(r, note("D2"), l)), b, p, 0.78, 0.0))
        s.pattern(".... x..x  .... x.o." if bar % 2 == 0 else ".... x...  .x.. x.ox", bar, lv,
                  lambda b, p, l: s.hit(s.variants(("a2", l), lambda: kit.alfaia(r, note("G#2"), l, 0.6)), b, p, 0.42, -0.35))
        s.pattern("o.xo ooxo  o.xo oxxo" if not fill else "xoxo xoxo  xxxx XXXX", bar, {"X": 0.9, "x": 0.55, "o": 0.22},
                  lambda b, p, l: s.hit(s.variants(("c", l), lambda: kit.caixa(r, l), 5), b, p, 0.3, 0.2, 0.003))
        s.pattern("x.o. x.o.  x.o. x.oo", bar, {"x": 0.8, "o": 0.45}, lambda b, p, l: s.hit(s.variants(("s", l), lambda: kit.shaker(r, l, 7000.0)), b, p, 0.2, 0.6))
        root = roots[bar]
        for pos, steps in ((0, 3.0), (6, 2.0), (10, 4.0)):
            freq = note(root + "2")
            s.hit(s.variants(("br", round(freq, 1), steps), lambda: kit.brass(r, freq, steps * length, 0.8), 2), bar, pos, 0.17)
        for k, name in enumerate(chords[root]):
            freq = note(name + ("3" if name[0] not in "C" else "4"))
            s.hit(kit.choir(r, freq, 14.6 * length, 0.9, "u" if bar < 16 else "a", 4, 0.2, 0.4, 14.0), bar, 0, 0.15, (-0.5, 0.0, 0.5)[k])
    # The lullaby: it rocks between two notes and always slips a semitone too low.
    phrase = ((0, "A5"), (3, "F5"), (6, "A5"), (8, "F5"), (11, "D5"), (14, "F5"))
    answer = ((0, "Bb5"), (3, "G5"), (6, "Eb5"), (8, "G5"), (11, "Eb5"))
    for bar in (0, 4, 8):
        for pos, name in phrase:
            s.hit(kit.music_box(note(name) * 2.0, 0.9), bar, pos, 0.2, -0.3, 0.01)
            s.hit(kit.marimba(note(name), 0.7), bar, pos, 0.2, 0.3, 0.01)
        for pos, name in ((0, "E5"), (3, "F5"), (6, "D5")):
            s.hit(kit.music_box(note(name) * 2.0, 0.9), bar + 1, pos, 0.2, -0.3, 0.01)
            s.hit(kit.marimba(note(name), 0.7), bar + 1, pos, 0.2, 0.3, 0.01)
        for pos, name in answer:
            s.hit(kit.music_box(note(name) * 2.0, 0.9), bar + 2, pos, 0.2, -0.3, 0.01)
            s.hit(kit.marimba(note(name), 0.7), bar + 2, pos, 0.2, 0.3, 0.01)
        for pos, name in ((0, "D5"), (4, "C#5"), (8, "D5")) if bar != 4 else ((0, "G5"), (4, "E5"), (8, "C#5")):
            s.hit(kit.music_box(note(name) * 2.0, 0.9), bar + 3, pos, 0.2, -0.3, 0.01)
    lament = ((16, 0, "D5", 8), (16, 8, "Bb4", 8), (17, 0, "G4", 14), (18, 0, "Eb5", 8), (18, 8, "D5", 4), (18, 12, "Bb4", 4), (19, 0, "G4", 14),
              (20, 0, "F5", 8), (20, 8, "Eb5", 4), (20, 12, "C5", 4), (21, 0, "Bb4", 6), (21, 6, "G4", 9), (22, 0, "E5", 8), (22, 8, "G5", 8), (23, 0, "C#5", 14))
    for bar, pos, name, steps in lament:
        s.hit(kit.rabeca(r, note(name), steps * length * 0.97, 0.9), bar, pos, 0.27, -0.15)
        s.hit(kit.choir(r, note(name), steps * length * 0.95, 1.0, "o", 5, 0.08, 0.2), bar, pos, 0.24, 0.2)
    drone = kit.pad([note("D2"), note("G#2"), note("D3")], s.track.samples / RATE, 5, 0.8, 380.0)
    s.track.add(drone[: s.track.samples], 0, 0.3)
    s.track.reverb(np.random.default_rng(12), 2.1, 0.26)
    return s.track


# --- Stingers (played once) ---

def boss_entrance():
    s = Score(0, 5700, seed=71, loop=False, tail=4.6)
    r = s.rng
    tr = s.track

    def at(seconds, sound, gain, pan=0.0):
        tr.add(sound, seconds * RATE, gain, pan)

    t = kit.axis(1.0)
    at(0.0, kit.band(kit.noise(r, 1.0), 200.0, 2600.0) * (t / 1.0) ** 3 * kit.gate(t, 0.02, 0.96, 0.04), 0.7)
    for k in range(9):
        at(0.1 + 0.9 * (k / 9.0) ** 0.8, kit.alfaia(r, note("A2"), 0.3 + 0.07 * k, 0.4), 0.5, -0.3 if k % 2 else 0.3)
    at(1.0, kit.alfaia(r, note("D2"), 1.0, 1.4), 1.0)
    at(1.0, kit.surdo(r, 44.0, 1.0, 1.4), 0.9)
    for name, gain, pan in (("D2", 0.3, 0.0), ("D3", 0.16, -0.4), ("Eb3", 0.14, 0.4), ("A3", 0.1, 0.0)):
        at(1.0, kit.brass(r, note(name), 1.7, 1.0, 0.03), gain, pan)
        at(1.02, kit.choir(r, note(name) * 2.0, 1.9, 1.0, "o", 4, 0.06, 0.8), gain * 0.9, -pan)
    for k, when in enumerate((1.62, 1.92, 2.12, 2.42)):
        at(when, kit.alfaia(r, note("D2") if k % 2 == 0 else note("A2"), 0.9 - 0.12 * k, 0.9), 0.7)
    tr.reverb(np.random.default_rng(13), 2.4, 0.32)
    return tr


def victory():
    """The sun comes up: D major, the choir opens and the drums dance once more."""
    s = Score(0, 6360, seed=73, loop=False, tail=13.0)
    r = s.rng
    tr = s.track
    beat = 4 * 6360 / RATE

    def at(beats, sound, gain, pan=0.0):
        tr.add(sound, beats * beat * RATE, gain, pan)

    chords = ((0.0, 4.0, ("G3", "B3", "D4", "G4")), (4.0, 2.0, ("A3", "C#4", "E4", "A4")), (6.0, 2.0, ("B3", "D4", "F#4", "B4")), (8.0, 9.0, ("D3", "A3", "D4", "F#4", "A4", "D5")))
    for start, length, names in chords:
        for k, name in enumerate(names):
            pan = -0.5 + k / max(len(names) - 1, 1)
            at(start, kit.choir(r, note(name), length * beat * 0.98, 1.0, "a", 4, 0.14, 1.2 if start >= 8.0 else 0.3), 0.22, pan)
            at(start, kit.brass(r, note(name) * (0.5 if k == 0 else 1.0), (length if start < 8.0 else 5.0) * beat * 0.95, 0.85, 0.07), 0.085, -pan)
    tune = ((0.0, "D5", 1.0), (1.0, "G5", 1.0), (2.0, "B5", 1.5), (3.5, "A5", 0.5), (4.0, "A5", 1.0), (5.0, "C#6", 1.0), (6.0, "D6", 1.5), (7.5, "C#6", 0.5), (8.0, "D6", 5.0))
    for start, name, length in tune:
        at(start, kit.flute(r, note(name), length * beat * 0.95, 0.9), 0.3, 0.1)
    for bar in range(3):
        for pos, power in ((0, 1.0), (3, 0.7), (6, 0.9), (10, 0.7), (12, 0.9)):
            at(bar * 4 + pos / 4.0, kit.alfaia(r, note("D2") if pos % 4 == 0 else note("A2"), power), 0.6)
        for pos in range(16):
            if pos % 4 != 3:
                at(bar * 4 + pos / 4.0, kit.triangle(r, 1.0 if pos % 4 == 2 else 0.6, pos % 4 == 2), 0.16, -0.6)
            at(bar * 4 + pos / 4.0, kit.caixa(r, 0.5 if pos in (3, 6, 10, 12) else 0.2), 0.22, 0.2)
        for pos, name in ((0, "D6"), (2, "D6"), (4, "A5"), (6, "A5"), (7, "A5"), (9, "D6"), (11, "D6"), (12, "A5"), (14, "A5")):
            at(bar * 4 + pos / 4.0, kit.bell(note(name), 0.9, 0.13, 0.45), 0.12, 0.6)
    for k in range(12):
        at(8.0 + k * 0.25, kit.marimba(note(("D4", "F#4", "A4", "D5", "F#5", "A5")[k % 6]) * (1.0 if k < 6 else 2.0), 0.8), 0.22, -0.5 + k / 12.0)
    at(8.0, kit.surdo(r, 55.0, 1.0, 1.2), 0.9)
    at(12.0, kit.alfaia(r, note("D2"), 0.9, 1.4), 0.8)
    tr.reverb(np.random.default_rng(14), 2.8, 0.34)
    return tr


def defeat():
    """The night closes: the flute falls, the berimbau is left alone."""
    s = Score(0, 6360, seed=79, loop=False, tail=8.5)
    r = s.rng
    tr = s.track

    def at(seconds, sound, gain, pan=0.0):
        tr.add(sound, seconds * RATE, gain, pan)

    at(0.0, kit.alfaia(r, note("D2"), 1.0, 1.6), 0.9)
    for when, name, length in ((0.35, "A5", 0.55), (0.95, "F5", 0.55), (1.55, "E5", 0.5), (2.1, "D5", 0.7), (2.9, "Bb4", 0.6), (3.55, "A4", 2.2)):
        at(when, kit.flute(r, note(name), length, 0.9), 0.34, 0.1)
    for start, length, names in ((0.3, 2.4, ("D3", "F3", "A3")), (2.9, 3.4, ("Bb2", "D3", "G3")), (5.0, 1.6, ("A2", "D3", "F3"))):
        for k, name in enumerate(names):
            at(start, kit.choir(r, note(name), length, 0.9, "u", 4, 0.35, 0.9), 0.24, (-0.5, 0.0, 0.5)[k])
    for when, name, gain in ((2.9, "D3", 0.7), (3.5, "E3", 0.55), (4.6, "D3", 0.6), (5.8, "D3", 0.4)):
        at(when, kit.berimbau(r, note(name), 1.0, 1.4), gain * 0.5, 0.35)
    at(2.9, kit.alfaia(r, note("D2"), 0.6, 1.4), 0.7)
    at(5.8, kit.alfaia(r, note("D2"), 0.4, 1.6), 0.6)
    tr.reverb(np.random.default_rng(15), 3.0, 0.38)
    return tr


RUN_LAYERS = {"run_1_base": (run_base, 0.12), "run_2_percussion": (run_percussion, 0.09), "run_3_melody": (run_melody, 0.09), "run_4_festive": (run_festive, 0.1)}
OTHERS = {"menu": (menu, 0.13), "boss": (boss, 0.14), "cuca": (cuca, 0.14), "boss_entrance": (boss_entrance, 0.17), "victory": (victory, 0.16), "defeat": (defeat, 0.13)}


## How much is left of the deep end of the tracks made mostly of big drums.
DEEP = {"run_1_base": 0.42, "boss": 0.5, "cuca": 0.5}


def main():
    os.makedirs(OUT, exist_ok=True)
    wanted = sys.argv[1:]
    for name, (make, loudness) in {**RUN_LAYERS, **OTHERS}.items():
        if wanted and name not in wanted:
            continue
        track = make()
        track.equalise(28.0, 15500.0)
        if name in DEEP:
            track.low_shelf(130.0, DEEP[name])
        data = track.data * (loudness / track.rms())
        data = kit.limit(data, 0.8)
        kit.write_ogg(os.path.join(OUT, name + ".ogg"), data, 3.0)
        print("wrote %s.ogg  %.2f s  rms %.3f  peak %.2f" % (name, track.samples / RATE, float(np.sqrt(np.mean(data ** 2))), float(np.max(np.abs(data)))), flush=True)


if __name__ == "__main__":
    main()
