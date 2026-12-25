#!/usr/bin/env python3
"""Trilha do Meia-Noite: "caixinha de música assombrada com batida moderna".

Um tema só, a 140 BPM, em todas as faixas, para a troca entre elas não quebrar o ritmo.
Melodias e arranjos originais. Instrumentos: FluidR3 GM (Frank Wen), nota por nota, do
repositório gleitz/midi-js-soundfonts, com crédito obrigatório (veja CREDITOS). Baixo
sintetizado, bateria e tique-taque são feitos aqui.

Uso:  pip install numpy scipy soundfile
      python3 tools/generate_music.py [pasta_de_saida] [faixa ...]
As notas baixadas ficam em ~/.cache/meia-noite-notas. Sem sorteio: roda igual sempre.
"""
import os, sys, urllib.request
import numpy as np
import soundfile as sf
from scipy.signal import butter, fftconvolve, resample_poly, sosfilt

CREDITOS = "Instrumentos: FluidR3 GM Soundfont, de Frank Wen (CC BY 3.0), via gleitz/midi-js-soundfonts"
SR = 44100
BPM = 140
B = 60 / BPM            # um tempo
BAR = 4 * B             # um compasso
NOTES = "https://raw.githubusercontent.com/gleitz/midi-js-soundfonts/gh-pages/FluidR3_GM/"
CACHE = os.path.expanduser("~/.cache/meia-noite-notas")
NAMES = ["C", "Db", "D", "Eb", "E", "F", "Gb", "G", "Ab", "A", "Bb", "B"]
_cache = {}

# ---------------------------------------------------------------- melodia: (nota MIDI, tempos)
A = [[(81, 1), (77, .5), (76, .5), (74, 1), (69, 1)], [(70, 1), (74, .5), (77, .5), (76, 1), (74, 1)],
     [(79, 1), (82, .5), (81, .5), (79, 1), (74, 1)], [(73, 1), (76, .5), (79, .5), (77, .5), (76, .5), (73, 1)],
     [(81, 1), (77, .5), (76, .5), (74, 1), (69, 1)], [(72, 1), (77, .5), (81, .5), (79, 1), (77, 1)],
     [(82, .5), (81, .5), (79, .5), (77, .5), (76, .5), (77, .5), (76, .5), (73, .5)], [(74, 2), (86, 1), (0, 1)]]
# O mesmo tema, com mais notas de passagem, para a volta não soar repetida.
A2 = [[(81, .5), (82, .5), (81, .5), (77, .5), (76, .5), (74, .5), (69, 1)], [(70, .5), (72, .5), (74, .5), (77, .5), (76, .5), (77, .5), (74, 1)],
      [(79, .5), (81, .5), (82, .5), (86, .5), (82, .5), (79, .5), (74, 1)], [(73, .5), (74, .5), (76, .5), (79, .5), (77, .5), (76, .5), (73, 1)],
      [(81, .5), (82, .5), (81, .5), (77, .5), (76, .5), (74, .5), (69, 1)], [(72, .5), (74, .5), (77, .5), (81, .5), (84, 1), (81, 1)],
      [(82, .5), (81, .5), (79, .5), (77, .5), (76, .5), (77, .5), (76, .5), (73, .5)], [(74, 1.5), (81, .5), (86, 1), (0, 1)]]
BB = [[(74, .5), (77, .5), (82, 1), (81, .5), (79, .5), (77, 1)], [(76, .5), (79, .5), (84, 1), (82, .5), (81, .5), (79, 1)],
      [(81, .5), (86, 1), (84, .5), (81, 1), (77, 1)], [(76, .5), (77, .5), (76, .5), (74, .5), (69, 2)],
      [(74, .5), (77, .5), (82, 1), (81, .5), (79, .5), (77, 1)], [(76, .5), (79, .5), (84, 1), (82, .5), (81, .5), (79, 1)],
      [(81, 1.5), (84, .5), (81, 1), (77, 1)], [(76, .5), (77, .5), (79, .5), (76, .5), (73, 1), (69, 1)]]
CC = [[(82, 1.5), (81, .5), (79, 2)], [(77, 1.5), (76, .5), (74, 2)], [(74, 1), (77, 1), (82, 1), (81, 1)], [(81, 3), (0, 1)],
      [(82, 1.5), (84, .5), (86, 2)], [(81, 1.5), (79, .5), (77, 2)], [(75, 1), (79, 1), (82, 1), (79, 1)], [(76, 1), (79, 1), (81, 2)]]
# acordes: (baixo, [notas])
Dm, Bb, Gm, A7 = (38, [62, 65, 69]), (34, [62, 65, 70]), (43, [62, 67, 70]), (45, [61, 64, 67])
F, C, Eb = (41, [60, 65, 69]), (36, [60, 64, 67]), (39, [63, 67, 70])
HA = [Dm, Bb, Gm, A7, Dm, F, Gm, Dm]
HB = [Bb, C, Dm, Dm, Bb, C, F, A7]
HC = [Gm, Dm, Bb, F, Gm, Dm, Eb, A7]
HA = HA[:6] + [(43, [62, 67, 70])] + [Dm]
PARTS = {"A": (A, HA), "A2": (A2, HA), "B": (BB, HB), "C": (CC, HC)}
FORM = ["A", "B", "A2", "C", "B", "A2"]       # partida e loja: 48 compassos, 82,3 s
# Marionetista: o grave desce de meio em meio tom
V_BASS = [38, 37, 36, 35, 34, 34, 33, 33]
V_CH = [[62, 65, 69], [61, 65, 69], [60, 65, 69], [62, 65, 68], [62, 65, 70], [62, 67, 70], [61, 64, 67], [61, 64, 70]]
V = [[(81, 2), (80, 1), (79, 1)], [(77, 2), (76, 1), (73, 1)], [(81, 1), (84, 1), (82, 1), (81, 1)], [(80, 3), (77, 1)],
     [(82, 2), (81, 1), (79, 1)], [(86, 2), (84, 1), (82, 1)], [(81, 1), (79, 1), (76, 1), (73, 1)],
     [(74, .5), (73, .5), (74, .5), (76, .5), (73, 2)]]


# ---------------------------------------------------------------- sons
def note(inst, m):
    key = (inst, m)
    if key not in _cache:
        name = f"{NAMES[m % 12]}{m // 12 - 1}"
        path = os.path.join(CACHE, f"{inst}-{name}.mp3")
        if not os.path.exists(path):
            os.makedirs(CACHE, exist_ok=True)
            with urllib.request.urlopen(f"{NOTES}{inst}-mp3/{name}.mp3", timeout=60) as r, open(path + ".tmp", "wb") as f:
                f.write(r.read())
            os.replace(path + ".tmp", path)
        x, rate = sf.read(path, dtype="float64", always_2d=True)
        x = x.mean(1)
        if rate != SR:
            x = resample_poly(x, SR, rate)
        x = x[max(0, int(np.argmax(np.abs(x) > .004 * np.abs(x).max())) - 40):]
        _cache[key] = x / np.abs(x).max() * .5
    return _cache[key]


_noise = np.random.default_rng(7).normal(size=SR * 2)
def filt(x, f, kind): return sosfilt(butter(2, f, kind, fs=SR, output="sos"), x)
def env(n, k): return np.exp(-np.arange(n) / SR * k)
def secs(s): return np.arange(int(s * SR)) / SR

def make_kick():
    t = secs(.3); return np.tanh(1.8 * np.sin(2 * np.pi * (48 * t + 9 * (1 - np.exp(-t * 38)))) * env(len(t), 11)) * .8

def make_snare():
    t = secs(.24); n = len(t)
    clap = sum(np.where(t > o, np.exp(-(t - o) * 70), 0) for o in (0, .011, .022)) * .35 + env(n, 20) * .6
    return filt(_noise[:n], [700, 9000], "band") * clap + np.sin(2 * np.pi * 185 * t) * env(n, 26) * .5

def make_hat(k): n = int(.1 * SR); return filt(_noise[9000:9000 + n], 6500, "high") * env(n, k) * .5
def make_tick(f): t = secs(.05); return (np.sin(2 * np.pi * f * t) + .4 * np.sin(2 * np.pi * f * 2.7 * t)) * env(len(t), 95)

KICK, SNARE = make_kick(), make_snare()
HATS = {k: make_hat(k) for k in (30, 60, 95)}
TICKS = {f: make_tick(f) for f in (1650, 2250)}
_synth = {}

def bass(m, d, drive, cut):
    key = ("b", m, round(d, 4), drive, cut)
    if key not in _synth:
        t = secs(d); f = 440 * 2 ** ((m - 69) / 12)
        x = sum(np.sin(2 * np.pi * f * k * t) / k for k in range(1, 14)) * .6 + .7 * np.sin(2 * np.pi * f * t)
        _synth[key] = filt(np.tanh(x * drive), cut, "low") * np.minimum(1, t / .004) * np.minimum(1, (d - t) / .02) * np.exp(-t * 3) * .5
    return _synth[key]

def pluck(m):
    if ("p", m) not in _synth:
        t = secs(.3); f = 440 * 2 ** ((m - 69) / 12)
        _synth[("p", m)] = filt(np.sign(np.sin(2 * np.pi * f * t)) * .5 + np.sin(2 * np.pi * f * 1.004 * t) * .5, 3200, "low") * env(len(t), 13) * .4
    return _synth[("p", m)]


class Track:
    """Uma faixa ou camada. Com loop, o que passa do fim (eco, cauda) volta para o começo."""
    def __init__(self, length, loop=True):
        self.n = int(round(length * SR)); self.loop = loop
        self.l, self.r, self.w = (np.zeros(self.n + SR * 5) for _ in range(3))

    def put(self, x, t, g, pan=0.0, wet=.15):
        i = max(0, int(round(t * SR))); j = min(len(self.l), i + len(x)); x = x[:j - i]
        if j <= i: return
        self.l[i:j] += x * g * np.sqrt((1 - pan) / 2); self.r[i:j] += x * g * np.sqrt((1 + pan) / 2); self.w[i:j] += x * g * wet

    def n_(self, inst, m, t, d, g, pan=0.0, wet=.15, rel=.12):
        x = note(inst, m); k = int((d + rel) * SR); full = len(x) >= k; x = x[:k].copy()
        if full:
            r = min(len(x), int(rel * SR)); x[-r:] *= np.linspace(1, 0, r) ** 1.5
        self.put(x, t, g, pan, wet)

    def duck(self, kicks, depth):
        """Abre espaço para o bumbo."""
        w = int(.2 * SR); s = 1 - depth * np.exp(-np.arange(w) / SR * 13) * np.minimum(1, np.arange(w) / SR / .004)
        d = np.ones(len(self.l))
        for t in kicks:
            i = int(t * SR); j = min(len(d), i + w); d[i:j] = np.minimum(d[i:j], s[:j - i])
        self.l *= d; self.r *= d; self.w *= d

    def render(self):
        rng = np.random.default_rng(3); n = int(1.5 * SR); out = []
        for dry in (self.l, self.r):
            ir = filt(rng.normal(size=n) * env(n, 4.2), [250, 5000], "band"); ir /= np.sqrt((ir ** 2).sum())
            out.append(dry + fftconvolve(self.w, ir)[:len(dry)])
        y = np.stack(out, 1)
        if self.loop:                       # filtra dando uma volta antes, para a emenda não estalar
            tail = y[self.n:].copy(); y = y[:self.n]; y[:len(tail)] += tail
            y = sosfilt(butter(2, 35, "high", fs=SR, output="sos"), np.concatenate([y[-SR:], y]), axis=0)[SR:]
        else:
            y = sosfilt(butter(2, 35, "high", fs=SR, output="sos"), y[:self.n], axis=0)
            f = int(.35 * SR); y[-f:] *= np.linspace(1, 0, f)[:, None] ** 1.5
        return y


def master(y, rms_db, peak=.8):
    y = y / np.abs(y).max(); y = np.tanh(y * 1.6) / np.tanh(1.6)
    return y * min(10 ** (rms_db / 20) / np.sqrt((y ** 2).mean()), peak / np.abs(y).max())

def tune(bars, t0, play):
    for i, bar in enumerate(bars):
        p = 0
        for m, d in bar:
            if m: play(m, t0 + (i * 4 + p) * B, d * B)
            p += d

def hi(m): return m + 12 if m < 77 else m
def clock(tr, t, g=1.0):
    for k in range(4): tr.put(TICKS[1650 if k % 2 else 2250], t + k * B, .1 * g, .6 if k % 2 else -.6, .25)
def hats(tr, t, g=1.0):
    for k in range(16): tr.put(HATS[30 if k % 4 == 2 else 95], t + k * B / 4, (.1, .05, .17, .06)[k % 4] * g, .25, .05)


# ---------------------------------------------------------------- faixas
def run_layers(form=FORM):
    """As 4 camadas da partida, do mesmo tamanho. Somadas, são a música da turma cheia."""
    bars = 8 * len(form); L = [Track(bars * BAR) for _ in range(4)]; kicks = []
    for s, name in enumerate(form):
        mel, har = PARTS[name]; t0 = s * 8 * BAR; calm = name == "C"
        for i, (r, c) in enumerate(har):
            t = t0 + i * BAR; r = r - 12 if r >= 41 else r
            # 1: tique-taque, baixo que pulsa, pizzicato
            clock(L[0], t)
            for k, o in enumerate((0, 0, 0, 0, 0, 0, 0, 0) if calm else (0, 0, 12, 0, 0, 12, 0, 7)):
                if not calm or k % 2 == 0: L[0].put(bass(r + o, B * .46, 1.6, 800), t + k * B / 2, .4, 0, .03)
            for k in (0, 1.5, 3):
                for x in c: L[0].n_("pizzicato_strings", x, t + k * B, B * .35, .3, .3, .2)
            # 2: bateria
            for k in ((0, 2.5) if calm else (0, 1.5, 2.5) if i % 2 == 0 else (0, 1.5, 2.5, 3.5)):
                L[1].put(KICK, t + k * B, .72, 0, .02); kicks.append(t + k * B)
            for k in ((2,) if calm else (1, 3)): L[1].put(SNARE, t + k * B, .42, .04, .12)
            hats(L[1], t, .7 if calm else 1.0)
            if i == 7:
                for k in range(8): L[1].put(SNARE, t + (2 + k * .25) * B, .12 + .035 * k, 0, .1)
            # 3: arpejo, marimba e vozes curtas
            ar = [c[0] + 12, c[1] + 12, c[2] + 12, c[0] + 24]
            for k in range(16): L[2].put(pluck(ar[(k * 3) % 4]), t + k * B / 4, .13, -.45 + .9 * (k % 2), .25)
            for k in (.75, 2.25, 3.5): L[2].n_("marimba", c[1], t + k * B, B * .4, .45, -.4, .2)
            if i % 2:
                for k in (2.5, 3): L[2].n_("choir_aahs", c[2], t + k * B, B * .3, .3, .2, .4)
            # 4: coro, metais e bumbo extra
            for x in c: L[3].n_("choir_aahs", x, t, BAR * .95, .22, (x % 3 - 1) * .4, .4, .25)
            for k in ((0,) if calm else (0, 1.5)):
                for x in (r + 24, c[0], c[2]): L[3].n_("brass_section", x, t + k * B, B * .3, .17, .1, .2)
            if not calm:
                for k in (1, 2, 3): L[3].put(KICK, t + k * B, .3, 0, .02)
        tune(mel, t0, lambda m, t, d: L[0].n_("music_box", hi(m), t, d + .6, .62, -.15, .35))
        tune(mel, t0, lambda m, t, d: L[1].n_("xylophone", m, t, d + .2, .7, .15, .18))
        tune(mel, t0, lambda m, t, d: L[2].n_("clarinet", m - 12, t, d * .9, .42, .3, .2))
        def top(m, t, d):
            L[3].n_("violin", m, t, d * .95, .4, -.3, .35); L[3].n_("glockenspiel", m, t, d + .3, .32, .4, .35)
            L[3].n_("trumpet", m - 12, t, d * .85, .32, .1, .25)
        tune(mel, t0, top)
    L[0].duck(kicks, .12); L[2].duck(kicks, .3); L[3].duck(kicks, .4)
    ys = [x.render() for x in L]
    g = 10 ** (-15.5 / 20) / np.sqrt((sum(ys) ** 2).mean())      # um ganho só: a mistura não muda
    ys = [np.tanh(y * g * 1.15) / 1.15 for y in ys]
    top_ = np.abs(sum(ys)).max()
    return [y * min(1, 1.05 / top_) for y in ys]

def shop():
    """Mesma forma e duração da partida, preguiçosa e rabugenta."""
    tr = Track(8 * len(FORM) * BAR); sw = B * .1
    for s, name in enumerate(FORM):
        mel, har = PARTS[name]; t0 = s * 8 * BAR
        for i, (r, c) in enumerate(har):
            t = t0 + i * BAR; r = r if r >= 36 else r + 12
            third = 3 if r % 12 in (2, 7) else 4
            for k, x in ((0, r), (1.5, r + 7), (2, r), (3.5, r + third)): tr.n_("acoustic_bass", x, t + k * B, B * .7, .72, 0, .06)
            for k in (1, 3):
                for x in c: tr.n_("marimba", x, t + k * B, B * .4, .42, -.35, .2)
            if name != "C":
                for k in (1.5, 3.5):
                    for x in c[1:]: tr.n_("accordion", x, t + k * B + sw, B * .25, .16, .35, .2)
            tr.put(KICK, t, .42, 0, .02); tr.put(KICK, t + 2.5 * B, .3, 0, .02); tr.put(SNARE, t + 2 * B, .2, .05, .2)
            for k in range(8): tr.put(HATS[60], t + k * B / 2 + (sw if k % 2 else 0), .08 if k % 2 else .05, .3, .05)
            if i in (3, 7):
                tr.n_("tuba", r, t + 3 * B, B * .35, .6, -.1, .1); tr.n_("tuba", r - 1 if r > 36 else r, t + 3.5 * B, B * .35, .6, -.1, .1)
        lead = "bassoon" if name == "B" else "clarinet"
        def play(m, t, d):
            off = sw if abs((t / B) % 1 - .5) < .1 else 0
            tr.n_(lead, m - 12, t + off, d * .6, .6, .1, .2); tr.n_("music_box", hi(m), t + off, d + .4, .26, -.2, .4)
        tune({"A2": A}.get(name, mel), t0, play)
    return master(tr.render(), -18)

def menu():
    tr = Track(32 * BAR)
    for s, name in enumerate(("A", "C", "A", "B")):
        mel, har = PARTS[name]; t0 = s * 8 * BAR
        for i, (r, c) in enumerate(har):
            t = t0 + i * BAR; clock(tr, t, .8); r = r if r >= 38 else r + 12
            for k, x in enumerate((c[0], c[2], c[1], c[2])): tr.n_("celesta", x, t + k * B, B * 1.5, .3, -.3, .5)
            for x in (r + 12, c[0], c[2]): tr.n_("voice_oohs", x, t, BAR * .98, .1 + .03 * (s > 1), .2, .6, .5)
            if s >= 2:
                for k in (0, 2.5): tr.n_("acoustic_bass", r, t + k * B, B * 1.2, .4, 0, .15)
                for k in (1, 3): tr.n_("pizzicato_strings", c[1], t + k * B, B * .5, .3, .35, .3)
        tune(mel, t0, lambda m, t, d: tr.n_("music_box", m + 12 if m < 80 else m, t, d + 1.2, .85, .1, .55))
    return master(tr.render(), -18.5)

def heavy_bar(tr, kicks, t, r, c, i, power):
    for k in range(4): tr.put(KICK, t + k * B, .8, 0, .04); kicks.append(t + k * B)
    for k in (1, 3): tr.put(SNARE, t + k * B, .5, 0, .18)
    if power:
        for k in (1.5, 3.5, 3.75): tr.put(KICK, t + k * B, .5, 0, .03)
    hats(tr, t, 1.2)

def boss():
    """Urso e Trem: marcha pesada de brinquedo com o mesmo tema."""
    tr = Track(24 * BAR); beat = Track(24 * BAR); kicks = []
    for s, name in enumerate(("A", "B", "A2")):
        mel, har = PARTS[name]; t0 = s * 8 * BAR
        for i, (r, c) in enumerate(har):
            t = t0 + i * BAR; r = r - 12 if r >= 41 else r
            heavy_bar(beat, kicks, t, r, c, i, s == 2)
            for k, o in enumerate((0, 0, 12, 0, 0, 12, 10 if r % 12 in (2, 7, 9) else 12, 7)):
                tr.put(bass(r + o, B * .44, 3, 1000), t + k * B / 2, .38, 0, .03)
            for k in (0, 1, 2, 3): tr.n_("tuba", r + 12 if r < 36 else r, t + k * B, B * .4, .4, -.1, .1)
            for k in (1.5, 3.5):
                for x in c: tr.n_("brass_section", x, t + k * B, B * .3, .2, .2, .2)
            for k in range(8): tr.n_("harpsichord", c[(k * 2) % 3], t + k * B / 2, B * .4, .28, .4, .2)
            if s:
                for x in c: tr.n_("tremolo_strings", x, t, BAR * .95, .16, -.3, .3, .2)
            if i % 4 == 0: tr.n_("tubular_bells", 50, t, 3, .4, 0, .5, .6)
        def play(m, t, d):
            tr.n_("trombone", m - 24, t, d * .85, .5, -.15, .2); tr.n_("xylophone", m, t, d + .2, .6, .2, .2)
            tr.n_("music_box", hi(m), t, d + .5, .3, 0, .4)
            if s == 2: tr.n_("violin", m, t, d * .95, .4, .3, .35)
        tune(mel, t0, play)
    tr.duck(kicks, .4)
    return master(tr.render() + beat.render(), -16)

def puppeteer():
    """Marionetista: 32 compassos, cada volta mais cheia; a terceira é um respiro."""
    tr = Track(32 * BAR); beat = Track(32 * BAR); kicks = []
    calm = [A[0], V[1], V[2], V[3], A[0], V[5], V[6], V[7]]
    for s in range(4):
        t0 = s * 8 * BAR; breath = s == 2; full = s in (1, 3)
        for i in range(8):
            t = t0 + i * BAR; r = V_BASS[i]; c = V_CH[i]
            if breath:
                clock(beat, t, 1.4); beat.put(KICK, t, .6, 0, .1); kicks.append(t)
                tr.put(bass(r, BAR * .9, 2, 500), t, .4, 0, .1)
                if i >= 6:
                    for k in range(16): beat.put(SNARE, t + k * B / 4, .05 + .012 * (k + 16 * (i - 6)), 0, .15)
            else:
                heavy_bar(beat, kicks, t, r, c, i, full)
                for k in range(16):
                    if k % 4 != 3: tr.put(bass(r + (12 if k in (6, 14) else 0), B * .23, 3, 1100), t + k * B / 4, .36, 0, .03)
            arp = [c[0], c[1], c[2], c[1] + 12, c[2], c[1], c[2], c[0] + 12]
            for k in range(8 if breath else 16): tr.n_("harpsichord", arp[k % 8], t + k * B / (2 if breath else 4), B * .3, .32, .35, .25)
            for x in [r + 12] + c: tr.n_("church_organ", x, t, BAR * .97, .13, -.2, .4, .1)
            for k in ((0,) if breath else (0, .75, 1.5, 2.5) if full else (0, 2.5)):
                for x in (c[0], c[2]): tr.n_("choir_aahs", x, t + k * B, BAR * .9 if breath else B * .4, .3, .2, .45)
            if i % 4 == 0: tr.n_("tubular_bells", 50, t, 3, .5, 0, .5, .6)
        def play(m, t, d):
            if full:
                tr.n_("violin", m, t, d * .95, .6, .15, .35); tr.n_("brass_section", m - 12, t, d * .9, .36, -.15, .25)
                tr.n_("music_box", hi(m), t, d + .5, .4, 0, .5)
            else:
                tr.n_("music_box", hi(m), t, d + .8, .75, .2, .55); tr.n_("celesta", m - 12, t, d, .3, -.4, .5)
        tune(V if full else calm, t0, play)
    tr.duck(kicks, .4)
    return master(tr.render() + beat.render(), -16)

def midnight():
    """Badalada: 10 compassos (17,14 s), o ponto mais festivo do tema, com sinos."""
    tr = Track(10 * BAR); beat = Track(10 * BAR); kicks = []
    bars = BB + [A2[0], A2[7]]; har = HB + [Dm, Dm]
    for i, (r, c) in enumerate(har):
        t = i * BAR; r = r - 12 if r >= 41 else r
        for k in range(4): beat.put(KICK, t + k * B, .78, 0, .03); kicks.append(t + k * B)
        for k in (1, 3): beat.put(SNARE, t + k * B, .5, .04, .15)
        hats(beat, t, 1.4)
        for k in range(8): tr.put(bass(r + 12 * (k % 2), B * .44, 2.2, 1200), t + k * B / 2, .4, 0, .03)
        ar = [c[0] + 12, c[1] + 12, c[2] + 12, c[0] + 24]
        for k in range(16): tr.put(pluck(ar[(k * 3) % 4]), t + k * B / 4, .16, -.5 + (k % 2), .25)
        for x in c + [c[0] + 12]: tr.n_("choir_aahs", x, t, BAR * .95, .24, (x % 3 - 1) * .4, .45, .25)
        for k in (0, 1.5, 3):
            for x in (r + 24, c[0], c[2]): tr.n_("brass_section", x, t + k * B, B * .3, .2, .1, .2)
        tr.n_("tubular_bells", c[0] if i % 2 else c[2], t, 2.5, .5, 0, .5, .6)
    def play(m, t, d):
        tr.n_("violin", m, t, d * .95, .4, -.3, .35); tr.n_("trumpet", m - 12, t, d * .85, .4, .1, .25)
        tr.n_("glockenspiel", m, t, d + .4, .5, .4, .4); tr.n_("music_box", hi(m), t, d + .5, .5, -.1, .4)
    tune(bars, 0, play); tr.duck(kicks, .45)
    return master(tr.render() + beat.render(), -15.5)

def entrance():
    """4,6 s: o relógio dispara, os fios esticam, golpe."""
    tr = Track(4.6, False)
    for t in [2.55 * (1 - (1 - k / 22) ** 1.7) for k in range(22)]: tr.put(TICKS[2250], t, .18 + .1 * t, .5 if int(t * 9) % 2 else -.5, .4)
    for x, t in ((62, 0), (65, .6), (68, 1.2), (74, 1.8)): tr.n_("tremolo_strings", x, t, 2.65 - t, .3, -.2, .4, .08); tr.n_("harpsichord", x + 12, t, 1, .4, .3, .5)
    for t, g in ((2.7, 1), (3.1, .7)): tr.put(KICK, t, g, 0, .25); tr.put(SNARE, t, .5 * g, 0, .3)
    for x in (38, 44, 50, 56, 62): tr.n_("brass_section", x, 2.7, 1.5, .42, .1, .4, .4); tr.n_("choir_aahs", x + 12, 2.7, 1.6, .32, -.1, .5, .4)
    tr.n_("tubular_bells", 50, 2.7, 1.9, .9, 0, .6, .4); tr.put(bass(26, 1.6, 3, 500), 2.7, .6, 0, .1)
    return master(tr.render(), -16)

def victory():
    """13 s: o tema em tom maior. O sol nasce."""
    tr = Track(13, False); up = {65: 66, 77: 78, 70: 71, 82: 83, 72: 73, 84: 85, 60: 61}
    bars = [A[0], [(74, 1), (79, .5), (83, .5), (81, 1), (79, 1)], [(76, 1), (79, .5), (81, .5), (79, .5), (76, .5), (73, 1)], [(74, 1), (78, 1), (81, 1), (86, 1)]]
    har = [(38, [62, 66, 69]), (43, [62, 67, 71]), (45, [61, 64, 67]), (38, [62, 66, 69])]
    for i, (r, c) in enumerate(har):
        t = i * BAR
        for k in range(4): tr.put(KICK, t + k * B, .6, 0, .03)
        for k in (1, 3): tr.put(SNARE, t + k * B, .4, 0, .15)
        hats(tr, t)
        for k in (0, 1, 2, 3): tr.n_("tuba", r, t + k * B, B * .5, .45, 0, .1)
        for x in c: tr.n_("choir_aahs", x, t, BAR, .25, .1, .4, .3); tr.n_("brass_section", x, t, B * 1.4, .25, -.1, .25)
    def play(m, t, d):
        m = up.get(m, m)
        for inst, o, g in (("trumpet", -12, .5), ("violin", 0, .45), ("glockenspiel", 0, .5), ("music_box", 0, .5)): tr.n_(inst, m + o, t, d + (.4 if inst[0] in "gm" else 0), g, 0, .35)
    tune(bars, 0, play); t = 4 * BAR
    tr.put(KICK, t, .9, 0, .2); tr.put(SNARE, t, .5, 0, .25)
    for x in (38, 50, 62, 66, 69, 74): tr.n_("brass_section", x, t, 2.2, .3, .1, .4, .8); tr.n_("choir_aahs", x if x > 45 else x + 12, t, 3, .3, -.1, .5, 1)
    for k, x in enumerate((74, 78, 81, 86, 90, 93, 98)): tr.n_("music_box", x, t + .5 + k * .22, 2.5, .6, -.3 + k * .1, .6)
    tr.n_("tubular_bells", 62, t, 4, .7, 0, .6)
    return master(tr.render(), -16.5)

def defeat():
    """8,5 s: a corda da caixinha acaba, uma nota de cada vez."""
    tr = Track(8.5, False); t = 0.0; gap = .3
    for k, m in enumerate((81, 77, 76, 74, 69, 70, 74, 73, 74)):
        tr.n_("music_box", m, t, 2.5, .85 - k * .04, .1, .6); tr.put(TICKS[2250 if k % 2 else 1650], t, .16, -.4, .3)
        if k in (0, 4, 8):
            for x in {0: (50, 62, 65), 4: (46, 58, 65), 8: (38, 50, 57, 65)}[k]: tr.n_("voice_oohs", x, t, 2.4, .28, -.1, .6, .8)
        gap *= 1.17; t += gap
    tr.n_("tubular_bells", 50, 5.6, 2.8, .4, 0, .7)
    return master(tr.render(), -19)

SONGS = {"menu": menu, "shop": shop, "boss": boss, "cuca": puppeteer, "midnight": midnight,
         "boss_entrance": entrance, "victory": victory, "defeat": defeat}
LAYERS = ["run_1_base", "run_2_percussion", "run_3_melody", "run_4_festive"]

def write(folder, name, y):
    path = os.path.join(folder, name + ".ogg")
    with sf.SoundFile(path, "w", SR, 2, format="OGG", subtype="VORBIS", compression_level=.62) as f:
        for i in range(0, len(y), 4096): f.write(np.clip(y[i:i + 4096], -1, 1))   # em blocos: o Vorbis falha com tudo de uma vez
    print(f"{name}: {len(y) / SR:.3f} s, {20 * np.log10(np.sqrt((y ** 2).mean())):.1f} dB, pico {np.abs(y).max():.2f}, {os.path.getsize(path) // 1024} KB")

if __name__ == "__main__":
    here = os.path.dirname(os.path.abspath(__file__))
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(here, "..", "assets", "audio", "music")
    wanted = sys.argv[2:]; os.makedirs(out, exist_ok=True)
    if not wanted or "run" in wanted:
        for name, y in zip(LAYERS, run_layers()): write(out, name, y)
    for name, make in SONGS.items():
        if not wanted or name in wanted: write(out, name, make())
    print(CREDITOS)
