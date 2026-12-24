"""Voces de enemigos: una silueta sonora por familia, 5 estados cada una."""
import numpy as np

from sfx import add, chime, clang, crackle, grind, ice_cloud
from synth import *  # noqa: F403

# duracion base de cada estado (s) y aumento de loudness para los jefes
DUR = {"idle": 1.9, "alerta": 1.0, "ataque": 0.7, "dolor": 0.45, "muerte": 2.2}


def rattle(sec, rate, f=1400, density=None):
    return grains(sec, rate, lambda u: strike("hueso", rnd(f * 0.7, f * 1.8), size=0.4, sec=0.05), density)


def shape(sec, *pts):
    return curve(sec, *pts)


def phrase(sec, n, gap=0.25):
    """Envolvente silabica: n silabas irregulares."""
    out = np.zeros(ns(sec))
    step = sec / n
    for k in range(n):
        d = step * rnd(1 - gap, 1.0)
        i = int(k * step * SR)
        w = np.sin(np.pi * np.linspace(0, 1, ns(d))) ** 0.7 * rnd(0.55, 1.0)
        out[i:i + len(w)] += w[:len(out) - i]
    return out


# ---- acechador: gruñidos rapidos y chasquidos de mandibula
def acechador(state):
    def snarl(sec, f0, f1, vows="egr"):
        v = voice(sec, curve(sec, (0, f0), (0.3, f0 * 1.25), (1, f1)), ["e", "gr"] if vows == "egr" else list(vows),
                  1.15, breath=0.5, growl=0.9, rough=0.14, drive=3.5)
        flutter = 0.6 + 0.4 * np.abs(sine(sec, 23 * jitter(sec, 8, 0.3)))
        return v * flutter * env(sec, 0.015, sec * 0.9, sec * 0.3)

    def clicks(sec, rate, density=None):
        return grains(sec, rate, lambda u: mix((strike("hueso", rnd(1700, 3200), size=0.15, sec=0.025), 1.0),
                                               (click(0.002, 2000, 9000), 0.5)), density)

    if state == "idle":
        return mix((clicks(1.6, 9, lambda u: (np.sin(u * 3 * np.pi) ** 2)), 0.6), (snarl(0.45, 95, 80), 0.5, 0.35),
                   (snarl(0.3, 110, 90), 0.35, 1.15))
    if state == "alerta":
        return mix((clicks(0.35, 34), 0.8), (snarl(0.6, 130, 190, "egr"), 1.0, 0.24))
    if state == "ataque":
        bite = mix((strike("hueso", 900, size=0.5, sec=0.08), 1.0), (click(0.006, 600, 7000), 0.8))
        return mix((snarl(0.4, 210, 150, "aa"), 1.0), (whoosh(0.3, 500, 2500, 800, 2), 0.4, 0.08), (bite, 0.9, 0.34))
    if state == "dolor":
        return mix((voice(0.34, curve(0.34, (0, 520), (0.2, 640), (1, 300)), "ie", 1.2, breath=0.3, growl=0.4, rough=0.1, drive=3)
                    * env(0.34, 0.008, 0.3, 0.1), 1.0), (clicks(0.2, 30), 0.5))
    v = voice(1.4, curve(1.4, (0, 420), (0.15, 300), (1, 60)), "ieau", 1.1, breath=0.7, growl=0.7, rough=0.12, drive=3)
    return mix((v * env(1.4, 0.01, 1.3, 0.2), 1.0), (clicks(1.5, 16, lambda u: (1 - u) ** 1.5), 0.55, 0.3),
               (drop(0.3, 130, 50, 0.04, 0.25), 0.6, 1.1), (burst(0.25, 100, 1200, 0.004, 0.2), 0.4, 1.1))


# ---- guardian: piedra que muele + sub, voz casi sin cuerdas
def guardian(state):
    def rumble(sec, f=52):
        v = voice(sec, f * jitter(sec, 6, 0.1), "uo", 0.55, breath=0.6, growl=0.7, rough=0.06, sub=1.0, drive=2.5)
        return lp(v, 700)

    def stomp():
        return mix((drop(0.5, 95, 33, 0.07, 0.45), 1.0), (strike("piedra", 95, size=5, sec=0.4), 0.8),
                   (rattle(0.4, 25, 500, lambda u: 1 - u), 0.3, 0.03))

    if state == "idle":
        g = grind(1.8, 70, 700) * shape(1.8, (0, 0), (0.2, 0.9), (0.45, 0.15), (0.7, 1), (1, 0))
        return mix((g, 0.7), (rumble(1.8, 44) * env(1.8, 0.4, 1.3, 0.3), 0.5))
    if state == "alerta":
        return mix((stomp(), 0.8), (grind(0.9) * env(0.9, 0.1, 0.7, 0.2), 0.7, 0.05),
                   (rumble(1.0, 62) * env(1.0, 0.08, 0.8, 0.2), 0.8, 0.1))
    if state == "ataque":
        return mix((grind(0.45, 150, 1500) * shape(0.45, (0, 0), (0.9, 1), (1, 0)), 0.6), (rumble(0.5, 75) * env(0.5, 0.05, 0.4, 0.1), 0.6),
                   (stomp(), 1.0, 0.42))
    if state == "dolor":
        return mix((strike("piedra", 310, size=2, sec=0.2), 0.9), (rattle(0.4, 50, 700, lambda u: 1 - u), 0.5),
                   (rumble(0.4, 90) * env(0.4, 0.01, 0.35), 0.6))
    boulders = grains(1.8, 18, lambda u: strike("piedra", rnd(90, 420), size=rnd(2, 4), sec=0.22), lambda u: 1 - u * 0.6)
    return mix((rumble(1.6, 58) * env(1.6, 0.05, 1.5, 0.3) * shape(1.6, (0, 1), (1, 0.3)), 0.7), (grind(1.6) * env(1.6, 0.05, 1.4), 0.5),
               (boulders, 0.8, 0.5), (drop(0.9, 80, 27, 0.15, 0.85), 0.9, 1.6))


# ---- hechicero: silabas susurradas + destello arcano
def hechicero(state):
    def syl(sec, n, tract=1.05, pitch=None):
        vows = [str(v) for v in rng().choice(list("aeiou"), n)]
        w = whisper(sec, vows, tract)
        sib = hp(noise(sec), 5000) * (np.roll(phrase(sec, n * 2, 0.6), ns(0.02)) ** 4)
        out = (w + 0.35 * sib) * phrase(sec, n)
        if pitch:
            out = out + 0.45 * voice(sec, pitch * jitter(sec, 7, 0.04), vows, tract, breath=1.2, drive=1.2) * phrase(sec, n)
        return norm(out)

    def shimmer(sec, f=1244):
        return chime(f, sec, (1, 1.51, 2.76)) * (0.5 + 0.5 * sine(sec, 14))

    if state == "idle":
        return reverb(mix((syl(1.7, 7), 0.8), (shimmer(1.2, 932), 0.12, 0.4)), "crypt", 0.3)
    if state == "alerta":
        return reverb(mix((syl(0.8, 3, 1.0, 190), 1.0), (shimmer(0.7), 0.3, 0.3)), "crypt", 0.25)
    if state == "ataque":
        return reverb(mix((syl(0.45, 3, 1.0, 230), 0.9), (rev(shimmer(0.4, 700)), 0.4), (crackle(0.3, 70), 0.3, 0.4),
                          (chime(1864, 0.3), 0.6, 0.45), (whoosh(0.3, 800, 4000, 1500, 4), 0.4, 0.4)), "crypt", 0.2)
    if state == "dolor":
        gasp = voice(0.35, curve(0.35, (0, 340), (1, 210)), "ae", 1.1, breath=1.0, rough=0.08) * env(0.35, 0.01, 0.3, 0.05)
        return reverb(mix((gasp, 1.0), (syl(0.3, 2), 0.3, 0.1)), "crypt", 0.2)
    wail = voice(1.6, curve(1.6, (0, 330), (0.2, 280), (1, 90)), "aou", 1.05, breath=1.4, rough=0.07)
    return reverb(mix((wail * env(1.6, 0.02, 1.5, 0.3), 0.8), (rev(syl(0.9, 6)), 0.5, 0.8), (shimmer(1.4, 415), 0.3, 0.9),
                      (drop(0.4, 120, 50, 0.05, 0.35), 0.4, 1.55)), "crypt", 0.35)


# ---- invocador: canto en bordon + sonajeros de hueso
def invocador(state):
    def chant(sec, f, vows="omo", bend=1.0):
        vs = ["o", "u", "o", "a", "o"] if vows == "omo" else list(vows)
        contour = f * curve(sec, (0, 1), (0.5, 1), (1, bend)) * (1 + 0.012 * sine(sec, 5.2))
        a = voice(sec, contour, vs, 0.95, breath=0.12, rough=0.008, drive=1.3)
        b = voice(sec, contour * 1.498, vs, 1.0, breath=0.12, rough=0.01, drive=1.2)
        c = voice(sec, contour * 0.5, vs, 0.85, breath=0.2, rough=0.012, drive=1.3)
        return norm(a + 0.45 * b + 0.6 * c)

    if state == "idle":
        return reverb(mix((chant(2.2, 98) * env(2.2, 0.5, 1.6, 0.5), 0.9), (rattle(2.0, 7, 1300, lambda u: np.sin(np.pi * u)), 0.45, 0.2)),
                      "crypt", 0.3)
    if state == "alerta":
        return reverb(mix((chant(1.1, 123, "ea", 1.12) * env(1.1, 0.08, 0.8, 0.3), 1.0), (rattle(0.8, 30, 1500), 0.55)), "crypt", 0.25)
    if state == "ataque":
        return reverb(mix((chant(0.65, 147, "oaa", 1.25) * env(0.65, 0.03, 0.5, 0.15), 1.0),
                          (rattle(0.5, 45, 1100, lambda u: u), 0.6), (drop(0.35, 110, 42, 0.05, 0.3), 0.7, 0.45),
                          (rev(dirge()), 0.3)), "crypt", 0.25)
    if state == "dolor":
        return reverb(mix((chant(0.4, 165, "ae", 0.75) * env(0.4, 0.008, 0.35, 0.05), 1.0), (rattle(0.35, 35, 1900, lambda u: 1 - u), 0.6)),
                      "crypt", 0.2)
    return reverb(mix((chant(2.0, 110, "aaou", 0.45) * env(2.0, 0.03, 1.9, 0.4), 0.8),
                      (rattle(2.2, 28, 900, lambda u: np.clip(u * 2 - 0.4, 0, 1)), 0.8, 0.3),
                      (drop(0.5, 100, 40, 0.06, 0.4), 0.5, 1.8)), "crypt", 0.35)


def dirge():
    return lp(saw(0.45, 73.4) + saw(0.45, 77.8), 600) * env(0.45, 0.01, 0.4)


# ---- espectro: lamento aireado al reves
def espectro(state):
    def wail(sec, pts, vows="uauo"):
        f = curve(sec, *pts) * (1 + 0.035 * sine(sec, 5.5 + rnd()))
        breathy = whisper(sec, list(vows), 1.35)
        tone = voice(sec, f, list(vows), 1.3, breath=1.5, rough=0.02, drive=1.1)
        howl = svf(noise(sec), f * 2, 25)
        return norm(0.55 * tone + 0.5 * breathy + 0.5 * norm(howl))

    def ghost(x, sec):
        return rev(reverb(x * env(sec, 0.02, sec, sec * 0.3), "cave", 0.55))

    if state == "idle":
        return reverb(ghost(wail(1.5, [(0, 370), (0.5, 440), (1, 330)]), 1.5)[-ns(2.4):], "cave", 0.2)
    if state == "alerta":
        return ghost(wail(0.7, [(0, 760), (0.5, 620), (1, 400)], "ia"), 0.7)[-ns(1.2):]
    if state == "ataque":
        sh = wail(0.5, [(0, 500), (0.3, 1100), (1, 700)], "ai")
        return mix((ghost(sh, 0.5)[-ns(0.7):], 0.6), (sh * env(0.5, 0.01, 0.4), 0.9, 0.62), (whoosh(0.35, 700, 5000, 1000, 3), 0.4, 0.55))
    if state == "dolor":
        return reverb(wail(0.38, [(0, 980), (0.25, 1250), (1, 520)], "ie") * env(0.38, 0.01, 0.34, 0.05), "cave", 0.3)[:ns(1.0)]
    a = wail(1.8, [(0, 620), (0.2, 700), (1, 120)], "aoou")
    return reverb(mix((rev(a * env(1.8, 0.02, 1.8, 0.3)), 0.6), (a * env(1.8, 0.01, 1.7, 0.2), 0.7, 1.2),
                      (ice_cloud(1.2, 14, 3000, 8000, lambda u: 1 - u), 0.2, 1.7)), "cave", 0.45)


# ---- esbirro: diablillo chico y chillon
def esbirro(state):
    def yip(sec, f0, f1, vows="ie"):
        v = voice(sec, curve(sec, (0, f0), (0.35, f0 * 1.3), (1, f1)), list(vows), 1.55, breath=0.35, growl=0.35, rough=0.09, drive=2.5)
        return v * env(sec, 0.008, sec, sec * 0.35)

    def feet(sec, rate):
        return grains(sec, rate, lambda u: burst(0.012, 500, 3500))

    if state == "idle":
        return mix((yip(0.14, 380, 460), 0.6), (yip(0.1, 520, 430, "ui"), 0.5, 0.24), (yip(0.2, 330, 270, "ou"), 0.6, 0.9), (feet(1.5, 9), 0.3))
    if state == "alerta":
        return mix(*[(yip(0.13, 480 + 110 * k, 620 + 110 * k), 0.8, 0.14 * k) for k in range(3)])
    if state == "ataque":
        return mix((yip(0.3, 600, 850, "ea"), 1.0), (whoosh(0.22, 900, 3500, 1500, 2), 0.4, 0.1), (feet(0.4, 30), 0.3))
    if state == "dolor":
        return yip(0.24, 900, 520, "ei")
    return mix((yip(0.55, 850, 250, "iau"), 1.0), (yip(0.18, 300, 160, "u"), 0.6, 0.66), (burst(0.2, 150, 1800, 0.004, 0.15), 0.5, 0.82))


def boss_voice(sec, pts, vows, tract, growl=0.8, sub=0.8, breath=0.4, drive=3.5):
    f = curve(sec, *pts)
    a = voice(sec, f, list(vows), tract, breath=breath, growl=growl, rough=0.07, sub=sub, drive=drive)
    b = voice(sec, f * 1.51, list(vows), tract * 1.1, breath=breath, growl=growl * 0.5, rough=0.09, drive=drive)
    return norm(a + 0.4 * b) * shape(sec, (0, 0), (0.06, 0.9), (0.25, 1), (0.7, 0.75), (1, 0))


# ---- custodio de ceniza: piedra + rugido de horno
def custodio(state):
    ember = lambda sec, r=35: crackle(sec, r)
    furnace = lambda sec: norm(bp(brown(sec), 60, 900) * np.clip(jitter(sec, 16, 0.6), 0.1, 3))
    if state == "idle":
        breathe = shape(2.4, (0, 0), (0.3, 1), (0.5, 0.2), (0.8, 0.8), (1, 0))
        return mix((furnace(2.4) * breathe, 0.7), (boss_voice(2.4, [(0, 46), (1, 40)], "uou", 0.6, breath=0.8), 0.45),
                   (ember(2.4, 22), 0.35), (grind(2.4, 60, 500) * breathe, 0.3))
    if state == "alerta":
        return reverb(mix((boss_voice(1.8, [(0, 60), (0.25, 105), (1, 62)], "uaao", 0.6), 1.0), (furnace(1.8) * env(1.8, 0.2, 1.5, 0.3), 0.6),
                          (drop(0.7, 100, 30, 0.1, 0.65), 0.8, 0.15), (ember(1.8, 60), 0.35)), "crypt", 0.3)
    if state == "ataque":
        return reverb(mix((boss_voice(0.8, [(0, 85), (0.5, 125), (1, 80)], "oa", 0.62), 0.9), (whoosh(0.55, 90, 900, 200, 1.2, 0.7), 0.7),
                          (sat(drop(0.7, 130, 32, 0.08, 0.6), 2.5), 1.0, 0.46), (burst(0.3, 80, 3000, 0.001, 0.22), 0.7, 0.46),
                          (ember(0.7, 90), 0.3, 0.45)), "crypt", 0.2)
    if state == "dolor":
        return reverb(mix((boss_voice(0.6, [(0, 160), (1, 90)], "ao", 0.65), 1.0), (strike("piedra", 260, size=3, sec=0.25), 0.7),
                          (ember(0.6, 80), 0.3)), "crypt", 0.2)
    rocks = grains(2.8, 16, lambda u: strike("piedra", rnd(80, 500), size=rnd(2, 5), sec=0.25), lambda u: np.clip(1.4 - u, 0, 1))
    return reverb(mix((boss_voice(3.0, [(0, 120), (0.15, 95), (1, 32)], "aaoou", 0.58), 1.0),
                      (furnace(3.0) * shape(3.0, (0, 1), (0.6, 0.6), (1, 0)), 0.6), (rocks, 0.7, 1.0),
                      (sat(drop(1.4, 90, 24, 0.25, 1.3), 2), 1.0, 2.4), (ember(3.5, 30), 0.3)), "crypt", 0.35)


# ---- madre de los ecos: coro de voces con ecos desafinados
def madre_ecos(state):
    def throng(sec, pts, vows, n=4):
        out = np.zeros(ns(sec + 0.2 * n))
        for k in range(n):
            f = curve(sec, *pts) * [1, 1.189, 0.749, 1.498, 0.5][k] * (1 + 0.02 * sine(sec, 4 + k))
            v = voice(sec, f, list(vows), 1.15 - 0.08 * k, breath=0.7, growl=0.15 * k, rough=0.02 + 0.015 * k, drive=1.6)
            i = ns(0.11 * k * rnd(0.6, 1.5))
            out[i:i + len(v)] += v * shape(sec, (0, 0), (0.15, 1), (0.6, 0.7), (1, 0)) * 0.8 ** k
        return norm(out)

    def echo(x, d=0.23, n=3):
        return mix(*[(lp(x, 5000 / (k + 1)), 0.5 ** k, d * k) for k in range(n)])

    drips = lambda sec: grains(sec, 7, lambda u: sine(0.04, curve(0.04, (0, rnd(700, 1600)), (1, rnd(1800, 2800)))) * env(0.04, 0.002, 0.03))
    if state == "idle":
        return reverb(mix((echo(throng(1.8, [(0, 250), (0.5, 300), (1, 235)], "uou", 3)), 0.8), (drips(2.2), 0.25)), "cave", 0.45)
    if state == "alerta":
        return reverb(echo(throng(1.1, [(0, 260), (0.4, 560), (1, 420)], "oai", 5), 0.19), "cave", 0.4)
    if state == "ataque":
        return reverb(mix((throng(0.6, [(0, 500), (0.4, 780), (1, 560)], "aia", 5), 1.0), (drop(0.5, 120, 36, 0.07, 0.45), 0.7, 0.3),
                          (whoosh(0.4, 400, 2800, 700, 2), 0.4, 0.2)), "cave", 0.3)
    if state == "dolor":
        return reverb(echo(throng(0.4, [(0, 720), (1, 390)], "ei", 4), 0.12, 2), "cave", 0.35)
    return reverb(mix((echo(throng(2.4, [(0, 620), (0.2, 540), (1, 90)], "aaou", 5), 0.33, 4), 1.0),
                      (rev(throng(1.2, [(0, 200), (1, 400)], "ua", 3)), 0.4, 1.8), (drops(1.5), 0.3, 2.4)), "cave", 0.5)


def drops(sec):
    return grains(sec, 14, lambda u: sine(0.05, curve(0.05, (0, rnd(500, 1200)), (1, rnd(1400, 2400)))) * env(0.05, 0.002, 0.04),
                  lambda u: 1 - u)


# ---- coloso prismatico: cristal gigante que resuena + pasos enormes
def coloso(state):
    def glass(f, sec=1.4):
        return strike("hielo", f, size=4, sec=sec, jitter=0.01)

    def sing(sec, f=196):
        x = sum(sine(sec, f * r) * (0.6 + 0.4 * sine(sec, 0.7 + 1.3 * k)) / (k + 1) for k, r in enumerate((1, 1.5, 2.32, 3.11)))
        return norm(x) * shape(sec, (0, 0), (0.3, 1), (1, 0))

    def step():
        return mix((sat(drop(0.8, 85, 26, 0.1, 0.7), 2), 1.0), (strike("piedra", 70, size=7, sec=0.45), 0.7),
                   (ice_cloud(0.6, 30, 1500, 5000, lambda u: 1 - u), 0.35, 0.03))

    if state == "idle":
        return reverb(mix((sing(2.6, 147), 0.6), (glass(466), 0.3, 0.7), (glass(622), 0.22, 1.5), (grind(2.6, 60, 300) * sing(2.6, 1) ** 2, 0.25)),
                      "cave", 0.35)
    if state == "alerta":
        return reverb(mix((step(), 1.0), (sing(1.5, 294), 0.6, 0.1), (glass(330), 0.6, 0.15), (glass(495), 0.4, 0.3)), "cave", 0.35)
    if state == "ataque":
        rise = sine(0.55, curve(0.55, (0, 300), (1, 1500))) * curve(0.55, (0, 0), (0.95, 1), (1, 0))
        return reverb(mix((rise, 0.25), (ice_cloud(0.55, 80, 2000, 7000, lambda u: u), 0.5), (step(), 1.0, 0.52),
                          (glass(262, 0.8), 0.7, 0.52), (click(0.008, 1000, 14000), 0.8, 0.52)), "cave", 0.25)
    if state == "dolor":
        return reverb(mix((click(0.006, 1500, 12000), 0.8), (glass(740, 0.6), 0.9), (glass(1046, 0.4), 0.5),
                          (ice_cloud(0.5, 60, 2500, 7000, lambda u: 1 - u), 0.4), (drop(0.25, 140, 55, 0.03, 0.2), 0.6)), "cave", 0.25)
    shatter = grains(2.2, 35, lambda u: strike("hielo", rnd(300, 3000), size=rnd(0.4, 1.5), sec=0.3), lambda u: (1 - u) ** 1.3)
    fall = sine(1.8, curve(1.8, (0, 392), (1, 55))) * env(1.8, 0.02, 1.7)
    return reverb(mix((fall, 0.4), (glass(196, 1.5), 0.6), (glass(277, 1.2), 0.5, 0.4), (step(), 0.8, 0.5),
                      (click(0.02, 500, 15000), 1.0, 1.4), (shatter, 0.9, 1.4), (step(), 1.0, 1.45)), "cave", 0.4)


# ---- gran inquisidor: voz humana que ordena, armadura y campana
def inquisidor(state):
    def man(sec, pts, vows, syll=0, drive=2.0):
        v = voice(sec, curve(sec, *pts), list(vows), 0.9, breath=0.18, growl=0.2, rough=0.025, sub=0.25, drive=drive)
        e = phrase(sec, syll, 0.3) if syll else shape(sec, (0, 0), (0.08, 1), (0.75, 0.8), (1, 0))
        return norm(v * e)

    def armor(sec, rate=18):
        return grains(sec, rate, lambda u: strike("metal", rnd(900, 2600), size=0.12, sec=0.09))

    def toll(f=110, sec=2.2):
        return strike("campana", f * 2, size=1.0, sec=sec, jitter=0.004)

    if state == "idle":
        return reverb(mix((man(2.0, [(0, 112), (0.4, 104), (1, 92)], "eoaeu", 7), 0.7), (armor(2.0, 5), 0.3), (toll(98), 0.12, 0.4)),
                      "hall", 0.3)
    if state == "alerta":
        return reverb(mix((man(0.9, [(0, 135), (0.3, 190), (1, 150)], "eaa"), 1.0), (clang(380, 0.6), 0.35, 0.05), (toll(147), 0.35, 0.1),
                          (armor(0.6, 30), 0.35)), "hall", 0.3)
    if state == "ataque":
        return reverb(mix((man(0.5, [(0, 200), (0.3, 175), (1, 130)], "aa", drive=3), 1.0), (armor(0.4, 40), 0.35),
                          (whoosh(0.35, 250, 1800, 500, 2), 0.5, 0.15), (clang(250, 0.5, 1.2), 0.8, 0.44)), "hall", 0.2)
    if state == "dolor":
        return reverb(mix((man(0.38, [(0, 230), (1, 140)], "uo", drive=3), 1.0), (clang(620, 0.25), 0.45), (armor(0.3, 40), 0.35)), "hall", 0.2)
    return reverb(mix((man(1.3, [(0, 210), (0.3, 160), (1, 70)], "aaou"), 0.9), (armor(1.6, 26), 0.45, 0.3),
                      (clang(190, 0.8), 0.6, 1.3), (clang(240, 0.6), 0.45, 1.55), (drop(0.5, 110, 40, 0.06, 0.45), 0.8, 1.3),
                      (toll(73.4, 3.0), 0.55, 1.5)), "hall", 0.35)


# ---- el primer arcanista: coro invertido, FM arcana, campanas y sub
def arcanista(state):
    def legion(sec, f, vows="aou"):
        parts = sum(voice(sec, f * r * (1 + 0.01 * sine(sec, 3 + k)), list(vows), 0.75 + 0.15 * k, breath=0.5,
                          rough=0.012, drive=1.4) for k, r in enumerate((0.5, 1, 1.498, 2.378)))
        return norm(parts)

    def rune(sec, f):
        mod = sine(sec, f * 1.414) * curve(sec, (0, 8), (1, 1))
        return norm(np.sin(TAU * np.cumsum(np.full(ns(sec), f)) / SR + mod))

    def back(x):
        return rev(reverb(x, "hall", 0.5))

    if state == "idle":
        sec = 2.0
        return reverb(mix((back(legion(sec, 98) * env(sec, 0.05, sec, 0.5))[-ns(2.6):], 0.7), (rune(sec, 147) * shape(sec, (0, 0), (0.5, 1), (1, 0)), 0.12, 0.3),
                          (whisper(sec, "eioa", 0.9) * phrase(sec, 6), 0.45, 0.4)), "hall", 0.3)
    if state == "alerta":
        return reverb(mix((back(chime(220, 0.6))[-ns(0.8):], 0.5), (legion(1.2, 131, "oaa") * env(1.2, 0.04, 1.0, 0.4), 0.9, 0.55),
                          (drop(0.8, 110, 30, 0.12, 0.75), 0.9, 0.55), (chime(523, 1.3), 0.3, 0.57)), "hall", 0.35)
    if state == "ataque":
        return reverb(mix((rev(rune(0.4, 311) * env(0.4, 0.005, 0.38)), 0.4), (legion(0.55, 165, "ae") * env(0.55, 0.02, 0.45, 0.1), 0.9, 0.3),
                          (chime(622, 0.6), 0.45, 0.4), (crackle(0.4, 80), 0.3, 0.4), (drop(0.45, 150, 40, 0.06, 0.4), 0.9, 0.4)), "hall", 0.25)
    if state == "dolor":
        return reverb(mix((legion(0.45, 233, "ei") * env(0.45, 0.005, 0.38, 0.05), 0.9), (rune(0.45, 466) * env(0.45, 0.002, 0.3), 0.25),
                          (click(0.004, 1000, 9000), 0.4)), "hall", 0.3)
    sec = 2.6
    unravel = legion(sec, 110, "aaoou") * env(sec, 0.02, sec, 0.8)
    fall = rune(sec, 98) * curve(sec, (0, 1), (1, 0))
    return reverb(mix((unravel * (1 + 0.5 * sine(sec, curve(sec, (0, 3), (1, 19)))), 0.7), (fall, 0.2),
                      (back(legion(1.4, 147) * env(1.4, 0.02, 1.3))[-ns(2.0):], 0.6, 1.4),
                      (drop(1.6, 100, 24, 0.3, 1.5), 1.0, 3.3), (chime(147, 2.4), 0.6, 3.3), (chime(220, 2.0), 0.4, 3.35)), "hall", 0.4)


BOSSES = {"custodio", "madre_ecos", "coloso", "inquisidor", "arcanista"}
for _name in ["acechador", "guardian", "hechicero", "invocador", "espectro", "esbirro",
              "custodio", "madre_ecos", "coloso", "inquisidor", "arcanista"]:
    _fn = globals()[_name]
    for _state in DUR:
        _loud = {"idle": -19.0, "alerta": -13.0, "ataque": -12.0, "dolor": -13.0, "muerte": -13.0}[_state]
        _loud += 2.0 if _name in BOSSES else (-2.0 if _name == "esbirro" else 0.0)
        add(f"{_name}_{_state}", lambda f=_fn, s=_state: f(s), _loud)
