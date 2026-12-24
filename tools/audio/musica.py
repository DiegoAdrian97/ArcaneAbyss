"""Musica original: tema comun (el hechizo inconcluso) que recien resuelve en el epilogo."""
import os

import numpy as np

from partitura import Pieza, mixdown
from sinte import Sinte
from synth import fade, master, seed, write_ogg

# esquemas ritmicos de bajo: (tiempo, duracion, intervalo)
LARGO = [(0, 4.05, 0)]
MEDIO = [(0, 2, 0), (2, 2, 7)]
PULSO = [(k * 0.5, 0.42, iv) for k, iv in enumerate((0, 0, 12, 0, 7, 0, 10, 0))]
GALOPE = [(b + o, d, 0) for b in range(4) for o, d in ((0, 0.45), (0.5, 0.22), (0.75, 0.22))]
TRES = [(k * 0.5, 0.42, iv) for k, iv in enumerate((0, 0, 0, 12, 0, 0, 7, 0))]


def combate(p, prog, root_bar=0, bass=PULSO, taiko="X.....x.X...x...", frame="..x.x.o...x.x.xx",
            viola_fig=(0, 2, 1, 2, 3, 2, 1, 2), stabs=((0, 0.75), (2.5, 0.5)), extra_drum=None):
    """Capas de combate sobre la misma armonia: percusion, ostinatos y metales."""
    n = len(prog.split())
    p.drum("taiko", root_bar, n, taiko, 96)
    p.drum("marco", root_bar, n, frame, 84)
    if extra_drum:
        p.drum(extra_drum[0], root_bar, n, extra_drum[1], extra_drum[2])
    for k in range(root_bar, root_bar + n, 8):
        p.drum("taiko2", k + 7, 1, "........x.x.xxXX", 90)
        p.drum("platillo", k + 7, 1, "........x.......", 70)
    p.bass("cello", root_bar, prog, bass, 2, 92, key="ostinato")
    p.bass("bajo", root_bar, prog, [(b, d, 0) for b, d, _ in bass[::2]], 1, 88, key="ostinato_bajo")
    p.arp("violas", root_bar, prog, "A3", list(viola_fig), 0.25, 70, 0.3, key="figura")
    p.level("figura", -1.0)
    for i, sym in enumerate(prog.split()):
        for at, d in stabs:
            p.pad("metales", root_bar + i, sym, "E3", "G4", 3, 84, key=f"golpes{int(at * 4)}")
            notes = p.tracks[f"golpes{int(at * 4)}"][1]
            for j in range(len(notes) - 3, len(notes)):
                beat, _, pitch, vel = notes[j]
                notes[j] = ((root_bar + i) * p.bpb + at, d, pitch, vel)
    for key in [k for k in p.tracks if k.startswith("golpes")]:
        p.level(key, -3.0)
    p.drum("sonaja", root_bar, n, "x.xxx.xxx.xxx.xx", 70)


# ---------------------------------------------------------------- menu / aldea / epilogo

A_TEMA = "Dm Gm Dm A Bb F Gm Asus4"
MEL_A = ("D3:1.5 A3:.5 Bb3:2 | G3:1 F3:1 E3:2 | F3:1.5 G3:.5 A3:2 | E3:3 C#3:1 |"
         "D3:1.5 F3:.5 Bb3:2 | A3:2 C4:1 A3:1 | Bb3:1.5 A3:.5 G3:1 D3:1 | E3:2 D3:2")


def menu():
    p = Pieza(66, 24)
    b_prog = "Bb C Dm Dm Gm C F A"
    p.mel("cello", 0, MEL_A, 78)
    p.pad("cuerdas", 0, A_TEMA, "A3", "F5", 3, 52)
    p.bass("bajo", 0, A_TEMA, LARGO, 2, 60)
    p.arp("arpa", 4, "Bb F Gm Asus4", "D4", [0, 1, 2, 3, 2, 1, 2, 1], 0.5, 48)
    p.pad("cuerdas", 8, b_prog, "A3", "F5", 4, 62)
    p.mel("coro", 8, "D5:2 F5:2 | E5:2 G5:2 | F5:3 E5:1 | D5:4 | Bb4:2 D5:2 | C5:2 E5:2 | A4:3 C5:1 | C#5:4", 70)
    p.arp("arpa", 8, b_prog, "D4", [0, 2, 3, 2, 1, 2, 3, 2], 0.5, 56)
    p.bass("bajo", 8, b_prog, MEDIO, 2, 66)
    p.mel("trompas", 12, "D4:4 | E4:4 | F4:4 | E4:4", 58)
    p.mel("violines", 16, MEL_A.replace("E3:2 D3:2", "E3:4"), 80, octave=2)
    p.mel("cello", 16, "D3:4 | Bb2:4 | A2:4 | C#3:4 | F3:4 | C3:4 | Bb2:4 | A2:4", 70)
    p.pad("coro", 16, A_TEMA, "D4", "A5", 3, 54, key="coro_fondo")
    p.pad("cuerdas", 16, A_TEMA, "A3", "D5", 3, 62)
    p.bass("bajo", 16, A_TEMA, LARGO, 2, 70)
    p.arp("arpa", 16, A_TEMA, "D4", [0, 1, 2, 3], 1.0, 52)
    for bar in (0, 8, 16):
        p.note("timbal", bar * 4, 3, 38, 56)
        p.note("campanas", bar * 4, 6, 62, 46)
    return p


def aldea():
    p = Pieza(96, 32, bpb=3)
    a = "Dm C Dm G Dm C Am Dm"
    b = "F C G Dm F C Am A"
    mel_a = ("D5:1 F5:.5 E5:.5 D5:1 | E5:1.5 D5:.5 C5:1 | D5:1 A4:1 D5:1 | B4:2 G4:1 |"
             "F5:1 E5:.5 F5:.5 G5:1 | E5:1 C5:1 E5:1 | A5:1.5 G5:.5 E5:1 | D5:3")
    mel_b = ("A5:2 F5:1 | G5:1 E5:1 C5:1 | D5:1.5 E5:.5 G5:1 | F5:1 D5:2 |"
             "C5:1 F5:1 A5:1 | G5:1.5 F5:.5 E5:1 | E5:1 C5:1 A4:1 | C#5:2 E5:1")
    p.mel("dulce", 0, mel_a, 74)
    p.mel("dulce", 8, mel_a, 80)
    p.mel("violin_popular", 8, mel_a, 62, octave=-1)
    p.mel("violin_popular", 16, mel_b, 76)
    p.mel("corno", 16, "A4:3 | G4:3 | B4:3 | A4:3 | A4:3 | G4:3 | A4:3 | A4:3", 54)
    p.mel("dulce", 24, mel_a, 76)
    p.mel("violin_popular", 24, "A4:3 | G4:3 | F4:3 | D4:3 | A4:3 | G4:3 | E4:3 | F4:3", 58)
    for bar, prog in ((0, a), (8, a), (16, b), (24, a)):
        p.arp("laud", bar, prog, "A3", [0, 2, 1, 3, 2, 1], 0.5, 62, 1.0)
        p.bass("pizz", bar, prog, [(0, 1, 0), (2, 1, 7)], 2, 70)
    p.pad("violas", 8, f"{a} {b} {a}", "D3", "C4", 2, 48)
    for k in range(32):  # bordon de zanfona
        if k % 4 == 0:
            p.note("armonio", k * 3, 12.1, 50, 46)
            p.note("armonio", k * 3, 12.1, 57, 40)
    p.drum("marco", 8, 24, "X..o.o", 62)
    p.drum("sonaja", 16, 8, "..x.x.", 60)
    return p


def epilogo():
    p = Pieza(64, 24)
    b = "Bb C Dm F Gm Bb C A"
    c = "Dm Gm Dm A Bb C Dsus4 D"
    p.mel("violin", 0, MEL_A, 72, octave=1)
    p.pad("cuerdas", 0, A_TEMA, "A3", "E5", 3, 50)
    p.arp("arpa", 0, A_TEMA, "D4", [0, 1, 2, 3], 1.0, 48)
    p.bass("bajo", 0, A_TEMA, LARGO, 2, 56)
    p.mel("cello", 8, "F3:2 D3:2 | G3:2 E3:2 | A3:3 G3:1 | F3:2 A3:2 | Bb3:2 G3:2 | D4:2 Bb3:2 | C4:2 G3:2 | A3:4", 76)
    p.mel("oboe", 8, "D5:4 | E5:4 | F5:2 E5:2 | C5:4 | D5:4 | F5:2 D5:2 | E5:4 | C#5:4", 62)
    p.pad("cuerdas", 8, b, "A3", "F5", 4, 60)
    p.arp("arpa", 8, b, "D4", [0, 2, 3, 2, 1, 2, 3, 2], 0.5, 52)
    p.bass("bajo", 8, b, MEDIO, 2, 64)
    # la resolucion: el motivo completa la caida hasta la tonica y la tercera se vuelve mayor
    fin = ("D4:1.5 A4:.5 Bb4:2 | G4:1 F4:1 E4:2 | F4:1.5 G4:.5 A4:2 | G4:2 E4:2 |"
           "F4:1.5 G4:.5 Bb4:2 | A4:1 G4:1 E4:2 | G4:2 E4:2 | D4:4")
    p.mel("violines", 16, fin, 82, octave=1)
    p.mel("coro", 16, fin, 68)
    p.mel("trompas", 16, "A3:4 | Bb3:4 | A3:4 | C#4:4 | D4:4 | E4:4 | G4:4 | F#4:4", 66)
    p.pad("cuerdas", 16, c, "A3", "F#5", 4, 66)
    p.pad("voces", 20, "Bb C Dsus4 D", "D4", "A5", 3, 60)
    p.bass("bajo", 16, c, LARGO, 2, 70)
    p.bass("organo", 16, c, LARGO, 2, 48)
    p.arp("arpa", 16, c, "D4", [0, 1, 2, 3, 2, 1, 2, 1], 0.5, 56)
    for k, m in enumerate((62, 66, 69, 74, 78, 81)):
        p.note("celesta", 92 + k * 0.33, 3, m + 12, 54)
    p.note("timbal", 92, 4, 38, 60)
    p.note("campanas", 92, 6, 62, 56)
    return p


# ---------------------------------------------------------------- regiones: cada funcion arma explora o combate

def valle(fight):
    p = Pieza(84, 24)
    a = "Dm Dm Bb C Gm Dm Asus4 Am"
    b = "Bb C Dm F Gm Bb Asus4 A"
    prog = f"{a} {b} {A_TEMA}"
    p.mel("corno", 0, "A4:3 D5:1 | C5:1.5 Bb4:.5 A4:2 | Bb4:2 D5:1 F5:1 | E5:3 C5:1 |"
                      "D5:1.5 C5:.5 Bb4:1 G4:1 | A4:2 F4:1 D4:1 | E4:2 D4:2 | E4:4", 74)
    p.mel("violin", 8, "D5:2 F5:2 | E5:1.5 D5:.5 C5:1 G5:1 | F5:3 A5:1 | A5:1.5 G5:.5 F5:2 |"
                       "G5:1 F5:1 D5:2 | F5:1.5 E5:.5 D5:2 | E5:2 D5:2 | C#5:4", 72)
    p.mel("cello", 16, MEL_A, 80)
    p.pad("cuerdas", 0, prog, "A3", "E5", 3, 52)
    p.bass("bajo", 0, prog, LARGO, 2, 58)
    p.arp("arpa", 0, prog, "D4", [0, None, 1, 2, None, 3, 2, None], 0.5, 50)
    if fight:
        combate(p, prog)
        p.mel("trompas", 16, MEL_A, 92, octave=1)
    return p


def pantano(fight):
    p = Pieza(76, 24)
    a = "Em F Em Dm Em F G F"
    b = "C Dm Em F Am G F F"
    c = "Em Am Em F C Am Dm F"
    prog = f"{a} {b} {c}"
    p.mel("fagot", 0, "E3:2 F3:1 E3:1 | A3:1.5 G3:.5 F3:2 | G3:1 B3:1 E3:2 | F3:4 |"
                      "E3:1 G3:1 B3:2 | C4:1.5 B3:.5 A3:2 | B3:1 D4:1 G3:2 | A3:2 F3:2", 80)
    p.mel("corno", 8, "G4:3 E4:1 | F4:2 A4:2 | B4:1.5 A4:.5 G4:2 | A4:3 F4:1 |"
                      "E4:2 C5:2 | B4:2 D5:2 | C5:1.5 B4:.5 A4:2 | F4:4", 70)
    p.theme("clarinete", 16, "E3", "frigio", 72)
    p.theme("clarinete", 20, "E4", "frigio", 66)
    p.pad("voces", 8, f"{b} {c}", "G3", "C5", 3, 48)
    p.pad("tremolo", 0, prog, "E3", "B4", 3, 40)
    p.bass("bajo", 0, prog, LARGO, 1, 62)
    p.arp("marimba", 0, prog, "E3", [0, None, None, 2, None, 1, None, None], 0.5, 56)
    p.arp("kalimba", 8, f"{b} {c}", "E4", [None, None, 3, None, None, None, 2, None], 0.5, 52)
    for k in range(0, 96, 8):
        p.note("campanas", k + 5.5, 3, 64 if k % 16 == 0 else 65, 36)
    if fight:
        combate(p, prog, bass=TRES, taiko="X..x..x.X..x....", frame="..x..x.o..x.x.x.", viola_fig=(0, 1, 0, 2, 0, 1, 0, 3),
                stabs=((0, 0.6), (1.5, 0.4), (3, 0.6)), extra_drum=("aro", "x.x...x.x.x...x.", 70))
        p.mel("trombon", 8, "E3:4 | F3:4 | G3:4 | A3:4 | A3:4 | B3:4 | A3:4 | C4:4", 84)
        p.theme("metales", 16, "E3", "frigio", 94)
        p.theme("metales", 20, "E4", "frigio", 90)
    return p


def montana(fight):
    p = Pieza(80, 24)
    a = "Bm G D A Bm G Em F#sus4"
    b = "G A Bm D Em G F#sus4 F#"
    c = "Bm Em Bm F# G D Em F#"
    prog = f"{a} {b} {c}"
    p.mel("trompas", 0, "B3:2 F#4:2 | G4:3 E4:1 | F#4:2 A4:1 F#4:1 | E4:4 |"
                        "D4:2 F#4:2 | G4:1.5 A4:.5 B4:2 | G4:1 F#4:1 E4:2 | F#4:4", 70)
    p.mel("violines", 8, "B4:2 D5:2 | C#5:2 E5:2 | F#5:3 D5:1 | A5:4 | G5:2 E5:2 | D5:2 B4:2 | C#5:3 B4:1 | A#4:4", 68)
    p.theme("flauta", 16, "B4", "eolico", 70)
    p.theme("trompas", 20, "B3", "eolico", 74)
    p.pad("cuerdas", 0, prog, "B3", "G5", 3, 46)
    p.pad("voces", 8, f"{b} {c}", "D4", "A5", 3, 42)
    p.bass("bajo", 0, prog, LARGO, 2, 56)
    p.arp("celesta", 0, prog, "B4", [0, 1, 2, 3, None, 2, None, None], 0.5, 48)
    p.arp("arpa", 0, prog, "B3", [0, None, 2, None, 1, None, 3, None], 0.5, 52)
    for k in range(0, 96, 16):
        p.note("timbal", k, 3, 47 - 12, 52)
    if fight:
        combate(p, prog, bass=GALOPE, taiko="X...x...X..xx...", frame="x.xx.xx.x.xx.xxx", viola_fig=(0, 1, 2, 3, 2, 3, 1, 2),
                stabs=((0, 1.0), (2, 0.4), (3, 0.4)), extra_drum=("yunque", "............x...", 66))
        p.theme("metales", 16, "B3", "eolico", 94)
        p.theme("metales", 20, "B3", "eolico", 96)
        p.mel("trombon", 8, "G3:4 | A3:4 | B3:4 | A3:4 | B3:4 | G3:4 | C#4:4 | C#4:4", 86)
    return p


def ciudad(fight):
    p = Pieza(92, 24)
    a = "Gm F Eb D Gm C Eb D"
    b = "Bb F Gm Eb Cm Gm D D"
    c = "Gm Cm Gm D Eb Bb Cm D"
    prog = f"{a} {b} {c}"
    p.mel("oboe", 0, "D5:1 G5:1 F5:.5 Eb5:.5 D5:1 | C5:1.5 D5:.5 A4:2 | Bb4:1 Eb5:1 G5:1.5 F5:.5 | F#5:2 D5:2 |"
                     "Bb5:1.5 A5:.5 G5:1 D5:1 | E5:2 G5:1 C5:1 | Eb5:1 D5:1 C5:1 Bb4:1 | A4:4", 74)
    p.mel("violines", 8, "D5:2 F5:2 | C5:2 A4:2 | Bb4:1 C5:1 D5:2 | G5:3 Eb5:1 |"
                         "Eb5:2 C5:2 | D5:2 Bb4:2 | A4:1 Bb4:1 C5:1 Eb5:1 | D5:4", 72)
    p.theme("trompas", 16, "G3", "eolico", 74)
    p.theme("oboe", 20, "G4", "eolico", 70)
    p.pad("organo", 0, prog, "G3", "D5", 3, 46)
    p.pad("cuerdas", 8, f"{b} {c}", "Bb3", "F5", 3, 50)
    p.pad("coro", 16, c, "D4", "Bb5", 3, 48)
    p.bass("cello", 0, prog, [(0, 1.5, 0), (1.5, 0.5, 12), (2, 2, 7)], 2, 62)
    p.arp("clave", 0, prog, "G3", [0, 2, 1, 3, 2, 3, 1, 2], 0.5, 56, 0.55)
    for k in range(0, 96, 16):
        p.note("campanas", k, 6, 55, 56)
        p.note("campanas", k + 2, 6, 62, 40)
    if fight:
        combate(p, prog, bass=PULSO, taiko="X.......X.x.....", frame="x.x.xxx.x.x.xxxx", viola_fig=(3, 2, 1, 0, 1, 2, 1, 0),
                stabs=((0, 0.5), (1.5, 0.5), (2.5, 0.5)), extra_drum=("marco_agudo", "....x.......x.o.", 80))
        p.theme("metales", 16, "G3", "eolico", 94)
        p.theme("metales", 20, "G4", "eolico", 88)
        p.mel("trombon", 8, "Bb3:4 | A3:4 | Bb3:4 | Bb3:4 | C4:4 | Bb3:4 | A3:4 | F#3:4", 84)
    return p


def cripta(fight):
    p = Pieza(72, 20)
    a = "Cm Db Cm Bbm Ab Db Bbm C"
    b = "Fm Db Ab Bbm Fm Gb Db C"
    c = "Cm Fm Db Cm"
    prog = f"{a} {b} {c}"
    p.mel("cello", 0, "C3:3 Db3:1 | F3:2 Db3:2 | Eb3:1.5 F3:.5 G3:2 | F3:3 Db3:1 |"
                      "C3:2 Eb3:2 | F3:2 Ab3:2 | Bb3:1.5 Ab3:.5 F3:2 | E3:4", 76)
    p.mel("coro", 8, "C5:4 | Db5:4 | Eb5:2 C5:2 | Db5:2 F5:2 | Ab5:3 F5:1 | Gb5:2 Db5:2 | F5:2 Ab4:2 | G4:4", 62)
    p.theme("viola", 16, "C4", "frigio", 70)
    p.mel("cello", 18, "Db3:4 | C3:4", 66)
    p.pad("organo", 0, prog, "C3", "G4", 3, 44)
    p.pad("voces", 0, a, "G3", "C5", 3, 40)
    p.pad("cuerdas", 8, f"{b} {c}", "C4", "Ab5", 3, 46)
    p.bass("bajo", 0, prog, LARGO, 1, 60)
    for k in range(0, 80, 8):
        p.note("campanas", k, 7, 48 if k % 16 == 0 else 49, 50)
    p.arp("arpa", 8, b, "C4", [0, None, None, None, 2, None, 1, None], 0.5, 46)
    if fight:
        combate(p, prog, bass=TRES, taiko="X.....x.X.x.....", frame="x..x..x.x..x..xx", viola_fig=(0, 1, 2, 1, 3, 1, 2, 1),
                stabs=((0, 0.75), (2.75, 0.75)), extra_drum=("aro", "..x...x...x...xx", 64))
        p.mel("metales", 8, "C4:4 | Db4:4 | Eb4:4 | F4:4 | Ab4:4 | Gb4:4 | F4:4 | E4:4", 90)
        p.theme("trombon", 16, "C3", "frigio", 96)
        for k in range(0, 80, 8):
            p.note("timbal", k, 2, 36, 90)
    return p


def abismo(fight):
    p = Pieza(70, 20)
    a = "Fm Gb Fm Ebm Db Gb Ebm F5"
    b = "Bbm Gb Db Ebm Fm Gb Ebm Gb"
    c = "Fm Gb Ebm F5"
    prog = f"{a} {b} {c}"
    p.mel("viola", 0, "r:2 F3:2 | Gb3:3 Bb3:1 | C4:4 | Bb3:2 Gb3:2 | Ab3:3 F3:1 | Gb3:2 Db4:2 | Bb3:2 Eb4:2 | C4:4", 70)
    p.mel("coro", 8, "Bb4:4 | Db5:4 | F5:3 Db5:1 | Eb5:2 Gb5:2 | F5:4 | Gb5:4 | Eb5:2 Bb4:2 | Db5:4", 60)
    p.theme("voces", 16, "F4", "frigio", 66)
    p.pad("voces", 0, a, "F3", "Db5", 3, 40, key="voces_fondo")
    p.pad("tremolo", 0, prog, "F3", "C5", 3, 36)
    p.pad("cuerdas", 8, f"{b} {c}", "F3", "Db5", 3, 46)
    p.bass("bajo", 0, prog, LARGO, 1, 66)
    p.bass("organo", 0, prog, LARGO, 1, 40)
    p.arp("celesta", 0, prog, "F4", [3, None, None, None, None, 1, None, None, None, None, 2, None, None], 0.5, 38)
    for k in range(3, 76, 8):  # disonancia: el hechizo "respira"
        p.note("tremolo", k, 3, 77 if k % 16 == 3 else 78, 40, key="roce")
    p.swell("roce", (0, 20), (5, 90), (10, 30), (15, 100), (20, 20))
    if fight:
        combate(p, prog, bass=GALOPE, taiko="X..x..X...x.X...", frame="..xx..x...xx..xx", viola_fig=(0, 3, 1, 3, 2, 3, 1, 3),
                stabs=((0, 0.5), (0.75, 0.5), (2.5, 1.0)), extra_drum=("yunque", "....x.......x...", 56))
        p.mel("metales", 8, "F3:4 | Gb3:4 | Ab3:4 | Bb3:4 | C4:4 | Db4:4 | Bb3:4 | Db4:4", 92)
        p.theme("trombon", 16, "F3", "frigio", 98)
    return p


# ---------------------------------------------------------------- jefes

def _boss(p, prog, bass, taiko, frame, fig, stabs, extra=None):
    combate(p, prog, bass=bass, taiko=taiko, frame=frame, viola_fig=fig, stabs=stabs, extra_drum=extra)
    p.pad("cuerdas", 0, prog, "A3", "F5", 3, 62)
    n = len(prog.split())
    for k in range(0, n, 4):
        p.note("timbal", k * p.bpb, 2, 38, 96)


def jefe_custodio():
    p = Pieza(120, 32)
    a = "Dm Dm Bb A Dm C Bb A"
    b = "Gm Dm Eb A Gm Dm Bb A"
    prog = f"{a} {a} {b} {a}"
    _boss(p, prog, TRES, "X..x..x.X..x..x.", "..x.x...x.x.x.xx", (0, 2, 1, 2, 0, 3, 1, 2), ((0, 0.5), (1.5, 0.4)), ("yunque", "........x.......", 70))
    mel = "D3:2 A3:2 | Bb3:1.5 A3:.5 G3:1 F3:1 | F3:2 D3:2 | E3:2 C#3:2 | D3:2 F3:2 | G3:2 E3:2 | D3:1 F3:1 Bb3:2 | A3:4"
    p.mel("trombon", 0, mel, 92)
    p.mel("metales", 8, mel, 96, octave=1)
    p.mel("violines", 16, "D5:2 Bb4:2 | A4:2 F4:2 | G4:2 Bb4:2 | A4:3 C#5:1 | D5:2 G5:2 | F5:2 D5:2 | D5:1 F5:1 Bb5:2 | A5:4", 92)
    p.pad("coro", 16, b, "D4", "A5", 3, 76)
    p.theme("metales", 24, "D4", "eolico", 104)
    p.theme("coro", 24, "D5", "eolico", 84)
    p.theme("trompas", 28, "D4", "eolico", 100)
    p.mel("violines", 24, "A4:4 | Bb4:4 | D5:4 | C#5:4 | F5:4 | E5:4 | D5:4 | E5:4", 86)
    p.mel("tuba", 24, "D2:4 | D2:4 | Bb1:4 | A1:4 | D2:4 | C2:4 | Bb1:4 | A1:4", 90)
    return p


def jefe():
    p = Pieza(132, 32)
    a = "Em Em F Em Em Dm F Em"
    b = "C D Em Em C Am F F"
    prog = f"{a} {a} {b} {a}"
    _boss(p, prog, GALOPE, "X.x...X...x.X.x.", "x.xx..x.x.xx..xx", (3, 1, 2, 0, 3, 1, 2, 1), ((0, 0.4), (0.75, 0.4), (2.5, 0.4)),
          ("aro", "x...x...x...x.x.", 72))
    mel = "E4:1.5 F4:.5 G4:2 | B4:3 G4:1 | A4:1 F4:1 C5:2 | B4:4 | G4:1.5 A4:.5 B4:2 | A4:2 D5:2 | C5:1 A4:1 F4:2 | E4:4"
    p.mel("trompas", 0, mel, 94, octave=-1)
    p.mel("violines", 8, mel, 92, octave=1)
    p.mel("trombon", 8, "E3:4 | E3:4 | F3:4 | E3:4 | G3:4 | F3:4 | A3:4 | G3:4", 88)
    p.pad("coro", 16, b, "E4", "B5", 3, 84)
    p.mel("metales", 16, "E4:2 G4:2 | F#4:2 A4:2 | G4:3 B4:1 | E5:4 | E4:2 G4:2 | C5:2 E5:2 | F5:3 C5:1 | A4:4", 100)
    p.theme("metales", 24, "E4", "frigio", 106, key="metal_tema")
    p.theme("metales", 28, "E4", "frigio", 108, key="metal_tema")
    p.theme("coro", 24, "E5", "frigio", 90, key="coro_tema")
    p.theme("coro", 28, "E5", "frigio", 92, key="coro_tema")
    p.mel("tuba", 24, "E2:4 | E2:4 | F2:4 | E2:4 | E2:4 | D2:4 | F2:4 | E2:4", 94)
    return p


def jefe_final():
    p = Pieza(140, 48)
    a = "Dm Dm Bb Bb Gm Gm A A"
    b = "Dm F C Gm Bb F Gm A"
    t = "Dm Dm Gm Gm Dm Dm A A"
    prog = f"{a} {a} {t} {b} {b} {t}"
    _boss(p, prog, GALOPE, "X..xX...X..xX.x.", "x.xxx.xxx.xxx.xx", (0, 1, 2, 3, 2, 1, 2, 3), ((0, 0.6), (1.5, 0.4), (3, 0.4)),
          ("yunque", "....x.......x...", 64))
    p.pad("organo", 0, prog, "D3", "A4", 3, 66)
    p.arp("violines", 0, f"{a} {a}", "D4", [0, 1, 2, 3, 2, 1], 0.5, 72, 0.45, key="violin_fig")
    p.mel("trombon", 8, "D3:4 | F3:4 | F3:4 | D3:4 | G3:4 | Bb3:4 | A3:4 | C#3:4", 98)
    # tema aumentado (x2): el hechizo lanzandose a camara lenta sobre el pulso rapido
    p.theme("metales", 16, "D3", "eolico", 108, 2.0, key="metal_tema")
    p.theme("coro", 16, "D4", "eolico", 96, 2.0, key="coro_tema")
    p.mel("violines", 24, "D5:2 F5:2 | A5:3 F5:1 | G5:2 E5:2 | D5:2 Bb4:2 | D5:1.5 E5:.5 F5:2 | A5:2 C6:2 | Bb5:2 G5:2 | A5:4", 98)
    p.mel("trompas", 32, "D4:2 F4:2 | A4:3 F4:1 | G4:2 E4:2 | D4:2 Bb3:2 | D4:1.5 E4:.5 F4:2 | A4:2 C5:2 | Bb4:2 G4:2 | A4:4", 100)
    p.pad("coro", 24, f"{b} {b}", "D4", "A5", 3, 82)
    p.theme("metales", 40, "D4", "eolico", 112, 2.0, key="metal_tema")
    p.theme("coro", 40, "D5", "eolico", 100, 2.0, key="coro_tema")
    p.theme("violines", 40, "D5", "eolico", 100, 2.0)
    for bar in range(16, 24, 2):
        p.note("campanas", bar * 4, 6, 62, 90)
        p.note("campanas", (bar + 24) * 4, 6, 62, 96)
    p.bass("tuba", 16, f"{t} {b} {b} {t}", LARGO, 1, 90)
    return p


# ---------------------------------------------------------------- cortinas

def victoria():
    p = Pieza(100, 4)
    p.mel("metales", 0, "D4:.5 F#4:.5 A4:1 D5:1.5 C5:.5 | B4:1 G4:1 E5:2 | D5:4 | r:4", 96)
    p.pad("cuerdas", 0, "D G D", "A3", "F#5", 4, 80)
    p.bass("bajo", 0, "D G D", LARGO, 2, 82)
    p.arp("arpa", 2, "D", "D4", [0, 1, 2, 3], 0.25, 70)
    p.drum("taiko", 0, 1, "X.......x.x.....", 92)
    p.drum("taiko", 2, 1, "X...............", 100)
    p.note("campanas", 8, 4, 74, 60)
    return p


def derrota():
    p = Pieza(60, 3)
    p.mel("cello", 0, "A3:1.5 G3:.5 F3:2 | E3:2 C#3:2 | D3:4", 74)
    p.pad("cuerdas", 0, "Dm A Dm", "A3", "D5", 3, 52)
    p.bass("bajo", 0, "Dm A Dm", LARGO, 1, 66)
    p.note("campanas", 8, 4, 50, 54)
    p.drum("taiko", 0, 1, "X...............", 70)
    return p


def descubrimiento():
    p = Pieza(84, 2)
    for k, m in enumerate((62, 69, 70, 74, 76, 81)):
        p.note("arpa", k * 0.35, 4, m, 64 + k * 4)
    p.pad("voces", 0, "Bbmaj7 Asus2", "A3", "E5", 3, 54)
    p.mel("celesta", 0, "r:2 D6:.5 E6:.5 A6:1 | E6:4", 58)
    p.bass("bajo", 0, "Bb A", LARGO, 2, 48)
    return p


FIXED = {"menu": menu, "aldea": aldea, "jefe_custodio": jefe_custodio, "jefe": jefe, "jefe_final": jefe_final,
         "epilogo": epilogo}
REGIONS = {"valle": valle, "pantano": pantano, "montana": montana, "ciudad": ciudad, "cripta": cripta, "abismo": abismo}
STINGERS = {"victoria": victoria, "derrota": derrota, "descubrimiento": descubrimiento}
# loudness integrada: exploracion atras, combate y jefes al frente
TARGET = {"menu": -18, "aldea": -20, "epilogo": -18, "jefe_custodio": -16, "jefe": -16, "jefe_final": -15}


def pieces():
    for name, fn in FIXED.items():
        yield name, fn, TARGET[name], True
    for region, fn in REGIONS.items():
        yield f"{region}_explora", lambda f=fn: f(False), -21, True
        yield f"{region}_combate", lambda f=fn: f(True), -17, True
    for name, fn in STINGERS.items():
        yield name, fn, -16, False


def render(out_dir, only=None):
    os.makedirs(out_dir, exist_ok=True)
    synth_ = Sinte()
    for name, fn, target, loop in pieces():
        if only and not any(o in name for o in only):
            continue
        seed("musica_" + name)
        x = mixdown(fn(), synth_, loop)
        if not loop:  # cortar la cola ya inaudible
            loud = np.nonzero(np.abs(x).max(axis=1) > np.abs(x).max() * 0.003)[0]
            x = x[:loud[-1]]
            x = np.stack([fade(x[:, c], 0.002, 0.3) for c in range(2)], axis=1)
        write_ogg(os.path.join(out_dir, name + ".ogg"), master(x, target, loop), loop)
        print(" ", name, flush=True)
