#!/usr/bin/env python3
"""Composes and renders the whole soundtrack of the game into assets/audio/music/.

Original music written for the game: nothing here quotes or samples anything. CC0, like the
sounds. A band of toys at midnight, in D minor: a music box, a xylophone, tin drums and a clock
that never stops. The Eb chord and the notes that slip a semitone are the Marionetista.

The run has four layers of exactly the same length, played together (AudioConfig):
  run_1_base        the clock, plucked rubber bass, a cardboard drum and a dark drone
  run_2_percussion  tin drum, wood blocks, rattle, little cymbals and the wind-up key
  run_3_melody      xylophone and music box with the tune, toy piano off the beat
  run_4_festive     toy trumpets, melodica, glockenspiel, claps and a choir of dolls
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
## Samples of a sixteenth note: 112 beats per minute.
STEP = 5906
BAR = STEP * 16
BARS = 24
## Toys are nearly mechanical: only a hair of swing.
SWING = (0.0, 0.03, 0.0, -0.03)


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
    "D": ("D", "F#", "A"),
}
RUN_CHORDS = ("Dm Dm Eb A  Dm Bb Gm A  Dm Dm Eb A  Gm Bb A Dm  Bb F Gm Dm  Eb Eb A A").split()


def voicing(name, octaves):
    return [note(p + str(o)) for p, o in zip(CHORDS[name], octaves)]


def root_of(chord, octave=2):
    """Root in the low octave: D, Eb, F and C at [octave], the others one below."""
    name = CHORDS[chord][0]
    return note(name + str(octave if name in ("C", "D", "Eb", "F") else octave - 1))


def notes(text):
    """"0:D5:2 2:F5:2" = position, note and length in sixteenths."""
    return [(int(p), n, float(d)) for p, n, d in (x.split(":") for x in text.split())]


# --- The run: four layers ---

def run_base():
    s = Score(BARS, seed=11)
    r = s.rng
    lv = {"X": 1.0, "x": 0.7, "o": 0.42}
    for bar in range(BARS):
        root = root_of(RUN_CHORDS[bar])
        # The clock: tick, tock. It never stops.
        for beat in range(4):
            tock = beat % 2 == 1
            s.hit(s.variants(("tick", tock), lambda: kit.tick(r, 1750.0 if tock else 2350.0)), bar, beat * 4, 0.34, 0.45 if tock else -0.45, 0.0015)
        s.pattern("X...  ..x.  X...  ...o" if bar % 2 == 0 else "X..x  ....  X.x.  ..x.", bar, lv,
                  lambda b, p, l: s.hit(s.variants(("tom", l), lambda: kit.toy_tom(r, note("D2") * 1.12, l)), b, p, 0.72, 0.0))
        s.pattern("....  x...  ....  x.o." if bar % 4 != 3 else "....  x...  o.x.  xoxx", bar, lv,
                  lambda b, p, l: s.hit(s.variants(("tom2", l), lambda: kit.toy_tom(r, note("A2") * 1.1, l, 0.4)), b, p, 0.4, 0.28))
        # A rubber band that walks: root, fifth, root and a step into the next bar.
        fifth = 1.5 if RUN_CHORDS[bar] != "A" else 1.4983
        after = root_of(RUN_CHORDS[(bar + 1) % BARS])
        for pos, freq, gain in ((0, root, 1.0), (3, root, 0.6), (6, root * fifth, 0.8), (8, root * 2.0, 0.7), (11, root * fifth, 0.6), (14, after * 1.0595, 0.75)):
            s.hit(s.variants(("rub", round(freq, 1)), lambda: kit.band(kit.pluck(r, freq, 0.55, 0.3, 0.988), 35.0, 1500.0), 2), bar, pos, 0.62 * gain, -0.08)
        # Far away, the music box plays only pieces of the tune.
        tones = sorted(voicing(RUN_CHORDS[bar], (5, 5, 5)))
        for pos, k in ((2, 0), (6, 2), (10, 1)) if bar % 2 == 0 else ((4, 2), (12, 0)):
            s.hit(s.variants(("mb", round(tones[k], 1)), lambda: kit.music_box(tones[k], 0.8), 1), bar, pos, 0.17, -0.5 if k else 0.5, 0.008)
    for bar, seconds in ((7, 0.8), (15, 0.8), (23, 1.2)):
        s.hit(kit.ratchet(r, seconds, 14.0, 24.0), bar, 8, 0.2, -0.4)
    seconds = s.track.samples / RATE
    drone = kit.pad([note("D2"), note("A2"), note("Eb3")], seconds, 6, 0.8, 520.0)
    s.track.add(drone[: s.track.samples], 0, 0.36, -0.15)
    s.track.reverb(np.random.default_rng(5), 1.1, 0.16)
    return s.track


def run_percussion():
    s = Score(BARS, seed=23)
    r = s.rng
    march = "X.ox X.ox  X.ox XoxO"
    answer = "X.ox X.xo  xoX. XxxO"
    fill = "XoXo XoXo  xxxx XXXX"
    lv = {"X": 1.0, "O": 0.75, "x": 0.55, "o": 0.25}
    for bar in range(BARS):
        text = fill if bar % 8 == 7 else (answer if bar % 2 else march)
        s.pattern(text, bar, lv, lambda b, p, l: s.hit(s.variants(("tin", l), lambda: kit.tin_drum(r, l), 5), b, p, 0.4, 0.12, 0.003))
        s.pattern("H..L ..H.  L..H ..L." if bar % 2 == 0 else "H..L ..H.  LLH. H.L.", bar, {"H": 1.0, "L": 0.8},
                  lambda b, p, l: s.hit(s.variants(("wood", l), lambda: kit.woodblock(1180.0 if l == 1.0 else 830.0, l)), b, p, 0.34, -0.5))
        # A baby rattle.
        s.pattern("o.xo o.xo  o.xo o.xo", bar, {"x": 0.95, "o": 0.42},
                  lambda b, p, l: s.hit(s.variants(("rattle", l), lambda: kit.shaker(r, l, 6200.0)), b, p, 0.32, 0.55))
        # The little cymbals of the monkey.
        for pos in (4, 12) if bar % 4 != 3 else (4, 8, 12, 14):
            s.hit(s.variants(("cym", pos == 14), lambda: kit.triangle(r, 0.8) + kit.band(kit.noise(r, 0.55), 4200.0, 11000.0) * kit.envelope(kit.axis(0.55), 0.001, 0.09) * 0.9), bar, pos, 0.2, 0.35)
        if bar % 8 == 3:
            s.hit(kit.spring(note("D3"), 0.6, 0.8), bar, 10, 0.16, -0.6)
        if bar % 8 == 6:
            s.hit(kit.ratchet(r, 0.5, 18.0, 30.0), bar, 8, 0.2, 0.6)
    s.track.reverb(np.random.default_rng(6), 0.8, 0.12, 300.0, 5200.0)
    return s.track


## The tune of the run, one line per bar.
TUNE_A = (
    "0:D5:2 2:F5:2 4:A5:2 6:F5:2 8:D6:4 12:A5:4", "0:Bb5:2 2:A5:2 4:G5:2 6:F5:2 8:A5:6",
    "0:G5:2 2:Bb5:2 4:Eb6:2 6:Bb5:2 8:G5:4 12:Eb5:4", "0:E5:2 2:G5:2 4:C#6:2 6:Bb5:2 8:A5:6",
    "0:D5:2 2:F5:2 4:A5:2 6:F5:2 8:D6:4 12:F6:4", "0:F6:2 2:D6:2 4:Bb5:4 8:D6:2 10:C6:2 12:Bb5:4",
    "0:Bb5:2 2:A5:2 4:G5:2 6:D5:2 8:G5:4 12:Bb5:4", "0:A5:2 2:G5:2 4:E5:2 6:C#5:2 8:A5:6")
TUNE_END = (
    "0:G5:2 2:Bb5:2 4:D6:2 6:Bb5:2 8:G6:4 12:D6:4", "0:F6:2 2:D6:2 4:Bb5:2 6:F5:2 8:Bb5:4 12:D6:4",
    "0:C#6:2 2:Bb5:2 4:A5:2 6:G5:2 8:E5:2 10:C#5:2 12:E5:2 14:G5:2", "0:F5:2 2:E5:2 4:D5:8")
TUNE_B = (
    "0:D6:6 6:C6:2 8:Bb5:8", "0:A5:6 6:Bb5:2 8:C6:8", "0:Bb5:6 6:A5:2 8:G5:8", "0:F5:4 4:E5:2 6:F5:2 8:D5:8",
    "0:G5:6 6:Bb5:2 8:Eb6:8", "0:D6:4 4:C#6:4 8:G5:8", "0:C#6:6 6:Bb5:2 8:A5:4 12:G5:4", "0:E5:4 4:G5:4 8:C#6:4 12:E6:4")
TUNE = TUNE_A + TUNE_A[:4] + TUNE_END + TUNE_B


def run_melody():
    s = Score(BARS, seed=37)
    r = s.rng
    for bar in range(BARS):
        calm = bar >= 16
        for pos, name, steps in notes(TUNE[bar]):
            freq = note(name)
            s.hit(s.variants(("xy", name), lambda: kit.xylophone(freq, 0.95), 1), bar, pos, 0.4 if not calm else 0.22, -0.15, 0.003)
            s.hit(s.variants(("box", name), lambda: kit.music_box(freq, 0.9), 1), bar, pos, 0.34 if calm else 0.22, 0.25, 0.006)
            if calm:
                # A shadow of the note, a little flat and a little late: she is listening.
                s.hit(s.variants(("sh", name), lambda: kit.music_box(freq * 0.4915, 0.8), 1), bar, pos + 1, 0.12, -0.6, 0.006)
                if steps >= 6:
                    for k in range(1, int(steps) // 2):
                        s.hit(s.variants(("xy2", name), lambda: kit.xylophone(freq, 0.5), 1), bar, pos + 2 * k, 0.16, -0.3, 0.003)
        # Toy piano: oom-pah.
        tones = voicing(RUN_CHORDS[bar], (4, 4, 4))
        for pos in (2, 6, 10, 14):
            for k, freq in enumerate(tones):
                s.hit(s.variants(("tp", round(freq, 1)), lambda: kit.toy_piano(freq, 0.7, 0.5), 1), bar, pos, 0.15, 0.5 - 0.2 * k, 0.004)
        if bar % 4 == 3:
            up = sorted(tones) + [2.0 * f for f in sorted(tones)]
            for k in range(4):
                s.hit(kit.xylophone(up[k + 1] * 2.0, 0.6), bar, 12 + k, 0.2, -0.5 + 0.3 * k, 0.003)
    s.track.reverb(np.random.default_rng(7), 1.5, 0.22, 260.0, 5200.0)
    return s.track


def run_festive():
    s = Score(BARS, seed=41)
    r = s.rng
    length = STEP / RATE
    for bar in range(BARS):
        chord = RUN_CHORDS[bar]
        # Toy trumpets take the tune, an octave down, in the first two parts.
        if bar < 16:
            for pos, name, steps in notes(TUNE[bar]):
                s.hit(kit.kazoo(r, note(name) * 0.5, steps * length * 0.86, 0.9), bar, pos, 0.2, -0.3, 0.005)
                if steps >= 4:
                    s.hit(kit.kazoo(r, note(name), steps * length * 0.8, 0.7), bar, pos, 0.08, 0.4, 0.007)
        # Melodica: chords that push on the off-beat.
        for pos, steps in ((0, 2.0), (3, 1.5), (6, 1.5), (10, 1.5), (12, 2.0)) if bar < 16 else ((0, 14.0),):
            for k, freq in enumerate(voicing(chord, (4, 4, 4))):
                s.hit(s.variants(("mel", round(freq, 1), steps), lambda: kit.melodica(r, freq, steps * length, 0.9), 2), bar, pos, 0.15, (-0.45, 0.0, 0.45)[k], 0.004)
        # Glockenspiel in sixteenths.
        tones = sorted(voicing(chord, (5, 5, 5)))
        tones.append(tones[0] * 2.0)
        for k in range(16):
            if k % 8 == 7:
                continue
            freq = tones[(0, 1, 2, 3, 2, 1)[k % 6]] * 2.0
            s.hit(s.variants(("gl", round(freq, 1)), lambda: kit.music_box(freq, 0.7, 0.7), 1), bar, k, 0.075, 0.6 if k % 2 else -0.6, 0.003)
        for pos in (4, 12) if bar % 2 == 0 else (4, 7, 12):
            s.hit(s.variants("clap", lambda: kit.clap(r), 6), bar, pos, 0.26, 0.25 if pos == 7 else -0.2, 0.006)
        for pos, gain in ((0, 1.0), (6, 0.6), (8, 0.9)):
            s.hit(s.variants(("big", gain), lambda: kit.toy_tom(r, 62.0, gain, 0.7)), bar, pos, 0.4, 0.0)
    # The dolls sing "la": answers in part A, the long tune in part B.
    for start in (0, 8):
        for bar, line in {1: "10:F4:2 12:E4:2 14:D4:2", 3: "8:C#4:3 11:E4:3 14:A4:2", 5: "8:D5:4 12:Bb4:4", 7: "4:E4:4 8:C#4:4 12:A4:4"}.items():
            if start + bar == 15:
                line = "4:D4:4 8:F4:4 12:A4:4"
            for pos, name, steps in notes(line):
                s.hit(kit.choir(r, note(name), steps * length * 0.9, 1.0, "a", 5, 0.03, 0.14, 12.0), start + bar, pos, 0.3, 0.3, 0.006)
    for bar in range(16, 24):
        for pos, name, steps in notes(TUNE[bar]):
            s.hit(kit.choir(r, note(name) * 0.5, steps * length * 0.94, 1.0, "a", 5, 0.05, 0.16, 12.0), bar, pos, 0.36, -0.2, 0.006)
            s.hit(kit.kazoo(r, note(name) * 0.5, steps * length * 0.9, 0.7), bar, pos, 0.1, 0.35, 0.006)
    s.track.reverb(np.random.default_rng(8), 1.3, 0.2, 260.0, 5200.0)
    return s.track


# --- Other loops ---

def menu():
    """Title: the room at midnight. The clock, a music box and something behind the curtain."""
    step = 9450  # 70 beats per minute
    s = Score(16, step, seed=53)
    r = s.rng
    length = step / RATE
    chords = "Dm Dm Eb A  Dm Gm A Dm  Bb F Gm Dm  Eb Eb A A".split()
    tune = (
        "0:D5:4 4:A5:4 8:F5:4 12:D5:4", "0:E5:4 4:F5:4 8:A4:8", "0:Eb5:4 4:G5:4 8:Bb5:6 14:A5:2", "0:G5:4 4:E5:4 8:C#5:8",
        "0:D5:4 4:A5:4 8:D6:6 14:C6:2", "0:Bb5:4 4:G5:4 8:D5:8", "0:C#5:4 4:E5:4 8:G5:4 12:Bb5:4", "0:A5:6 6:F5:2 8:D5:8",
        "0:F5:4 4:Bb5:4 8:D6:8", "0:C6:4 4:A5:4 8:F5:8", "0:G5:4 4:Bb5:4 8:G5:4 12:D5:4", "0:F5:4 4:E5:4 8:D5:8",
        "0:Eb5:6 6:G5:2 8:Bb5:8", "0:Eb6:6 6:D6:2 8:Bb5:8", "0:A5:4 4:G5:4 8:E5:4 12:C#5:4", "0:Bb4:4 4:A4:10")
    for bar in range(16):
        for beat in range(4):
            tock = beat % 2 == 1
            s.hit(s.variants(("tick", tock), lambda: kit.tick(r, 1750.0 if tock else 2350.0)), bar, beat * 4, 0.2, 0.5 if tock else -0.5, 0.0015)
        for pos, name, _steps in notes(tune[bar]):
            # The mechanism is old: every tooth is a little late.
            s.hit(kit.music_box(note(name) * 2.0 * 2.0 ** (r.uniform(-7.0, 7.0) / 1200.0), 0.9, 2.2), bar, pos, 0.3, -0.12, 0.016)
            s.hit(kit.music_box(note(name), 0.6, 2.0), bar, pos, 0.14, 0.2, 0.016)
        tones = sorted(voicing(chords[bar], (4, 4, 4)))
        for pos, k in ((0, 0), (4, 1), (8, 2), (12, 1)):
            s.hit(kit.toy_piano(tones[k], 0.6, 1.4), bar, pos + 2, 0.17, 0.45 if k % 2 else -0.45, 0.012)
        s.hit(kit.band(kit.pluck(r, root_of(chords[bar]), 2.6, 0.2, 0.997), 30.0, 700.0), bar, 0, 0.42)
        for k, freq in enumerate(voicing(chords[bar], (3, 3, 4))):
            s.hit(kit.choir(r, freq, 14.5 * length, 0.8, "u", 3, 0.6, 0.8, 16.0), bar, 0, 0.14, (-0.5, 0.0, 0.5)[k])
    # A board creaks, a key turns, a stuffed toy breathes.
    for bar, pos, sound, gain, pan in (
            (3, 9, kit.ratchet(r, 0.7, 7.0, 12.0), 0.13, 0.65), (7, 10, kit.cuica(210.0, 330.0, 0.5, 0.6), 0.05, -0.7),
            (11, 9, kit.ratchet(r, 1.0, 12.0, 6.0), 0.12, -0.6), (13, 12, kit.squeaker(620.0, 880.0, 0.22), 0.05, 0.7), (15, 8, kit.cuica(320.0, 190.0, 0.7, 0.6), 0.05, 0.6)):
        s.hit(sound, bar, pos, gain, pan)
    drone = kit.pad([note("D2"), note("A2")], s.track.samples / RATE, 5, 0.7, 340.0)
    s.track.add(drone[: s.track.samples], 0, 0.22)
    s.track.reverb(np.random.default_rng(9), 2.6, 0.34, 200.0, 4600.0)
    return s.track


def boss():
    """The teddy and the train: every drum of the toy box, low reeds and a piano that limps."""
    step = 5600  # 118 beats per minute
    s = Score(16, step, seed=61)
    r = s.rng
    length = step / RATE
    roots = "D D Eb D  D D F E  D D Eb D  Bb Bb A A".split()
    lv = {"X": 1.0, "x": 0.72, "o": 0.36}
    for bar in range(16):
        fill = bar % 4 == 3
        s.pattern("X.X. ..X.  X.X. XxXx" if fill else "X.X. ..X.  ..X. X...", bar, lv, lambda b, p, l: s.hit(s.variants(("a1", l), lambda: kit.toy_tom(r, 72.0, l, 0.7)), b, p, 0.9, 0.0, 0.003))
        s.pattern("...x ..x.  oxox xxxx" if fill else "...x ..x.  .ox. x.oo", bar, lv, lambda b, p, l: s.hit(s.variants(("a2", l), lambda: kit.toy_tom(r, 128.0, l, 0.4)), b, p, 0.5, 0.35))
        s.pattern("XoxX oxXo  xoXo Xoxo", bar, {"X": 0.9, "x": 0.5, "o": 0.22}, lambda b, p, l: s.hit(s.variants(("c", l), lambda: kit.tin_drum(r, l), 5), b, p, 0.32, -0.15, 0.003))
        s.pattern("L.HH .H.H  L.H. HH.H", bar, {"L": 1.0, "H": 0.8}, lambda b, p, l: s.hit(s.variants(("g", l), lambda: kit.woodblock(690.0 if l == 1.0 else 1240.0, l)), b, p, 0.3, -0.55))
        root = roots[bar]
        low = note(root + ("2" if root in ("D", "Eb", "E", "F") else "1"))
        for pos, steps, up in ((0, 2.4, 1.0), (3, 2.0, 1.0), (6, 1.6, 1.0), (10, 3.0, 1.0595 if not fill else 1.5)):
            for octave, gain in ((1.0, 0.36), (2.0, 0.26)):
                freq = low * up * octave
                s.hit(s.variants(("me", round(freq, 1), steps), lambda: kit.melodica(r, freq, steps * length, 1.0, 0.02), 2), bar, pos, gain, -0.2 if octave == 1.0 else 0.25)
            s.hit(s.variants(("pi", round(low * up, 1)), lambda: kit.toy_piano(low * up * 4.0, 1.0, 0.6) + kit.toy_piano(low * up * 4.0 * 1.0595, 0.7, 0.6), 1), bar, pos, 0.2, 0.4)
        # The xylophone climbs semitone by semitone and falls down again.
        ladder = (0, 1, 3, 1, 6, 3, 1, 0) if bar % 2 == 0 else (0, 3, 6, 7, 6, 3, 1, -1)
        for k, up in enumerate(ladder):
            freq = low * 8.0 * 2.0 ** (up / 12.0)
            freq = freq / 2.0 if freq > 1200.0 else freq
            s.hit(s.variants(("xy", round(freq, 1)), lambda: kit.xylophone(freq, 0.9), 1), bar, k * 2, 0.2, -0.4 if k % 2 else 0.3, 0.003)
        if fill:
            s.hit(kit.ratchet(r, 0.55, 18.0, 34.0), bar, 8, 0.22, 0.5)
    chant = ((8, "0:D5:6 6:Eb5:6"), (9, "0:D5:12"), (10, "0:G5:6 6:F5:6"), (11, "0:D5:12"), (12, "0:F5:6 6:D5:6"), (13, "0:Bb4:6 6:D5:8"), (14, "0:C#5:6 6:E5:6"), (15, "0:A4:12"))
    for bar, line in chant:
        for pos, name, steps in notes(line):
            s.hit(kit.kazoo(r, note(name), steps * length * 0.92, 1.0), bar, pos, 0.17, -0.2)
            s.hit(kit.choir(r, note(name) * 0.5, steps * length * 0.94, 1.0, "o", 5, 0.05, 0.16), bar, pos, 0.4, 0.25)
    drone = kit.pad([note("D2"), note("Eb3"), note("A2")], s.track.samples / RATE, 4, 0.8, 380.0)
    s.track.add(drone[: s.track.samples], 0, 0.32)
    s.track.reverb(np.random.default_rng(10), 1.2, 0.18)
    return s.track


def cuca():
    """The Marionetista: a wicked lullaby on a music box, over a band whose threads she pulls."""
    step = 6000  # 110 beats per minute
    s = Score(24, step, seed=67)
    r = s.rng
    length = step / RATE
    lv = {"X": 1.0, "x": 0.7, "o": 0.36}
    roots = "D D Eb Eb  D D C C#  D D Eb Eb  F Eb D D  G G Eb Eb  F Eb C# C#".split()
    chords = {"D": ("D", "F", "A"), "Eb": ("Eb", "G", "Bb"), "C": ("C", "Eb", "G"), "C#": ("C#", "E", "G"), "F": ("F", "Ab", "C"), "G": ("G", "Bb", "D")}
    for bar in range(24):
        fill = bar % 8 == 7
        s.pattern("X... ..X.  ..x. X.xx" if fill else ("X... ..X.  X..x ..x." if bar % 2 == 0 else "X..x ....  X.x. ...."), bar, lv,
                  lambda b, p, l: s.hit(s.variants(("a", l), lambda: kit.toy_tom(r, 70.0, l, 0.7)), b, p, 0.88, 0.0))
        s.pattern("o.xo ooxo  o.xo oxxo" if not fill else "xoxo xoxo  xxxx XXXX", bar, {"X": 0.9, "x": 0.55, "o": 0.2},
                  lambda b, p, l: s.hit(s.variants(("c", l), lambda: kit.tin_drum(r, l), 5), b, p, 0.32, 0.2, 0.003))
        # Wooden joints: the puppets walk.
        s.pattern("H.L. H.L.  H.L. H.LL", bar, {"H": 1.0, "L": 0.7}, lambda b, p, l: s.hit(s.variants(("w", l), lambda: kit.woodblock(980.0 if l == 1.0 else 700.0, l)), b, p, 0.26, -0.5 if l == 1.0 else 0.5))
        root = roots[bar]
        low = note(root + ("2" if root != "G" else "1"))
        for pos, steps in ((0, 3.0), (6, 2.0), (10, 4.0)):
            s.hit(s.variants(("br", round(low, 1), steps), lambda: kit.melodica(r, low * 2.0, steps * length, 0.9, 0.03), 2), bar, pos, 0.24, -0.2)
            s.hit(s.variants(("rb", round(low, 1)), lambda: kit.band(kit.pluck(r, low, 0.7, 0.3, 0.99), 35.0, 1500.0), 2), bar, pos, 0.6)
        for k, name in enumerate(chords[root]):
            freq = note(name + ("3" if name[0] not in "C" else "4"))
            s.hit(kit.choir(r, freq, 14.6 * length, 0.9, "u" if bar < 16 else "a", 4, 0.2, 0.4, 16.0), bar, 0, 0.16, (-0.5, 0.0, 0.5)[k])
        if bar % 4 == 3:
            s.hit(kit.spring(note("D3") * (1.0 if bar % 8 == 3 else 1.26), 0.6, 0.8), bar, 12, 0.14, 0.6)
    # The lullaby: it rocks between two notes and always slips a semitone too low.
    lullaby = ("0:A5:3 3:F5:3 6:A5:2 8:F5:3 11:D5:3 14:F5:2", "0:E5:3 3:F5:3 6:D5:8", "0:Bb5:3 3:G5:3 6:Eb5:2 8:G5:3 11:Eb5:4")
    for bar in (0, 4, 8, 12):
        last = "0:G5:4 4:E5:4 8:C#5:8" if bar == 4 else "0:D5:4 4:C#5:4 8:D5:8"
        for k, line in enumerate(lullaby + (last,)):
            if bar == 12 and k in (0, 1):
                line = ("0:C6:3 3:Ab5:3 6:C6:2 8:Ab5:3 11:F5:4", "0:Bb5:3 3:G5:3 6:Eb5:8")[k]
            elif bar == 12:
                line = ("0:A5:3 3:F5:3 6:D5:8", "0:F5:4 4:E5:4 8:D5:8")[k - 2]
            for pos, name, _steps in notes(line):
                s.hit(kit.music_box(note(name) * 2.0, 0.9), bar + k, pos, 0.22, -0.3, 0.01)
                s.hit(kit.xylophone(note(name), 0.8), bar + k, pos, 0.24, 0.3, 0.006)
                if bar >= 8:
                    s.hit(kit.kazoo(r, note(name) * 0.5, _steps * length * 0.85, 0.8), bar + k, pos, 0.11, 0.1, 0.008)
    lament = ("0:D5:8 8:Bb4:8", "0:G4:14", "0:Eb5:8 8:D5:4 12:Bb4:4", "0:G4:14", "0:F5:8 8:Eb5:4 12:C5:4", "0:Bb4:6 6:G4:9", "0:E5:8 8:G5:8", "0:C#5:14")
    for k, line in enumerate(lament):
        for pos, name, steps in notes(line):
            s.hit(kit.kazoo(r, note(name), steps * length * 0.95, 0.9), 16 + k, pos, 0.17, -0.15)
            s.hit(kit.choir(r, note(name), steps * length * 0.95, 1.0, "a", 5, 0.08, 0.2, 14.0), 16 + k, pos, 0.28, 0.2)
            for j in range(0, int(steps), 2):
                s.hit(s.variants(("mb", name), lambda: kit.music_box(note(name) * 2.0, 0.6, 0.8), 1), 16 + k, pos + j, 0.11, 0.5 if j % 4 else -0.5, 0.006)
    drone = kit.pad([note("D2"), note("G#2"), note("D3")], s.track.samples / RATE, 5, 0.8, 380.0)
    s.track.add(drone[: s.track.samples], 0, 0.3)
    s.track.reverb(np.random.default_rng(12), 1.8, 0.24)
    return s.track


# --- Stingers (played once) ---

def boss_entrance():
    """The key turns, turns, turns... and the lid flies open."""
    s = Score(0, 5600, seed=71, loop=False, tail=4.6)
    r = s.rng
    tr = s.track

    def at(seconds, sound, gain, pan=0.0):
        tr.add(sound, seconds * RATE, gain, pan)

    at(0.0, kit.ratchet(r, 0.94, 12.0, 40.0), 0.6)
    for k in range(9):
        at(0.1 + 0.9 * (k / 9.0) ** 0.8, kit.toy_tom(r, 110.0, 0.3 + 0.07 * k, 0.4), 0.55, -0.3 if k % 2 else 0.3)
        at(0.06 + 0.1 * k, kit.xylophone(note("D5") * 2.0 ** (k / 12.0), 0.5 + 0.05 * k), 0.24, 0.4 if k % 2 else -0.4)
    at(1.0, kit.toy_tom(r, 60.0, 1.0, 1.2), 1.1)
    at(1.0, kit.surdo(r, 46.0, 1.0, 1.3), 0.8)
    at(1.0, kit.spring(150.0, 1.0), 0.28)
    for name, gain, pan in (("D3", 0.34, 0.0), ("Eb3", 0.22, 0.4), ("A3", 0.2, -0.4), ("D4", 0.18, 0.1)):
        at(1.0, kit.melodica(r, note(name), 1.7, 1.0, 0.02), gain, pan)
        at(1.02, kit.choir(r, note(name), 1.9, 1.0, "o", 4, 0.06, 0.8), gain * 0.9, -pan)
        at(1.0, kit.toy_piano(note(name) * 2.0, 1.0, 1.6), gain * 0.9, pan)
    for k, when in enumerate((1.62, 1.92, 2.12, 2.42)):
        at(when, kit.toy_tom(r, 74.0 if k % 2 == 0 else 104.0, 0.9 - 0.12 * k, 0.7), 0.75)
        at(when, kit.tin_drum(r, 0.8), 0.3, 0.2)
    for when, name in ((2.6, "A6"), (2.95, "F6"), (3.3, "Eb6"), (3.7, "D6")):
        at(when, kit.music_box(note(name), 0.8, 1.8), 0.2, -0.2)
    tr.reverb(np.random.default_rng(13), 2.0, 0.28)
    return tr


def victory():
    """The sun comes in through the window: D major, and every toy of the room plays."""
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
            at(start, kit.choir(r, note(name), length * beat * 0.98, 1.0, "a", 4, 0.14, 1.2 if start >= 8.0 else 0.3), 0.2, pan)
            at(start, kit.melodica(r, note(name), (length if start < 8.0 else 5.0) * beat * 0.95, 0.85, 0.07), 0.12, -pan)
    tune = ((0.0, "D5", 1.0), (1.0, "G5", 1.0), (2.0, "B5", 1.5), (3.5, "A5", 0.5), (4.0, "A5", 1.0), (5.0, "C#6", 1.0), (6.0, "D6", 1.5), (7.5, "C#6", 0.5), (8.0, "D6", 4.0))
    for start, name, length in tune:
        at(start, kit.kazoo(r, note(name) * 0.5, length * beat * 0.9, 0.9), 0.17, 0.15)
        for k in range(max(int(length * 4.0), 1)):
            at(start + k * 0.25, kit.xylophone(note(name), 0.95 if k == 0 else 0.45), 0.34, -0.2)
        at(start, kit.music_box(note(name) * 2.0, 0.9), 0.22, 0.4)
    for bar in range(3):
        for pos, power in ((0, 1.0), (3, 0.7), (6, 0.9), (10, 0.7), (12, 0.9)):
            at(bar * 4 + pos / 4.0, kit.toy_tom(r, 76.0 if pos % 4 == 0 else 112.0, power), 0.62)
        for pos in range(16):
            at(bar * 4 + pos / 4.0, kit.tin_drum(r, 0.6 if pos in (3, 6, 10, 12) else 0.22), 0.24, 0.2)
            if pos % 4 == 2:
                at(bar * 4 + pos / 4.0, kit.triangle(r, 1.0), 0.18, -0.6)
        for pos in (4, 12):
            at(bar * 4 + pos / 4.0, kit.clap(r), 0.26, -0.3)
    for k in range(18):
        at(8.0 + k * 0.25, kit.music_box(note(("D5", "F#5", "A5", "D6", "F#6", "A6")[k % 6]) * (1.0 if k < 6 else 2.0 if k < 12 else 1.0), 0.8), 0.2, -0.6 + k / 15.0)
    at(8.0, kit.surdo(r, 55.0, 1.0, 1.2), 0.9)
    at(12.0, kit.toy_tom(r, 66.0, 0.9, 1.0), 0.8)
    at(13.0, kit.squeaker(700.0, 1250.0, 0.2), 0.12, 0.3)
    tr.reverb(np.random.default_rng(14), 2.4, 0.3)
    return tr


def defeat():
    """The music box runs down: slower, lower, and it stops before the last note."""
    s = Score(0, 6360, seed=79, loop=False, tail=8.5)
    r = s.rng
    tr = s.track

    def at(seconds, sound, gain, pan=0.0):
        tr.add(sound, seconds * RATE, gain, pan)

    at(0.0, kit.toy_tom(r, 66.0, 1.0, 1.3), 0.95)
    at(0.0, kit.toy_piano(note("D4"), 1.0, 1.6) + kit.toy_piano(note("Eb4"), 0.8, 1.6), 0.4)
    when = 0.4
    for k, name in enumerate(("D6", "A5", "F5", "D5", "E5", "F5", "C#5", "D5", "A4")):
        flat = 2.0 ** (-(k ** 1.6) * 3.4 / 1200.0)
        at(when, kit.music_box(note(name) * 2.0 * flat, 0.9, 2.2), 0.34, -0.12)
        at(when, kit.music_box(note(name) * flat, 0.7, 2.2), 0.16, 0.2)
        at(when - 0.03, kit.tick(r, 2100.0 * flat, 0.7), 0.14, 0.3)
        when += 0.34 + 0.055 * k + 0.012 * k * k
    for start, length, names in ((0.3, 2.4, ("D3", "F3", "A3")), (2.9, 3.4, ("Bb2", "D3", "G3")), (5.6, 1.3, ("A2", "D3", "Eb3"))):
        for k, name in enumerate(names):
            at(start, kit.choir(r, note(name), length, 0.9, "u", 4, 0.35, 0.9, 16.0), 0.24, (-0.5, 0.0, 0.5)[k])
    at(3.0, kit.toy_tom(r, 66.0, 0.55, 1.0), 0.7)
    at(6.6, kit.ratchet(r, 0.6, 9.0, 4.0), 0.2, 0.2)
    tr.reverb(np.random.default_rng(15), 2.8, 0.34)
    return tr


def midnight():
    """A Badalada is ringing: the bell on every bar, the clock at full speed and the whole toy box."""
    s = Score(8, seed=97)
    r = s.rng
    lv = {"X": 1.0, "x": 0.7, "o": 0.42}
    chords = "Dm Dm Bb A  Dm Gm A A".split()
    tune = ("0:D5:2 2:D5:2 4:A5:4 8:G5:2 10:F5:2 12:E5:4", "0:F5:2 2:A5:2 4:D6:6 10:C6:2 12:A5:4", "0:Bb5:4 4:D6:4 8:F6:4 12:D6:4", "0:C#6:4 4:E6:4 8:A5:8",
            "0:D5:2 2:D5:2 4:A5:4 8:G5:2 10:F5:2 12:E5:4", "0:G5:2 2:Bb5:2 4:D6:6 10:Bb5:2 12:G5:4", "0:A5:2 2:C#6:2 4:E6:4 8:G6:4 12:E6:4", "0:F6:2 2:E6:2 4:D6:4 8:C#6:4 12:A5:4")
    for bar in range(8):
        root = root_of(chords[bar])
        for partial, gain, seconds in ((1.0, 0.5, 2.4), (2.0, 0.28, 1.7), (2.38, 0.2, 1.3), (3.0, 0.14, 1.0), (4.0, 0.12, 0.8)):
            t = kit.axis(seconds)
            s.hit(kit.tone(note("D3") * partial, t) * np.exp(-t * 3.0 / seconds), bar, 0, gain * 0.7, 0.0)
        for pos in range(0, 16, 2):
            tock = pos % 4 == 2
            s.hit(s.variants(("tick", tock), lambda: kit.tick(r, 1750.0 if tock else 2350.0)), bar, pos, 0.3, 0.45 if tock else -0.45, 0.0015)
        s.pattern("X..x ..X. X..x x.x.", bar, lv, lambda b, p, l: s.hit(s.variants(("tom", l), lambda: kit.toy_tom(r, note("D2") * 1.12, l)), b, p, 0.8))
        s.pattern("..o. X.oo ..o. X.xx", bar, lv, lambda b, p, l: s.hit(s.variants(("tin", l), lambda: kit.tin_drum(r, l)), b, p, 0.42, 0.25))
        for pos in (0, 3, 6, 8, 11, 14):
            s.hit(s.variants(("bass", round(root, 1)), lambda: kit.band(kit.pluck(r, root, 0.5, 0.4, 0.988), 35.0, 1600.0), 2), bar, pos, 0.6, -0.08)
        for pos, name, steps in notes(tune[bar]):
            s.hit(kit.xylophone(note(name), 0.9), bar, pos, 0.34, 0.18)
            s.hit(kit.kazoo(r, note(name), steps * STEP / RATE * 0.8, 0.8), bar, pos, 0.17, -0.25)
        for k, freq in enumerate(voicing(chords[bar], (3, 3, 4))):
            s.hit(kit.choir(r, freq, 14.0 * STEP / RATE, 0.8, "a", 3, 0.08, 0.3, 12.0), bar, 0, 0.13, (-0.5, 0.0, 0.5)[k])
    s.track.reverb(np.random.default_rng(23), 1.3, 0.18)
    return s.track


RUN_LAYERS = {"run_1_base": (run_base, 0.12), "run_2_percussion": (run_percussion, 0.09), "run_3_melody": (run_melody, 0.09), "run_4_festive": (run_festive, 0.1)}
OTHERS = {"menu": (menu, 0.13), "boss": (boss, 0.14), "cuca": (cuca, 0.14), "boss_entrance": (boss_entrance, 0.17), "victory": (victory, 0.16), "defeat": (defeat, 0.13), "midnight": (midnight, 0.15)}


## How much is left of the deep end of the tracks made mostly of big drums.
DEEP = {"run_1_base": 0.42, "boss": 0.5, "cuca": 0.5, "midnight": 0.5}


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
