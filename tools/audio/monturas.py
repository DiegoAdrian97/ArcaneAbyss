"""Silbido, voces de las monturas y aleteo: python3 tools/audio/monturas.py"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from synth import *  # noqa: E402,F403
from synth import SR, TAU  # noqa: E402

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/audio/sfx")


def silbido():
    def note(sec, pts):
        f = curve(sec, *pts) * jitter(sec, 14, 0.006)
        return (sine(sec, f) + 0.12 * sine(sec, f * 2) + bp(noise(sec), 1500, 5200) * 0.22) * env(sec, 0.025, 0.35, sec - 0.12)
    return mix((note(0.22, ((0, 1250), (0.5, 1900), (1, 1850))), 0.8), (note(0.5, ((0, 1700), (0.25, 2650), (0.7, 2350), (1, 1500))), 1.0, 0.27))


def caballo():
    sec = 1.35
    f = curve(sec, (0, 620), (0.12, 980), (0.45, 820), (1, 360)) * (1 + 0.09 * np.sin(TAU * np.cumsum(curve(sec, (0, 9), (1, 14))) / SR))
    y = voice(sec, f, ["i", "e", "a"], 0.75, breath=0.35, growl=0.35, rough=0.05, drive=2.2) * curve(sec, (0, 0), (0.05, 1), (0.6, 0.8), (1, 0))
    snort = bp(noise(0.4), 250, 2400) * (0.55 + 0.45 * np.sin(TAU * 26 * np.arange(ns(0.4)) / SR)) * env(0.4, 0.02, 0.3, 0.05)
    return mix((y, 1.0), (snort, 1.3, 1.22))


def buey():
    sec = 1.7
    f = curve(sec, (0, 88), (0.2, 118), (0.7, 112), (1, 74))
    return voice(sec, f, ["u", "o", "a", "u"], 1.45, breath=0.18, growl=0.25, rough=0.02, sub=0.5, drive=2.0) * curve(sec, (0, 0), (0.1, 0.8), (0.7, 1), (1, 0))


def pantera():
    sec = 1.15
    f = curve(sec, (0, 72), (0.25, 105), (1, 58))
    y = voice(sec, f, ["a", "o", "e"], 1.2, breath=0.7, growl=0.95, rough=0.12, sub=0.35, drive=3.6)
    return y * (0.65 + 0.35 * np.sin(TAU * 21 * np.arange(ns(sec)) / SR)) * curve(sec, (0, 0), (0.08, 1), (0.55, 0.75), (1, 0))


def grifo():
    sec = 1.05
    f = curve(sec, (0, 1500), (0.1, 2350), (0.55, 2050), (1, 1250)) * jitter(sec, 40, 0.035)
    eagle = (saw(sec, f) * 0.35 + sine(sec, f) * 0.5 + bp(noise(sec), 1800, 6500) * 0.6) * curve(sec, (0, 0), (0.04, 1), (0.5, 0.7), (1, 0))
    lion = voice(sec, curve(sec, (0, 95), (0.4, 140), (1, 70)), ["a", "o"], 1.3, breath=0.5, growl=0.8, rough=0.1, drive=3.0) * curve(sec, (0, 0), (0.2, 1), (1, 0))
    return mix((hp(eagle, 700), 0.8), (lion, 0.55, 0.12))


def aleteo():
    beat = lambda k: whoosh(0.42, 110, 620, 150, 1.2, 0.4, 0.8) + lp(noise(0.42), 170) * env(0.42, 0.03, 0.25) * 2.0
    return mix((beat(0), 1.0), (beat(1), 0.8, 0.36))


def save(name, y, peak):
    from scipy.io import wavfile
    y = np.asarray(y, float)
    if y.ndim > 1:
        y = y.mean(1)
    n = min(len(y), ns(0.02))
    y[-n:] *= np.linspace(1, 0, n)
    y = y / np.abs(y).max() * peak
    wavfile.write(os.path.join(OUT, name + ".wav"), SR, (y * 32767).astype(np.int16))
    print(name, "%.2f s" % (len(y) / SR))


if __name__ == "__main__":
    save("silbido", silbido(), 0.6)
    for k, f in (("caballo", caballo), ("buey", buey), ("pantera", pantera), ("grifo", grifo)):
        for i in (1, 2):
            save("montura_%s_%d" % (k, i), f(), 0.8)
    for i in (1, 2, 3):
        save("aleteo_%d" % i, aleteo(), 0.75)
