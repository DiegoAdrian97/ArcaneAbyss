"""Hitos del mundo abierto: lo grande y propio de cada zona, que se reconoce de lejos.

    /home/claude/bl/bin/python tools/arte/mundo.py [nombres...]   (sin nombres: todo)

Sale a assets/models/env/mundo/. Mismas herramientas y ejes que objetos.py (Y arriba, -Z al frente).
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import objetos as o  # noqa: E402
from objetos import G, PI, TAU, aro, bola, caja, kit, palo, placa, torno, vara  # noqa: E402
from kit import R, T, Pieza, Vector, sd_capsula, sd_elipsoide, sd_esfera, sd_resta, sd_union  # noqa: E402

DIR = os.path.join(kit.RAIZ, "assets/models/env/mundo")
PIEZAS = {}


def hito(ao=1.2, musgo=0.0, suelo=0.0):
    def deco(fn):
        PIEZAS[fn.__name__] = (fn, ao, musgo, suelo)
        return fn
    return deco


def tope(p, c, d, giro=0.0):
    p.col_caja((0, 0, 0), (d[0], d[2], d[1]), M=T(*G(*c)) @ R(giro))


def poste(p, a, b, r):
    """Choque de una barra inclinada."""
    a, b = Vector(G(*a)), Vector(G(*b))
    d = (b - a).normalized()
    u = d.orthogonal().normalized()
    v = d.cross(u)
    p.col_convexa([q + (u * math.cos(t) + v * math.sin(t)) * r for q in (a, b) for t in [TAU * i / 6 for i in range(6)]])


def prisma_cristal(p, base, punta, r, mat="cristal", lados=6, choque=True):
    """Cristal tallado: fuste de lados planos que se ensancha apenas y termina en punta corrida."""
    base, punta = Vector(base), Vector(punta)
    eje = punta - base
    largo = eje.length
    quat = Vector(G(*eje)).to_track_quat("Z", "X").to_matrix().to_4x4()
    perfil = [(r * .82, -largo * .04), (r * .95, largo * .12), (r, largo * .45), (r * .9, largo * .74), (r * .34, largo * .92), (.01, largo)]
    p.torno(perfil, seg=lados, mat=mat, M=T(*G(*base)) @ quat, jit=r * .05, cantos=False)
    if choque:
        poste(p, base, base + eje * .8, r * .9)


def rampa(n):
    return [i / (n - 1) for i in range(n)]


# ------------------------------------------------------------------ Desierto de Cristal
@hito()
def aguja_colosal(p):
    prisma_cristal(p, (0, -1.5, 0), (2.2, 30, -1.4), 2.7)
    prisma_cristal(p, (2.4, -1.2, 1.2), (8.5, 18.5, 4.2), 1.6)
    prisma_cristal(p, (-2.5, -1, .4), (-7.5, 15, 3.0), 1.5)
    prisma_cristal(p, (-.6, -1, -2.6), (-3.2, 20.5, -7.5), 1.45)
    for i in range(15):
        a = i * 2.4
        d = 2.8 + p.rng.random() * 3.4
        h = p.rng.uniform(1.4, 6.5) * (1.2 - d / 9)
        b = (math.cos(a) * d, -.6, math.sin(a) * d)
        prisma_cristal(p, b, (b[0] * 1.35, h, b[2] * 1.35), h * .13 + .16, choque=h > 2.5)
    for i in range(9):
        a = i * .7
        bola(p, (math.cos(a) * 3.6, .1, math.sin(a) * 3.6), p.rng.uniform(.7, 1.4), "roca", escala=(1.3, .7, 1.1), ruido=.12)


@hito()
def costillar(p):
    """Un titán a medio enterrar: espinazo, siete pares de costillas y la calavera."""
    lomo = [(math.sin(t * 2.6) * .8, 1.2 + math.sin(t * PI) * 3.6, -9 + 18 * t) for t in rampa(15)]
    palo(p, lomo, [.34 + .3 * math.sin(t * PI) for t in rampa(15)], "hueso", 9)
    for i in range(1, 14):  # apófisis
        c = Vector(lomo[i])
        vara(p, c, c + Vector((0, 1.05, .35)), .26, .07, "hueso", seg=5, n=3)
    for k in range(7):
        t = .16 + k * .115
        c = Vector(lomo[round(t * 14)])
        abre = 4.6 * math.sin(t * PI) ** .6
        for s in (-1, 1):
            if (k, s) in ((2, 1), (5, -1)):  # rotas
                pts = [(c.x + s * abre * u, c.y + .5 * math.sin(u * PI), c.z) for u in rampa(5)][:4]
                palo(p, pts, [.3, .27, .2, .1], "hueso", 7)
                continue
            pts = [(c.x + s * abre * math.sin(u * 2.5) * 1.05, c.y + .6 * math.sin(u * PI) - (c.y + 1.0) * u ** 1.7, c.z + .9 * u) for u in rampa(11)]
            palo(p, pts, [.3 - .17 * u for u in rampa(11)], "hueso", 7)
            poste(p, pts[5], pts[9], .3)
    f = sd_union(sd_elipsoide(G(.6, 1.5, -12.4), (1.75, 2.3, 1.45)), sd_elipsoide(G(.6, .8, -14.6), (1.05, 1.7, .8)), k=.6)
    for s in (-1, 1):
        f = sd_resta(f, sd_esfera(G(.6 + s * .95, 1.75, -13.9), .62), k=.15)
        cuerno = [(.6 + s * (1.2 + 2.3 * math.sin(u * 1.7)), 2.3 + 2.1 * u - .5 * u * u, -12 + 1.8 * u) for u in rampa(9)]
        palo(p, cuerno, [.5 * (1 - u) + .05 for u in rampa(9)], "hueso", 8)
    p.sdf(f, (-3, 10, -1.5), (4, 18, 4), .17, 1500, "hueso")
    tope(p, (.6, 1.3, -13), (3.4, 2.8, 4.6))
    poste(p, lomo[3], lomo[7], .55)
    poste(p, lomo[7], lomo[11], .55)


# ------------------------------------------------------------------ Cumbres Eternas
@hito()
def campanario(p):
    """Cuatro pilares de piedra helada con la campana que nadie toca."""
    torno(p, [(4.6, -.8), (4.6, .25), (4.35, .4), (4.1, .42), (4.0, .7)], "piedra_sillar", seg=20, jit=.03)
    for sx in (-1, 1):
        for sz in (-1, 1):
            x, z = sx * 2.4, sz * 2.4
            for i in range(9):
                caja(p, (x * (1 - i * .012), 1.1 + i * .82, z * (1 - i * .012)), (1.05 - i * .03, .8, 1.05 - i * .03), "piedra_sillar", bisel=.05, desorden=.03, astillas=.7)
            tope(p, (x, 4.2, z), (1.1, 7.6, 1.1))
            for j in range(4):
                a = (x + p.rng.uniform(-.4, .4), 7.6, z + p.rng.uniform(-.4, .4))
                vara(p, a, (a[0], 7.6 - p.rng.uniform(.8, 2.2), a[2]), .13, .01, "hielo", seg=5, n=4)
    for s in (-1, 1):
        caja(p, (0, 8.55, s * 2.2), (5.8, .55, .75), "madera_viga", bisel=.04)
        caja(p, (s * 2.2, 8.98, 0), (.7, .5, 5.6), "madera_viga", bisel=.04)
    caja(p, (0, 9.35, 0), (5.0, .5, .55), "madera_viga", bisel=.04)
    for k in range(5):  # techo a cuatro aguas, escalonado, con nieve encima
        r = 3.9 - k * .78
        torno(p, [(r, 9.4 + k * .72), (r * .97, 9.65 + k * .72), (r - .75, 10.05 + k * .72)], "pizarra_azul" if k % 2 else "teja", seg=4, rot=R(PI / 4), jit=.03)
    torno(p, [(.14, 12.7), (.2, 13.1), (.05, 14.6)], "bronce", seg=8)
    torno(p, [(1.25, 5.35), (1.32, 5.5), (1.12, 5.8), (.86, 6.6), (.76, 7.5), (.6, 7.95), (.22, 8.2), (.2, 8.7)], "bronce", seg=22, jit=.004)
    torno(p, [(1.05, 5.4), (.6, 7.6), (.05, 7.8)], "bronce", seg=16, tapas=False)
    vara(p, (0, 7.6, 0), (0, 5.2, 0), .06, .07, "hierro")
    bola(p, (0, 5.15, 0), .2, "hierro", ruido=.02)


@hito()
def altar_hielo(p):
    torno(p, [(3.4, -.6), (3.4, .2), (3.2, .3), (2.9, .32), (2.9, .5), (2.7, .58)], "piedra_sillar", seg=18, jit=.03)
    caja(p, (0, 1.0, 0), (2.4, .9, 1.25), "piedra_tallada", bisel=.06, astillas=1)
    caja(p, (0, 1.55, 0), (2.8, .22, 1.6), "piedra_tallada", bisel=.05, astillas=1)
    tope(p, (0, .85, 0), (2.8, 1.7, 1.6))
    for i in range(13):  # el hielo creció alrededor como una corona, más alto atrás
        a = PI * .5 + (i - 6) * .36
        h = 2.6 + 4.2 * math.exp(-((i - 6) / 3.2) ** 2)
        b = (math.cos(a) * 3.1, -.4, math.sin(a) * 3.1)
        prisma_cristal(p, b, (b[0] * 1.12 + p.rng.uniform(-.3, .3), h, b[2] * 1.12), .42 + h * .045, mat="hielo", lados=5)
    for i in range(5):
        torno(p, [(.05, 0), (.055, .16 + i % 3 * .05), (.02, .2 + i % 3 * .05)], "cera", c=(-.9 + i * .42, 1.66, .35 - i % 2 * .5), seg=8)


@hito(musgo=.2)
def boca_gruta(p):
    """Peñasco hueco: se entra, y al fondo hay algo guardado."""
    f = sd_union(sd_elipsoide(G(0, 1.6, 0), (6.2, 5.6, 4.4)), sd_elipsoide(G(-4.2, .8, 1.2), (3.2, 3.6, 2.8)), sd_elipsoide(G(4.4, 1.0, .6), (2.9, 3.8, 3.4)), sd_elipsoide(G(1.2, 4.2, 1.6), (3.0, 2.6, 2.6)), k=1.0)
    rng = p.rng
    fases = [(rng.uniform(.5, 1.5), rng.uniform(.5, 1.5), rng.uniform(.5, 1.5), rng.random() * 6) for _ in range(6)]
    import numpy as np

    def rugoso(q):
        d = f(q)
        for i, (a, b, c, h) in enumerate(fases):
            d = d + .16 / (1 + i * .3) * np.sin(q[:, 0] * a * (1 + i * .5) + q[:, 1] * b * (1 + i * .4) + q[:, 2] * c * (1 + i * .6) + h)
        return d
    hueco = sd_union(sd_capsula(G(0, 1.3, -8), G(0, 1.3, 1.6), 2.0, 2.3), sd_elipsoide(G(0, 1.2, 1.8), (3.0, 2.6, 2.5)), k=.5)
    p.sdf(sd_resta(rugoso, hueco, k=.4), (-8.2, -7, -1.4), (8.2, 7, 7.6), .3, 4200, "roca")
    for s in (-1, 1):
        tope(p, (s * 4.4, 1.6, -.4), (3.6, 5, 8.4))
    tope(p, (0, 1.8, 5.1), (6.4, 5, 1.6))
    tope(p, (0, 4.7, .4), (7, 1.6, 8))
    for i in range(16):
        a, r = rng.random() * TAU, rng.random() * 2.1
        x, z = math.cos(a) * r, 1 + math.sin(a) * r * .9
        vara(p, (x, 3.75, z), (x, 3.75 - rng.uniform(.4, 1.3), z), .13, .015, "roca", seg=5, n=3)


# ------------------------------------------------------------------ Pantano de las Almas / Marjal
@hito(musgo=.5)
def arbol_ahorcado(p):
    """El árbol de las jaulas: tronco hueco, ramas que se abren y lo que cuelga de ellas."""
    tronco = [(0, -.6, 0), (.25, 1.4, .1), (-.2, 3.4, .25), (.3, 5.6, -.1), (.1, 7.6, .2)]
    palo(p, tronco, [1.5, 1.05, .85, .7, .5], "corteza_muerta", 11)
    tope(p, (0, 3, 0), (1.7, 7, 1.7))
    for i in range(7):  # raíces
        a = i * TAU / 7 + p.rng.uniform(-.2, .2)
        r = p.rng.uniform(2.6, 3.8)
        palo(p, [(math.cos(a) * .7, 1.1, math.sin(a) * .7), (math.cos(a) * 1.5, .5, math.sin(a) * 1.5), (math.cos(a + .2) * r, -.25, math.sin(a + .2) * r)], [.42, .3, .08], "corteza_muerta", 7)
    puntas = []
    for i in range(8):
        a = i * 2.4 + .3
        y0 = 4.4 + i * .44
        l = 5.4 - i * .32
        pts = [(math.cos(a + .16 * math.sin(u * 5)) * l * u, y0 + 2.3 * u - 1.5 * u * u + .15 * math.sin(u * 9), math.sin(a + .16 * math.sin(u * 5)) * l * u) for u in rampa(8)]
        palo(p, pts, [.36 * (1 - u) + .045 for u in rampa(8)], "corteza_muerta", 6)
        puntas.append(pts)
        for u in (4, 6):
            q = Vector(pts[u])
            d = Vector((math.cos(a + 1.1), .5, math.sin(a + 1.1))) * p.rng.uniform(.9, 1.7)
            vara(p, q, q + d, .1, .015, "corteza_muerta", seg=4, n=5, curva=.15)
    for i in (0, 2, 3, 5):  # jaulas
        x, y, z = puntas[i][6]
        baja = p.rng.uniform(1.3, 2.3)
        p.cadena(G(x, y, z), G(x, y - baja, z), eslabon=.2, grosor=.025)
        y -= baja
        torno(p, [(.05, 0), (.4, -.12), (.42, -.2)], "hierro", c=(x, y, z), seg=10)
        for k in range(9):
            b = TAU * k / 9
            palo(p, [(x + math.cos(b) * .4, y - .18, z + math.sin(b) * .4), (x + math.cos(b) * .52, y - .8, z + math.sin(b) * .52), (x + math.cos(b) * .42, y - 1.5, z + math.sin(b) * .42)], .02, "hierro", 4)
        torno(p, [(.46, -1.56), (.46, -1.5)], "hierro", c=(x, y, z), seg=10)
        bola(p, (x + .05, y - 1.32, z), .16, "hueso", ruido=.08)


def _casco(p, largo, manga, puntal, mat, cuadernas, tablas=6, roto=()):
    """Casco de tablas curvas con quilla a lo largo de Z."""
    def borde(u, k):  # u: proa-popa -1..1; k: 0 quilla .. 1 borda
        cierre = max(0.0, 1 - abs(u) ** 2.4)
        return manga * cierre * math.sin(min(1, k + .06) * PI / 2) ** .8, puntal * k ** 1.25 + .28 * puntal * abs(u) ** 3
    for s in (-1, 1):
        for k in range(tablas):
            a, b = (k + .5) / tablas, .5 / tablas
            tramo = [u for u in [-1 + 2 * i / 12 for i in range(13)]]
            if (s, k) in roto:
                tramo = tramo[:p.rng.randrange(4, 8)]
            pts = []
            for u in tramo:
                x, y = borde(u, a)
                pts.append((s * x, y, u * largo / 2))
            for q, w in zip(pts, pts[1:]):
                p.viga(G(*q), G(*w), .05 + .02 * (k % 2), puntal / tablas * 1.35, bisel=0, astillas=0, mat=mat)
    for i in range(cuadernas):
        u = -.82 + 1.64 * i / (cuadernas - 1)
        izq = [(-borde(u, k)[0] * .97, borde(u, k)[1], u * largo / 2) for k in (1, .7, .4, .15)]
        palo(p, izq + [(-x, y, z) for x, y, z in reversed(izq)], .055 * (puntal ** .5), "madera_viga", 5)
    palo(p, [(0, borde(u, 0)[1] - .03, u * largo / 2 * 1.02) for u in [-1 + 2 * i / 10 for i in range(11)]], .07 * puntal ** .5, "madera_viga", 6)


@hito(ao=.5, musgo=.8)
def barca(p):
    _casco(p, 4.6, .82, .68, "madera_tabla", 6, tablas=4)
    for z in (-.9, .7):
        caja(p, (0, .44, z), (1.4, .05, .3), "madera_tabla")
    vara(p, (-.5, .62, -1.5), (.75, .8, 1.5), .03, .035, "madera_viga")
    tope(p, (0, .35, 0), (1.5, .7, 3.6))


@hito(musgo=.5)
def navio(p):
    """Un barco partido, tumbado sobre un costado. Se puede entrar por la herida."""
    _casco(p, 20, 3.5, 4.6, "madera_tabla", 11, tablas=9, roto={(1, 3), (1, 4), (1, 5), (1, 6), (-1, 7)})
    for i in range(9):  # cubierta con faltantes
        z = -7.6 + i * 1.75
        for x in range(-3, 4):
            if p.rng.random() < .62 and abs(x) < 3.4 * (1 - abs(z / 10) ** 2.4):
                caja(p, (x * .82, 3.5, z), (.76, .09, 1.66), "madera_tabla", desorden=.03)
    vara(p, (0, .4, -1.5), (.4, 12.5, -2.2), .34, .2, "madera_viga", seg=9, n=8)
    vara(p, (.2, .4, 4.5), (-.2, 7.2, 5.1), .3, .24, "madera_viga", seg=9, n=6)
    vara(p, (-3.6, 9.2, -2.1), (4.0, 9.7, -1.9), .14, .12, "madera_viga", seg=7)
    p.tela(G(.2, 9.35, -2.0), 6.4, 4.8, pliegues=3, fondo=.4, mat="tela")
    for s in (-1, 1):
        p.cadena(G(s * 3.4, 4.3, -2), G(.35, 11.8, -2.2), eslabon=.3, grosor=.03)
    for i in range(6):
        bola(p, (p.rng.uniform(-4, 4), .1, p.rng.uniform(-8, 9)), p.rng.uniform(.4, .9), "roca", escala=(1.3, .6, 1), ruido=.12)
    tope(p, (-2.7, 1.9, 0), (.5, 4.2, 13))
    tope(p, (2.7, 1.9, -4.5), (.5, 4.2, 5))
    tope(p, (0, 2.6, 9.2), (2.4, 5, 1.4))
    tope(p, (0, 2.6, -9.2), (2.4, 5, 1.4))
    poste(p, (0, .4, -1.5), (.4, 12, -2.2), .35)


# ------------------------------------------------------------------ Reino Sumergido
@hito(musgo=.7)
def cupula_rota(p):
    """Templo redondo: doce columnas, anillo y media cúpula en pie."""
    torno(p, [(9.6, -.9), (9.6, .1), (9.3, .22), (8.9, .24), (8.9, .5), (8.6, .6)], "marmol_aguja", seg=36, jit=.02)
    for i in range(12):
        a = TAU * (i + .5) / 12
        x, z = math.cos(a) * 7.6, math.sin(a) * 7.6
        alto = 6.2 if i not in (2, 3, 9) else (2.1, 3.4, 1.4)[(2, 3, 9).index(i)]
        torno(p, [(.78, .6), (.78, .85), (.62, .95), (.55, 1.1), (.5, alto - .3), (.52, alto)], "marmol_aguja", c=(x, 0, z), estrias=9, rango_estrias=(1.1, alto - .1), prof=.035)
        tope(p, (x, .6 + alto / 2, z), (1.1, alto, 1.1), -a)
        if alto > 6:
            caja(p, (0, 0, 0), (1.5, .4, 1.5), "marmol_aguja", bisel=.05, M=T(*G(x, 6.4, z)) @ R(-a))
    vivos = [i for i in range(12) if i not in (2, 3)]
    for i in vivos:
        if (i + 1) % 12 in (2, 3) or i == 9 or i == 8:
            continue
        a = TAU * (i + 1) / 12
        caja(p, (0, 0, 0), (1.35, .8, 4.1), "marmol_aguja", bisel=.05, desorden=.03, astillas=1, M=T(*G(math.cos(a) * 7.6, 7.0, math.sin(a) * 7.6)) @ R(-a))
    for k in range(7):  # nervios de bronce
        a = TAU * (4.5 + k * .82) / 12
        palo(p, [(math.cos(a) * 7.6 * math.cos(u * 1.45), 7.3 + 6.4 * math.sin(u * 1.45), math.sin(a) * 7.6 * math.cos(u * 1.45)) for u in rampa(9)], .16, "bronce", 6)
    for fila in range(5):  # y los paños que quedan entre ellos
        for k in range(20):
            a = TAU * (4.5 + k * .25) / 12
            if p.rng.random() < .14 + fila * .1:
                continue
            u0, u1 = fila * .27, fila * .27 + .262
            am, um = a + TAU * .125 / 12, (u0 + u1) / 2
            c = (math.cos(am) * 7.55 * math.cos(um), 7.3 + 6.35 * math.sin(um), math.sin(am) * 7.55 * math.cos(um))
            M = T(*G(*c)) @ R(-am) @ R(-um, "Y")
            caja(p, (0, 0, 0), (.22, 1.8, 1.0 * math.cos(um) + .1), "marmol_aguja", bisel=0, desorden=.03, M=M)
    aro(p, (0, .66, 0), 4.2, .09, "bronce", n=32)
    torno(p, [(1.4, .6), (1.4, .9), (1.0, 1.0), (.9, 1.35), (1.15, 1.45), (1.2, 1.6)], "marmol_aguja", seg=16)


@hito(musgo=.9)
def columna_coral(p):
    torno(p, [(1.1, -.6), (1.1, .2), (.9, .32), (.78, .5), (.72, 6.6), (.76, 6.8), (.98, 7.05), (1.15, 7.2), (1.15, 7.55)], "marmol_aguja", estrias=12, rango_estrias=(.5, 6.7), prof=.05, jit=.01)
    tope(p, (0, 3.6, 0), (1.6, 7.6, 1.6))
    for i in range(9):  # coral trepando
        a = i * 2.4
        y = .3 + i * .62
        q = Vector((math.cos(a) * .72, y, math.sin(a) * .72))
        d = Vector((math.cos(a), .7, math.sin(a)))
        vara(p, q, q + d * p.rng.uniform(.6, 1.2), .12, .04, "coral", seg=6, n=5, curva=.12)
        for s in (-1, 1):
            m = q + d * .45
            vara(p, m, m + Vector((d.x - s * d.z, .9, d.z + s * d.x)) * p.rng.uniform(.3, .55), .07, .025, "coral", seg=5, n=3)


@hito(musgo=.5)
def ofrenda_mar(p):
    """Valva gigante abierta con su perla sobre un zócalo."""
    torno(p, [(2.9, -.6), (2.9, .2), (2.7, .3), (2.4, .32), (2.4, .55), (2.2, .6)], "marmol_aguja", seg=10, jit=.03)
    tope(p, (0, .3, 0), (4.4, .6, 4.4))
    for tapa in (0, 1):
        for i in range(13):  # nervaduras en abanico
            a = PI * (.08 + .84 * i / 12)
            pts = []
            for u in rampa(6):
                r = 2.05 * u
                hondo = .55 * math.sin(u * PI) + .1
                x, z = math.cos(a) * r, .9 - math.sin(a) * r
                if tapa:
                    pts.append((x, .85 + math.sin(a) * r * .93 + .1, 1.05 + hondo * .6 - .25 * u))
                else:
                    pts.append((x, .95 - hondo * .55 + .16 * u, z))
            palo(p, pts, [.09, .17, .23, .26, .27, .2], "hueso", 6)
    bola(p, (0, 1.25, -.1), .52, "marmol_aguja", ruido=0.0, sub=3)
    for i in range(6):
        a = i * TAU / 6 + .3
        vara(p, (math.cos(a) * 2.4, .5, math.sin(a) * 2.4), (math.cos(a) * 2.7, p.rng.uniform(1.2, 2.1), math.sin(a) * 2.7), .12, .03, "coral", n=5, curva=.15)


# ------------------------------------------------------------------ Archipiélago Celestial
@hito()
def arco_celeste(p):
    """Anillo partido de mármol y oro, de pie, que apunta al cielo."""
    n = 22
    for i in range(n):
        if i in (3, 4, 12):
            continue
        a = -PI * .42 + TAU * .93 * i / n
        r = 7.6 + (.35 if i in (2, 5, 13) else 0)
        M = T(*G(math.cos(a) * r, 7.4 + math.sin(a) * r, 0)) @ R(-a, "Y")
        caja(p, (0, 0, 0), (1.35, 2.1, 1.5), "marmol_aguja", bisel=.06, desorden=.03, astillas=.8, M=M)
        if i % 2 == 0:
            caja(p, (0, 0, 0), (1.5, .35, 1.66), "oro", bisel=.04, M=M)
    torno(p, [(4.4, -.7), (4.4, .1), (4.1, .25), (3.7, .28), (3.7, .55), (3.4, .65)], "marmol_aguja", seg=24, jit=.02)
    tope(p, (0, .1, 0), (6.4, 1.0, 6.4))
    for s in (-1, 1):
        tope(p, (s * 6.6, 5.4, 0), (1.9, 5, 1.6))
    torno(p, [(.02, -1.1), (.55, 0), (.02, 1.1)], "cristal", c=(0, 7.4, 0), seg=6, cantos=False)
    aro(p, (0, 7.4, 0), 1.5, .07, "oro", plano="xy", n=28)
    aro(p, (0, 7.4, 0), 1.2, .05, "oro", plano="yz", n=24)


@hito()
def espejo(p):
    """Espejo de pie, más alto que un hombre: marco de oro y hielo pulido."""
    torno(p, [(1.1, -.4), (1.1, .15), (.95, .25), (.6, .3), (.5, .5)], "marmol_aguja", seg=12)
    borde = [(.95 * math.cos(t) * (1 + .06 * math.cos(6 * t)), 2.45 + 1.95 * math.sin(t)) for t in [TAU * i / 32 for i in range(32)]]
    palo(p, [(x, y, 0) for x, y in borde], .1, "oro", 7, cerrado=True)
    placa(p, [(x * .97, y * .985 + .035) for x, y in borde], 0, .05, "hielo")
    for i in range(7):
        a = PI * (.1 + .8 * i / 6)
        q = Vector((.95 * math.cos(a), 2.45 + 1.95 * math.sin(a), 0))
        vara(p, q, q + Vector((math.cos(a), math.sin(a), 0)) * (.4 + .3 * math.sin(a)), .06, .008, "oro", seg=5, n=3)
    tope(p, (0, 2.3, 0), (2.0, 4.4, .3))


# ------------------------------------------------------------------ Tierras Calcinadas
@hito(suelo=-.5)
def fumarola(p):
    import numpy as np
    f = sd_capsula(G(0, -2, 0), G(0, 4.2, 0), 4.4, 1.5)
    h = sd_capsula(G(0, 2.4, 0), G(0, 7, 0), .75, 1.35)

    def roto(q):
        a = np.arctan2(q[:, 1], q[:, 0])
        return f(q) + .3 * np.sin(a * 5 + q[:, 2]) + .16 * np.sin(a * 11 + q[:, 2] * 2.3) + .12 * np.sin(q[:, 2] * 4)
    p.sdf(sd_resta(roto, h, k=.2), (-5.2, -5.2, -1), (5.2, 5.2, 6.6), .26, 2400, "obsidiana")
    torno(p, [(1.25, 0), (.02, .05)], "lava", c=(0, 3.9, 0), seg=14, jit=.05)
    for i in range(5):  # vetas encendidas que bajan
        a = i * TAU / 5 + .4
        pts = []
        for u in rampa(6):
            r = 1.62 + 2.6 * u
            pts.append((math.cos(a + .25 * math.sin(u * 5 + i)) * r, 4.9 - 4.9 * u, math.sin(a + .25 * math.sin(u * 5 + i)) * r))
        palo(p, pts, [.2, .15, .17, .12, .12, .05], "lava", 5)
    p.col_convexa([G(math.cos(t) * r, y, math.sin(t) * r) for r, y in ((4.0, -.5), (1.7, 5)) for t in [TAU * i / 8 for i in range(8)]])


@hito()
def forja_magma(p):
    """La forja de alguien enorme: yunque, crisol y el martillo clavado."""
    caja(p, (0, .5, 0), (3.6, 1.2, 2.4), "obsidiana", bisel=.1, astillas=1, desorden=.05)
    torno(p, [(1.15, 1.1), (.75, 1.5), (.7, 2.3), (1.1, 2.7)], "hierro", seg=8)
    caja(p, (0, 3.15, 0), (4.0, .95, 1.7), "hierro", bisel=.08)
    vara(p, (1.9, 3.2, 0), (4.1, 3.45, 0), .62, .1, "hierro", seg=9, n=5)
    tope(p, (0, 1.8, 0), (4.0, 3.7, 2.2))
    x, z = -5.2, 1.5
    torno(p, [(1.2, -.2), (1.7, .5), (1.95, 1.6), (2.05, 2.0), (1.8, 2.05), (1.7, 1.7)], "hierro", c=(x, 0, z), seg=18, tapas=False)
    torno(p, [(1.74, 1.72), (.02, 1.78)], "lava", c=(x, 0, z), seg=18, jit=.03)
    tope(p, (x, 1, z), (3.4, 2.2, 3.4))
    for i in range(3):
        a = i * TAU / 3
        vara(p, (x + math.cos(a) * 2.6, 0, z + math.sin(a) * 2.6), (x, 7.2, z), .16, .12, "hierro", seg=6)
    p.cadena(G(x, 7.0, z), G(x, 2.4, z), eslabon=.5, grosor=.07)
    vara(p, (5.6, -.2, 2.6), (4.6, 6.4, 2.0), .26, .2, "madera_viga", seg=8)
    caja(p, (0, 0, 0), (3.2, 1.7, 1.7), "hierro", bisel=.12, M=T(*G(5.55, .55, 2.6)) @ R(.16, "Y"))
    tope(p, (5.5, .7, 2.6), (3.2, 1.9, 1.8))


@hito(suelo=-.4)
def charco_lava(p):
    torno(p, [(4.6, -.1), (4.7, .04), (2.4, .1), (.02, .08)], "lava", seg=28, jit=.05)
    for i in range(30):
        a = i * TAU / 30
        r = 4.75 + p.rng.uniform(-.35, .5)
        bola(p, (math.cos(a) * r, p.rng.uniform(-.1, .15), math.sin(a) * r), p.rng.uniform(.45, 1.0), "obsidiana", escala=(1.2, .7, 1.1), ruido=.16)
    for i in range(7):  # costras que flotan
        a, r = i * 2.4, 1 + p.rng.random() * 2.6
        torno(p, [(p.rng.uniform(.4, .9), .06), (.3, .2)], "obsidiana", c=(math.cos(a) * r, 0, math.sin(a) * r), seg=6, jit=.1)


# ------------------------------------------------------------------ Dimensión del Vacío
@hito()
def obelisco_vacio(p):
    """Partido en tres tajadas que no se tocan; las runas siguen encendidas."""
    def tajo(y0, y1, r0, r1, dx, dz, giro):
        torno(p, [(r0, y0), (r1, y1)], "obsidiana", c=(dx, 0, dz), seg=4, rot=R(PI / 4 + giro), jit=.05)
        for i in range(4):
            a = giro + i * PI / 2
            r = (r0 + r1) / 2 * .72
            for k in range(2):
                y = y0 + (y1 - y0) * (.3 + .36 * k)
                q = Vector((dx + math.cos(-a) * r, y, dz + math.sin(-a) * r))
                lado = Vector((math.sin(a), 0, math.cos(a))) * .32
                palo(p, [q - lado, q + Vector((0, .38, 0)), q + lado, q - Vector((0, .34, 0))], .045, "runa", 4, cerrado=True)
    torno(p, [(3.0, -.5), (3.0, .3), (2.6, .5)], "obsidiana", seg=8, jit=.06)
    tajo(.5, 5.2, 1.9, 1.6, 0, 0, 0)
    tajo(5.9, 10.4, 1.56, 1.26, .35, -.2, .22)
    tajo(11.2, 14.4, 1.2, .9, -.25, .3, -.18)
    torno(p, [(.86, 15.0), (.02, 17.4)], "obsidiana", c=(.1, 0, 0), seg=4, rot=R(PI / 4 + .4), jit=.03)
    tope(p, (0, 5, 0), (2.7, 10.5, 2.7))
    for i in range(12):
        a = i * 2.4
        bola(p, (math.cos(a) * 2.6, 3 + i * .95, math.sin(a) * 2.6), p.rng.uniform(.12, .34), "obsidiana", ruido=.2, sub=1)


@hito()
def jaula_vacio(p):
    """Esfera de hierro abierta por un lado. Lo que tenía adentro ya no está."""
    c = Vector((0, 4.4, 0))
    for i in range(12):
        a = i * TAU / 12
        hasta = 1.0 if i not in (0, 1) else .34
        pts = [tuple(c + Vector((math.cos(a) * math.sin(u * PI) * 3.6, -math.cos(u * PI) * 3.6, math.sin(a) * math.sin(u * PI) * 3.6)) * (1 if hasta == 1 else 1 + u * .5)) for u in [hasta * k / 12 for k in range(13)]]
        palo(p, pts, .13, "hierro", 6)
    for y, r in ((-2.2, 2.86), (0, 3.62), (2.2, 2.86)):
        palo(p, [(math.cos(t) * r, 4.4 + y, math.sin(t) * r) for t in [.62 + (TAU - .72) * k / 22 for k in range(23)]], .16, "hierro", 6)
    torno(p, [(2.4, -.5), (2.4, .3), (1.6, .6), (1.2, 1.0)], "obsidiana", seg=8, jit=.05)
    tope(p, (0, .4, 0), (3.2, 1.2, 3.2))
    prisma_cristal(p, (0, 2.6, 0), (.2, 6.0, .1), .55, choque=False)
    for i in range(3):
        a = 1.2 + i * 2.0
        q = (math.cos(a) * 7, 0, math.sin(a) * 7)
        bola(p, q, .7, "obsidiana", ruido=.15)
        p.cadena(G(*q), G(*(c + Vector((math.cos(a), -.2, math.sin(a))) * 3.6)), eslabon=.45, grosor=.06, comba=.7)


@hito()
def ojo_vacio(p):
    """Un ojo de piedra sostenido por garras, que siempre mira al frente (-Z)."""
    c = (0, 5.2, 0)
    bola(p, c, 2.3, "marmol_aguja", ruido=.012, sub=3)
    torno(p, [(1.28, 0), (1.2, .12), (.75, .2)], "obsidiana", c=(0, 5.2, -2.0), seg=24, rot=R(PI / 2, "X"))
    torno(p, [(.95, .1), (.72, .24)], "runa", c=(0, 5.2, -2.08), seg=24, rot=R(PI / 2, "X"))
    torno(p, [(.55, .2), (.02, .34)], "obsidiana", c=(0, 5.2, -2.1), seg=16, rot=R(PI / 2, "X"))
    for s in (-1, 1):  # párpados
        pts = [(2.5 * math.cos(t), 5.2 + s * (.55 + 1.15 * math.sin(t)), -1.9 * math.sin(t) - .35) for t in [PI * k / 10 for k in range(11)]]
        palo(p, pts, [.12 + .3 * math.sin(PI * k / 10) for k in range(11)], "obsidiana", 7)
    for i in range(5):  # garras
        a = PI * .5 + (i - 2) * 1.02
        pts = [(math.cos(a) * r, y, math.sin(a) * r) for r, y in ((1.2, -.4), (2.5, 1.0), (3.3, 3.0), (3.15, 5.2), (2.3, 7.0), (1.2, 7.8))]
        palo(p, pts, [.75, .6, .48, .36, .22, .04], "obsidiana", 7)
    torno(p, [(2.6, -.6), (2.3, .3), (1.3, .9)], "obsidiana", seg=9, jit=.1)
    tope(p, (0, 3.6, .3), (4.2, 7.6, 4.0))


# ------------------------------------------------------------------ Valle y Agujas
@hito(ao=.5)
def tienda_lona(p):
    """Carpa de campaña de dos aguas, con la entrada recogida."""
    for z in (-1.6, 1.6):
        for s in (-1, 1):
            vara(p, (s * 1.45, -.15, z), (-s * .12, 2.25, z), .05, .04, "madera_viga", seg=6, n=4)
    vara(p, (0, 2.08, -1.85), (0, 2.08, 1.85), .05, .05, "madera_viga", seg=6, n=5)
    for s in (-1, 1):
        for i in range(8):  # paños con comba
            z = -1.55 + i * .443
            for k in range(4):
                a, b = k / 4, (k + 1) / 4
                hunde = [.13 * math.sin(u * PI) * (1 + .4 * math.sin(i * 1.7)) for u in (a, b)]
                q = Vector((s * 1.5 * a, 2.1 - 2.05 * a - hunde[0], z))
                w = Vector((s * 1.5 * b, 2.1 - 2.05 * b - hunde[1], z))
                p.viga(G(*q), G(*w), .45, .03, bisel=0, astillas=0, mat="tela")
        for z in (-1.7, 0, 1.7):
            vara(p, (s * 1.4, .25, z), (s * 2.3, .02, z * 1.1), .012, .012, "cuero", seg=4, n=2)
            vara(p, (s * 2.32, .22, z * 1.1), (s * 2.24, -.2, z * 1.1), .03, .02, "madera_viga", seg=5, n=2)
        placa(p, [(s * .15, 1.95), (s * 1.4, .1), (s * .75, .1)], 1.6, .03, "tela")
    placa(p, [(-1.45, .05), (1.45, .05), (0, 2.02)], -1.6, .03, "tela")
    caja(p, (.75, .1, 0), (.8, .14, 2.3), "cuero", bisel=.04)
    p.col_convexa([G(*q) for q in ((-1.5, 0, -1.6), (-1.5, 0, 1.6), (0, 2.1, -1.6), (0, 2.1, 1.6), (-1.35, 0, -1.6), (-1.35, 0, 1.6))])
    p.col_convexa([G(*q) for q in ((1.5, 0, -1.6), (1.5, 0, 1.6), (0, 2.1, -1.6), (0, 2.1, 1.6), (1.35, 0, -1.6), (1.35, 0, 1.6))])


@hito(musgo=.3)
def molino(p):
    torno(p, [(3.1, -.6), (3.1, .4), (2.9, .5), (2.35, 6.8), (2.55, 6.9), (2.55, 7.15)], "piedra_rustica", seg=18, jit=.05)
    torno(p, [(2.9, 7.1), (2.75, 7.4), (1.6, 9.0), (.1, 10.4)], "paja", seg=18, jit=.06)
    tope(p, (0, 3.4, 0), (4.9, 7.6, 4.9))
    caja(p, (0, 1.2, -2.85), (1.3, 2.3, .22), "madera_tabla")
    caja(p, (0, 2.45, -2.9), (1.7, .25, .35), "madera_viga")
    for y, a in ((4.4, .9), (4.6, 2.4), (5.4, -PI / 2)):
        caja(p, (0, 0, 0), (.3, .9, .7), "madera_viga", M=T(*G(math.cos(a) * 2.55, y, math.sin(a) * 2.55)) @ R(-a))
    vara(p, (0, 7.7, -1.2), (0, 7.8, -3.9), .22, .2, "madera_viga", seg=8, n=3)
    for i in range(4):  # aspas con lona a medio romper
        a = .5 + i * PI / 2
        d = Vector((math.cos(a), math.sin(a), 0))
        l = Vector((-d.y, d.x, 0))
        b = Vector((0, 7.8, -3.75))
        vara(p, b, b + d * 5.6, .1, .06, "madera_viga", seg=5, n=3)
        for k in range(8):
            q = b + d * (1.2 + k * .58)
            vara(p, q - l * .1, q + l * 1.15, .03, .03, "madera_viga", seg=4, n=2)
        for k in range(3):
            if i != 2 or k == 0:
                e = b + d * (1.9 + k * 1.42) + l * .62
                M = T(*G(*e)) @ R(-a, "Y")
                caja(p, (0, 0, 0), (1.34, 1.0, .02), "tela", bisel=.003, M=M)


def main(cuales):
    os.makedirs(DIR, exist_ok=True)
    for nombre, (fn, ao, musgo, suelo) in PIEZAS.items():
        if cuales and nombre not in cuales:
            continue
        kit.reset()
        p = Pieza(nombre, 3)
        fn(p)
        obj = p.listo(suelo=suelo, musgo=musgo, ao_dist=ao)
        kit.exportar(obj, DIR, nombre)
        e = [(min(v[i] for v in p.v), max(v[i] for v in p.v)) for i in range(3)]
        print(f"{nombre}: {p.tris()} tris, {len(p.mats)} mat, ancho {e[0][0]:.1f}..{e[0][1]:.1f} fondo {-e[1][1]:.1f}..{-e[1][0]:.1f} alto {e[2][0]:.1f}..{e[2][1]:.1f}", flush=True)


if __name__ == "__main__":
    main(sys.argv[1:])
