"""Lenguaje de partitura: melodias escritas, acordes con conduccion de voces, patrones y mezcla."""
import re

import numpy as np
from scipy import signal

from synth import *  # noqa: F403

PC = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
QUAL = {"": (0, 4, 7), "m": (0, 3, 7), "5": (0, 7), "sus4": (0, 5, 7), "sus2": (0, 2, 7), "dim": (0, 3, 6),
        "m7": (0, 3, 7, 10), "7": (0, 4, 7, 10), "maj7": (0, 4, 7, 11), "add9": (0, 4, 7, 14), "madd9": (0, 3, 7, 14)}
MODES = {"eolico": (0, 2, 3, 5, 7, 8, 10), "dorico": (0, 2, 3, 5, 7, 9, 10), "frigio": (0, 1, 3, 5, 7, 8, 10),
         "mayor": (0, 2, 4, 5, 7, 9, 11)}

# El hechizo inconcluso: tonica, quinta, sexta... y cae hasta el segundo grado sin llegar nunca a casa.
TEMA = [(0, 1.5), (4, 0.5), (5, 2), (3, 1), (2, 1), (1, 2)]

# programas General MIDI: (programa, nivel dB, paneo, envio de reverb, corte grave Hz, sostenido)
INST = {
    "violines": (48, -2, -0.35, 0.35, 180, True), "violas": (49, -5, 0.15, 0.35, 120, True),
    "cuerdas": (49, -4, 0.0, 0.4, 90, True), "tremolo": (44, -7, -0.2, 0.45, 150, True),
    "violin": (40, -3, -0.25, 0.3, 180, True), "viola": (41, -3, 0.2, 0.3, 120, True),
    "cello": (42, -1, 0.25, 0.3, 60, True), "bajo": (43, -3, 0.35, 0.25, 30, True),
    "pizz": (45, -4, 0.3, 0.3, 60, False), "arpa": (46, -5, -0.45, 0.4, 80, False),
    "coro": (52, -4, 0.0, 0.55, 110, True), "voces": (53, -5, 0.0, 0.55, 110, True),
    "organo": (19, -7, 0.0, 0.5, 35, True), "armonio": (20, -11, -0.1, 0.3, 90, True),
    "trompas": (60, -4, -0.2, 0.45, 80, True), "metales": (61, -4, 0.15, 0.4, 80, True),
    "trombon": (57, -5, 0.3, 0.4, 60, True), "tuba": (58, -5, 0.3, 0.35, 30, True),
    "oboe": (68, -5, -0.1, 0.4, 200, True), "corno": (69, -4, -0.1, 0.4, 130, True),
    "fagot": (70, -3, 0.1, 0.35, 50, True), "clarinete": (71, -5, -0.3, 0.4, 90, True),
    "flauta": (73, -5, -0.15, 0.4, 220, True), "dulce": (74, -5, -0.15, 0.35, 250, True),
    "violin_popular": (110, -5, 0.3, 0.3, 180, True), "laud": (24, -5, 0.35, 0.3, 80, False),
    "clave": (6, -11, 0.35, 0.35, 150, False), "celesta": (8, -8, 0.4, 0.5, 250, False),
    "campanas": (14, -10, -0.3, 0.6, 150, False), "marimba": (12, -7, 0.4, 0.4, 80, False),
    "kalimba": (108, -10, -0.4, 0.5, 150, False), "timbal": (47, -4, -0.1, 0.4, 30, False),
}


def midi(name):
    m = re.match(r"([A-G])([#b]*)(-?\d)$", name)
    return 12 * (int(m.group(3)) + 1) + PC[m.group(1)] + m.group(2).count("#") - m.group(2).count("b")


def chord(sym):
    """'Gm/Bb' -> (clases de altura, clase del bajo)."""
    m = re.match(r"([A-G][#b]?)([a-z0-9]*)(?:/([A-G][#b]?))?$", sym)
    root = midi(m.group(1) + "0") % 12
    pcs = [(root + i) % 12 for i in QUAL[m.group(2)]]
    return pcs, (midi(m.group(3) + "0") % 12 if m.group(3) else root)


def voicing(prog, lo, hi, n=3):
    """Conduccion de voces: cada acorde toma la disposicion que menos se mueve respecto del anterior."""
    from itertools import combinations
    out, prev = [], None
    center = (lo + hi) / 2
    for sym in prog:
        pcs, _ = chord(sym)
        pool = [p for p in range(lo, hi + 1) if p % 12 in pcs]
        while len(pool) < n:  # acordes de dos notas necesitan mas rango
            pool.append(min(p for p in range(pool[-1] + 1, pool[-1] + 13) if p % 12 in pcs))
        best = None
        for c in combinations(pool, n):
            if len({p % 12 for p in c}) < min(n, len(pcs)):
                continue
            gaps = sum(max(0, 3 - (b - a)) * 4 for a, b in zip(c, c[1:]))
            move = sum(abs(a - b) for a, b in zip(c, prev)) if prev else 0
            cost = move + gaps + 0.25 * abs(np.mean(c) - center)
            if best is None or cost < best[0]:
                best = (cost, c)
        prev = best[1]
        out.append(list(prev))
    return out


class Pieza:
    def __init__(self, bpm, bars, bpb=4):
        self.bpm, self.bars, self.bpb = bpm, bars, bpb
        self.tracks = {}  # clave -> (instrumento, notas [beat, dur, nota, vel], nivel extra, curva cc11)
        self.drums = []  # (beat, tambor, vel)

    def track(self, inst, key=None, db=0.0):
        key = key or inst
        if key not in self.tracks:
            self.tracks[key] = [inst, [], db, []]
        return self.tracks[key][1]

    def note(self, inst, beat, dur, pitch, vel, key=None):
        self.track(inst, key).append((beat, dur, pitch, vel))

    def level(self, key, db):
        self.tracks[key][2] += db

    def swell(self, key, *pts):
        """Curva de dinamica propia: (compas, valor 0..127)."""
        self.tracks[key][3] = [(b * self.bpb, v) for b, v in pts]

    # ---- escritura
    def mel(self, inst, bar, text, vel=80, octave=0, key=None, legato=1.02):
        """'D4:1.5 A4:.5 Bb4:2 | r:1 G4:3' ; cada compas entre barras debe sumar justo."""
        for i, measure in enumerate(text.split("|")):
            beat = (bar + i) * self.bpb
            total = 0.0
            for tok in measure.split():
                name, _, d = tok.partition(":")
                d = float(d or 1)
                if name != "r":
                    accent = 6 if total == 0 else 0
                    self.note(inst, beat + total, d * legato, midi(name) + 12 * octave, vel + accent, key)
                total += d
            if abs(total - self.bpb) > 1e-6:
                raise ValueError(f"compas {bar + i} de {inst}: suma {total}")

    def theme(self, inst, bar, root, mode, vel=80, stretch=1.0, key=None):
        beat = bar * self.bpb
        for deg, d in TEMA:
            pitch = midi(root) + MODES[mode][deg]
            self.note(inst, beat, d * stretch * 1.02, pitch, vel, key)
            beat += d * stretch

    def pad(self, inst, bar, prog, lo, hi, n=3, vel=62, key=None):
        """Acordes sostenidos; las notas comunes se ligan."""
        a, b = midi(lo), midi(hi)
        held = {}
        for i, notes in enumerate(voicing(prog.split(), a, b, n) + [[]]):
            beat = (bar + i) * self.bpb
            for p in list(held):
                if p not in notes:
                    self.note(inst, held[p], beat - held[p] + 0.08, p, vel, key)
                    del held[p]
            for p in notes:
                held.setdefault(p, beat)

    def bass(self, inst, bar, prog, pattern, octave=2, vel=72, key=None):
        """pattern: [(beat, dur, intervalo sobre el bajo del acorde)]."""
        for i, sym in enumerate(prog.split()):
            pcs, low = chord(sym)
            root = 12 * (octave + 1) + low
            for at, d, iv in pattern:
                if iv == 7 and (low + 7) % 12 not in pcs:
                    iv = 0
                self.note(inst, (bar + i) * self.bpb + at, d, root + iv, vel + (6 if at == 0 else -4), key)

    def arp(self, inst, bar, prog, lo, order, step, vel=60, dur=None, key=None, n=4):
        """Arpegio: order son indices sobre la disposicion del acorde (None = silencio)."""
        a = midi(lo)
        for i, notes in enumerate(voicing(prog.split(), a, a + 19, n)):
            for k in range(int(round(self.bpb / step))):
                idx = order[k % len(order)]
                if idx is not None:
                    v = vel + (10 if k == 0 else 4 if k % 2 == 0 else -4)
                    self.note(inst, (bar + i) * self.bpb + k * step, dur or step * 2, notes[idx], v, key)

    def drum(self, name, bar, count, pattern, vel=90):
        """pattern de un compas: 'X' acento, 'x' normal, 'o' suave, '.' silencio."""
        step = self.bpb / len(pattern)
        for i in range(count):
            for k, ch in enumerate(pattern):
                if ch != ".":
                    self.drums.append(((bar + i) * self.bpb + k * step, name, vel * {"X": 1.15, "x": 0.85, "o": 0.5}[ch]))


# ---------------------------------------------------------------- percusion sintetizada

def _membrane(f, t60, noise_amt, lo, hi):
    ratios = [1, 1.59, 2.14, 2.3, 2.65, 2.92]
    body = modal([f * r for r in ratios], [t60 * 0.75 ** i for i in range(6)], [0.7 ** i for i in range(6)])
    head = drop(t60, f * 1.6, f, 0.025, t60)
    skin = burst(0.09, lo, hi, 0.001, 0.07)
    return mix((body, 0.6), (head, 0.8), (skin, noise_amt))


DRUMS = {
    "marco": (lambda: _membrane(105, 0.35, 0.5, 300, 3500), -7, -0.25),
    "marco_agudo": (lambda: _membrane(190, 0.18, 0.7, 900, 5000), -12, 0.25),
    "taiko": (lambda: sat(_membrane(58, 0.9, 0.6, 80, 2000), 1.8), -1, 0.0),
    "taiko2": (lambda: sat(_membrane(84, 0.55, 0.6, 150, 2500), 1.6), -5, 0.3),
    "aro": (lambda: mix((strike("madera", 820, size=0.3, sec=0.06), 1.0), (click(0.003, 2000, 8000), 0.5)), -13, -0.35),
    "sonaja": (lambda: burst(0.09, 4500, 11000, 0.012, 0.07), -20, 0.45),
    "yunque": (lambda: mix((strike("metal", 900, size=0.5, sec=0.4), 1.0), (click(0.004, 2000, 10000), 0.6)), -14, 0.3),
    "platillo": (lambda: hp(noise(3.0), 3500) * curve(3.0, (0, 0), (0.45, 1), (0.5, 0.6), (1, 0)) ** 2, -18, 0.0),
}


def _activity(x):
    """RMS solo donde el instrumento suena (para nivelar pistas del soundfont)."""
    p = np.mean(x ** 2, axis=1)
    k = ns(0.1)
    blocks = p[: len(p) // k * k].reshape(-1, k).mean(axis=1)
    on = blocks[blocks > blocks.max() * 0.02]
    return np.sqrt(on.mean()) if len(on) else 1.0


def mixdown(pieza, synth_, loop=True, space="hall"):
    """Renderiza cada pista, la ecualiza, panea, reverbera y pliega la cola sobre el comienzo."""
    spb = 60.0 / pieza.bpm
    body = ns(pieza.bars * pieza.bpb * spb)
    total = body + ns(6.0)
    dry = np.zeros((total, 2))
    send = np.zeros((total, 2))
    g = rng()
    for inst, notes, extra, curve_pts in pieza.tracks.values():
        prog, level, pan, wet, cut, sustained = INST[inst]
        events = []
        for beat, d, pitch, vel in notes:
            on = max(0, int((beat * spb + g.normal(0, 0.007)) * SR))
            off = max(on + ns(0.05), int(((beat + d) * spb + g.normal(0, 0.006)) * SR))
            v = int(np.clip(vel + g.normal(0, 4), 8, 127))
            events.append((off, 0, "off", pitch, 0))
            events.append((on, 2, "on", pitch, v))
        # CC11: curva propia o, en sostenidos, un arco de 4 compases
        if not curve_pts:
            if sustained:
                beats = pieza.bars * pieza.bpb
                curve_pts = [(b, v) for k in range(0, beats + 1, 4 * pieza.bpb)
                             for b, v in ((k, 84), (k + 2.5 * pieza.bpb, 112)) if b <= beats] + [(beats, 84)]
            else:
                curve_pts = [(0, 108)]
        xs, ys = zip(*sorted(curve_pts))
        step = ns(0.05)
        for s in range(0, total, step):
            events.append((s, 1, "cc", 11, int(np.interp(s / SR / spb, xs, ys))))
        x = synth_.render(prog, events, total)
        x = hp(x, cut)
        x *= 10 ** ((level + extra - 22) / 20) / _activity(x)
        x[:, 0] *= min(1.0, 1 - pan)
        x[:, 1] *= min(1.0, 1 + pan)
        dry += x
        send += x * wet
    if pieza.drums:
        bank = {}
        for name in sorted({d[1] for d in pieza.drums}):
            bank[name] = [norm(DRUMS[name][0]()) for _ in range(3)]
        for beat, name, vel in pieza.drums:
            _, db, pan = DRUMS[name]
            x = bank[name][int(g.integers(3))]
            at = max(0, int((beat * spb + g.normal(0, 0.005)) * SR))
            amp = 10 ** ((db - 9) / 20) * (vel / 100) ** 1.6 * g.uniform(0.9, 1.1)
            seg = x[: total - at] * amp
            stereo = np.stack([seg * min(1.0, 1 - pan), seg * min(1.0, 1 + pan)], axis=1)
            dry[at:at + len(seg)] += stereo
            send[at:at + len(seg)] += stereo * 0.28
    wet_sig = np.stack([signal.fftconvolve(send[:, c], ir(space, c))[: total + ns(1.0)] for c in range(2)], axis=1)
    y = np.pad(dry, ((0, len(wet_sig) - total), (0, 0))) + wet_sig * 0.55
    if not loop:
        return y
    out = y[:body].copy()
    for start in range(body, len(y), body):  # la cola suena sobre el comienzo
        seg = y[start:start + body]
        out[:len(seg)] += seg
    return out
