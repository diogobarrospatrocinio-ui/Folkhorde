#!/usr/bin/env python3
"""Renders the sound effects of the game into assets/audio/sfx/ (toys of a bedroom at night).

Made with the instruments of audio_kit.py, in the key of the music (D), so that the scissors,
the xylophones and the tin drums of the hits belong to the same band. No samples, no
third-party audio; CC0. Run from the project root: python3 tools/generate_sfx.py [name ...]
Needs numpy. Deterministic: every sound has its own seed.
"""
import os
import sys
import zlib

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import audio_kit as kit  # noqa: E402
from audio_kit import RATE, TAU, band, envelope, gate, note, tone  # noqa: E402

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "sfx")
SOUNDS = {}


class Mix:
    """Mono canvas of a few seconds."""

    def __init__(self, seconds, rng):
        self.x = np.zeros(int(RATE * seconds))
        self.rng = rng

    def add(self, sound, at=0.0, gain=1.0):
        start = int(at * RATE)
        end = min(start + len(sound), len(self.x))
        if end > start:
            self.x[start:end] += sound[: end - start] * gain
        return self

    def room(self, seconds=0.8, wet=0.25, low=250.0, high=4500.0):
        t = kit.axis(seconds)
        impulse = band(self.rng.standard_normal(len(t)) * np.exp(-t * 6.9 / seconds), low, high, 1)
        impulse /= np.sqrt(np.sum(impulse ** 2))
        n = len(self.x) + len(impulse)
        self.x = self.x + wet * np.fft.irfft(np.fft.rfft(self.x, n) * np.fft.rfft(impulse, n), n)[: len(self.x)]
        return self


def sound(gain):
    def register(make):
        SOUNDS[make.__name__] = (make, gain)
        return make
    return register


def voice(rng, pitch, t, formants, rough=0.0):
    """A creature or a person: harmonics shaped by formants that can move with time."""
    wobble = 1.0 + rough * band(rng.standard_normal(len(t)), 8.0, 70.0, 1)
    phase = TAU * np.cumsum(pitch * wobble) / RATE
    x = np.zeros_like(t)
    top = float(np.min(pitch))
    for n in range(1, 60):
        if top * n > 5200.0:
            break
        f = pitch * n
        level = sum(gain * np.exp(-0.5 * ((f - centre) / width) ** 2) for centre, width, gain in formants)
        x += (level + 0.015) / n ** 0.2 * np.sin(n * phase + rng.uniform(0.0, TAU))
    return x


# --- The crew ---

@sound(0.55)
def conversion_bell(r):
    """A purple thread is cut: snip, the loose thread twangs, two notes of a music box."""
    m = Mix(0.8, r)
    m.add(kit.snip(r), 0.0, 0.6)
    m.add(kit.pluck(r, note("D4"), 0.25, 0.9, 0.97), 0.055, 0.3)
    m.add(kit.music_box(note("D6"), 0.9, 0.6), 0.06, 0.9)
    m.add(kit.music_box(note("A6"), 0.7, 0.55), 0.12, 0.7)
    return m.room(0.5, 0.18).x


@sound(0.88)
def purification_choir(r):
    """The Big Snip: giant scissors, every thread at once, and the dolls sigh."""
    m = Mix(2.9, r)
    m.add(kit.snip(r, 1.0), 0.0, 1.3)
    t = kit.axis(0.3)
    m.add(band(kit.noise(r, 0.3), 1600.0, 7000.0) * np.sin(np.pi * t / 0.3) ** 2, 0.0, 0.8)
    for k in range(12):
        m.add(kit.pluck(r, note("D4") * 2.0 ** (r.integers(0, 14) / 12.0), 0.3, 0.9, 0.97), 0.1 + 0.03 * k, 0.24)
        m.add(kit.snip(r, 0.5), 0.1 + 0.055 * k, 0.25)
    for k, name in enumerate(("D3", "A3", "D4", "F#4", "A4", "D5")):
        m.add(kit.choir(r, note(name), 1.3, 0.9, "a", 4, 0.1, 0.95, 12.0), 0.06 + 0.02 * k, 0.32)
    for k, name in enumerate(("D5", "F#5", "A5", "D6", "F#6", "A6", "D7")):
        m.add(kit.music_box(note(name), 0.9, 1.5), 0.08 + 0.065 * k, 0.4)
        m.add(kit.xylophone(note(name), 0.8), 0.08 + 0.065 * k, 0.3)
    m.add(kit.toy_tom(r, 66.0, 1.0, 1.0), 0.06, 0.7)
    return m.room(1.4, 0.34).x


@sound(0.5)
def hit(r):
    """Cloth against plastic."""
    t = kit.axis(0.1)
    thump = tone(170.0 * (1.0 + 0.9 * np.exp(-t / 0.009)), t) * envelope(t, 0.001, 0.02)
    shell = 0.55 * tone(1080.0, t) * envelope(t, 0.0005, 0.009) + 0.3 * tone(1730.0, t) * envelope(t, 0.0005, 0.006)
    return thump + shell + 0.7 * band(kit.noise(r, 0.1), 400.0, 2600.0) * envelope(t, 0.001, 0.014)


@sound(0.5)
def death(r):
    """A toy falls over and rattles on the floor."""
    m = Mix(0.34, r)
    for k, (at, freq, power) in enumerate(((0.0, 620.0, 1.0), (0.075, 760.0, 0.6), (0.125, 690.0, 0.4), (0.16, 820.0, 0.25))):
        m.add(kit.woodblock(freq * r.uniform(0.95, 1.05), power, 0.1), at, 0.9)
    t = kit.axis(0.2)
    m.add(tone(90.0 + 300.0 * np.exp(-t * 22.0), t) * envelope(t, 0.002, 0.04), 0.0, 0.8)
    m.add(band(kit.noise(r, 0.2), 500.0, 2600.0) * envelope(t, 0.006, 0.03), 0.0, 0.5)
    return m.x


@sound(0.42)
def luz_pickup(r):
    """A scrap of cloth goes into the pocket: a soft rub and one bar of the xylophone."""
    m = Mix(0.28, r)
    t = kit.axis(0.07)
    m.add(band(kit.noise(r, 0.07), 1200.0, 5200.0) * np.sin(np.pi * t / 0.07) ** 2, 0.0, 0.5)
    m.add(kit.xylophone(note("A5"), 0.8, 0.2), 0.02, 0.7)
    m.add(kit.xylophone(note("D6"), 0.9, 0.2), 0.065, 0.8)
    return m.x


@sound(0.6)
def fusion(r):
    """Three toys sewn into one: a sewing machine, a zip and a rising scale."""
    m = Mix(1.0, r)
    for k in range(7):
        m.add(kit.tick(r, 1900.0, 0.8), 0.032 * k, 0.5)
    t = kit.axis(0.24)
    teeth = 0.5 + 0.5 * np.sign(np.sin(TAU * np.cumsum(70.0 + 180.0 * t / 0.24) / RATE))
    m.add(band(kit.noise(r, 0.24) * teeth, 1200.0 , 5200.0) * gate(t, 0.02, 0.17, 0.05), 0.0, 0.7)
    for k, name in enumerate(("D5", "F5", "A5", "D6")):
        m.add(kit.xylophone(note(name), 0.95), 0.075 * k, 0.8)
    m.add(kit.music_box(note("D6"), 0.9, 0.7), 0.225, 0.7)
    m.add(kit.squeaker(620.0, 980.0, 0.14), 0.3, 0.4)
    return m.room(0.6, 0.18).x


@sound(0.95)
def elite_fall(r):
    """A whole shelf of toys comes down."""
    m = Mix(1.5, r)
    t = kit.axis(1.2)
    m.add(tone(36.0 + 66.0 * np.exp(-t * 6.0), t) * envelope(t, 0.003, 0.34), 0.0, 1.0)
    m.add(kit.toy_tom(r, 66.0, 1.0, 1.0), 0.0, 1.0)
    m.add(band(kit.noise(r, 1.2), 180.0, 1600.0) * envelope(t, 0.002, 0.11), 0.0, 1.5)
    for k in range(15):
        at = 0.07 + 0.75 * (k / 15.0) ** 1.2 + r.uniform(0.0, 0.03)
        m.add(kit.woodblock(r.uniform(480.0, 1500.0), 1.0 - 0.05 * k), at, 0.42)
    m.add(kit.spring(240.0, 0.5), 0.22, 0.22)
    return m.room(0.9, 0.24, 80.0, 2800.0).x


@sound(0.75)
def guardian_hurt(r):
    """Cloth that rips and a woolly "oof"."""
    m = Mix(0.42, r)
    t = kit.axis(0.2)
    rip = band(kit.noise(r, 0.2), 900.0, 5200.0) * (0.4 + 0.6 * np.abs(np.sin(TAU * 62.0 * t + 6.0 * t * t * 40.0)))
    m.add(rip * gate(t, 0.004, 0.09, 0.09), 0.0, 1.0)
    t = kit.axis(0.26)
    pitch = 215.0 + 170.0 * np.exp(-t * 13.0)
    m.add(voice(r, pitch, t, ((480.0, 130.0, 1.0), (900.0, 170.0, 0.5)), 0.05) * gate(t, 0.012, 0.1, 0.12), 0.015, 0.9)
    m.add(kit.toy_tom(r, 92.0, 0.9, 0.35), 0.0, 0.8)
    return m.x


# --- Bosses and the Marionetista ---

@sound(0.9)
def boss_growl(r):
    """The voice box of an old toy: a growl through a torn loudspeaker."""
    t = kit.axis(1.5)
    pitch = 70.0 + 22.0 * np.sin(np.pi * t / 1.5) + 4.0 * np.sin(TAU * 6.0 * t)
    x = voice(r, pitch, t, ((360.0, 120.0, 1.0), (820.0, 180.0, 0.8), (1900.0, 350.0, 0.35)), 0.4)
    x = kit.soft_clip(x * (0.65 + 0.35 * np.sign(np.sin(TAU * 23.0 * t))), 2.4)
    m = Mix(1.7, r).add((x + 0.4 * band(kit.noise(r, 1.5), 300.0, 1800.0)) * gate(t, 0.1, 0.95, 0.5))
    m.add(kit.squeaker(260.0, 470.0, 0.5), 0.85, 0.35)
    for k in range(6):
        m.add(kit.tick(r, 1300.0, 0.8), 0.05 + 0.07 * k, 0.4)
    return m.room(0.8, 0.2, 120.0, 3000.0).x


@sound(0.75)
def boss_howl(r):
    """A long moan of a stuffed toy, with the music box inside it running down."""
    t = kit.axis(1.9)
    rise = np.interp(t, (0.0, 0.35, 0.6, 1.3, 1.9), (250.0, 430.0, 510.0, 480.0, 290.0))
    pitch = rise * (1.0 + 0.016 * np.sin(TAU * 5.6 * t) * np.clip(t - 0.4, 0.0, 1.0))
    x = voice(r, pitch, t, ((520.0, 170.0, 1.0), (1050.0, 200.0, 0.4), (2500.0, 400.0, 0.1)), 0.03)
    m = Mix(2.4, r).add((x + 0.12 * band(kit.noise(r, 1.9), 500.0, 1800.0)) * gate(t, 0.18, 1.35, 0.5))
    for k, name in enumerate(("A5", "F5", "Eb5", "D5")):
        m.add(kit.music_box(note(name) * 2.0 ** (-k * 9.0 / 1200.0), 0.9, 1.0), 0.45 + 0.3 * k, 0.4)
    return m.room(1.6, 0.34, 300.0, 3000.0).x


@sound(0.88)
def boss_joins(r):
    """A boss joins the crew: drum roll, toy fanfare."""
    m = Mix(3.0, r)
    m.add(kit.snip(r), 0.0, 1.0)
    for k in range(7):
        m.add(kit.tin_drum(r, 0.3 + 0.1 * k), 0.05 * k, 0.5)
    for name, gain in (("D4", 0.3), ("A4", 0.24), ("D5", 0.2), ("F#4", 0.22)):
        m.add(kit.kazoo(r, note(name), 0.2, 1.0), 0.36, gain)
        m.add(kit.kazoo(r, note(name), 0.2, 1.0), 0.62, gain)
        m.add(kit.kazoo(r, note(name), 1.2, 1.0), 0.86, gain)
        m.add(kit.melodica(r, note(name) * 0.5, 1.4, 1.0), 0.86, gain)
        m.add(kit.choir(r, note(name) * 0.5, 1.4, 0.9, "a", 3, 0.08, 0.7), 0.86, gain * 1.1)
    for at in (0.36, 0.62, 0.86):
        m.add(kit.toy_tom(r, 72.0, 1.0, 0.9), at, 0.8)
    for k, name in enumerate(("D5", "F#5", "A5", "D6", "F#6", "D6")):
        m.add(kit.xylophone(note(name), 0.95), 0.9 + 0.09 * k, 0.4)
    return m.room(1.3, 0.26).x


@sound(0.6)
def corrupt(r):
    """A purple thread catches a friend: a string that tightens and a chord turned over."""
    t = kit.axis(0.6)
    tight = np.sin(TAU * np.cumsum(120.0 + 620.0 * (t / 0.6) ** 2) / RATE) * (0.6 + 0.4 * np.sin(TAU * 34.0 * t)) * gate(t, 0.04, 0.42, 0.14)
    m = Mix(0.95, r).add(tight, 0.0, 0.7)
    m.add(kit.music_box(note("Eb5"), 0.9, 0.6)[::-1], 0.0, 0.6)
    m.add(kit.music_box(note("A5"), 0.9, 0.6)[::-1], 0.0, 0.5)
    m.add(kit.pluck(r, note("Eb3"), 0.3, 0.9, 0.98), 0.58, 0.8)
    return m.room(0.7, 0.25).x


@sound(0.95)
def cauldron_break(r):
    """A jack-in-the-box breaks: wood, the spring flies out, the tune dies."""
    m = Mix(1.5, r)
    t = kit.axis(0.5)
    m.add(band(kit.noise(r, 0.5), 250.0, 2400.0) * envelope(t, 0.001, 0.07), 0.0, 2.0)
    m.add(kit.toy_tom(r, 84.0, 1.0, 0.8), 0.0, 1.0)
    for k in range(9):
        m.add(kit.woodblock(r.uniform(420.0, 1100.0), 1.0 - 0.08 * k), 0.02 + 0.045 * k + r.uniform(0.0, 0.02), 0.6)
    m.add(kit.spring(150.0, 1.1), 0.06, 0.9)
    for k, name in enumerate(("D6", "C#6", "A5", "F5")):
        m.add(kit.music_box(note(name) * 2.0 ** (-k * 22.0 / 1200.0), 0.9, 0.8), 0.32 + 0.15 * k * (1.0 + 0.15 * k), 0.4)
    return m.room(0.9, 0.24).x


@sound(0.9)
def mirror_rise(r):
    t = kit.axis(2.5)
    m = Mix(3.0, r)
    swell = np.clip(t / 1.5, 0.0, 1.0) ** 1.7 * gate(t, 0.05, 1.75, 0.7)
    for name in ("D3", "Eb3", "A3", "Bb3", "D4"):
        # 2.2 s and its release are exactly as long as the swell.
        m.add(kit.choir(r, note(name), 2.2, 1.0, "o", 4, 0.4, 0.3, 22.0)[: len(t)] * swell, 0.0, 0.4)
    m.add(tone(36.0 + 30.0 * t / 2.5, t) * swell, 0.0, 0.8)
    m.add(band(kit.noise(r, 2.5), 1200.0, 6000.0) * swell ** 2, 0.0, 0.4)
    for k, name in enumerate(("D5", "Eb5", "A5", "Bb5", "D6", "Eb6")):
        m.add(kit.music_box(note(name), 0.9, 1.0)[::-1], 0.1 + 0.11 * k, 0.4)
    for k in range(10):
        m.add(kit.toy_tom(r, 110.0, 0.25 + 0.07 * k, 0.4), 0.55 + 1.0 * (k / 10.0) ** 0.8, 0.5)
    m.add(kit.toy_tom(r, 68.0, 1.0, 1.0), 1.62, 1.0)
    return m.room(1.4, 0.3).x


@sound(0.68)
def cuca_voice(r):
    """She does not speak a language: five porcelain syllables, and the wooden jaw that claps."""
    m = Mix(1.15, r)
    shapes = (((430.0, 110.0, 1.0), (1250.0, 160.0, 0.8), (2700.0, 300.0, 0.4)), ((760.0, 130.0, 1.0), (1500.0, 180.0, 0.8), (2900.0, 300.0, 0.4)), ((340.0, 100.0, 1.0), (2200.0, 220.0, 0.7), (3100.0, 300.0, 0.4)))
    at = 0.0
    for k, (pitch, seconds) in enumerate(((262.0, 0.13), (330.0, 0.16), (233.0, 0.11), (370.0, 0.2), (196.0, 0.27))):
        t = kit.axis(seconds + 0.05)
        glide = pitch * (1.0 + 0.2 * np.sin(np.pi * t / seconds) - 0.12 * t / seconds)
        x = voice(r, glide, t, shapes[(k * 2) % 3], 0.12)
        m.add(kit.soft_clip(x, 1.4) * gate(t, 0.014, seconds * 0.8, 0.06), at)
        m.add(kit.woodblock(760.0 + 60.0 * (k % 2), 0.8, 0.08), at + seconds, 0.45)
        at += seconds + 0.04
    return m.room(0.6, 0.22).x


# --- The business of the sock ---

@sound(0.55)
def shop(r):
    """Coins fall into the piggy bank."""
    m = Mix(0.7, r)
    for k in range(5):
        m.add(kit.bell(r.uniform(2300.0, 4200.0), 0.7, 0.06, 0.25, ((1.0, 1.0), (1.47, 0.6), (2.31, 0.4))), 0.045 * k + r.uniform(0.0, 0.02), 0.35)
        m.add(kit.woodblock(r.uniform(900.0, 1500.0), 0.6, 0.08), 0.05 + 0.045 * k, 0.4)
    m.add(kit.xylophone(note("A5"), 0.9, 0.5), 0.0, 0.7)
    m.add(kit.xylophone(note("D6"), 1.0, 0.5), 0.11, 0.7)
    return m.x


@sound(0.6)
def malasartes(r):
    """The grumpy piggy bank: two snorts and the coins inside him."""
    m = Mix(0.95, r)
    for at, pitch, seconds in ((0.02, 104.0, 0.17), (0.25, 86.0, 0.26)):
        t = kit.axis(seconds)
        x = voice(r, pitch * (1.0 + 0.3 * np.sin(np.pi * t / seconds)), t, ((410.0, 130.0, 1.0), (980.0, 200.0, 0.7), (2100.0, 320.0, 0.35)), 0.45)
        snort = band(kit.noise(r, seconds), 500.0, 2800.0) * (0.5 + 0.5 * np.sin(TAU * 44.0 * t))
        m.add((kit.soft_clip(x, 1.8) + 0.9 * snort) * gate(t, 0.02, seconds * 0.6, seconds * 0.38), at)
    for k in range(6):
        m.add(kit.bell(r.uniform(2400.0, 4200.0), 0.6, 0.06, 0.2, ((1.0, 1.0), (1.47, 0.6))), 0.5 + 0.045 * k, 0.4)
    return m.room(0.35, 0.12).x


@sound(0.6)
def level_up(r):
    m = Mix(1.5, r)
    m.add(kit.ratchet(r, 0.2, 26.0, 40.0), 0.0, 0.35)
    for k, name in enumerate(("D5", "F#5", "A5", "D6", "F#6")):
        m.add(kit.xylophone(note(name), 0.95), 0.06 + 0.06 * k, 0.75)
        m.add(kit.music_box(note(name), 0.8, 0.9), 0.06 + 0.06 * k, 0.45)
    for name in ("D4", "A4", "F#4"):
        m.add(kit.kazoo(r, note(name), 0.5, 0.8), 0.32, 0.28)
    m.add(kit.triangle(r, 1.0), 0.34, 0.6)
    return m.room(0.8, 0.22).x


@sound(0.5)
def warning(r):
    """The alarm clock strikes twice."""
    m = Mix(0.34, r)
    for at in (0.0, 0.035, 0.12, 0.155):
        m.add(kit.bell(note("Eb6") if at < 0.1 else note("A5"), 1.0, 0.05, 0.16, ((1.0, 1.0), (1.51, 0.5), (2.6, 0.3))), at, 0.8)
    m.add(kit.woodblock(620.0, 1.0), 0.0, 0.6)
    return m.x


@sound(0.5)
def saci_laugh(r):
    """The spinning top hums and giggles with a stolen cap."""
    m = Mix(0.95, r)
    t = kit.axis(0.9)
    m.add(tone(420.0 + 160.0 * t, t) * (0.6 + 0.4 * np.sin(TAU * 21.0 * t)) * gate(t, 0.1, 0.6, 0.28), 0.0, 0.22)
    for k in range(5):
        m.add(kit.squeaker(820.0 - 50.0 * k, 1240.0 - 70.0 * k, 0.09), 0.1 + 0.112 * k, 0.9)
    return m.room(0.4, 0.16).x


@sound(0.8)
def wave_start(r):
    """The key turns and the band is off again."""
    m = Mix(1.3, r)
    m.add(kit.ratchet(r, 0.5, 16.0, 30.0), 0.0, 0.6)
    for k in range(6):
        m.add(kit.tin_drum(r, 0.3 + 0.1 * k), 0.3 + 0.048 * k, 0.5)
    m.add(kit.toy_tom(r, 104.0, 0.8, 0.5), 0.3, 0.7)
    m.add(kit.toy_tom(r, 104.0, 0.8, 0.5), 0.44, 0.7)
    m.add(kit.toy_tom(r, 70.0, 1.0, 0.8), 0.59, 1.0)
    for name, gain in (("D4", 0.5), ("A4", 0.36)):
        m.add(kit.kazoo(r, note(name), 0.32, 1.0), 0.59, gain)
    return m.room(0.6, 0.16).x


# --- Big Shows, one voice per toy ---

@sound(0.8)
def stink_wave(r):
    """The Stinky Wave: a sock turned inside out, a raspberry and a green cloud."""
    m = Mix(1.2, r)
    t = kit.axis(0.42)
    flap = 58.0 + 34.0 * np.exp(-t * 7.0)
    phase = TAU * np.cumsum(flap * (1.0 + 0.1 * band(r.standard_normal(len(t)), 5.0, 40.0, 1))) / RATE
    x = kit.soft_clip(np.maximum(np.sin(phase), 0.0) ** 3 * (1.0 + 0.8 * band(kit.noise(r, 0.42), 200.0, 2400.0)), 2.0)
    m.add(band(x, 90.0, 2600.0) * gate(t, 0.01, 0.28, 0.13), 0.0, 1.0)
    t = kit.axis(1.0)
    m.add(band(kit.noise(r, 1.0), 260.0, 1500.0) * gate(t, 0.12, 0.35, 0.6), 0.12, 1.3)
    m.add(kit.toy_tom(r, 78.0, 1.0, 0.7), 0.0, 0.9)
    m.add(kit.cuica(240.0, 520.0, 0.22, 0.8), 0.36, 0.3)
    return m.room(0.6, 0.18).x


@sound(0.7)
def whistle(r):
    """Two fingers: "fiu-FIUUU!"."""
    m = Mix(0.95, r)
    for at, seconds, low, high in ((0.0, 0.16, 1250.0, 1900.0), (0.21, 0.46, 1300.0, 2350.0)):
        t = kit.axis(seconds)
        pitch = low + (high - low) * np.sin(np.pi * np.clip(t / seconds, 0.0, 1.0) * 0.62)
        x = tone(pitch * (1.0 + 0.004 * np.sin(TAU * 7.0 * t)), t) + 0.12 * band(kit.noise(r, seconds), 1200.0, 3600.0)
        m.add(x * gate(t, 0.025, seconds * 0.72, seconds * 0.26), at)
    return m.room(0.7, 0.22).x


@sound(0.85)
def train_whistle(r):
    """The electric train: two tin pipes and the wheels on the joints of the rails."""
    m = Mix(1.9, r)
    for at, seconds in ((0.0, 0.26), (0.36, 0.85)):
        t = kit.axis(seconds)
        for freq in (note("D5"), note("F5"), note("G#5")):
            curve = freq * (0.97 + 0.03 * np.clip(t / 0.05, 0.0, 1.0))
            x = tone(curve, t) + 0.35 * tone(curve * 2.0, t) + 0.2 * tone(curve * 3.0, t) + 0.25 * band(kit.noise(r, seconds), freq * 0.9, freq * 2.4)
            m.add(x * gate(t, 0.03, seconds * 0.8, seconds * 0.18), at, 0.36)
    for k in range(7):
        for beat in (0.0, 0.075):
            m.add(kit.woodblock(430.0, 0.9) , 0.24 * k + beat, 0.5)
            m.add(kit.tin_drum(r, 0.35, 0.12), 0.24 * k + beat, 0.4)
    return m.room(0.9, 0.24).x


@sound(0.78)
def puppet_laugh(r):
    """The Marionetista laughs from the ceiling; her jaw claps."""
    m = Mix(1.9, r)
    at = 0.0
    for k, pitch in enumerate((392.0, 466.0, 440.0, 415.0, 370.0, 330.0, 294.0)):
        seconds = 0.13 + 0.012 * k
        t = kit.axis(seconds)
        x = voice(r, pitch * (1.0 + 0.16 * np.exp(-t * 18.0)), t, ((820.0, 150.0, 1.0), (1450.0, 200.0, 0.7), (3000.0, 350.0, 0.35)), 0.05)
        x += 0.35 * band(kit.noise(r, seconds), 900.0, 3000.0) * np.exp(-t / 0.02)
        m.add(x * gate(t, 0.015, seconds * 0.6, seconds * 0.36), at, 0.9)
        m.add(kit.woodblock(700.0 + 50.0 * (k % 2), 0.8), at + seconds * 0.7, 0.35)
        at += seconds + 0.045
    for name in ("D5", "Eb5", "A5"):
        m.add(kit.music_box(note(name), 0.7, 1.4), 0.1, 0.25)
    return m.room(1.4, 0.36).x


# --- Interface ---

@sound(0.3)
def ui_move(r):
    t = kit.axis(0.05)
    return tone(note("D6"), t) * envelope(t, 0.001, 0.008) + 0.5 * band(kit.noise(r, 0.05), 1500.0, 4000.0) * envelope(t, 0.0005, 0.004)


@sound(0.45)
def ui_click(r):
    m = Mix(0.3, r)
    m.add(kit.xylophone(note("A5"), 0.9, 0.25), 0.0, 0.8)
    m.add(kit.xylophone(note("D6"), 0.7, 0.25), 0.03, 0.6)
    return m.x


@sound(0.42)
def ui_back(r):
    m = Mix(0.3, r)
    m.add(kit.xylophone(note("D5"), 0.9, 0.25), 0.0, 0.8)
    m.add(kit.xylophone(note("A4"), 0.7, 0.25), 0.035, 0.7)
    return m.x


# --- weapons of the sock (short: they go off many times per second) ---

@sound(0.5)
def blowgun(r):
    """The rubber of the slingshot snaps and a button flies."""
    m = Mix(0.16, r)
    t = kit.axis(0.14)
    m.add(tone(330.0 + 260.0 * np.exp(-t / 0.02), t) * (1.0 + 0.5 * np.sin(TAU * 70.0 * t)) * envelope(t, 0.001, 0.03), 0.0, 0.8)
    m.add(kit.woodblock(1500.0, 0.8, 0.06), 0.0, 0.5)
    t = kit.axis(0.09)
    m.add(band(r.standard_normal(len(t)), 1400.0, 6000.0) * envelope(t, 0.006, 0.02), 0.01, 0.35)
    return m.x


@sound(0.8)
def club(r):
    """The wooden ruler: a swish and a smack."""
    m = Mix(0.42, r)
    t = kit.axis(0.2)
    m.add(band(r.standard_normal(len(t)), 700.0, 3800.0) * np.sin(np.pi * np.clip(t / 0.15, 0.0, 1.0)) ** 2, 0.0, 0.45)
    t = kit.axis(0.24)
    wobble = tone(196.0 + 90.0 * t / 0.24, t) * (0.5 + 0.5 * np.sin(TAU * 38.0 * t)) * envelope(t, 0.001, 0.07)
    m.add(wobble, 0.1, 0.7)
    m.add(band(r.standard_normal(int(RATE * 0.05)), 500.0, 5000.0) * np.exp(-kit.axis(0.05)[: int(RATE * 0.05)] / 0.007), 0.1, 1.0)
    m.add(kit.toy_tom(r, 104.0, 0.9, 0.3), 0.1, 0.7)
    return m.x


@sound(0.62)
def bow(r):
    """The needle sings through the air with its thread behind."""
    m = Mix(0.36, r)
    t = kit.axis(0.3)
    m.add(tone(3400.0 - 1500.0 * t / 0.3, t) * envelope(t, 0.002, 0.045), 0.0, 0.5)
    m.add(tone(5150.0 - 2200.0 * t / 0.3, t) * envelope(t, 0.002, 0.025), 0.0, 0.25)
    m.add(kit.pluck(r, note("A3"), 0.32, 0.9, 0.985), 0.0, 0.8)
    m.add(band(r.standard_normal(len(t)), 1800.0, 7000.0) * envelope(t, 0.01, 0.035), 0.01, 0.35)
    return m.x


@sound(0.6)
def bolas(r):
    """The yo-yo runs down its string and comes back."""
    m = Mix(0.4, r)
    t = kit.axis(0.32)
    speed = np.sin(np.pi * t / 0.32)
    m.add(tone(180.0 + 420.0 * speed, t) * (0.6 + 0.4 * np.sin(TAU * 46.0 * t)) * gate(t, 0.03, 0.2, 0.1), 0.0, 0.5)
    m.add(band(r.standard_normal(len(t)), 700.0, 3200.0) * speed ** 2, 0.0, 0.3)
    m.add(kit.woodblock(720.0, 1.0), 0.29, 0.8)
    return m.x


@sound(0.6)
def rattle(r):
    m = Mix(0.5, r)
    for k in range(7):
        m.add(kit.shaker(r, 1.0 - 0.1 * k, 4300.0, 0.11), 0.04 * k, 0.9)
        m.add(kit.woodblock(r.uniform(1700.0, 2500.0), 0.5 - 0.05 * k, 0.05), 0.02 + 0.04 * k, 0.5)
    m.add(kit.music_box(note("D6"), 0.8, 0.4), 0.0, 0.45)
    return m.x


@sound(0.85)
def drum(r):
    m = Mix(0.7, r)
    m.add(kit.toy_tom(r, 84.0, 1.0, 0.65), 0.0, 1.0)
    m.add(kit.tin_drum(r, 0.9), 0.0, 0.7)
    m.add(kit.tin_drum(r, 0.4), 0.09, 0.4)
    return m.x


@sound(0.55)
def scissors(r):
    """Snip: the pinking shears."""
    m = Mix(0.24, r)
    m.add(kit.snip(r, 1.0), 0.0, 0.9)
    m.add(kit.tick(r, 3100.0, 0.7), 0.05, 0.4)
    return m.x


@sound(0.45)
def pins(r):
    """A handful of pins."""
    m = Mix(0.2, r)
    for k in range(3):
        m.add(kit.tick(r, 3600.0 + 500.0 * k, 0.9), 0.022 * k, 0.8)
    t = kit.axis(0.09)
    m.add(band(r.standard_normal(len(t)), 3000.0, 9000.0) * envelope(t, 0.004, 0.02), 0.0, 0.35)
    return m.x


@sound(0.6)
def hanger(r):
    """The hanger spins through the air."""
    m = Mix(0.5, r)
    t = kit.axis(0.45)
    m.add(band(r.standard_normal(len(t)), 600.0, 2600.0) * (0.5 + 0.5 * np.sin(TAU * 11.0 * t)) * gate(t, 0.02, 0.3, 0.12), 0.0, 0.7)
    m.add(kit.woodblock(980.0, 0.7), 0.0, 0.6)
    return m.x


@sound(0.75)
def horn(r):
    """The party horn."""
    m = Mix(0.6, r)
    m.add(kit.kazoo(r, note("G4"), 0.42, 1.0, note("D4")), 0.0, 0.9)
    m.add(kit.kazoo(r, note("D5"), 0.36, 0.6, note("A4")), 0.02, 0.5)
    return m.x


@sound(0.7)
def baby_pop(r):
    """The last-instant dodge of the baby sock: a big party popper."""
    m = Mix(0.6, r)
    t = kit.axis(0.45)
    m.add(tone(320.0 + 900.0 * t / 0.45, t) * envelope(t, 0.002, 0.07), 0.0, 0.7)
    m.add(band(r.standard_normal(len(t)), 300.0, 3800.0) * envelope(t, 0.002, 0.09), 0.02, 0.9)
    m.add(kit.tick(r, 2900.0, 0.8), 0.12, 0.4)
    m.add(kit.tick(r, 3500.0, 0.8), 0.19, 0.3)
    return m.x


@sound(0.6)
def slime(r):
    """Splat."""
    m = Mix(0.4, r)
    t = kit.axis(0.3)
    m.add(tone(210.0 - 120.0 * t / 0.3, t) * (0.5 + 0.5 * np.sin(TAU * 27.0 * t)) * envelope(t, 0.004, 0.08), 0.0, 0.8)
    m.add(band(r.standard_normal(len(t)), 250.0, 1700.0) * envelope(t, 0.006, 0.05), 0.0, 0.8)
    return m.x


@sound(0.55)
def tape(r):
    """The tape measure: it runs out with a buzz and snaps back."""
    m = Mix(0.42, r)
    for k in range(9):
        m.add(kit.tick(r, 1500.0 + 190.0 * k, 0.7), 0.011 * k, 0.5)
    t = kit.axis(0.1)
    m.add(band(r.standard_normal(len(t)), 900.0, 5200.0) * (0.4 + t / 0.1), 0.0, 0.35)
    m.add(kit.woodblock(1500.0, 1.0), 0.17, 0.8)
    m.add(kit.snip(r, 0.7), 0.175, 0.5)
    return m.x


@sound(0.5)
def marbles(r):
    """Glass marbles knock on each other and roll away."""
    m = Mix(0.5, r)
    for at, pitch, level in ((0.0, 2350.0, 1.0), (0.05, 2790.0, 0.8), (0.12, 2540.0, 0.6), (0.2, 3010.0, 0.35)):
        t = kit.axis(0.09)
        m.add((tone(pitch + 0.0 * t, t) + 0.4 * tone(pitch * 2.73 + 0.0 * t, t)) * envelope(t, 0.001, 0.018), at, level)
    t = kit.axis(0.4)
    m.add(band(r.standard_normal(len(t)), 160.0, 620.0) * (0.55 + 0.45 * np.sin(TAU * 19.0 * t)) * gate(t, 0.02, 0.22, 0.15), 0.05, 0.6)
    return m.x


@sound(0.6)
def music_box(r):
    """The lid opens: five notes of a small waltz."""
    m = Mix(1.0, r)
    m.add(kit.woodblock(620.0, 0.5), 0.0, 0.4)
    for k, name in enumerate(("D6", "A5", "F#5", "A5", "D6")):
        m.add(kit.music_box(note(name), 0.9, 0.7), 0.05 + 0.13 * k, 0.8)
    return m.room(0.4, 0.12).x


@sound(0.5)
def water(r):
    """A squirt of the water gun: the trigger and a long hiss with bubbles."""
    m = Mix(0.9, r)
    m.add(kit.tick(r, 1300.0, 0.8), 0.0, 0.5)
    t = kit.axis(0.8)
    m.add(band(r.standard_normal(len(t)), 1100.0, 5200.0) * (0.75 + 0.25 * np.sin(TAU * 13.0 * t)) * gate(t, 0.02, 0.45, 0.3), 0.02, 0.6)
    for k in range(8):
        s = kit.axis(0.05)
        m.add(tone(420.0 + 900.0 * s / 0.05 + r.uniform(-90.0, 160.0), s) * envelope(s, 0.004, 0.014), 0.05 + 0.085 * k, 0.45)
    return m.x


@sound(0.4)
def fire(r):
    m = Mix(0.5, r)
    t = kit.axis(0.45)
    m.add(band(r.standard_normal(len(t)), 180.0, 1500.0) * envelope(t, 0.06, 0.13), 0.0, 1.0)
    for k in range(5):
        s = kit.axis(0.02)
        m.add(band(r.standard_normal(len(s)), 1800.0, 6000.0) * envelope(s, 0.001, 0.004), float(r.uniform(0.03, 0.33)), 0.8)
    return m.x


@sound(0.7)
def weapon_crit(r):
    m = Mix(0.4, r)
    m.add(kit.xylophone(note("D6"), 1.0, 0.34), 0.0, 0.8)
    m.add(kit.xylophone(note("A6"), 0.9, 0.3), 0.025, 0.7)
    m.add(kit.triangle(r, 0.9), 0.0, 0.5)
    t = kit.axis(0.05)
    m.add(band(r.standard_normal(len(t)), 2200.0, 8000.0) * envelope(t, 0.001, 0.012), 0.0, 0.6)
    return m.x


# --- The Truques ---

def whoosh(r, seconds, low, high, peak=0.5):
    t = kit.axis(seconds)
    u = t / seconds
    shape = np.where(u < peak, u / peak, (1.0 - u) / (1.0 - peak))
    return band(kit.noise(r, seconds), low, high) * np.clip(shape, 0.0, 1.0) ** 1.6


@sound(0.7)
def trick_stink(r):
    """A squeezed cushion and a cloud that goes out."""
    m = Mix(0.95, r)
    t = kit.axis(0.42)
    wobble = 1.0 + 0.18 * np.sign(np.sin(TAU * 33.0 * t))
    m.add(kit.soft_clip(tone((92.0 + 46.0 * np.exp(-t * 7.0)) * wobble, t), 3.0) * gate(t, 0.02, 0.28, 0.12), 0.0, 0.7)
    m.add(whoosh(r, 0.8, 300.0, 2100.0, 0.3), 0.1, 1.1)
    return m.room(0.5, 0.14).x


@sound(0.75)
def trick_stretch(r):
    """Rubber that stretches, twangs and lands."""
    m = Mix(0.85, r)
    m.add(kit.cuica(180.0, 620.0, 0.16, 1.0), 0.0, 0.7)
    m.add(kit.spring(210.0, 0.5, 1.0), 0.13, 0.6)
    m.add(whoosh(r, 0.26, 700.0, 4200.0, 0.7), 0.1, 0.8)
    m.add(kit.toy_tom(r, 82.0, 1.0, 0.5), 0.36, 1.0)
    return m.room(0.5, 0.15).x


@sound(0.85)
def trick_order(r):
    """A bugle call and a roll: the whole crew charges."""
    m = Mix(1.35, r)
    for at, name, length in ((0.0, "A4", 0.09), (0.11, "A4", 0.09), (0.22, "D5", 0.34)):
        m.add(kit.kazoo(r, note(name), length, 1.0), at, 0.55)
        m.add(kit.brass(r, note(name), length, 1.0, 0.02), at, 0.4)
    for k in range(9):
        m.add(kit.tin_drum(r, 0.45 + 0.06 * k), 0.2 + 0.055 * k, 0.4)
    for k in range(7):
        m.add(kit.toy_tom(r, 96.0 + 10.0 * (k % 3), 0.8, 0.3), 0.42 + 0.09 * k, 0.55)
    return m.room(0.7, 0.18).x


@sound(0.8)
def trick_dig(r):
    """Bricks that click into a wall."""
    m = Mix(0.9, r)
    for k in range(8):
        m.add(kit.woodblock(300.0 + 46.0 * k, 0.9, 0.12), 0.045 * k, 0.8)
        m.add(kit.tick(r, 1500.0 + 90.0 * k, 0.9), 0.045 * k + 0.008, 0.5)
    m.add(kit.toy_tom(r, 70.0, 1.0, 0.7), 0.37, 1.0)
    m.add(kit.tin_drum(r, 0.9), 0.37, 0.4)
    return m.room(0.5, 0.15).x


@sound(0.75)
def trick_yank(r):
    """Every thread around is pulled at once."""
    m = Mix(0.85, r)
    m.add(whoosh(r, 0.34, 500.0, 5200.0, 0.85)[::1], 0.0, 1.0)
    for k, name in enumerate(("D5", "A4", "F4", "D4", "A3")):
        m.add(kit.pluck(r, note(name), 0.4, 0.9, 0.985), 0.03 * k, 0.4)
    m.add(kit.cuica(640.0, 190.0, 0.22, 1.0), 0.12, 0.5)
    m.add(kit.toy_tom(r, 74.0, 1.0, 0.6), 0.32, 1.0)
    return m.room(0.6, 0.17).x


@sound(0.6)
def trick_unravel(r):
    """A stitch comes loose: a zip and a string that sings."""
    m = Mix(0.8, r)
    t = kit.axis(0.3)
    teeth = 0.5 + 0.5 * np.sign(np.sin(TAU * np.cumsum(60.0 + 260.0 * t / 0.3) / RATE))
    m.add(band(kit.noise(r, 0.3) * teeth, 1400.0, 6000.0) * gate(t, 0.02, 0.22, 0.06), 0.0, 0.7)
    for k, name in enumerate(("A4", "D5", "F5", "A5")):
        m.add(kit.pluck(r, note(name), 0.5, 0.7, 0.99), 0.06 + 0.06 * k, 0.45)
    return m.room(0.6, 0.2).x


@sound(0.6)
def trick_tumble(r):
    """A little roll: up and over."""
    m = Mix(0.5, r)
    m.add(kit.squeaker(520.0, 1050.0, 0.14, 1.0), 0.0, 0.5)
    m.add(whoosh(r, 0.32, 600.0, 3600.0, 0.4), 0.02, 0.8)
    m.add(kit.woodblock(420.0, 0.8), 0.3, 0.7)
    return m.room(0.3, 0.12).x


@sound(0.65)
def trick_lob(r):
    """The dummy flies away and starts to cry."""
    m = Mix(1.2, r)
    m.add(kit.squeaker(380.0, 900.0, 0.2, 1.0), 0.0, 0.6)
    m.add(whoosh(r, 0.3, 500.0, 2800.0), 0.05, 0.6)
    for k in range(3):
        t = kit.axis(0.24)
        pitch = 620.0 + 190.0 * np.sin(np.pi * t / 0.24)
        m.add(voice(r, pitch, t, ((950.0, 220.0, 1.0), (2500.0, 420.0, 0.5)), 0.01) * gate(t, 0.03, 0.14, 0.07), 0.36 + 0.27 * k, 0.45)
    return m.room(0.4, 0.14).x


@sound(0.42)
def trick_ready(r):
    """The Truque is back: one spool click and two small notes."""
    m = Mix(0.4, r)
    m.add(kit.tick(r, 2100.0, 0.7), 0.0, 0.5)
    m.add(kit.xylophone(note("A5"), 0.7, 0.25), 0.02, 0.7)
    m.add(kit.xylophone(note("E6"), 0.8, 0.3), 0.075, 0.7)
    return m.x


# --- The Relógio and the Badaladas ---

def big_bell(r, freq, seconds=2.6, power=1.0):
    """The bell of the wall clock: inharmonic partials that beat."""
    t = kit.axis(seconds)
    x = np.zeros_like(t)
    for ratio, level, decay in ((0.5, 0.8, 1.3), (1.0, 1.0, 1.0), (1.19, 0.6, 0.8), (1.5, 0.4, 0.6), (2.0, 0.6, 0.5), (2.74, 0.3, 0.3), (3.76, 0.2, 0.2), (5.4, 0.12, 0.1)):
        for detune in (0.9985, 1.0015):
            x += 0.5 * level * tone(freq * ratio * detune, t) * np.exp(-t / decay)
    return x * envelope(t, 0.002, seconds) * power


@sound(0.4)
def clock_tick(r):
    """One more mark of the clock."""
    m = Mix(0.3, r)
    m.add(kit.tick(r, 1750.0, 1.0), 0.0, 0.9)
    m.add(kit.woodblock(980.0, 0.6, 0.1), 0.0, 0.5)
    m.add(kit.music_box(note("D6"), 0.5, 0.3), 0.01, 0.35)
    return m.x


@sound(0.7)
def clock_ready(r):
    """Midnight: the clock is full."""
    m = Mix(1.7, r)
    m.add(kit.ratchet(r, 0.24, 26.0, 46.0), 0.0, 0.5)
    for k, name in enumerate(("D5", "A5", "D6")):
        m.add(kit.music_box(note(name), 1.0, 1.1), 0.2 + 0.11 * k, 0.7)
    m.add(big_bell(r, note("D4"), 1.3), 0.42, 0.55)
    return m.room(0.9, 0.24).x


@sound(0.95)
def midnight_bell(r):
    """The Badalada rings: two strokes that shake the whole room."""
    m = Mix(3.4, r)
    m.add(kit.toy_tom(r, 52.0, 1.0, 1.4), 0.0, 1.1)
    m.add(big_bell(r, note("D3"), 3.2), 0.0, 1.0)
    m.add(big_bell(r, note("D3"), 2.5), 0.78, 0.7)
    m.add(kit.choir(r, note("D3"), 1.7, 0.8, "o", 5, 0.2, 0.9, 12.0), 0.1, 0.35)
    m.add(kit.choir(r, note("A3"), 1.7, 0.8, "o", 5, 0.2, 0.9, 12.0), 0.1, 0.3)
    return m.room(2.0, 0.36, 90.0, 4200.0).x


@sound(0.8)
def chime_giant(r):
    """Springs that grow and a very deep step."""
    m = Mix(1.5, r)
    for k in range(4):
        m.add(kit.cuica(130.0 + 60.0 * k, 260.0 + 120.0 * k, 0.2, 1.0), 0.14 * k, 0.5)
    m.add(kit.spring(90.0, 0.8, 1.0), 0.5, 0.6)
    m.add(kit.toy_tom(r, 46.0, 1.0, 1.0), 0.62, 1.2)
    return m.room(0.8, 0.2).x


@sound(0.8)
def chime_parade(r):
    """The band of the tin soldiers strikes up."""
    m = Mix(1.9, r)
    for k in range(14):
        m.add(kit.tin_drum(r, 0.4 + 0.045 * k), 0.045 * k, 0.4)
    for at, name in ((0.64, "D4"), (0.86, "F4"), (1.08, "A4"), (1.3, "D5")):
        m.add(kit.brass(r, note(name), 0.18 if name != "D5" else 0.4, 1.0, 0.02), at, 0.5)
        m.add(kit.kazoo(r, note(name) * 2.0, 0.16, 0.8), at, 0.2)
        m.add(kit.toy_tom(r, 78.0, 1.0, 0.4), at, 0.8)
    return m.room(0.9, 0.2).x


@sound(0.65)
def march(r):
    """Tin boots, all together."""
    m = Mix(0.34, r)
    for k in range(5):
        m.add(kit.woodblock(r.uniform(260.0, 420.0), 0.7, 0.08), r.uniform(0.0, 0.025), 0.4)
    m.add(kit.tin_drum(r, 0.8), 0.0, 0.5)
    m.add(kit.tin_drum(r, 0.4), 0.17, 0.4)
    m.add(kit.toy_tom(r, 88.0, 0.8, 0.3), 0.0, 0.7)
    return m.room(0.3, 0.12).x


@sound(0.75)
def chime_freeze(r):
    """The pendulum slows down and stops; frost."""
    m = Mix(2.0, r)
    when, gap = 0.0, 0.07
    for k in range(6):
        m.add(kit.tick(r, 2300.0 - 260.0 * k, 1.0), when, 0.8)
        when += gap
        gap *= 1.45
    for k, name in enumerate(("D7", "A6", "F6", "E6", "D6")):
        m.add(kit.music_box(note(name), 0.7, 1.4), 0.3 + 0.12 * k, 0.4)
    t = kit.axis(1.2)
    m.add(band(kit.noise(r, 1.2), 5200.0, 12000.0) * envelope(t, 0.25, 0.4), 0.25, 0.4)
    return m.room(1.4, 0.32).x


@sound(0.8)
def chime_tantrum(r):
    """Waaaah."""
    m = Mix(1.5, r)
    t = kit.axis(1.1)
    pitch = 300.0 + 210.0 * np.clip(t / 0.25, 0.0, 1.0) + 22.0 * np.sin(TAU * 6.5 * t)
    m.add(voice(r, pitch, t, ((900.0, 260.0, 1.0), (1500.0, 260.0, 0.7), (2900.0, 420.0, 0.4)), 0.035) * gate(t, 0.05, 0.75, 0.3), 0.0, 1.0)
    m.add(kit.toy_tom(r, 50.0, 1.0, 0.9), 0.05, 0.9)
    return m.room(0.7, 0.18).x


@sound(0.85)
def stomp(r):
    """A giant sock comes down: cloth, floor and everything on the shelf."""
    m = Mix(0.95, r)
    m.add(kit.toy_tom(r, 44.0, 1.0, 0.9), 0.0, 1.3)
    t = kit.axis(0.16)
    m.add(band(kit.noise(r, 0.16), 90.0, 900.0) * envelope(t, 0.002, 0.04), 0.0, 1.2)
    for k in range(5):
        m.add(kit.woodblock(r.uniform(500.0, 1100.0), 0.5, 0.1), 0.09 + r.uniform(0.0, 0.22), 0.3)
    return m.room(0.6, 0.18).x


@sound(0.75)
def chime_washer(r):
    """Water, and a drum that starts to turn."""
    m = Mix(2.4, r)
    t = kit.axis(2.2)
    turning = 0.5 + 0.5 * np.sin(TAU * np.cumsum(1.6 + 3.2 * t / 2.2) / RATE)
    m.add(band(kit.noise(r, 2.2), 220.0, 1700.0) * (0.35 + 0.65 * turning) * gate(t, 0.2, 1.5, 0.5), 0.0, 1.2)
    for k in range(16):
        b = kit.axis(0.09)
        m.add(tone(r.uniform(260.0, 700.0) * (1.0 + 1.6 * (b / 0.09) ** 2), b) * envelope(b, 0.015, 0.03), r.uniform(0.1, 2.0), 0.35)
    m.add(kit.toy_tom(r, 58.0, 1.0, 0.8), 0.0, 0.9)
    return m.room(0.9, 0.22).x


@sound(0.8)
def chime_chest(r):
    """The lid creaks, the chest tips over."""
    m = Mix(1.7, r)
    m.add(kit.ratchet(r, 0.4, 14.0, 34.0), 0.0, 0.5)
    m.add(kit.cuica(240.0, 420.0, 0.34, 0.8), 0.05, 0.35)
    for k in range(13):
        m.add(kit.woodblock(r.uniform(320.0, 1300.0), r.uniform(0.5, 1.0), 0.12), 0.42 + 0.055 * k + r.uniform(0.0, 0.03), 0.5)
    for k in range(4):
        m.add(kit.squeaker(r.uniform(500.0, 900.0), r.uniform(700.0, 1300.0), 0.1), 0.6 + 0.2 * k, 0.25)
    m.add(kit.toy_tom(r, 64.0, 1.0, 0.8), 0.42, 0.9)
    return m.room(0.7, 0.2).x


@sound(0.5)
def toy_drop(r):
    """A toy lands and is glad about it."""
    m = Mix(0.36, r)
    m.add(kit.toy_tom(r, 120.0, 0.8, 0.2), 0.0, 0.8)
    m.add(kit.woodblock(r.uniform(500.0, 800.0), 0.8, 0.1), 0.004, 0.6)
    m.add(kit.squeaker(600.0, 1100.0, 0.1), 0.05, 0.35)
    return m.x


@sound(0.8)
def chime_lights(r):
    """A switch, a hum and the morning before its time."""
    m = Mix(2.2, r)
    m.add(kit.tick(r, 900.0, 1.0), 0.0, 1.0)
    m.add(kit.woodblock(360.0, 1.0, 0.08), 0.0, 0.8)
    for k, name in enumerate(("D4", "F#4", "A4", "D5", "F#5", "A5")):
        m.add(kit.choir(r, note(name), 1.2, 0.8, "a", 4, 0.12, 0.7, 10.0), 0.05, 0.24)
        m.add(kit.music_box(note(name) * 2.0, 0.9, 1.5), 0.06 + 0.04 * k, 0.35)
    return m.room(1.3, 0.3).x


@sound(0.8)
def chime_cat(r):
    """Miaaau, from very high up."""
    m = Mix(1.4, r)
    t = kit.axis(0.95)
    u = t / 0.95
    pitch = 330.0 + 300.0 * np.sin(np.pi * np.clip(u * 1.1, 0.0, 1.0)) ** 0.8
    x = np.zeros_like(t)
    for first, second, share in ((420.0, 2300.0, 1.0 - u), (950.0, 1500.0, u)):
        x += share * voice(r, pitch, t, ((first, 180.0, 1.0), (second, 320.0, 0.6), (3100.0, 400.0, 0.2)), 0.012)
    m.add(x * gate(t, 0.08, 0.6, 0.3), 0.0, 1.0)
    return m.room(0.9, 0.24).x


@sound(0.85)
def cat_swipe(r):
    """The paw crosses the room."""
    m = Mix(1.1, r)
    m.add(whoosh(r, 0.9, 120.0, 1500.0, 0.5), 0.0, 1.5)
    m.add(whoosh(r, 0.6, 900.0, 4200.0, 0.6), 0.15, 0.5)
    m.add(kit.toy_tom(r, 42.0, 1.0, 0.8), 0.12, 1.1)
    for k in range(6):
        m.add(kit.woodblock(r.uniform(380.0, 1000.0), 0.7, 0.1), 0.35 + r.uniform(0.0, 0.4), 0.35)
    return m.room(0.7, 0.2).x


# --- The Mesa de Costura ---

@sound(0.5)
def golden_thread(r):
    """A Linha Dourada: a string that shines."""
    m = Mix(1.2, r)
    for k, name in enumerate(("D5", "A5", "D6", "F#6", "A6")):
        m.add(kit.pluck(r, note(name), 0.8, 0.8, 0.995), 0.05 * k, 0.5)
        m.add(kit.music_box(note(name), 0.7, 0.9), 0.05 * k, 0.45)
    return m.room(1.0, 0.3).x


@sound(0.6)
def sew_stitch(r):
    """The needle goes in, the thread runs through."""
    m = Mix(0.5, r)
    m.add(kit.woodblock(1300.0, 0.7, 0.06), 0.0, 0.7)
    t = kit.axis(0.24)
    m.add(band(kit.noise(r, 0.24) * (0.5 + 0.5 * np.sin(TAU * (90.0 + 420.0 * t) * t)), 1500.0, 6500.0) * gate(t, 0.02, 0.15, 0.07), 0.03, 0.9)
    m.add(kit.pluck(r, note("A5"), 0.3, 0.8, 0.98), 0.2, 0.6)
    return m.room(0.3, 0.12).x


@sound(0.7)
def sew_fright(r):
    """Hic! It was not dead, only asleep."""
    m = Mix(0.7, r)
    m.add(kit.squeaker(420.0, 1350.0, 0.2, 1.0), 0.0, 0.8)
    m.add(kit.spring(260.0, 0.5, 0.9), 0.08, 0.5)
    m.add(kit.toy_tom(r, 90.0, 0.9, 0.4), 0.0, 0.7)
    return m.room(0.4, 0.16).x


@sound(0.8)
def sew_awake(r):
    """It opens its eyes: a proud little fanfare."""
    m = Mix(2.4, r)
    for at, names in ((0.0, ("D4", "A4")), (0.16, ("F#4", "D5")), (0.32, ("D5", "F#5", "A4"))):
        for name in names:
            m.add(kit.kazoo(r, note(name), 0.12 if at < 0.3 else 0.8, 1.0), at, 0.26)
            m.add(kit.melodica(r, note(name), 0.14 if at < 0.3 else 0.9, 1.0), at, 0.26)
        m.add(kit.toy_tom(r, 80.0, 1.0, 0.5), at, 0.7)
    for k, name in enumerate(("D5", "F#5", "A5", "D6", "F#6", "A6")):
        m.add(kit.xylophone(note(name), 0.95), 0.34 + 0.055 * k, 0.4)
        m.add(kit.music_box(note(name), 0.8, 1.2), 0.36 + 0.055 * k, 0.3)
    m.add(kit.bell(note("D6"), 0.5, 0.5, 1.2), 0.32, 0.2)
    return m.room(1.2, 0.26).x


@sound(0.7)
def patchwork_fall(r):
    """The seams burst and four toys roll out."""
    m = Mix(1.0, r)
    t = kit.axis(0.3)
    m.add(band(kit.noise(r, 0.3), 800.0, 5200.0) * (0.4 + 0.6 * np.abs(np.sin(TAU * 48.0 * t))) * gate(t, 0.004, 0.2, 0.09), 0.0, 1.0)
    m.add(kit.squeaker(900.0, 260.0, 0.4, 1.0), 0.05, 0.6)
    for k in range(4):
        m.add(kit.woodblock(r.uniform(420.0, 900.0), 0.9, 0.1), 0.28 + 0.09 * k, 0.6)
    return m.room(0.5, 0.16).x


@sound(0.75)
def big_toy(r):
    """Three toys became a Grandao: a sewing machine, a jump and a heavy landing."""
    m = Mix(1.0, r)
    for k in range(6):
        m.add(kit.tick(r, 1700.0, 0.8), 0.028 * k, 0.5)
    m.add(kit.spring(180.0, 0.45, 1.0), 0.12, 0.6)
    for k, name in enumerate(("D4", "A4", "D5")):
        m.add(kit.xylophone(note(name), 0.95), 0.1 + 0.07 * k, 0.7)
    m.add(kit.toy_tom(r, 62.0, 1.0, 0.8), 0.42, 1.2)
    m.add(kit.kazoo(r, note("D4"), 0.22, 1.0), 0.42, 0.35)
    return m.room(0.6, 0.18).x


@sound(0.65)
def cry_frog_bomb(r):
    """A croak with its mouth full, and the splat."""
    m = Mix(0.7, r)
    t = kit.axis(0.22)
    m.add(voice(r, 120.0 + 50.0 * np.sin(np.pi * t / 0.22), t, ((420.0, 130.0, 1.0), (1100.0, 200.0, 0.5)), 0.3) * (0.5 + 0.5 * np.sign(np.sin(TAU * 38.0 * t))) * gate(t, 0.02, 0.13, 0.07), 0.0, 0.8)
    m.add(kit.toy_tom(r, 105.0, 1.0, 0.3), 0.14, 0.9)
    m.add(whoosh(r, 0.3, 350.0, 1900.0, 0.15), 0.14, 1.2)
    return m.room(0.35, 0.12).x


@sound(0.6)
def cry_pterodactyl(r):
    """A screech of paper and plastic."""
    m = Mix(0.75, r)
    t = kit.axis(0.42)
    pitch = np.interp(t, (0.0, 0.08, 0.42), (700.0, 1350.0, 620.0)) * (1.0 + 0.05 * np.sin(TAU * 31.0 * t))
    m.add(voice(r, pitch, t, ((1300.0, 300.0, 1.0), (2900.0, 500.0, 0.6)), 0.1) * gate(t, 0.02, 0.24, 0.14), 0.0, 0.8)
    m.add(whoosh(r, 0.5, 400.0, 3000.0, 0.3), 0.05, 0.8)
    return m.room(0.6, 0.2).x


@sound(0.65)
def cry_helicopter(r):
    """The rotor of a toy, faster and faster."""
    m = Mix(1.5, r)
    at, gap = 0.0, 0.11
    while at < 1.15:
        m.add(whoosh(r, 0.09, 220.0, 2600.0, 0.3), at, 1.0)
        m.add(kit.toy_tom(r, 120.0, 0.6, 0.12), at, 0.45)
        at += gap
        gap = max(gap * 0.93, 0.05)
    m.add(kit.squeaker(380.0, 820.0, 0.9, 1.0), 0.1, 0.2)
    return m.room(0.4, 0.12).x


@sound(0.62)
def cry_disco(r):
    """One stab of the band: drum, clap, cymbal and an organ of toy."""
    m = Mix(0.7, r)
    m.add(kit.toy_tom(r, 74.0, 1.0, 0.5), 0.0, 1.0)
    m.add(kit.clap(r, 1.0), 0.0, 0.6)
    m.add(kit.triangle(r, 0.8), 0.0, 0.35)
    for name in ("D4", "F4", "A4", "C5"):
        m.add(kit.melodica(r, note(name), 0.16, 1.0, 0.01), 0.0, 0.3)
    return m.room(0.5, 0.18).x


@sound(0.85)
def cry_king(r):
    """A roar twice its size, between two cymbals."""
    m = Mix(1.5, r)
    t = kit.axis(0.95)
    pitch = np.interp(t, (0.0, 0.15, 0.95), (150.0, 240.0, 95.0)) + 7.0 * np.sin(TAU * 17.0 * t)
    m.add(kit.soft_clip(voice(r, pitch, t, ((520.0, 150.0, 1.0), (1250.0, 260.0, 0.8), (2600.0, 400.0, 0.3)), 0.35), 2.2) * gate(t, 0.05, 0.6, 0.3), 0.0, 0.8)
    for at in (0.0, 0.34):
        t2 = kit.axis(0.8)
        m.add(band(kit.noise(r, 0.8), 3200.0, 11000.0) * envelope(t2, 0.002, 0.2), at, 0.8)
        m.add(kit.bell(520.0, 0.8, 0.25), at, 0.25)
    m.add(kit.toy_tom(r, 60.0, 1.0, 0.8), 0.0, 1.0)
    return m.room(0.9, 0.22).x


@sound(0.8)
def cry_frogmobile(r):
    """Boing, croak, crash."""
    m = Mix(0.9, r)
    m.add(kit.toy_tom(r, 58.0, 1.0, 0.7), 0.0, 1.2)
    t = kit.axis(0.3)
    m.add(band(kit.noise(r, 0.3), 200.0, 2600.0) * envelope(t, 0.002, 0.06), 0.0, 1.2)
    m.add(kit.spring(150.0, 0.6, 1.0), 0.06, 0.6)
    for k in range(5):
        m.add(kit.woodblock(r.uniform(500.0, 1300.0), 0.8, 0.1), 0.05 + 0.05 * k, 0.4)
    return m.room(0.5, 0.16).x


@sound(0.75)
def cry_dino_turbo(r):
    """An engine with teeth."""
    m = Mix(1.2, r)
    t = kit.axis(0.95)
    pitch = np.interp(t, (0.0, 0.5, 0.95), (70.0, 210.0, 170.0))
    engine = np.sign(tone(pitch, t)) * 0.5 + tone(pitch * 0.5, t) * 0.6
    m.add(band(kit.soft_clip(engine, 2.0), 60.0, 1800.0) * gate(t, 0.04, 0.62, 0.28), 0.0, 0.6)
    m.add(voice(r, pitch * 1.6, t, ((600.0, 160.0, 1.0), (1500.0, 260.0, 0.6)), 0.3) * gate(t, 0.05, 0.4, 0.2), 0.0, 0.5)
    m.add(whoosh(r, 0.9, 400.0, 4200.0, 0.35), 0.05, 0.8)
    return m.room(0.5, 0.14).x


# --- The powers of the socks ---

@sound(0.55)
def baby_rattle(r):
    """The mark turned golden: a short baby rattle."""
    m = Mix(0.34, r)
    for k in range(5):
        m.add(kit.shaker(r, 1.0, 5200.0, 0.06), 0.045 * k, 0.8 if k % 2 == 0 else 0.5)
        m.add(kit.woodblock(1700.0 + 260.0 * (k % 2), 0.7, 0.05), 0.045 * k, 0.45)
    return m.x


@sound(0.7)
def balloon_burst(r):
    """Bubblegum: it swells and goes POP."""
    m = Mix(0.7, r)
    t = kit.axis(0.14)
    m.add(tone(240.0 + 620.0 * (t / 0.14) ** 2, t) * gate(t, 0.02, 0.1, 0.02), 0.0, 0.35)
    m.add(band(r.standard_normal(len(t)), 500.0, 7000.0) * envelope(t, 0.001, 0.018), 0.13, 1.2)
    m.add(kit.toy_tom(r, 120.0, 0.9, 0.3), 0.13, 0.9)
    for k in range(5):
        m.add(kit.xylophone(note(("G5", "B5", "D6", "G6", "B6")[k]), 0.5, 0.3), 0.17 + 0.03 * k, 0.32)
    return m.room(0.3, 0.12).x


@sound(0.4)
def dodge_tic(r):
    """The other socks: a small tic, like the clock that winds."""
    m = Mix(0.12, r)
    m.add(kit.tick(r, 2700.0, 1.0), 0.0, 0.9)
    m.add(kit.xylophone(note("E6"), 0.4, 0.1), 0.0, 0.3)
    return m.x


@sound(0.4)
def thread_sews(r):
    """A thread arrives and pulls a hole together."""
    m = Mix(0.26, r)
    m.add(kit.pluck(r, note("E5"), 0.22, 0.8, 0.98), 0.0, 0.8)
    m.add(kit.pluck(r, note("B5"), 0.18, 0.8, 0.98), 0.05, 0.6)
    return m.x


@sound(0.55)
def heart_back(r):
    """A heart comes home."""
    m = Mix(0.5, r)
    m.add(kit.music_box(note("A5"), 0.9, 0.4), 0.0, 0.8)
    m.add(kit.music_box(note("E6"), 0.9, 0.4), 0.08, 0.8)
    return m.x


@sound(0.75)
def all_sewn(r):
    """All sewn up: the zip of the thread and a small fanfare."""
    m = Mix(1.2, r)
    t = kit.axis(0.25)
    m.add(band(kit.noise(r, 0.25), 1500.0, 7000.0) * gate(t, 0.02, 0.2, 0.03) * (0.4 + 0.6 * (np.sin(TAU * 46.0 * t) > 0.0)), 0.0, 0.5)
    for k, name in enumerate(("G5", "B5", "D6", "G6")):
        m.add(kit.music_box(note(name), 0.9, 0.8), 0.22 + 0.07 * k, 0.6)
        m.add(kit.xylophone(note(name), 0.8, 0.5), 0.22 + 0.07 * k, 0.4)
    m.add(kit.triangle(r, 0.8), 0.43, 0.4)
    return m.room(0.6, 0.2).x


@sound(0.75)
def bugle(r):
    """The toy bugle of a new rank: ta-ta-taa, with the tin drum."""
    m = Mix(1.2, r)
    for at, name, length in ((0.0, "G4", 0.1), (0.12, "C5", 0.1), (0.24, "E5", 0.12), (0.38, "G5", 0.45)):
        m.add(kit.brass(r, note(name), length, 0.9, 0.012), at, 0.7)
        m.add(kit.kazoo(r, note(name), length, 0.5), at, 0.22)
    for k in range(4):
        m.add(kit.tin_drum(r, 0.8), (0.0, 0.12, 0.24, 0.38)[k], 0.5)
    return m.room(0.4, 0.16).x


@sound(0.65)
def flag_fall(r):
    """The flag comes down: the bugle gives up."""
    m = Mix(0.8, r)
    m.add(kit.kazoo(r, note("D4"), 0.45, 0.9, note("G4")), 0.0, 0.8)
    m.add(whoosh(r, 0.4, 300.0, 2200.0, 0.3), 0.1, 0.5)
    m.add(kit.woodblock(520.0, 0.9), 0.5, 0.6)
    return m.x


@sound(0.65)
def patch_sewn(r):
    """A new patch: stitch, stitch, stitch, done."""
    m = Mix(0.75, r)
    for k in range(3):
        m.add(kit.woodblock(1200.0 + 160.0 * k, 0.7, 0.06), 0.09 * k, 0.6)
        m.add(kit.pluck(r, note(("C5", "E5", "G5")[k]), 0.3, 0.8, 0.985), 0.09 * k, 0.6)
    m.add(kit.music_box(note("C6"), 1.0, 0.45), 0.29, 0.8)
    return m.x


@sound(0.75)
def patch_holds(r):
    """The patch takes the blow: a soft thud, the cloth tears off and flaps away."""
    m = Mix(0.8, r)
    m.add(kit.toy_tom(r, 82.0, 1.0, 0.4), 0.0, 1.0)
    m.add(kit.spring(210.0, 0.4, 0.9), 0.02, 0.5)
    t = kit.axis(0.22)
    m.add(band(kit.noise(r, 0.22), 900.0, 6000.0) * gate(t, 0.01, 0.16, 0.05) * (0.3 + 0.7 * (np.sin(TAU * 70.0 * t) > 0.0)), 0.04, 0.9)
    m.add(whoosh(r, 0.4, 500.0, 3000.0, 0.3), 0.18, 0.6)
    m.add(kit.xylophone(note("E6"), 0.7, 0.3), 0.1, 0.4)
    return m.x


def main():
    os.makedirs(OUT, exist_ok=True)
    wanted = sys.argv[1:]
    for name, (make, gain) in SOUNDS.items():
        if wanted and name not in wanted:
            continue
        x = make(np.random.default_rng(zlib.crc32(name.encode())))
        x = band(x, 32.0, 15000.0, 1)
        x = x / (np.max(np.abs(x)) or 1.0) * gain
        edge = int(RATE * 0.012)
        x[-edge:] *= np.linspace(1.0, 0.0, edge)
        kit.write_wav(os.path.join(OUT, name + ".wav"), x)
        print("wrote %-22s %.2f s  rms %.3f" % (name, len(x) / RATE, float(np.sqrt(np.mean(x ** 2)))))


if __name__ == "__main__":
    main()
