#!/usr/bin/env python3
"""Generates the placeholder sound effects of Etapa 5 into assets/audio/sfx/.

Simple synthesised tones (no samples, no third-party assets), released as CC0 with the
project. Run from the project root: python3 tools/generate_sfx.py
Deterministic: a fixed numpy seed, so the files are the same every run.
"""
import os
import wave

import numpy as np

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio", "sfx")
rng = np.random.default_rng(20251)


def t_axis(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def env(t, attack, decay):
    a = np.clip(t / max(attack, 1e-4), 0.0, 1.0)
    return a * np.exp(-np.maximum(t - attack, 0.0) / max(decay, 1e-4))


def lowpass(x, cutoff):
    # One-pole low-pass filter.
    k = np.exp(-2.0 * np.pi * cutoff / RATE)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1.0 - k) * v + k * acc
        y[i] = acc
    return y


def saw(phase):
    return 2.0 * (phase - np.floor(phase + 0.5))


def bell(t, f0, decay):
    partials = [(1.0, 1.0), (2.76, 0.5), (5.4, 0.25), (8.93, 0.12)]
    s = sum(a * np.sin(2 * np.pi * f0 * m * t) * np.exp(-t * m / decay) for m, a in partials)
    return s * env(t, 0.003, 10.0)


def write(name, x, gain=0.8):
    x = np.asarray(x, dtype=np.float64)
    peak = np.max(np.abs(x)) or 1.0
    x = x / peak * gain
    # Short fade-out so nothing clicks at the end.
    fade = min(len(x), int(RATE * 0.01))
    x[-fade:] *= np.linspace(1.0, 0.0, fade)
    data = (x * 32767.0).astype("<i2").tobytes()
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data)
    print("wrote", os.path.normpath(path), round(len(x) / RATE, 2), "s")


def main():
    os.makedirs(OUT, exist_ok=True)

    # Conversion: a small bright bell.
    t = t_axis(0.6)
    write("conversion_bell", bell(t, 1318.5, 0.9), 0.6)

    # Onda de Purificação: bells over a soft choir chord (A major, detuned voices).
    t = t_axis(2.2)
    choir = np.zeros_like(t)
    for f in (220.0, 277.18, 329.63, 440.0, 554.37):
        for detune in (-0.6, 0.0, 0.7):
            vib = 1.0 + 0.004 * np.sin(2 * np.pi * 5.0 * t + f)
            choir += np.sin(2 * np.pi * (f + detune) * vib * t) * 0.3
            choir += 0.12 * np.sin(2 * np.pi * 2 * (f + detune) * t)
    choir *= np.clip(t / 0.25, 0, 1) * np.exp(-np.maximum(t - 0.6, 0) / 0.8)
    bells = bell(t, 880.0, 1.2) + 0.7 * bell(np.maximum(t - 0.12, 0), 1108.7, 1.1) * (t > 0.12)
    write("purification_choir", choir * 0.5 + bells, 0.85)

    # Hit: a short thump of filtered noise.
    t = t_axis(0.09)
    noise = rng.uniform(-1, 1, t.size)
    write("hit", lowpass(noise, 1800.0) * env(t, 0.002, 0.025) + 0.5 * np.sin(2 * np.pi * 140 * t) * env(t, 0.001, 0.03), 0.55)

    # Death: a falling "pop".
    t = t_axis(0.2)
    f = 620.0 * np.exp(-t * 9.0) + 90.0
    phase = np.cumsum(f) / RATE
    write("death", np.sin(2 * np.pi * phase) * env(t, 0.002, 0.06), 0.5)

    # Luz pickup: a quick rising chirp.
    t = t_axis(0.12)
    f = 1200.0 + 1400.0 * t / 0.12
    phase = np.cumsum(f) / RATE
    write("luz_pickup", np.sin(2 * np.pi * phase) * env(t, 0.004, 0.05), 0.45)

    # Fusion: a rising arpeggio.
    t = t_axis(0.55)
    x = np.zeros_like(t)
    for k, f in enumerate((523.25, 659.25, 783.99, 1046.5)):
        start = k * 0.09
        tk = np.maximum(t - start, 0)
        x += (t >= start) * np.sin(2 * np.pi * f * tk) * env(tk, 0.004, 0.12)
    write("fusion", x, 0.6)

    # Elite falling: a deep impact.
    t = t_axis(1.0)
    f = 70.0 * np.exp(-t * 2.0) + 32.0
    phase = np.cumsum(f) / RATE
    boom = np.sin(2 * np.pi * phase) * env(t, 0.004, 0.35)
    crack = lowpass(rng.uniform(-1, 1, t.size), 900.0) * env(t, 0.001, 0.08)
    write("elite_fall", boom + 0.6 * crack, 0.95)

    # Boss growl: low rough noise with a tremolo and a low saw.
    t = t_axis(1.4)
    rough = lowpass(rng.uniform(-1, 1, t.size), 380.0)
    tremolo = 0.6 + 0.4 * np.sin(2 * np.pi * 13.0 * t)
    low = saw(np.cumsum(62.0 + 8.0 * np.sin(2 * np.pi * 1.5 * t)) / RATE)
    shape = np.clip(t / 0.15, 0, 1) * np.exp(-np.maximum(t - 0.8, 0) / 0.25)
    write("boss_growl", (rough * 2.5 + lowpass(low, 500.0)) * tremolo * shape, 0.9)

    # Boss howl: a sweeping sine with vibrato.
    t = t_axis(1.7)
    f = 330.0 + 260.0 * np.sin(np.pi * np.clip(t / 1.5, 0, 1)) ** 0.7
    f *= 1.0 + 0.015 * np.sin(2 * np.pi * 6.0 * t)
    phase = np.cumsum(f) / RATE
    howl = np.sin(2 * np.pi * phase) + 0.3 * np.sin(4 * np.pi * phase)
    write("boss_howl", howl * np.clip(t / 0.2, 0, 1) * np.exp(-np.maximum(t - 1.2, 0) / 0.2), 0.75)

    # Boss joins the legion: a bright major chord, brass-like.
    t = t_axis(2.2)
    x = np.zeros_like(t)
    for f in (261.63, 329.63, 392.0, 523.25):
        x += lowpass(saw(f * t), 2400.0) * 0.4
    x *= np.clip(t / 0.08, 0, 1) * np.exp(-np.maximum(t - 0.9, 0) / 0.6)
    write("boss_joins", x + 0.6 * bell(t, 1046.5, 1.4), 0.85)

    # Shop: a two-note chime.
    t = t_axis(0.5)
    x = bell(t, 987.77, 0.5) + (t > 0.12) * bell(np.maximum(t - 0.12, 0), 1318.5, 0.5)
    write("shop", x, 0.55)

    # A mark on the ground (Etapa 8): two short dry pips that go up.
    t = t_axis(0.26)
    x = np.sin(2 * np.pi * 620.0 * t) * env(t, 0.003, 0.05)
    late = np.maximum(t - 0.11, 0)
    x += (t > 0.11) * np.sin(2 * np.pi * 930.0 * late) * env(late, 0.003, 0.06)
    write("warning", lowpass(x, 3500.0), 0.5)

    # --- Etapa 9 ---
    # Level-up: a bright rising run with a shimmer.
    t = t_axis(0.9)
    x = np.zeros_like(t)
    for k, f in enumerate((587.33, 739.99, 880.0, 1174.66, 1479.98)):
        tk = np.maximum(t - k * 0.06, 0)
        x += (t >= k * 0.06) * (np.sin(2 * np.pi * f * tk) + 0.3 * np.sin(4 * np.pi * f * tk)) * env(tk, 0.004, 0.22)
    write("level_up", x, 0.6)

    # The Guardian takes a hit: a dull punch with a falling tone.
    t = t_axis(0.28)
    phase = np.cumsum(300.0 * np.exp(-t * 7.0) + 60.0) / RATE
    x = np.sin(2 * np.pi * phase) * env(t, 0.002, 0.09) + 0.7 * lowpass(rng.uniform(-1, 1, t.size), 1100.0) * env(t, 0.001, 0.04)
    write("guardian_hurt", x, 0.75)

    # A cauldron takes an ally back: a bell turned upside down.
    t = t_axis(0.55)
    phase = np.cumsum(520.0 * np.exp(-t * 2.6) + 90.0 + 14.0 * np.sin(2 * np.pi * 19.0 * t)) / RATE
    write("corrupt", (np.sin(2 * np.pi * phase) + 0.4 * saw(phase * 0.5)) * env(t, 0.03, 0.18), 0.6)

    # A cauldron breaks: iron, glass and a splash.
    t = t_axis(1.1)
    iron = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t / d) for f, a, d in ((187.0, 1.0, 0.3), (311.0, 0.7, 0.22), (523.0, 0.5, 0.16), (1240.0, 0.3, 0.08)))
    splash = lowpass(rng.uniform(-1, 1, t.size), 1500.0) * env(np.maximum(t - 0.06, 0), 0.02, 0.24)
    write("cauldron_break", iron * env(t, 0.001, 10.0) + 1.4 * splash, 0.95)

    # The mirror army rises: a deep swell with a dissonant choir.
    t = t_axis(2.4)
    x = 0.8 * np.sin(2 * np.pi * np.cumsum(38.0 + 24.0 * t / 2.4) / RATE)
    for f in (146.83, 155.56, 220.0, 233.08):
        x += 0.35 * np.sin(2 * np.pi * f * (1.0 + 0.003 * np.sin(2 * np.pi * 4.0 * t + f)) * t)
    x *= np.clip(t / 1.1, 0, 1) ** 1.5 * np.exp(-np.maximum(t - 1.5, 0) / 0.3)
    write("mirror_rise", x + 0.3 * lowpass(rng.uniform(-1, 1, t.size), 300.0) * np.clip(t / 1.2, 0, 1) * np.exp(-np.maximum(t - 1.4, 0) / 0.2), 0.9)

    # The Cuca talks: a croaky babble of five syllables.
    t = t_axis(1.0)
    x = np.zeros_like(t)
    for k, f in enumerate((168.0, 214.0, 150.0, 236.0, 132.0)):
        tk = np.maximum(t - k * 0.17, 0)
        phase = np.cumsum(f * (1.0 + 0.05 * np.sin(2 * np.pi * 27.0 * t))) / RATE
        x += (t >= k * 0.17) * lowpass(saw(phase), 900.0 + 260.0 * (k % 3)) * env(tk, 0.015, 0.055)
    write("cuca_voice", x, 0.7)

    # The Saci laughs: four quick high chirps going down.
    t = t_axis(0.7)
    x = np.zeros_like(t)
    for k in range(4):
        tk = np.maximum(t - k * 0.13, 0)
        f = (1250.0 - 130.0 * k) * (1.0 + 0.35 * np.exp(-tk * 26.0))
        x += (t >= k * 0.13) * np.sin(2 * np.pi * np.cumsum(f) / RATE) * env(tk, 0.006, 0.035)
    write("saci_laugh", x, 0.5)

    # Victory: a short fanfare that opens into a chord.
    t = t_axis(3.2)
    x = np.zeros_like(t)
    for start, f, d in ((0.0, 392.0, 0.16), (0.18, 392.0, 0.16), (0.36, 523.25, 0.3), (0.72, 659.25, 1.3), (0.72, 523.25, 1.3), (0.72, 783.99, 1.3), (0.72, 1046.5, 1.0)):
        tk = np.maximum(t - start, 0)
        x += (t >= start) * lowpass(saw(f * tk), 2600.0) * env(tk, 0.02, d)
    write("victory", x + 0.4 * bell(np.maximum(t - 0.72, 0), 1567.98, 1.6) * (t > 0.72), 0.85)

    # Defeat: three notes that fall into the dark.
    t = t_axis(2.2)
    x = np.zeros_like(t)
    for start, f, d in ((0.0, 293.66, 0.3), (0.34, 246.94, 0.35), (0.72, 174.61, 0.8)):
        tk = np.maximum(t - start, 0)
        x += (t >= start) * (np.sin(2 * np.pi * f * tk) + 0.35 * lowpass(saw(f * 0.5 * tk), 700.0)) * env(tk, 0.02, d)
    write("defeat", x, 0.8)


if __name__ == "__main__":
    main()
