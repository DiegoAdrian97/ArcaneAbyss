#!/usr/bin/env python
"""Mallas de efectos de magia -> assets/models/vfx/efectos.glb.

    /home/claude/bl/bin/python tools/arte/efectos.py

Cada malla ocupa la misma caja que la forma que reemplaza (los efectos ponen escala y sombreador).
"""
import math
import os
import random
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import org  # noqa: E402
from org import V, TAU  # noqa: E402
import kit  # noqa: E402
from mathutils import Matrix  # noqa: E402

SALIDA = os.path.join(org.RAIZ, "assets/models/vfx/efectos.glb")
M = {}


def pone(nombre, s, liso=50):
    s_tris = s.tris()
    assert 8 <= s_tris <= 500, f"{nombre}: {s_tris} triángulos"
    M[nombre] = (s, liso)


# ------------------------------------------------------------ materia básica

def lengua():
    """Llama/estela: perfil de la anterior con sección lobulada y retorcida."""
    perfil = [(0.0, .55), (.08, .86), (.16, 1.0), (.26, .97), (.36, .86), (.48, .68), (.62, .48), (.76, .31), (.88, .16), (.95, .08)]
    s = org.Malla()
    lados = 16
    aros = []
    for y, r in perfil:
        aro = []
        for i in range(lados):
            a = TAU * i / lados + y * 1.9
            k = 1 + .2 * math.sin(3 * a - y * 9) * (.35 + y) + .09 * math.sin(7 * a + y * 17)
            aro.append(s.punto((math.cos(a) * r * k + .1 * math.sin(y * 5) * y, y, math.sin(a) * r * k)))
        aros.append(aro)
    punta = s.punto((.06, 1.0, -.03))
    for j in range(len(perfil) - 1):
        for i in range(lados):
            k = (i + 1) % lados
            s.cara((aros[j][i], aros[j + 1][i], aros[j + 1][k], aros[j][k]), uv=[
                (i / lados, perfil[j][0]), (i / lados, perfil[j + 1][0]),
                ((i + 1) / lados, perfil[j + 1][0]), ((i + 1) / lados, perfil[j][0])])
    for i in range(lados):
        k = (i + 1) % lados
        s.cara((aros[-1][i], punta, aros[-1][k]), uv=[(i / lados, .95), ((i + .5) / lados, 1.0), ((i + 1) / lados, .95)])
    return s


def esquirla(semilla):
    """Estaca de hielo/cristal: prisma roto con dos hijas. Base y=-0.06, punta y=1, radio ~1."""
    rng = random.Random(semilla)

    def prisma(largo, radio, M_, sec):
        pts, n = [], 6
        for i in range(n):
            a = TAU * i / n + rng.uniform(-.25, .25)
            r = radio * rng.uniform(.72, 1.14)
            pts.append((math.cos(a) * r * .85, -.06, math.sin(a) * r * .85))
            pts.append((math.cos(a) * r, rng.uniform(.34, .5) * largo, math.sin(a) * r))
            if i % 2 == 0:
                pts.append((math.cos(a) * r * .55, rng.uniform(.68, .84) * largo, math.sin(a) * r * .55))
        pts.append((rng.uniform(-.25, .25) * radio, largo, rng.uniform(-.25, .25) * radio))
        return org.casco(pts, semilla=semilla + sec, bisel=.02 * radio).mover(M_)

    s = prisma(1.0, 1.0, Matrix(), 0)
    for k in range(2):
        a = rng.uniform(0, TAU) + k * 2.6
        giro = Matrix.Translation((math.cos(a) * .5, 0, math.sin(a) * .5)) @ Matrix.Rotation(-.34, 4, V(-math.sin(a), 0, math.cos(a)).cross(V(0, 1, 0)).normalized())
        s.suma(prisma(rng.uniform(.42, .62), .42, giro, k + 1))
    s.ajustar((-1.1, -.06, -1.1), (1.1, 1.0, 1.1))
    return org.uv_cilindro(s, 0.0, 1.0)


def roca(semilla, r=1.0, sub=2):
    """Piedra partida: bloque de caras planas, asimétrico."""
    rng = random.Random(semilla)
    pts = []
    for i in range(22):
        y = 1 - 2 * (i + .5) / 22
        q = math.sqrt(1 - y * y)
        a = i * 2.399963
        k = rng.uniform(.68, 1.22)
        pts.append((math.cos(a) * q * k, y * k * rng.uniform(.75, 1.05), math.sin(a) * q * k))
    s = org.casco(pts, semilla=semilla, bisel=.07)
    s.mover(Matrix.Scale(r, 4))
    return org.uv_cilindro(s)


def gema():
    s = roca(9, 1.0)
    s.ajustar((-1, -1, -1), (1, 1, 1))
    return org.uv_cilindro(s)


# ------------------------------------------------------------ huesos, cráneos, manos

def craneo():
    """Cráneo espectral a tamaño real (reemplaza las dos esferas del ánima). Frente -Z."""
    boveda = kit.sd_elipsoide((0, .02, .02), (.17, .175, .19))
    cara = kit.sd_elipsoide((0, -.075, -.09), (.115, .095, .1))
    pomulos = kit.sd_union(kit.sd_capsula((-.13, -.04, -.08), (-.04, -.06, -.17), .035),
                           kit.sd_capsula((.13, -.04, -.08), (.04, -.06, -.17), .035), k=.02)
    ceja = kit.sd_capsula((-.11, .055, -.155), (.11, .055, -.155), .032)
    mand = kit.sd_union(kit.sd_capsula((-.1, -.11, -.02), (-.055, -.2, -.14), .024),
                        kit.sd_capsula((.1, -.11, -.02), (.055, -.2, -.14), .024),
                        kit.sd_capsula((-.055, -.2, -.14), (.055, -.2, -.14), .028), k=.02)
    f = kit.sd_union(boveda, cara, pomulos, ceja, k=.035)
    for x in (-.075, .075):
        f = kit.sd_resta(f, kit.sd_elipsoide((x, -.005, -.19), (.05, .046, .08)), k=.012)
    f = kit.sd_resta(f, kit.sd_elipsoide((0, -.07, -.2), (.018, .03, .05)), k=.008)
    s = org.sdf(kit.sd_union(f, mand), (-.2, -.24, -.23), (.2, .21, .23), .009, 440)
    for i in range(6):
        x = -.05 + i * .02
        s.suma(org.tubo([V(x, -.125, -.162), V(x, -.158, -.168)], lambda t: .008 * (1 - t), lados=4, tramos=2))
    while s.tris() > 500:
        s = org.sdf(kit.sd_union(f, mand), (-.2, -.24, -.23), (.2, .21, .23), .009, 380)
    return s


def hueso_espectral():
    """Segmento de miembro (reemplaza la cápsula de radio 1 y alto 3)."""
    def radio(t):
        return .62 + .38 * (math.exp(-((t - .1) / .11) ** 2) + .8 * math.exp(-((t - .9) / .11) ** 2)) + .1 * math.sin(t * 19)
    s = org.tubo([V(0, -1.5, 0), V(.1, -.5, -.06), V(-.08, .5, .05), V(0, 1.5, 0)], lambda t: radio(t) * min(1, .45 + t * 5, .45 + (1 - t) * 5),
                 lados=10, tramos=16, punta=False, semilla=3)
    s.ajustar((-1, -1.5, -1), (1, 1.5, 1))
    return org.uv_cilindro(s, -1.5, 1.5)


def cabeza_dragon():
    """Cabeza del dragón espectral en sus coordenadas (cuello en z=-2.4, hocico hasta -3.8)."""
    s = org.tubo([V(0, 1.02, -2.3), V(0, 1.16, -2.75), V(0, 1.06, -3.2), V(0, 1.0, -3.55), V(0, .97, -3.82)],
                 lambda t: (.34 - .22 * t + .09 * math.exp(-((t - .3) / .16) ** 2)) * (1 - .45 * t ** 6),
                 lados=8, tramos=9, punta=False, semilla=1)
    s.suma(org.tubo([V(0, .86, -2.55), V(0, .7, -2.9), V(0, .55, -3.25), V(0, .5, -3.55)], lambda t: .17 * (1 - .65 * t),
                    lados=5, tramos=5, punta=False, semilla=2))
    for x in (-1.0, 1.0):
        s.suma(org.tubo([V(.2 * x, 1.32, -2.5), V(.42 * x, 1.6, -2.15), V(.55 * x, 1.66, -1.65), V(.5 * x, 1.9, -1.25)],
                        lambda t: .1 * (1 - t), lados=5, tramos=6, nudos=.12, semilla=4))
        s.suma(org.tubo([V(.1 * x, 1.3, -2.9), V(.27 * x, 1.33, -3.08), V(.2 * x, 1.2, -3.28)],
                        lambda t: .055 * (1 - .7 * t), lados=5, tramos=3, punta=False))
        for k in range(3):
            z = -2.65 - .28 * k
            s.suma(org.tubo([V(.24 * x, 1.0, z), V(.36 * x, .94, z + .16)], lambda t: .045 * (1 - t), lados=4, tramos=2))
    return org.uv_cilindro(s)


def mano_espectral():
    """Mano con garras: muñeca en el origen, dedos hacia +Y, palma mirando a +Z. Largo ~0.5."""
    s = org.tubo([V(0, -.04, 0), V(0, .08, .02), V(0, .17, .05)], lambda t: .06 + .035 * math.sin(t * 2.6),
                 lados=8, tramos=4, punta=False, aplaste=.5)
    dedos = [(-.17, .28, .0), (-.06, .37, .02), (.055, .36, .01), (.155, .27, -.02)]
    for i, (x, largo, z) in enumerate(dedos):
        base = V(x * .42, .15, .045)
        s.suma(org.tubo([base, V(x * .75, .15 + largo * .42, .06 + z), V(x * .93, .15 + largo * .76, .1 + z), V(x, .15 + largo * .9, .19 + z)],
                        lambda t: .033 * (1 - t) ** .5 * (1 + .22 * math.sin(t * 17)) if t < 1 else 0, lados=5, tramos=7, semilla=i))
    s.suma(org.tubo([V(.04, .05, .03), V(.14, .12, .1), V(.17, .2, .17), V(.15, .24, .24)], lambda t: .038 * (1 - t) ** .6,
                    lados=5, tramos=5, semilla=8))
    return org.uv_cilindro(s)


# ------------------------------------------------------------ druida (madera y espinas)

def espina(a, b, r, v=0.0, lados=5, curva=.12):
    a, b = V(*a), V(*b)
    d = b - a
    lado = d.orthogonal().normalized()
    s = org.tubo([a, a + d * .5 + lado * d.length * curva, b], lambda t: r * (1 - t), lados=lados, tramos=3)
    s.uv = [[(u, min(1.0, v + .2 * t)) for u, t in uv] if uv else None for uv in s.uv]
    return s


def druida():
    def f_raiz(t):
        return V(math.sin(t * 5) * .09 * t, t, math.cos(t * 4) * .07 * t)
    pts = [f_raiz(i / 6) for i in range(7)]
    s = org.tubo(pts, lambda t: (.092 - .085 * t) if t < .999 else 0, lados=8, tramos=18, nudos=.16, frec=33, semilla=5)
    for j in range(3):
        p = f_raiz(.2 + .22 * j)
        a = j * 2.3
        s.suma(espina(p, p + V(math.cos(a) * .17, .14, math.sin(a) * .17), .03, .2 + .22 * j, lados=4, curva=.3))
    pone("raiz", s)

    def f_arco(t):
        return V(math.cos(math.pi * t) * .5, math.sin(math.pi * t), math.sin(t * 9) * .05)
    s = org.tubo([f_arco(i / 8) for i in range(9)], lambda t: .048 - .022 * t, lados=6, tramos=20, nudos=.18, frec=60, punta=False)
    for j in range(7):
        t = .1 + j * .13
        p = f_arco(t)
        d = V(math.cos(j * 2.4), math.sin(j * 2.4) * .6 + .4, math.sin(j * 1.7)).normalized()
        s.suma(espina(p, p + d * .17, .022, t, lados=3))
    pone("arco", s)

    s = espina((0, 0, .55), (0, 0, -.65), .075, 0.0, lados=7, curva=.04)
    for j in range(5):
        a = j * 2.5
        p = V(math.cos(a) * .04, math.sin(a) * .04, .35 - j * .18)
        s.suma(espina(p, p + V(math.cos(a) * .13, math.sin(a) * .13, .14), .025, .2, curva=.28))
    pone("espina", s, 40)
    s = org.tubo([V(0, 0, 0), V(.05, .35, .01), V(.03, .72, -.02), V(-.04, 1.0, 0)], lambda t: .125 * (1 - t) ** .8,
                 lados=8, tramos=9, nudos=.14, frec=30, semilla=2)
    pone("cono", s)

    s = org.bulto(.52, 1, .16, 3, (1.1, 1.1, 1.45))
    org.uv_cilindro(s)
    for j in range(16):
        y = 1 - (j + .5) / 8
        q = math.sqrt(1 - y * y)
        d = V(math.cos(j * 2.4) * q, y, math.sin(j * 2.4) * q)
        s.suma(espina(d * .45, d * (1.18 + .14 * math.sin(j * 3.1)), .11, lados=4, curva=.18))
    pone("erizo", s, 40)
    s = org.bulto(1.0, 2, .24, 11, (1.05, .92, 1.0))
    pone("bola", org.uv_cilindro(s), 40)

    # corteza curva con espesor, frente a -Z
    s = org.Malla()
    nx, ny = 8, 6
    capas = []
    for capa, hondo in enumerate((0.0, .09)):
        g = []
        for y in range(ny + 1):
            fila = []
            for x in range(nx + 1):
                u, w = x / nx, y / ny
                a = (u - .5) * 1.3
                surco = .045 * math.sin(u * 23 + w * 4) * (1 - capa)
                borde = .08 * math.sin(u * 17 + w * 3) * abs(w - .5) * 2
                fila.append(s.punto((math.sin(a), w - .5 + borde, 1 - math.cos(a) + hondo - surco)))
            g.append(fila)
        capas.append(g)
    for y in range(ny):
        for x in range(nx):
            uv = [(x / nx, y / ny), ((x + 1) / nx, y / ny), ((x + 1) / nx, (y + 1) / ny), (x / nx, (y + 1) / ny)]
            a, b = capas
            s.cara((a[y][x], a[y + 1][x], a[y + 1][x + 1], a[y][x + 1]), uv=[uv[0], uv[3], uv[2], uv[1]])
            s.cara((b[y][x], b[y][x + 1], b[y + 1][x + 1], b[y + 1][x]), uv=uv)
    a, b = capas
    borde = [(0, x) for x in range(nx)] + [(y, nx) for y in range(ny)] + [(ny, x) for x in range(nx, 0, -1)] + [(y, 0) for y in range(ny, 0, -1)]
    for i, (y, x) in enumerate(borde):
        y2, x2 = borde[(i + 1) % len(borde)]
        s.cara((a[y][x], a[y2][x2], b[y2][x2], b[y][x]), uv=[(x / nx, y / ny), (x2 / nx, y2 / ny), (x2 / nx, y2 / ny), (x / nx, y / ny)])
    pone("placa", org.orientar(s))

    pts = []
    for j in range(7):
        a = TAU * j / 7
        r = 1 + .3 * math.sin(j * 4.7)
        pts.append((math.cos(a) * r, 0, math.sin(a) * r))
        pts.append((math.cos(a) * r * .78, .5 + .25 * math.sin(j * 2.9), math.sin(a) * r * .78))
    pts += [(.15, .8, -.1), (-.35, .68, .2)]
    s = org.casco(pts, bisel=.06, ruido=.05, semilla=4)
    for v in s.v:
        v.y = max(v.y, 0)
    org.uv_cilindro(s, 0.0, 1.0)
    pone("losa_d", s, 35)

    def f_asta(t):
        return V(math.sin(t * 2.2) * .45, t, -math.sin(t * 3) * .12)
    s = org.tubo([f_asta(i / 6) for i in range(7)], lambda t: (.095 - .084 * t) if t < .999 else 0, lados=8, tramos=16, nudos=.1, frec=40)
    for j in range(3):
        t = .28 + j * .24
        p = f_asta(t)
        s.suma(espina(p, p + V(-.2 + .05 * j, .34 - .05 * j, -.12), .047, t, lados=6, curva=-.18))
    pone("asta", s)

    s = org.tubo([V(0, 0, 0), V(.06, .26, 0), V(.02, .52, .02), V(.03, .76, 0)], lambda t: .14 - .06 * t, lados=8, tramos=8, punta=False, semilla=6)
    sombrero = org.Malla()
    perfil = [(.08, .7), (.34, .66), (.55, .69), (.53, .77), (.38, .91), (.2, .99), (.04, 1.01)]
    n = 14
    aros = []
    for r, y in perfil:
        aros.append([sombrero.punto((math.cos(TAU * i / n) * r * (1 + .09 * math.sin(i * 2.3)) + .03, y + .03 * math.sin(i * 1.7) * r, math.sin(TAU * i / n) * r)) for i in range(n)])
    for k in range(len(perfil) - 1):
        for i in range(n):
            j = (i + 1) % n
            sombrero.cara((aros[k][i], aros[k][j], aros[k + 1][j], aros[k + 1][i]))
    sombrero.cara(aros[0])
    sombrero.cara(aros[-1][::-1])
    org.orientar(sombrero)
    org.uv_cilindro(sombrero, 0.0, 1.0)
    pone("hongo", s.suma(sombrero))

    s = org.Malla()
    for h in range(2):
        def f(t, h=h):
            a = TAU * t
            r = 1 + .07 * math.cos(a * 7 + h * math.pi)
            return V(math.cos(a) * r, .07 * math.sin(a * 7 + h * math.pi), math.sin(a) * r)
        s.suma(org.tubo([f(i / 28) for i in range(29)], lambda t: .034, lados=3, tramos=21, cerrado=True))
        for j in range(7):
            t = (j + h * .5) / 7
            p = f(t)
            s.suma(espina(p, p * 1.14 + V(0, .12 * math.sin(j * 2.2), 0), .025, t, lados=3))
    pone("trenza", s)


# ------------------------------------------------------------ definitivas (caja 1x1x1 centrada)

def definitivas():
    s = org.hoja([(-.5, -.34, .34), (-.38, -.5, .5), (-.1, -.3, .46), (.14, -.34, .3), (.32, -.2, .2), (.5, .05, .05)], .5)
    s.ajustar((-.5, -.5, -.5), (.5, .5, .5))
    pone("ult_punta", org.uv_cilindro(s), 30)
    s = org.tubo([V(0, -.5, 0), V(.05, -.2, .02), V(-.04, .18, -.02), V(0, .5, 0)],
                 lambda t: .5 - .15 * t + .06 * math.exp(-((t - .04) / .05) ** 2), lados=9, tramos=12, nudos=.09, frec=40, punta=False)
    s.ajustar((-.5, -.5, -.5), (.5, .5, .5))
    pone("ult_poste", org.uv_cilindro(s))
    s = roca(17, 1.0)
    s.ajustar((-.5, -.5, -.5), (.5, .5, .5))
    pone("ult_roca", org.uv_cilindro(s), 30)
    s = org.casco([(-.5, -.5, -.3), (.5, -.5, -.42), (.46, -.34, .5), (-.44, -.5, .44), (-.24, .06, -.5), (.27, -.04, .5),
                   (-.12, .34, .3), (.14, .5, -.12), (.02, .5, .08), (.34, -.14, -.5), (-.4, -.18, .3)], bisel=.04, semilla=2, ruido=.02)
    s.ajustar((-.5, -.5, -.5), (.5, .5, .5))
    pone("ult_prisma", org.uv_cilindro(s), 30)


# ------------------------------------------------------------ guerrero (hojas y puntas)

def guerrero():
    # Hoja: empuñadura en el origen, punta en y=1; UV.x lomo→filo, UV.y a lo largo (acero en movimiento)
    for a in (9, 11, 16, 18, 20, 30):
        w = a / 100
        s = org.hoja([(.12, -w * .9, w * .9), (.2, -w, w), (.46, -w * .84, w * .98), (.7, -w * .8, w * 1.08),
                      (.84, -w * .52, w * .88), (.93, -w * .14, w * .52), (1.0, w * .2, w * .2)], w * .28)
        for n, f in enumerate(s.f):
            s.uv[n] = [((s.v[i].x + w) / (2 * w), s.v[i].y) for i in f]
        pone("hoja%d" % a, s, 30)
    # asta con moharra de hoja, base en el origen, alto 1
    s = org.tubo([V(0, 0, 0), V(.006, .36, 0), V(0, .74, 0)], lambda t: .022 + .006 * math.exp(-((t - .97) / .04) ** 2) + .004 * math.exp(-(t / .05) ** 2),
                 lados=7, tramos=14, punta=False)
    s.suma(org.hoja([(.74, -.018, .018), (.8, -.072, .07), (.86, -.048, .056), (.93, -.028, .03), (1.0, .004, .004)], .022))
    pone("pica", s, 35)
    s = org.casco([(-.5, -.3, -.12), (.1, -.5, -.14), (.55, -.15, -.1), (.35, .45, -.14), (-.4, .35, -.1),
                   (-.42, -.25, .14), (.06, -.4, .18), (.45, -.12, .12), (.28, .36, .16), (-.34, .28, .13),
                   (.05, .05, .23), (-.1, -.1, -.2)], bisel=.035, ruido=.025, semilla=6)
    pone("losa_g", s, 30)


# ------------------------------------------------------------ trazos con relieve (asesino, ninja)

def relieve(pts, alto):
    """Silueta XY abombada en una sola piel. UV = (x normalizada, 0 en el centro .. 1 en el borde)."""
    mn = [min(p[i] for p in pts) for i in (0, 1)]
    mx = [max(p[i] for p in pts) for i in (0, 1)]
    cx, cy = (sum(p[i] for p in pts) / len(pts) for i in (0, 1))
    pasos = max(1, math.ceil(60 / (len(pts) * 5)))
    borde = []
    for i, p in enumerate(pts):
        q = pts[(i + 1) % len(pts)]
        for k in range(pasos):
            t = k / pasos
            borde.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
    niveles = [(1.0, 0.0), (.7, .55), (.34, .9)]
    s = org.Malla()
    aros = []
    for k, h in niveles:
        aros.append([s.punto((cx + (x - cx) * k, cy + (y - cy) * k, alto * h)) for x, y in borde])
    c = s.punto((cx, cy, alto))
    ux = lambda i: (s.v[i].x - mn[0]) / max(mx[0] - mn[0], .001)
    n = len(borde)
    for j in range(len(niveles) - 1):
        for i in range(n):
            k = (i + 1) % n
            idx = [aros[j][i], aros[j][k], aros[j + 1][k], aros[j + 1][i]]
            vs = [niveles[j][0], niveles[j][0], niveles[j + 1][0], niveles[j + 1][0]]
            s.cara(idx, uv=[(ux(q), v) for q, v in zip(idx, vs)])
    for i in range(n):
        k = (i + 1) % n
        idx = [aros[-1][i], aros[-1][k], c]
        s.cara(idx, uv=[(ux(idx[0]), niveles[-1][0]), (ux(idx[1]), niveles[-1][0]), (ux(c), 0)])
    return s


def estrella(puntas, hondo):
    return [(math.cos(TAU * k / (puntas * 2)) * (.5 if k % 2 == 0 else .5 * hondo),
             math.sin(TAU * k / (puntas * 2)) * (.5 if k % 2 == 0 else .5 * hondo)) for k in range(puntas * 2)]


def siluetas():
    # Mismos contornos que tenían los archivos de cada clase.
    f = {
        "as_aguja": ([(.5, 0), (.1, .035), (-.5, 0), (.1, -.035)], .022),
        "as_daga": ([(.5, 0), (.12, .11), (-.12, .05), (-.14, .14), (-.2, .04), (-.48, .035), (-.48, -.035), (-.2, -.04),
                     (-.14, -.14), (-.12, -.05), (.12, -.11)], .05),
        "as_gota": ([(.5, 0), (.05, .1), (-.22, .2), (-.42, .13), (-.5, 0), (-.42, -.13), (-.22, -.2), (.05, -.1)], .14),
        "as_diente": ([(-.14, 0), (.14, 0), (.11, -.3), (0, -.62), (-.02, -.3)], .08),
        "ni_kunai": ([(.5, 0), (.14, .14), (0, .03), (-.3, .03), (-.36, .09), (-.5, 0), (-.36, -.09), (-.3, -.03), (0, -.03), (.14, -.14)], .055),
        "ni_aguja": ([(.5, 0), (.2, .03), (-.5, .012), (-.5, -.012), (.2, -.03)], .02),
        "ni_hoja": ([(.5, 0), (.18, .2), (-.2, .22), (-.5, 0), (-.2, -.22), (.18, -.2)], .09),
        "ni_pluma": ([(.5, 0), (.2, .11), (-.06, .08), (-.12, .15), (-.3, .07), (-.5, .01), (-.3, -.04), (.1, -.09)], .05),
        "ni_esquirla": ([(.5, 0), (-.5, .18), (-.34, -.16)], .08),
    }
    for nombre, (pts, alto) in f.items():
        pone(nombre, relieve(pts, alto), 25)
    # estrellas y shurikens: cada tamaño que pide ninja.gd
    with open(os.path.join(org.RAIZ, "src/magic/vfx/tecnicas/ninja.gd"), encoding="utf-8") as fh:
        pedidas = sorted(set(re.findall(r"_estrella\((\d+), ([\d.]+)\)", fh.read())))
    for p, h in pedidas:
        pone("ni_estrella%s_%d" % (p, round(float(h) * 100)), relieve(estrella(int(p), float(h)), .07), 25)


def main():
    org.reset()
    pone("tongue", lengua())
    pone("shard", esquirla(1), 25)
    pone("shard_b", esquirla(2), 25)
    pone("rock", roca(5), 30)
    pone("ico", gema(), 30)
    pone("craneo", craneo(), 40)
    pone("hueso", hueso_espectral())
    pone("cabeza_dragon", cabeza_dragon(), 40)
    pone("mano", mano_espectral())
    druida()
    definitivas()
    guerrero()
    siluetas()
    for nombre, (s, liso) in M.items():
        org.objeto(nombre, s, liso=liso)
    org.informe("efectos", {n: v[0] for n, v in M.items()})
    org.exportar(SALIDA)


if __name__ == "__main__":
    main()
