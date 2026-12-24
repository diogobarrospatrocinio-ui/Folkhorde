"""Synthesised instruments shared by generate_music.py and generate_sfx.py (numpy only).

Everything here is made from sine waves, noise and filters: no samples, no third-party
audio. Deterministic: every random number comes from the generator of a fixed seed that the
caller passes. Sounds are mono arrays at RATE; Track places them in stereo.
"""
import os
import subprocess
import wave

import numpy as np

RATE = 44100
TAU = 2.0 * np.pi


# --- Basics ---

def axis(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def envelope(t, attack, decay, hold=0.0):
    rise = np.clip(t / max(attack, 1e-4), 0.0, 1.0)
    return rise * np.exp(-np.maximum(t - attack - hold, 0.0) / max(decay, 1e-4))


def gate(t, attack, length, release):
    """Attack, full level until length, then a soft release (sustained instruments)."""
    rise = 0.5 - 0.5 * np.cos(np.pi * np.clip(t / attack, 0.0, 1.0))
    fall = 0.5 + 0.5 * np.cos(np.pi * np.clip((t - length) / release, 0.0, 1.0))
    return rise * fall


def tone(freq, t):
    """Sine whose frequency can change over time."""
    if np.isscalar(freq):
        return np.sin(TAU * freq * t)
    return np.sin(TAU * np.cumsum(freq) / RATE)


def band(x, low=0.0, high=0.0, order=2):
    """Band filter with soft slopes (0 = open on that side), made with an FFT."""
    pad = 2048
    n = len(x) + pad
    spectrum = np.fft.rfft(x, n)
    f = np.fft.rfftfreq(n, 1.0 / RATE)
    gain = np.ones_like(f)
    if low > 0.0:
        gain *= 1.0 / np.sqrt(1.0 + (low / np.maximum(f, 1e-3)) ** (2 * order))
    if high > 0.0:
        gain *= 1.0 / np.sqrt(1.0 + (f / high) ** (2 * order))
    return np.fft.irfft(spectrum * gain, n)[: len(x)]


def noise(rng, seconds):
    return rng.standard_normal(int(RATE * seconds)) * 0.33


def soft_clip(x, drive=1.0):
    return np.tanh(x * drive) / np.tanh(drive)


def note(name):
    """Frequency of a note name such as "D3", "Bb4" or "C#5"."""
    steps = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}[name[0]]
    rest = name[1:]
    if rest[0] == "#":
        steps, rest = steps + 1, rest[1:]
    elif rest[0] == "b":
        steps, rest = steps - 1, rest[1:]
    return 440.0 * 2.0 ** ((steps - 9) / 12.0 + int(rest) - 4)


# --- Drums ---

def alfaia(rng, freq=73.4, power=1.0, seconds=0.9):
    """The big rope drum of the maracatu: deep skin, a falling pitch and the wooden stick."""
    t = axis(seconds)
    bend = freq * (1.0 + 0.55 * power * np.exp(-t / 0.028) + 0.05 * np.exp(-t / 0.16))
    skin = tone(bend, t) * envelope(t, 0.0015, 0.24)
    skin += 0.55 * tone(bend * 1.59, t) * envelope(t, 0.001, 0.12)
    skin += 0.4 * tone(bend * 2.3, t) * envelope(t, 0.001, 0.09)
    skin += 0.34 * tone(bend * 3.6, t) * envelope(t, 0.001, 0.06)
    skin += 0.26 * tone(bend * 5.4, t) * envelope(t, 0.001, 0.04)
    # The overdrive and the wooden stick are what a phone speaker can play.
    body = soft_clip(skin * 1.2, 2.2)
    wood = 0.8 * tone(410.0 + 0.6 * freq, t) * envelope(t, 0.0006, 0.03) + 0.45 * tone(905.0, t) * envelope(t, 0.0006, 0.014)
    stick = band(noise(rng, seconds), 500.0, 3000.0) * envelope(t, 0.0008, 0.016)
    return (body * 0.8 + wood * 0.55 * power + stick * 1.5 * power) * power


def surdo(rng, freq=58.0, power=1.0, seconds=0.9):
    t = axis(seconds)
    bend = freq * (1.0 + 0.3 * np.exp(-t / 0.03))
    x = tone(bend, t) * envelope(t, 0.004, 0.24) + 0.25 * tone(bend * 1.6, t) * envelope(t, 0.002, 0.09)
    x += 0.35 * band(noise(rng, seconds), 120.0, 700.0) * envelope(t, 0.002, 0.03)
    return soft_clip(x * 1.2, 1.2) * power


def caixa(rng, power=1.0, open_roll=False):
    """Snare: short skin and the rattle of the wires; soft hits are darker."""
    seconds = 0.34 if open_roll else 0.24
    t = axis(seconds)
    skin = tone(196.0 * (1.0 + 0.25 * np.exp(-t / 0.012)), t) * envelope(t, 0.001, 0.035)
    skin += 0.5 * tone(331.0, t) * envelope(t, 0.001, 0.022)
    wires = band(noise(rng, seconds), 1500.0, 3600.0 + 4200.0 * power) * envelope(t, 0.0015, 0.09 if open_roll else 0.05)
    return (0.55 * skin + 1.5 * wires) * power


def shaker(rng, power=1.0, bright=6500.0, seconds=0.12):
    """Ganzá / abê: grains of noise that swell into the beat."""
    t = axis(seconds)
    shape = np.clip(t / 0.018, 0.0, 1.0) ** 1.6 * np.exp(-np.maximum(t - 0.018, 0.0) / 0.026)
    return band(noise(rng, seconds), bright * 0.62, bright * 1.7) * shape * power * 1.6


def bell(freq, power=1.0, decay=0.22, seconds=0.7, partials=((1.0, 1.0), (1.51, 0.55), (2.63, 0.4), (3.94, 0.22), (5.2, 0.12))):
    """Iron bell (agogô, gonguê)."""
    t = axis(seconds)
    x = np.zeros_like(t)
    for ratio, level in partials:
        x += level * np.sin(TAU * freq * ratio * t) * np.exp(-t * (0.6 + 0.4 * ratio) / decay)
    return x * envelope(t, 0.0008, 10.0) * power * 0.55


def triangle(rng, power=1.0, open_hit=True):
    seconds = 0.55 if open_hit else 0.08
    t = axis(seconds)
    x = np.zeros_like(t)
    for freq, level in ((3120.0, 0.5), (4870.0, 1.0), (6410.0, 0.7), (8230.0, 0.5), (10150.0, 0.3)):
        x += level * np.sin(TAU * freq * t + rng.uniform(0.0, TAU))
    return x * envelope(t, 0.0008, 0.17 if open_hit else 0.014) * power * 0.24


def clap(rng, power=1.0):
    """A few people clapping, never exactly together."""
    t = axis(0.28)
    x = np.zeros_like(t)
    for _ in range(5):
        late = np.maximum(t - rng.uniform(0.0, 0.022), 0.0)
        x += band(noise(rng, 0.28), rng.uniform(700.0, 1000.0), rng.uniform(2200.0, 3400.0)) * (late > 0.0) * np.exp(-late / 0.016)
    x += 0.35 * band(noise(rng, 0.28), 900.0, 2600.0) * envelope(t, 0.01, 0.05)
    return x * power * 1.3


def cuica(freq_from, freq_to, seconds=0.24, power=1.0):
    """Friction drum: a squeak that slides."""
    t = axis(seconds)
    k = t / seconds
    freq = freq_from + (freq_to - freq_from) * (0.5 - 0.5 * np.cos(np.pi * np.clip(k * 1.25, 0.0, 1.0)))
    phase = TAU * np.cumsum(freq) / RATE
    x = np.sin(phase) + 0.45 * np.sin(2.0 * phase) + 0.18 * np.sin(3.0 * phase)
    return x * (1.0 + 0.25 * np.sin(TAU * 38.0 * t)) * gate(t, 0.018, seconds * 0.6, seconds * 0.4) * power * 0.5


# --- Strings, wood and wind ---

def pluck(rng, freq, seconds, bright=0.5, decay=0.996):
    """Plucked string (Karplus-Strong, one period at a time)."""
    period = max(int(round(RATE / freq)), 2)
    seed = band(noise(rng, period / RATE + 0.001)[:period], 0.0, 1200.0 + 7000.0 * bright)
    seed -= seed.mean()
    out = np.empty(int(RATE * seconds) + period)
    out[:period] = seed
    pos = period
    prev = seed
    while pos < len(out):
        prev = decay * 0.5 * (prev + np.roll(prev, 1))
        end = min(pos + period, len(out))
        out[pos:end] = prev[: end - pos]
        pos = end
    x = out[: int(RATE * seconds)]
    peak = np.max(np.abs(x)) or 1.0
    return x / peak


def berimbau(rng, freq, power=1.0, seconds=0.9, closed=False):
    """Steel string with a gourd: a buzzing string whose mouth opens and closes."""
    t = axis(seconds)
    x = np.zeros_like(t)
    decay = 0.09 if closed else 0.34
    wah = 0.5 - 0.5 * np.cos(TAU * np.clip(t / 0.34, 0.0, 1.0))
    for n in range(1, 15):
        inharmonic = freq * n * (1.0 + 0.00025 * n * n)
        level = (1.0 / n ** 0.85) * (1.0 + 1.4 * np.exp(-((inharmonic - 750.0 - 500.0 * wah) / 300.0) ** 2))
        x += level * np.sin(TAU * inharmonic * t) * np.exp(-t * (1.0 + 0.16 * n) / decay)
    stick = band(noise(rng, seconds), 1500.0, 5200.0) * envelope(t, 0.0006, 0.006)
    return (x * 0.34 + stick * 0.7) * envelope(t, 0.001, 10.0) * power


def marimba(freq, power=1.0, seconds=1.1):
    t = axis(seconds)
    long = 0.42 * (220.0 / freq) ** 0.35
    x = np.sin(TAU * freq * t) * np.exp(-t / long)
    x += 0.34 * np.sin(TAU * freq * 3.93 * t) * np.exp(-t / (long * 0.22))
    x += 0.12 * np.sin(TAU * freq * 9.4 * t) * np.exp(-t / 0.02)
    return x * envelope(t, 0.0015, 10.0) * power * 0.7


def music_box(freq, power=1.0, seconds=1.6):
    t = axis(seconds)
    x = np.sin(TAU * freq * t) * np.exp(-t / 0.5) + 0.3 * np.sin(TAU * freq * 2.76 * t) * np.exp(-t / 0.16)
    x += 0.14 * np.sin(TAU * freq * 5.4 * t) * np.exp(-t / 0.06)
    return x * envelope(t, 0.001, 10.0) * power * 0.6


def flute(rng, freq, length, power=1.0, slide_from=0.0):
    """Pífano: a bamboo flute with breath, a late vibrato and a small slide into the note."""
    release = 0.09
    t = axis(length + release)
    start = slide_from if slide_from > 0.0 else freq * 0.972
    curve = freq + (start - freq) * np.exp(-t / 0.028)
    depth = 0.006 * np.clip((t - 0.16) / 0.25, 0.0, 1.0)
    curve = curve * (1.0 + depth * np.sin(TAU * 5.3 * t + rng.uniform(0.0, 1.0)))
    phase = TAU * np.cumsum(curve) / RATE
    x = np.sin(phase) + 0.24 * np.sin(2.0 * phase) + 0.13 * np.sin(3.0 * phase) + 0.03 * np.sin(4.0 * phase)
    breath = band(noise(rng, length + release), freq * 0.8, freq * 2.6, 1) * (0.1 + 0.4 * np.exp(-t / 0.035))
    swell = 0.82 + 0.18 * np.clip(t / 0.3, 0.0, 1.0)
    return (x * 0.6 + breath) * gate(t, 0.028, length, release) * swell * power


def rabeca(rng, freq, length, power=1.0):
    """Folk fiddle: a bowed string, additive, darker than a violin."""
    release = 0.12
    t = axis(length + release)
    depth = 0.005 * np.clip((t - 0.12) / 0.3, 0.0, 1.0)
    phase = TAU * np.cumsum(freq * (1.0 + depth * np.sin(TAU * 5.7 * t + rng.uniform(0.0, 3.0)))) / RATE
    x = np.zeros_like(t)
    for n in range(1, 18):
        f = freq * n
        if f > 9000.0:
            break
        body = 0.35 + np.exp(-((f - 480.0) / 260.0) ** 2) + 0.8 * np.exp(-((f - 1250.0) / 420.0) ** 2) + 0.35 * np.exp(-((f - 2700.0) / 700.0) ** 2)
        x += body / n * np.sin(n * phase + rng.uniform(0.0, TAU))
    x += 0.1 * band(noise(rng, length + release), 1800.0, 5000.0)
    return x * gate(t, 0.05, length, release) * power * 0.36


def brass(rng, freq, length, power=1.0, attack=0.045):
    """A small brass section: the harmonics open with the attack."""
    release = 0.14
    t = axis(length + release)
    x = np.zeros_like(t)
    open_up = np.clip(t / (attack * 2.2), 0.0, 1.0) * (0.62 + 0.38 * np.exp(-t / 0.3))
    for detune in (-1.6, 0.0, 1.9):
        phase = TAU * np.cumsum(freq * 2.0 ** (detune / 1200.0) * (1.0 - 0.012 * np.exp(-t / 0.03))) / RATE + rng.uniform(0.0, TAU)
        for n in range(1, 16):
            if freq * n > 7500.0:
                break
            cutoff = 300.0 + 2600.0 * power * open_up
            x += np.exp(-freq * n / cutoff) / n ** 0.35 * np.sin(n * phase)
    return x * gate(t, attack, length, release) * power * 0.32


VOWELS = {
    "o": ((430.0, 90.0, 1.0), (820.0, 110.0, 0.55), (2550.0, 200.0, 0.1), (3300.0, 260.0, 0.05)),
    "a": ((760.0, 110.0, 1.0), (1180.0, 130.0, 0.65), (2700.0, 220.0, 0.16), (3400.0, 280.0, 0.07)),
    "u": ((320.0, 80.0, 1.0), (640.0, 110.0, 0.3), (2400.0, 220.0, 0.04), (3300.0, 260.0, 0.02)),
}


def choir(rng, freq, length, power=1.0, vowel="o", voices=5, attack=0.07, release=0.22, spread=9.0):
    """People singing one note together: a few voices, never quite in tune."""
    t = axis(length + release)
    x = np.zeros_like(t)
    formants = VOWELS[vowel]
    for _ in range(voices):
        cents = rng.uniform(-spread, spread)
        rate = rng.uniform(4.8, 6.0)
        late = rng.uniform(0.0, 0.02)
        curve = freq * 2.0 ** (cents / 1200.0) * (1.0 + 0.007 * np.sin(TAU * rate * t + rng.uniform(0.0, TAU)) - 0.03 * np.exp(-t / 0.05))
        phase = TAU * np.cumsum(curve) / RATE
        voice = np.zeros_like(t)
        for n in range(1, 40):
            f = freq * n
            if f > 4200.0:
                break
            level = sum(gain * np.exp(-0.5 * ((f - centre) / (width * 1.5)) ** 2) for centre, width, gain in formants) + 0.02
            voice += level / n ** 0.25 * np.sin(n * phase + rng.uniform(0.0, TAU))
        x += voice * gate(np.maximum(t - late, 0.0), attack, length - late, release)
    breath = band(noise(rng, length + release), 900.0, 3600.0, 1) * 0.05 * gate(t, attack, length, release)
    return (x / voices + breath) * power


def pad(freqs, seconds, circular_cycles=3, level=1.0, dark=700.0):
    """Drone that fills exactly [seconds] and loops without a seam."""
    t = axis(seconds)
    x = np.zeros_like(t)
    for k, freq in enumerate(freqs):
        # Whole number of cycles in the loop.
        base = round(freq * seconds) / seconds
        for n in range(1, 9):
            for side in (-1, 1):
                f = base * n + side / seconds * (k + n)
                swell = 0.65 + 0.35 * np.sin(TAU * circular_cycles * t / seconds * (1 + (n + k) % 2) + k * 1.7 + n)
                x += np.exp(-base * n / dark) / n ** 0.6 * swell * np.sin(TAU * f * t + n * 0.7 + k + side)
    return x / len(freqs) * level * 0.3


# --- Toys (Etapa Tema) ---

def tin_drum(rng, power=1.0, seconds=0.22):
    """Toy drum of tin: a tight little skin over a can that rings."""
    t = axis(seconds)
    skin = tone(262.0 * (1.0 + 0.22 * np.exp(-t / 0.01)), t) * envelope(t, 0.0008, 0.04)
    can = 0.4 * tone(613.0, t) * envelope(t, 0.0008, 0.05) + 0.22 * tone(1370.0, t) * envelope(t, 0.0008, 0.03)
    wires = band(noise(rng, seconds), 1700.0, 4200.0 + 4000.0 * power) * envelope(t, 0.001, 0.045)
    return (0.7 * skin + can + 1.25 * wires) * power


def toy_tom(rng, freq=98.0, power=1.0, seconds=0.6):
    """A cardboard box hit with a wooden spoon: the bass drum of a toy band."""
    t = axis(seconds)
    bend = freq * (1.0 + 0.7 * power * np.exp(-t / 0.022))
    x = tone(bend, t) * envelope(t, 0.0012, 0.15) + 0.5 * tone(bend * 1.8, t) * envelope(t, 0.001, 0.07)
    x += 0.3 * tone(bend * 3.1, t) * envelope(t, 0.001, 0.035)
    card = band(noise(rng, seconds), 260.0, 1900.0) * envelope(t, 0.0008, 0.024)
    spoon = tone(720.0, t) * envelope(t, 0.0005, 0.012)
    return (soft_clip(x * 1.2, 1.9) * 0.85 + 1.1 * card + 0.35 * spoon) * power


def woodblock(freq=900.0, power=1.0, seconds=0.12):
    t = axis(seconds)
    x = tone(freq, t) * envelope(t, 0.0006, 0.022) + 0.45 * tone(freq * 2.42, t) * envelope(t, 0.0005, 0.009)
    return x * power * 0.8


def tick(rng, freq=2400.0, power=1.0):
    """The clock of the bedroom."""
    t = axis(0.07)
    x = tone(freq, t) * envelope(t, 0.0004, 0.006) + 0.6 * tone(freq * 0.37, t) * envelope(t, 0.0005, 0.012)
    return (x + 0.7 * band(noise(rng, 0.07), 1800.0, 6500.0) * envelope(t, 0.0004, 0.004)) * power * 0.7


def ratchet(rng, seconds=0.7, start=16.0, end=26.0, power=1.0):
    """The key of a wind-up toy: tooth after tooth."""
    x = np.zeros(int(RATE * (seconds + 0.08)))
    at = 0.0
    while at < seconds:
        tooth = woodblock(1500.0 + 500.0 * at / seconds + rng.uniform(-60.0, 60.0), 0.7, 0.05) + 0.5 * tick(rng, 3100.0)[: int(RATE * 0.05)]
        k = int(at * RATE)
        x[k : k + len(tooth)] += tooth
        at += 1.0 / (start + (end - start) * at / seconds)
    return x * power


def xylophone(freq, power=1.0, seconds=0.7):
    """Bright wooden bars with a hard mallet."""
    t = axis(seconds)
    long = 0.2 * (520.0 / freq) ** 0.4
    x = np.sin(TAU * freq * t) * np.exp(-t / long)
    x += 0.42 * np.sin(TAU * freq * 3.0 * t) * np.exp(-t / (long * 0.3))
    x += 0.2 * np.sin(TAU * freq * 6.2 * t) * np.exp(-t / 0.012)
    click = 0.3 * np.sin(TAU * 2700.0 * t) * np.exp(-t / 0.003)
    return (x + click) * envelope(t, 0.0008, 10.0) * power * 0.7


def toy_piano(freq, power=1.0, seconds=0.9):
    """Little steel rods: clangy and never quite in tune."""
    t = axis(seconds)
    x = np.zeros_like(t)
    for ratio, level, decay in ((1.0, 1.0, 0.36), (2.01, 0.4, 0.22), (2.83, 0.42, 0.13), (5.43, 0.24, 0.06), (8.3, 0.1, 0.03)):
        x += level * np.sin(TAU * freq * 1.003 * ratio * t) * np.exp(-t / decay)
    return x * envelope(t, 0.001, 10.0) * power * 0.5


def kazoo(rng, freq, length, power=1.0, slide_from=0.0):
    """Toy trumpet: a voice through a buzzing paper."""
    release = 0.05
    t = axis(length + release)
    start = slide_from if slide_from > 0.0 else freq * 0.94
    curve = (freq + (start - freq) * np.exp(-t / 0.025)) * (1.0 + 0.008 * np.clip((t - 0.1) / 0.2, 0.0, 1.0) * np.sin(TAU * 6.1 * t + rng.uniform(0.0, 1.0)))
    phase = TAU * np.cumsum(curve) / RATE
    x = np.zeros_like(t)
    for n in range(1, 22):
        f = freq * n
        if f > 7800.0:
            break
        x += (0.2 + np.exp(-((f - 1150.0) / 520.0) ** 2) + 0.55 * np.exp(-((f - 2700.0) / 800.0) ** 2)) / n ** 0.35 * np.sin(n * phase + 0.4 * n)
    x = soft_clip(x * 0.5, 1.5)
    return x * gate(t, 0.02, length, release) * power * 0.4


def melodica(rng, freq, length, power=1.0, attack=0.05):
    """Free reeds of a toy keyboard, two of them slightly apart."""
    release = 0.1
    t = axis(length + release)
    x = np.zeros_like(t)
    for detune in (-3.5, 3.5):
        phase = TAU * freq * 2.0 ** (detune / 1200.0) * t + rng.uniform(0.0, TAU)
        for n in range(1, 14):
            if freq * n > 6500.0:
                break
            x += np.exp(-freq * n / 2300.0) / n ** 0.75 * (1.0 if n % 2 else 0.6) * np.sin(n * phase)
    return x * gate(t, attack, length, release) * (0.94 + 0.06 * np.sin(TAU * 5.0 * t)) * power * 0.3


def spring(freq=170.0, seconds=0.7, power=1.0):
    """Boing: the spring of a jack-in-the-box."""
    t = axis(seconds)
    wobble = 1.0 + 0.34 * np.sin(TAU * np.cumsum(9.0 + 16.0 * t / seconds) / RATE) * np.exp(-t / (seconds * 0.5))
    curve = freq * (1.0 + 0.9 * t / seconds) * wobble
    phase = TAU * np.cumsum(curve) / RATE
    x = np.sin(phase) + 0.5 * np.sin(2.0 * phase) + 0.35 * np.sin(3.0 * phase) + 0.2 * np.sin(5.0 * phase)
    return x * envelope(t, 0.002, seconds * 0.34) * power * 0.5


def snip(rng, power=1.0):
    """Two blades that close on a thread."""
    t = axis(0.16)
    slide = band(noise(rng, 0.16), 2600.0, 9000.0) * np.clip(t / 0.05, 0.0, 1.0) * (t < 0.058)
    late = np.maximum(t - 0.058, 0.0)
    clack = (t >= 0.058) * (np.sin(TAU * 3350.0 * late) + 0.6 * np.sin(TAU * 5210.0 * late)) * np.exp(-late / 0.018)
    return (1.1 * slide + 0.55 * clack) * power


def squeaker(freq_from, freq_to, seconds=0.16, power=1.0):
    """The squeaker inside a stuffed toy."""
    t = axis(seconds)
    curve = freq_from + (freq_to - freq_from) * np.sin(np.pi * np.clip(t / seconds, 0.0, 1.0))
    phase = TAU * np.cumsum(curve) / RATE
    x = np.sin(phase) + 0.5 * np.sin(2.0 * phase) + 0.3 * np.sin(3.0 * phase)
    return x * gate(t, 0.012, seconds * 0.7, seconds * 0.28) * power * 0.45


# --- Mixing ---

class Track:
    """Stereo buffer. With loop=True the tails go round to the beginning, so it repeats
    without a seam."""

    def __init__(self, samples, loop=True):
        self.samples = int(samples)
        self.loop = loop
        self.data = np.zeros((2, self.samples))

    def add(self, x, at, gain=1.0, pan=0.0):
        """[at] in samples; [pan] from -1 (left) to 1 (right), constant power."""
        angle = (pan + 1.0) * np.pi / 4.0
        sides = (np.cos(angle) * gain * 1.414, np.sin(angle) * gain * 1.414)
        at = int(at)
        if self.loop:
            index = np.arange(at, at + len(x)) % self.samples
            for side in (0, 1):
                np.add.at(self.data[side], index, x * sides[side])
        else:
            start = max(at, 0)
            x = x[start - at :]
            end = min(start + len(x), self.samples)
            if end > start:
                for side in (0, 1):
                    self.data[side, start:end] += x[: end - start] * sides[side]

    def add_stereo(self, data, gain=1.0):
        self.data += data * gain

    def reverb(self, rng, seconds=1.6, wet=0.22, low=180.0, high=4200.0, pre_delay=0.018):
        """A room: decaying noise, different on each side."""
        length = int(RATE * seconds)
        t = np.arange(length) / RATE
        n = self.samples if self.loop else self.samples + length
        out = np.zeros_like(self.data)
        for side in (0, 1):
            impulse = rng.standard_normal(length) * np.exp(-t * 6.9 / seconds)
            impulse = band(impulse, low, high, 1)
            impulse /= np.sqrt(np.sum(impulse ** 2))
            impulse = np.concatenate([np.zeros(int(pre_delay * RATE)), impulse])
            if len(impulse) > n:
                impulse = impulse[:n]
            wet_side = np.fft.irfft(np.fft.rfft(self.data[side], n) * np.fft.rfft(impulse, n), n)
            out[side] = wet_side[: self.samples]
        self.data = self.data + out * wet
        return self

    def equalise(self, low=0.0, high=0.0, order=1):
        for side in (0, 1):
            x = self.data[side]
            if self.loop:
                x = np.concatenate([x[-RATE:], x, x[:RATE]])
                self.data[side] = band(x, low, high, order)[RATE:-RATE]
            else:
                self.data[side] = band(x, low, high, order)
        return self

    def low_shelf(self, below, level):
        """Turns everything under [below] Hz down to [level], so that small speakers get the
        rest of the drums."""
        for side in (0, 1):
            x = self.data[side]
            wrapped = np.concatenate([x[-RATE:], x, x[:RATE]]) if self.loop else x
            deep = band(wrapped, 0.0, below, 2)
            self.data[side] = x - (1.0 - level) * (deep[RATE:-RATE] if self.loop else deep)
        return self

    def peak(self):
        return float(np.max(np.abs(self.data)))

    def rms(self):
        return float(np.sqrt(np.mean(self.data ** 2)))


def limit(data, ceiling=0.9, window=0.004):
    """Look-ahead limiter: turns the loudest peaks down smoothly (loops stay seamless)."""
    peak = np.max(np.abs(data), axis=0)
    need = np.maximum(peak / ceiling, 1.0)
    size = int(RATE * window) | 1
    blocks = len(need) // size + 1
    padded = np.concatenate([need, need[: blocks * size - len(need)]])
    coarse = padded.reshape(blocks, size).max(axis=1)
    coarse = np.maximum.reduce([np.roll(coarse, k) for k in range(-2, 9)])
    smooth = np.convolve(np.concatenate([coarse[-8:], coarse, coarse[:8]]), np.ones(5) / 5.0, mode="same")[8:-8]
    smooth = np.maximum(smooth, 1.0)
    centres = (np.arange(blocks) + 0.5) * size
    gain = np.interp(np.arange(len(need)), centres, smooth, period=blocks * size)
    return np.clip(data / gain, -0.985, 0.985)


# --- Files ---

def write_wav(path, data):
    """[data] mono or (2, n)."""
    data = np.atleast_2d(np.asarray(data, dtype=np.float64))
    pcm = np.clip(np.round(data * 32767.0), -32768, 32767).astype("<i2")
    with wave.open(path, "wb") as out:
        out.setnchannels(pcm.shape[0])
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(pcm.T.tobytes())


def write_ogg(path, data, quality=3.0):
    """Ogg Vorbis through ffmpeg (bit-exact flags: the same input gives the same file)."""
    temp = path + ".tmp.wav"
    write_wav(temp, data)
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-i", temp, "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact",
         "-c:a", "libvorbis", "-q:a", str(quality), "-serial_offset", "1", path], check=True)
    os.remove(temp)
