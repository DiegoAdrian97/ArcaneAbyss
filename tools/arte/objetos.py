"""Utilería, herramientas, fauna chica y clips de objetos (lo que antes eran cajas y cilindros en GDScript).

    /home/claude/bl/bin/python tools/arte/objetos.py [nombres...]   (sin nombres: todo)

Sale a assets/models/env/objetos/, assets/models/fauna/ y (fuego, tarima, gradas) assets/models/env/cripta/.
Las piezas se escriben en coordenadas de Godot (Y arriba, -Z al frente); G() las pasa a Blender.
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import kit  # noqa: E402
from kit import R, T, Matrix, Pieza, Vector, bmesh, bpy  # noqa: E402

PI = math.pi
TAU = math.tau
DIR = os.path.join(kit.RAIZ, "assets/models/env/objetos")
FAUNA = os.path.join(kit.RAIZ, "assets/models/fauna")
CRIPTA = os.path.join(kit.RAIZ, "assets/models/env/cripta")
PIEZAS = {}  # nombre -> (función, clase, carpeta, suelo, musgo)
TOPES = {"chico": (300, 1500), "grande": (1500, 5000), "efecto": (60, 500), "plantilla": (12, 400)}


def pieza(clase="chico", carpeta=DIR, suelo=None, musgo=0.0, nombre=None):
    def deco(fn):
        PIEZAS[nombre or fn.__name__] = (fn, clase, carpeta, suelo, musgo)
        return fn
    return deco


def G(x, y, z):
    return (x, -z, y)


# ------------------------------------------------------------------ primitivas en ejes Godot
def caja(p, c, d, mat, bisel=0.012, desorden=0.004, astillas=0.4, M=None):
    p.bloque(G(*c), (d[0], d[2], d[1]), bisel=bisel, desorden=desorden, astillas=astillas, mat=mat, M=M)


def palo(p, pts, radios, mat, seg=7, **kw):
    p.tubo([G(*q) for q in pts], radios, seg=seg, mat=mat, **kw)


def vara(p, a, b, r0, r1, mat, seg=7, n=5, curva=0.0, **kw):
    """Barra torcida de a a b."""
    a, b = Vector(a), Vector(b)
    pts, rs = [], []
    for i in range(n):
        t = i / (n - 1)
        w = math.sin(t * PI) * curva
        j = Vector([p.rng.uniform(-1, 1) * r0 * 0.18 for _ in range(3)]) if 0 < i < n - 1 else Vector()
        pts.append(tuple(a.lerp(b, t) + j + Vector((w, 0, w * 0.6))))
        rs.append((r0 + (r1 - r0) * t) * p.rng.uniform(0.92, 1.1))
    palo(p, pts, rs, mat, seg, **kw)


def torno(p, perfil, mat, c=(0, 0, 0), seg=16, rot=None, **kw):
    p.torno(perfil, seg=seg, mat=mat, M=T(*G(*c)) @ (rot or Matrix()), **kw)


def aro(p, c, radio, grosor, mat, plano="xz", n=18, seg=6):
    pts = []
    for i in range(n):
        a = TAU * i / n
        u, v = radio * math.cos(a), radio * math.sin(a)
        q = {"xz": (u, 0, v), "xy": (u, v, 0), "yz": (0, u, v)}[plano]
        pts.append((c[0] + q[0], c[1] + q[1], c[2] + q[2]))
    palo(p, pts, grosor, mat, seg, cerrado=True)


def bola(p, c, r, mat, escala=(1, 1, 1), ruido=0.06, sub=2):
    p.roca(G(*c), r, escala=(escala[0], escala[2], escala[1]), ruido=ruido, sub=sub, mat=mat)


def placa(p, contorno, z, grosor, mat, bisel=0.004):
    """Silueta en el plano XY de Godot, extruida en Z (hojas, barbas, filos)."""
    p.prisma(list(contorno), -z - grosor / 2, -z + grosor / 2, bisel=bisel, mat=mat)


# ------------------------------------------------------------------ utilería del mundo
@pieza("grande", suelo=0.0, musgo=0.6)
def nido(p):
    for i in range(30):
        a = i * 2.4
        r = 1.5 + p.rng.uniform(-.12, .12)
        y = 0.1 + (i % 5) * 0.105
        giro = a + PI / 2 + p.rng.uniform(-.25, .25)
        d = Vector((math.cos(giro), p.rng.uniform(-.12, .12), math.sin(giro))) * p.rng.uniform(.6, .85)
        c = Vector((math.cos(a) * r, y, math.sin(a) * r))
        vara(p, c - d, c + d, .05, .018, "corteza_muerta", seg=5, n=5, curva=p.rng.uniform(-.09, .09))
        if i % 3 == 0:
            vara(p, c, c + Vector((d.z, .5, -d.x)) * .45, .022, .006, "corteza_muerta", seg=4, n=3)
    for i in range(40):  # paja en el fondo
        a, r = p.rng.random() * TAU, p.rng.random() * 1.2
        c = Vector((math.cos(a) * r, .04, math.sin(a) * r))
        d = Vector((p.rng.uniform(-.4, .4), p.rng.uniform(0, .08), p.rng.uniform(-.4, .4)))
        vara(p, c, c + d, .012, .004, "paja", seg=3, n=3)


@pieza("grande", suelo=0.0, musgo=0.2)
def muneco(p):
    vara(p, (0, 0, 0), (0.02, 1.75, 0), .08, .065, "madera_viga", seg=10, n=6)
    vara(p, (-.57, 1.30, 0), (.58, 1.34, .01), .048, .052, "madera_viga", seg=8)
    torno(p, [(.14, -.38), (.24, -.33), (.27, -.18), (.235, 0), (.215, .14), (.255, .27), (.17, .36), (.08, .39)],
          "paja", c=(0, 1.08, 0), seg=18, jit=.014)
    for y in (.82, 1.06, 1.33):
        aro(p, (0, y, 0), .262 if y < 1.0 else .235, .016, "cuero", n=20, seg=5)
        caja(p, (.07, y, .252 if y < 1.0 else .228), (.055, .05, .025), "hierro", bisel=.006)
    for x in (-.5, .5):
        torno(p, [(.06, -.12), (.11, -.07), (.1, .06), (.075, .12)], "paja", c=(x, 1.32, 0), seg=10,
              rot=R(PI / 2, "Y"), jit=.01)
        aro(p, (x, 1.32, 0), .098, .012, "cuero", plano="yz", n=10, seg=4)
        for i in range(9):  # mechones que se escapan
            a = TAU * i / 9
            b = (x + math.copysign(.12, x), 1.32 + math.sin(a) * .06, math.cos(a) * .06)
            vara(p, b, (b[0] + math.copysign(.09, x), b[1] + math.sin(a) * .07 - .03, b[2] + math.cos(a) * .07),
                 .012, .002, "paja", seg=3, n=3)
    bola(p, (0.015, 1.66, 0), .17, "tela", escala=(1, 1.08, .95), ruido=.07)
    torno(p, [(.13, -.045), (.075, 0), (.09, .035)], "cuero", c=(0, 1.50, 0), seg=14)
    for s in (-1, 1):  # la cara, dos cruces cosidas
        for k in (-1, 1):
            vara(p, (s * .06 - .02, 1.69 - .02 * k, .166), (s * .06 + .02, 1.69 + .02 * k, .166), .006, .006, "cuero", seg=4, n=2)
    for a in (0, PI / 2):
        caja(p, (0, .05, 0), (.95, .095, .12), "madera_viga", M=R(a + .05, "Z"))


@pieza(suelo=0.0, musgo=0.8)
def pedestal(p):
    caja(p, (0, .07, 0), (.72, .14, .72), "piedra_tallada", bisel=.03, desorden=.012, astillas=1.0)
    torno(p, [(.3, .14), (.31, .18), (.26, .21), (.215, .26), (.195, .5), (.2, .68), (.23, .72), (.235, .75),
              (.27, .76), (.33, .8), (.36, .84), (.362, .88), (.33, .9)], "piedra_tallada", seg=10, jit=.006)


@pieza(suelo=0.0, musgo=0.8)
def inscripcion(p):
    caja(p, (0, .1, 0), (1.05, .2, .42), "piedra_tallada", bisel=.028, desorden=.014, astillas=1.0)
    M = T(*G(0, .7, 0)) @ R(-.06, "X")
    contorno = [(-.4, -.52), (.4, -.52), (.41, .2), (.37, .38), (.22, .5), (.05, .54), (-.12, .5), (-.2, .44),
                (-.3, .46), (-.39, .33), (-.405, .0)]
    p.prisma(contorno, -.08, .08, bisel=.018, mat="piedra_tallada", M=M, jit=.008)
    for i, ancho in enumerate((.52, .44, .56, .38, .48)):
        y = .32 - i * .14
        x = -ancho / 2
        while x < ancho / 2 - .03:
            w = p.rng.uniform(.05, .095)
            p.caja((x + w / 2, -.083, y + p.rng.uniform(-.005, .005)), (w, .012, p.rng.uniform(.03, .045)),
                   bisel=.004, mat="obsidiana", M=M)
            x += w + .016


@pieza("grande", suelo=0.0, musgo=0.5)
def atajo_arbol(p):
    torno(p, [(.62, 0), (.5, .22), (.43, .5), (.4, 1.2), (.41, 1.8), (.37, 2.6), (.39, 3.1), (.35, 3.9),
              (.34, 4.6), (.31, 5.2), (.3, 5.75)], "corteza_muerta", seg=22, jit=.028)
    for i in range(7):  # raíces
        a = i * TAU / 7 + .3
        c = (math.cos(a), math.sin(a))
        palo(p, [(c[0] * .34, .42, c[1] * .34), (c[0] * .56, .14, c[1] * .56), (c[0] * .82, .02, c[1] * .82)],
             [.13, .085, .025], "corteza_muerta", 10)
    for i in range(9):  # la punta quebrada
        a = i * TAU / 9
        r = .22
        h = p.rng.uniform(.14, .5)
        palo(p, [(math.cos(a) * r, 5.65, math.sin(a) * r), (math.cos(a) * r * 1.1, 5.65 + h, math.sin(a) * r * 1.1)],
             [.085, .004], "corteza_muerta", 5)
    for i in range(8):
        a = i * 2.3
        y = 2.4 + i * .42
        d = Vector((math.sin(a), 0, math.cos(a)))
        b = Vector((0, y, 0)) + d * .32
        codo = b + d * (.55 - i * .025) + Vector((0, .25, 0))
        fin = codo + d * (.45 - i * .02) + Vector((d.z * .2, .42, -d.x * .2))
        palo(p, [tuple(b), tuple(codo), tuple(fin)], [.1 - i * .006, .055, .012], "corteza_muerta", 9)
        vara(p, codo, codo + Vector((-d.z * .3, .3, d.x * .3)), .032, .006, "corteza_muerta", seg=5, n=4)


@pieza("grande", suelo=0.0, musgo=0.3)
def atajo_puerta(p):
    for i in range(7):
        h = 2.7 - p.rng.uniform(0, .05)
        caja(p, (-1.02 + i * .34, h / 2, p.rng.uniform(-.008, .008)), (.322, h, .1), "madera_tabla",
             bisel=.016, desorden=.008, astillas=1.0)
    for y in (.5, 1.4, 2.3):
        for s in (-1, 1):
            caja(p, (0, y, s * .062), (2.4, .13, .03), "hierro", bisel=.008)
            for i in range(7):
                torno(p, [(.034, 0), (.026, .018), (.006, .03)], "hierro", c=(-1.02 + i * .34, y, s * .078), seg=8,
                      rot=R(PI / 2 * s, "X"))
    for s in (-1, 1):
        aro(p, (.62, 1.18, s * .1), .1, .014, "hierro", plano="xy", n=14, seg=5)
        caja(p, (.62, 1.29, s * .075), (.08, .07, .05), "hierro", bisel=.01)


@pieza("grande", suelo=0.0, musgo=0.2)
def atajo_reja(p):
    for i in range(10):
        x = -1.08 + i * .24
        palo(p, [(x, 0, 0), (x, .1, 0), (x, 1.4, p.rng.uniform(-.01, .01)), (x, 2.62, 0), (x, 2.7 + (i % 2) * .05, 0)],
             [.004, .032, .028, .028, .006], "hierro", 8)
        for y in (.5, 1.4, 2.3):
            torno(p, [(.036, -.05), (.048, 0), (.036, .05)], "hierro", c=(x, y, 0), seg=8, tapas=False)
    for y in (.5, 1.4, 2.3):
        caja(p, (0, y, 0), (2.4, .09, .075), "hierro", bisel=.014, desorden=.006)
        for x in (-1.18, 1.18):
            bola(p, (x, y, 0), .055, "hierro", ruido=.04, sub=1)


@pieza("grande", suelo=0.0, musgo=0.9)
def umbral(p):
    n = 14
    for i in range(n):  # dovelas en anillo, cada una con su alto
        a0, a1 = TAU * i / n + .012, TAU * (i + 1) / n - .012
        poli = [(math.cos(a) * r, math.sin(a) * r) for a, r in
                ((a0, .8), (a0, 1.09), ((a0 + a1) / 2, 1.1), (a1, 1.09), (a1, .8))]
        h = .16 - p.rng.uniform(0, .025)
        p.prisma(poli, 0, h, bisel=.02, mat="piedra_tallada", eje="z", jit=.008)
    torno(p, [(.79, 0), (.79, .15), (.74, .185), (.55, .18), (.53, .165), (.3, .17), (.28, .19), (.02, .19)],
          "obsidiana", seg=28, jit=.002)
    for i in range(7):
        a = TAU * i / 7
        caja(p, (math.cos(a) * .42, .178, math.sin(a) * .42), (.17, .02, .035), "hierro", bisel=.005, M=R(-a, "Z"))


@pieza("grande", suelo=0.0)
def banco_carpintero(p):
    for x in (-.6, .6):
        for z in (-.25, .25):
            caja(p, (x, .41, z), (.11, .82, .11), "madera_viga", bisel=.018, desorden=.008, astillas=1.0)
        caja(p, (x, .24, 0), (.08, .07, .5), "madera_viga")
    for i in range(3):
        caja(p, (p.rng.uniform(-.015, .015), .86, -.24 + i * .24), (1.5, .08, .232), "madera_tabla", bisel=.012,
             desorden=.006, astillas=1.0)
    caja(p, (0, .25, 0), (1.2, .05, .4), "madera_tabla")
    # morsa, serrucho, mazo y virutas
    caja(p, (-.66, .82, .39), (.2, .14, .08), "madera_viga")
    vara(p, (-.66, .82, .42), (-.66, .82, .52), .022, .022, "hierro", n=2)
    vara(p, (-.74, .82, .51), (-.58, .82, .51), .011, .011, "madera_viga", n=2)
    hoja = [(-.05, .9), (.4, .905)] + [(.4 - i * .045 - (.022 if i % 2 else 0), .97 if i % 2 == 0 else .985)
                                       for i in range(11)] + [(-.05, .96)]
    placa(p, hoja, .08, .006, "hierro", bisel=.0015)
    aro(p, (-.1, .93, .08), .055, .018, "madera_viga", plano="xy", n=10)
    torno(p, [(.05, -.075), (.07, -.05), (.07, .05), (.05, .075)], "madera_viga", c=(-.38, .97, -.12), seg=10,
          rot=R(PI / 2, "Y"))
    vara(p, (-.38, .93, -.12), (-.2, .915, .05), .018, .02, "madera_viga", n=3)
    for i in range(13):
        aro(p, (.45 + p.rng.uniform(-.2, .2), .912, -.15 + p.rng.uniform(-.12, .12)), .022, .006, "madera_tabla",
            plano="xy", n=7, seg=3)


@pieza("grande")
def plataforma_elevador(p):
    w, h, d = 2.4, .2, 2.4
    for i in range(6):
        caja(p, (0, h - .045, (i - 2.5) * d / 6), (w, .09, d / 6 - .022), "madera_tabla", bisel=.012,
             desorden=.006, astillas=1.0)
    for s in (-1, 1):
        caja(p, (0, .06, s * (d / 2 - .1)), (w, .12, .16), "madera_viga", bisel=.022, astillas=1.0)
        caja(p, (s * (w / 2 - .02), h - .02, 0), (.05, .05, d), "hierro")
        for t in (-1, 1):
            a, b = (s * 1.08, h, t * 1.08), (s * .04, 3.2, t * .04)
            p.cadena(G(*a), G(*b), eslabon=.24, grosor=.022)
            aro(p, (a[0], h + .04, a[2]), .05, .014, "hierro", plano="xy", n=10, seg=4)
    aro(p, (0, 3.28, 0), .09, .025, "hierro", plano="xy", n=14)
    vara(p, (0, 3.36, 0), (0, 3.46, 0), .03, .03, "hierro", n=2)


@pieza()
def palanca_base(p):
    caja(p, (0, .6, 0), (.4, .3, .3), "piedra_tallada", bisel=.04, desorden=.012, astillas=1.0)
    caja(p, (0, .24, 0), (.24, .48, .2), "piedra_tallada", bisel=.03, desorden=.01, astillas=1.0)
    caja(p, (0, .03, 0), (.46, .07, .38), "piedra_tallada", bisel=.02)
    for x in (-.09, .09):
        caja(p, (x, .765, 0), (.045, .06, .24), "hierro", bisel=.01)
    vara(p, (-.14, .72, 0), (.14, .72, 0), .025, .025, "hierro", n=2)


@pieza()
def palanca_mango(p):
    vara(p, (0, 0, 0), (0, .5, 0), .028, .032, "hierro", seg=10, n=4)
    torno(p, [(.034, .42), (.052, .45), (.047, .5), (.05, .55), (.056, .6), (.035, .64), (.008, .65)],
          "madera_viga", seg=12)
    for y in (.45, .59):
        aro(p, (0, y, 0), .055, .008, "cuero", n=12, seg=4)


# ------------------------------------------------------------------ herramientas de los vecinos (mango en +Y)
def mango(p, y0, y1, r, mat="madera_viga", seg=10, amarre=True):
    torno(p, [(r * .7, y0), (r * 1.18, y0 + .012), (r, y0 + .035), (r * .88, (y0 + y1) / 2), (r, y1)], mat,
          seg=seg, jit=.0008)
    if amarre:
        for i in range(5):
            aro(p, (0, -.045 + i * .022, 0), r * 1.02, .0035, "cuero", n=10, seg=4)


@pieza()
def martillo(p):
    mango(p, -.07, .29, .015)
    caja(p, (0, .29, -.004), (.055, .058, .1), "hierro", bisel=.011, desorden=.002)
    torno(p, [(.03, -.018), (.031, .008), (.024, .02)], "hierro", c=(0, .29, -.072), seg=10, rot=R(PI / 2, "X"))
    caja(p, (0, .29, .06), (.03, .036, .035), "hierro", bisel=.012)
    aro(p, (0, .255, 0), .019, .006, "hierro", n=10, seg=4)


@pieza()
def cuchillo(p):
    mango(p, -.06, .06, .0125)
    torno(p, [(.014, .056), (.019, .064), (.014, .072)], "bronce", seg=12)
    caja(p, (0, .072, 0), (.012, .012, .05), "bronce", bisel=.004)
    q = [(.014, .075), (.018, .12), (.015, .17), (.006, .215), (-.004, .24), (-.01, .2), (-.013, .13), (-.012, .075)]
    # la hoja mira al costado: lomo en +Z
    p.prisma([(-x, y) for x, y in q], -.0028, .0028, bisel=.0022, mat="hierro", eje="x")


@pieza()
def pluma(p):
    palo(p, [(0, -.07, 0), (.001, .02, 0), (.006, .13, 0), (.015, .19, 0)], [.002, .0038, .0026, .001], "hueso", 6)
    for s in (-1, 1):
        for i in range(9):  # barbas sueltas, una a una
            y = .045 + i * .017
            x = .001 + .0075 * i / 9 * i / 9
            w = .019 * math.sin(PI * (i + 1) / 10.5) + .004
            placa(p, [(x, y), (x + s * w * .7, y + .016), (x + s * w, y + .034), (x + s * w * .5, y + .032), (x, y + .016)],
                  s * .0006, .0012, "hueso", bisel=.0003)


@pieza()
def cucharon(p):
    mango(p, -.08, .255, .0085)
    torno(p, [(.006, .245), (.024, .252), (.038, .272), (.041, .292), (.035, .292), (.03, .276), (.008, .262)],
          "madera_viga", seg=16, jit=.0008)


@pieza()
def azada(p):
    mango(p, -.19, .87, .016)
    caja(p, (0, .86, -.01), (.04, .045, .05), "hierro", bisel=.008)
    for i in range(3):  # el cuello baja hacia el filo
        caja(p, (0, .862 - i * i * .004, -.045 - i * .05), (.045 + i * .03, .016 - i * .003, .056), "hierro", bisel=.005)
    torno(p, [(.021, .82), (.02, .845)], "hierro", seg=10, tapas=False)


def filo(p, pts, grosor, bisel=.006):
    """Perfil en el plano ZY de Godot (z, y), extruido en X."""
    p.prisma([(-z, y) for z, y in pts], -grosor / 2, grosor / 2, bisel=bisel, mat="hierro", eje="x")


@pieza()
def hacha(p):
    mango(p, -.11, .6, .0165)
    filo(p, [(.035, .495), (.035, .565), (-.015, .565), (-.085, .585), (-.165, .625), (-.19, .565), (-.188, .5),
             (-.165, .44), (-.085, .485), (-.015, .495)], .026, .008)
    torno(p, [(.023, .485), (.024, .575), (.014, .59)], "hierro", seg=10)


@pieza()
def pico(p):
    mango(p, -.13, .68, .0165)
    caja(p, (0, .66, 0), (.05, .065, .075), "hierro", bisel=.012)
    for s in (-1, 1):
        palo(p, [(0, .66, s * .03), (0, .672, s * .11), (0, .655, s * .19), (0, .618, s * .26)],
             [.027, .021, .014, .002], "hierro", 8)


@pieza()
def monedas(p):
    for i in range(3):
        c = (p.rng.uniform(-.006, .006), .05 + i * .0095, p.rng.uniform(-.006, .006))
        torno(p, [(.024, -.004), (.028, -.0025), (.028, .0025), (.024, .004), (.021, .0028), (.009, .0028), (.007, .0045)],
              "bronce", c=c, seg=14, jit=.0004)


@pieza()
def lanza(p):
    mango(p, -.7, 1.2, .016)
    torno(p, [(.02, 1.17), (.024, 1.19), (.018, 1.23), (.014, 1.245)], "hierro", seg=12)
    placa(p, [(0, 1.235), (.022, 1.27), (.036, 1.31), (.02, 1.36), (0, 1.42), (-.02, 1.36), (-.036, 1.31), (-.022, 1.27)],
          0, .014, "hierro", bisel=.0055)
    torno(p, [(.02, -.74), (.017, -.69)], "hierro", seg=10)
    for i in range(6):
        a = TAU * i / 6
        vara(p, (math.cos(a) * .018, 1.16, math.sin(a) * .018), (math.cos(a) * .045, 1.06, math.sin(a) * .045),
             .005, .001, "tela", seg=4, n=3)


@pieza()
def cana(p):
    palo(p, [(0, -.1, 0), (0, .15, 0), (0, .6, -.008), (0, 1.1, -.03), (0, 1.45, -.07), (0, 1.6, -.11)],
         [.015, .014, .01, .0075, .005, .0035], "madera_viga", 8)
    for i in range(6):
        aro(p, (0, -.06 + i * .03, 0), .0155, .0035, "cuero", n=10, seg=4)
    for y, z in ((.6, -.008), (1.1, -.03), (1.45, -.07)):
        aro(p, (0, y, z - .012), .011, .0022, "hierro", plano="xz", n=8, seg=4)
    torno(p, [(.02, -.012), (.03, -.008), (.03, .008), (.02, .012)], "bronce", c=(0, .1, -.035), seg=12, rot=R(PI / 2, "Y"))
    palo(p, [(0, 1.6, -.11), (0, 1.585, -.35), (0, 1.54, -.65), (0, 1.45, -.9)], .0018, "hueso", 3)
    torno(p, [(.003, -.02), (.016, -.006), (.011, .014), (.002, .022)], "tela", c=(0, 1.43, -.9), seg=10)


# ------------------------------------------------------------------ maniquí
@pieza()
def maniqui_poste(p):  # 1 m de alto: el juego lo estira hasta la cabeza
    torno(p, [(.05, 0), (.046, .06), (.04, .3), (.044, .34), (.038, .5), (.035, .8), (.042, .84), (.035, .9),
              (.034, 1.0)], "madera_viga", seg=18, jit=.0015)


@pieza("chico", suelo=0.0)
def maniqui_base(p):
    torno(p, [(.3, 0), (.3, .022), (.27, .038), (.22, .045), (.1, .05), (.075, .09), (.05, .105)], "madera_viga", seg=20)
    for i in range(3):
        a = TAU * i / 3 + .4
        bola(p, (math.cos(a) * .24, .015, math.sin(a) * .24), .045, "madera_viga", escala=(1.2, .6, 1), sub=1)


@pieza()
def maniqui_cabeza(p):  # centrada en el origen
    torno(p, [(.03, -.12), (.034, -.095), (.06, -.078), (.078, -.035), (.088, .02), (.083, .065), (.062, .1),
              (.03, .116), (.006, .1175)], "madera_viga", seg=18, jit=.0012)
    aro(p, (0, -.092, 0), .037, .007, "bronce", n=14, seg=5)


# ------------------------------------------------------------------ puntos de misión
@pieza("chico", suelo=0.0, musgo=0.5)
def mastil(p):
    torno(p, [(.42, 0), (.4, .16), (.33, .2), (.31, .33), (.2, .35), (.12, .4)], "piedra_tallada", seg=10, jit=.008)
    torno(p, [(.095, .35), (.085, .8), (.1, .84), (.075, .9), (.065, 2.6), (.08, 2.65), (.06, 2.72), (.05, 4.1)],
          "hierro", seg=12)
    torno(p, [(.04, 4.07), (.11, 4.1), (.16, 4.2), (.13, 4.31), (.05, 4.37), (.012, 4.55)], "bronce", seg=16)
    vara(p, (-.5, 3.7, 0), (.5, 3.7, 0), .022, .022, "hierro", n=3)
    for x in (-.48, .48):
        p.cadena(G(x, 3.7, 0), G(x * .2, 4.1, 0), eslabon=.09, grosor=.01)


@pieza("grande", suelo=0.0, musgo=0.3)
def campana(p):
    for x in (-.75, .75):
        vara(p, (x * 1.06, 0, 0), (x, 2.5, 0), .1, .078, "madera_viga", seg=10, n=6)
        vara(p, (x, 1.95, 0), (x * .55, 2.43, 0), .045, .045, "madera_viga", seg=7, n=3)
        caja(p, (x * 1.06, .05, 0), (.26, .11, .5), "piedra_tallada", bisel=.025)
    vara(p, (-.98, 2.45, 0), (.98, 2.46, 0), .085, .08, "madera_viga", seg=10, n=6)
    torno(p, [(.345, 1.775), (.355, 1.8), (.3, 1.85), (.235, 1.96), (.2, 2.12), (.175, 2.24), (.12, 2.31), (.05, 2.33)],
          "bronce", seg=24, jit=.002, tapas=False)
    torno(p, [(.31, 1.79), (.2, 1.92), (.16, 2.14), (.1, 2.27)], "bronce", seg=24, jit=.002, tapas=False)
    for y, r in ((1.83, .325), (2.12, .206)):
        aro(p, (0, y, 0), r, .012, "bronce", n=24, seg=4)
    vara(p, (0, 2.3, 0), (0, 1.8, 0), .014, .014, "hierro", n=3)
    bola(p, (0, 1.77, 0), .06, "hierro")
    aro(p, (0, 2.37, 0), .065, .02, "hierro", plano="xy", n=12)
    p.cadena(G(0, 1.72, 0), G(.55, 1.05, .08), eslabon=.085, grosor=.009, comba=.12)


@pieza("grande", suelo=0.0, musgo=0.3)
def malacate(p):
    for x in (-.7, .7):
        for z in (-.24, .24):
            vara(p, (x, 0, z), (x, 1.5, z * .2), .085, .07, "madera_viga", seg=8, n=4)
        caja(p, (x, .07, 0), (.2, .14, .66), "madera_viga", bisel=.025)
        torno(p, [(.13, -.06), (.15, -.04), (.15, .04), (.13, .06)], "hierro", c=(x, 1.42, 0), seg=14, rot=R(PI / 2, "Y"))
    torno(p, [(.19, -.62), (.3, -.56), (.3, -.5), (.25, -.45), (.25, .45), (.3, .5), (.3, .56), (.19, .62)], "hierro",
          c=(0, 1.35, 0), seg=20, rot=R(PI / 2, "Y"))
    for i in range(12):  # la soga enrollada
        aro(p, (-.4 + i * .07, 1.35, 0), .275, .03, "cuero", plano="yz", n=18, seg=5)
    vara(p, (-.8, 1.35, 0), (-.95, 1.35, 0), .045, .045, "hierro", n=2)
    vara(p, (-.93, 1.35, 0), (-.93, 1.02, .08), .03, .03, "hierro", n=3)
    vara(p, (-.93, 1.02, .08), (-1.13, 1.02, .08), .025, .025, "madera_viga", n=2)


@pieza(suelo=0.0, musgo=0.6)
def losa_redonda(p):
    torno(p, [(.55, 0), (.545, .035), (.5, .06), (.38, .062), (.36, .048), (.3, .05), (.28, .062), (.02, .06)],
          "piedra_tallada", seg=24, jit=.006)


@pieza(suelo=0.8)
def detonador(p):  # va sobre la caja (tapa en y = 0.7)
    caja(p, (0, .77, 0), (.26, .14, .2), "madera_viga", bisel=.022)
    for x in (-.1, .1):
        caja(p, (x, .77, 0), (.022, .155, .215), "hierro", bisel=.004)
    vara(p, (0, .82, 0), (0, 1.4, 0), .03, .028, "hierro", n=3)
    vara(p, (-.3, 1.4, 0), (.3, 1.4, 0), .03, .03, "madera_viga", seg=10, n=5)
    torno(p, [(.06, .83), (.045, .87), (.032, .88)], "bronce", seg=12)
    for x in (-.07, .07):
        torno(p, [(.02, .84), (.022, .88), (.012, .9)], "bronce", c=(x, 0, .05), seg=8)
        palo(p, [(x, .88, .05), (x * 3, .7, .14), (x * 4.5, .1, .22), (x * 8, .015, .4)], .008, "cuero", 4)


@pieza("chico", suelo=0.0, musgo=0.5)
def lente(p):
    torno(p, [(.47, 0), (.45, .12), (.38, .18), (.36, .34), (.28, .4), (.1, .42)], "piedra_tallada", seg=10, jit=.008)
    torno(p, [(.09, .4), (.07, .5), (.05, .9), (.085, .95), (.05, 1.0), (.045, 1.35), (.07, 1.42), (.05, 1.5)],
          "bronce", seg=14)
    for s in (-1, 1):  # horquilla
        palo(p, [(0, 1.45, 0), (s * .3, 1.55, 0), (s * .56, 1.75, 0), (s * .58, 1.95, 0)], [.045, .036, .03, .028],
             "bronce", 8)
        bola(p, (s * .58, 1.95, 0), .045, "hierro", sub=1)
    torno(p, [(.01, -.075), (.2, -.062), (.36, -.035), (.46, 0), (.36, .035), (.2, .062), (.01, .075)], "vidrio_luz",
          c=(0, 1.95, 0), seg=24, rot=R(PI / 2, "X"), jit=0.0)
    aro(p, (0, 1.95, 0), .5, .045, "bronce", plano="xy", n=28, seg=8)
    for i in range(8):
        a = TAU * i / 8
        bola(p, (math.cos(a) * .5, 1.95 + math.sin(a) * .5, .045), .025, "hierro", sub=1)


@pieza("chico", suelo=0.0, musgo=0.4)
def telescopio(p):
    torno(p, [(.7, 0), (.68, .14), (.6, .18), (.58, .52), (.66, .58), (.64, .68), (.5, .7)], "piedra_tallada", seg=10,
          jit=.01)
    torno(p, [(.17, .68), (.12, .76), (.1, 1.55), (.16, 1.62), (.12, 1.72)], "bronce", seg=14)
    M = R(.95, "X")  # el tubo apunta arriba y al frente (-Z)
    torno(p, [(.14, -1.3), (.18, -1.27), (.18, -1.0), (.19, -.95), (.2, .1), (.23, .15), (.23, .25), (.21, .3),
              (.24, .95), (.3, 1.05), (.31, 1.3), (.27, 1.32), (.24, 1.2)], "bronce", c=(0, 2.0, -.3), seg=20, rot=M)
    torno(p, [(.05, -1.5), (.07, -1.46), (.07, -1.3), (.1, -1.28)], "hierro", c=(0, 2.0, -.3), seg=12, rot=M)
    for s in (-1, 1):
        palo(p, [(s * .1, 1.6, 0), (s * .24, 1.75, -.05), (s * .23, 1.95, -.27)], .035, "hierro", 8)
        torno(p, [(.07, -.03), (.08, 0), (.07, .03)], "hierro", c=(s * .25, 1.95, -.27), seg=12, rot=R(PI / 2, "Y"))


def pisada(p, c, giro, k=1.0, mat="corteza_muerta", alto=.02):
    """Huella de fiera: talón, cuatro dedos y sus uñas, apoyada en el suelo."""
    M = T(*G(*c)) @ R(giro, "Z")

    def lomo(x, z, rx, rz, h, n=7):
        p.prisma([(x + math.cos(a) * rx * p.rng.uniform(.85, 1.15), -z + math.sin(a) * rz * p.rng.uniform(.85, 1.15))
                  for a in (TAU * i / n for i in range(n))], 0, h, bisel=h * .45 if n > 4 else 0, mat=mat, M=M, eje="z")

    lomo(0, .04 * k, .075 * k, .062 * k, alto)
    for i, x in enumerate((-.075, -.028, .028, .075)):
        z = -(.06 if i in (1, 2) else .03) * k
        lomo(x * k, z, .024 * k, .034 * k, alto * .85, 5)
        lomo(x * 1.12 * k, z - .052 * k, .006 * k, .018 * k, alto * .6, 3)


@pieza()
def rastro_fiera(p):
    for i in range(4):
        pisada(p, (-.16 + (i % 2) * .32, .012, -.5 + i * .34), p.rng.uniform(-.15, .15), k=1.15)


@pieza("efecto")
def huella_bestia(p):
    pisada(p, (0, -.01, 0), 0, k=1.25)


@pieza("efecto")
def sangre(p):
    def mancha(x, z, r, h, n=13):
        poli = []
        for i in range(n):
            a = TAU * i / n
            rr = r * (p.rng.uniform(.55, 1.0) if i % 3 else p.rng.uniform(1.0, 1.45))
            poli.append((x + math.cos(a) * rr, z + math.sin(a) * rr * .75))
        p.prisma(poli, -.012, h, bisel=.004, mat="tela", eje="z")

    mancha(0, 0, .15, .006)
    for x, z, r in ((.19, .08, .045), (-.17, -.1, .03), (.1, -.14, .022), (-.2, .07, .018), (.23, -.05, .012)):
        mancha(x, z, r, .005, 6)


@pieza()
def pluma_grande(p):  # la del grifo: parada, el cañón abajo
    base = Vector((-.1, .14, .02))
    punta = Vector((.14, .97, -.1))
    eje = [base.lerp(punta, t) + Vector((math.sin(t * PI) * -.05, 0, 0)) for t in (0, .2, .4, .6, .8, 1)]
    palo(p, [tuple(v) for v in eje], [.014, .012, .01, .007, .005, .002], "hueso", 6)
    n = 13
    for s in (-1, 1):
        for i in range(n):
            t = .18 + .74 * i / n
            c = base.lerp(punta, t) + Vector((math.sin(t * PI) * -.05, 0, 0))
            w = .1 * math.sin(PI * (i + 1.5) / (n + 2.5)) * p.rng.uniform(.85, 1.1)
            lado = Vector((.96, -.28, 0)) * s
            alto = Vector((.28, .96, -.14))
            q = [c, c + lado * w * .65 + alto * .045, c + lado * w + alto * .115, c + lado * w * .5 + alto * .1,
                 c + alto * .05]
            placa(p, [(v.x, v.y) for v in q], c.z, .004, "bronce" if i > n - 5 else "paja", bisel=.001)


@pieza(suelo=0.0, musgo=0.4)
def corral_poste(p):
    vara(p, (0, 0, 0), (.012, 1.12, 0), .072, .058, "madera_tabla", seg=9, n=5)
    torno(p, [(.066, 1.08), (.05, 1.15), (.008, 1.17)], "madera_viga", c=(.012, 0, 0), seg=9)
    for y in (.45, .85):
        aro(p, (.005, y, 0), .072, .011, "cuero", n=12, seg=4)


def tablon(p, largo, alto, fondo, roto):
    n = 10
    arriba = [(-largo / 2 + largo * i / n, alto / 2 + p.rng.uniform(-.012, .008)) for i in range(n + 1)]
    abajo = [(x, -alto / 2 + p.rng.uniform(-.008, .012)) for x, _ in reversed(arriba)]
    if roto:  # la punta astillada
        abajo = [(largo / 2 - .09, -alto * .1), (largo / 2 - .03, -alto * .25)] + abajo[1:]
    placa(p, arriba + abajo, 0, fondo, "madera_tabla", bisel=.012)
    for x in (-largo * .42, largo * .4):
        for y in (-alto * .18, alto * .2):
            torno(p, [(.014, 0), (.008, .012)], "hierro", c=(x, y, fondo / 2), seg=7, rot=R(PI / 2, "X"))
    for i in range(3):
        x = p.rng.uniform(-largo * .3, largo * .3)
        aro(p, (x, p.rng.uniform(-.02, .02), fondo / 2), .02, .004, "madera_viga", plano="xy", n=9, seg=3)


@pieza()
def corral_tabla(p):
    tablon(p, 2.0, .13, .05, False)


@pieza()
def corral_caida(p):
    tablon(p, 1.7, .12, .05, True)


@pieza()
def huevo(p):
    torno(p, [(.02, -.27), (.13, -.245), (.215, -.17), (.245, -.05), (.23, .07), (.185, .18), (.11, .26), (.02, .29)],
          "marmol", seg=20, jit=.0015)


@pieza("grande", suelo=0.0, musgo=0.6)
def jaula_circular(p):
    for i in range(14):
        a = TAU * i / 14
        c = (math.cos(a) * 1.9, math.sin(a) * 1.9)
        palo(p, [(c[0], 0, c[1]), (c[0] * 1.004, .7, c[1] * 1.004), (c[0] * .997, 1.5, c[1] * .997), (c[0], 2.1, c[1]),
                 (c[0] * .97, 2.32, c[1] * .97)], [.035, .03, .03, .032, .003], "hierro", 7)
    for y in (.08, 1.15, 2.1):
        aro(p, (0, y, 0), 1.9, .05 if y != 1.15 else .028, "hierro", n=42, seg=6)


@pieza("efecto")
def cristal_fractura(p):  # 1 m de alto, centrado
    def aguja(x, z, h, r, y0):
        torno(p, [(.004, y0), (r, y0 + h * .2), (r * .82, y0 + h * .68), (.004, y0 + h)], "obsidiana",
              c=(x, 0, z), seg=5, jit=r * .12)

    aguja(0, 0, 1.0, .06, -.5)
    aguja(.045, .02, .55, .032, -.34)
    aguja(-.04, -.025, .42, .027, -.1)
    aguja(.02, -.04, .3, .02, .08)


# ------------------------------------------------------------------ comercios
def pan_base(p, sx, sy, sz, cortes, giro):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=3, radius=.5)
    for v in bm.verts:
        x, y, z = v.co
        k = 1.0
        for c in cortes:  # los tajos de arriba
            d = abs((y - c) + x * giro)
            if z > .1 and d < .09:
                k = min(k, .9 + d)
        z = max(z * k, -.22 + z * .12)  # base plana
        v.co = Vector((x * sx, y * sz, (z + .27) * sy * 1.25))
        v.co *= 1 + p.rng.uniform(-.015, .015)
    p.add(bm, "cuero", rot_uv=False)


@pieza("chico", suelo=0.0, nombre="pan_0")
def pan0(p):
    pan_base(p, .3, .16, .24, (-.15, .02, .19), .35)


@pieza("chico", suelo=0.0, nombre="pan_1")
def pan1(p):
    pan_base(p, .15, .12, .42, (-.27, -.09, .09, .27), .6)


@pieza("chico", suelo=0.0, nombre="pan_2")
def pan2(p):
    pan_base(p, .22, .14, .22, (0.0,), 1.0)


@pieza("grande", suelo=0.0)
def diana(p):
    for s in (-.35, .35):
        vara(p, (s * 1.2, 0, .2), (s * .7, 1.65, .12), .045, .035, "madera_viga", n=5)
    vara(p, (0, 1.4, .14), (0, 0, .75), .032, .038, "madera_viga", n=4)
    vara(p, (-.36, .75, .16), (.36, .76, .16), .025, .025, "madera_viga", n=3)
    for i in range(5):  # paja trenzada en aros
        aro(p, (0, 1.15, .05), .5 - i * .092, .056, "paja", plano="xy", n=30, seg=6)
    bola(p, (0, 1.15, .05), .06, "paja", escala=(1, 1, .9))
    for i, r in enumerate((.36, .18, .02)):
        aro(p, (0, 1.15, -.008), max(r, .028), .013 if i else .016, "tela", plano="xy", n=24, seg=5)
    for x, y in ((.03, 1.17), (.24, 1.3), (-.3, .95)):
        vara(p, (x, y, -.02), (x + .02, y + .03, -.6), .008, .008, "madera_tabla", seg=5, n=3)
        for a in range(3):
            d = (math.cos(TAU * a / 3) * .04, math.sin(TAU * a / 3) * .04)
            vara(p, (x + .017, y + .025, -.5), (x + .02 + d[0], y + .03 + d[1], -.6), .006, .001, "tela", seg=3, n=2)


@pieza("chico", suelo=0.0)
def globo(p):
    torno(p, [(.27, 0), (.24, .04), (.09, .09), (.055, .25), (.085, .3), (.045, .36), (.06, .55)], "madera_viga", seg=14)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=3, radius=.29)
    for v in bm.verts:
        v.co *= 1 + max(0.0, kit.noise.noise(v.co * 7.0)) * .09  # los continentes en relieve
    p.add(bm, "cuero", M=T(*G(0, .95, 0)), rot_uv=False)
    aro(p, (0, .95, 0), .345, .016, "bronce", plano="xy", n=28, seg=6)
    aro(p, (0, .95, 0), .325, .007, "bronce", plano="xz", n=28, seg=4)
    vara(p, (0, .55, 0), (0, .61, 0), .02, .02, "bronce", n=2)
    for y in (.625, 1.275):
        bola(p, (0, y, 0), .025, "bronce", sub=1)


# ------------------------------------------------------------------ carpa del circo (radio 1, alto 1, un gajo)
def lona(p, puntos, nu, nv, pliegue):
    """Paño curvo: puntos(u, v) -> (angulo, radio, alto) en Godot, con caída entre costuras."""
    bm = bmesh.new()
    g = []
    for j in range(nv + 1):
        v = j / nv
        fila = []
        for i in range(nu + 1):
            u = i / nu
            a, r, y = puntos(u, v)
            caida = math.sin(u * PI) * math.sin(v * PI * .92 + .08) * pliegue
            r += caida * .35 + math.sin(u * PI * 5) * caida * .12
            y -= caida * .5
            fila.append(bm.verts.new(G(math.cos(a) * r, y, math.sin(a) * r)))
        g.append(fila)
    for j in range(nv):
        for i in range(nu):
            bm.faces.new((g[j][i], g[j][i + 1], g[j + 1][i + 1], g[j + 1][i]))
    p.add(bm, "tela", rot_uv=False)


@pieza("efecto")
def carpa_techo(p):
    w = TAU / 16
    lona(p, lambda u, v: (u * w, 1.08 + (.008 - 1.08) * v, .4 + .6 * v ** 1.35), 8, 10, .05)
    lona(p, lambda u, v: (u * w, 1.085 - .012 * v, .405 - .07 * v * (1 if int(u * 4 + .5) % 2 == 0 else .45)), 8, 2, .0)


@pieza("efecto")
def carpa_pared(p):
    w = TAU / 16
    lona(p, lambda u, v: (u * w, 1.0, -.06 + .48 * v), 9, 8, -.045)


# ------------------------------------------------------------------ cripta (mismo nombre que el sustituto)
@pieza("efecto", carpeta=CRIPTA)
def fuego(p):
    def lengua(x, z, r, h, y0, mat, giro):
        pts, rs = [], []
        for i in range(8):
            t = i / 7
            pts.append((x + math.sin(t * 4 + giro) * r * .55 * t, y0 + h * t, z + math.cos(t * 3 + giro) * r * .45 * t))
            rs.append(max(.002, r * math.sin(PI * (.18 + .82 * t)) * (1 - .25 * t)))
        palo(p, pts, rs, mat, 7)

    lengua(0, 0, .095, .46, -.06, "emisivo_fuego", 0)
    lengua(.055, .03, .055, .3, -.02, "brasa", 2.1)
    lengua(-.05, .025, .045, .24, -.02, "emisivo_fuego", 4.0)
    lengua(.005, -.055, .04, .2, -.02, "emisivo_fuego", 1.2)


@pieza("chico", carpeta=CRIPTA)
def tarima(p):  # 1 x 1 x 1 sobre la base: la sala la estira a su medida
    for fila in range(3):
        y = fila / 3
        x = -.5
        cortes = [(-.5, -.14), (-.14, .22), (.22, .5)] if fila % 2 else [(-.5, -.2), (-.2, .16), (.16, .5)]
        for x, x1 in cortes:
            caja(p, ((x + x1) / 2, y + .15, 0), (x1 - x - .006, .29, .99), "piedra_tallada", bisel=.012, desorden=.003,
                 astillas=.8)
    caja(p, (0, .95, 0), (1.0, .1, 1.0), "losa", bisel=.016, desorden=0.0, astillas=0.0)
    p.col_caja((0, 0, .5), (1, 1, 1))


@pieza("chico", carpeta=CRIPTA)
def gradas(p):
    for i in range(4):
        h = .25 * (i + 1)
        z = .5 - .25 * (i + .5)
        caja(p, (0, (h - .06) / 2, z), (.99, h - .06, .25), "piedra_tallada", bisel=.012, desorden=.003, astillas=.5)
        for x, x1 in ((-.5, -.17 + .05 * i), (-.17 + .05 * i, .2 - .03 * i), (.2 - .03 * i, .5)):
            caja(p, ((x + x1) / 2, h - .032, z + .006), (x1 - x - .006, .064, .268), "losa", bisel=.012, desorden=.003,
                 astillas=.8)
    for pts in ([(x, -z, y) for x in (-.5, .5) for y, z in ((0, .75), (0, -.5), (1, -.5), (1, -.25))],):
        p.col_convexa(pts)


# ------------------------------------------------------------------ plantillas que el juego estira (region_kit)
def _plantilla(p, bm):
    p.add(bm, "piedra_tallada", rot_uv=False, desgaste=0.0)


@pieza("plantilla")
def plantilla_bloque(p):
    """Cubo de lado 1 con canto de 0,15: region_kit lo corta en nueve partes, así el canto no se estira."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.bevel(bm, geom=bm.edges[:], affect="EDGES", segments=1, profile=.5, offset=.15)
    _plantilla(p, bm)


def _fuste(p, lados):
    bm = bmesh.new()
    aros = []
    for r, z in ((.86, 0), (1.0, .15), (1.0, .85), (.86, 1.0)):
        aros.append([bm.verts.new((math.cos(TAU * i / lados) * r, math.sin(TAU * i / lados) * r, z)) for i in range(lados)])
    for a, b in zip(aros, aros[1:]):
        for i in range(lados):
            bm.faces.new((a[i], a[(i + 1) % lados], b[(i + 1) % lados], b[i]))
    bm.faces.new(aros[0][::-1])
    bm.faces.new(aros[-1])
    _plantilla(p, bm)


@pieza("plantilla")
def plantilla_gablete(p):
    """Techo a dos aguas de 1x1x1, cumbrera en X."""
    p.prisma([(-.5, 0), (.5, 0), (0, 1)], -.5, .5, bisel=.012, mat="piedra_tallada", eje="x", desgaste=0.0)


@pieza("plantilla")
def plantilla_fuste_8(p):
    _fuste(p, 8)


@pieza("plantilla")
def plantilla_fuste_14(p):
    _fuste(p, 14)


def _penasco(p, semilla):
    rng = random.Random(semilla)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    for v in bm.verts:
        n = kit.noise.noise(v.co * 1.6 + Vector((semilla * 7.3, 0, 0)))
        v.co *= 1 + n * .42 + rng.uniform(-.09, .09)
    for _ in range(4):  # caras partidas
        n = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-.6, 1))).normalized()
        d = rng.uniform(.72, .86)
        for v in bm.verts:
            sobra = v.co.dot(n) - d
            if sobra > 0:
                v.co -= n * sobra
    _plantilla(p, bm)


for _i in range(3):
    pieza("plantilla", nombre=f"plantilla_penasco_{_i}")(lambda p, s=_i: _penasco(p, s + 1))


# ------------------------------------------------------------------ fauna chica
# UV.x = cuán lejos del cuerpo (alas, shader ave) · UV.y = 0 · UV2.x = cuánto mueve el shader (bicho) ·
# UV2.y (en Godot) = parte/8: 0 cuerpo, 1 mano, 2 pata, 3 oreja, 4 cola, 5 cabeza, 6 papada.
FAUNA_PIEZAS = {}


def animal(fn):
    FAUNA_PIEZAS[fn.__name__] = fn
    return fn


class Bicho:
    def __init__(self, nombre):
        self.nombre = nombre
        self.v, self.f, self.col, self.uv, self.uv2 = [], [], [], [], []

    def add(self, pz, color, parte=0, peso=0.0, ala=0.0):
        """color: hex o función(p godot)->hex; peso y ala: número o función(p godot)."""
        base = len(self.v)
        self.v.extend(pz.v)
        for f in pz.f:
            self.f.append([base + i for i in f])
            for i in f:
                q = pz.v[i]
                g = Vector((q.x, q.z, -q.y))
                hexa = color(g) if callable(color) else color
                sombra = .78 + .22 * max(0.0, min(1.0, g.y * 6))  # oscuro abajo
                jit = 1 + kit.noise.noise(q * 41) * .16
                self.col.extend([c * sombra * jit for c in kit.lin(hexa)] + [1.0])
                self.uv.extend((ala(g) if callable(ala) else ala, 1.0))
                self.uv2.extend((peso(g) if callable(peso) else peso, 1.0 - parte / 8.0))

    def blob(self, formas, color, tris, voxel, k=.012, **kw):
        """formas: ('e', centro, radios) o ('c', a, b, ra, rb) en ejes Godot."""
        fs, mn, mx = [], [9e9] * 3, [-9e9] * 3
        for f in formas:
            if f[0] == "e":
                c, r = G(*f[1]), (f[2][0], f[2][2], f[2][1])
                fs.append(kit.sd_elipsoide(c, r))
                pts = [(c, max(r))]
            else:
                a, b = G(*f[1]), G(*f[2])
                fs.append(kit.sd_capsula(a, b, f[3], f[4]))
                pts = [(a, f[3]), (b, f[4])]
            for c, r in pts:
                for i in range(3):
                    mn[i], mx[i] = min(mn[i], c[i] - r - .01), max(mx[i], c[i] + r + .01)
        pz = Pieza(self.nombre)
        pz.sdf(kit.sd_union(*fs, k=k) if len(fs) > 1 else fs[0], mn, mx, voxel, tris)
        self.add(pz, color, **kw)

    def tubo(self, pts, radios, color, seg=5, **kw):
        pz = Pieza(self.nombre)
        palo(pz, pts, radios, "piedra_tallada", seg)
        self.add(pz, color, **kw)

    def lamina(self, pts, color, doble=False, **kw):
        """Cara plana: pts en Godot. El shader ave ya dibuja los dos lados; `doble` es para el resto."""
        pz = Pieza(self.nombre)
        vs = [Vector(G(*q)) for q in pts]
        n = len(vs)
        pz.v, pz.f = vs, [list(range(n))]
        if doble:
            atras = (vs[1] - vs[0]).cross(vs[-1] - vs[0]).normalized() * .0006
            pz.v = vs + [v - atras for v in vs]
            pz.f.append(list(range(2 * n - 1, n - 1, -1)))
        self.add(pz, color, **kw)

    def tris(self):
        return sum(len(f) - 2 for f in self.f)

    def exportar(self):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        me = bpy.data.meshes.new(self.nombre)
        me.from_pydata([tuple(v) for v in self.v], [], self.f)
        me.materials.append(kit.material("bicho"))
        me.polygons.foreach_set("use_smooth", [True] * len(self.f))
        for nombre, datos in (("UVMap", self.uv), ("UV2", self.uv2)):
            me.uv_layers.new(name=nombre).data.foreach_set("uv", datos)
        atr = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        atr.data.foreach_set("color", self.col)
        me.color_attributes.active_color = atr
        me.set_sharp_from_angle(angle=math.radians(62))
        ob = bpy.data.objects.new(self.nombre, me)
        bpy.context.scene.collection.objects.link(ob)
        os.makedirs(FAUNA, exist_ok=True)  # sin caras_afuera: duplicaría las alas, que ya se ven de los dos lados
        bpy.ops.export_scene.gltf(filepath=os.path.join(FAUNA, self.nombre + ".glb"), export_format="GLB",
                                  export_materials="EXPORT", export_vertex_color="ACTIVE", export_animations=False)


def rampa(eje, desde, hasta, amp):
    """Peso 0 en la articulación y amp en la punta."""
    return lambda g: amp * max(0.0, min(1.0, (g[eje] - desde) / (hasta - desde)))


def ojos(b, y, z, x, r, color="14100c", **kw):
    for s in (-1, 1):
        b.blob([("e", (s * x, y, z), (r, r, r))], color, 20, r / 2.2, **kw)


@animal
def liebre(b):
    pelo = lambda g: "cdbfa6" if g.y < .11 and g.z < .12 else "8a6a48"
    b.blob([("e", (0, .155, .04), (.1, .115, .15)), ("e", (0, .175, .12), (.105, .125, .1)),
            ("c", (0, .18, -.05), (0, .27, -.14), .07, .055)], pelo, 420, .011, k=.04)
    cab = dict(parte=5, peso=rampa(1, .2, .34, .022))
    b.blob([("e", (0, .3, -.17), (.062, .066, .078)), ("e", (0, .275, -.23), (.035, .032, .04))], pelo, 260, .008, **cab)
    ojos(b, .315, -.195, .052, .014, **cab)
    b.blob([("e", (0, .283, -.268), (.012, .01, .01))], "3a2418", 20, .004, **cab)
    for s in (-1, 1):
        oreja = dict(parte=3, peso=rampa(1, .34, .55, .08))
        b.blob([("c", (s * .028, .34, -.15), (s * .055, .46, -.11), .018, .028),
                ("c", (s * .055, .46, -.11), (s * .062, .545, -.085), .028, .006)],
               lambda g: "241a14" if g.y > .52 else "7a5a3e", 90, .007, **oreja)
        pata = rampa(1, -.15, 0.0, 1.0)  # peso inverso: se arma abajo
        for z, parte, r, largo in ((-.08, 1, .022, .15), (.11, 2, .045, .17)):
            b.blob([("c", (s * .068, largo, z), (s * .075, .03, z - (.02 if parte == 1 else -.03)), r, .018),
                    ("c", (s * .075, .022, z + .03), (s * .078, .018, z - (.04 if parte == 1 else .09)), .02, .017)],
                   "7c5e40", 110, .008, parte=parte, peso=lambda g: .09 * max(0.0, 1 - g.y / .15))
    b.blob([("e", (0, .2, .235), (.042, .045, .04))], "e8e0d0", 60, .009, parte=4, peso=.012)


@animal
def ardilla(b):
    rojo = lambda g: "d8bc98" if g.y < .075 and g.z < .03 else "9a4a22"
    b.blob([("e", (0, .085, .02), (.048, .055, .082)), ("c", (0, .1, -.03), (0, .15, -.085), .038, .03)], rojo, 300, .006, k=.02)
    cab = dict(parte=5, peso=rampa(1, .1, .2, .014))
    b.blob([("e", (0, .175, -.102), (.035, .036, .044)), ("e", (0, .162, -.14), (.018, .017, .022))], rojo, 200, .005, **cab)
    ojos(b, .185, -.115, .03, .008, **cab)
    b.blob([("e", (0, .166, -.163), (.007, .006, .006))], "2a1810", 20, .0025, **cab)
    for s in (-1, 1):
        b.blob([("c", (s * .022, .2, -.088), (s * .03, .245, -.08), .012, .002)], "7a3818", 40, .0035, parte=3,
               peso=rampa(1, .2, .25, .02))
        for z, parte, y in ((-.055, 1, .085), (.055, 2, .07)):
            b.blob([("c", (s * .034, y, z), (s * .042, .014, z - .012), .019 if parte == 2 else .012, .009),
                    ("c", (s * .042, .011, z), (s * .044, .01, z - .04), .01, .008)], "8a4220", 70, .0045,
                   parte=parte, peso=lambda g: .045 * max(0.0, 1 - g.y / .08))
    cola = [(0, .08, .095), (0, .09, .15), (0, .15, .185), (0, .235, .17), (0, .295, .115), (0, .3, .06)]
    radios = (.018, .042, .056, .055, .038, .008)
    b.blob([("c", cola[i], cola[i + 1], radios[i], radios[i + 1]) for i in range(5)],
           lambda g: "c06a36" if g.y > .2 else "8c4420", 340, .007, parte=4, peso=rampa(1, .08, .3, .07))


@animal
def sapo(b):
    def piel(g):
        if g.y < .032:
            return "a89c5c"
        return "2e4420" if kit.noise.noise(Vector(g) * 55) > .18 else "4a6630"

    b.blob([("e", (0, .052, .012), (.072, .045, .09)), ("e", (0, .058, -.06), (.058, .036, .05))], piel, 440, .0065, k=.02)
    b.blob([("e", (0, .038, -.082), (.042, .022, .03))], "b0a460", 90, .005, parte=6, peso=1.0)
    for s in (-1, 1):
        b.blob([("e", (s * .033, .093, -.064), (.022, .02, .022))], piel, 70, .0045)
        b.blob([("e", (s * .042, .099, -.076), (.012, .012, .012))], "c8b040", 40, .003)
        b.blob([("e", (s * .047, .1, -.0855), (.005, .007, .004))], "0c0a06", 20, .002)
        for z, parte in ((-.055, 1), (.055, 2)):
            if parte == 1:
                pts = [(s * .055, .045, z), (s * .085, .026, z - .006), (s * .075, .008, z - .038)]
            else:
                pts = [(s * .05, .045, z), (s * .11, .05, z - .045), (s * .095, .014, z + .035), (s * .13, .008, z - .02)]
            b.tubo(pts, [.022, .016, .011, .009][:len(pts)], "3c5626", seg=6, parte=parte, peso=.04)
            fin = pts[-1]
            for i in (-1, 0, 1):
                b.tubo([fin, (fin[0] + s * (.012 + i * .012), .004, fin[2] - .03 + abs(i) * .012)], [.006, .002],
                       "6a7a38", seg=4, parte=parte, peso=.04)


@animal
def pato(b):
    pardo = lambda g: "8a7460" if kit.noise.noise(Vector(g) * 40) > .1 else "64503c"
    b.blob([("e", (0, .085, .02), (.105, .082, .16)), ("e", (0, .1, -.07), (.085, .08, .09)),
            ("c", (0, .1, .12), (0, .14, .235), .06, .012)], lambda g: "b8a890" if g.y < .06 else pardo(g), 480, .011, k=.035)
    cab = dict(parte=5, peso=rampa(1, .11, .26, .03))
    b.blob([("c", (0, .12, -.11), (0, .22, -.135), .042, .033)], lambda g: "e8e4d8" if .183 < g.y < .2 else (
        "1f5a3a" if g.y >= .2 else "5a3a2c"), 130, .007, **cab)
    b.blob([("e", (0, .25, -.152), (.05, .05, .062))], "1f5a3a", 160, .008, **cab)
    b.blob([("c", (0, .238, -.2), (0, .226, -.272), .022, .012), ("e", (0, .224, -.272), (.022, .008, .016))],
           "d89a20", 110, .005, k=.008, **cab)
    ojos(b, .263, -.183, .037, .009, **cab)
    for s in (-1, 1):
        b.blob([("e", (s * .092, .105, .035), (.026, .052, .11)), ("c", (s * .08, .11, .09), (s * .035, .135, .22), .025, .004)],
               lambda g: "3a4a8a" if .06 < g.z < .1 and g.y < .11 else "5c4a3a", 130, .008, parte=3, peso=rampa(2, -.02, .2, .03))
        for z in (0.0,):
            b.tubo([(s * .045, .05, z), (s * .052, .012, z)], [.012, .009], "d87a18", parte=2, peso=.05)
            b.lamina([(s * .052, .01, z + .012), (s * .085, .006, z - .045), (s * .055, .006, z - .06), (s * .025, .006, z - .045)],
                     "d87a18", parte=2, peso=.05, doble=True)
    b.blob([("c", (0, .15, .2), (0, .19, .235), .018, .003)], "24201c", 30, .005, parte=4, peso=.01)


# Aves: mismas medidas que la silueta vieja (envergadura 1, de z -0,2 a 0,32). UV.x marca el ala.
def alas(b, perfil_borde, color, grosor, dedos=0):
    """perfil_borde: [(x, z_frente, z_atras)] desde el hombro hasta la punta."""
    for s in (-1, 1):
        for (x0, f0, a0), (x1, f1, a1) in zip(perfil_borde, perfil_borde[1:]):
            y = lambda x: .02 + grosor * max(0.0, 1 - x / .5)
            frente = [(s * x0, y(x0), f0), (s * x1, y(x1), f1)]
            medio = [(s * x0, y(x0) + grosor * .5, (f0 + a0) / 2), (s * x1, y(x1) + grosor * .5, (f1 + a1) / 2)]
            atras = [(s * x0, y(x0) - grosor * .2, a0), (s * x1, y(x1) - grosor * .2, a1)]
            for u, v in ((frente, medio), (medio, atras)):
                b.lamina([u[0], u[1], v[1], v[0]], color, ala=lambda g: min(1.0, max(.02, abs(g.x) * 2)))
        x, f, a = perfil_borde[-1]
        for i in range(dedos):  # plumas sueltas en la punta
            t = i / max(1, dedos - 1)
            z = f + (a - f) * t
            b.lamina([(s * (x - .08), .02, z - .012), (s * (x + .05 - t * .04), .022, z + .01), (s * (x - .08), .02, z + .016)],
                     color, ala=1.0)


def cuerpo_ave(b, pluma, pico, tris=200):
    b.blob([("e", (0, .02, -.01), (.05, .052, .14)), ("c", (0, .02, .06), (0, .025, .19), .035, .012)], pluma, tris, .011)
    b.blob([("e", (0, .048, -.135), (.034, .034, .045))], pluma, 110, .0075)
    b.blob([("c", (0, .046, -.17), (0, .034, -.235), .015, .002)], pico, 40, .0045)
    ojos(b, .06, -.15, .028, .006)
    for i in (-2, -1, 0, 1, 2):
        b.lamina([(i * .008, .028, .13), (i * .03 - .016, .02 - abs(i) * .002, .31 - abs(i) * .012),
                  (i * .03 + .016, .02 - abs(i) * .002, .31 - abs(i) * .012)], pluma)


@animal
def ave(b):  # pájaros en bandada y rapaces: blanco, el color lo pone la instancia
    cuerpo_ave(b, "f4f2ee", "c8b890")
    alas(b, [(.025, -.09, .1), (.14, -.13, .09), (.26, -.12, .08), (.38, -.075, .065), (.47, -.01, .055)], "e4e2de", .02, 4)


@animal
def cuervo(b):
    cuerpo_ave(b, "f0f0f4", "8a8a90", 240)
    alas(b, [(.03, -.085, .11), (.15, -.12, .11), (.27, -.11, .1), (.37, -.085, .085), (.44, -.04, .075)], "d4d4dc", .022, 5)
    for s in (-1, 1):
        b.tubo([(s * .024, -.01, .02), (s * .03, -.075, .01)], [.008, .006], "77706a", seg=4)
        for dx in (-.016, 0, .016):
            b.tubo([(s * .03, -.075, .01), (s * .03 + dx, -.082, -.028)], [.005, .0015], "77706a", seg=3)


@animal
def murcielago(b):
    b.blob([("e", (0, .02, 0), (.045, .045, .09))], "c8b8b0", 150, .009)
    b.blob([("e", (0, .045, -.095), (.035, .032, .035))], "c8b8b0", 100, .0075)
    ojos(b, .052, -.125, .016, .006, color="d02818")
    for s in (-1, 1):
        b.blob([("c", (s * .022, .065, -.095), (s * .045, .12, -.095), .014, .002)], "a89088", 40, .004)
        # los dedos que tensan la membrana
        codo = (s * .17, .03, -.11)
        ala = lambda g: min(1.0, max(.02, abs(g.x) * 2))
        b.tubo([(s * .03, .02, -.03), codo], [.012, .007], "8a7068", ala=ala)
        for fin in ((s * .5, .02, -.02), (s * .43, .02, .1), (s * .3, .02, .14)):
            b.tubo([codo, fin], [.006, .0015], "8a7068", seg=3, ala=ala)
    pts = [(.03, -.04, .1), (.17, -.11, .12), (.3, -.075, .09), (.5, -.02, -.02), (.43, -.02, .1)]
    for s in (-1, 1):
        borde = [(s * .03, .02, -.04), (s * .17, .03, -.11), (s * .5, .02, -.02)]
        atras = [(s * .5, .02, -.02), (s * .43, .02, .1), (s * .37, .02, .065), (s * .3, .02, .14), (s * .22, .02, .08),
                 (s * .14, .02, .13), (s * .03, .015, .1)]
        eje = (s * .2, .022, .02)
        ciclo = borde + atras[1:]
        for u, v in zip(ciclo, ciclo[1:] + ciclo[:1]):
            b.lamina([eje, u, v], "a08880", ala=lambda g: min(1.0, max(.02, abs(g.x) * 2)))


@animal
def mariposa(b):
    b.blob([("c", (0, .02, -.11), (0, .02, .14), .026, .012)], "181410", 90, .01)
    b.blob([("e", (0, .025, -.13), (.028, .028, .028))], "181410", 40, .009)
    for s in (-1, 1):
        b.tubo([(s * .01, .04, -.15), (s * .09, .09, -.27)], [.006, .004], "181410", seg=3)
        b.blob([("e", (s * .092, .093, -.274), (.012, .012, .012))], "181410", 20, .006)
        for alas_pts in ([(.02, -.07), (.17, -.25), (.38, -.3), (.5, -.2), (.45, -.04), (.3, .02), (.02, .0)],
                         [(.02, .0), (.26, .03), (.37, .14), (.33, .27), (.2, .31), (.09, .2), (.02, .06)]):
            cx = sum(x for x, _ in alas_pts) / len(alas_pts)
            cz = sum(z for _, z in alas_pts) / len(alas_pts)
            anillo = [(cx + (x - cx) * .72, cz + (z - cz) * .72) for x, z in alas_pts]
            n = len(alas_pts)
            ala = lambda g: min(1.0, max(.02, abs(g.x) * 2))
            for i in range(n):
                j = (i + 1) % n
                b.lamina([(s * alas_pts[i][0], .02, alas_pts[i][1]), (s * alas_pts[j][0], .02, alas_pts[j][1]),
                          (s * anillo[j][0], .024, anillo[j][1]), (s * anillo[i][0], .024, anillo[i][1])], "3a2c24", ala=ala)
                b.lamina([(s * anillo[i][0], .024, anillo[i][1]), (s * anillo[j][0], .024, anillo[j][1]),
                          (s * cx, .026, cz)], "ffffff" if i % 3 else "e8dcc8", ala=ala)


# ------------------------------------------------------------------ clips de objetos
# Cada clip es un vacío cuya posición X es el avance (0 = cerrado/parado, 1 = abierto/caído).
# El juego lo multiplica por su ángulo o recorrido. Segundos -> valor.
CLIPS = {
    "cofre_tapa": [(0, 0), (.28, 0), (.36, -.025), (.46, .3), (.58, 1.14), (.73, .965), (.85, 1.045), (.95, .992), (31 / 30, 1)],
    "puerta": [(0, 0), (.1, .012), (.18, .008), (.42, .14), (.75, .72), (.98, 1.035), (1.1, .99), (1.2, 1)],
    "reja": [(0, 0), (.1, .06), (.2, .028), (.3, .045), (.55, .3), (.85, .78), (1.0, 1.025), (1.1, .985), (1.2, 1)],
    "palanca": [(0, 0), (.1, -.08), (.18, .3), (.27, 1.11), (.36, .96), (14 / 30, 1)],
    "arbol": [(0, 0), (.14, -.012), (.3, .02), (.55, .14), (.78, .47), (.93, 1.0), (1.02, .945), (1.11, 1.0), (1.16, .988), (1.2, 1)],
}
FPS = 30


def clips():
    kit.reset()
    esc = bpy.context.scene
    esc.render.fps = FPS
    for nombre, claves in CLIPS.items():
        o = bpy.data.objects.new("c_" + nombre, None)
        esc.collection.objects.link(o)
        o.animation_data_create()
        acc = bpy.data.actions.new(nombre)
        o.animation_data.action = acc
        for t, v in claves:
            o.location.x = v
            o.keyframe_insert("location", index=0, frame=t * FPS)
        o.animation_data.action = None
        tr = o.animation_data.nla_tracks.new()
        tr.name = nombre
        tr.strips.new(nombre, 0, acc)
    os.makedirs(DIR, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(DIR, "animaciones_objetos.glb"), export_format="GLB",
                              export_animation_mode="NLA_TRACKS", export_force_sampling=True,
                              export_optimize_animation_size=False)
    print(f"animaciones_objetos: {len(CLIPS)} clips")


# ------------------------------------------------------------------ armado y control
def main(cuales):
    total, malas, n = 0, [], 0
    for nombre, (fn, clase, carpeta, suelo, musgo) in PIEZAS.items():
        if cuales and nombre not in cuales:
            continue
        kit.reset()
        p = Pieza(nombre, 3)
        fn(p)
        obj = p.listo(suelo=suelo, musgo=musgo, ao_dist=0.5)
        kit.exportar(obj, carpeta, nombre)
        tris = p.tris()
        lo, hi = TOPES[clase]
        print(f"{nombre}: {tris} tris ({clase}), {len(p.mats)} mat")
        if not lo <= tris <= hi:
            malas.append(f"{nombre} {tris} fuera de {lo}-{hi}")
        total, n = total + tris, n + 1
    for nombre, fn in FAUNA_PIEZAS.items():
        if cuales and nombre not in cuales:
            continue
        kit.reset()
        b = Bicho(nombre)
        fn(b)
        tris = b.tris()
        b.exportar()
        print(f"{nombre}: {tris} tris (fauna)")
        if not 300 <= tris <= 1800:
            malas.append(f"{nombre} {tris} fuera de 300-1800")
        total, n = total + tris, n + 1
    if not cuales or "clips" in cuales:
        clips()
    print(f"TOTAL {n} modelos, {total} triángulos")
    for m in malas:
        print("FUERA DE TOPE:", m)


if __name__ == "__main__":
    main(sys.argv[1:])
