"""Kit cripta/abismo → assets/models/env/cripta/*.glb

    python tools/arte/cripta.py [piezas...]            exporta (todas si no se dice)
    python tools/arte/cripta.py --hoja out.png piezas  hoja de contacto desde los GLB
    python tools/arte/cripta.py --rincon out.png       esquina armada (escala 1.8 m)
    python tools/arte/cripta.py --sala out.png         sala armada

Ejes Blender: frente de la pieza = +Y (Godot -Z). Celda 4×4, piso arriba en z=0, muro 5×0.6.
Pivotes: piso/muro/prop = centro de la base. antorcha/estandarte/telarana = punto de anclaje en la
pared (z del anclaje = 0). cadena/jaula = gancho superior. puerta_hoja = bisagra izquierda (x=0),
abre girando en Y de Godot. reja = centro de la base (sube). cofre_tapa = bisagra trasera
(colocar en (0, 0.55, 0.36) Godot sobre el cofre). sarcofago_tapa = centro base (colocar en y=0.9).
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import kit  # noqa: E402
from kit import R, T, Pieza, Vector, bpy  # noqa: E402

SALIDA = os.path.join(kit.RAIZ, "assets/models/env/cripta")
PI = math.pi
F = 1.8  # flecha de la bóveda
Z0 = 3.2  # arranque de la bóveda
PIEZAS = {}


def pieza(fn):
    PIEZAS[fn.__name__] = fn
    return fn


# ------------------------------------------------------------------ runas
_RUNAS = [
    [[(0, -.5), (0, .5)], [(0, .5), (.3, .22), (0, 0)], [(0, 0), (.3, -.5)]],
    [[(-.25, -.5), (-.25, .5), (.25, .15), (.25, -.5)]],
    [[(0, -.5), (0, .5)], [(-.3, .5), (0, .2), (.3, .5)]],
    [[(0, .5), (.3, .15), (-.3, -.5)], [(0, .5), (-.3, .15), (.3, -.5)]],
    [[(-.2, -.5), (-.2, .5)], [(-.2, .25), (.25, 0), (-.2, -.25)]],
    [[(.2, .5), (-.2, .15), (.2, -.15), (-.2, -.5)]],
    [[(0, -.5), (0, .5)], [(-.3, .15), (.3, -.15)]],
    [[(-.3, -.5), (-.3, .5), (.3, -.1)], [(-.3, -.1), (.3, .5), (.3, -.5)]],
    [[(0, .5), (.3, 0), (0, -.5), (-.3, 0), (0, .5)]],
    [[(0, -.5), (0, .1)], [(-.3, .5), (0, .1), (.3, .5)], [(0, .1), (0, .5)]],
]


def runas(n, x0, x1, alto, rng):
    """n glifos repartidos en [x0, x1]."""
    paso = (x1 - x0) / n
    out = []
    for i in range(n):
        g = rng.choice(_RUNAS)
        cx = x0 + paso * (i + .5)
        out += [[(cx + x * min(alto * .85, paso * .9), y * alto) for x, y in l] for l in g]
    return out


def cara(cx, y, cz, frente=1):
    """Matriz para Pieza.grabar sobre un plano XZ mirando a ±Y."""
    return T(cx, y, cz) @ (R(PI) if frente > 0 else R(0)) @ R(PI / 2, "X")


def arriba(x, y, z, giro=0.0):
    return T(x, y, z) @ R(giro)


# ------------------------------------------------------------------ muros
def banda(p, x0=-2.0, x1=2.0, z=2.85, alto=0.4, fondo=0.7, caras=(1, -1), tramos=4):
    """Faja tallada con runas y molduras (continúa de muro a muro)."""
    ancho = (x1 - x0) / tramos
    h = fondo / 2
    for i in range(tramos):
        a, b = x0 + i * ancho + (.006 if i else 0), x0 + (i + 1) * ancho - (.006 if i < tramos - 1 else 0)
        p.prisma([(-h + .08, z), (h - .08, z), (h, z + .07), (-h, z + .07)], a, b, bisel=0, eje="x")
        p.prisma([(-h, z + alto - .07), (h, z + alto - .07), (h - .05, z + alto), (-h + .05, z + alto)],
                 a, b, bisel=0, eje="x")
        p.caja(((a + b) / 2, 0, z + alto / 2), (b - a, fondo - .14, alto - .12), bisel=0)
        for s in caras:
            p.grabar(b - a - .02, alto - .14, runas(2, -(b - a) / 2 + .1, (b - a) / 2 - .1, .18, p.rng),
                     cara((a + b) / 2, s * (h - .025), z + alto / 2, s), ancho_t=.03, grosor=.05)


def zocalo(p, x0=-2.0, x1=2.0, fondo=0.74):
    p.muro_bloques(x0, x1, 0, .42, fondo, filas=[0, .42], largo=(.9, 1.5), prof=.012, bisel=.045,
                   nucleo=False)


def remate(p, x0=-2.0, x1=2.0, z=4.74):
    p.muro_bloques(x0, x1, z, 5.0, .68, filas=[z, 5.0], largo=(.8, 1.4), prof=.01, nucleo=False)


def _muro_base(p, faltan=0.0, rajas=0.08, hueco=None):
    zocalo(p)
    p.muro_bloques(-2, 2, .42, 2.85, .58, filas=[.42, 1.2, 1.7, 2.38, 2.85], faltan=faltan, prof=.05,
                   rajas=rajas, hueco=hueco, largo=(.6, 1.55), partidas=.2, astillas=.45, bisel=.036)
    banda(p)
    p.muro_bloques(-2, 2, 3.25, 4.74, .56, filas=[3.25, 3.9, 4.74], faltan=faltan, prof=.045,
                   rajas=rajas, hueco=hueco, largo=(.7, 1.6), partidas=.3)


@pieza
def muro():
    p = Pieza("muro", 3)
    _muro_base(p)
    remate(p)
    p.col_caja((0, 0, 2.5), (4, .6, 5))
    return p, {}


def cascotes(p, cx, cy, rx, ry, n, r=(.05, .2), alto=0.0):
    rng = p.rng
    for _ in range(n):
        d, a = rng.random() ** .7, rng.random() * 6.28
        rad = rng.uniform(*r) * (1.2 - d * .6)
        z = rad * .45 + max(0, alto * (1 - d * 1.4)) * rng.random()
        pos = (cx + math.cos(a) * rx * d, cy + math.sin(a) * ry * d, z)
        if rng.random() < .4:
            p.bloque(pos, (rad * 2.2, rad * 1.4, rad), bisel=rad * .12, desorden=rad * .2, astillas=.8,
                     M=T(*pos) @ R(rng.random() * 6) @ R(rng.uniform(-.4, .4), "Y") @ T(*(-Vector(pos))))
        else:
            p.roca(pos, rad, escala=(1.2, 1, .7))


@pieza
def muro_danado():
    p = Pieza("muro_danado", 5)
    mordida = lambda x, z: (x - .35) ** 2 / 1.1 + (z - 4.6) ** 2 / 1.5 < 1 or (x + .7) ** 2 + (z - 1.5) ** 2 < .2
    _muro_base(p, faltan=.1, rajas=.3, hueco=lambda x, z: mordida(x, z))
    p.muro_bloques(-2, -1.15, 4.74, 5.0, .68, filas=[4.74, 5.0], nucleo=False, prof=.01)
    p.muro_bloques(1.3, 2, 4.74, 5.0, .68, filas=[4.74, 5.0], nucleo=False, prof=.01)
    p.caja((-.7, -.08, 1.5), (1.0, .2, .9), bisel=0, mat=kit.MORTERO, ao=.5)
    cascotes(p, -.3, .5, 1.3, .35, 16, alto=.25)
    cascotes(p, .4, -.45, .9, .2, 7)
    p.col_caja((0, 0, 2.0), (4, .6, 4))
    return p, {}


def enjuta(p, semi, flecha, z0, ztop, xlim, fondo, filas=3, mat="piedra_tallada"):
    """Sillería entre un arco apuntado y un rectángulo |x|<=xlim hasta ztop."""
    zs = [z0 + (ztop - z0) * i / filas for i in range(filas + 1)]

    def xa(z):  # semiancho del hueco a la altura z
        lo, hi = 0.0, semi
        for _ in range(24):
            m = (lo + hi) / 2
            lo, hi = (m, hi) if z0 + kit.arco_apuntado(m, semi, flecha) > z else (lo, m)
        return lo

    for a, b in zip(zs, zs[1:]):
        a2, b2 = a + .009, b - .009
        fd = fondo / 2 + p.rng.uniform(-.015, .005)
        if a2 >= z0 + flecha:  # sobre la clave: hilada corrida
            p.muro_bloques(-xlim, xlim, a, b, fondo, filas=[a, b], nucleo=False)
            continue
        for s in (-1, 1):
            curva = [a2 + (min(b2, z0 + flecha - .001) - a2) * i / 4 for i in range(5)]
            poli = [(s * xlim, a2)] + [(s * max(.008, xa(z)), z) for z in curva]
            if b2 > z0 + flecha:
                poli.append((s * .008, b2))
            poli.append((s * xlim, b2))
            if abs(poli[1][0]) < xlim - .08:
                p.prisma(poli[::s], -fd, fd, bisel=.022, mat=mat)


@pieza
def muro_puerta():
    p = Pieza("muro_puerta", 7)
    s, zs, fl = 1.2, 2.25, .95
    for a, b in ((-2, -s), (s, 2)):
        zocalo(p, a, b)
        p.muro_bloques(a, b, .42, 2.85, .58, filas=[.42, 1.08, 1.66, 2.26, 2.85], largo=(.5, .9))
        p.col_caja(((a + b) / 2, 0, 2.5), (b - a, .6, 5))
    # jambas molduradas y capiteles del arco
    for k in (-1, 1):
        for i, (a, b) in enumerate(((0, .5), (.5, 1.1), (1.1, 1.65), (1.65, 2.1))):
            an = .24 if i % 2 else .36
            p.caja((k * (s + an / 2), 0, (a + b) / 2), (an, .78, b - a - .012), bisel=.04)
        p.caja((k * (s + .15), 0, zs), (.46, .86, .22), bisel=.05)
    p.dovelas(0, zs + .1, s, fl - .1, .34, .78, n=9)
    enjuta(p, s + .3, fl + .28, zs + .1, 4.74, s + .0001 + .3, .56, filas=4)
    for a, b in ((-2, -1.5), (1.5, 2)):
        p.muro_bloques(a, b, 2.85, 4.74, .56, filas=[2.85, 3.4, 4.05, 4.74], largo=(.4, .7))
    p.nucleo(-1.5, 1.5, 3.55, 4.74, .34)
    remate(p)
    p.col_caja((0, 0, 4.1), (2.4, .6, 1.8))
    return p, {}


@pieza
def muro_arco_ciego():
    p = Pieza("muro_arco_ciego", 11)
    s, zs, fl = 1.15, 2.3, 1.25
    zocalo(p)
    for a, b in ((-2, -s), (s, 2)):
        p.muro_bloques(a, b, .42, 2.85, .58, filas=[.42, 1.08, 1.66, 2.26, 2.85], largo=(.5, .9))
    for a, b in ((-2, -1.45), (1.45, 2)):
        p.muro_bloques(a, b, 2.85, 4.74, .56, filas=[2.85, 3.4, 4.05, 4.74], largo=(.4, .7))
    # fondo del nicho, rehundido
    p.muro_bloques(-s, s, .42, zs + fl, .26, y=-.15, filas=[.42, .95, 1.5, 2.05, 2.6, 3.1, zs + fl],
                   largo=(.45, .8), bisel=.025, prof=.02, nucleo=False)
    p.caja((0, -.2, 2.4), (2.4, .12, 4.4), bisel=0, mat=kit.MORTERO, ao=.5)
    enjuta(p, s, fl, zs, 4.74, 1.45, .56, filas=4)
    p.dovelas(0, zs, s - .02, fl - .02, .22, .72, n=11)
    for k in (-1, 1):
        x = k * (s - .1)
        p.torno([(.17, .42), (.19, .5), (.12, .6), (.1, .66), (.095, 2.08), (.11, 2.12), (.17, 2.24)],
                seg=8, M=T(x, .12, 0))
        p.caja((x, .1, 2.3), (.36, .42, .13), bisel=.03)
    # peana y losa conmemorativa
    p.caja((0, .08, .62), (1.0, .34, .4), bisel=.05)
    p.caja((0, .12, .86), (1.14, .4, .1), bisel=.025)
    p.grabar(.8, 1.0, runas(3, -.34, .34, .24, p.rng) + [[(0, -.42), (0, -.2)], [(-.2, .3), (0, .45), (.2, .3)]],
             cara(0, .02, 1.75), grosor=.1, ancho_t=.03)
    remate(p)
    p.col_caja((0, 0, 2.5), (4, .6, 5))
    return p, {}


# ------------------------------------------------------------------ pilares
def _basa_pilar(p):
    p.caja((0, 0, .17), (1.22, 1.22, .34), bisel=.06, desorden=.01, astillas=.6)
    p.torno([(.58, .34), (.6, .42), (.48, .52), (.52, .6), (.43, .68)], seg=8, M=R(PI / 8))


def _fuste(p, z0, z1, tambores):
    h = (z1 - z0) / tambores
    for i in range(tambores):
        a, b = z0 + i * h + .007, z0 + (i + 1) * h - .007
        giro = p.rng.uniform(-.025, .025)
        p.torno([(.37, a), (.4, a + .035), (.4, b - .035), (.37, b)], seg=8, M=R(PI / 8 + giro))
        for k in range(4):
            m = R(k * PI / 2 + giro) @ T(.4, 0, 0)
            p.torno([(.11, a), (.14, a + .03), (.14, b - .03), (.11, b)], seg=8, M=m)


def _capitel(p, z):
    p.torno([(.47, z), (.53, z + .04), (.47, z + .08), (.49, z + .12), (.7, z + .34), (.7, z + .36)],
            seg=8, M=R(PI / 8))
    for k in range(8):  # hojas talladas
        a = k * PI / 4
        p.prisma([(-.09, 0), (.09, 0), (.05, .17), (0, .24), (-.05, .17)], -.03, .03, bisel=.014,
                 M=R(a) @ T(0, .55, z + .1) @ R(-.6, "X"))
    p.caja((0, 0, z + .43), (1.3, 1.3, .14), bisel=.035, desorden=.008)


@pieza
def pilar():
    p = Pieza("pilar", 13)
    _basa_pilar(p)
    _fuste(p, .68, 2.7, 3)
    _capitel(p, 2.7)
    _fuste(p, 3.2, 4.8, 2)
    p.caja((0, 0, 4.9), (1.0, 1.0, .2), bisel=.04)
    p.col_caja((0, 0, 2.5), (1.04, 1.04, 5))
    return p, {}


@pieza
def pilar_roto():
    p = Pieza("pilar_roto", 17)
    _basa_pilar(p)
    _fuste(p, .68, 1.7, 2)
    # tambor partido en diagonal
    for k in range(6):
        a, b = k * PI / 3, (k + 1) * PI / 3
        h = 1.7 + .45 + .4 * math.sin(a * 1.3 + 1) + p.rng.uniform(-.1, .1)
        poli = [(0, 0), (.43 * math.cos(a), .43 * math.sin(a)), (.43 * math.cos(b), .43 * math.sin(b))]
        p.prisma(poli, 1.7, h, eje="z", bisel=.025, jit=.012)
    p.torno([(.37, 0), (.4, .03), (.4, .72), (.35, .76)], seg=8, M=T(.85, .65, .37) @ R(.5) @ R(PI / 2, "Y"))
    cascotes(p, .2, .2, 1.0, 1.0, 14, r=(.05, .17))
    p.col_caja((0, 0, 1.05), (1.04, 1.04, 2.1))
    p.col_caja((1.1, .8, .37), (.85, .75, .74))
    return p, {}


@pieza
def esquina():
    p = Pieza("esquina", 19)
    z = 0.0
    filas = [0, .42, 1.08, 1.66, 2.26, 2.85, 3.25, 3.78, 4.25, 4.74, 5.0]
    for i, (a, b) in enumerate(zip(filas, filas[1:])):
        ancho = .98 if i == 0 else (.9 if i in (5, 9) else (.84 if i % 2 else .76))
        if i == 5:
            p.prisma([(-.38, -.38), (.38, -.38), (.38, .38), (-.38, .38)], a, a + .07, eje="z", bisel=.02)
            p.caja((0, 0, a + .2), (.72, .72, .26), bisel=0)
            for k in range(4):
                p.grabar(.7, .26, runas(2, -.3, .3, .17, p.rng),
                         R(k * PI / 2) @ cara(0, .385, a + .2), grosor=.04)
            p.caja((0, 0, b - .035), (.86, .86, .07), bisel=.02)
        else:
            p.caja((0, 0, (a + b) / 2), (ancho, ancho, b - a - .016), bisel=.05 if i == 0 else .035,
                   desorden=.012, astillas=.6)
    p.caja((0, 0, 2.5), (.6, .6, 5), bisel=0, mat=kit.MORTERO)
    p.col_caja((0, 0, 2.5), (.86, .86, 5))
    return p, {}


# ------------------------------------------------------------------ pisos
def losas(p, filas, x0=-2.0, x1=2.0, y0=-2.0, y1=2.0, largo=(.8, 1.4), mat="losa", saltar=None,
          roto=0.0, grosor=0.2):
    rng = p.rng
    hs = [rng.uniform(.8, 1.2) for _ in range(filas)]
    y = y0
    for h in hs:
        h *= (y1 - y0) / sum(hs)
        x = x0
        while x < x1 - .01:
            w = rng.uniform(*largo)
            if x1 - x - w < largo[0] * .7:
                w = x1 - x
            cx, cy = x + w / 2, y + h / 2
            if not (saltar and saltar(cx, cy)):
                z = -rng.uniform(0, .014)
                if roto and rng.random() < roto and w > .6:
                    c, s = x + w * rng.uniform(.3, .7), rng.uniform(-.2, .2)
                    a, b = y + .012, y + h - .012
                    for poli, d in (([(x + .012, a), (c - s - .012, a), (c + s - .012, b), (x + .012, b)], 0),
                                    ([(c - s + .012, a), (x + w - .012, a), (x + w - .012, b),
                                      (c + s + .012, b)], rng.uniform(.015, .05))):
                        p.prisma(poli, -grosor, z - d, eje="z", bisel=.022, mat=mat, jit=.012)
                else:
                    p.bloque((cx, cy, z - grosor / 2), (w - .022, h - .022, grosor), bisel=.022,
                             desorden=.009, astillas=.45, mat=mat,
                             fijo=[k for k, v in (("-x", x == x0), ("+x", x + w >= x1 - .001),
                                                  ("-y", y == y0), ("+y", y + h >= y1 - .001)) if v])
            x += w
        y += h


def _piso(p, **kw):
    p.caja((0, 0, -.19), (3.99, 3.99, .14), bisel=0, mat=kit.MORTERO)
    p.col_caja((0, 0, -.15), (4, 4, .3))
    return p, dict(suelo=None, musgo=.45, **kw)


@pieza
def piso_a():
    p = Pieza("piso_a", 23)
    losas(p, 4)
    return _piso(p)


@pieza
def piso_b():
    p = Pieza("piso_b", 29)
    # losa central a 45° con marco
    for y0, y1 in ((-2, -1.25), (1.25, 2)):
        losas(p, 1, y0=y0, y1=y1, largo=(.7, 1.2))
    for x0, x1 in ((-2, -1.25), (1.25, 2)):
        losas(p, 3, x0=x0, x1=x1, y0=-1.25, y1=1.25, largo=(.75, .75))
    r = .86
    p.prisma([(0, -r), (r, 0), (0, r), (-r, 0)], -.2, -.006, eje="z", bisel=.03, mat="losa")
    a = 1.235
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.prisma([(sx * a, sy * a), (sx * a, sy * .025), (sx * (a - .34), sy * .025),
                      (sx * .025, sy * (a - .34)), (sx * .025, sy * a)][::sx * sy],
                     -.2, -.01 - p.rng.random() * .012, eje="z", bisel=.025, mat="losa", jit=.006)
    return _piso(p)


@pieza
def piso_roto():
    p = Pieza("piso_roto", 31)
    hoyo = lambda x, y: (x - .3) ** 2 + (y + .2) ** 2 * 1.4 < .75
    losas(p, 5, largo=(.55, 1.1), roto=.35, saltar=hoyo)
    for _ in range(9):  # pedazos hundidos dentro del hueco
        x, y = .3 + p.rng.uniform(-.7, .7), -.2 + p.rng.uniform(-.55, .55)
        p.bloque((0, 0, 0), (p.rng.uniform(.18, .42), p.rng.uniform(.15, .3), .09), bisel=.02,
                 desorden=.035, astillas=1, mat="losa",
                 M=T(x, y, -.09) @ R(p.rng.random() * 6) @ R(p.rng.uniform(-.25, .25), "X"))
    for _ in range(16):
        p.roca((p.rng.uniform(-1.6, 1.8), p.rng.uniform(-1.5, 1.2), .0), p.rng.uniform(.025, .07))
    return _piso(p)


def anillo(p, r0, r1, z0, z1, n, mat="losa", giro=0.0, bisel=.02, junta=.012):
    for i in range(n):
        a, b = giro + i * math.tau / n, giro + (i + 1) * math.tau / n
        ja, ji = junta / 2 / r1, junta / 2 / max(r0, .05)
        ms = [a + (b - a) * k / 3 for k in range(4)]
        poli = [(r0 * math.cos(t), r0 * math.sin(t)) for t in [a + ji] + ms[1:3] + [b - ji]]
        poli += [(r1 * math.cos(t), r1 * math.sin(t)) for t in [b - ja] + ms[2:0:-1] + [a + ja]]
        p.prisma(poli, z0, z1 - p.rng.random() * .008, eje="z", bisel=bisel, mat=mat)


@pieza
def piso_runas():
    p = Pieza("piso_runas", 37)
    r_in, r_out = 1.02, 1.5
    # esquinas fuera del círculo
    for sx in (-1, 1):
        for sy in (-1, 1):
            arco = [(sx * 1.52 * math.cos(t), sy * 1.52 * math.sin(t))
                    for t in [PI / 2 * k / 6 for k in range(7)]]
            for poli in ([arco[0], (sx * 2, sy * .006), (sx * 2, sy * 2), arco[3]] + arco[2:0:-1],
                         [arco[3], (sx * 2, sy * 2), (sx * .006, sy * 2), arco[6], arco[5], arco[4]]):
                p.prisma(poli[::sx * sy], -.2, -.008, eje="z", bisel=.025, mat="losa")
    for i in range(8):  # corona grabada con glifos que brillan
        a = i * PI / 4
        am = PI / 8 - .006
        cont = [(math.sin(t) * r, math.cos(t) * r - 1.26) for r, ts in
                ((r_in, (-am, 0, am)), (r_out, (am, 0, -am))) for t in ts]
        p.grabar(0, 0, runas(1, -.16, .16, .3, p.rng), R(a) @ T(0, 1.26, -.006), grosor=.14,
                 ancho_t=.038, mat="losa", mat_fondo="emisivo_arcano", contorno=cont)
    anillo(p, .93, 1.0, -.1, -.03, 16, mat="emisivo_arcano", bisel=0, junta=.0)
    anillo(p, .42, .92, -.2, -.004, 6, giro=.3)
    p.grabar(0, 0, [[(0, .3), (-.26, -.15), (.26, -.15), (0, .3)], [(0, -.3), (-.26, .15), (.26, .15), (0, -.3)]],
             T(0, 0, -.004), grosor=.15, mat="losa", mat_fondo="emisivo_arcano", ancho_t=.028,
             contorno=[(.4 * math.cos(t * PI / 8), .4 * math.sin(t * PI / 8)) for t in range(16)])
    anillo(p, 1.53, 1.62, -.2, -.018, 14, giro=.1)
    return _piso(p)


# ------------------------------------------------------------------ escalera y techos
@pieza
def escalera():
    p = Pieza("escalera", 41)
    n, h, d = 10, .2, .4
    for i in range(n):
        y = -2 + d * i
        xs = [-1.68, p.rng.uniform(-.75, -.3), p.rng.uniform(.35, .8), 1.68]
        for a, b in zip(xs, xs[1:]):
            gasto = .016 if a < 0 < b else .004
            z = h * (i + 1) - p.rng.uniform(0, gasto)
            p.bloque(((a + b) / 2, y + d / 2 + .02, z - .11), (b - a - .014, d + .06, .22), bisel=.035,
                     desorden=.012, astillas=.55, mat="losa")
    for k in (-1, 1):  # zancas laterales escalonadas
        for i in range(0, n, 2):
            y = -2 + d * i
            top = h * (i + 2) + .12
            p.caja((k * 1.84, y + d, top - .11), (.32, 2 * d - .012, .22), bisel=.045, astillas=.5)
            if top > .3:
                p.muro_bloques(y, y + 2 * d, 0, top - .22, .28, y=0, filas=None, hilada=.45,
                               largo=(.4, .8), nucleo=False, M=T(k * 1.84, 0, 0) @ R(PI / 2))
    p.prisma([(-1.99, 0), (1.99, 0), (1.99, 1.74)], -1.7, 1.7, bisel=0, mat=kit.MORTERO, eje="x")
    p.col_convexa([(x, y, z) for x in (-2, 2) for y, z in ((-2, 0), (2, 0), (2, 2))])
    return p, {}


def f_bov(u):
    return Z0 + kit.arco_apuntado(u, 2.0, F)


def nervio(p, pts, ancho, alto, n_seg):
    """Nervio moldurado siguiendo pts (arriba = contacto con la plementería)."""
    for i in range(n_seg):
        a, b = Vector(pts[i]), Vector(pts[i + 1])
        d = b - a
        M = T(*((a + b) / 2)) @ d.to_track_quat("X", "Z").to_matrix().to_4x4()
        h = ancho / 2
        p.prisma([(-h, .03), (h, .03), (h, -alto * .45), (h * .45, -alto), (-h * .45, -alto), (-h, -alto * .45)],
                 -d.length / 2 - .004, d.length / 2 + .004, bisel=.012, eje="x", M=M)


@pieza
def techo_boveda():
    p = Pieza("techo_boveda", 43)
    rng = p.rng
    xs = [x for x, _ in kit.puntos_arco(2.0, F, 14)]
    for q in range(4):
        M = R(q * PI / 2)
        for a, b in zip(xs, xs[1:]):  # hiladas de la plementería (cañón a lo largo de Y)
            t = rng.uniform(0, .3)
            cortes = [0.0] + ([.33 + t, ] if abs(a + b) / 2 < 1.3 else []) + [1.0]
            for c0, c1 in zip(cortes, cortes[1:]):
                def pt(x, t, sube):
                    y = abs(x) + t * (2 - abs(x))
                    return (x, y, f_bov(x) + sube)
                j = .012
                bm = kit.bmesh.new()
                hondo = rng.uniform(-.012, .006)
                ext = [bm.verts.new(pt(x, t, .045)) for x, t in ((a, c0), (b, c0), (b, c1), (a, c1))]
                inn = [bm.verts.new(pt(x, t, hondo)) for x, t in
                       ((a + j * 2, c0 + j), (b - j * 2, c0 + j), (b - j * 2, c1 - j), (a + j * 2, c1 - j))]
                capa = bm.faces.layers.int.new("canto")
                bm.faces.new(inn)
                for i in range(4):
                    f = bm.faces.new((ext[i], ext[(i + 1) % 4], inn[(i + 1) % 4], inn[i]))
                    f[capa] = 1
                bm.normal_update()
                for f in bm.faces:  # visibles desde abajo
                    if f.normal.z > 0:
                        f.normal_flip()
                p.add(bm, "piedra_tallada", M)
            bm = kit.bmesh.new()  # mortero detrás
            v = [bm.verts.new(c) for c in ((a, abs(a), f_bov(a) + .05), (a, 2, f_bov(a) + .05),
                                          (b, 2, f_bov(b) + .05), (b, abs(b), f_bov(b) + .05))]
            bm.faces.new(v)
            p.add(bm, kit.MORTERO, M, ao=.6)
        # arco formero del borde (medio ancho: la celda vecina completa el otro)
        pts = [(x, 1.83, f_bov(x) - .01) for x, _ in kit.puntos_arco(2.0, F, 12)]
        for i in range(12):
            a, b = Vector(pts[i]), Vector(pts[i + 1])
            d = b - a
            m = T(*((a + b) / 2)) @ d.to_track_quat("X", "Z").to_matrix().to_4x4()
            p.prisma([(-.17, .06), (.17, .06), (.17, -.07), (-.06, -.12), (-.17, -.12)],
                     -d.length / 2 - .004, d.length / 2 + .004, bisel=.012, eje="x", M=M @ m)
    for q in range(4):  # nervios diagonales
        pts = [(x, x, f_bov(x)) for x, _ in kit.puntos_arco(2.0, F, 14)][:8]
        for i in range(7):
            a, b = Vector(pts[i]), Vector(pts[i + 1])
            d = b - a
            m = T(*((a + b) / 2)) @ d.to_track_quat("X", "Z").to_matrix().to_4x4()
            p.prisma([(-.1, .05), (.1, .05), (.1, -.08), (.045, -.17), (-.045, -.17), (-.1, -.08)],
                     -d.length / 2 - .004, d.length / 2 + .004, bisel=.012, eje="x", M=R(q * PI / 2) @ m)
    p.torno([(.02, 4.66), (.13, 4.7), (.09, 4.75), (.24, 4.8), (.26, 4.9), (.14, 5.02)], seg=8)
    return p, dict(suelo=None, musgo=.25, ao_dist=.5)


@pieza
def techo_plano():
    p = Pieza("techo_plano", 47)
    for i in range(4):
        y = -1.5 + i
        xs = [-2, p.rng.uniform(-.8, .8), 2]
        for a, b in zip(xs, xs[1:]):
            p.bloque(((a + b) / 2, y, 5.07), (b - a - .02, .98, .14), bisel=.03, desorden=.01,
                     fijo=[k for k, v in (("-x", a == -2), ("+x", b == 2)) if v])
    p.caja((0, 0, 5.17), (4, 4, .06), bisel=0, mat=kit.MORTERO)
    for y in (-1.0, 1.0):
        p.viga((-2, y, 4.86), (2, y, 4.86), .26, .28, bisel=.035)
        for k in (-1, 1):
            p.caja((k * 1.86, y, 4.66), (.28, .34, .14), bisel=.03)
            p.caja((k * .7, y, 4.86), (.09, .3, .32), bisel=.012, mat="hierro")
    p.viga((0, -2, 5.0), (0, 2, 5.0), .2, .1)
    return p, dict(suelo=None, musgo=.2)


@pieza
def arco_4m():
    p = Pieza("arco_4m", 53)
    for k in (-1, 1):
        x = k * 1.82
        p.caja((x, 0, .2), (.36, .76, .4), bisel=.05, astillas=.5)
        for i in range(4):
            p.caja((x, 0, .4 + .68 * i + .34), (.3 if i % 2 else .36, .6, .665), bisel=.035,
                   astillas=.6, desorden=.008)
        p.torno([(.09, .4), (.09, 2.9), (.15, 3.08)], seg=8, M=T(k * 1.63, 0, 0))
        p.caja((k * 1.78, 0, 3.16), (.44, .76, .16), bisel=.045)
        p.col_caja((x, 0, 2.5), (.36, .6, 5))
    p.dovelas(0, 3.24, 1.64, 1.3, .3, .64, n=13)
    enjuta(p, 1.9, 1.62, 3.24, 4.78, 2.0, .48, filas=3)
    p.prisma([(-.13, 4.48), (.13, 4.48), (.2, 4.98), (-.2, 4.98)], -.37, .37, bisel=.04)
    p.muro_bloques(-2, 2, 4.78, 5.0, .62, filas=[4.78, 5.0], nucleo=False, prof=.01)
    return p, {}


# ------------------------------------------------------------------ baranda, reja, puerta
@pieza
def baranda():
    p = Pieza("baranda", 59)
    p.muro_bloques(-2, 2, 0, .2, .4, filas=[0, .2], nucleo=False, prof=.008, bisel=.035)
    for i in range(7):
        x = -1.5 + i * .5
        p.torno([(.09, .2), (.1, .25), (.055, .3), (.11, .45), (.085, .55), (.045, .72), (.06, .8), (.095, .86)],
                seg=7, M=T(x, 0, 0))
    for x in (-1.9, 1.9):
        p.caja((x, 0, .55), (.2, .34, .7), bisel=.035, astillas=.5)
        p.torno([(.1, 1.08), (.13, 1.14), (.08, 1.22), (0.01, 1.28)], seg=4, M=T(x, 0, 0) @ R(PI / 4))
    p.muro_bloques(-2, 2, .9, 1.08, .34, filas=[.9, 1.08], largo=(1.0, 1.6), nucleo=False, prof=.006,
                   bisel=.04)
    p.col_caja((0, 0, .55), (4, .4, 1.1))
    return p, {}


def _barra(p, a, b, w, mat="hierro", bisel=.008):
    a, b = Vector(a), Vector(b)
    d = b - a
    M = T(*((a + b) / 2)) @ d.to_track_quat("X", "Z").to_matrix().to_4x4()
    p.caja((0, 0, 0), (d.length, w, w), bisel=bisel, mat=mat, M=M, desorden=.004)


def _remache(p, pos, r=.028, mat="hierro", eje=1):
    p.torno([(r, 0), (r * .8, r * .7), (.001, r)], seg=6, mat=mat, jit=0,
            M=T(*pos) @ R(-eje * PI / 2, "X"), tapas=False)


def alto_puerta(x, semi=1.2):
    return 2.25 + kit.arco_apuntado(x, semi, .95)


@pieza
def reja():
    p = Pieza("reja", 61)
    for i in range(8):
        x = -1.05 + i * .3
        top = alto_puerta(x) - .03
        _barra(p, (x, 0, .2), (x, 0, top), .07)
        p.torno([(.001, 0), (.055, .16), (.035, .22)], seg=4, mat="hierro", M=T(x, 0, 0) @ R(PI / 4))
    for z in (.45, 1.15, 1.85, 2.55):
        w = 1.17 if z < 2.25 else .95
        p.caja((0, 0, z), (w * 2, .1, .09), bisel=.012, mat="hierro")
        for i in range(8):
            x = -1.05 + i * .3
            if abs(x) < w:
                for s in (1, -1):
                    _remache(p, (x, s * .05, z), eje=s)
    pts = [(x, 0, z + 2.25) for x, z in kit.puntos_arco(1.17, .93, 14)]
    for a, b in zip(pts, pts[1:]):
        _barra(p, a, b, .08)
    p.col_caja((0, 0, 1.6), (2.34, .14, 3.2))
    return p, {}


@pieza
def puerta_hoja():
    p = Pieza("puerta_hoja", 67)
    n, ancho = 8, 2.36
    w = ancho / n
    for i in range(n):  # tablones con remate en punta
        x0, x1 = -1.18 + i * w + .006, -1.18 + (i + 1) * w - .006
        z = lambda x: alto_puerta(x * 1.2 / 1.18) - .03
        xm = (x0 + x1) / 2
        poli = [(x0, .02), (x1, .02 + p.rng.uniform(0, .03)), (x1, z(x1)), (xm, z(xm)), (x0, z(x0))]
        poli = [(a + 1.2, b) for a, b in poli]
        p.prisma(poli, -.06, .06 + p.rng.uniform(-.008, .008), bisel=.018, mat="madera_viga",
                 uv_dir=(0, 0, 1), jit=.005)
    for z, punta in ((.35, 1.75), (1.45, 1.55), (2.45, 1.75)):  # pernios forjados
        for s in (1, -1):
            y0, y1 = sorted((s * .055, s * .095))
            p.prisma([(.02, z - .09), (punta - .25, z - .06), (punta - .2, z - .13), (punta, z),
                      (punta - .2, z + .13), (punta - .25, z + .06), (.02, z + .09)], y0, y1,
                     bisel=.012, mat="hierro")
            for x in (.14, .55, .96, punta - .18):
                _remache(p, (x, s * .095, z), r=.035, eje=s)
        p.torno([(.075, -.11), (.075, .11)], seg=8, mat="hierro", M=T(.02, 0, z))
    for s in (1, -1):  # aldaba y clavos
        pts = [(1.95 + .14 * math.cos(t), s * .11, 1.28 + .14 * math.sin(t)) for t in
               [i * PI / 6 for i in range(12)]]
        p.tubo(pts, .022, seg=5, cerrado=True)
        p.torno([(.1, 0), (.075, .035), (.03, .075), (.001, .085)], seg=8, mat="hierro", tapas=False,
                M=T(1.95, s * .055, 1.43) @ R(-s * PI / 2, "X"))
        for z in (.12, .9, 1.95):
            for x in (.3, .6, .9, 1.5, 1.8, 2.1):
                _remache(p, (x, s * .065, z), r=.025, eje=s)
    p.col_caja((1.2, 0, 1.6), (2.36, .14, 3.16))
    return p, {}


# ------------------------------------------------------------------ sepulcros
@pieza
def sarcofago():
    p = Pieza("sarcofago", 71)
    p.caja((0, 0, .08), (2.5, 1.2, .16), bisel=.04, astillas=.8, desorden=.012)
    p.caja((0, 0, .2), (2.34, 1.04, .09), bisel=.03)
    for x, y, dx, dy in ((0, .39, 2.2, .12), (0, -.39, 2.2, .12), (1.04, 0, .12, .66), (-1.04, 0, .12, .66)):
        p.caja((x, y, .52), (dx, dy, .56), bisel=.02)
    p.caja((0, 0, .3), (1.96, .66, .1), bisel=0, mat=kit.MORTERO, ao=.4)
    for x in (-1.08, -.36, .36, 1.08):  # pilastrillas
        for y in (-.47, .47):
            p.caja((x, y, .5), (.13, .09, .5), bisel=.022)
            p.caja((x, y, .77), (.19, .13, .08), bisel=.02)
    for s in (1, -1):
        for x in (-.72, 0, .72):
            p.grabar(.56, .42, runas(2, -.2, .2, .22, p.rng) + [[(-.22, .13), (0, .19), (.22, .13)]],
                     cara(x, s * .465, .5, s), grosor=.03, ancho_t=.025)
    p.col_caja((0, 0, .45), (2.45, 1.15, .9))
    return p, {}


@pieza
def sarcofago_tapa():
    p = Pieza("sarcofago_tapa", 73)
    p.caja((0, 0, .05), (2.4, 1.1, .1), bisel=.035, astillas=.8, desorden=.008)
    p.prisma([(-.5, .09), (.5, .09), (.38, .2), (-.38, .2)], -1.12, 1.12, eje="x", bisel=.02)
    # yacente tallado
    s = kit.sd_union(
        kit.sd_elipsoide((-.8, 0, .31), (.15, .13, .12)),
        kit.sd_capsula((-.62, 0, .25), (-.1, 0, .26), .2, .15),
        kit.sd_capsula((-.55, -.23, .24), (-.15, -.19, .25), .075, .06),
        kit.sd_capsula((-.55, .23, .24), (-.15, .19, .25), .075, .06),
        kit.sd_capsula((-.15, -.19, .26), (-.28, -.02, .36), .055),
        kit.sd_capsula((-.15, .19, .26), (-.28, .02, .36), .055),
        kit.sd_capsula((-.05, -.11, .24), (.85, -.1, .23), .12, .075),
        kit.sd_capsula((-.05, .11, .24), (.85, .1, .23), .12, .075),
        kit.sd_elipsoide((.93, -.1, .27), (.08, .07, .13)),
        kit.sd_elipsoide((.93, .1, .27), (.08, .07, .13)), k=.045)
    p.sdf(kit.sd_corte(s, kit.sd_caja((0, 0, .6), (2, 1, .42))), (-1.0, -.35, .17), (1.05, .35, .46), .022, 1400)
    p.caja((-.82, 0, .2), (.42, .5, .07), bisel=.03)
    _barra(p, (-.3, 0, .42), (.72, 0, .36), .045, mat="piedra_tallada")
    _barra(p, (-.3, -.17, .42), (-.3, .17, .42), .05, mat="piedra_tallada")
    p.col_caja((0, 0, .14), (2.4, 1.1, .28))
    return p, dict(suelo=None, musgo=.6)


@pieza
def losa_tumba():
    p = Pieza("losa_tumba", 79)
    p.caja((0, 0, .02), (1.24, 2.3, .1), bisel=.03, mat="losa", astillas=1, desorden=.02)
    cont = [(-.46, -1.0), (.46, -1.0), (.46, .68), (.25, .95), (0, 1.03), (-.25, .95), (-.46, .68)]
    espada = [[(0, .5), (0, -.62), (-.05, -.55)], [(-.19, .34), (.19, .34)], [(0, .5), (0, .56)]]
    lados = []
    for k in (-1, 1):
        for i in range(5):
            y = -.7 + i * .3
            g = p.rng.choice(_RUNAS)
            lados += [[(k * .33 + x * .12, y + v * .17) for x, v in l] for l in g]
    p.grabar(0, 0, espada + lados + [[(-.2, .72), (0, .9), (.2, .72), (-.2, .72)]], T(0, 0, .105),
             grosor=.05, prof=.022, ancho_t=.033, mat="losa", contorno=cont)
    p.col_caja((0, 0, .05), (1.24, 2.3, .1))
    return p, {}


# ------------------------------------------------------------------ estatuas
def _pedestal(p, h=.6, r=.6):
    p.caja((0, 0, .1), (r * 2.1, r * 2.1, .2), bisel=.05, astillas=.8, desorden=.01)
    p.caja((0, 0, (h + .2) / 2 - .03), (r * 1.66, r * 1.66, h - .26), bisel=.03)
    p.caja((0, 0, h - .07), (r * 1.96, r * 1.96, .14), bisel=.045, astillas=.6)
    for k in range(4):
        p.grabar(r * 1.3, h - .38, runas(4, -r * .58, r * .58, .14, p.rng),
                 R(k * PI / 2) @ cara(0, r * .85, (h + .02) / 2), grosor=.03, ancho_t=.022)


def pliegues(c, n, amp, z0, z1, fase=0.0):
    """Envuelve una SDF con surcos verticales de tela (más hondos hacia abajo)."""
    def f(q):
        a = kit.np.arctan2(q[:, 1], q[:, 0])
        k = kit.np.clip((z1 - q[:, 2]) / (z1 - z0), 0, 1)
        onda = kit.np.sin(a * n + fase + kit.np.sin(q[:, 2] * 3) * .6) + .5 * kit.np.sin(a * n * 2.3 - q[:, 2] * 2)
        return c(q) - onda * amp * k
    return f


@pieza
def estatua_guardian():
    p = Pieza("estatua_guardian", 83)
    _pedestal(p, .6, .62)
    cap, el, U = kit.sd_capsula, kit.sd_elipsoide, kit.sd_union
    z = .6
    # faldón con pliegues
    falda = pliegues(cap((0, 0, z + .15), (0, 0, z + 1.15), .42, .23), 11, .035, z, z + 1.2)
    falda = kit.sd_corte(falda, kit.sd_caja((0, 0, z + .62), (.7, .34, .62)))
    piernas = U(*[cap((k * .2, .08, z), (k * .16, .02, z + .6), .14, .15) for k in (-1, 1)],
                *[el((k * .21, .2, z + .07), (.14, .25, .12)) for k in (-1, 1)], k=.04)
    torso = U(el((0, 0, z + 1.47), (.33, .24, .4)), el((0, .07, z + 1.6), (.26, .22, .24)),
              el((0, 0, z + 1.16), (.25, .2, .2)), k=.1)
    cinto = kit.sd_caja((0, 0, z + 1.12), (.29, .23, .06), .03)
    homb = []
    brazos = []
    for k in (-1, 1):
        # hombreras en tres láminas con borde marcado
        for i, (dx, dz, rx) in enumerate(((.42, 1.8, .23), (.49, 1.7, .2), (.52, 1.61, .16))):
            lam = el((k * dx, -.01, z + dz), (rx, .25 - i * .025, .12))
            homb.append(kit.sd_corte(lam, kit.sd_caja((k * dx, 0, z + dz + .12), (.3, .3, .15))))
        brazos += [cap((k * .44, 0, z + 1.68), (k * .45, .09, z + 1.3), .12, .1),
                   cap((k * .45, .09, z + 1.3), (k * .08, .42, z + 1.34), .11, .085),
                   el((k * .07, .45, z + 1.34), (.085, .09, .075))]
    # capucha y visera: hueco profundo en sombra
    capucha = U(el((0, -.02, z + 2.1), (.25, .28, .3)), cap((0, -.08, z + 2.22), (0, -.12, z + 2.42), .14, .02),
                cap((0, -.08, z + 1.95), (0, -.04, z + 1.75), .2, .3), k=.09)
    capucha = kit.sd_resta(capucha, el((0, .23, z + 2.06), (.15, .2, .2)), k=.02)
    yelmo = U(el((0, .03, z + 2.07), (.14, .15, .18)), kit.sd_caja((0, .17, z + 2.06), (.016, .025, .15), .008))
    yelmo = kit.sd_resta(yelmo, kit.sd_caja((0, .19, z + 2.09), (.11, .07, .018)))
    capa = pliegues(el((0, -.2, z + .9), (.55, .24, 1.0)), 13, .045, z, z + 1.8, 1.0)
    capa = kit.sd_corte(capa, kit.sd_caja((0, -.62, z + .9), (.8, .48, .95)))
    cuerpo = U(U(falda, capa, k=.05), piernas, U(torso, cinto, k=.02), U(*brazos, k=.05),
               capucha, yelmo, k=.025)
    cuerpo = U(cuerpo, *homb)
    p.sdf(kit.sd_corte(cuerpo, kit.sd_caja((0, 0, z + 1.5), (1, .8, 1.5))),
          (-.75, -.55, z), (.75, .6, z + 2.55), .022, 3700)
    for k in (-1, 1):  # púas de hombrera
        p.prisma([(-.05, 0), (.05, 0), (.012, .22)], -.035, .035, bisel=.012,
                 M=T(k * .5, -.01, z + 1.86) @ R(k * .5, "Y"))
    # mandoble clavado, punta abajo
    y = .47
    p.prisma([(0, z + .02), (.085, z + .24), (.07, z + 1.13), (-.07, z + 1.13), (-.085, z + .24)],
             y - .022, y + .022, bisel=.018)
    p.caja((0, y + .025, z + .68), (.026, .012, .8), bisel=.004, mat=kit.MORTERO)
    p.prisma([(-.33, z + 1.08), (-.1, z + 1.13), (0, z + 1.1), (.1, z + 1.13), (.33, z + 1.08),
              (.31, z + 1.18), (0, z + 1.22), (-.31, z + 1.18)], y - .05, y + .05, bisel=.018)
    p.torno([(.038, z + 1.2), (.038, z + 1.46), (.075, z + 1.5), (.07, z + 1.56), (.02, z + 1.6)], seg=8, M=T(0, y, 0))
    p.col_caja((0, 0, .3), (1.3, 1.3, .6))
    p.col_caja((0, 0, 1.8), (1.1, .8, 2.4))
    return p, dict(musgo=.8, liso=70)


@pieza
def estatua_llorona():
    p = Pieza("estatua_llorona", 89)
    _pedestal(p, .5, .55)
    cap, el, U = kit.sd_capsula, kit.sd_elipsoide, kit.sd_union
    z = .5
    cuerpo = U(cap((0, -.02, z + .1), (0, -.02, z + 1.05), .46, .19),
               cap((0, -.02, z + 1.0), (0, .06, z + 1.4), .19, .2),
               el((0, .05, z + 1.42), (.3, .18, .2)), k=.12)
    cuerpo = pliegues(cuerpo, 12, .042, z, z + 1.45)
    cabeza = el((0, .2, z + 1.67), (.14, .15, .17))
    velo = U(el((0, .15, z + 1.73), (.21, .22, .22)), cap((0, .08, z + 1.68), (0, -.13, z + 1.2), .19, .26),
             cap((0, -.13, z + 1.2), (0, -.34, z + .15), .26, .3), k=.1)
    velo = pliegues(velo, 15, .022, z, z + 1.9, 2.0)
    velo = kit.sd_resta(velo, el((0, .34, z + 1.6), (.15, .17, .24)), k=.03)
    brazos = []
    for k in (-1, 1):
        brazos += [cap((k * .27, .05, z + 1.46), (k * .24, .22, z + 1.16), .1, .085),
                   cap((k * .24, .22, z + 1.16), (k * .08, .35, z + 1.5), .085, .05),
                   el((k * .06, .35, z + 1.58), (.052, .045, .1))]
        brazos += [cap((k * .24, .22, z + 1.18), (k * .29, .16, z + .7), .075, .03)]
    f = U(cuerpo, velo, cabeza, U(*brazos, k=.035), k=.028)
    f = kit.sd_corte(f, kit.sd_caja((0, 0, z + 1.5), (1, .8, 1.5)))
    p.sdf(f, (-.62, -.7, z), (.62, .62, z + 1.98), .019, 3800)
    p.col_caja((0, 0, .25), (1.15, 1.15, .5))
    p.col_caja((0, 0, 1.4), (.9, .8, 1.8))
    return p, dict(musgo=.9, liso=70)


# ------------------------------------------------------------------ fuego y cera
def vela(p, x, y, z0, h, r=.035):
    rng = p.rng
    perfil = [(r * 1.5, z0), (r * 1.15, z0 + .02), (r, z0 + .06), (r * .96, z0 + h - .015),
              (r * 1.08, z0 + h), (r * .7, z0 + h + .004), (r * .2, z0 + h - .006)]
    p.torno(perfil, seg=7, mat="cera", M=T(x, y, 0), jit=r * .08)
    for _ in range(rng.randint(2, 3)):  # chorreaduras
        a = rng.random() * 6.28
        cx, cy = x + math.cos(a) * r, y + math.sin(a) * r
        largo = rng.uniform(.25, .7) * h
        p.tubo([(cx, cy, z0 + h), (cx, cy, z0 + h - largo * .6), (cx, cy, z0 + h - largo)],
               [r * .22, r * .18, r * .34], seg=4, mat="cera")
    p.tubo([(x, y, z0 + h - .008), (x + .006, y, z0 + h + .022)], .004, seg=3, mat="hierro")
    p.torno([(.002, z0 + h + .018), (.014, z0 + h + .035), (.001, z0 + h + .085)], seg=5,
            mat="emisivo_fuego", M=T(x, y, 0), jit=0, ao=1.0)


@pieza
def velas():
    p = Pieza("velas", 97)
    for x, y, h, r in ((0, 0, .36, .055), (.13, .05, .24, .045), (-.11, .09, .17, .04), (.04, -.13, .11, .05),
                       (-.14, -.07, .27, .035), (.21, -.11, .08, .035), (-.03, .19, .1, .03)):
        vela(p, x, y, .012, h, r)
    p.torno([(.33, 0), (.28, .012), (.12, .022), (.01, .024)], seg=13, mat="cera", jit=.035)
    p.marca("llama", (0, 0, .46))
    return p, {}


@pieza
def antorcha():
    p = Pieza("antorcha", 101)
    p.prisma([(-.07, -.28), (.07, -.28), (.09, -.05), (.06, .2), (0, .27), (-.06, .2), (-.09, -.05)],
             0, .03, bisel=.01, mat="hierro")
    for z in (-.2, .17):
        _remache(p, (0, .03, z), r=.022)
    p.tubo([(0, .03, -.14), (0, .13, -.19), (0, .22, -.08), (0, .235, .02)], .022, seg=6)
    p.tubo([(0, .03, .06), (0, .12, .08), (0, .19, .06)], .016, seg=5)
    a, b = Vector((0, .2, -.26)), Vector((0, .3, .34))
    d = (b - a).normalized()
    p.tubo([a, a.lerp(b, .5), b], [.026, .033, .038], seg=7, mat="madera_viga", uv_dir=d)
    q = d.to_track_quat("Z", "Y").to_matrix().to_4x4()
    for t in (.13, .48):
        p.torno([(.05, -.022), (.055, 0), (.05, .022)], seg=8, mat="hierro", M=T(*a.lerp(b, t)) @ q)
    M = T(*b) @ q
    p.torno([(.04, -.02), (.075, .02), (.085, .08), (.066, .13), (.074, .15), (.04, .19), (.01, .2)],
            seg=9, mat="cuero", M=M, jit=.008)
    for z in (.035, .09, .14):
        p.tubo([M @ Vector((.083 * math.cos(t), .083 * math.sin(t), z + .025 * math.sin(t))) for t in
                [i * PI / 4 for i in range(8)]], .009, seg=3, mat="paja", cerrado=True)
    p.marca("llama", M @ Vector((0, 0, .2)))
    return p, dict(suelo=None, musgo=0)


@pieza
def brasero():
    p = Pieza("brasero", 103)
    p.torno([(.07, .66), (.2, .72), (.36, .86), (.45, 1.02), (.49, 1.04), (.49, 1.09), (.43, 1.09), (.4, 1.0),
             (.28, .89), (.02, .84)], seg=14, mat="hierro", cantos=True)
    for k in range(3):
        m = R(k * math.tau / 3 + .5)
        pts = [(.46, 0, .04), (.34, 0, .06), (.27, 0, .2), (.12, 0, .42), (.11, 0, .62), (.24, 0, .74), (.4, 0, .9)]
        p.tubo([m @ Vector(c) for c in pts], [.05, .035, .032, .03, .03, .032, .026], seg=6)
        p.roca(m @ Vector((.47, 0, .04)), .065, escala=(1.2, 1, .6), mat="hierro")
    for r, z in ((.14, .46), (.475, 1.0)):
        p.tubo([(r * math.cos(t), r * math.sin(t), z) for t in [i * PI / 8 for i in range(16)]], .022, seg=5, cerrado=True)
    for i in range(12):
        a = i * PI / 6
        _barra(p, (.485 * math.cos(a), .485 * math.sin(a), 1.08), (.53 * math.cos(a), .53 * math.sin(a), 1.19), .024)
    for i in range(22):
        a, d = p.rng.random() * 6.28, p.rng.random() ** .5 * .34
        p.roca((d * math.cos(a), d * math.sin(a), .97 + (1 - d / .34) * .1), p.rng.uniform(.05, .09),
               mat="emisivo_fuego" if i % 4 == 0 else "roca")
    p.marca("llama", (0, 0, 1.12))
    p.col_caja((0, 0, .55), (.9, .9, 1.1))
    return p, dict(musgo=0)


@pieza
def candelabro():
    p = Pieza("candelabro", 107)
    for k in range(3):
        m = R(k * math.tau / 3)
        p.tubo([m @ Vector(c) for c in ((.34, 0, .015), (.26, 0, .1), (.14, 0, .08), (.02, 0, .26))],
               [.02, .024, .022, .026], seg=5)
    p.torno([(.045, .2), (.03, .3), (.022, .55), (.052, .62), (.022, .69), (.022, 1.2), (.048, 1.26),
             (.022, 1.33), (.022, 1.5), (.07, 1.55), (.08, 1.57)], seg=8, mat="hierro")
    vela(p, 0, 0, 1.57, .24, .032)
    for k in (-1, 1):
        for r, z, h in ((.24, 1.4, .17), (.44, 1.28, .12)):
            z0 = z - .34
            p.tubo([(0, 0, z0), (k * r * .55, 0, z0 - .04), (k * r, 0, z0 + .12), (k * r, 0, z)], .015, seg=5)
            p.torno([(.02, z), (.062, z + .025), (.068, z + .04)], seg=8, mat="hierro", M=T(k * r, 0, 0))
            vela(p, k * r, 0, z + .03, h, .028)
    p.marca("llama", (0, 0, 1.88))
    p.col_caja((0, 0, .9), (.5, .5, 1.8))
    return p, dict(musgo=0)


# ------------------------------------------------------------------ colgantes
@pieza
def cadena():
    p = Pieza("cadena", 109)
    p.torno([(.1, -.04), (.11, 0)], seg=8, mat="hierro")
    p.cadena((0, 0, -.03), (0, 0, -1.9), eslabon=.15, grosor=.022)
    p.tubo([(0, 0, -1.88), (0, 0, -2.04), (.08, 0, -2.14), (.14, 0, -2.04), (.12, 0, -1.97)],
           [.026, .026, .022, .016, .004], seg=6)
    return p, dict(suelo=None, musgo=0)


@pieza
def jaula():
    p = Pieza("jaula", 113)
    p.cadena((0, 0, 0), (0, 0, -.62), eslabon=.13, grosor=.02)
    r, zt, zb = .48, -1.1, -2.3
    for z in (zt, -1.7, zb):
        p.tubo([(r * math.cos(t), r * math.sin(t), z) for t in [i * PI / 8 for i in range(16)]], .026, seg=5, cerrado=True)
    for i in range(10):
        a = i * PI / 5
        c, s = math.cos(a), math.sin(a)
        pts = [(r * c, r * s, zb - .1), (r * c, r * s, zt), (r * .8 * c, r * .8 * s, zt + .24),
               (r * .4 * c, r * .4 * s, zt + .4), (.04 * c, .04 * s, -.62)]
        p.tubo(pts, [.012, .02, .02, .02, .02], seg=4)
    p.torno([(.08, -.7), (.05, -.62), (.01, -.56)], seg=8, mat="hierro")
    p.torno([(.01, zb - .08), (.5, zb - .02), (.5, zb + .03), (.02, zb + .03)], seg=16, mat="hierro")
    craneo(p, T(.08, .05, zb + .14) @ R(2.5) @ R(.3, "X"), .9)
    for i in range(5):
        hueso(p, (p.rng.uniform(-.3, .2), p.rng.uniform(-.3, .2), zb + .06),
              (p.rng.uniform(-.1, .35), p.rng.uniform(-.1, .35), zb + .07), .022)
    return p, dict(suelo=None, musgo=0)


@pieza
def estandarte():
    p = Pieza("estandarte", 127)
    p.tubo([(-.72, .12, 0), (.72, .12, 0)], .028, seg=7, mat="hierro")
    for k in (-1, 1):
        p.torno([(.028, 0), (.055, .05), (.03, .09), (.001, .17)], seg=6, mat="hierro",
                M=T(k * .72, .12, 0) @ R(k * PI / 2, "Y"))
        p.tubo([(k * .55, 0, -.14), (k * .55, .09, -.09), (k * .55, .12, 0)], .016, seg=5)
    p.tela((0, .14, -.03), 1.15, 2.6, pliegues=3.5, fondo=.055, borde="punta", nx=22, nz=16)
    # emblema: rombo y filo de bronce
    s = [(0, -.55), (.24, -.95), (0, -1.55), (-.24, -.95), (0, -.55)]
    for a, b in zip(s, s[1:]):
        p.tubo([(a[0], .235, a[1]), (b[0], .235, b[1])], .022, seg=4, mat="bronce")
    p.tubo([(0, .24, -.5), (0, .24, -1.75)], .016, seg=4, mat="bronce")
    p.tubo([(-.34, .235, -.95), (.34, .235, -.95)], .016, seg=4, mat="bronce")
    for x in (-.45, -.15, .15, .45):
        p.tubo([(x, .12 + .032 * math.cos(t), .032 * math.sin(t)) for t in [i * PI / 3 for i in range(6)]],
               .012, seg=4, mat="cuero", cerrado=True)
    return p, dict(suelo=None, musgo=0)


@pieza
def telarana():
    """Rincón: se cuelga en el ángulo superior entre dos muros; origen = vértice."""
    p = Pieza("telarana", 131)
    rng = p.rng
    rayos = 8
    fin = []
    for i in range(rayos):
        t = i / (rayos - 1)
        fin.append(Vector((1.35 * (1 - t) ** .8, 1.35 * t ** .8, -.25 * math.sin(t * PI) - rng.uniform(0, .12))))
    fin[0].z, fin[-1].z = 0, 0
    o = Vector((0, 0, -.55))
    for e in [Vector((0, 0, 0)), Vector((0, 0, -1.3))] + fin:
        p.tubo([o, o.lerp(e, .5) + Vector((0, 0, -.03)), e], .0032, seg=3, mat="telarana")
    bordes = [Vector((0, 0, 0))] + fin + [Vector((0, 0, -1.3))]
    for k in range(1, 8):
        f = k / 8
        for a, b in zip(bordes, bordes[1:]):
            if rng.random() < .12:
                continue
            pa, pb = o.lerp(a, f), o.lerp(b, f * rng.uniform(.96, 1.04))
            m = pa.lerp(pb, .5).lerp(o, .12) + Vector((0, 0, -.02))
            p.tubo([pa, m, pb], .0022, seg=3, mat="telarana", tapas=False)
    return p, dict(suelo=None, musgo=0)


# ------------------------------------------------------------------ restos
def _craneo_sdf():
    cap, el, U, resta = kit.sd_capsula, kit.sd_elipsoide, kit.sd_union, kit.sd_resta
    f = U(el((0, -.015, .035), (.085, .105, .085)), el((0, .045, -.015), (.062, .055, .05)), k=.03)
    for k in (-1, 1):
        f = resta(f, el((k * .036, .095, .016), (.028, .04, .027)), k=.008)
        f = resta(f, el((k * .085, .02, -.02), (.028, .05, .03)), k=.015)
    f = resta(f, el((0, .105, -.022), (.012, .03, .022)), k=.005)
    mand = U(*[cap((k * .055, -.01, -.045), (k * .033, .07, -.085), .014) for k in (-1, 1)],
             cap((-.033, .07, -.085), (.033, .07, -.085), .017), k=.015)
    dientes = U(*[cap((x, .089 - abs(x) * .3, -.052), (x, .089 - abs(x) * .3, -.074), .0065)
                  for x in (-.028, -.014, 0, .014, .028)])
    return U(f, mand, dientes)



def craneo(p, M, escala=1.0, tris=420):
    p.sdf(_craneo_sdf(), (-.1, -.13, -.11), (.1, .13, .13), .0075, tris, mat="hueso",
          M=M @ kit.Matrix.Scale(escala, 4))


def hueso(p, a, b, r=.02):
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    lado = d.orthogonal().normalized()
    p.tubo([a, a.lerp(b, .12), a.lerp(b, .5), a.lerp(b, .88), b], [r * 1.2, r * .8, r * .62, r * .8, r * 1.2],
           seg=6, mat="hueso")
    for c, s in ((a, -1), (b, 1)):
        for k in (-1, 1):
            p.roca(c + lado * k * r * .8 + d * s * r * .2, r * 1.15, ruido=.08, mat="hueso")


@pieza
def calaveras():
    p = Pieza("calaveras", 137)
    for x, y, z, g, incl, rol in ((-.17, .02, .1, .3, .1, .2), (.05, .09, .1, -.25, 0, -.1),
                                  (.22, -.05, .09, -.9, .3, .25), (-.03, -.14, .09, 2.8, -.3, 0),
                                  (-.04, -.01, .24, .1, -.12, .05)):
        craneo(p, T(x, y, z) @ R(g) @ R(incl, "X") @ R(rol, "Y"), 1.05, 380)
    for _ in range(5):
        a = p.rng.random() * 6.28
        c = Vector((math.cos(a) * .3, math.sin(a) * .25, .022))
        d = Vector((math.cos(a + 1.7), math.sin(a + 1.7), 0)) * .13
        hueso(p, c - d, c + d, .014)
    p.col_caja((0, 0, .15), (.6, .5, .3))
    return p, dict(musgo=.3)


@pieza
def huesos():
    p = Pieza("huesos", 139)
    rng = p.rng
    for i in range(11):
        a, d = rng.random() * 6.28, rng.random() * .55
        c = Vector((math.cos(a) * d, math.sin(a) * d, .03 + rng.random() * .06 * (1 - d)))
        g = rng.random() * 6.28
        v = Vector((math.cos(g), math.sin(g), rng.uniform(-.1, .1))) * rng.uniform(.12, .22)
        hueso(p, c - v, c + v, rng.uniform(.018, .028))
    # costillar volcado
    esp = [Vector((-.34 + i * .1, .12, .08 + .11 * math.sin(i / 5 * PI))) for i in range(6)]
    p.tubo(esp, .026, seg=6, mat="hueso")
    for i, c in enumerate(esp):
        p.roca(c, .035, mat="hueso")
        for k in (-1, 1):
            r = .2 * (.7 + .3 * math.sin((i + 1) / 7 * PI))
            pts = [c + Vector((t * .05, k * r * math.sin(t * 2.4), -r * .5 * (1 - math.cos(t * 2.4))))
                   for t in (0, .3, .6, .9, 1.1)]
            for q in pts:
                q.z = max(q.z, .012)
            p.tubo(pts, [.018, .015, .013, .011, .006], seg=4, mat="hueso")
    craneo(p, T(-.5, .22, .09) @ R(2.0) @ R(.35, "Y"), 1.05, 600)
    return p, dict(musgo=.35)


@pieza
def escombros():
    p = Pieza("escombros", 149)
    cascotes(p, 0, 0, 1.0, .8, 34, r=(.07, .24), alto=.45)
    cascotes(p, .2, .1, 1.35, 1.15, 18, r=(.03, .08))
    p.bloque((0, 0, 0), (.85, .42, .34), bisel=.05, desorden=.03, astillas=1,
             M=T(-.2, .1, .4) @ R(.6) @ R(.35, "Y") @ R(.2, "X"))
    p.viga((-.9, -.5, .06), (.5, .3, .65), .14, .12)
    p.col_convexa([(x, y, 0) for x in (-.9, .9) for y in (-.7, .7)] + [(0, 0, .65)])
    return p, {}


@pieza
def urna():
    p = Pieza("urna", 151)
    p.torno([(.13, 0), (.15, .04), (.11, .09), (.2, .2), (.27, .38), (.28, .48), (.23, .62), (.12, .72),
             (.105, .78), (.16, .84), (.165, .87), (.12, .875), (.09, .8)], seg=16, mat="piedra_tallada", jit=.003)
    for z, r in ((.3, .255), (.55, .272)):
        p.torno([(r - .01, z - .022), (r + .014, z), (r - .01, z + .022)], seg=16, mat="bronce", tapas=False)
    for k in (-1, 1):
        p.tubo([(k * .12, 0, .8), (k * .24, 0, .79), (k * .3, 0, .68), (k * .25, 0, .57)],
               [.022, .028, .028, .024], seg=6, mat="piedra_tallada")
    for i in range(10):  # rombos en relieve
        m = R(i * PI / 5) @ T(.278, 0, .43)
        p.prisma([(-.045, 0), (0, -.065), (.045, 0), (0, .065)], -.012, .012, eje="x", bisel=.008,
                 mat="bronce", M=m)
    p.torno([(.11, .87), (.12, .9), (.05, .95), (.028, .99), (.045, 1.02), (.001, 1.05)], seg=10,
            mat="piedra_tallada", M=T(.012, 0, 0) @ R(.05, "Y"))
    p.col_caja((0, 0, .52), (.56, .56, 1.04))
    return p, dict(musgo=.5)


# ------------------------------------------------------------------ trampa
_HOYOS = [(-1.25 + .5 * i, -1.25 + .5 * j) for i in range(6) for j in range(6)]


@pieza
def trampa_placa():
    """Placa de 3,2 m con un agujero por pincho: marco de hierro remachado, losas y aros gastados."""
    p = Pieza("trampa_placa", 211)
    rng = p.rng
    p.caja((0, 0, -.02), (3.1, 3.1, .05), bisel=0, mat="obsidiana", ao=.4)
    for i in range(6):
        for j in range(6):
            x, y, g = -1.25 + .5 * i, -1.25 + .5 * j, .085
            z = .042 + rng.uniform(-.008, .01)
            # Cuatro pedazos de losa alrededor del agujero: el hueco queda de verdad.
            for sx, sy, w, h in ((0, 1, .478, .239 - g), (0, -1, .478, .239 - g), (1, 0, .239 - g, 2 * g), (-1, 0, .239 - g, 2 * g)):
                p.caja((x + sx * (g + (.239 - g) / 2), y + sy * (g + (.239 - g) / 2), z / 2), (w, h, z), bisel=.007,
                       mat="losa", desorden=.002)
            p.torno([(.066, .03), (.068, .056), (.09, .058), (.1, .04)], seg=10, mat="hierro", M=T(x, y, 0), tapas=False, jit=.002)
    for s in (-1, 1):
        p.caja((0, s * 1.55, .035), (3.2, .1, .075), bisel=.014, mat="hierro", desorden=.004)
        p.caja((s * 1.55, 0, .036), (.1, 3.0, .072), bisel=.014, mat="hierro", desorden=.004)
        for k in range(7):
            p.torno([(.026, 0), (.021, .014), (.001, .02)], seg=6, mat="hierro", jit=0, M=T(-1.44 + k * .48, s * 1.55, .07), tapas=False)
            p.torno([(.026, 0), (.021, .014), (.001, .02)], seg=6, mat="hierro", jit=0, M=T(s * 1.55, -1.44 + k * .48, .07), tapas=False)
    return p, dict(suelo=None, musgo=.2)


@pieza
def trampa_pinchos():
    """Los 36 pinchos sueltos, base en z=0 y punta en ~0,82: el juego los sube y los baja."""
    p = Pieza("trampa_pinchos", 223)
    for x, y in _HOYOS:
        h = p.rng.uniform(.76, .84)
        p.torno([(.05, 0), (.05, h * .3), (.034, h * .72), (.002, h)], seg=6, mat="hierro", jit=.002,
                M=T(x, y, 0) @ R(p.rng.random() * 6) @ R(p.rng.uniform(-.03, .03), "X"), tapas=False)
        p.torno([(.054, h * .3), (.06, h * .33), (.052, h * .37)], seg=6, mat="hierro", jit=.002, M=T(x, y, 0), tapas=False)
    return p, dict(suelo=None, musgo=0)


# ------------------------------------------------------------------ muebles
def libro(p, pos, largo, ancho, grueso, giro, M=None, mat="cuero", lomo=True, cintas=(-.3, .3)):
    """Libro acostado: lomo hacia -y, tapas que sobresalen."""
    m = (M or kit.Matrix()) @ T(*pos) @ R(giro)
    t = min(.014, grueso * .2)
    for z in (t / 2, grueso - t / 2):
        p.caja((0, 0, z), (largo, ancho, t), bisel=0, mat=mat, M=m)
    p.caja((0, -ancho / 2 + t / 2, grueso / 2), (largo, t, grueso - t), bisel=.005 if lomo else 0, mat=mat, M=m)
    p.caja((0, t * .7, grueso / 2), (largo - .016, ancho - t * 2.4, grueso - 2 * t), bisel=0, mat="hueso", M=m)
    for x in cintas:
        p.caja((largo * x, -ancho / 2 + .002, grueso / 2), (.018, .012, grueso + .002), bisel=0, mat="bronce", M=m)


@pieza
def libros():
    p = Pieza("libros", 157)
    z, rng = 0.0, p.rng
    for i, g in enumerate((.085, .06, .075, .05, .065)):
        libro(p, (rng.uniform(-.03, .03), rng.uniform(-.02, .02), z), rng.uniform(.28, .4) - i * .015,
              rng.uniform(.22, .28), g, rng.uniform(-.3, .3), mat=("cuero", "tela")[i % 2])
        z += g + .001
    libro(p, (.36, .1, 0), .3, .22, .07, 1.2, mat="tela")
    libro(p, (-.2, -.02, 0), .3, .22, .055, 0, M=T(-.12, 0, .14) @ R(-1.2, "Y") @ T(.2, 0, 0))
    vela(p, .03, .02, z, .1, .03)
    p.col_caja((0, 0, z / 2), (.5, .4, z))
    return p, dict(musgo=0)


@pieza
def estante():
    p = Pieza("estante", 163)
    rng = p.rng
    for x in (-.86, .86):
        p.viga((x, 0, 0), (x, 0, 2.35), .42, .09, bisel=.018)
    alturas = (.12, .66, 1.2, 1.74, 2.28)
    for z in alturas:
        p.viga((-.93, 0, z), (.93, 0, z), .46, .07)
    for i in range(7):
        x = -.78 + i * .26
        p.viga((x, -.2, .1), (x, -.2, 2.3), .03, .25, bisel=.01)
    p.prisma([(-.98, 2.31), (.98, 2.31), (.9, 2.44), (0, 2.62), (-.9, 2.44)], -.22, .25, bisel=.02,
             mat="madera_viga")
    for x in (-.86, .86):
        for z in (.66, 1.74):
            p.caja((x, .215, z), (.13, .02, .13), bisel=.006, mat="hierro")
    for n, z in enumerate(alturas[:4]):
        x = -.78
        while x < .72:
            g = rng.uniform(.06, .11)
            h = rng.uniform(.27, .4)
            cae = rng.random()
            if cae < .12:
                x += .2
                continue
            libro(p, (0, 0, 0), h, rng.uniform(.2, .27), g, 0, mat=("cuero", "tela", "cuero")[rng.randrange(3)], lomo=False,
                  cintas=(.3,) if rng.random() < .4 else (),
                  M=T(x + g / 2, .03, z + .035 + h / 2) @ R(rng.uniform(.0, .06) if cae < .9 else .2, "Y")
                  @ R(PI) @ R(PI / 2, "Y") @ T(0, 0, -g / 2))
            x += g + .008
            if n == 2 and x > .2:
                break
    craneo(p, T(.5, .05, 1.34), 1.0, 350)
    p.torno([(.07, 1.23), (.11, 1.33), (.09, 1.45), (.045, 1.5), (.055, 1.54)], seg=10, mat="bronce", M=T(.72, 0, 0))
    p.col_caja((0, 0, 1.25), (1.9, .5, 2.5))
    return p, dict(musgo=0)


@pieza
def cofre():
    p = Pieza("cofre", 167)
    w, d, h = 1.1, .72, .55
    for k in range(3):
        z0, z1 = .08 + k * (h - .08) / 3, .08 + (k + 1) * (h - .08) / 3 - .008
        for s in (-1, 1):
            p.viga((-w / 2 + .03, s * (d / 2 - .04), (z0 + z1) / 2), (w / 2 - .03, s * (d / 2 - .04), (z0 + z1) / 2),
                   .07, z1 - z0, bisel=.012)
            p.viga((s * (w / 2 - .05), -d / 2 + .06, (z0 + z1) / 2), (s * (w / 2 - .05), d / 2 - .06, (z0 + z1) / 2),
                   .07, z1 - z0, bisel=.012)
    p.caja((0, 0, .11), (w - .1, d - .1, .06), bisel=0, mat="madera_viga", ao=.5)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (w / 2 - .02), sy * (d / 2 - .02)
            p.caja((x, y, h / 2 + .03), (.09, .09, h - .05), bisel=.016, mat="hierro")
            p.caja((x, y, .035), (.13, .13, .07), bisel=.022, mat="hierro")
    for x in (-.3, .3):
        for s in (-1, 1):
            p.caja((x, s * (d / 2), h / 2 + .03), (.09, .025, h - .08), bisel=.008, mat="hierro")
            for z in (.16, .32, .47):
                _remache(p, (x, s * (d / 2 + .012), z), r=.018, eje=s)
    for s in (-1, 1):
        p.caja((0, s * (d / 2), h - .025), (w - .08, .03, .05), bisel=.008, mat="hierro")
        p.tubo([(s * (w / 2 + .03), .1 * math.cos(t), .34 - .09 * math.sin(t)) for t in [i * PI / 8 for i in range(9)]],
               .016, seg=5)
    p.prisma([(-.1, .49), (.1, .49), (.1, .36), (0, .28), (-.1, .36)], d / 2 + .005, d / 2 + .045, bisel=.012,
             mat="bronce")
    p.caja((0, d / 2 + .048, .385), (.022, .006, .06), bisel=0, mat=kit.MORTERO)
    p.col_caja((0, 0, h / 2), (w, d, h))
    return p, dict(musgo=.25)


@pieza
def cofre_tapa():
    """Origen = bisagra trasera (y=-d/2, z=0); la tapa se extiende hacia +y."""
    p = Pieza("cofre_tapa", 173)
    w, d, alto = 1.1, .72, .27
    n = 7
    arco = [(.36 - .36 * math.cos(PI * i / n), alto * math.sin(PI * i / n) ** .8) for i in range(n + 1)]
    for (y0, z0), (y1, z1) in zip(arco, arco[1:]):
        t = Vector((y1 - y0, z1 - z0)).normalized()
        nx, nz = -t.y * .055, t.x * .055
        poli = [(y0, z0), (y1, z1), (y1 - nx, z1 - nz), (y0 - nx, z0 - nz)]
        p.prisma(poli, -w / 2 + .03, w / 2 - .03, bisel=.01, mat="madera_viga", eje="x", uv_dir=(1, 0, 0))
        for x in (-.3, .3, -w / 2 + .045, w / 2 - .045):
            ex = [(y0, z0), (y1, z1), (y1 - nx * -.4, z1 - nz * -.4), (y0 - nx * -.4, z0 - nz * -.4)]
            p.prisma(ex, x - .045, x + .045, bisel=.007, mat="hierro", eje="x")
        for x in (-.3, .3):
            _remache(p, (x, (y0 + y1) / 2 + nx * .4, (z0 + z1) / 2 + nz * .4 - .005), r=.016, eje=0)
    for x in (-w / 2 + .06, w / 2 - .06):  # frentes laterales
        p.prisma([(y, max(.0, z - .03)) for y, z in arco[1:-1]] + [(d - .03, 0), (.03, 0)], x - .025, x + .025,
                 bisel=.012, mat="madera_viga", eje="x")
    for y in (.015, d - .015):
        p.caja((0, y, .025), (w, .045, .05), bisel=.01, mat="hierro")
    p.caja((0, d + .005, .0), (.09, .035, .12), bisel=.012, mat="bronce")
    p.col_caja((0, d / 2, alto / 2), (w, d, alto))
    return p, dict(suelo=None, musgo=.15)


# ------------------------------------------------------------------ rituales
@pieza
def altar():
    p = Pieza("altar", 179)
    for k, (w, d, z0, z1) in enumerate(((3.0, 2.1, 0, .18), (2.6, 1.7, .18, .34))):
        p.muro_bloques(-w / 2, w / 2, z0, z1, d, filas=[z0, z1], largo=(.6, 1.1), prof=.006, bisel=.035,
                       nucleo=False)
    for x in (-.86, .86):
        p.caja((x, 0, .7), (.34, .84, .72), bisel=.05, astillas=.6)
        p.caja((x, 0, .4), (.46, .96, .14), bisel=.04)
    p.caja((0, -.1, .68), (1.4, .4, .68), bisel=.03)
    p.grabar(1.34, .56, runas(5, -.6, .6, .28, p.rng) + [[(-.62, .22), (.62, .22)], [(-.62, -.22), (.62, -.22)]],
             cara(0, .14, .68), grosor=.06, mat_fondo="emisivo_arcano")
    p.caja((0, 0, 1.14), (2.34, 1.12, .18), bisel=.055, astillas=1, desorden=.012)
    p.caja((0, 0, 1.035), (2.1, .94, .06), bisel=.02)
    p.tela((0, .575, 1.23), .62, .75, pliegues=2.5, fondo=.018, borde="punta", nx=10, nz=6)
    p.caja((0, .28, 1.235), (.62, .6, .012), bisel=0, mat="tela")
    p.torno([(.08, 1.23), (.04, 1.3), (.2, 1.39), (.23, 1.43), (.18, 1.42), (.03, 1.34)], seg=12, mat="bronce", M=T(0, -.1, 0))
    for x, y, h in ((-.95, .2, .3), (-.82, -.18, .18), (-1.0, -.12, .12), (.92, .15, .26), (.8, -.2, .14)):
        vela(p, x, y, 1.23, h, .034)
    craneo(p, T(.52, .12, 1.34) @ R(-.4), 1.05, 420)
    libro(p, (-.45, .05, 1.23), .34, .26, .07, .35)
    p.marca("llama", (0, -.1, 1.45))
    p.col_caja((0, 0, .09), (3.0, 2.1, .18))
    p.col_caja((0, 0, .26), (2.6, 1.7, .16))
    p.col_caja((0, 0, .78), (2.34, 1.12, .9))
    return p, {}


@pieza
def trono():
    p = Pieza("trono", 181)
    p.muro_bloques(-1.3, 1.3, 0, .2, 1.9, filas=[0, .2], largo=(.6, 1.0), prof=.006, bisel=.035, nucleo=False)
    p.muro_bloques(-1.0, 1.0, .2, .38, 1.4, y=-.15, filas=[.2, .38], largo=(.6, 1.0), prof=.006, bisel=.035,
                   nucleo=False)
    p.caja((0, -.2, .66), (1.0, .8, .56), bisel=.04)
    p.caja((0, -.16, .99), (1.12, .9, .11), bisel=.035, astillas=.5)
    p.grabar(.86, .42, runas(4, -.38, .38, .24, p.rng), cara(0, .235, .66), grosor=.05)
    for k in (-1, 1):
        p.caja((k * .66, -.14, .74), (.22, .9, .72), bisel=.035)
        p.caja((k * .66, -.1, 1.18), (.3, 1.02, .14), bisel=.05, astillas=.6)
        p.caja((k * .66, .34, .8), (.3, .2, .62), bisel=.045)
        craneo(p, T(k * .66, .42, 1.33), 1.15, 380)
        # pináculos
        x = k * .72
        p.caja((x, -.66, 1.55), (.24, .28, 2.4), bisel=.04, astillas=.5)
        for z in (1.6, 2.75):
            p.caja((x, -.66, z), (.32, .36, .1), bisel=.035)
        p.torno([(.19, 2.8), (.14, 2.9), (.02, 3.45), (.05, 3.5), (.001, 3.62)], seg=4, M=T(x, -.66, 0) @ R(PI / 4))
    # respaldo ojival
    pts = kit.puntos_arco(.6, .85, 10)
    p.prisma([(-.6, 1.0)] + [(x, z + 2.35) for x, z in pts] + [(.6, 1.0)], -.76, -.62, bisel=.03)
    p.dovelas(0, 2.35, .5, .74, .18, .24, n=9, y=-.64)
    p.grabar(.62, 1.2, [[(0, -.55), (0, .25)], [(-.25, .05), (0, .35), (.25, .05)],
                        [(0, .55), (.2, .3), (0, .08), (-.2, .3), (0, .55)]] +
             [[(x * .14 - .2, y * .16 - .25) for x, y in l] for l in _RUNAS[1]] +
             [[(x * .14 + .2, y * .16 - .25) for x, y in l] for l in _RUNAS[7]],
             cara(0, -.57, 1.95), grosor=.06, ancho_t=.038, mat_fondo="emisivo_arcano")
    p.torno([(.04, 3.3), (.11, 3.42), (.001, 3.68)], seg=4, mat="hierro", M=T(0, -.69, 0))
    p.col_caja((0, 0, .1), (2.6, 1.9, .2))
    p.col_caja((0, -.15, .29), (2.0, 1.4, .18))
    p.col_caja((0, -.16, .72), (1.6, .9, .68))
    p.col_caja((0, -.68, 2.0), (1.7, .2, 3.2))
    return p, {}


@pieza
def portal():
    """Arco de portal: vano 2.6 × 3.9 libre para el vórtice (VFX en el marcador 'centro')."""
    p = Pieza("portal", 191)
    s, zs, fl = 1.3, 2.3, 1.55
    p.muro_bloques(-2.0, 2.0, 0, .16, 1.7, filas=[0, .16], largo=(.6, 1.1), prof=.006, bisel=.035, nucleo=False)
    p.muro_bloques(-1.6, 1.6, .16, .3, 1.2, filas=[.16, .3], largo=(.6, 1.1), prof=.006, bisel=.03, nucleo=False)
    for k in (-1, 1):
        x = k * (s + .25)
        for i in range(4):
            z = .3 + i * .5
            p.caja((x, 0, z + .25), (.5 if i % 2 else .56, .66 if i % 2 else .74, .488), bisel=.045,
                   astillas=.6, desorden=.012)
            p.grabar(.3, .36, runas(1, -.13, .13, .28, p.rng), cara(x, .4 if i % 2 == 0 else .36, z + .25),
                     grosor=.04, mat_fondo="emisivo_arcano")
        p.caja((k * (s + .24), 0, zs + .06), (.68, .86, .14), bisel=.045)
        p.torno([(.14, .3), (.15, .4), (.09, .5), (.085, 2.15), (.14, 2.28)], seg=8, M=T(k * (s - .0), .28, 0))
        # contrafuerte con pináculo
        p.prisma([(k * 1.8, .16), (k * 2.0, .16), (k * 2.0, 1.2), (k * 1.8, 2.2)][::k], -.3, .3, bisel=.04)
        p.caja((k * 1.82, 0, 2.9), (.3, .4, 1.3), bisel=.04)
        p.torno([(.22, 3.55), (.17, 3.66), (.02, 4.45), (.06, 4.5), (.001, 4.66)], seg=4, M=T(k * 1.82, 0, 0) @ R(PI / 4))
        p.col_caja((k * 1.65, 0, 1.8), (.7, .75, 3.6))
    p.dovelas(0, zs + .12, s, fl, .42, .66, n=13)
    fuera = kit.puntos_arco(s + .5, fl + .56, 16)
    pts = [(x, 0, z + zs + .14) for x, z in fuera]
    for a, b in zip(pts, pts[1:]):
        a, b = Vector(a), Vector(b)
        d = b - a
        M = T(*((a + b) / 2)) @ d.to_track_quat("X", "Z").to_matrix().to_4x4()
        p.caja((0, 0, 0), (d.length + .03, .8, .1), bisel=.028, M=M)
    interior = kit.puntos_arco(s - .03, fl - .03, 20)
    for y in (.345, -.345):
        p.tubo([(x, y * .97, z + zs + .12) for x, z in interior], .024, seg=4, mat="emisivo_arcano")
    p.prisma([(-.2, 3.75), (0, 3.6), (.2, 3.75), (.26, 4.45), (0, 4.75), (-.26, 4.45)], -.44, .44, bisel=.05)
    for y in (1, -1):
        p.grabar(.34, .5, runas(1, -.15, .15, .36, p.rng), cara(0, y * .465, 4.15, y), grosor=.04,
                 mat_fondo="emisivo_arcano")
    p.marca("centro", (0, 0, 2.1))
    p.col_caja((0, 0, .08), (4, 1.7, .16))
    p.col_caja((0, 0, .23), (3.2, 1.2, .14))
    return p, {}


@pieza
def circulo_piedra():
    p = Pieza("circulo_piedra", 193)
    anillo(p, 1.35, 1.9, -.05, .055, 14, mat="losa", bisel=.022)
    anillo(p, .35, .62, -.05, .06, 6, mat="losa", bisel=.022, giro=.2)
    anillo(p, 1.23, 1.29, -.05, .035, 20, mat="emisivo_arcano", bisel=0, junta=0)
    for i in range(7):
        a = i * math.tau / 7 + .2
        h = p.rng.uniform(.85, 1.35)
        m = R(a - PI / 2) @ T(0, 1.65, 0) @ R(p.rng.uniform(-.07, .07), "Y") @ R(p.rng.uniform(-.03, .09), "X")
        p.prisma([(-.21, .03), (.21, .03), (.17, h * .75), (.04, h), (-.15, h * .86)], -.11, .11, bisel=.04,
                 jit=.025, M=m)
        p.grabar(.2, h * .5, runas(1, -.1, .1, .22, p.rng), m @ cara(0, -.14, h * .45, -1), grosor=.05,
                 mat_fondo="emisivo_arcano", ancho_t=.026)
        q = R(a - PI / 2) @ Vector((0, 1.65, .45))
        p.col_caja(q, (.45, .45, .9))
    p.marca("centro", (0, 0, .1))
    return p, {}


@pieza
def columna_ritual():
    p = Pieza("columna_ritual", 197)
    p.caja((0, 0, .12), (1.1, 1.1, .24), bisel=.05, astillas=.8, desorden=.012)
    p.caja((0, 0, .34), (.82, .82, .22), bisel=.045, astillas=.5)
    for k in range(4):
        m = R(k * PI / 2)
        cont = [(-.3, -1.05), (.3, -1.05), (.2, 1.05), (-.2, 1.05)]
        trazos = [[(x * .22, y * .3 + c) for x, y in l] for c in (-.62, -.12, .4)
                  for l in p.rng.choice(_RUNAS)]
        p.grabar(0, 0, trazos + [[(0, .7), (0, .95)]], m @ T(0, .25, 1.5) @ R(.047, "X") @ R(PI) @ R(PI / 2, "X"),
                 grosor=.06, ancho_t=.032, mat_fondo="emisivo_arcano", contorno=cont)
    p.torno([(.33, .45), (.23, 2.55)], seg=4, M=R(PI / 4), jit=0)
    p.caja((0, 0, 2.6), (.52, .52, .12), bisel=.035)
    for k in range(4):  # garras que sostienen el cristal
        m = R(k * PI / 2 + PI / 4)
        p.tubo([m @ Vector(c) for c in ((.22, 0, 2.62), (.3, 0, 2.82), (.22, 0, 3.05), (.11, 0, 3.12))],
               [.04, .034, .022, .006], seg=5, mat="hierro")
    p.torno([(.001, 2.68), (.14, 2.88), (.001, 3.28)], seg=5, mat="emisivo_arcano", jit=.012)
    for z in (.62, 2.35):
        r = .33 - (z - .45) / 2.1 * .1 + .02
        p.tubo([(r * math.cos(t), r * math.sin(t), z) for t in [PI / 4 + i * PI / 2 for i in range(4)]], .028,
               seg=5, cerrado=True)
    p.marca("luz", (0, 0, 2.95))
    p.col_caja((0, 0, 1.4), (.7, .7, 2.8))
    return p, {}


# ------------------------------------------------------------------ construcción y salida
def construir(nombre):
    kit.reset()
    p, kw = PIEZAS[nombre]()
    obj = p.listo(**kw)
    kit.exportar(obj, SALIDA)
    tris = p.tris()
    print(f"TRIS {nombre} {tris}", flush=True)
    return tris


def _traer(nombre, pos=(0, 0, 0), giro=0.0):
    o = kit.importar(os.path.join(SALIDA, nombre + ".glb"))
    o.rotation_mode = "XYZ"
    o.location = pos
    o.rotation_euler = (0, 0, giro)
    return o


def hoja(png, nombres, columnas=None, muestras=24, res=(1400, 900)):
    kit.reset()
    columnas = columnas or math.ceil(math.sqrt(len(nombres) * 1.6))
    objs = []
    for n in nombres:
        o = _traer(n)
        objs.append(o)
    bpy.context.view_layer.update()
    cajas = []
    for o in objs:
        pts = [o.matrix_world @ Vector(c) for c in o.bound_box]
        cajas.append(([min(q[i] for q in pts) for i in range(3)], [max(q[i] for q in pts) for i in range(3)]))
    cw = max(b[0] - a[0] for a, b in cajas) * 1.12 + .1
    ch = max(b[1] - a[1] + (b[2] - a[2]) * .8 for a, b in cajas) + .2
    for i, (o, (a, b)) in enumerate(zip(objs, cajas)):
        o.location = ((i % columnas) * cw - (a[0] + b[0]) / 2, -(i // columnas) * ch - (a[1] + b[1]) / 2, -a[2])
    _luces_frente()
    kit.preview(objs, png, res=res, muestras=muestras, vista=(.25, 1.0, .75), lente=80, luces=False)


def _luces_frente():
    kit.luz("SUN", (8, 10, 11), "ffd0a0", 4.5, mira=(0, 0, 0))
    kit.luz("SUN", (-9, 2, 5), "6f9dff", 2.6, mira=(0, 0, 0))


def rincon(png):
    """Esquina armada: 2 muros, pisos, pilar y maniquí de 1.8 m."""
    kit.reset()
    objs = [_traer("muro", (0, -2, 0)), _traer("muro", (4, -2, 0)), _traer("muro", (-2, 0, 0), -PI / 2)]
    objs += [_traer("piso_a", (0, 0, 0)), _traer("piso_a", (4, 0, 0), PI / 2)]
    objs += [_traer("esquina", (-2, -2, 0)), _traer("pilar", (2, -2, 0))]
    kit.persona((.6, -.7, 0))
    _luces_frente()
    kit.preview(objs, png, cam=((4.6, 6.6, 2.5), (.3, -1.4, 2.0), 30), luces=False, suelo=False)


def sala(png, muestras=56, res=(1400, 860)):
    """Sala 3×3 celdas abierta hacia la cámara."""
    kit.reset()
    objs = []
    t = lambda n, pos, g=0.0: objs.append(_traer(n, pos, g))
    pisos = [["piso_b", "piso_a", "piso_roto"], ["piso_a", "piso_runas", "piso_a"], ["piso_a", "piso_b", "piso_a"]]
    for j in range(3):
        for i in range(3):
            t(pisos[j][i], (4 * i - 4, 4 * j - 4, 0), (i * j % 4) * PI / 2)
            t("techo_boveda", (4 * i - 4, 4 * j - 4, 0))
    for i, n in enumerate(("muro_arco_ciego", "muro_puerta", "muro")):
        t(n, (4 * i - 4, -6, 0))
    for j, (a, b) in enumerate((("muro", "muro_danado"), ("muro_arco_ciego", "muro_arco_ciego"), ("muro", "muro"))):
        t(a, (-6, 4 * j - 4, 0), -PI / 2)
        t(b, (6, 4 * j - 4, 0), PI / 2)
    for x, y in ((-6, -6), (6, -6), (-6, 6), (6, 6)):
        t("esquina", (x, y, 0))
    for x in (-2, 2):
        for y in (-2, 2):
            t("pilar", (x, y, 0))
    t("puerta_hoja", (-1.2, -6, 0), -.0)
    t("trono", (-4, -4.3, 0), .5)
    t("estatua_guardian", (-2.0, -5.1, 0))
    t("estatua_llorona", (2.0, -5.1, 0))
    t("altar", (0, -3.3, 0))
    t("brasero", (-2.9, -1.1, 0))
    t("brasero", (2.9, -1.1, 0))
    t("sarcofago", (4.4, -.2, 0), PI / 2)
    t("sarcofago_tapa", (4.55, -.1, .9), PI / 2 + .12)
    t("estante", (-5.45, -.2, 0), -PI / 2)
    t("cofre", (3.6, -4.6, 0), -.5)
    t("cofre_tapa", (3.6, -4.6, 0), -.5)
    objs[-1].location = objs[-2].matrix_world.translation + R(-.5) @ Vector((0, -.36, .55))
    t("candelabro", (-1.7, -2.6, 0))
    t("urna", (5.2, -4.8, 0))
    t("urna", (4.8, -5.3, 0), 1.0)
    t("escombros", (4.8, 3.2, 0), .7)
    t("calaveras", (2.6, -1.9, 0), 1.2)
    t("huesos", (-3.8, 2.0, 0), .4)
    t("losa_tumba", (-4.3, -.4, .0), PI / 2)
    t("velas", (-2.55, -1.85, 0))
    for x in (-2.35, 2.35):
        t("estandarte", (x, -5.68, 4.2))
    antorchas = [(-5.68, -2.2, -PI / 2), (-5.68, 2.2, -PI / 2), (5.68, -2.2, PI / 2), (5.68, 2.2, PI / 2)]
    for x, y, g in antorchas:
        t("antorcha", (x, y, 2.2), g)
        d = R(g) @ Vector((0, .55, .75))
        kit.luz("POINT", (x + d.x, y + d.y, 2.2 + d.z), "ff8a3a", 110, radio=.08)
    t("cadena", (1.0, -1.0, 4.7))
    t("jaula", (-4.6, 3.0, 4.4))
    for x in (-2.9, 2.9):
        kit.luz("POINT", (x, -1.1, 1.7), "ff7a1a", 130, radio=.2)
    kit.luz("POINT", (0, 0, 1.0), "ff2fb3", 25)
    kit.luz("AREA", (0, 8.5, 4.0), "7f9cff", 260, mira=(0, 0, 1)).data.size = 5
    kit.luz("POINT", (0, -3.6, 3.6), "8fb0ff", 90, radio=.4)
    kit.preview(objs, png, cam=((2.0, 7.4, 2.35), (-.35, -3.0, 1.9), 20), luces=False, suelo=False,
                muestras=muestras, res=res, exposicion=.25)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--hoja"]:
        hoja(a[1], a[2:])
    elif a[:1] == ["--rincon"]:
        rincon(a[1])
    elif a[:1] == ["--sala"]:
        sala(a[1])
    else:
        tabla = {n: construir(n) for n in (a or PIEZAS)}
        print("TOTAL", len(tabla), "piezas,", sum(tabla.values()), "tris")
