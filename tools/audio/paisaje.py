"""Sonidos puntuales del paisaje (assets/audio/sfx/paisaje_*.wav): python3 tools/audio/paisaje.py"""
import os

import numpy as np

import amb
from synth import *  # noqa: F403

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "audio", "sfx")
LOOP = 6.0


def periodic_noise(lo, hi):
    n = ns(LOOP)
    f = np.fft.rfftfreq(n, 1 / SR)
    shape = 1 / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4)
    y = np.fft.irfft(shape * np.exp(1j * rng().uniform(0, TAU, len(f))), n)
    return norm(y)


def tt():
    return np.arange(ns(LOOP)) / SR


def hojas():
    gust = 0.55 + 0.45 * np.sin(TAU * tt() / LOOP) * np.sin(TAU * 3 * tt() / LOOP)
    return periodic_noise(1800, 7500) * gust * (1 + 0.5 * periodic_noise(8, 30))


def grillos():
    t = tt()
    out = np.zeros_like(t)
    for f, rate, ph in ((4300, 2, 0.0), (4750, 3, 0.4), (3900, 1, 0.7)):
        gate = np.clip(np.sin(TAU * (rate * t + ph)), 0, 1) ** 2 * np.clip(np.sin(TAU * 30 * t), 0, 1)
        out += np.sin(TAU * f * t) * gate
    return out


def cigarras():
    t = tt()
    swell = 0.35 + 0.65 * np.clip(np.sin(TAU * t / LOOP * 2), 0, 1)
    return periodic_noise(4200, 6500) * (0.6 + 0.4 * np.sin(TAU * 110 * t)) * swell


def caw():
    d = 0.32
    f = curve(d, (0, 620), (0.3, 700), (1, 470))
    x = sum(sine(d, f * k) / k for k in range(1, 9)) * (1 + 0.8 * noise(d))
    return x * curve(d, (0, 0), (0.08, 1), (0.7, 0.8), (1, 0))


def croak():
    d = 0.28
    x = sine(d, 190) + 0.6 * sine(d, 380) + 0.3 * sine(d, 950)
    return x * np.clip(sine(d, 38), 0, 1) * curve(d, (0, 0), (0.1, 1), (0.8, 0.8), (1, 0))


def bark():
    d = 0.22
    x = sum(sine(d, curve(d, (0, 430), (0.3, 520), (1, 300)) * k) / k for k in range(1, 7))
    return x * (1 + 0.5 * noise(d)) * env(d, 0.005, 0.18)


ONCE = {
    "paisaje_pajaro_1": amb.bird, "paisaje_pajaro_2": amb.bird, "paisaje_pajaro_3": amb.bird,
    "paisaje_buho": amb.owl,
    "paisaje_cuervo": lambda: mix((caw(), 1.0), (caw(), 0.8, 0.42)),
    "paisaje_rana": lambda: mix((croak(), 1.0), (croak(), 0.8, 0.36)),
    "paisaje_perro": lambda: mix((bark(), 1.0), (bark(), 0.9, 0.3)),
    "paisaje_campana": lambda: amb.bell(330.0, 3),
    "paisaje_martillo": amb.hammer,
    "paisaje_gota": amb.drip,
}

if __name__ == "__main__":
    for name, fn in (("paisaje_hojas", hojas), ("paisaje_grillos", grillos), ("paisaje_cigarras", cigarras)):
        seed(name)
        write_wav(os.path.join(OUT, name + ".wav"), norm(fn(), 0.3), True)
    for name, fn in ONCE.items():
        seed(name)
        write_wav(os.path.join(OUT, name + ".wav"), fade(norm(fn(), 0.5), 0.003, 0.03), False)
    print("paisaje ok")
