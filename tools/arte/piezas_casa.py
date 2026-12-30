"""Piezas de construcción de la casa del jugador → assets/models/env/aldea/pieza_*.glb

    python tools/arte/piezas_casa.py [piezas...]      exporta (todas si no se dice)

Medidas de data/piece/*.tres: origen en el centro de la base, sin colisión (la pone PlayerHouse).
Los lados que tocan otra pieza terminan justo en el borde del módulo. Frente = +Y (Godot -Z).
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import casa as C  # noqa: E402
from kit import R, T, Matrix, Pieza, Vector  # noqa: E402

PI = math.pi
I = Matrix()
W, H, G = 2.0, 3.0, .2  # módulo de pared
PARED = dict(suelo=None, ao_dist=.35, musgo=0.0)
PIEZAS = {}


def pieza(fn):
    PIEZAS["pieza_" + fn.__name__] = fn
    return fn


def recta(p, a, b, ancho, alto, **kw):
    C.tabla(p, a, b, ancho, alto, jit=.003, **kw)


def armazon(p, vano=None):
    """Pared de tablones con bastidor a la vista de los dos lados. vano = (z0, ancho, alto)."""
    n = 8
    a = (W - .2) / n
    for i in range(n):
        x = -W / 2 + .1 + a * (i + .5)
        tramos = [(.1, H - .1)]
        if vano:
            z0, va, vh = vano
            if abs(x) < va / 2:
                tramos = [(.1, z0), (z0 + vh, H - .1)]
        for u, v in tramos:
            if v - u > .1:
                p.caja((x, p.rng.uniform(-.008, .008), (u + v) / 2), (a - .008, .08, v - u), bisel=0,
                       mat="madera_tabla", uv_dir=(0, 0, 1))
    for s in (-1, 1):  # medio poste por lado: dos paredes juntas arman uno entero
        p.caja((s * (W / 2 - .055), 0, H / 2), (.11, G, H), bisel=.012, mat="madera_viga", uv_dir=(0, 0, 1),
               fijo=("-x", "+x", "-z", "+z"))
    largo = W - .22
    if not (vano and vano[0] < .1):
        p.caja((0, 0, .08), (largo, G - .02, .16), bisel=.012, mat="madera_viga", uv_dir=(1, 0, 0))
    p.caja((0, 0, H - .09), (largo, G - .02, .18), bisel=.012, mat="madera_viga", uv_dir=(1, 0, 0))


@pieza
def pared_madera():
    p = Pieza("pieza_pared_madera", 1)
    armazon(p)
    for y in (-.065, .065):
        recta(p, (-.9, y, 1.5), (.9, y, 1.5), .06, .14)
        for s in (-1, 1):
            recta(p, (s * .86, y, .18), (s * .1, y, 1.42), .05, .11)
        for x in (-.7, 0, .7):
            C.clavija(p, (x, abs(y) + .03, 1.5), M=R(PI * (y < 0)), r=.022, mat="hierro", largo=.015)
    return p, PARED


@pieza
def pared_ventana():
    p = Pieza("pieza_pared_ventana", 2)
    z0, a, h = 1.05, .9, 1.1
    armazon(p, (z0, a, h))
    for s in (-1, 1):
        recta(p, (s * (a / 2 + .05), 0, .16), (s * (a / 2 + .05), 0, H - .18), G - .02, .1)
    for z in (z0 - .05, z0 + h + .05):
        recta(p, (-a / 2, 0, z), (a / 2, 0, z), G, .1)
    for y in (-.012, .012):  # un vidrio por cara
        q = [(-a / 2, y, z0), (a / 2, y, z0), (a / 2, y, z0 + h), (-a / 2, y, z0 + h)]
        C.poliedro(p, q, [(0, 1, 2, 3) if y < 0 else (3, 2, 1, 0)], "vidrio_luz")
    p.caja((0, 0, z0 + h / 2), (.05, .07, h), bisel=0, mat="madera_viga", uv_dir=(0, 0, 1))
    for k in (.33, .67):
        p.caja((0, 0, z0 + h * k), (a, .06, .04), bisel=0, mat="madera_viga", uv_dir=(1, 0, 0))
    for y in (-.13, .13):  # repisa por los dos lados
        p.caja((0, y, z0 - .02), (a + .22, .1, .05), bisel=.01, mat="madera_tabla", uv_dir=(1, 0, 0))
    return p, PARED


@pieza
def pared_puerta():
    p = Pieza("pieza_pared_puerta", 3)
    a, h = 1.3, 2.25  # el vano libre es el que dejan los dos sólidos de PlayerHouse
    armazon(p, (0.0, a, h))
    for s in (-1, 1):
        recta(p, (s * (a / 2 + .06), 0, 0), (s * (a / 2 + .06), 0, h + .05), G, .12)
        recta(p, (s * (a / 2), 0, h - .32), (s * (a / 2 - .3), 0, h), .1, .1)
    recta(p, (-a / 2 - .12, 0, h + .08), (a / 2 + .12, 0, h + .08), G, .16)
    # hoja abierta hacia adentro (-Y): deja el paso libre
    C.hoja_puerta(p, a - .08, h - .06, T(-a / 2 + .05, -.12, .02) @ R(-PI * .54), grosor=.06)
    return p, PARED


@pieza
def pared_piedra():
    p = Pieza("pieza_pared_piedra", 4)
    p.caja((0, 0, H / 2), (W, .13, H), bisel=0, mat="ladrillo_oscuro", ao=.6)
    C.hiladas(p, W, 0, H, G, I, hilada=.38, largo=(.38, .8), doble=True, prof=.012)
    p.mats = ["piedra_rustica" if m == "piedra_tallada" else m for m in p.mats]
    return p, PARED


@pieza
def columna():
    p = Pieza("pieza_columna", 5)
    p.bloque((0, 0, .11), (.94, .94, .22), bisel=.03, astillas=.5)
    p.bloque((0, 0, .3), (.8, .8, .16), bisel=.03, astillas=0)
    p.torno([(.38, .38), (.4, .44), (.33, .52), (.31, 1.5), (.29, 2.44), (.36, 2.5), (.33, 2.56), (.42, 2.68)],
            seg=12, jit=.003)
    p.bloque((0, 0, 2.75), (.84, .84, .14), bisel=.025, astillas=0)
    p.bloque((0, 0, 2.91), (.94, .94, .18), bisel=.03, astillas=0, desorden=0)
    return p, dict(suelo=0.0, ao_dist=.45, musgo=.15)


@pieza
def escalera_madera():
    p = Pieza("pieza_escalera_madera", 6)
    n = 10
    for i in range(n):  # sube hacia +Y, como la rampa de PlayerHouse
        y, z = -1.5 + 3.0 * (i + .5) / n, 3.0 * (i + 1) / n
        p.caja((0, y, z - .03), (.96, .34 if i < n - 1 else .3, .06), bisel=.01, mat="madera_tabla", uv_dir=(1, 0, 0),
               fijo=("+z",))
    for s in (-1, 1):  # zancas
        x = s * .42
        p.prisma([(-1.5, 0), (-1.22, 0), (1.5, 2.72), (1.5, 2.94), (1.44, 2.94), (-1.5, .22)], x - .04, x + .04,
                 bisel=.008, mat="madera_viga", eje="x", uv_dir=(0, 1, 1))
    for y in (-.6, .6):
        recta(p, (-.4, y, y + 1.32), (.4, y, y + 1.32), .07, .08)
    return p, dict(suelo=0.0, ao_dist=.4, musgo=0.0)


@pieza
def estandarte():
    p = Pieza("pieza_estandarte", 7)
    for k in range(2):
        recta(p, (-.42, 0, .05), (.42, 0, .05), .13, .1, M=R(PI / 2 * k + PI / 4))
    p.torno([(.1, .08), (.075, .22), (.045, .3), (.04, 2.74)], seg=8, mat="madera_viga")
    p.torno([(.05, 2.72), (.07, 2.76), (.04, 2.8), (.055, 2.86), (.004, 2.98)], seg=8, mat="bronce", jit=0)
    recta(p, (-.44, .06, 2.6), (.44, .06, 2.6), .05, .06)
    for s in (-1, 1):
        p.torno([(.035, -.03), (.045, 0), (.035, .03)], seg=6, mat="bronce", jit=0, M=T(s * .45, .06, 2.6) @ R(PI / 2, "Y"))
    p.tela((0, .1, 2.58), .76, 1.75, pliegues=2, fondo=.035, borde="punta", nx=10, nz=10)
    # emblema: rombo de bronce cosido adelante
    p.prisma([(0, 1.62), (.15, 1.86), (0, 2.1), (-.15, 1.86)], .16, .175, bisel=.004, mat="bronce")
    return p, dict(suelo=0.0, ao_dist=.3, musgo=0.0)


def base_piso(p, mat):
    p.caja((0, 0, .025), (W, W, .05), bisel=0, mat=mat, ao=.4)


@pieza
def piso_madera():
    p = Pieza("pieza_piso_madera", 8)
    base_piso(p, "madera_viga")
    n = 7
    a = W / n
    for i in range(n):
        x = -W / 2 + a * (i + .5)
        c = p.rng.uniform(-.6, .6)
        for u, v in ((-1.0, c), (c, 1.0)):
            z = .08 - p.rng.uniform(0, .004)
            p.caja((x, (u + v) / 2, (z + .03) / 2), (a - .01, v - u - .008, z - .03), bisel=.004, mat="madera_tabla",
                   uv_dir=(0, 1, 0))
    return p, dict(suelo=None, ao_dist=.05, musgo=0.0)


@pieza
def piso_piedra():
    p = Pieza("pieza_piso_piedra", 9)
    base_piso(p, "ladrillo_oscuro")
    for k in range(4):  # filas trabadas: la losa cortada al borde sigue en el módulo de al lado
        cortes = [-1.0, -.36, .3, 1.0] if k % 2 else [-1.0, -.68, .02, .66, 1.0]
        for u, v in zip(cortes, cortes[1:]):
            z = .08 - p.rng.uniform(0, .005)
            p.caja(((u + v) / 2, -.75 + .5 * k, (z + .03) / 2), (v - u - .014, .486, z - .03), bisel=.007, mat="losa")
    return p, dict(suelo=None, ao_dist=.05, musgo=0.0)


def techo(p, alto, cubrir, mat_cumbre, r):
    """Dos aguas con cumbrera a lo largo de X: los módulos vecinos continúan la línea."""
    S = C._sup(W, 1.0, .05, alto, 0.0, .015)
    for k in range(2):
        cubrir(p, S, W, R(PI * k))
    for s in (-1, 1):  # hastiales de tabla
        x = s * (W / 2 - .05)
        for i in range(6):
            u, v = -.96 + .32 * i, -.96 + .32 * (i + 1)
            z = lambda y: max(.03, .03 + (alto - .05) * (1 - abs(y)))
            p.prisma([(u + .004, 0), (v - .004, 0), (v - .004, z(v)), (u + .004, z(u))], x - .02, x + .02, bisel=0,
                     mat="madera_tabla", eje="x", uv_dir=(0, 0, 1))
        for t in (-1, 1):
            recta(p, (x, t * .97, .03), (x, 0, alto - .06), .09, .07)
        recta(p, (x, -1.0, .035), (x, 1.0, .035), .09, .07)
    n = 5
    for i in range(n):  # cumbrera
        x0, x1 = -1 + 2 * i / n, -1 + 2 * (i + 1) / n
        z = alto + .02 + (.015 if i % 2 else 0)
        p.prisma([(-r, z - r * .75), (-r * .45, z + .035), (0, z + .06), (r * .45, z + .035), (r, z - r * .75), (0, z - .02)],
                 x0, x1, bisel=0, mat=mat_cumbre, eje="x", uv_dir=(0, 1, 0))


@pieza
def techo_teja():
    p = Pieza("pieza_techo_teja", 10)
    techo(p, .86, lambda *a: C.faldon(*a, ancho=.36, expo=.3, grosor=.022, faltan=0.0), "teja", .13)
    return p, PARED


@pieza
def techo_paja():
    p = Pieza("pieza_techo_paja", 11)
    techo(p, .74, lambda *a: C.paja(*a, ancho=.3, expo=.36), "paja", .2)
    return p, PARED


if __name__ == "__main__":
    C.correr(PIEZAS, sys.argv[1:], "aldea")
