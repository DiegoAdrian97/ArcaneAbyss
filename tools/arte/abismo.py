"""Modelos del Umbral (y la mesa de frascos y la gruta de la cascada): lo que se armaba con toros, cajas y cilindros.

    /home/claude/bl/bin/python tools/arte/abismo.py [nombres...]   (sin nombres: todo)

Sale a assets/models/env/objetos/. Coordenadas de Godot (Y arriba, -Z al frente), como en objetos.py.
"""
import math
import random
import sys

import objetos  # deja lib/ en el path
from objetos import DIR, G, TOPES, kit, palo, torno
from kit import R, T, Vector, bmesh

TAU = math.tau
PIEZAS = {}  # nombre -> (función, clase)
TOPES = {**TOPES, "isla": (300, 5000)}  # borde y roca son las dos mitades de una pieza grande
# Los mismos radios y altura de tools/mundo/abismo.py y poi_abismo.gd (LIFT).
RADIOS = [7, 14, 16, 17, 18, 20, 24, 26]
LIFT = 1.5
DECK = LIFT + .03
ANCHO = 2.6  # medio ancho de pasarela


def pieza(clase="chico", nombre=None):
    def deco(fn):
        PIEZAS[nombre or fn.__name__] = (fn, clase)
        return fn
    return deco


def losa(p, pts, y0, y1, mat, bisel=.03, jit=0.0):
    """Polígono en el plano del piso (x, z de Godot) extruido entre dos alturas."""
    p.prisma([(x, -z) for x, z in pts], y0, y1, bisel=bisel, mat=mat, eje="z", jit=jit)


def polar(a, r):
    return (math.cos(a) * r, math.sin(a) * r)


def arco(p, a0, a1, r0, r1, y0, y1, mat, **kw):
    losa(p, [polar(a0, r0), polar(a0, r1), polar(a1, r1), polar(a1, r0)], y0, y1, mat, **kw)


def lasca(p, c, d, mat, punta=.5, giro=0.0, lados=5):
    """Cristal o piedra partida: dos puntas desiguales y una cintura torcida. d = (ancho, alto, fondo)."""
    rng = p.rng
    bm = bmesh.new()
    c, giro_m = Vector(G(*c)), R(giro, "Z")
    alto = d[1]
    cintura = []
    for i in range(lados):
        a = TAU * i / lados + rng.uniform(-.3, .3)
        k = rng.uniform(.7, 1.1)
        cintura.append(bm.verts.new((math.cos(a) * d[0] / 2 * k, math.sin(a) * d[2] / 2 * k,
                                     rng.uniform(-.12, .12) * alto)))
    arriba = bm.verts.new((rng.uniform(-.2, .2) * d[0], 0, alto * punta))
    abajo = bm.verts.new((rng.uniform(-.2, .2) * d[0], 0, -alto * (1 - punta)))
    for i in range(lados):
        j = (i + 1) % lados
        bm.faces.new((cintura[i], cintura[j], arriba))
        bm.faces.new((cintura[j], cintura[i], abajo))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    p.add(bm, mat, T(*c) @ giro_m, ao=1.0)


# ------------------------------------------------------------------ la Frase
def _aro_frase(p, r, n):
    rng = p.rng
    for i in range(n):
        a0 = TAU * i / n + .012 * 9 / r
        a1 = TAU * (i + 1) / n - rng.uniform(.012, .05) * 9 / r
        h = rng.uniform(.15, .2)
        arco(p, a0, a1, r - rng.uniform(.15, .2), r + .18, -h, h, "obsidiana", bisel=.045, jit=.015)
        m = (a0 + a1) / 2
        paso = (a1 - a0) * r / 4
        for k in (-1, 0, 1):  # una "letra": tres trazos por cara, afuera y arriba
            M = R(-m, "Z") @ T(r, 0, 0)
            u = k * paso
            p.caja((.19, u, rng.uniform(-.03, .03)), (.04, .07, rng.uniform(.14, .26)), bisel=0, mat="runa", M=M)
            p.caja((.19, u + .14, rng.uniform(-.08, .08)), (.04, .2, .045), bisel=0, mat="runa", M=M)
            p.caja((rng.uniform(-.04, .05), u, h), (rng.uniform(.14, .24), .06, .035), bisel=0, mat="runa", M=M)
    # el hilo de luz que mantiene juntas las piedras
    seg = n * 3
    for i in range(seg):
        a0, a1 = TAU * i / seg, TAU * (i + 1) / seg
        arco(p, a0, a1, r - .07, r + .03, -.05, .05, "runa", bisel=0)


for _i, (_r, _n) in enumerate(((9.0, 16), (13.0, 22), (17.0, 26))):
    pieza("grande", f"aro_frase_{_i}")(lambda p, r=_r, n=_n: _aro_frase(p, r, n))


@pieza("efecto")
def esquirla(p):
    lasca(p, (0, 0, 0), (.5, 1.7, .2), "obsidiana", punta=.62, lados=10)
    for y, s in ((.25, .1), (-.2, -.09), (-.5, .05), (.55, -.03)):  # vetas que asoman
        lasca(p, (s, y, 0), (.14, .55, .23), "runa", lados=5)


# ------------------------------------------------------------------ sílaba que levanta
@pieza("efecto")
def aro_salto(p):
    rng = p.rng
    n = 6
    for i in range(n):
        a0 = TAU * i / n + .05
        a1 = TAU * (i + 1) / n - rng.uniform(.06, .16)
        arco(p, a0, a1, .8, rng.uniform(.97, 1.03), -.08, rng.uniform(.06, .1), "piedra_tallada", bisel=.025, jit=.008)
        m = (a0 + a1) / 2
        arco(p, m - .25, m + .25, .84, .94, .08, .125, "cristal_hielo", bisel=0)
        x, z = polar(TAU * (i + 1) / n - .05, .9)
        lasca(p, (x, 0, z), (.09, .3, .09), "cristal_hielo")


# ------------------------------------------------------------------ pasarela que aparece (3,6 x 0,25 x 2)
def _losa_puente(p, semilla):
    rng = random.Random(semilla)
    cz = [-1.0] + [rng.uniform(-.25, .25)] + [1.0]
    for fila in range(2):
        xs = [-1.8, rng.uniform(-.8, -.35), rng.uniform(.3, .85), 1.8]
        cortes = [rng.uniform(-.14, .14) for _ in range(2)]
        for i in range(3):
            izq0, izq1 = xs[i] + (cortes[0] if i == 1 else cortes[1] if i == 2 else 0), \
                xs[i] - (cortes[0] if i == 1 else cortes[1] if i == 2 else 0)
            der0, der1 = xs[i + 1] + (cortes[0] if i == 0 else cortes[1] if i == 1 else 0), \
                xs[i + 1] - (cortes[0] if i == 0 else cortes[1] if i == 1 else 0)
            z0, z1 = cz[fila] + .025, cz[fila + 1] - .025
            zm = (z0 + z1) / 2
            borde_i = rng.uniform(0, .14) if i == 0 else 0.0
            borde_d = rng.uniform(0, .14) if i == 2 else 0.0
            losa(p, [(izq0 + .025, z0), (der0 - .025, z0), (der0 - .02 - borde_d, zm), (der1 - .025, z1),
                     (izq1 + .025, z1), (izq0 + .02 + borde_i, zm)],
                 -.125 + rng.uniform(0, .06), .125, "piedra_tallada", bisel=.03)
    for _ in range(6):  # pedazos que quedaron flotando debajo
        lasca(p, (rng.uniform(-1.5, 1.5), rng.uniform(-.75, -.3), rng.uniform(-.8, .8)),
              (rng.uniform(.15, .45), rng.uniform(.15, .4), rng.uniform(.15, .4)), "piedra_tallada",
              giro=rng.uniform(0, TAU))


for _i, _k in enumerate("abc"):
    pieza("chico", f"losa_puente_{_k}")(lambda p, s=_i: _losa_puente(p, 11 + s))


# ------------------------------------------------------------------ pasarelas firmes: canto y panza de 2 m
def _pasarela(p, semilla):
    rng = random.Random(semilla)
    for s in (-1, 1):
        corte = rng.uniform(-.35, .35)
        for z0, z1 in ((-1.0, corte), (corte, 1.0)):
            hondo = rng.uniform(.45, .8)
            x = ANCHO + rng.uniform(-.02, .12)
            losa(p, [(s * (ANCHO - .45), z0 + .01), (s * x, z0 + .02), (s * (x - rng.uniform(0, .08)), z1 - .02),
                     (s * (ANCHO - .45), z1 - .01)], -hondo, -.02, "obsidiana", bisel=.05, jit=.02)
            lasca(p, (s * (ANCHO - .35), -hondo, (z0 + z1) / 2), (.4, rng.uniform(.4, .9), (z1 - z0) * .8),
                  "obsidiana", punta=.3)
        for z0, z1 in ((-.94, -.12), (.06, .9)):  # el filo de luz, cortado
            losa(p, [(s * ANCHO, z0), (s * (ANCHO + .14), z0), (s * (ANCHO + .14), z1), (s * ANCHO, z1)],
                 -.12, -.03, "cristal_oscuridad", bisel=.012)
    xs = [-ANCHO + .3, -.9, .7, ANCHO - .3]
    for a, b in zip(xs, xs[1:]):
        losa(p, [(a, -1.0), (b, -1.0), (b, 1.0), (a, 1.0)], -rng.uniform(.55, .85), -.1, "obsidiana", bisel=.08, jit=.03)


for _i, _k in enumerate("abc"):
    pieza("chico", f"pasarela_{_k}")(lambda p, s=_i: _pasarela(p, 23 + s))


# ------------------------------------------------------------------ islas: borde de sillares y montaña invertida
def _borde(p, r):
    rng = p.rng
    n = round(TAU * r / 2.7)
    for i in range(n):
        a0 = TAU * i / n + .006
        a1 = TAU * (i + 1) / n - .006
        fuera = r + .15 + rng.uniform(-.04, .3)
        arco(p, a0, a1, r - 1.1, fuera, DECK - rng.uniform(.9, 1.55), DECK - .03, "piedra_tallada", bisel=.07, jit=.025)
    for i in range(28):  # el filo que dice dónde termina (mismos vértices que la losa de arriba)
        a0, a1 = TAU * i / 28, TAU * (i + 1) / 28
        x0, z0 = polar(a0, r + .15)
        x1, z1 = polar(a1, r + .15)
        k = (r + .36) / (r + .15)
        losa(p, [(x0, z0), (x0 * k, z0 * k), (x1 * k, z1 * k), (x1, z1)], DECK - .14, DECK, "cristal_oscuridad", bisel=0)


def _roca(p, r):
    rng = p.rng
    n = max(18, min(48, round(r * 2)))
    punta = LIFT - r * 1.25 - 3.0
    arranque = DECK - .9
    niveles = [(arranque, r - .15), (arranque - r * .09 - .5, r * .84), (LIFT - r * .36, r * .66),
               (LIFT - r * .44 - .3, r * .7), (LIFT - r * .68 - .8, r * .42), (LIFT - r * .96 - 1.8, r * .24)]
    bm = bmesh.new()
    aros = []
    costillas = [rng.uniform(.82, 1.16) for _ in range(n)]
    for k, (y, rr) in enumerate(niveles):
        aro = []
        for i in range(n):
            a = TAU * (i + (k % 2) * .5) / n
            m = 1.0 if k == 0 else costillas[i] * rng.uniform(.86, 1.12)
            yy = y if k == 0 else y + rng.uniform(-.07, .07) * r
            aro.append(bm.verts.new(G(math.cos(a) * rr * m, yy, math.sin(a) * rr * m)))
        aros.append(aro)
    fin = bm.verts.new(G(rng.uniform(-2, 2), punta, rng.uniform(-2, 2)))
    for a, b in zip(aros, aros[1:]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((a[i], a[j], b[j]))
            bm.faces.new((a[i], b[j], b[i]))
    for i in range(n):
        bm.faces.new((aros[-1][i], aros[-1][(i + 1) % n], fin))
    bm.faces.new(aros[0])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    p.add(bm, "obsidiana")
    for _ in range(int(r * 1.2) + 4):  # colmillos de roca que cuelgan
        a, d = rng.uniform(0, TAU), rng.uniform(.3, .8) * r
        largo = rng.uniform(.12, .42) * r
        y = LIFT - r * (.95 - d / r * .7)
        lasca(p, (math.cos(a) * d, y, math.sin(a) * d), (largo * .42, largo, largo * .36), "obsidiana",
              punta=.3, giro=a)


for _r in RADIOS:
    pieza("isla", f"isla_borde_{_r}")(lambda p, r=_r: _borde(p, r))
    pieza("isla", f"isla_roca_{_r}")(lambda p, r=_r: _roca(p, r))


# ------------------------------------------------------------------ el Reloj Detenido (base en el origen, crece en +Y)
def _marca(p, alto):
    placa = [(-.14, 0), (.14, 0), (.25, alto * .22), (.1, alto * .45), (.2, alto * .78), (0, alto), (-.2, alto * .74),
             (-.11, alto * .47), (-.25, alto * .2)]
    p.prisma(placa, -.2, .2, bisel=.035, mat="bronce", eje="y", jit=.008)
    for s in (-1, 1):
        lasca(p, (0, alto * .5, s * .22), (.14, alto * .7, .1), "bronce")
        for y in (.1, alto * .5, alto * .82):
            torno(p, [(.07, 0), (.055, .035), (.012, .06)], "hierro", c=(0, y, s * .2), seg=8, rot=R(math.pi / 2 * s, "X"))


def _aguja(p, largo):
    silueta = [(-.05, -.45), (.05, -.45), (.14, -.2), (.06, 0), (.07, largo * .6), (.22, largo * .72), (.08, largo * .79),
               (0, largo), (-.08, largo * .79), (-.22, largo * .72), (-.07, largo * .6), (-.06, 0), (-.14, -.2)]
    p.prisma(silueta, -.08, .08, bisel=.022, mat="hierro", eje="y")
    for y in (largo * .2, largo * .4):
        torno(p, [(.09, -.06), (.13, 0), (.09, .06)], "bronce", c=(0, y, 0), seg=10)
    torno(p, [(.2, -.1), (.26, -.05), (.24, .08), (.1, .15)], "bronce", c=(0, 0, .02), seg=14, rot=R(math.pi / 2, "X"))


pieza("chico", "reloj_marca")(lambda p: _marca(p, .9))
pieza("chico", "reloj_marca_larga")(lambda p: _marca(p, 1.6))
pieza("chico", "reloj_aguja_larga")(lambda p: _aguja(p, 5.6))
pieza("chico", "reloj_aguja_corta")(lambda p: _aguja(p, 3.8))


# ------------------------------------------------------------------ mantas del vacío (un solo material: shader)
@pieza("chico")
def manta(p):
    """Envergadura 7,2 · morro en z -2,2 · cola hasta z 5. El aleteo lo hace el shader según |x|."""
    bm = bmesh.new()
    U, V = 20, 8
    arriba, abajo = [], []
    for i in range(U + 1):
        s = i / U * 2 - 1
        a = abs(s)
        frente = -2.2 + 2.7 * a ** 1.25 - .25 * math.sin(a * math.pi)
        atras = 1.2 - .7 * math.sin(min(a * 1.35, 1) * math.pi * .8) * .6 - .55 * a ** 3
        atras = max(atras, frente + .03)
        fa, fb = [], []
        for j in range(V + 1):
            t = j / V
            x, z = s * 3.6, frente + (atras - frente) * t
            gordo = max(0.0, 1 - a * 1.7) ** 1.4 * .46 + .06 * (1 - a)
            perfil = math.sin(min(t * 1.25, 1) * math.pi * .8 + .25) if 0 < j < V else 0.0
            y = .1 * a * a
            borde = j in (0, V) or i in (0, U)
            va = bm.verts.new(G(x, y + (0 if borde else gordo * perfil), z))
            fa.append(va)
            fb.append(va if borde else bm.verts.new(G(x, y - gordo * perfil * .45, z)))
        arriba.append(fa)
        abajo.append(fb)
    for i in range(U):
        for j in range(V):
            for capa, inv in ((arriba, False), (abajo, True)):
                q = [capa[i][j], capa[i + 1][j], capa[i + 1][j + 1], capa[i][j + 1]]
                q = list(dict.fromkeys(q))
                if len(q) > 2 and not bm.faces.get(q):
                    bm.faces.new(q[::-1] if inv else q)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    p.add(bm, "piel_bicho")
    for s in (-1, 1):  # cuernos de la cabeza y ojos
        palo(p, [(s * .42, .08, -1.85), (s * .58, .05, -2.35), (s * .44, -.04, -2.68)], [.17, .1, .012], "piel_bicho", 7)
        objetos.bola(p, (s * .52, .2, -1.65), .09, "piel_bicho", sub=1)
    palo(p, [(0, .08, .9), (.04, .08, 1.7), (-.06, .05, 2.8), (.02, .04, 3.9), (.1, .03, 5.0)],
         [.2, .11, .065, .04, .006], "piel_bicho", 7)
    for i, z in enumerate((-.4, .25, .85, 1.5)):  # cresta
        lasca(p, (0, .44 - i * .1, z), (.08, .34 - i * .04, .3), "piel_bicho", punta=.7)


# ------------------------------------------------------------------ frascos de la mesa (centrados, 15 cm de alto)
@pieza("chico")
def frasco(p):
    torno(p, [(.03, -.075), (.052, -.064), (.057, -.035), (.05, -.008), (.036, .022), (.024, .047), (.023, .062),
              (.03, .072)], "vidrio", seg=16, jit=.001)
    torno(p, [(.019, .068), (.021, .09), (.024, .108), (.015, .115)], "madera_viga", seg=10, jit=.001)
    objetos.aro(p, (0, .056, 0), .027, .0045, "cuero", n=12, seg=4)
    palo(p, [(.028, .055, 0), (.043, .035, .006), (.041, .012, .01)], [.004, .0035, .002], "cuero", 4)


# ------------------------------------------------------------------ gruta de la cascada (moldes: el juego los estira)
@pieza("plantilla")
def plantilla_roca(p):
    """1 x 1 x 1 sobre la base, techo plano (se pisa), flancos partidos."""
    rng = p.rng
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=3, use_grid_fill=True)
    for v in bm.verts:
        x, y, z = v.co
        tope = z > .49
        canto = sum(abs(c) > .49 for c in v.co) >= 2
        k = 1.0 - (.09 if canto else 0.0) - rng.uniform(0, .09)
        v.co = Vector((x * k, y * k, z - (.025 if canto and tope else 0) + (0 if tope else rng.uniform(-.05, .05))))
    bmesh.ops.translate(bm, verts=bm.verts, vec=(0, 0, .5))
    p.add(bm, "roca")


@pieza("plantilla")
def plantilla_estalactita(p):
    """Radio 1 arriba, alto 1 centrado, punta abajo."""
    torno(p, [(.02, -.5), (.2, -.34), (.3, -.12), (.55, .05), (.6, .24), (1.0, .5)], "roca", seg=9, jit=.07)


def main(cuales):
    total, malas, n = 0, [], 0
    for nombre, (fn, clase) in PIEZAS.items():
        if cuales and nombre not in cuales:
            continue
        kit.reset()
        p = kit.Pieza(nombre, 5)
        fn(p)
        kit.exportar(p.listo(suelo=None, musgo=0.0, ao_dist=0.5), DIR, nombre)
        tris = p.tris()
        lo, hi = TOPES[clase]
        print(f"{nombre}: {tris} tris ({clase}), {len(p.mats)} mat")
        if not lo <= tris <= hi:
            malas.append(f"{nombre} {tris} fuera de {lo}-{hi}")
        total, n = total + tris, n + 1
    print(f"TOTAL {n} modelos, {total} triángulos")
    for m in malas:
        print("FUERA DE TOPE:", m)


if __name__ == "__main__":
    main(sys.argv[1:])
