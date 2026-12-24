"""Ambientes: loops estereo de 48 s periodicos por construccion (ruido por FFT, eventos y reverb circulares)."""
import os

import numpy as np

import sfx
from synth import *  # noqa: F403

DUR = 48.0
N = ns(DUR)
F = np.fft.rfftfreq(N, 1 / SR)
T = np.arange(N) / SR


def band(lo, hi, slope=0.5):
    """Ruido estereo periodico: banda [lo, hi] con caida 1/f^slope. RMS 0.1."""
    f = np.maximum(F, 20)
    shape = 1 / f ** slope / (1 + (lo / f) ** 4) / (1 + (f / hi) ** 4)
    shape[F < 20] = 0
    out = np.empty((N, 2))
    for ch in range(2):
        spec = shape * np.exp(1j * rng().uniform(0, TAU, len(F)))
        y = np.fft.irfft(spec, N)
        out[:, ch] = y / np.sqrt(np.mean(y ** 2)) * 0.1
    return out


def lfo(*cycles, lo=0.0, hi=1.0, sharp=1.0):
    """Curva lenta periodica (ciclos enteros por loop)."""
    x = sum(np.sin(TAU * c * T / DUR + rnd(0, TAU)) for c in cycles)
    x = (x - x.min()) / (x.max() - x.min())
    return lo + (hi - lo) * x ** sharp


def pjitter(rate, depth):
    """Como jitter() pero periodico."""
    k = int(DUR * rate)
    pts = rng().standard_normal(k)
    return 1 + depth * np.interp(T * rate, np.arange(k), pts, period=k)


def cyc(x, fc, q):
    """Filtro variable sin costura: precalienta con el final del loop."""
    pad = ns(2)
    fc = np.broadcast_to(fc, (N,))
    return np.stack([svf(np.concatenate([x[-pad:, c], x[:, c]]), np.concatenate([fc[-pad:], fc]), q)[pad:]
                     for c in range(2)], axis=1)


def place(buf, x, at, gain=1.0, pan=0.0):
    """Suma un evento mono en el instante 'at' dando la vuelta al loop."""
    x = fade(norm(x), 0.002, 0.02) * gain
    i = int(at * SR) % N
    idx = (np.arange(len(x)) + i) % N
    a = (pan + 1) * np.pi / 4
    np.add.at(buf[:, 0], idx, x * np.cos(a))
    np.add.at(buf[:, 1], idx, x * np.sin(a))


def events(buf, every, fn, gain=1.0, spread=0.9, jit=0.7):
    """Eventos esparcidos: uno cada 'every' segundos en promedio, sin amontonarse."""
    n = max(1, int(round(DUR / every)))
    start = rnd(0, every)
    for k in range(n):
        place(buf, fn(), start + (k + rnd(-jit, jit) / 2) * DUR / n, gain * rnd(0.5, 1.0), rnd(-spread, spread))


def crev(x, space, wet):
    out = np.empty_like(x)
    for c in range(2):
        h = np.zeros(N)
        imp = ir(space, c)
        h[:len(imp)] = imp
        w = np.fft.irfft(np.fft.rfft(x[:, c]) * np.fft.rfft(h), N)
        out[:, c] = x[:, c] * (1 - wet * 0.5) + w * wet
    return out


def far(x, cut=1800):
    return lp(x, cut)


def zeros():
    return np.zeros((N, 2))


# ---------------------------------------------------------------- eventos

def chirp(f0, f1, d, trill=0.0):
    f = curve(d, (0, f0), (0.6, f1), (1, f1 * 0.9))
    if trill:
        f = f * (1 + 0.08 * sine(d, trill, 0))
    return (sine(d, f) + 0.2 * sine(d, f * 2)) * curve(d, (0, 0), (0.2, 1), (0.7, 0.6), (1, 0))


def bird():
    kind = int(rng().integers(4))
    base = [3200, 2300, 4100, 1700][kind] * rnd(0.9, 1.15)
    if kind == 0:  # pio repetido
        return mix(*[(chirp(base, base * 1.3, 0.07), 1.0, k * 0.13) for k in range(int(rng().integers(2, 6)))])
    if kind == 1:  # dos notas
        return mix((chirp(base, base, 0.22), 1.0), (chirp(base * 0.8, base * 0.78, 0.3), 0.9, 0.3))
    if kind == 2:  # trino
        return chirp(base, base * 0.9, rnd(0.5, 1.0), rnd(18, 32))
    return mix((chirp(base, base * 2, 0.12), 1.0), (chirp(base * 1.9, base * 1.2, 0.18), 0.8, 0.17), (chirp(base * 1.5, base * 1.6, 0.1), 0.6, 0.42))


def owl():
    def hoot(d, f):
        h = sine(d, curve(d, (0, f * 0.94), (0.3, f), (1, f * 0.92))) + 0.12 * sine(d, f * 2)
        return (h + 0.08 * svf(noise(d), f, 6)) * curve(d, (0, 0), (0.25, 1), (0.7, 0.8), (1, 0))

    f = rnd(330, 390)
    return mix((hoot(0.45, f), 1.0), (hoot(0.18, f * 0.97), 0.6, 0.75), (hoot(0.65, f * 0.96), 0.9, 1.02))


def howl():
    d = rnd(2.8, 3.6)
    f = curve(d, (0, 260), (0.25, 430), (0.7, 400), (1, 250)) * (1 + 0.012 * sine(d, 5))
    v = voice(d, f, "uou", 1.0, breath=0.25, rough=0.008, drive=1.1)
    return far(v * curve(d, (0, 0), (0.2, 1), (0.75, 0.6), (1, 0)), 1400)


def tree_creak():
    return far(sfx.creak(rnd(0.8, 1.6), rnd(14, 24), rnd(30, 48), (rnd(190, 260), rnd(430, 560), rnd(900, 1200))), 2500)


def twig():
    return mix(*[(click(0.004, 900, rnd(3000, 7000)), rnd(0.4, 1), rnd(0, 0.18)) for _ in range(3)])


def woodpecker():
    return mix(*[(strike("madera", 620, size=0.5, sec=0.07, jitter=0.01), 1.0 - k * 0.05, k * 0.062) for k in range(11)])


def drip():
    f = rnd(700, 2200)
    d = 0.09
    x = sine(d, curve(d, (0, f), (0.4, f * 1.5), (1, f * 1.8))) * env(d, 0.001, 0.07)
    return np.pad(x, (0, ns(0.05)))


def bubble():
    f = rnd(180, 700)
    d = rnd(0.04, 0.11)
    return sine(d, curve(d, (0, f), (1, f * rnd(1.6, 2.6)))) * env(d, 0.008, d * 0.9)


def frog():
    f = float(rng().choice([95, 140, 210, 620])) * rnd(0.9, 1.1)
    one = voice(0.14, curve(0.14, (0, f), (1, f * 1.15)), "oa" if f < 400 else "ei", 1.2 if f < 400 else 1.6, breath=0.1,
                growl=0.7, drive=2) * env(0.14, 0.015, 0.12, 0.05)
    return far(mix(*[(one, rnd(0.6, 1), k * rnd(0.17, 0.2)) for k in range(int(rng().integers(1, 5)))]), 3000)


def cricket_bed(buf, voices=4, gain=0.05):
    for k in range(voices):
        f = rnd(3900, 5200)
        rate = round(rnd(1.4, 2.4) * DUR) / DUR
        pulse = round(rnd(28, 40) * DUR) / DUR
        ph = (T * rate + rnd()) % 1
        gate = np.clip(np.sin(np.pi * ph / 0.45), 0, None) * (ph < 0.45)
        x = np.sin(TAU * round(f * DUR) / DUR * T) * gate * (0.5 - 0.5 * np.cos(TAU * pulse * T)) * lfo(2, 3, 5, lo=0.3)
        pan = -0.8 + 1.6 * k / max(1, voices - 1)
        buf[:, 0] += x * gain * (1 - pan) / 2
        buf[:, 1] += x * gain * (1 + pan) / 2


def syllables(f0, n, tract):
    vows = [str(v) for v in rng().choice(list("aeiou"), n)]
    d = n * rnd(0.14, 0.2)
    contour = f0 * jitter(d, 4, 0.14)
    return voice(d, contour, vows, tract, breath=0.5, rough=0.02, drive=1.2) * sfx_phrase(d, n)


def sfx_phrase(d, n):
    from criaturas import phrase
    return phrase(d, n, 0.35)


def babble(buf, count, gain, cut=1500):
    """Murmullo: muchas frases sin palabras, lejanas y superpuestas."""
    for _ in range(count):
        f = float(rng().choice([105, 125, 145, 200, 230])) * rnd(0.9, 1.1)
        v = syllables(f, int(rng().integers(3, 9)), 1.0 if f < 170 else 1.15)
        place(buf, far(v, rnd(cut * 0.6, cut * 1.4)), rnd(0, DUR), gain * rnd(0.3, 1.0), rnd(-1, 1))


def laugh():
    d = 0.9
    f = curve(d, (0, rnd(170, 260)), (1, 140))
    return far(voice(d, f, "aaa", 1.05, breath=0.8, drive=1.4) * sfx_phrase(d, 5), 2200)


def hammer():
    one = lambda: sfx.anvil(rnd(770, 800))
    return far(mix((one(), 1.0), (one(), 0.7, 0.55), (one(), 0.9, 1.1), (one(), 0.4, 1.35)), 3500)


def bell(f=220.0, strikes=1):
    return mix(*[(strike("campana", f, size=1.3, sec=3.5, jitter=0.002), 1.0, k * 1.6) for k in range(strikes)])


def cluck():
    one = voice(0.09, curve(0.09, (0, 520), (1, 380)), "oa", 1.7, breath=0.3, growl=0.3) * env(0.09, 0.008, 0.08)
    return far(mix(*[(one, rnd(0.5, 1), k * rnd(0.14, 0.24)) for k in range(int(rng().integers(2, 6)))]), 3500)


def dog():
    one = voice(0.18, curve(0.18, (0, 420), (0.3, 520), (1, 280)), "oau", 1.1, breath=0.5, growl=0.5, drive=2.5) * env(0.18, 0.01, 0.15)
    return far(mix((one, 1.0), (one, 0.8, 0.32)), 1300)


def stone_far():
    d = rnd(1.2, 2.2)
    return far(sfx.grind(d, 60, 600) * curve(d, (0, 0), (0.3, 1), (1, 0)), 900)


def rockfall():
    return far(grains(2.0, 14, lambda u: strike("piedra", rnd(150, 900), size=rnd(0.5, 2), sec=0.12), lambda u: (1 - u) ** 1.5), 2500)


def chain():
    return far(mix(*[(strike("metal", rnd(900, 2400), size=0.15, sec=0.12), rnd(0.3, 1), rnd(0, 0.9)) for _ in range(9)]), 4000)


def mug():
    return mix((strike("madera", rnd(300, 450), sec=0.1), 1.0), (strike("metal", rnd(1800, 2600), size=0.08, sec=0.08), 0.35))


def eagle():
    d = 1.1
    f = curve(d, (0, 2500), (0.15, 2900), (1, 1700)) * jitter(d, 45, 0.04)
    return (saw(d, f) * 0.4 + sine(d, f)) * curve(d, (0, 0), (0.1, 1), (0.6, 0.6), (1, 0))


def pops(buf, rate, gain):
    """Chisporroteo de leña: chasquidos sueltos y algun estallido."""
    for _ in range(int(rate * DUR)):
        big = rnd() < 0.06
        x = mix((click(rnd(0.001, 0.004), rnd(600, 2500), rnd(3000, 10000)), 1.0),
                (strike("madera", rnd(500, 1400), size=0.2, sec=0.04), 0.5 if big else 0.15))
        place(buf, x, rnd(0, DUR), gain * (rnd(0.7, 1.0) if big else rnd(0.05, 0.35)), rnd(-0.6, 0.6))


def droplets(buf, rate, gain, lo=1500, hi=7000):
    for _ in range(int(rate * DUR)):
        x = burst(rnd(0.002, 0.012), rnd(lo, lo * 2), rnd(hi * 0.6, hi), 0.0005)
        place(buf, x, rnd(0, DUR), gain * rnd(0.1, 1.0) ** 2, rnd(-1, 1))


def wind(gust, f_lo, f_hi, q=1.2, level=1.0):
    g = lfo(*gust, lo=0.2, hi=1.0, sharp=1.6)
    body = cyc(band(60, 3000, 0.8), f_lo + (f_hi - f_lo) * g, q)
    return body * (g * level)[:, None]


def leaves(gust, level):
    g = lfo(*gust, sharp=2.0)
    flutter = np.stack([pjitter(14, 0.5) for _ in range(2)], axis=1)
    return band(2200, 9000, 0.2) * (g * level)[:, None] * np.clip(flutter, 0.1, 2)


def drone(freqs, level):
    out = zeros()
    for k, f in enumerate(freqs):
        f = round(f * DUR) / DUR  # ciclos enteros
        for c in range(2):
            out[:, c] += np.sin(TAU * (f + c / DUR * (k + 1)) * T + rnd(0, TAU)) * lfo(1 + k % 3, 3 + k, lo=0.35) / (1 + k * 0.6)
    return out * level


# ---------------------------------------------------------------- escenas  (devuelven buffer y LUFS objetivo)

def bosque_dia():
    b = wind((2, 3, 5), 250, 700, 0.8, 0.5) + leaves((2, 3, 7), 0.45)
    fx = zeros()
    events(fx, 2.2, bird, 0.14)
    events(fx, 3.5, lambda: far(bird(), 3500), 0.06)
    events(fx, 14, tree_creak, 0.12)
    events(fx, 24, woodpecker, 0.09)
    events(fx, 11, twig, 0.07)
    return b + crev(fx, "forest", 0.45), -25


def bosque_noche():
    b = wind((2, 3, 5), 180, 500, 0.8, 0.5) + leaves((2, 5), 0.2) + drone([58, 87.5], 0.008)
    cricket_bed(b, 5, 0.035)
    fx = zeros()
    events(fx, 11, owl, 0.2)
    events(fx, 24, howl, 0.11)
    events(fx, 9, tree_creak, 0.1)
    events(fx, 13, twig, 0.08)
    return b + crev(fx, "forest", 0.55), -26


def aldea():
    b = wind((2, 3), 250, 600, 0.8, 0.3) + leaves((3, 5), 0.18)
    fx = zeros()
    events(fx, 3.5, bird, 0.09)
    events(fx, 12, hammer, 0.13, 0.5)
    events(fx, 10, cluck, 0.08)
    events(fx, 22, dog, 0.08)
    events(fx, 18, lambda: far(sfx.creak(1.0, 8, 22, (520, 1150, 2100)), 3000), 0.08)
    babble(fx, 26, 0.05, 1200)
    return b + crev(fx, "open", 0.3), -26


def pantano():
    b = band(80, 700, 0.9) * 0.3 + leaves((2, 3), 0.08) + drone([49, 73.6, 98.3], 0.012)
    cricket_bed(b, 3, 0.018)
    for k in range(2):  # zumbido de insectos que van y vienen
        f = round(rnd(380, 620) * DUR) / DUR
        x = np.sin(TAU * f * T + 3 * np.sin(TAU * round(7 * DUR) / DUR * T)) * lfo(5 + k, 8, sharp=6)
        b[:, k] += 0.018 * x
    fx = zeros()
    events(fx, 1.6, frog, 0.14)
    events(fx, 0.9, bubble, 0.1)
    events(fx, 3, drip, 0.07)
    events(fx, 17, lambda: far(chirp(900, 620, 0.9, 7), 2500), 0.08)
    events(fx, 15, tree_creak, 0.07)
    return b + crev(fx, "forest", 0.5), -26


def montana():
    b = wind((3, 4, 7), 220, 900, 1.6, 1.0) + wind((2, 5, 9), 900, 2200, 14, 0.16) + band(40, 180, 0.8) * lfo(2, 3, lo=0.2)[:, None] * 0.5
    fx = zeros()
    events(fx, 19, rockfall, 0.1)
    events(fx, 23, eagle, 0.08)
    events(fx, 12, lambda: far(strike("hielo", rnd(150, 400), size=1.5, sec=0.6), 2500), 0.09)
    return b + crev(fx, "cave", 0.6), -25


def ciudad():
    b = band(70, 500, 0.8) * lfo(3, 5, lo=0.25, hi=0.45)[:, None] + wind((2, 3), 300, 700, 0.8, 0.25)
    fx = zeros()
    babble(fx, 140, 0.07, 1600)
    events(fx, 7, hammer, 0.04)
    events(fx, 4, mug, 0.03)
    events(fx, 5, lambda: far(mix(*[(strike("piedra", rnd(380, 520), size=0.6, sec=0.06), 1.0, k * 0.27 + (k % 2) * 0.09)
                                    for k in range(12)]), 3000), 0.06)
    events(fx, 9, lambda: far(sfx.creak(1.4, 6, 14, (260, 610, 1300)), 1800), 0.06)
    events(fx, 6, lambda: far(chirp(1500, 900, 0.3, 14), 3000), 0.04)
    place(fx, far(bell(174.6, 4), 2500), 11.0, 0.14, 0.4)
    return b + crev(fx, "open", 0.4), -25


def cripta():
    b = drone([41.2, 61.8, 82.6, 123.5], 0.03) + band(90, 400, 0.8) * lfo(2, 3, lo=0.1, hi=0.3)[:, None]
    fx = zeros()
    events(fx, 2.8, drip, 0.12)
    events(fx, 14, stone_far, 0.13)
    events(fx, 17, chain, 0.07)
    events(fx, 12, lambda: far(whisper(2.0, [str(v) for v in rng().choice(list("aeiou"), 5)], 0.9) * sfx_phrase(2.0, 6), 4000), 0.05)
    return b + crev(fx, "crypt", 0.65), -27


def caverna():
    b = drone([36.7, 55.1], 0.018) + wind((2, 3), 150, 420, 2.5, 0.45) + band(1200, 5000, 0.5) * 0.02
    fx = zeros()
    events(fx, 1.3, drip, 0.16)
    events(fx, 5, lambda: grains(0.8, 18, lambda u: bubble()), 0.05)
    events(fx, 20, rockfall, 0.09)
    return b + crev(fx, "cave", 0.6), -27


def abismo():
    b = drone([32.7, 34.6, 49.0, 65.4, 69.3], 0.035) + wind((1, 2, 3), 90, 380, 5, 0.6)
    fx = zeros()

    def voices():
        f = float(rng().choice([73.4, 77.8, 110, 116.5, 155.6]))
        v = voice(3.5, f * jitter(3.5, 3, 0.015), [str(x) for x in rng().choice(list("aou"), 3)], 0.85, breath=0.9, drive=1.2)
        return rev(v * env(3.5, 0.02, 3.4, 0.3))

    events(fx, 6, voices, 0.12)
    events(fx, 7, lambda: sfx.chime(rnd(600, 1900), 2.5, (1, 2.76, 4.07)), 0.035)
    events(fx, 16, lambda: far(drop(2.5, 70, 24, 0.5, 2.3), 200), 0.25, 0.3)
    events(fx, 11, lambda: rev(sfx.dark_whisper(1.8)), 0.09)
    return b + crev(fx, "cave", 0.75), -26


def lluvia():
    b = band(400, 9000, 0.35) * lfo(3, 5, 8, lo=0.55, hi=0.75)[:, None] + band(100, 900, 0.9) * 0.3
    droplets(b, 70, 0.07)
    fx = zeros()
    events(fx, 0.5, drip, 0.035, 1.0)
    return b + crev(fx, "forest", 0.4), -23


def viento():
    return (wind((2, 5, 7), 200, 800, 1.4, 1.0) + wind((3, 4, 9), 600, 1700, 10, 0.2) + leaves((2, 5, 7), 0.25)), -24


def tormenta():
    b = band(300, 9000, 0.35) * lfo(4, 7, lo=0.6, hi=0.95)[:, None] + wind((3, 5, 8), 200, 1000, 2.0, 1.1)
    b += band(35, 160, 0.8) * lfo(3, 4, lo=0.1, hi=0.8)[:, None]
    droplets(b, 60, 0.07)
    fx = zeros()
    for k, at in enumerate((6.0, 21.5, 37.0)):
        place(fx, far(sfx.trueno(k + 1), 2500 + k * 800), at, 0.55 - 0.1 * k, (-0.5, 0.6, 0.0)[k])
    return b + fx, -21


def fuego():
    flick = np.stack([np.clip(pjitter(9, 0.35), 0.3, 2)] * 2, axis=1)
    b = band(60, 500, 0.9) * flick * 0.55 + band(2000, 8000, 0.3) * lfo(5, 9, lo=0.01, hi=0.05)[:, None]
    pops(b, 9, 0.3)
    return b, -26


def rio():
    b = band(250, 3500, 0.5) * lfo(7, 11, 17, lo=0.3, hi=0.55)[:, None] + band(2500, 8000, 0.2) * 0.1
    for _ in range(int(DUR * 28)):
        place(b, bubble(), rnd(0, DUR), 0.05 * rnd(0.2, 1.0), rnd(-0.9, 0.9))
    return b, -24


def forja():
    b = band(60, 600, 0.9) * lfo(4, 6, lo=0.25, hi=0.4)[:, None]
    pops(b, 4, 0.14)
    fx = zeros()

    def bellows():
        d = 2.2
        return svf(noise(d), curve(d, (0, 250), (0.4, 900), (1, 300)), 1.2) * curve(d, (0, 0), (0.4, 1), (0.55, 0.3), (0.8, 0.6), (1, 0))

    for k in range(12):
        place(fx, bellows(), k * 4.0, 0.12, -0.4)
    for start in (3.0, 15.0, 27.0, 39.0):
        for j, g in enumerate((1.0, 0.7, 0.95, 0.5, 0.45)):
            place(fx, sfx.anvil(rnd(775, 795)), start + (0, 0.6, 1.2, 1.62, 1.82)[j], 0.28 * g, 0.25)
    for at in (10.5, 34.0):
        place(fx, hp(noise(1.6), 2500) * env(1.6, 0.02, 1.4), at, 0.14, 0.5)
    events(fx, 13, chain, 0.04)
    return b + crev(fx, "room", 0.35), -23


def taberna():
    b = band(70, 450, 0.9) * 0.14
    pops(b, 3, 0.09)
    fx = zeros()
    babble(fx, 120, 0.09, 2200)
    events(fx, 1.8, mug, 0.07)
    events(fx, 12, laugh, 0.12)
    events(fx, 9, lambda: far(sfx.creak(0.5, 20, 45), 2500), 0.05)
    # laud al fondo: frase modal en re dorico
    scale = [62, 65, 67, 69, 72, 71, 69, 67, 65, 64, 62, 57]
    for start in (2.0, 26.0):
        for k, m in enumerate(scale + scale[2:9] + [62]):
            note = pluck(440 * 2 ** ((m - 69) / 12), 1.2, 0.996, 0.35)
            place(fx, note, start + k * 0.45 + rnd(-0.015, 0.015), 0.08, -0.45)
    return b + crev(fx, "room", 0.45), -24


SCENES = ["bosque_dia", "bosque_noche", "aldea", "pantano", "montana", "ciudad", "cripta", "abismo", "caverna",
          "lluvia", "viento", "tormenta", "fuego", "rio", "forja", "taberna"]


def render(out_dir, only=None):
    os.makedirs(out_dir, exist_ok=True)
    for name in SCENES:
        if only and not any(o in name for o in only):
            continue
        seed("amb_" + name)
        x, target = globals()[name]()
        write_ogg(os.path.join(out_dir, name + ".ogg"), master(x, target, comp=False))
