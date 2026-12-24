"""Efectos: cada nombre de docs/arq/03_audio.md -> una receta por capas. WAV mono 44.1 kHz."""
import os

import numpy as np

from synth import *  # noqa: F403

SFX = {}  # nombre -> (receta, loudness objetivo, es_loop)


def add(name, fn, loud=-14.0, loop=False, n=1):
    for i in range(1, n + 1):
        SFX[f"{name}_{i}" if n > 1 else name] = ((lambda i=i: fn(i)) if n > 1 else fn, loud, loop)


def sfx(loud=-14.0, loop=False, n=1, name=None):
    def deco(fn):
        add(name or fn.__name__, fn, loud, loop, n)
        return fn
    return deco


def vary(x, amt=0.12):
    return x * rnd(1 - amt, 1 + amt)


# ---------------------------------------------------------------- pasos y movimiento

def step_tierra():
    thud = drop(0.14, vary(110), 55, 0.02, 0.1)
    soil = burst(0.16, 150, vary(1800, 0.3), 0.006, 0.11)
    bits = grains(0.2, 90, lambda u: burst(0.006, 900, 4500), lambda u: (1 - u) ** 2)
    return mix((thud, 0.7), (soil, 0.8), (bits, 0.35, 0.01))


def step_piedra():
    heel = strike("piedra", vary(420, 0.25), bright=0.9, sec=0.12)
    tap = click(0.005, 1200, 8000)
    scuff = burst(0.09, 1800, vary(6000, 0.2), 0.015, 0.07)
    body = drop(0.08, 150, 80, 0.015, 0.06)
    return reverb(mix((tap, 0.7), (heel, 0.8, 0.002), (body, 0.5), (scuff, 0.22, rnd(0.03, 0.06))), "room", 0.18)


def step_madera(i=1):
    f = (118, 165, 214, 142)[i - 1]
    knock = strike("madera", vary(f, 0.08), size=vary(1.3, 0.3), jitter=0.12, sec=0.22)
    board = strike("madera", vary(f * (2.3, 1.7, 1.45, 2.9)[i - 1]), size=0.7, jitter=0.1, sec=0.12)
    tap = click(0.004, 700, 4000)
    squeak = svf(saw(0.14, curve(0.14, (0, vary(70, 0.3)), (1, vary(110, 0.3)))), vary(900, 0.4), 9) * env(0.14, 0.04, 0.09)
    return mix((knock, 0.9), (board, 0.4, rnd(0.008, 0.035)), (tap, rnd(0.2, 0.5)),
               (norm(squeak), (0.04, 0.2, 0.0, 0.1)[i - 1], 0.05))


def step_nieve():
    crunch = grains(0.22, 700, lambda u: burst(rnd(0.002, 0.006), 700, rnd(3000, 7000)),
                    lambda u: np.sin(np.pi * min(1, u * 1.15)) ** 1.5)
    press = burst(0.2, 250, 1400, 0.03, 0.17)
    return mix((norm(crunch), 0.9), (press, 0.45), (drop(0.1, 90, 50, 0.02, 0.07), 0.3))


def step_agua():
    splash = burst(0.3, 500, vary(5000, 0.25), 0.008, 0.22)
    splash = svf(splash, curve(0.3, (0, 2500), (1, 900)), 1.2)

    def drip(u):
        f = rnd(600, 2400)
        d = 0.025
        return sine(d, curve(d, (0, f), (1, f * rnd(1.3, 2.0)))) * env(d, 0.002, 0.02)

    return mix((norm(splash), 0.8), (grains(0.35, 45, drip, lambda u: 1 - u), 0.4, 0.04),
               (drop(0.12, 130, 60, 0.03, 0.09), 0.5))


for _surf, _fn in [("tierra", step_tierra), ("piedra", step_piedra), ("madera", step_madera),
                   ("nieve", step_nieve), ("agua", step_agua)]:
    add(f"paso_{_surf}", step_madera if _surf == "madera" else lambda i, f=_fn: f(), -21.0, n=4)


@sfx(-19)
def salto():
    cloth = whoosh(0.28, 300, 1400, 700, 1.2)
    grunt = voice(0.16, curve(0.16, (0, 150), (1, 185)), "gr", breath=0.6) * env(0.16, 0.02, 0.13)
    return mix((step_tierra(), 0.7), (cloth, 0.5, 0.03), (grunt, 0.25, 0.02))


@sfx(-17)
def aterrizaje():
    thud = drop(0.35, 140, 42, 0.04, 0.28)
    gear = strike("metal", 900, size=0.15, sec=0.18)
    return mix((thud, 1.0), (step_tierra(), 0.8, 0.008), (step_piedra(), 0.4, 0.02), (gear, 0.12, 0.03),
               (burst(0.3, 200, 2000, 0.01, 0.22), 0.4))


@sfx(-17)
def esquiva():
    return mix((whoosh(0.34, 250, 2200, 500, 1.6, 0.5), 1.0),
               (grains(0.3, 160, lambda u: burst(0.004, 1500, 6000), lambda u: np.sin(np.pi * u)), 0.25),
               (step_tierra(), 0.35, 0.22))


# ---------------------------------------------------------------- armas

add("espada_swing", lambda i: mix(
    (whoosh(0.3 + i * 0.03, 500 + i * 150, 2600 + i * 700, 700, 3.5, 0.5 + i * 0.04), 1.0),
    (modal([2900 + i * 370, 4700 + i * 420], [0.25, 0.18], [1, 0.6], whoosh(0.2, 2000, 5000, 2000) * 0.02,
           sec=0.35), 0.08, 0.06)), -16.0, n=3)


def flesh(i):
    cut = burst(0.09, 900, 5000 - i * 700, 0.001, 0.06)
    meat = svf(noise(0.18), curve(0.18, (0, 1400 - i * 200), (1, 250)), 1.4) * env(0.18, 0.004, 0.13)
    thud = drop(0.2, 170 - i * 20, 55, 0.025, 0.15)
    ring = strike("metal", 1500 + i * 260, size=0.22, sec=0.25)
    wet = grains(0.16, 180, lambda u: burst(0.008, 300, 2200), lambda u: 1 - u)
    return reverb(mix((cut, 0.8), (norm(meat), 0.8, 0.008), (thud, 1.0), (ring, 0.16), (wet, 0.3, 0.03)), "room", 0.1)


add("espada_impacto", flesh, -12.0, n=3)


def hit_stone(i):
    crack = click(0.006, 1500, 10000)
    ring = strike("metal", 1100 + i * 310, size=0.4, sec=0.45)
    stone = strike("piedra", 260 + i * 90, size=1.4, sec=0.25)
    debris = grains(0.5, 55, lambda u: strike("piedra", rnd(900, 2600), size=0.3, sec=0.03),
                    lambda u: (1 - u) ** 2)
    return reverb(mix((crack, 1.0), (stone, 0.9), (ring, 0.35), (debris, 0.3, 0.05),
                      (drop(0.12, 160, 70, 0.02, 0.1), 0.6)), "room", 0.2)


add("impacto_piedra", hit_stone, -12.0, n=2)


def clang(f0, ring=1.0, bite=1.0):
    return mix((click(0.004, 2000, 12000), 0.9 * bite), (strike("metal", f0, size=ring, sec=ring * 0.9), 0.8),
               (strike("metal", f0 * 1.417, size=ring * 0.6, sec=ring * 0.6), 0.45, 0.001),
               (drop(0.1, 200, 90, 0.02, 0.08), 0.5 * bite))


add("impacto_metal", lambda i: reverb(clang(520 + i * 190, 0.55 + 0.15 * i), "room", 0.18), -12.0, n=2)
add("bloqueo", lambda i: reverb(mix(
    (clang(300 + i * 75, 0.28), 0.8), (strike("madera", 130 + i * 25, size=1.6, sec=0.25), 0.9),
    (burst(0.08, 200, 2500, 0.001, 0.06), 0.5)), "room", 0.15), -12.0, n=2)


@sfx(-11)
def parada_perfecta():
    bell = modal([1568, 2349, 3136, 4699, 6272], [1.4, 1.0, 0.8, 0.5, 0.35], [1, .7, .5, .35, .2])
    swell = rev(whoosh(0.12, 6000, 3000, 1500, 2))
    return reverb(mix((swell, 0.3), (clang(880, 0.9, 1.2), 0.8, 0.1), (bell, 0.45, 0.1),
                      (drop(0.3, 120, 45, 0.05, 0.25), 0.6, 0.1)), "hall", 0.25)


@sfx(-19)
def arco_tensar():
    d = 0.9
    rate = curve(d, (0, 22), (1, 60))
    ph = np.cumsum(rate * jitter(d, 30, 0.6)) / SR
    pulses = np.concatenate([[0], np.diff(np.floor(ph))])
    creak = modal([310, 730, 1280, 2100], [0.03, 0.025, 0.018, 0.012], [1, .8, .6, .4], pulses, sec=d)
    fiber = svf(noise(d), curve(d, (0, 700), (1, 2100)), 5) * curve(d, (0, 0), (0.2, 0.5), (0.9, 1), (1, 0))
    return mix((creak * curve(d, (0, .3), (1, 1)), 0.8), (norm(fiber), 0.25))


def bow(i):
    twang = pluck(95 + i * 14, 0.4, 0.94, 0.5) * env(0.4, 0.001, 0.22)
    snap = click(0.006, 900, 7000)
    air = whoosh(0.35, 3500, 2600, 900, 3, 0.18)
    return mix((snap, 0.8), (twang, 0.9), (strike("madera", 210 + i * 30, sec=0.15), 0.5), (air, 0.55, 0.025))


add("arco_disparo", bow, -15.0, n=2)


@sfx(-13)
def flecha_impacto():
    shaft = modal([170, 455, 890, 1470], [0.28, 0.16, 0.1, 0.06], [1, .7, .5, .3])
    shaft = shaft * (0.6 + 0.4 * sine(len(shaft) / SR, curve(len(shaft) / SR, (0, 38), (1, 22))))
    return mix((click(0.005, 1000, 8000), 0.7), (strike("madera", 240, size=1.2, sec=0.2), 0.8), (shaft, 0.6, 0.004),
               (drop(0.1, 130, 60, 0.02, 0.08), 0.6))


@sfx(-11)
def rotura_arma():
    shards = grains(0.7, 40, lambda u: strike("metal", rnd(1500, 5200), size=0.18, sec=0.12), lambda u: (1 - u) ** 1.5)
    return reverb(mix((clang(430, 0.3, 1.4), 1.0), (burst(0.15, 1000, 9000, 0.001, 0.1), 0.8),
                      (shards, 0.6, 0.05), (strike("metal", 610, 0.7, jitter=0.2), 0.4, 0.11),
                      (drop(0.35, 180, 45, 0.05, 0.3), 0.8)), "crypt", 0.2)


# ---------------------------------------------------------------- elementos

def crackle(sec, rate, density=None):
    return grains(sec, rate, lambda u: click(rnd(0.001, 0.006), rnd(800, 2500), rnd(3500, 11000)), density)


def fire(sec, lo=250, hi=1600):
    turb = np.clip(jitter(sec, 14, 0.6), 0.05, 3)
    roar = bp(brown(sec) + 0.5 * pink(sec), 60, hi) * turb
    lick = svf(noise(sec), lo + (hi - lo) * np.clip(jitter(sec, 9, 0.5) - 0.3, 0, 1.5), 2.0) * turb
    return norm(sat(norm(roar) * 0.8 + norm(lick) * 0.5, 2.2))


def ice_cloud(sec, rate, lo=1800, hi=6500, density=None):
    return grains(sec, rate, lambda u: strike("hielo", rnd(lo, hi), size=rnd(0.2, 0.6), sec=0.18), density)


def zap(sec, f=90):
    gate = (np.repeat(rng().random(int(sec * 70) + 2), int(SR / 70))[:ns(sec)] > 0.35).astype(float)
    gate = lp(gate, 900)
    buzz = sat(saw(sec, f * jitter(sec, 120, 0.5)) * 3, 2)
    fm = np.sin(TAU * np.cumsum(f * 11 * jitter(sec, 200, 0.8)) / SR + 6 * sine(sec, f * 3.01))
    hiss = hp(noise(sec), 2500) * np.clip(jitter(sec, 300, 1.2) - 0.6, 0, 3)
    return norm((hp(buzz, 180) * 0.6 + fm * 0.3 + hiss * 1.4) * gate)


def dark_whisper(sec, vows="uoau", tract=0.72):
    w = whisper(sec, vows[::-1], tract)
    low = voice(sec, 48 * jitter(sec, 4, 0.08), "u", 0.7, breath=0.8, growl=0.6)
    return rev(norm(w * 0.8 + low * 0.5) * env(sec, 0.02, sec * 0.95))


def chime(f, sec, partials=(1, 2, 3, 4.01, 5.04, 6.8)):
    """Campana armonica con coro: parciales dobles apenas desafinados."""
    out = np.zeros(ns(sec))
    for k, r in enumerate(partials):
        for det in (0.9985, 1.0018):
            if f * r * det < 16000:
                out += sine(sec, f * r * det) * env(sec, 0.004, sec / (1 + k * 0.45)) / (1 + k) ** 1.2
    return norm(out)


def suction(sec, f0, f1):
    return rev(whoosh(sec, f1, f0, f0 * 0.6, 3, 0.3, 0.1))


# lanzar_<elem>: carga corta + liberacion
def lanzar_fuego():
    w = fire(0.8, 300, 2800) * curve(0.8, (0, 0), (0.12, 0.5), (0.25, 1), (1, 0))
    return reverb(mix((w, 0.9), (whoosh(0.5, 300, 2200, 600, 1.5), 0.6, 0.05), (drop(0.45, 130, 48, 0.09, 0.4), 0.7, 0.14),
                      (crackle(0.8, 60, lambda u: 1 - u), 0.4, 0.1)), "room", 0.15)


def lanzar_hielo():
    charge = ice_cloud(0.35, 60, 2500, 7000, lambda u: u)
    shot = strike("hielo", 1250, size=1.2, sec=0.6)
    return reverb(mix((charge, 0.5), (shot, 0.8, 0.22), (click(0.004, 3000, 14000), 0.7, 0.22),
                      (whoosh(0.45, 1800, 7000, 2500, 3), 0.5, 0.2), (drop(0.15, 200, 90, 0.02, 0.12), 0.4, 0.22)),
                  "hall", 0.2)


def lanzar_electricidad():
    charge = zap(0.22, 140) * curve(0.22, (0, 0), (1, 0.7))
    crack = click(0.008, 500, 15000)
    return reverb(mix((charge, 0.5), (crack, 1.0, 0.2), (burst(0.12, 800, 12000, 0.001, 0.07), 0.8, 0.2),
                      (zap(0.4, 95) * env(0.4, 0.002, 0.34), 0.8, 0.21), (drop(0.25, 220, 60, 0.03, 0.2), 0.6, 0.2)),
                  "room", 0.15)


def lanzar_oscuridad():
    w = dark_whisper(0.75)
    return reverb(mix((w, 0.9), (drop(0.6, 90, 34, 0.15, 0.55), 0.8, 0.62), (rev(burst(0.5, 150, 1200, 0.001, 0.45)), 0.4, 0.15),
                      (whisper(0.35, "au", 0.8) * env(0.35, 0.01, 0.3), 0.4, 0.66)), "crypt", 0.3)


def lanzar_arcano():
    a = chime(440, 1.1)
    b = chime(659.26, 0.9)
    gl = sine(0.3, curve(0.3, (0, 500), (1, 1760))) * curve(0.3, (0, 0), (0.8, 1), (1, 0))
    return reverb(mix((gl, 0.2), (a, 0.7, 0.18), (b, 0.5, 0.26), (click(0.003, 2000, 9000), 0.3, 0.18),
                      (whoosh(0.4, 800, 3500, 1500, 4), 0.35, 0.05)), "hall", 0.3)


def lanzar_gravedad():
    pull = suction(0.4, 120, 1400)
    boom = sat(drop(1.0, 115, 27, 0.28, 0.9), 2.5)
    warp = sine(0.9, curve(0.9, (0, 190), (1, 38))) * sine(0.9, curve(0.9, (0, 27), (1, 6))) * env(0.9, 0.01, 0.8)
    return reverb(mix((pull, 0.6), (boom, 1.0, 0.36), (warp, 0.45, 0.36), (burst(0.3, 60, 500, 0.001, 0.2), 0.5, 0.36)),
                  "cave", 0.15)


def impacto_fuego(i):
    bang = burst(0.25, 100, 4500 - i * 900, 0.001, 0.18)
    return reverb(mix((bang, 0.9), (drop(0.6, 150 - i * 25, 36, 0.08, 0.5), 1.0),
                      (fire(0.9, 200, 2000) * env(0.9, 0.01, 0.75), 0.7, 0.02),
                      (crackle(1.1, 70 + i * 30, lambda u: (1 - u) ** 2), 0.45, 0.08)), "room", 0.2)


def impacto_hielo(i):
    return reverb(mix((click(0.008, 1500, 14000), 1.0), (strike("hielo", 620 + i * 280, size=1.0, sec=0.5), 0.8),
                      (ice_cloud(0.6, 70 - i * 15, 1500 + i * 800, 6000, lambda u: (1 - u) ** 2), 0.65, 0.02),
                      (burst(0.14, 2000, 11000, 0.001, 0.1), 0.6), (drop(0.2, 160, 65, 0.025, 0.15), 0.6)), "hall", 0.2)


def impacto_electricidad(i):
    arcs = zap(0.55, 70 + i * 45) * env(0.55, 0.001, 0.4 + 0.1 * i)
    return reverb(mix((click(0.01, 300, 15000), 1.0), (burst(0.2, 1500 - i * 500, 12000, 0.0005, 0.1), 0.9),
                      (arcs, 0.8, 0.012), (drop(0.3, 260 - i * 60, 50, 0.025, 0.22), 0.8),
                      (crackle(0.6, 45, lambda u: 1 - u), 0.3, 0.08)), "room", 0.2)


def impacto_oscuridad(i):
    inh = dark_whisper(0.3, "aoi" if i == 1 else "uea", 0.85)
    moan = voice(0.8, curve(0.8, (0, 95 - i * 18), (1, 44)), "ou", 0.65, breath=0.9, growl=0.5) * env(0.8, 0.02, 0.7)
    return reverb(mix((inh, 0.6), (drop(0.55, 120 - i * 20, 32, 0.07, 0.5), 1.0, 0.28), (moan, 0.55, 0.3),
                      (burst(0.35, 100, 900, 0.001, 0.28), 0.6, 0.28)), "crypt", 0.35)


def impacto_arcano(i):
    base = 330 if i == 1 else 392
    shim = grains(0.7, 40, lambda u: chime(base * rng().choice([3, 4, 5, 6]), 0.15), lambda u: 1 - u)
    return reverb(mix((click(0.005, 1000, 10000), 0.7), (chime(base, 1.0), 0.8), (chime(base * 1.5, 0.8), 0.5, 0.03),
                      (chime(base * 2.52, 0.5), 0.25 * i, 0.06), (shim, 0.3, 0.05),
                      (drop(0.25, 170, 65, 0.03, 0.2), 0.7)), "hall", 0.3)


def impacto_gravedad(i):
    crush = grains(0.45, 120, lambda u: strike("piedra", rnd(180, 700), size=0.5, sec=0.05), lambda u: (1 - u) ** 2)
    return reverb(mix((suction(0.16, 150, 1500), 0.5), (sat(drop(0.9, 100 - i * 18, 24 + i * 3, 0.18, 0.8), 3), 1.0, 0.14),
                      (crush, 0.45, 0.15), (burst(0.2, 80, 700, 0.001, 0.15), 0.7, 0.14),
                      (sine(0.5, curve(0.5, (0, 60 + i * 25), (1, 200))) * env(0.5, 0.05, 0.4), 0.15, 0.2)), "cave", 0.18)


# bucle_<elem>: 3 s sin costura
def _l(x):
    return seamless(x, 0.5)


def bucle_fuego():
    return _l(mix((fire(3.5, 300, 1800), 0.8), (crackle(3.5, 28), 0.5)))


def bucle_hielo():
    wind = svf(noise(3.5), 2600 * jitter(3.5, 3, 0.35), 5)
    return _l(mix((norm(wind), 0.45), (ice_cloud(3.5, 16, 2200, 7000), 0.55),
                  (sine(3.5, 2637) * sine(3.5, 5.3) * 0.06, 1.0)))


def bucle_electricidad():
    return _l(mix((zap(3.5, 100), 0.6), (crackle(3.5, 22), 0.5), (lp(saw(3.5, 100), 500) * jitter(3.5, 20, 0.3), 0.22)))


def bucle_oscuridad():
    w = whisper(3.5, "uoaouou", 0.7) * np.clip(jitter(3.5, 2.5, 0.5), 0.2, 2)
    drone = voice(3.5, 46 * jitter(3.5, 1.5, 0.05), "uouo", 0.6, breath=0.6, growl=0.5, sub=0.5)
    return _l(mix((norm(w), 0.6), (drone, 0.6)))


def bucle_arcano():
    out = np.zeros(ns(3.5))
    for f, rate in [(220, 0.67), (330, 1.0), (440.6, 0.33), (554.4, 1.33), (880.5, 2.0)]:
        out += (sine(3.5, f) + sine(3.5, f * 1.004)) * (0.6 + 0.4 * sine(3.5, rate)) * 220 / f
    sparkle = grains(3.5, 7, lambda u: chime(rng().choice([1320, 1760, 1980, 2640]), 0.25))
    return _l(mix((norm(out), 0.7), (sparkle, 0.2)))


def bucle_gravedad():
    hum = sine(3.5, 41) + 0.7 * sine(3.5, 43) + 0.35 * sine(3.5, 82.5)
    swirl = svf(pink(3.5), 320 + 220 * sine(3.5, 1.0, 0.0), 6)
    return _l(mix((sat(norm(hum), 2.0), 0.8), (norm(swirl), 0.45)))


ELEMS = ["fuego", "hielo", "electricidad", "oscuridad", "arcano", "gravedad"]
_g = globals()
for _e in ELEMS:
    add(f"lanzar_{_e}", _g[f"lanzar_{_e}"], -13.0)
    add(f"impacto_{_e}", _g[f"impacto_{_e}"], -12.0, n=2)
    add(f"bucle_{_e}", _g[f"bucle_{_e}"], -19.0, loop=True)


@sfx(-14)
def escudo_on():
    rise = sine(0.5, curve(0.5, (0, 180), (1, 660))) * curve(0.5, (0, 0), (0.8, 1), (1, 0))
    return reverb(mix((rise, 0.3), (whoosh(0.55, 300, 2500, 1800, 4, 0.7), 0.5), (chime(392, 1.0), 0.7, 0.3),
                      (strike("hielo", 740, size=1.5), 0.3, 0.3)), "hall", 0.3)


@sfx(-13)
def escudo_golpe():
    ripple = chime(294, 0.6) * (0.6 + 0.4 * sine(0.6, 27))
    return reverb(mix((click(0.004, 1000, 7000), 0.6), (ripple, 0.8), (strike("hielo", 520, sec=0.3), 0.5),
                      (drop(0.2, 190, 70, 0.025, 0.15), 0.8)), "room", 0.2)


@sfx(-12)
def escudo_rompe():
    shards = ice_cloud(0.9, 80, 1200, 5500, lambda u: (1 - u) ** 1.7)
    fall = sine(0.6, curve(0.6, (0, 880), (1, 110))) * env(0.6, 0.002, 0.55)
    return reverb(mix((click(0.01, 800, 14000), 1.0), (burst(0.2, 1500, 10000, 0.001, 0.14), 0.8), (shards, 0.7, 0.02),
                      (fall, 0.25), (drop(0.4, 150, 40, 0.05, 0.35), 0.8)), "hall", 0.25)


@sfx(-20)
def sin_mana():
    def puff(f):
        return mix((svf(noise(0.14), f, 4) * env(0.14, 0.01, 0.1), 1.0), (sine(0.14, f / 4) * env(0.14, 0.008, 0.11), 0.35))

    return mix((norm(puff(900)), 0.7), (norm(puff(620)), 0.8, 0.12), (click(0.002, 500, 2000), 0.2))


@sfx(-20)
def enfriamiento_listo():
    return reverb(mix((chime(1175, 0.35, (1, 2, 3)), 0.6), (chime(1760, 0.45, (1, 2)), 0.6, 0.07)), "room", 0.2)


# ---------------------------------------------------------------- grandes hechizos

@sfx(-13)
def congelar():
    spread = ice_cloud(1.0, 90, 1200, 7000, lambda u: np.sin(np.pi * u * 0.8 + 0.2))
    creak = svf(saw(1.0, curve(1.0, (0, 60), (1, 210)) * jitter(1.0, 40, 0.4)), 2400, 8) * curve(1.0, (0, .1), (.8, 1), (1, 0))
    return reverb(mix((spread, 0.8), (norm(creak), 0.3), (rev(burst(0.7, 2500, 9000, 0.001, 0.6)), 0.3),
                      (strike("hielo", 430, size=1.8), 0.6, 0.9)), "hall", 0.25)


@sfx(-11)
def romper_hielo():
    chunks = grains(0.8, 30, lambda u: strike("hielo", rnd(350, 1500), size=rnd(0.2, 0.7), sec=0.2), lambda u: (1 - u) ** 1.5)
    return reverb(mix((click(0.012, 700, 15000), 1.0), (burst(0.25, 500, 9000, 0.001, 0.17), 0.9), (chunks, 0.8, 0.03),
                      (ice_cloud(0.9, 60, 3000, 8000, lambda u: (1 - u) ** 2), 0.35, 0.06),
                      (drop(0.35, 180, 45, 0.04, 0.3), 0.8)), "cave", 0.2)


def trueno(i):
    d = 3.0 + i * 0.5
    crack = burst(0.3, 250 + 100 * i, 9000 - 2000 * i, 0.001, 0.2)
    tear = crackle(0.5, 140, lambda u: 1 - u)
    roll_env = np.clip(jitter(d, 4 + i, 0.8), 0.05, 3) * curve(d, (0, 0), (0.03, 1), (0.3, 0.6), (0.6, 0.35), (1, 0))
    roll = lp(brown(d), 420 - i * 60, 3) * roll_env
    delay = {1: 0.02, 2: 0.18, 3: 0.45}[i]
    return reverb(mix((tear, 0.7 / i), (crack, 1.3 - 0.35 * i, delay), (norm(roll), 1.0, delay),
                      (drop(1.2, 90, 30, 0.2, 1.1), 0.7, delay + 0.03)), "open", 0.35)


add("trueno", trueno, -11.0, n=3)


@sfx(-13)
def meteorito_caida():
    d = 1.8
    whistle = svf(noise(d), curve(d, (0, 2600), (1, 340)), 9)
    body = fire(d, 150, 1200)
    low = sine(d, curve(d, (0, 160), (1, 45)))
    amp = curve(d, (0, 0), (0.5, 0.35), (1, 1)) ** 1.5
    return fade((norm(whistle) * 0.5 + body * 0.8 + low * 0.4) * amp, 0.05, 0.03)


@sfx(-9)
def meteorito_impacto():
    debris = grains(2.2, 45, lambda u: strike("piedra", rnd(200, 1400), size=rnd(0.4, 1.2), sec=0.12), lambda u: (1 - u) ** 2)
    quake = lp(brown(2.5), 180, 3) * env(2.5, 0.01, 2.3) * np.clip(jitter(2.5, 11, 0.5), 0.1, 2)
    return reverb(mix((burst(0.4, 60, 7000, 0.001, 0.3), 1.0), (sat(drop(1.8, 120, 27, 0.2, 1.6), 3), 1.2),
                      (norm(quake), 0.9, 0.04), (debris, 0.5, 0.15), (fire(1.5) * env(1.5, 0.02, 1.3), 0.45, 0.05),
                      (crackle(2.0, 40, lambda u: 1 - u), 0.25, 0.2)), "open", 0.3)


@sfx(-11)
def transformacion():
    gather = rev(mix((chime(220, 1.4), 1.0), (whoosh(1.4, 3000, 1200, 200, 2), 0.7)))
    choir = sum(voice(1.6, f * jitter(1.6, 5, 0.01), "oa", 0.95, breath=0.3, drive=1.2) for f in (110, 164.8, 220, 277.2))
    return reverb(mix((norm(gather), 0.7), (drop(1.0, 140, 32, 0.14, 0.9), 1.0, 1.25),
                      (burst(0.4, 100, 6000, 0.001, 0.3), 0.6, 1.25),
                      (norm(choir) * env(1.6, 0.03, 1.5, 0.3), 0.6, 1.25), (chime(880, 1.5), 0.3, 1.27)), "hall", 0.35)


@sfx(-9)
def dragon_rugido():
    d = 2.4
    f0 = curve(d, (0, 70), (0.12, 135), (0.45, 118), (0.75, 92), (1, 52))
    amp = curve(d, (0, 0), (0.07, 0.8), (0.2, 1), (0.6, 0.85), (1, 0))
    throat = voice(d, f0, ["u", "a", "a", "o", "gr"], 0.62, breath=0.5, growl=0.85, rough=0.1, sub=0.7, drive=4)
    scream = voice(d, f0 * 2.97, "eaa", 0.8, breath=0.4, growl=0.5, rough=0.08, drive=3)
    air = svf(noise(d), curve(d, (0, 400), (0.2, 1500), (1, 500)), 1.3)
    return reverb(mix((throat * amp, 1.0), (scream * amp, 0.35), (norm(air) * amp, 0.4),
                      (lp(brown(d), 110, 3) * amp, 0.6)), "cave", 0.25)


@sfx(-13)
def dragon_aleteo():
    air = whoosh(0.7, 90, 700, 150, 1.0, 0.5, 0.08)
    leather = svf(noise(0.25), curve(0.25, (0, 1800), (1, 500)), 1.5) * env(0.25, 0.04, 0.18)
    return mix((air, 1.0), (drop(0.45, 80, 38, 0.09, 0.4), 0.8, 0.26), (norm(leather), 0.35, 0.28),
               (lp(burst(0.45, 40, 600, 0.05, 0.38), 500), 0.7, 0.24))


@sfx(-16, loop=True)
def tormenta_bucle():
    d = 5.0
    wind = svf(pink(d), 500 * jitter(d, 1.2, 0.5), 2.0) * np.clip(jitter(d, 1.5, 0.35), 0.3, 2)
    rain = hp(noise(d), 2200)
    rumble = lp(brown(d), 130, 3) * np.clip(jitter(d, 2, 0.6), 0.1, 2)
    return seamless(mix((norm(wind), 0.8), (rain, 0.45), (norm(rumble), 0.7), (zap(d, 80), 0.14), (crackle(d, 12), 0.25)), 0.8)


@sfx(-22, loop=True)
def portal_bucle():
    d = 4.0
    out = sum(sine(d, f) * (0.6 + 0.4 * sine(d, r)) * g for f, r, g in
              [(55, 0.5, 1), (82.6, 0.75, 0.7), (110.5, 0.25, 0.5), (164.5, 1.25, 0.25)])
    swirl = svf(pink(d), 900 + 600 * sine(d, 0.5, 0.0), 8)
    hush = whisper(d, "ouaeo", 0.8) * np.clip(jitter(d, 2, 0.6), 0, 2)
    return seamless(mix((norm(out), 0.6), (norm(swirl), 0.35), (norm(hush), 0.25)), 0.8)


# ---------------------------------------------------------------- avisos de ataque

@sfx(-10)
def aviso_fuerte():
    horn = lp(saw(0.55, curve(0.55, (0, 98), (0.3, 116), (1, 110))) + saw(0.55, 165), 1400) * env(0.55, 0.05, 0.3, 0.2)
    return reverb(mix((rev(clang(330, 0.3)), 0.4), (sat(norm(horn), 3), 0.8, 0.02), (drop(0.3, 150, 60, 0.04, 0.25), 0.8, 0.02)), "crypt", 0.2)


@sfx(-11)
def aviso_area():
    d = 0.8
    pulse = sine(d, curve(d, (0, 110), (1, 220))) * (0.5 - 0.5 * np.cos(TAU * np.cumsum(curve(d, (0, 7), (1, 18))) / SR))
    return reverb(mix((norm(pulse) * curve(d, (0, .2), (.95, 1), (1, 0)), 0.8),
                      (svf(noise(d), curve(d, (0, 200), (1, 1600)), 4) * curve(d, (0, 0), (.95, 1), (1, 0)), 0.5)), "crypt", 0.2)


@sfx(-13)
def aviso_proyectil():
    return reverb(mix((chime(1480, 0.22, (1, 2.76, 4.1)), 0.7), (chime(1976, 0.3, (1, 2.76)), 0.7, 0.11),
                      (whoosh(0.3, 1000, 5000, 3000, 6), 0.4)), "room", 0.2)


# ---------------------------------------------------------------- interfaz, botin, mundo

def wood_tick(f=900, size=0.5):
    return mix((strike("madera", f, size=size, sec=0.09), 0.8), (click(0.003, 1500, 6000), 0.3))


def parchment(sec, f0=2500, f1=5500, rate=260):
    g = grains(sec, rate, lambda u: burst(rnd(0.002, 0.008), rnd(1200, 3000), rnd(5000, 9000)),
               lambda u: np.sin(np.pi * u))
    sw = svf(noise(sec), curve(sec, (0, f0), (1, f1)), 1.2) * np.sin(np.pi * np.linspace(0, 1, ns(sec))) ** 1.5
    return norm(norm(sw) * 0.6 + norm(g) * 0.5)


def harp(notes, gap=0.09, sec=1.4, bright=0.45, space="hall", wet=0.25):
    layers = [(pluck(440 * 2 ** ((m - 69) / 12), sec, 0.9975, bright), 0.8, k * gap) for k, m in enumerate(notes)]
    return reverb(mix(*layers), space, wet)


def bells(notes, gap=0.12, sec=1.2):
    return mix(*[(chime(440 * 2 ** ((m - 69) / 12), sec), 0.6, k * gap) for k, m in enumerate(notes)])


def coins(n, spread):
    layers = [(strike("metal", rnd(2600, 4800), size=0.22, sec=0.18), rnd(0.4, 1.0), rnd(0, spread)) for _ in range(n)]
    return reverb(mix((click(0.002, 3000, 12000), 0.4), *layers), "room", 0.12)


add("ui_mover", lambda: wood_tick(1150, 0.3), -26.0)
add("ui_aceptar", lambda: reverb(mix((wood_tick(700), 0.8), (pluck(587.3, 0.45, 0.995), 0.5, 0.02),
                                     (pluck(880, 0.45, 0.995), 0.45, 0.07)), "room", 0.15), -20.0)
add("ui_cancelar", lambda: reverb(mix((wood_tick(480), 0.8), (pluck(440, 0.35, 0.99, 0.3), 0.5, 0.01),
                                      (pluck(293.7, 0.45, 0.992, 0.3), 0.55, 0.08)), "room", 0.15), -21.0)
add("ui_abrir", lambda: mix((parchment(0.4, 1500, 5000), 0.8), (wood_tick(420, 0.8), 0.5),
                            (pluck(392, 0.5, 0.993), 0.2, 0.1)), -21.0)
add("ui_cerrar", lambda: mix((parchment(0.28, 4500, 1400), 0.8), (wood_tick(300, 1.0), 0.8, 0.22)), -21.0)
add("ui_equipar", lambda: reverb(mix((parchment(0.25, 900, 2600, 120), 0.6), (clang(1350, 0.18, 0.5), 0.45, 0.07),
                                     (strike("metal", 2100, 0.15, sec=0.15), 0.3, 0.16),
                                     (strike("madera", 190, sec=0.14), 0.6, 0.02)), "room", 0.15), -18.0)
add("ui_error", lambda: mix(*[(sat(lp(saw(0.13, 98) + saw(0.13, 104), 900), 2) * env(0.13, 0.008, 0.11), 0.6, t)
                              for t in (0, 0.15)], (wood_tick(200, 1.0), 0.6)), -20.0)
add("ui_pagina", lambda: parchment(0.34, 2000, 6500, 320), -23.0)


add("nivel_subida", lambda: reverb(mix((harp([62, 66, 69, 74, 78, 81], 0.085), 1.0),
                                       (bells([86, 90], 0.14, 1.6), 0.35, 0.5),
                                       (drop(0.5, 130, 55, 0.05, 0.45), 0.5),
                                       (norm(sum(voice(1.6, f * jitter(1.6, 5, 0.01), "a", breath=0.25, drive=1.1)
                                                 for f in (146.8, 220, 293.7, 370))) * env(1.6, 0.35, 1.2, 0.2), 0.4, 0.2)),
                                   "hall", 0.25), -13.0)
add("mision_nueva", lambda: mix((parchment(0.3), 0.4), (harp([57, 62, 65, 69], 0.11), 1.0, 0.08)), -17.0)
add("mision_completa", lambda: mix((harp([50, 57, 62, 66, 69, 74], 0.1, 1.9), 1.0), (bells([74, 81], 0.3, 1.8), 0.4, 0.55)), -15.0)
add("mision_paso", lambda: harp([69, 74], 0.1, 0.8), -20.0)
add("oro", lambda i: coins(3 + i * 3, 0.09 + 0.07 * i), -18.0, n=2)
add("recoger", lambda: mix((parchment(0.16, 1200, 3800, 100), 0.7), (strike("madera", 350, sec=0.1), 0.5),
                           (pluck(784, 0.3, 0.99), 0.3, 0.05)), -20.0)
add("recoger_raro", lambda: reverb(mix((harp([76, 81, 85], 0.06, 0.8), 0.8), (bells([93], sec=0.7), 0.25, 0.14),
                                       (strike("madera", 350, sec=0.1), 0.4)), "room", 0.2), -17.0)


@sfx(-13)
def botin_legendario():
    shim = grains(1.6, 24, lambda u: chime(440 * 2 ** ((rng().choice([81, 85, 88, 93]) - 69) / 12), 0.3), lambda u: 1 - u)
    return reverb(mix((drop(0.7, 110, 45, 0.08, 0.6), 0.7), (bells([62, 69, 74, 78], 0.14, 2.0), 0.7),
                      (harp([74, 78, 81, 86], 0.14), 0.5, 0.05), (shim, 0.25, 0.4)), "hall", 0.3)


@sfx(-11)
def botin_mitico():
    choir = norm(sum(voice(2.6, f * jitter(2.6, 5, 0.012), "uoaa", breath=0.3, drive=1.2) for f in (73.4, 146.8, 220, 277.2, 370)))
    return reverb(mix((rev(chime(294, 0.9)), 0.4), (drop(1.4, 100, 30, 0.2, 1.3), 0.9, 0.85), (choir * env(2.6, 0.5, 1.8, 0.5), 0.6, 0.6),
                      (bells([50, 57, 62, 66, 69, 74], 0.17, 2.6), 0.55, 0.85),
                      (burst(0.5, 3000, 10000, 0.01, 0.45), 0.2, 0.85)), "hall", 0.35)


def anvil(f=780):
    return mix((click(0.004, 1500, 11000), 0.8), (strike("metal", f, size=1.0, sec=0.7), 0.8),
               (strike("metal", f * 2.76, size=0.5, sec=0.35), 0.35), (drop(0.1, 180, 80, 0.02, 0.08), 0.7))


add("fabricar_martillo", lambda: reverb(mix((anvil(), 0.9), (anvil(), 0.7, 0.32), (anvil(800), 1.0, 0.64)), "room", 0.2), -13.0)
add("fabricar_magia", lambda: reverb(mix((rev(chime(523, 0.6)), 0.4), (ice_cloud(1.0, 24, 2000, 5000, lambda u: 1 - u), 0.3, 0.4),
                                         (bells([69, 73, 76, 81], 0.09), 0.7, 0.5), (drop(0.4, 140, 60, 0.05, 0.35), 0.6, 0.55),
                                         (whoosh(0.7, 500, 4000, 1500, 3), 0.4)), "hall", 0.3), -14.0)
add("desmontar", lambda: reverb(mix(
    (burst(0.12, 400, 5000, 0.001, 0.09), 0.7),
    (grains(0.6, 30, lambda u: strike(str(rng().choice(["metal", "madera", "hueso"])), rnd(500, 2200), size=0.3, sec=0.1),
            lambda u: 1 - u), 0.8, 0.03), (parchment(0.4, 3000, 900), 0.4, 0.05),
    (chime(1046, 0.6), 0.2, 0.45)), "room", 0.15), -15.0)
add("runa_nueva", lambda: reverb(mix((dark_whisper(0.8, "aeio", 1.0), 0.5), (drop(0.8, 120, 40, 0.1, 0.7), 0.8, 0.75),
                                     (strike("piedra", 220, size=4, sec=0.5), 0.5, 0.75),
                                     (bells([57, 64, 69], 0.2, 2.0), 0.7, 0.8)), "crypt", 0.35), -13.0)
add("hechizo_descubierto", lambda: reverb(mix((harp([62, 64, 69, 71, 76, 81], 0.055, 1.0), 0.8),
                                              (rev(whoosh(0.5, 6000, 2000, 500, 4)), 0.3),
                                              (bells([74, 83], 0.18, 1.6), 0.45, 0.4)), "hall", 0.3), -14.0)


@sfx(-17)
def santuario_descanso():
    pad = norm(sum(voice(3.0, f * jitter(3.0, 4, 0.008), "uoou", breath=0.35, drive=1.1) for f in (146.8, 220, 293.7)))
    return reverb(mix((pad * env(3.0, 0.9, 2.2, 0.6), 0.7), (harp([62, 69, 74, 78], 0.35, 2.0), 0.55, 0.4)), "hall", 0.35)


@sfx(-13)
def santuario_activar():
    return reverb(mix((strike("piedra", 130, size=5, sec=0.6), 0.6), (rev(fire(0.6) * env(0.6, 0.01, 0.55)), 0.4),
                      (fire(1.3, 400, 3000) * env(1.3, 0.05, 1.0, 0.1), 0.45, 0.55), (bells([50, 62, 69], 0.16, 2.2), 0.8, 0.55),
                      (drop(0.6, 100, 40, 0.1, 0.5), 0.7, 0.55)), "crypt", 0.35)


@sfx(-13)
def portal_abrir():
    d = 2.0
    rise = sine(d, curve(d, (0, 35), (1, 140))) * curve(d, (0, 0), (0.7, 1), (1, 0))
    swirl = svf(pink(d), 300 + 2500 * np.linspace(0, 1, ns(d)) ** 2 * (1 + 0.4 * sine(d, 9)), 6)
    return reverb(mix((norm(rise), 0.6), (norm(swirl) * curve(d, (0, 0), (0.7, 1), (1, 0)), 0.6),
                      (drop(0.9, 140, 34, 0.12, 0.8), 1.0, 1.4), (bells([45, 57, 64], 0.05, 1.5), 0.5, 1.4),
                      (burst(0.4, 200, 7000, 0.001, 0.35), 0.5, 1.4)), "cave", 0.3)


def creak(sec, f0, f1, res=(420, 980, 1900)):
    """Chirrido stick-slip: pulsos irregulares contra resonadores de madera o hierro."""
    rate = curve(sec, (0, f0), (0.5, f1), (1, f0 * 1.3)) * jitter(sec, 18, 0.35)
    pulses = np.concatenate([[0], np.diff(np.floor(np.cumsum(rate) / SR))])
    x = modal(list(res), [0.05, 0.035, 0.02], [1, .7, .45], pulses, sec=sec)
    return fade(norm(x), 0.04, 0.06)


@sfx(-15)
def cofre_abrir():
    return reverb(mix((clang(1900, 0.14, 0.6), 0.35), (strike("madera", 200, size=1.4), 0.6, 0.08), (creak(0.75, 45, 110), 0.55, 0.16),
                      (strike("madera", 130, size=2), 0.8, 0.9), (bells([81, 88], 0.1, 0.8), 0.15, 0.9)), "room", 0.18)


def grind(sec, lo=90, hi=900):
    rough = np.clip(jitter(sec, 30, 0.6), 0.05, 3)
    g = grains(sec, 90, lambda u: strike("piedra", rnd(150, 800), size=0.5, sec=0.05))
    return norm(norm(bp(brown(sec) + pink(sec), lo, hi) * rough) + norm(g) * 0.6)


@sfx(-13)
def puerta_piedra():
    drag = grind(2.2) * curve(2.2, (0, 0), (0.08, 1), (0.85, 0.8), (1, 0))
    return reverb(mix((strike("piedra", 90, size=6, sec=0.5), 0.8), (drag, 0.8, 0.05), (lp(brown(2.2), 90) * env(2.2, 0.1, 2.0), 0.5),
                      (strike("piedra", 70, size=8, sec=0.7), 1.0, 2.15), (drop(0.5, 90, 40, 0.06, 0.45), 0.9, 2.15)), "crypt", 0.3)


@sfx(-15)
def reja_sube():
    links = mix(*[(strike("metal", rnd(700, 1400), size=0.12, sec=0.1), rnd(0.5, 1), k * 0.085 + rnd(0, 0.02)) for k in range(20)])
    scrape = creak(1.7, 70, 95, (640, 1710, 3300))
    return reverb(mix((links, 0.7), (scrape, 0.3, 0.05), (grind(1.7, 80, 500), 0.25), (clang(210, 0.8), 0.7, 1.75)), "crypt", 0.3)


add("palanca", lambda: reverb(mix((creak(0.25, 40, 80, (700, 1600, 2900)), 0.4), (clang(520, 0.2), 0.7, 0.24),
                                  (strike("madera", 140, size=1.5), 0.8, 0.24), (click(0.005, 800, 5000), 0.5, 0.02)), "crypt", 0.2), -15.0)
add("romper_urna", lambda: reverb(mix(
    (click(0.008, 900, 10000), 1.0), (strike("piedra", 640, size=1.5, sec=0.15), 0.8),
    (grains(0.8, 50, lambda u: strike("hueso", rnd(900, 3800), size=rnd(0.3, 0.9), sec=0.08), lambda u: (1 - u) ** 2), 0.8, 0.02),
    (burst(0.3, 300, 4000, 0.002, 0.22), 0.5), (drop(0.2, 140, 60, 0.02, 0.15), 0.7)), "crypt", 0.2), -13.0)
add("talar", lambda: reverb(mix((click(0.006, 700, 7000), 0.8), (strike("madera", 175, size=2.0, sec=0.35), 1.0),
                                (strike("madera", 520, size=0.8), 0.45, 0.004),
                                (grains(0.3, 90, lambda u: burst(0.006, 1000, 6000), lambda u: (1 - u) ** 2), 0.3, 0.02),
                                (drop(0.15, 150, 60, 0.02, 0.12), 0.7)), "forest", 0.25), -13.0)
add("picar", lambda: reverb(mix((click(0.004, 2500, 12000), 1.0), (strike("metal", 1700, size=0.35, sec=0.3), 0.6),
                                (strike("piedra", 480, size=1.0, sec=0.15), 0.8),
                                (grains(0.45, 40, lambda u: strike("piedra", rnd(1200, 3500), size=0.3, sec=0.03),
                                        lambda u: 1 - u), 0.4, 0.06)), "cave", 0.18), -13.0)
add("construir_colocar", lambda: reverb(mix((strike("madera", 160, size=1.6, sec=0.25), 1.0), (drop(0.2, 120, 55, 0.02, 0.16), 0.8),
                                            (wood_tick(520), 0.5, 0.09), (burst(0.25, 200, 2500, 0.01, 0.2), 0.25)), "room", 0.15), -17.0)
add("construir_quitar", lambda: reverb(mix((creak(0.22, 60, 130), 0.4), (wood_tick(380, 0.8), 0.8, 0.2),
                                           (wood_tick(560), 0.5, 0.28), (parchment(0.2, 2000, 700, 120), 0.3, 0.2)), "room", 0.15), -18.0)
add("reparar", lambda: reverb(mix((anvil(1100), 0.6), (anvil(1150), 0.7, 0.2),
                                  (svf(noise(0.4), curve(0.4, (0, 2000), (1, 4200)), 6) * env(0.4, 0.1, 0.3), 0.5, 0.45),
                                  (chime(1568, 0.5, (1, 2)), 0.25, 0.8)), "room", 0.18), -15.0)


@sfx(-17)
def pocion():
    def gulp(f):
        d = 0.11
        return sine(d, curve(d, (0, f), (1, f * 2.3))) * env(d, 0.012, 0.09) + 0.2 * burst(d, 200, 1200, 0.01, 0.08)

    cork = mix((drop(0.06, 700, 320, 0.01, 0.05), 0.8), (click(0.004, 1000, 5000), 0.4))
    return reverb(mix((cork, 0.7), (gulp(230), 0.8, 0.14), (gulp(270), 0.75, 0.3), (gulp(330), 0.7, 0.45),
                      (chime(880, 0.6, (1, 2, 3)), 0.18, 0.55)), "room", 0.1)


@sfx(-18)
def corazon_bajo():
    def beat(f, g):
        return lp(mix((drop(0.22, f, 38, 0.035, 0.18), 1.0), (burst(0.06, 40, 220, 0.004, 0.05), 0.35)), 260) * g

    return sat(mix((beat(95, 1.0), 1.0), (beat(80, 0.7), 1.0, 0.24)), 2.0)


# enemigos
import criaturas  # noqa: E402,F401  (se registran en SFX)


# ---------------------------------------------------------------- render

PEAK = 10 ** (-3 / 20)


def finish(x, loud, loop):
    x = np.asarray(x, dtype=float)
    if loop:  # el filtro no debe romper la costura: se corta en frecuencia de forma circular
        spec = np.fft.rfft(x)
        spec[np.fft.rfftfreq(len(x), 1 / SR) < 25] = 0
        x = np.fft.irfft(spec, len(x))
    else:
        x = trim(hp(x, 25))
    x = norm(x)
    y = x
    for drive in (1.0, 1.6, 2.4, 3.5):  # saturacion suave hasta llegar al volumen de la familia
        if np.max(block_loudness(y, 0.1)) + 20 * np.log10(PEAK) >= loud - 1.5:
            break
        y = norm(sat(x, drive))
    y = y * PEAK
    over = np.max(block_loudness(y, 0.1)) - (loud + 1.0)
    return y * 10 ** (-max(0.0, over) / 20)


def render(out_dir, only=None):
    os.makedirs(out_dir, exist_ok=True)
    for name, (fn, loud, loop) in SFX.items():
        if only and not any(o in name for o in only):
            continue
        seed(name)
        write_wav(os.path.join(out_dir, name + ".wav"), finish(fn(), loud, loop), loop)
