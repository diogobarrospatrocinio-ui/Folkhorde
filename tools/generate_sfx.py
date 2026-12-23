#!/usr/bin/env python3
"""Renders the sound effects of Folkhorde into assets/audio/sfx/ (final set, Etapa 10).

Made with the instruments of audio_kit.py, in the key of the music (D), so that the bells of
the conversions and the drums of the hits belong to the same band. No samples, no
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


# --- The horde ---

@sound(0.55)
def conversion_bell(r):
    m = Mix(0.75, r)
    m.add(kit.bell(note("D6"), 0.9, 0.3, 0.7, ((1.0, 1.0), (2.0, 0.45), (2.99, 0.25), (4.2, 0.1))))
    m.add(kit.bell(note("A6"), 0.5, 0.22, 0.6, ((1.0, 1.0), (2.0, 0.3))), 0.055)
    m.add(kit.choir(r, note("A4"), 0.16, 0.5, "a", 3, 0.03, 0.2), 0.0, 0.35)
    return m.room(0.6, 0.22).x


@sound(0.88)
def purification_choir(r):
    m = Mix(2.9, r)
    for k, name in enumerate(("D3", "A3", "D4", "F#4", "A4", "D5")):
        m.add(kit.choir(r, note(name), 1.35, 0.9, "a", 4, 0.1, 0.95), 0.02 * k, 0.34)
    for k, name in enumerate(("D5", "F#5", "A5", "D6", "F#6", "A6")):
        m.add(kit.bell(note(name), 0.8, 0.45, 1.3, ((1.0, 1.0), (2.0, 0.4), (3.01, 0.2))), 0.05 + 0.07 * k, 0.34)
    m.add(kit.alfaia(r, note("D2"), 1.0, 1.0), 0.0, 0.55)
    return m.room(1.6, 0.4).x


@sound(0.5)
def hit(r):
    t = kit.axis(0.11)
    skin = tone(190.0 * (1.0 + 0.8 * np.exp(-t / 0.01)), t) * envelope(t, 0.0008, 0.022)
    wood = 0.5 * tone(620.0, t) * envelope(t, 0.0005, 0.008)
    return skin + wood + 0.9 * band(kit.noise(r, 0.11), 500.0, 3200.0) * envelope(t, 0.0008, 0.014)


@sound(0.5)
def death(r):
    t = kit.axis(0.28)
    pop = tone(90.0 + 470.0 * np.exp(-t * 17.0), t) * envelope(t, 0.002, 0.05)
    puff = band(kit.noise(r, 0.28), 350.0, 2200.0) * envelope(t, 0.012, 0.055)
    return pop + 0.9 * puff


@sound(0.42)
def luz_pickup(r):
    m = Mix(0.3, r)
    m.add(kit.bell(note("A6"), 0.8, 0.09, 0.25, ((1.0, 1.0), (2.0, 0.35))))
    m.add(kit.bell(note("D7"), 0.8, 0.1, 0.25, ((1.0, 1.0), (2.0, 0.25))), 0.045)
    return m.x


@sound(0.6)
def fusion(r):
    m = Mix(1.0, r)
    for k, name in enumerate(("D5", "F5", "A5", "D6")):
        m.add(kit.marimba(note(name), 0.9, 0.6), 0.075 * k, 0.8)
    m.add(kit.bell(note("D6"), 0.8, 0.35, 0.7), 0.225, 0.45)
    m.add(kit.choir(r, note("D4"), 0.35, 0.8, "a", 3, 0.08, 0.3), 0.18, 0.4)
    return m.room(0.7, 0.2).x


@sound(0.95)
def elite_fall(r):
    m = Mix(1.5, r)
    t = kit.axis(1.3)
    m.add(tone(34.0 + 62.0 * np.exp(-t * 5.0), t) * envelope(t, 0.003, 0.4), 0.0, 1.0)
    m.add(kit.alfaia(r, 62.0, 1.0, 1.1), 0.0, 0.9)
    m.add(band(kit.noise(r, 1.3), 180.0, 1500.0) * envelope(t, 0.002, 0.13), 0.0, 1.6)
    for k in range(7):
        m.add(kit.bell(r.uniform(250.0, 700.0), 0.5, 0.03, 0.12), 0.16 + 0.06 * k + r.uniform(0.0, 0.03), 0.16)
    return m.room(1.2, 0.3, 80.0, 2400.0).x


@sound(0.75)
def guardian_hurt(r):
    m = Mix(0.42, r)
    t = kit.axis(0.34)
    m.add(kit.alfaia(r, 92.0, 0.9, 0.35), 0.0, 0.9)
    m.add(tone(130.0 + 330.0 * np.exp(-t * 10.0), t) * envelope(t, 0.003, 0.08), 0.0, 0.7)
    m.add(band(kit.noise(r, 0.34), 700.0, 3600.0) * envelope(t, 0.001, 0.025), 0.0, 1.0)
    return m.x


# --- Bosses and the Cuca ---

@sound(0.9)
def boss_growl(r):
    t = kit.axis(1.5)
    pitch = 74.0 + 20.0 * np.sin(np.pi * t / 1.5) + 5.0 * np.sin(TAU * 7.0 * t)
    x = voice(r, pitch, t, ((330.0, 120.0, 1.0), (760.0, 180.0, 0.7), (1700.0, 350.0, 0.25)), 0.5)
    x = kit.soft_clip(x * (0.7 + 0.3 * np.sin(TAU * 26.0 * t)), 2.0)
    m = Mix(1.7, r).add((x + 0.5 * band(kit.noise(r, 1.5), 200.0, 1300.0)) * gate(t, 0.12, 0.95, 0.5))
    return m.room(1.0, 0.25, 120.0, 2600.0).x


@sound(0.75)
def boss_howl(r):
    t = kit.axis(1.9)
    rise = np.interp(t, (0.0, 0.35, 0.6, 1.3, 1.9), (300.0, 520.0, 610.0, 585.0, 380.0))
    pitch = rise * (1.0 + 0.012 * np.sin(TAU * 5.6 * t) * np.clip(t - 0.4, 0.0, 1.0))
    x = voice(r, pitch, t, ((600.0, 170.0, 1.0), (1150.0, 200.0, 0.35), (2500.0, 400.0, 0.08)), 0.02)
    m = Mix(2.4, r).add((x + 0.12 * band(kit.noise(r, 1.9), 500.0, 1800.0)) * gate(t, 0.22, 1.35, 0.5))
    return m.room(2.0, 0.42, 300.0, 3000.0).x


@sound(0.88)
def boss_joins(r):
    m = Mix(3.0, r)
    for k in range(5):
        m.add(kit.alfaia(r, note("A2"), 0.4 + 0.12 * k, 0.4), 0.07 * k, 0.6)
    for name, gain in (("D3", 0.3), ("A3", 0.24), ("D4", 0.22), ("F#4", 0.2), ("A4", 0.14)):
        m.add(kit.brass(r, note(name), 1.35, 1.0, 0.04), 0.36, gain)
        m.add(kit.choir(r, note(name), 1.5, 0.9, "a", 3, 0.08, 0.8), 0.36, gain * 1.2)
    m.add(kit.alfaia(r, note("D2"), 1.0, 1.2), 0.36, 1.0)
    for k, name in enumerate(("D6", "D6", "A5", "D6")):
        m.add(kit.bell(note(name), 0.8, 0.14, 0.4), 0.72 + 0.144 * k, 0.2)
    return m.room(1.6, 0.32).x


@sound(0.6)
def corrupt(r):
    t = kit.axis(0.7)
    pitch = 95.0 + 500.0 * np.exp(-t * 3.4)
    x = voice(r, pitch, t, ((420.0, 150.0, 1.0), (900.0, 200.0, 0.6)), 0.12) * gate(t, 0.06, 0.3, 0.35)
    ring = kit.bell(note("Eb5"), 0.7, 0.25, 0.7)[::-1] * 0.5
    return Mix(0.95, r).add(x).add(ring, 0.0, 0.5).room(0.7, 0.25).x


@sound(0.95)
def cauldron_break(r):
    m = Mix(1.5, r)
    t = kit.axis(1.2)
    m.add(kit.bell(187.0, 1.0, 0.5, 1.2, ((1.0, 1.0), (1.66, 0.7), (2.8, 0.5), (4.1, 0.35), (6.6, 0.2))), 0.0, 1.2)
    m.add(band(kit.noise(r, 1.2), 350.0, 2600.0) * envelope(np.maximum(t - 0.05, 0.0), 0.02, 0.2), 0.0, 1.8)
    m.add(kit.alfaia(r, 70.0, 1.0, 0.9), 0.0, 0.8)
    for k in range(9):
        m.add(tone(r.uniform(300.0, 900.0) * (1.0 + 1.5 * kit.axis(0.06) / 0.06), kit.axis(0.06)) * envelope(kit.axis(0.06), 0.01, 0.02), 0.2 + r.uniform(0.0, 0.6), 0.22)
    return m.room(1.2, 0.3).x


@sound(0.9)
def mirror_rise(r):
    t = kit.axis(2.5)
    m = Mix(3.0, r)
    swell = np.clip(t / 1.5, 0.0, 1.0) ** 1.7 * gate(t, 0.05, 1.75, 0.7)
    for name in ("D3", "Eb3", "A3", "Bb3", "D4"):
        # 2.2 s and its release are exactly as long as the swell.
        m.add(kit.choir(r, note(name), 2.2, 1.0, "o", 4, 0.4, 0.3, 22.0)[: len(t)] * swell, 0.0, 0.4)
    m.add(tone(36.0 + 30.0 * t / 2.5, t) * swell, 0.0, 0.8)
    m.add(band(kit.noise(r, 2.5), 1200.0, 6000.0) * swell ** 2, 0.0, 0.5)
    for k in range(10):
        m.add(kit.alfaia(r, note("A2"), 0.25 + 0.07 * k, 0.4), 0.55 + 1.0 * (k / 10.0) ** 0.8, 0.5)
    m.add(kit.alfaia(r, note("D2"), 1.0, 1.0), 1.62, 1.0)
    return m.room(1.4, 0.3).x


@sound(0.68)
def cuca_voice(r):
    """She does not speak a language: five croaked syllables."""
    m = Mix(1.15, r)
    shapes = (((430.0, 110.0, 1.0), (1050.0, 160.0, 0.7), (2500.0, 300.0, 0.3)), ((760.0, 130.0, 1.0), (1300.0, 180.0, 0.7), (2700.0, 300.0, 0.3)), ((340.0, 100.0, 1.0), (2000.0, 220.0, 0.6), (2900.0, 300.0, 0.3)))
    at = 0.0
    for k, (pitch, seconds) in enumerate(((196.0, 0.14), (238.0, 0.17), (170.0, 0.12), (255.0, 0.2), (150.0, 0.26))):
        t = kit.axis(seconds + 0.05)
        glide = pitch * (1.0 + 0.16 * np.sin(np.pi * t / seconds) - 0.1 * t / seconds)
        x = voice(r, glide, t, shapes[(k * 2) % 3], 0.35)
        m.add(kit.soft_clip(x, 1.6) * gate(t, 0.018, seconds * 0.8, 0.06) * (0.8 + 0.2 * np.sin(TAU * 41.0 * t)), at)
        at += seconds + 0.035
    return m.room(0.5, 0.18).x


# --- The Guardian's business ---

@sound(0.55)
def shop(r):
    m = Mix(0.7, r)
    for k in range(6):
        m.add(kit.bell(r.uniform(2300.0, 4200.0), 0.7, 0.07, 0.25, ((1.0, 1.0), (1.47, 0.6), (2.31, 0.4))), 0.035 * k + r.uniform(0.0, 0.02), 0.35)
    m.add(kit.marimba(note("A5"), 0.8, 0.5), 0.0, 0.7)
    m.add(kit.marimba(note("D6"), 0.9, 0.5), 0.11, 0.7)
    return m.x


@sound(0.6)
def malasartes(r):
    """The trickster chuckles while he pockets the Luz."""
    m = Mix(0.95, r)
    for k, pitch in enumerate((205.0, 188.0, 172.0, 150.0)):
        t = kit.axis(0.13)
        x = voice(r, pitch * (1.0 + 0.1 * np.exp(-t * 30.0)), t, ((690.0, 130.0, 1.0), (1220.0, 170.0, 0.7), (2600.0, 300.0, 0.2)), 0.04)
        m.add((x + 0.5 * band(kit.noise(r, 0.13), 900.0, 2800.0) * np.exp(-t / 0.02)) * gate(t, 0.02, 0.06, 0.06), 0.02 + 0.135 * k)
    for k in range(4):
        m.add(kit.bell(r.uniform(2600.0, 4200.0), 0.6, 0.07, 0.25, ((1.0, 1.0), (1.47, 0.6))), 0.56 + 0.045 * k, 0.45)
    return m.room(0.4, 0.12).x


@sound(0.6)
def level_up(r):
    m = Mix(1.5, r)
    for k, name in enumerate(("D5", "F#5", "A5", "D6", "F#6")):
        m.add(kit.marimba(note(name), 0.9, 0.7), 0.06 * k, 0.7)
        m.add(kit.bell(note(name), 0.6, 0.25, 0.6, ((1.0, 1.0), (2.0, 0.4))), 0.06 * k, 0.3)
    for name in ("D4", "A4", "F#4"):
        m.add(kit.choir(r, note(name), 0.6, 0.8, "a", 3, 0.09, 0.4), 0.22, 0.3)
    m.add(kit.triangle(r, 1.0), 0.3, 0.6)
    return m.room(0.9, 0.25).x


@sound(0.5)
def warning(r):
    m = Mix(0.34, r)
    m.add(kit.bell(note("Eb5"), 1.0, 0.05, 0.16, ((1.0, 1.0), (1.51, 0.5), (2.6, 0.3))))
    m.add(kit.bell(note("A5"), 1.0, 0.07, 0.2, ((1.0, 1.0), (1.51, 0.5), (2.6, 0.3))), 0.105)
    return m.x


@sound(0.5)
def saci_laugh(r):
    m = Mix(0.95, r)
    for k in range(5):
        t = kit.axis(0.1)
        pitch = (930.0 - 75.0 * k) * (1.0 + 0.28 * np.exp(-t * 34.0))
        x = voice(r, pitch, t, ((950.0, 260.0, 1.0), (2300.0, 350.0, 0.5)), 0.01) + 0.25 * band(kit.noise(r, 0.1), 1500.0, 4000.0) * np.exp(-t / 0.015)
        m.add(x * gate(t, 0.012, 0.045, 0.05), 0.112 * k)
    t = kit.axis(0.3)
    m.add(tone(1500.0 + 1300.0 * t / 0.3, t) * gate(t, 0.05, 0.16, 0.12), 0.58, 0.3)
    return m.room(0.5, 0.2).x


@sound(0.8)
def wave_start(r):
    m = Mix(1.3, r)
    for k in range(6):
        m.add(kit.caixa(r, 0.3 + 0.1 * k), 0.048 * k, 0.5)
    m.add(kit.alfaia(r, note("A2"), 0.8, 0.5), 0.29, 0.7)
    m.add(kit.alfaia(r, note("A2"), 0.8, 0.5), 0.43, 0.7)
    m.add(kit.alfaia(r, note("D2"), 1.0, 0.9), 0.58, 1.0)
    return m.room(0.8, 0.2).x


# --- Oferendas, one voice per tribe ---

@sound(0.85)
def offering_sapo(r):
    """Dozens of toads burst: croaks, a splash and bubbles of acid."""
    m = Mix(1.6, r)
    for k in range(4):
        t = kit.axis(0.2)
        m.add(voice(r, 120.0 + 30.0 * k + 70.0 * np.exp(-t * 20.0), t, ((480.0, 140.0, 1.0), (1100.0, 200.0, 0.4)), 0.2) * (0.5 + 0.5 * np.sin(TAU * 48.0 * t)) * gate(t, 0.02, 0.1, 0.08), 0.07 * k, 0.7)
    t = kit.axis(1.0)
    m.add(band(kit.noise(r, 1.0), 300.0, 2400.0) * envelope(t, 0.02, 0.22), 0.34, 2.0)
    m.add(kit.alfaia(r, 70.0, 1.0, 0.9), 0.34, 0.7)
    for k in range(14):
        b = kit.axis(0.07)
        m.add(tone(r.uniform(260.0, 700.0) * (1.0 + 1.6 * b / 0.07), b) * envelope(b, 0.012, 0.02), 0.45 + r.uniform(0.0, 0.85), 0.3)
    return m.room(0.8, 0.2).x


@sound(0.8)
def offering_morcego(r):
    """A cloud of wings that closes in and shrieks."""
    m = Mix(1.6, r)
    for k in range(22):
        t = kit.axis(0.06)
        m.add(band(kit.noise(r, 0.06), 300.0, 1700.0) * gate(t, 0.02, 0.025, 0.03), 0.045 * k + r.uniform(0.0, 0.02), 0.6 + 0.04 * k)
    for k in range(5):
        t = kit.axis(0.24)
        pitch = r.uniform(1900.0, 2700.0) * (1.0 + 0.3 * np.sin(np.pi * t / 0.24))
        m.add(voice(r, pitch, t, ((2400.0, 700.0, 1.0), (4800.0, 900.0, 0.4)), 0.12) * gate(t, 0.02, 0.12, 0.1), 0.1 + 0.19 * k, 0.3)
    t = kit.axis(0.6)
    m.add(tone(320.0 - 220.0 * t / 0.6, t) * envelope(t, 0.02, 0.18), 0.95, 0.7)
    return m.room(1.0, 0.28).x


@sound(0.9)
def offering_onca(r):
    """The jaguar: a sawing roar and the weight of the leap."""
    m = Mix(1.7, r)
    for at, seconds, pitch in ((0.0, 0.42, 88.0), (0.4, 0.85, 104.0)):
        t = kit.axis(seconds)
        x = voice(r, pitch * (1.0 + 0.22 * np.sin(np.pi * t / seconds)), t, ((520.0, 170.0, 1.0), (1050.0, 220.0, 0.8), (2300.0, 420.0, 0.35)), 0.55)
        x = kit.soft_clip(x + 0.6 * band(kit.noise(r, seconds), 400.0, 2600.0), 2.2) * (0.65 + 0.35 * np.sin(TAU * 31.0 * t))
        m.add(x * gate(t, 0.05, seconds * 0.6, seconds * 0.38), at, 0.8)
    m.add(kit.alfaia(r, 64.0, 1.0, 1.0), 0.42, 0.9)
    return m.room(1.0, 0.25, 150.0, 3200.0).x


@sound(0.8)
def offering_saci(r):
    """The whirlwind spins up around a whistle."""
    m = Mix(1.8, r)
    t = kit.axis(1.6)
    spin = 0.55 + 0.45 * np.sin(TAU * np.cumsum(3.0 + 7.0 * np.clip(t / 1.0, 0.0, 1.0)) / RATE)
    wind = band(kit.noise(r, 1.6), 450.0, 1500.0) * spin + 0.7 * band(kit.noise(r, 1.6), 1500.0, 4200.0) * (1.0 - spin)
    m.add(wind * gate(t, 0.45, 0.95, 0.6), 0.0, 2.2)
    whistle = 880.0 * 2.0 ** (np.clip(t / 0.9, 0.0, 1.0) * 1.0) * (1.0 + 0.03 * np.sin(TAU * 9.0 * t))
    m.add(tone(whistle, t) * gate(t, 0.2, 0.85, 0.35), 0.0, 0.32)
    m.add(kit.alfaia(r, note("D2"), 0.9, 0.9), 0.62, 0.7)
    return m.room(1.0, 0.25).x


@sound(0.82)
def offering_curupira(r):
    """The forest answers: a backwards whistle, roots that crack, a deep breath."""
    m = Mix(1.8, r)
    call = kit.flute(r, note("A5"), 0.34, 1.0, note("D5"))[::-1]
    m.add(call, 0.0, 0.5)
    m.add(kit.flute(r, note("D5"), 0.4, 0.9, note("A5"))[::-1], 0.3, 0.45)
    for k in range(18):
        t = kit.axis(0.05)
        m.add((band(kit.noise(r, 0.05), 700.0, 3400.0) * np.exp(-t / 0.006) + 0.6 * tone(r.uniform(240.0, 520.0), t) * np.exp(-t / 0.012)), 0.5 + 0.8 * (k / 18.0) ** 1.3 + r.uniform(0.0, 0.03), r.uniform(0.5, 1.1))
    t = kit.axis(1.0)
    m.add(tone(48.0 + 34.0 * t, t) * gate(t, 0.2, 0.55, 0.4), 0.5, 0.8)
    m.add(kit.choir(r, note("D3"), 0.8, 0.9, "u", 4, 0.2, 0.4), 0.5, 0.5)
    return m.room(1.1, 0.28).x


@sound(0.9)
def offering_mula(r):
    """Hooves at full gallop and a wall of fire."""
    m = Mix(1.8, r)
    for k in range(4):
        for beat, power in ((0.0, 0.8), (0.075, 0.65), (0.17, 1.0)):
            m.add(kit.alfaia(r, 118.0, power, 0.18), 0.27 * k + beat, 0.55)
    t = kit.axis(1.3)
    crackle = (r.random(len(t)) > 0.9985) * r.uniform(-1.0, 1.0, len(t))
    fire = band(kit.noise(r, 1.3), 140.0, 1400.0) * (0.8 + 0.3 * band(r.standard_normal(len(t)), 0.0, 14.0, 1) * 6.0)
    m.add(fire * gate(t, 0.4, 0.75, 0.55), 0.4, 2.0)
    m.add(band(crackle, 900.0, 6000.0) * gate(t, 0.2, 0.9, 0.4), 0.4, 5.0)
    return m.room(0.9, 0.2, 120.0, 3500.0).x


# --- Interface ---

@sound(0.3)
def ui_move(r):
    t = kit.axis(0.05)
    return tone(note("D6"), t) * envelope(t, 0.001, 0.008) + 0.5 * band(kit.noise(r, 0.05), 1500.0, 4000.0) * envelope(t, 0.0005, 0.004)


@sound(0.45)
def ui_click(r):
    m = Mix(0.3, r)
    m.add(kit.marimba(note("A5"), 0.9, 0.25), 0.0, 0.8)
    m.add(kit.marimba(note("D6"), 0.7, 0.25), 0.03, 0.6)
    return m.x


@sound(0.42)
def ui_back(r):
    m = Mix(0.3, r)
    m.add(kit.marimba(note("D5"), 0.9, 0.25), 0.0, 0.8)
    m.add(kit.marimba(note("A4"), 0.7, 0.25), 0.035, 0.7)
    return m.x


# --- weapons of the Guardian (short: they go off many times per second) ---

@sound(0.5)
def blowgun(r):
    m = Mix(0.16, r)
    t = kit.axis(0.09)
    m.add(band(r.standard_normal(len(t)), 700.0, 5200.0) * envelope(t, 0.004, 0.024), 0.0, 1.0)
    t = kit.axis(0.08)
    m.add(np.sin(TAU * np.cumsum(np.linspace(620.0, 260.0, len(t))) / RATE) * envelope(t, 0.002, 0.02), 0.0, 0.5)
    return m.x


@sound(0.8)
def club(r):
    m = Mix(0.42, r)
    t = kit.axis(0.24)
    m.add(band(r.standard_normal(len(t)), 260.0, 1700.0) * np.sin(np.pi * np.clip(t / 0.2, 0.0, 1.0)) ** 2, 0.0, 0.55)
    m.add(kit.surdo(r, 74.0, 1.0, 0.32), 0.1, 0.9)
    t = kit.axis(0.06)
    m.add(tone(410.0, t) * envelope(t, 0.001, 0.014), 0.1, 0.5)
    return m.x


@sound(0.62)
def bow(r):
    m = Mix(0.36, r)
    m.add(kit.pluck(r, note("D3"), 0.32, 0.8, 0.985), 0.0, 1.0)
    m.add(kit.bell(note("A5"), 0.5, 0.09, 0.3), 0.01, 0.35)
    t = kit.axis(0.16)
    m.add(band(r.standard_normal(len(t)), 1800.0, 7000.0) * envelope(t, 0.01, 0.04), 0.02, 0.4)
    return m.x


@sound(0.6)
def bolas(r):
    m = Mix(0.4, r)
    t = kit.axis(0.26)
    spin = 0.5 + 0.5 * np.sin(TAU * 17.0 * t)
    m.add(band(r.standard_normal(len(t)), 420.0, 2600.0) * spin * envelope(t, 0.05, 0.09), 0.0, 0.8)
    for k, at in enumerate((0.19, 0.225, 0.27)):
        s = kit.axis(0.05)
        m.add(tone((980.0, 1240.0, 860.0)[k], s) * envelope(s, 0.001, 0.009), at, 0.7)
    return m.x


@sound(0.6)
def rattle(r):
    m = Mix(0.5, r)
    for k in range(6):
        m.add(kit.shaker(r, 1.0 - 0.1 * k, 5200.0, 0.11), 0.045 * k, 0.9)
    m.add(kit.bell(note("D5"), 0.6, 0.12, 0.4), 0.0, 0.3)
    return m.x


@sound(0.85)
def drum(r):
    m = Mix(0.7, r)
    m.add(kit.alfaia(r, 73.4, 1.0, 0.65), 0.0, 1.0)
    m.add(kit.caixa(r, 0.5), 0.0, 0.3)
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
    m.add(kit.bell(note("D6"), 1.0, 0.08, 0.34), 0.0, 0.7)
    m.add(kit.bell(note("A6"), 0.7, 0.06, 0.3), 0.02, 0.5)
    t = kit.axis(0.05)
    m.add(band(r.standard_normal(len(t)), 2200.0, 8000.0) * envelope(t, 0.001, 0.012), 0.0, 0.6)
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
