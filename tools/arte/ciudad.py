"""Kit Ciudad de las Agujas → assets/models/env/ciudad/*.glb

    python tools/arte/ciudad.py [piezas...]             exporta (todas si no se dice)
    python tools/arte/ciudad.py --hoja out.png piezas   hoja de contacto al atardecer
    python tools/arte/ciudad.py --ver out.png pieza     render grande de una pieza
    python tools/arte/ciudad.py --calle out.png         calle armada al atardecer

Ejes Blender: frente = +Y (Godot -Z), Z arriba, pivote centro de la base.
Excepciones: puente_piedra (z=0 en el tablero), pozo_abismo (z=0 en el piso de la plaza),
balcon y toldo (origen en el plano del muro).
Nodos propios: puerta_ciudad/reja (siempre levantada), pozo_abismo/plataforma (ascensor).
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import casa as C  # noqa: E402
import kit  # noqa: E402
from kit import R, T, Matrix, Pieza, Vector, bmesh  # noqa: E402

PI = math.pi
TAU = math.tau
PIEZAS = {}
MAR, TEJ, SIL, OSC = "marmol_aguja", "hierro", "piedra_sillar", "ladrillo_oscuro"  # hierro = pizarra/plomo
LUZ, ARC = "vidrio_luz", "cristal_arcano"
C._EMISION.update({"cristal_gravedad": ("5a40ff", 6.0), "brasa": ("ff5a0a", 4.0)})


def pieza(fn):
    PIEZAS[fn.__name__] = fn
    return fn


# ------------------------------------------------------------------ helpers
def cara(i, r, z=0.0, n=8, rot=PI / 8, cx=0.0, cy=0.0):
    """Marco del paño i de un prisma de n lados y radio r: x a lo largo, +y afuera."""
    a = rot + (i + .5) * TAU / n
    return T(cx, cy, z) @ R(a - PI / 2) @ T(0, r * math.cos(PI / n), 0)


def prisma_n(p, r0, r1, z0, z1, mat=MAR, n=8, rot=PI / 8, cx=0.0, cy=0.0, **kw):
    p.torno([(r0, z0), (r1, z1)], seg=n, mat=mat, M=T(cx, cy, 0) @ R(rot), jit=0, **kw)


def moldura(p, r, z, alto=.4, sale=.28, mat=MAR, n=8, cx=0.0, cy=0.0, rot=PI / 8):
    p.torno([(r, z), (r + sale, z + alto * .45), (r + sale, z + alto * .75), (r * .97, z + alto)], seg=n,
            mat=mat, M=T(cx, cy, 0) @ R(rot), jit=0)


def nervios(p, r0, r1, z0, z1, a=.28, mat=MAR, n=8, rot=PI / 8, cx=0.0, cy=0.0):
    """Líneas verticales finas en las aristas."""
    for i in range(n):
        t = rot + i * TAU / n
        u = Vector((math.cos(t), math.sin(t), 0))
        c = Vector((cx, cy, 0))
        C.tabla(p, c + u * r0 + Vector((0, 0, z0)), c + u * r1 + Vector((0, 0, z1)), a, a, mat=mat, bisel=0, jit=0)


def _u_apuntada(semi, z0, zs, flecha, n):
    arco = kit.puntos_arco(semi, flecha, n)
    return [(-semi, z0)] + [(x, zs + z) for x, z in arco] + [(semi, z0)]


def banda(p, inner, outer, y0, y1, mat, M):
    """Marco extruido entre dos polilíneas abiertas (x, z) con igual cantidad de puntos."""
    n = len(inner)
    vs = [(x, y0, z) for x, z in inner] + [(x, y1, z) for x, z in inner] + \
         [(x, y1, z) for x, z in outer] + [(x, y0, z) for x, z in outer]
    caras = []
    for a in range(3):
        for i in range(n - 1):
            q = a * n + i
            caras.append((q, q + 1, q + n + 1, q + n))
    caras += [(0, n, 2 * n, 3 * n), (n - 1, 4 * n - 1, 3 * n - 1, 2 * n - 1)]
    bm = bmesh.new()
    bv = [bm.verts.new(v) for v in vs]
    for c in caras:
        bm.faces.new([bv[i] for i in c])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    p.add(bm, mat, M)


def vano(p, M, x, z0, ancho, alto, luz=LUZ, marco=MAR, f=None, sale=.16, n=8, parteluz=True, alfeizar=True):
    """Ventana apuntada apoyada sobre el muro (y=0). alto = hasta la punta."""
    s = ancho / 2
    fl = min(ancho * .8, alto * .45)
    zs = z0 + alto - fl
    f = f or max(.09, ancho * .14)
    M2 = M @ T(x, 0, 0)
    p.prisma(_u_apuntada(s, z0, zs, fl, n), -.03, .025, bisel=0, mat=luz, M=M2,
             desgaste=0.0, ao=1.0)
    banda(p, _u_apuntada(s, z0, zs, fl, n), _u_apuntada(s + f, z0, zs, fl + f * 1.3, n), -.02, sale, marco, M2)
    if parteluz and ancho > .5:
        p.caja((0, .06, (z0 + zs + fl * .7) / 2), (ancho * .08, .07, zs + fl * .7 - z0), bisel=0, mat=marco, M=M2)
        p.caja((0, .055, zs - .05), (ancho, .06, ancho * .07), bisel=0, mat=marco, M=M2)
    if alfeizar:
        p.caja((0, sale / 2 + .03, z0 - f * .5), (ancho + f * 3, sale + .08, f), bisel=.02, mat=marco, M=M2)


def gablete(p, M, x, z0, ancho, alto, mat=MAR, sale=.3):
    """Frontón agudo sobre un vano, con remate."""
    s = ancho / 2
    for a in (-1, 1):
        C.tabla(p, (x + a * s, sale / 2, z0), (x, sale / 2, z0 + alto), sale, ancho * .09, mat=mat, M=M,
                bisel=0, jit=0)
    p.prisma([(x - s, z0), (x + s, z0), (x, z0 + alto)], -.02, sale * .35, bisel=0, mat=mat, M=M, ao=.75)
    pinaculo(p, (x, sale / 2, z0 + alto - .1), ancho * .09, alto * .35, mat=mat, M=M)


def pinaculo(p, pos, w, h, mat=MAR, M=None):
    x, y, z = pos
    p.torno([(w * .8, z), (w * .8, z + h * .4), (w * 1.25, z + h * .46), (w * .7, z + h * .55), (.01, z + h)],
            seg=4, mat=mat, M=(M or Matrix()) @ T(x, y, 0) @ R(PI / 4), jit=0)


def contrafuerte(p, M, x, ancho, prof, alto, pisos=3, mat=MAR, remate=True):
    pts = [(-.05, 0), (prof, 0)]
    d = prof
    for k in range(pisos):
        z = alto * (k + 1) / pisos
        d2 = prof * (1 - (k + 1) / (pisos + .6))
        pts += [(d, z - .5), (d2, z + .1)]
        d = d2
    pts += [(-.05, alto + .35)]
    p.prisma(pts, x - ancho / 2, x + ancho / 2, bisel=.04, mat=mat, M=M, eje="x")
    if remate:
        pinaculo(p, (x, d * .5, alto), ancho * .36, ancho * 4.5, mat=mat, M=M)


def aguja_cono(p, r, z0, alto, cursos=10, n=8, rot=PI / 8, cx=0.0, cy=0.0, mat=TEJ, nervio=MAR, giro=0.0):
    """Chapitel en hiladas solapadas de pizarra con limas de piedra y remate."""
    rad = lambda t: r * ((1 - t) ** 1.12)
    perfil = []
    for k in range(cursos):
        a, b = k / cursos, (k + 1) / cursos
        perfil += [(rad(a) * 1.05 + .03, z0 + alto * a), (rad(b) + .015, z0 + alto * b)]
    if giro:
        loft(p, [(q, z, giro * (z - z0) / alto) for q, z in perfil], mat, n, rot, cx, cy)
    else:
        p.torno(perfil, seg=n, mat=mat, M=T(cx, cy, 0) @ R(rot), jit=0, cantos=False)
    if nervio:
        for i in range(n):
            pts = []
            for k in range(7):
                t = k / 6
                a = rot + i * TAU / n + giro * t
                q = rad(t) * 1.05 + .04
                pts.append((cx + q * math.cos(a), cy + q * math.sin(a), z0 + alto * t))
            p.tubo(pts, [max(.04, r * .045 * (1 - k / 8)) for k in range(7)], seg=4, mat=nervio, tapas=False)
    h = r * .55 + .5
    p.torno([(.05 + r * .05, z0 + alto - .3), (.09 + r * .08, z0 + alto + h * .25), (.04, z0 + alto + h * .4),
             (.02, z0 + alto + h)], seg=5, mat="oro", M=T(cx, cy, 0), jit=0)


def loft(p, aros, mat, n=8, rot=PI / 8, cx=0.0, cy=0.0, tapas=True):
    """aros = [(radio, z, giro)]: prisma facetado que puede retorcerse (caras planas trianguladas)."""
    bm = bmesh.new()
    vs = [[bm.verts.new((cx + r * math.cos(rot + g + i * TAU / n), cy + r * math.sin(rot + g + i * TAU / n), z))
           for i in range(n)] for r, z, g in aros]
    for u, v in zip(vs, vs[1:]):
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((u[i], u[j], v[j]))
            bm.faces.new((u[i], v[j], v[i]))
    if tapas:
        bm.faces.new(vs[0][::-1])
        bm.faces.new(vs[-1])
    p.add(bm, mat, rot_uv=False)


def col_prisma(p, r, z0, z1, n=8, rot=PI / 8, cx=0.0, cy=0.0):
    p.col_convexa([(cx + r * math.cos(rot + i * TAU / n), cy + r * math.sin(rot + i * TAU / n), z)
                   for i in range(n) for z in (z0, z1)])


def portal(p, M, ancho, alto, puerta=True, ordenes=3):
    """Portada abocinada (cerrada salvo que el muro tenga vano real)."""
    s = ancho / 2
    fl = ancho * .65
    zs = alto - fl
    if puerta:
        p.prisma(_u_apuntada(s, 0, zs, fl, 8), -.05, .05, bisel=0, mat="madera_viga", M=M)
        for i in range(-2, 3):
            p.caja((i * ancho / 5.4, .06, zs * .5), (.05, .03, zs), bisel=0, mat="hierro", M=M)
        for z in (.45, zs * .8):
            p.caja((0, .075, z), (ancho * .92, .03, .1), bisel=0, mat="hierro", M=M)
    for k in range(ordenes):
        a, b = s + k * .22, s + (k + 1) * .22
        banda(p, _u_apuntada(a, 0, zs, fl + k * .28, 10), _u_apuntada(b, 0, zs, fl + (k + 1) * .28, 10),
              -.02, .16 + k * .16, MAR, M)
    gablete(p, M, 0, zs + fl * .35, ancho + ordenes * .5 + .5, fl * 1.3 + 1.0, sale=.35)


def muro_vano(p, M, L, z0, z1, a, zs, fl, esp, mat=SIL, x=0.0, col=True):
    """Muro (y de -esp a 0) con vano apuntado real de ancho a centrado en x."""
    s = a / 2
    for u, v in ((-L / 2, x - s), (x + s, L / 2)):
        if v - u > .02:
            p.caja(((u + v) / 2, -esp / 2, (z0 + z1) / 2), (v - u, esp, z1 - z0), bisel=0, mat=mat, M=M)
            if col:
                p.col_caja(((u + v) / 2, -esp / 2, (z0 + z1) / 2), (v - u, esp, z1 - z0), M=M)
    pts = kit.puntos_arco(s, fl, 10)
    for mitad, k in ((pts[:6], -1), (pts[5:], 1)):
        poli = [(x + px, zs + pz) for px, pz in mitad]
        poli += [(x, z1), (x + s, z1)] if k > 0 else []
        if k < 0:
            poli += [(x, z1), (x - s, z1)]
        else:
            poli = [(x + px, zs + pz) for px, pz in mitad] + [(x + s, z1), (x, z1)]
        p.prisma(poli, -esp, 0, bisel=0, mat=mat, M=M)
    if col and z1 > zs + fl:
        p.col_caja((x, -esp / 2, (z1 + zs + fl) / 2), (a, esp, z1 - zs - fl), M=M)
    u = _u_apuntada(s, z0, zs, fl, 10)
    o = _u_apuntada(s + .22, z0, zs, fl + .3, 10)
    banda(p, u, o, -esp - .08, .12, MAR, M @ T(x, 0, 0))


def pizarra(p, x0, x1, d2, z0, alto, lado_=1, cursos=12, y0=0.0, tramos=3, M=None):
    """Faldón recto en hiladas; cumbrera en y=y0, alero en y0+lado_*d2."""
    for k in range(cursos):
        a, b = k / cursos, (k + 1) / cursos
        ya, za = y0 + lado_ * d2 * (1 - a), z0 + alto * a
        yb, zb = y0 + lado_ * d2 * (1 - b), z0 + alto * b
        poli = [(ya + lado_ * .06, za + .05), (yb + lado_ * .01, zb + .02), (yb, zb - .12), (ya, za - .1)]
        for i in range(tramos):
            u, v = x0 + (x1 - x0) * i / tramos, x0 + (x1 - x0) * (i + 1) / tramos
            p.prisma(poli, u, v, bisel=0, mat=TEJ, M=M, eje="x", jit=.012,
                     ao=p.rng.uniform(.72, 1.0))
    C.tabla(p, (x0, y0, z0 + alto + .06), (x1, y0, z0 + alto + .06), .3, .18, mat=MAR, M=M, bisel=.04, jit=0)


def piso(p, w, d, z, cx=0.0, cy=0.0, mat="losa"):
    nx, ny = max(1, round(w / 3)), max(1, round(d / 3))
    for i in range(nx):
        for j in range(ny):
            p.caja((cx - w / 2 + w / nx * (i + .5), cy - d / 2 + d / ny * (j + .5), z - .15),
                   (w / nx, d / ny, .3), bisel=0, mat=mat)
    p.col_caja((cx, cy, z - .15), (w, d, .3))


def cristal(p, pos, r, h, mat=ARC, seg=6):
    x, y, z = pos
    p.torno([(.01, z - h / 2), (r, z - h * .05), (r * .72, z + h * .18), (.01, z + h / 2)], seg=seg, mat=mat,
            M=T(x, y, 0), jit=0, cantos=False)


def anillo(p, c, r, grosor, incl=(0.0, 0.0), mat="bronce", n=28, seg=5):
    m = T(*c) @ R(incl[0], "X") @ R(incl[1], "Y")
    p.tubo([(r * math.cos(i * TAU / n), r * math.sin(i * TAU / n), 0) for i in range(n)], grosor, seg=seg,
           mat=mat, M=m, cerrado=True)


def engranaje(p, M, r, dientes=12, esp=.18, mat="bronce"):
    """En el plano XZ local, eje +y."""
    fuera, dentro = [], []
    for i in range(dientes * 4):
        a = i * TAU / (dientes * 4)
        q = r if i % 4 in (1, 2) else r * .84
        fuera.append((q * math.cos(a), q * math.sin(a)))
        dentro.append((r * .62 * math.cos(a), r * .62 * math.sin(a)))
    banda(p, dentro + [dentro[0]], fuera + [fuera[0]], 0, esp, mat, M)
    for k in range(3):
        a = k * PI / 3
        C.tabla(p, (-r * .66 * math.cos(a), esp * .5, -r * .66 * math.sin(a)),
                (r * .66 * math.cos(a), esp * .5, r * .66 * math.sin(a)), esp * .7, r * .13, mat=mat, M=M,
                bisel=0, jit=0)
    p.torno([(r * .2, 0), (r * .2, esp * 1.2), (r * .08, esp * 1.5)], seg=8, mat="hierro",
            M=M @ R(-PI / 2, "X"), jit=0)


def rosetón(p, M, z, r, luz=LUZ):
    mr = M @ T(0, 0, z) @ R(-PI / 2, "X")
    p.torno([(.01, .02), (r, .02), (r, .04)], seg=20, mat=luz, M=mr, jit=0)
    p.torno([(r, 0), (r, .22), (r + .25, .3), (r + .34, 0)], seg=20, mat=MAR, M=mr, jit=0, tapas=False)
    anillo_pts = [(r * .34 * math.cos(i * TAU / 14), .08, z + r * .34 * math.sin(i * TAU / 14)) for i in range(14)]
    p.tubo(anillo_pts, .08, seg=4, mat=MAR, M=M, cerrado=True)
    for i in range(12):
        a = i * TAU / 12
        C.tabla(p, (r * .34 * math.cos(a), .08, z + r * .34 * math.sin(a)),
                (r * math.cos(a), .08, z + r * math.sin(a)), .1, .09, mat=MAR, M=M, bisel=0, jit=0)


def banco(p, x, y, ancho=2.4, mat="madera_viga", z=0.0):
    p.caja((x, y, z + .45), (ancho, .45, .09), bisel=.02, mat=mat)
    p.caja((x, y + .2, z + .82), (ancho, .06, .3), bisel=.015, mat=mat)
    for s in (-1, 1):
        p.caja((x + s * (ancho / 2 - .08), y + .04, z + .48), (.12, .5, .96), bisel=.02, mat=mat)
    p.col_caja((x, y, z + .25), (ancho, .5, .5))


def mesa_(p, x, y, w, d, mat="madera_tabla", z=0.0):
    p.caja((x, y, z + .86), (w, d, .1), bisel=.02, mat=mat)
    for a in (-1, 1):
        for b in (-1, 1):
            p.caja((x + a * (w / 2 - .12), y + b * (d / 2 - .12), z + .41), (.14, .14, .82), bisel=.02,
                   mat="madera_viga")
    p.col_caja((x, y, z + .46), (w, d, .92))


# ------------------------------------------------------------------ agujas
@pieza
def aguja_a():
    p = Pieza("aguja_a", 11)
    prisma_n(p, 5.5, 5.3, 0, .9, SIL)
    moldura(p, 5.1, .9, .35, .2)
    tramos = [(4.6, 4.45, 1.2, 8.2), (3.8, 3.6, 8.6, 18.4), (3.15, 2.95, 18.8, 27.6)]
    for r0, r1, z0, z1 in tramos:
        zm = (z0 + z1) / 2
        prisma_n(p, r0, (r0 + r1) / 2, z0, zm)
        prisma_n(p, (r0 + r1) / 2, r1, zm, z1)
        nervios(p, r0 + .05, r1 + .05, z0, z1 + .3, a=.3)
        moldura(p, r1, z1, .5, .35)
    for i in range(8):
        if i != 1:
            vano(p, cara(i, 4.55), 0, 2.4, 1.1, 4.2, luz=LUZ if i in (0, 2) else OSC, sale=.22)
        vano(p, cara(i, 3.72), 0, 10.0, .8, 6.6, luz=LUZ if i % 3 == 0 else OSC)
        vano(p, cara(i, 3.06), -.36, 20.2, .42, 5.4, luz=LUZ if i % 2 else OSC, parteluz=False)
        vano(p, cara(i, 3.06), .36, 20.2, .42, 5.4, luz=OSC, parteluz=False)
        gablete(p, cara(i, 2.98), 0, 26.4, 1.9, 2.8, sale=.3)
    portal(p, cara(1, 4.62), 1.8, 3.8)  # paño 1 = frente (+Y)
    for i in range(8):
        a = PI / 8 + i * TAU / 8
        M = R(a - PI / 2) @ T(0, 4.4, 0)
        contrafuerte(p, M, 0, .75, 2.0, 11.0 if i % 2 else 8.5)
        pinaculo(p, (3.15 * math.cos(a), 3.15 * math.sin(a), 27.9), .26, 4.6)
    aguja_cono(p, 2.85, 28.1, 15.0, cursos=14)
    col_prisma(p, 4.7, 0, 12)
    col_prisma(p, 3.7, 12, 28)
    p.marca("luz_puerta", (0, 5.6, 3.2))
    return p, dict(musgo=.25)


@pieza
def aguja_b():
    p = Pieza("aguja_b", 12)
    prisma_n(p, 6.6, 6.4, 0, 1.0, SIL)
    prisma_n(p, 5.8, 5.6, 1.0, 9.0)
    moldura(p, 5.6, 9.0, .6, .45)
    z0, z1, G = 9.6, 46.0, math.radians(125)
    giro = lambda z: G * (z - z0) / (z1 - z0)
    rad = lambda z: 4.9 - 2.2 * (z - z0) / (z1 - z0)
    N = 22
    zs = [z0 + (z1 - z0) * i / N for i in range(N + 1)]
    loft(p, [(rad(z), z, giro(z)) for z in zs], MAR)
    for i in range(8):  # limas en espiral
        pts = []
        for z in zs[::2]:
            a = PI / 8 + i * TAU / 8 + giro(z)
            pts.append(((rad(z) + .04) * math.cos(a), (rad(z) + .04) * math.sin(a), z))
        p.tubo(pts, [.24 - .09 * k / len(pts) for k in range(len(pts))], seg=4, mat=MAR, tapas=False)
    for k in range(26):  # ventanas en hélice
        z = 11.0 + k * 1.3
        if z > z1 - 4:
            break
        for i in ((k * 3) % 8, (k * 3 + 4) % 8):
            M = cara(i, rad(z + 1) + .06, 0, rot=PI / 8 + giro(z + 1))
            vano(p, M, 0, z, .55, 2.5, luz=LUZ if (k + i) % 3 == 0 else OSC, parteluz=False, alfeizar=False, n=6)
    for z in (24.0, 37.0):
        moldura(p, rad(z) - .05, z, .45, .4, rot=PI / 8 + giro(z))
    moldura(p, rad(z1), z1, .8, .7, rot=PI / 8 + G)
    for i in range(8):
        a = PI / 8 + i * TAU / 8 + G
        pinaculo(p, (3.1 * math.cos(a), 3.1 * math.sin(a), z1 + .5), .24, 6.5 if i % 2 else 4.5)
    aguja_cono(p, 2.5, z1 + .8, 17.0, cursos=15, rot=PI / 8 + G, giro=math.radians(60))
    for i in range(8):
        M = cara(i, 5.7)
        if i != 1:
            vano(p, M, 0, 2.6, 1.3, 5.0, luz=LUZ if i % 2 == 0 else OSC, sale=.25)
    portal(p, cara(1, 5.72), 2.0, 4.4)
    for i in range(8):
        a = PI / 8 + i * TAU / 8
        contrafuerte(p, R(a - PI / 2) @ T(0, 5.55, 0), 0, .85, 2.3, 12.5 if i % 2 else 9.5)
    col_prisma(p, 5.9, 0, 9.6)
    col_prisma(p, 4.6, 9.6, 30)
    p.marca("luz_puerta", (0, 6.8, 3.5))
    return p, dict(musgo=.25)


@pieza
def aguja_c():
    p = Pieza("aguja_c", 13)
    prisma_n(p, 9.8, 9.6, 0, .8, SIL)
    prisma_n(p, 8.8, 8.7, .8, 1.5, SIL)
    tramos = [(7.4, 6.9, 1.5, 22.0), (5.8, 5.4, 22.8, 40.0), (4.7, 4.4, 40.8, 54.0), (3.9, 3.7, 54.8, 65.0)]
    for k, (r0, r1, z0, z1) in enumerate(tramos):
        med = [r0 + (r1 - r0) * i / 3 for i in range(4)]
        for i in range(3):
            prisma_n(p, med[i], med[i + 1], z0 + (z1 - z0) * i / 3, z0 + (z1 - z0) * (i + 1) / 3)
        nervios(p, r0 + .08, r1 + .08, z0, z1 + .4, a=.42)
        moldura(p, r1, z1, .8, .65)
        for i in range(8):
            a = PI / 8 + i * TAU / 8
            pinaculo(p, ((r1 + .35) * math.cos(a), (r1 + .35) * math.sin(a), z1 + .5), .26, 5.0 - k * .4)
    for i in range(8):
        if i != 1:
            vano(p, cara(i, 7.3), 0, 3.0, 1.8, 7.0, luz=LUZ if i % 2 == 0 else OSC, sale=.3)
        vano(p, cara(i, 7.05), 0, 12.5, 1.2, 7.6, luz=OSC if i % 2 == 0 else LUZ)
        for x in (-.6, .6):
            vano(p, cara(i, 5.65), x, 25.5, .65, 11.5, luz=LUZ if (i + (x > 0)) % 4 == 0 else OSC, parteluz=False)
        vano(p, cara(i, 4.58), 0, 43.0, 1.0, 9.0, luz=LUZ if i % 3 == 1 else OSC)
        vano(p, cara(i, 3.82), 0, 56.5, .9, 6.8, luz=ARC if i % 2 else OSC)
        gablete(p, cara(i, 6.9), 0, 20.2, 3.4, 4.2, sale=.4)
        gablete(p, cara(i, 3.72), 0, 63.2, 2.0, 3.2, sale=.3)
    portal(p, cara(1, 7.42), 2.8, 6.0, ordenes=4)
    for i in range(8):  # contrafuertes y arbotantes
        a = PI / 8 + i * TAU / 8
        M = R(a - PI / 2)
        contrafuerte(p, M @ T(0, 11.0, 0), 0, 1.0, 1.7, 9.5, pisos=2)
        p.prisma([(11.2, 7.0), (11.2, 9.6), (9.0, 12.6), (6.6, 17.2), (6.6, 14.6), (8.8, 10.6)], -.28, .28,
                 bisel=.05, mat=MAR, M=M, eje="x")
        contrafuerte(p, M @ T(0, 7.0, 0), 0, .8, 1.4, 18.0)
    # corona hueca
    prisma_n(p, 3.6, 2.6, 65.8, 66.8, TEJ)
    perfil = [(3.9, 65.6), (5.4, 70.0), (5.8, 74.5), (4.6, 79.5), (2.6, 84.0), (1.35, 87.5)]
    for i in range(8):
        a = PI / 8 + i * TAU / 8
        u = (math.cos(a), math.sin(a))
        alto = perfil if i % 2 == 0 else perfil[:4]
        p.tubo([(r * u[0], r * u[1], z) for r, z in alto], [.55 - .075 * k for k in range(len(alto))],
               seg=5, mat=MAR)
        r, z = alto[-1]
        pinaculo(p, (r * u[0], r * u[1], z - .3), .2, 2.8 if i % 2 else 2.5)
        for r, z in perfil[1:4]:
            pinaculo(p, ((r + .3) * u[0], (r + .3) * u[1], z - .2), .16, 2.2)
    anillo(p, (0, 0, 70.0), 5.4, .18, mat="oro", n=32)
    anillo(p, (0, 0, 79.5), 4.6, .14, mat="oro", n=32)
    cristal(p, (0, 0, 75.0), 1.9, 8.0)
    for k in range(5):
        a = k * TAU / 5
        cristal(p, (3.1 * math.cos(a), 3.1 * math.sin(a), 72.5 + (k % 3) * 2.2), .4, 1.7)
    anillo(p, (0, 0, 75.0), 2.9, .09, incl=(.35, .15), mat=ARC, n=36, seg=4)
    col_prisma(p, 7.5, 0, 22)
    col_prisma(p, 5.6, 22, 40)
    for i in range(8):
        a = PI / 8 + i * TAU / 8
        p.col_caja((0, 11.8, 4.7), (1.0, 1.8, 9.4), M=R(a - PI / 2))
    p.marca("luz_corona", (0, 0, 75.0))
    p.marca("luz_puerta", (0, 8.6, 5.0))
    return p, dict(musgo=.25)


# ------------------------------------------------------------------ casas góticas
def local_(p, w, d, yb, zg, xp):
    """Planta baja de una tienda: paredes, vano real en xp, puerta abierta, zócalo, vigas y piso de tablas."""
    e, y0 = .35, -d / 2
    fondo = y0 + e
    frente = yb - .4
    muro_vano(p, T(0, yb, 0), w, 0, zg, 1.9, 1.95, 1.05, .4, mat=SIL, x=xp)
    p.caja((0, y0 + e / 2, zg / 2), (w, e, zg), bisel=0, mat=SIL)
    p.col_caja((0, y0 + e / 2, zg / 2), (w, e, zg))
    for s in (-1, 1):
        p.caja((s * (w / 2 - e / 2), (fondo + frente) / 2, zg / 2), (e, frente - fondo, zg), bisel=0, mat=SIL)
        p.col_caja((s * (w / 2 - e / 2), (fondo + frente) / 2, zg / 2), (e, frente - fondo, zg))
    li, lf = w - 2 * e, frente - fondo
    n = round(li / .3)
    for i in range(n):  # piso de tablas a lo largo
        p.caja((-li / 2 + li / n * (i + .5), (fondo + frente) / 2, .0), (li / n - .012, lf, .12), bisel=.006, mat="madera_tabla",
               ao=p.rng.uniform(.78, 1))
    p.caja((xp, yb - .2, .0), (1.9, .44, .12), bisel=.01, mat="losa")
    p.col_caja((0, (fondo + yb) / 2, -.09), (w, yb - fondo, .3))
    # revoque arriba, zócalo de madera abajo
    paredes = [(T(0, fondo, 0), li, None), (T(-li / 2, (fondo + frente) / 2, 0) @ R(-PI / 2), lf, None),
               (T(li / 2, (fondo + frente) / 2, 0) @ R(PI / 2), lf, None), (T(0, frente, 0) @ R(PI), li, -xp)]
    for M, L, hueco in paredes:
        tramos = [(-L / 2, L / 2)] if hueco is None else [(-L / 2, hueco - 1.2), (hueco + 1.2, L / 2)]
        for u, v in tramos:
            if v - u < .1:
                continue
            p.caja(((u + v) / 2, .02, 2.45), (v - u, .04, zg - 1.1), bisel=0, mat="revoque", M=M)
            m = max(1, round((v - u) / .42))
            for i in range(m):
                p.caja((u + (v - u) / m * (i + .5), .035, .56), ((v - u) / m - .015, .07, 1.0), bisel=.012, mat="madera_viga", M=M)
            p.caja(((u + v) / 2, .06, 1.1), (v - u, .12, .1), bisel=.02, mat="madera_tabla", M=M)
    for i in range(4):  # vigas del techo
        p.caja((0, fondo + lf / 4 * (i + .5), zg - .14), (li, .24, .26), bisel=.03, mat="madera_viga")
    p.caja((0, (fondo + frente) / 2, zg - .02), (li, lf, .05), bisel=0, mat="madera_tabla")
    # hoja de la puerta, abierta contra la pared
    H = T(xp + .98, frente - .04, 0) @ R(math.radians(-100))
    p.caja((-.9, 0, 1.3), (1.78, .09, 2.5), bisel=.02, mat="madera_viga", M=H)
    for z in (.5, 2.1):
        p.caja((-.9, -.06, z), (1.6, .03, .1), bisel=0, mat="hierro", M=H)
    p.marca("spot_mostrador", (0, fondo + 1.35, .06))
    p.marca("spot_puerta_adentro", (xp, frente - .9, .06))
    p.marca("luz_local", (0, (fondo + frente) / 2 - .3, 2.9))


def casa_gotica(nombre, seed, w, pisos, variante, tienda=False, muro=None, entramado=False):
    """muro: de qué son las plantas altas. entramado: vigas a la vista en vez de pilastras y pináculos de piedra."""
    muro = muro or MAR
    p = Pieza(nombre, seed)
    rng = p.rng
    d, zg, hp = 9.0, 4.0, 3.1
    H = zg + hp * pisos
    yf = d / 2
    yb = yf - 1.9  # fondo de la recova
    front = T(0, yf, 0)
    # planta baja retirada + recova
    nb = 3 if w > 8.5 else 2
    ab = w / nb
    if tienda:
        local_(p, w, d, yb, zg, -w / 2 + ab * ((1 if variante != 2 else 0) + .5))
    else:
        p.caja((0, (-d / 2 + yb) / 2, zg / 2), (w, yb + d / 2, zg), bisel=0, mat=SIL)
        p.col_caja((0, (-d / 2 + yb) / 2, zg / 2), (w, yb + d / 2, zg))
    piso(p, w, 1.9, .06, cy=(yb + yf) / 2)
    for i in range(nb + 1):
        x = -w / 2 + ab * i
        an = .55 if 0 < i < nb else .32
        x = max(-w / 2 + an / 2, min(w / 2 - an / 2, x))
        p.caja((x, yf - .3, 1.1), (an, .6, 2.2), bisel=.05, mat=MAR)
        p.caja((x, yf - .3, .2), (an + .12, .72, .4), bisel=.05, mat=SIL)
        p.caja((x, yf - .3, 2.27), (an + .14, .74, .16), bisel=.03, mat=MAR)
        p.col_caja((x, yf - .3, 1.2), (an, .6, 2.4))
    for i in range(nb):
        x = -w / 2 + ab * (i + .5)
        s = ab / 2 - .22
        pts = kit.puntos_arco(s, 1.45, 10)
        for mitad, k in ((pts[:6], -1), (pts[5:], 1)):
            borde = x + k * ab / 2
            poli = [(x + px, 2.25 + pz) for px, pz in mitad]
            poli += [(borde, 3.7), (borde, zg), (x, zg)] if k > 0 else []
            if k < 0:
                poli = [(borde, 2.25)] + poli + [(x, zg), (borde, zg)]
            else:
                poli = [(x + px, 2.25 + pz) for px, pz in mitad] + [(borde, 2.25), (borde, zg), (x, zg)]
            p.prisma(poli, -.55, 0, bisel=0, mat=SIL, M=front)
        banda(p, _u_apuntada(s, 2.25, 2.25, 1.45, 10), _u_apuntada(s + .18, 2.25, 2.25, 1.68, 10),
              -.6, .08, MAR, front @ T(x, 0, 0))
        M = T(0, yb, 0)
        if i == (1 if variante != 2 else 0):
            portal(p, M @ T(x, 0, 0), 1.9 if tienda else 1.5, 3.2 if tienda else 3.1, puerta=not tienda, ordenes=1)
            p.marca("spot_puerta", (x, yb + .9, 0))
        else:
            vano(p, M, x, .9, min(2.0, ab - 1.4), 2.4, sale=.14)
            if tienda:  # la misma ventana, por dentro
                vano(p, T(0, yb - .4, 0) @ R(PI), -x, .9, min(2.0, ab - 1.4), 2.4, sale=.08, marco="madera_viga")
        p.cadena((x, yf - 1.0, 4.0), (x, yf - 1.0, 3.35), eslabon=.14, grosor=.018)
        cristal(p, (x, yf - 1.0, 3.15), .14, .4, mat=LUZ)
    p.marca("luz_recova", (0, yf - 1.0, 3.0))
    p.caja((0, yf - .95, zg - .06), (w, 1.9, .16), bisel=0, mat="madera_tabla")
    # plantas altas
    for k in range(pisos):
        z = zg + hp * k
        p.caja((0, 0, z + hp / 2), (w, d, hp), bisel=0, mat=muro if k < pisos - 1 or variante != 1 else SIL)
        p.caja((0, yf + .08, z + .08), (w, .28, .24), bisel=.05, mat=MAR)
        p.caja((0, yf + .03, z + .28), (w, .16, .14), bisel=.03, mat=MAR)
        n = 3 if w < 9.5 else 4
        for i in range(n):
            x = -w / 2 + w / n * (i + .5)
            if variante == 2 and i == 0:
                continue
            luz = LUZ if rng.random() < .5 else OSC
            alto = 2.35 - .2 * (k == pisos - 1)
            if (variante == 0 and k == 1) or (variante == 1 and k == 0):
                for s in (-.34, .34):
                    vano(p, front, x + s, z + .55, .46, alto - .1, luz=luz, parteluz=False, alfeizar=False, f=.08)
                p.caja((x, yf + .12, z + .45), (1.5, .3, .14), bisel=.03, mat=MAR)
                gablete(p, front, x, z + .55 + alto - .15, 1.45, .75, sale=.18)
            else:
                vano(p, front, x, z + .55, .95, alto, luz=luz)
        p.caja((0, -d / 2 - .06, z + .1), (w, .2, .2), bisel=0, mat=MAR)
        for x in (-w / 4, w / 4):  # fondo
            vano(p, R(PI) @ T(0, yf, 0), x, z + .7, .8, 1.7, luz=LUZ if rng.random() < .3 else OSC,
                 parteluz=False, n=5)
    if entramado:  # postes, travesaños y cruces de roble sobre el revoque
        for k in range(pisos):
            z = zg + hp * k
            for zz in (z + .5, z + hp - .12):
                p.caja((0, yf + .07, zz), (w, .16, .2), bisel=.02, mat="madera_viga")
            for i in range(n + 1):
                x = max(-w / 2 + .11, min(w / 2 - .11, -w / 2 + w / n * i))
                p.caja((x, yf + .08, z + hp / 2), (.22, .18, hp), bisel=.02, mat="madera_viga")
            for i in range(n):  # tornapuntas a los lados de cada ventana
                x = -w / 2 + w / n * (i + .5)
                for s in (-1, 1):
                    C.tabla(p, (x + s * (w / n / 2 - .12), yf + .06, z + hp - .3), (x + s * .62, yf + .06, z + .6), .13, .12, mat="madera_viga", bisel=.01, jit=0)
            for s in (-1, 1):  # y en los costados
                for zz in (z + .1, z + hp - .1):
                    p.caja((s * (w / 2 + .02), 0, zz), (.12, d, .2), bisel=.02, mat="madera_viga")
                for y in (-d / 2 + .15, -d / 4, 0, d / 4, d / 2 - .15):
                    p.caja((s * (w / 2 + .02), y, z + hp / 2), (.12, .2, hp), bisel=.02, mat="madera_viga")
    # pilastras finas entre tramos (líneas verticales)
    n = 3 if w < 9.5 else 4
    for i in range(0 if entramado else n + 1):
        x = -w / 2 + w / n * i
        an = .34
        x = max(-w / 2 + an / 2, min(w / 2 - an / 2, x))
        if variante == 2 and i in (0, 1):
            continue
        p.caja((x, yf + .09, (2.3 + H) / 2), (an, .2, H - 2.3), bisel=.04, mat=MAR)
        p.caja((x, yf + .2, (2.3 + zg + hp) / 2), (an * .55, .1, zg + hp - 2.3), bisel=.02, mat=MAR)
        pinaculo(p, (x, yf + .12, H + .25), .17, 1.9 if i in (0, n) else 1.3)
    p.caja((0, yf + .16, H + .08), (w, .5, .22), bisel=.06, mat=MAR)
    p.caja((0, yf + .06, H - .16), (w, .3, .28), bisel=.03, mat=MAR)
    # techo empinado, hastiales escalonados en los costados
    alto = 4.6 + (.7 if variante == 0 else 0)
    for s in (1, -1):
        pizarra(p, -w / 2 + .2, w / 2 - .2, d / 2 + .35, H + .1, alto, lado_=s, cursos=13)
    for s in (-1, 1):
        x = s * (w / 2 - .175)
        p.prisma([(-d / 2, H), (d / 2, H), (0, H + alto + .15)], x - .17, x + .17, bisel=0, mat=muro, eje="x")
        for lado_ in (-1, 1):
            C.tabla(p, (x, lado_ * (d / 2), H + .3), (x, 0, H + alto + .4), .35, .24, mat=MAR, bisel=.03, jit=0)
        pinaculo(p, (x, 0, H + alto + .2), .18, 1.7)
    # chimeneas
    for x, y in ((-w / 2 + .8, -1.2), (w / 2 - 1.3, -2.0)):
        zc = H + alto * (1 - abs(y) / (d / 2 + .35))
        p.caja((x, y, zc + .5), (.55, .7, 2.4), bisel=.04, mat=SIL)
        p.caja((x, y, zc + 1.75), (.7, .85, .16), bisel=.03, mat=MAR)
        for s in (-.18, .18):
            p.torno([(.1, zc + 1.8), (.08, zc + 2.3)], seg=6, mat="hierro", M=T(x, y + s, 0), jit=0)
    buhardillas = [-w / 4, w / 4] if variante in (0, 3) else ([-w / 2 + 1.6, w / 2 - 1.6] if variante == 1 else [w / 5])
    for x in buhardillas:
        y = yf - 1.0
        z = H + .7
        p.caja((x, y - .6, z + .75), (1.25, 1.6, 1.5), bisel=0, mat=MAR)
        vano(p, T(0, y + .2, 0), x, z + .2, .6, 1.2, parteluz=False)
        p.prisma([(x - .75, z + 1.5), (x + .75, z + 1.5), (x, z + 2.75)], y - 1.7, y + .2, bisel=0, mat=TEJ)
        gablete(p, T(0, y + .1, 0), x, z + 1.5, 1.6, 1.3, sale=.22)
    if variante == 1:  # frontón central alto
        s = 1.9
        p.prisma([(-s, H), (s, H), (s, H + 2.0), (0, H + 4.9), (-s, H + 2.0)], yf - 1.6, yf + .08, bisel=.03, mat=MAR)
        for k in (-1, 1):
            C.tabla(p, (k * (s + .1), yf - .6, H + 2.0), (0, yf - .6, H + 5.1), 2.1, .2, mat=TEJ, bisel=.02, jit=0)
            C.tabla(p, (k * (s + .1), yf + .2, H + 2.0), (0, yf + .2, H + 5.1), .3, .24, mat=MAR, bisel=.02, jit=0)
            pinaculo(p, (k * s, yf + .1, H + 1.9), .2, 2.4)
        rosetón(p, T(0, yf + .08, 0), H + 1.7, .75)
        pinaculo(p, (0, yf + .05, H + 4.95), .2, 2.0)
    if variante == 2:  # torrecilla en voladizo
        cx, cy, r = -w / 2 + 1.55, yf - .1, 1.45
        p.torno([(.12, 2.6), (.45, 3.1), (.55, 3.25), (r, 4.2)], seg=8, mat=MAR, M=T(cx, cy, 0) @ R(PI / 8), jit=0)
        top = H + 1.8
        prisma_n(p, r, r, 4.2, top, cx=cx, cy=cy)
        nervios(p, r + .03, r + .03, 4.2, top, a=.18, cx=cx, cy=cy)
        for k in range(pisos + 1):
            moldura(p, r, zg + hp * k if k < pisos else top, .3, .18, cx=cx, cy=cy)
        for k in range(pisos):
            for i in (0, 1, 2):
                vano(p, cara(i, r, cx=cx, cy=cy), 0, zg + hp * k + .6, .55, 2.0,
                     luz=LUZ if (i + k) % 2 else OSC, parteluz=False, n=5)
        aguja_cono(p, r + .2, top + .25, 5.6, cursos=8, cx=cx, cy=cy)
    p.col_caja((0, 0, (zg + H) / 2), (w, d, H - zg))
    p.col_convexa([(sx * w / 2, sy, z) for sx in (-1, 1) for sy, z in ((-d / 2, H), (d / 2, H), (0, H + alto))])
    p.marca("luz_ventana", (w / 6, yf + .8, zg + 1.6))
    return p, dict(musgo=.3)


# Casas de barrio: más angostas y menos nobles, para que las calles no sean todas iguales.
@pieza
def edificio_d():
    return casa_gotica("edificio_d", 24, 6.5, 3, 0, muro="revoque")


@pieza
def edificio_e():
    return casa_gotica("edificio_e", 25, 8.5, 2, 3, muro="revoque", entramado=True)


@pieza
def edificio_a():
    return casa_gotica("edificio_a", 21, 8.0, 2, 0)


@pieza
def edificio_b():
    return casa_gotica("edificio_b", 22, 9.0, 3, 1)


@pieza
def edificio_c():
    return casa_gotica("edificio_c", 23, 10.0, 2, 2)


# Las mismas tres casas con la planta baja abierta: los locales de la Calle de los Oficios (src/world/build/poi_comercios.gd).
@pieza
def tienda_a():
    return casa_gotica("tienda_a", 21, 8.0, 2, 0, tienda=True)


@pieza
def tienda_b():
    return casa_gotica("tienda_b", 22, 9.0, 3, 1, tienda=True)


@pieza
def tienda_c():
    return casa_gotica("tienda_c", 23, 10.0, 2, 2, tienda=True)


# ------------------------------------------------------------------ sedes
@pieza
def sede_orden():
    p = Pieza("sede_orden", 31)
    w, d, H, t, alto = 13.0, 18.0, 9.0, .7, 6.2
    piso(p, w - .2, d - .2, .1)
    p.caja((0, d / 2 + .5, .02), (4.6, 1.2, .12), bisel=.03, mat=SIL)
    for k, L, a in ((0, w, 0), (1, d - 2 * t, -PI / 2), (2, w, PI), (3, d - 2 * t, PI / 2)):
        M = R(a) @ T(0, (d if k % 2 == 0 else w) / 2, 0)
        if k == 0:
            muro_vano(p, M, L, 0, H, 2.6, 2.7, 1.7, t, mat=MAR)
        else:
            p.caja((0, -t / 2, H / 2), (L, t, H), bisel=0, mat=MAR, M=M)
            p.col_caja((0, -t / 2, H / 2), (L, t, H), M=M)
        if k:
            p.caja((0, .1, .5), (L, .2, 1.0), bisel=.04, mat=SIL, M=M)
        p.caja((0, .12, H - .1), (L + .2, .3, .35), bisel=.05, mat="oro", M=M)
        if k % 2:
            for i in range(3):
                x = -L / 2 + L / 3 * (i + .5)
                vano(p, M, x, 3.0, 1.2, 5.0)
                vano(p, M @ T(0, -t, 0) @ R(PI), -x, 3.0, 1.2, 5.0, sale=.08)
            for i in range(4):
                contrafuerte(p, M, -L / 2 + .5 + (L - 1) / 3 * i, .7, 1.5, H + .6)
    front = T(0, d / 2, 0)
    banda(p, _u_apuntada(1.55, 0, 2.7, 2.0, 10), _u_apuntada(1.85, 0, 2.7, 2.4, 10), -.02, .3, "oro", front)
    banda(p, _u_apuntada(1.85, 0, 2.7, 2.4, 10), _u_apuntada(2.2, 0, 2.7, 2.85, 10), -.02, .18, MAR, front)
    gablete(p, front, 0, 5.0, 4.8, 2.6, sale=.4)
    # hastiales y techo (cumbrera a lo largo de Y)
    for s in (-1, 1):
        y = s * (d / 2 - .3)
        p.prisma([(-w / 2, H), (w / 2, H), (0, H + alto)], y - .3, y + .3, bisel=0, mat=MAR)
        for k in (-1, 1):
            C.tabla(p, (k * (w / 2 + .1), s * d / 2, H + .2), (0, s * d / 2, H + alto + .35), .5, .3,
                    mat="oro", bisel=.04, jit=0)
        pinaculo(p, (0, s * d / 2, H + alto + .2), .3, 3.0, mat="oro")
    for s in (-1, 1):
        pizarra(p, -d / 2 + .5, d / 2 - .5, w / 2 + .2, H + .05, alto, lado_=s, cursos=14, tramos=4,
                M=R(PI / 2))
    rosetón(p, front, 10.3, 1.55)
    # torreones
    for s in (-1, 1):
        cx, cy = s * (w / 2 + .3), d / 2 - .4
        prisma_n(p, 1.75, 1.7, 0, 1.0, SIL, cx=cx, cy=cy)
        prisma_n(p, 1.55, 1.5, 1.0, 8.0, MAR, cx=cx, cy=cy)
        prisma_n(p, 1.5, 1.4, 8.0, 14.5, MAR, cx=cx, cy=cy)
        nervios(p, 1.58, 1.43, 1.0, 14.6, a=.2, cx=cx, cy=cy)
        moldura(p, 1.5, 8.0, .4, .22, mat="oro", cx=cx, cy=cy)
        moldura(p, 1.4, 14.5, .55, .35, mat="oro", cx=cx, cy=cy)
        for i in (0, 1, 2, 7) if s > 0 else (0, 1, 2, 3):
            vano(p, cara(i, 1.45, cx=cx, cy=cy), 0, 10.2, .5, 3.4, parteluz=False, n=5)
        aguja_cono(p, 1.6, 15.0, 7.5, cursos=9, cx=cx, cy=cy, nervio="oro")
        p.col_caja((cx, cy, 7), (2.8, 2.8, 14))
        p.marca("luz_antorcha_%s" % ("e" if s > 0 else "o"), (s * 2.5, d / 2 + .6, 3.0))
        p.tubo([(s * 2.5, d / 2, 2.5), (s * 2.5, d / 2 + .3, 2.75)], .04, seg=5, mat="oro")
        cristal(p, (s * 2.5, d / 2 + .35, 3.0), .14, .45, mat=LUZ)
    # interior: pilares, nervaduras, altar, estudio
    for y in (-3.0, 1.0, 5.0):
        for s in (-1, 1):
            x = s * 3.6
            prisma_n(p, .5, .46, 0, .7, SIL, cx=x, cy=y)
            prisma_n(p, .3, .28, .7, 6.0, MAR, cx=x, cy=y)
            moldura(p, .28, 6.0, .4, .2, mat="oro", cx=x, cy=y)
            p.col_caja((x, y, 3), (.6, .6, 6))
        pts = [(x, y, 6.3 + z) for x, z in kit.puntos_arco(3.6, 3.4, 12)]
        p.tubo(pts, .16, seg=5, mat=MAR)
        for s in (-1, 1):
            C.tabla(p, (s * 3.6, y, 6.4), (s * (w / 2 - t), y, 7.6), .22, .22, mat=MAR, bisel=0, jit=0)
    y0 = -d / 2 + t
    for k in range(2):
        p.caja((0, y0 + 1.7 - k * .25, .1 + .1 + k * .18), (6.4 - k * 1.0, 3.4 - k * .5, .2), bisel=.04, mat=MAR)
    p.col_convexa([(sx * 3.2, y, z) for sx in (-1, 1) for y, z in ((y0 + 4.0, .1), (y0 + 3.0, .46), (y0, .46), (y0, .1))])
    p.caja((0, y0 + 1.1, 1.0), (2.6, .9, 1.0), bisel=.06, mat=MAR)
    p.caja((0, y0 + 1.1, 1.55), (2.9, 1.1, .12), bisel=.03, mat="oro")
    p.col_caja((0, y0 + 1.1, 1.0), (2.9, 1.1, 1.2))
    for s in (-1, 1):
        p.torno([(.12, 1.6), (.04, 1.7), (.035, 2.05), (.09, 2.1)], seg=8, mat="oro", M=T(s * 1.05, y0 + 1.1, 0))
        cristal(p, (s * 1.05, y0 + 1.1, 2.24), .06, .22, mat="emisivo_fuego")
        p.tela((s * 3.9, y0 + .1, 7.4), 1.5, 4.6, borde="punta", nx=8, nz=8)
    rosetón(p, T(0, y0, 0), 5.4, 1.5)
    for y in (-1.0, 1.2, 3.4):
        for s in (-1, 1):
            banco(p, s * 1.7, y, 2.0, z=.1)
            p.marca("mueble_banco_%d" % len([m for m in p.marcas if m[0].startswith("mueble_banco")]),
                    (s * 1.7, y, .1))
    mesa_(p, -4.7, -5.6, 1.9, 1.0, z=.1)
    for i in range(14):
        p.caja((-w / 2 + t + .18, -6.6 + i * .19, 1.9 + p.rng.uniform(-.03, .03)), (.26, .13, .4), bisel=0,
               mat=("cuero", "tela", "madera_viga")[i % 3])
    for z in (1.0, 1.65, 2.35):
        p.caja((-w / 2 + t + .2, -5.3, z), (.4, 3.0, .08), bisel=.01, mat="madera_tabla")
    p.marca("mueble_escritorio", (-4.7, -5.6, .1))
    p.marca("spot_altar", (0, y0 + 2.4, .46))
    p.marca("spot_estudio", (-4.7, -4.6, .1))
    p.marca("spot_patio", (0, d / 2 + 4.0, 0))
    p.marca("spot_puerta", (0, d / 2 + 1.5, 0))
    p.marca("luz_altar", (0, y0 + 2.2, 3.2))
    p.marca("luz_nave", (0, 2.0, 5.5))
    p.marca("luz_estudio", (-4.5, -5.2, 2.6))
    return p, dict(musgo=.25)


@pieza
def sede_circulo():
    p = Pieza("sede_circulo", 32)
    r, H, t = 8.0, 8.0, .7
    a = r * math.cos(PI / 8)
    L = 2 * r * math.sin(PI / 8)
    MURO = "obsidiana"
    p.torno([(.01, -.2), (r - .1, -.2), (r - .1, .1), (.01, .1)], seg=8, mat="losa", M=R(PI / 8), jit=0, tapas=False)
    col_prisma(p, r - .1, -.2, .1)
    p.caja((0, a + .5, .02), (3.6, 1.2, .12), bisel=.03, mat=SIL)
    for i in range(8):
        M = cara(i, r)
        frente = i == 1
        if frente:
            muro_vano(p, M, L, 0, H, 2.2, 2.6, 1.3, t, mat=MURO)
            banda(p, _u_apuntada(1.35, 0, 2.6, 1.6, 10), _u_apuntada(1.65, 0, 2.6, 2.0, 10), -.02, .26, MAR, M)
            gablete(p, M, 0, 4.2, 3.6, 2.6, sale=.35)
        else:
            p.caja((0, -t / 2, H / 2), (L, t, H), bisel=0, mat=MURO, M=M)
            p.col_caja((0, -t / 2, H / 2), (L, t, H), M=M)
            p.caja((0, .1, .5), (L, .2, 1.0), bisel=.04, mat=SIL, M=M)
            vano(p, M, 0, 2.6, 1.3, 4.4, luz=ARC if i % 2 else LUZ)
            vano(p, M @ T(0, -t, 0) @ R(PI), 0, 2.6, 1.3, 4.4, luz=ARC if i % 2 else LUZ, sale=.06, marco="bronce")
        p.caja((0, .14, H - .15), (L + .3, .4, .4), bisel=.06, mat=MAR, M=M)
        p.caja((0, .12, H - .55), (L, .06, .09), bisel=0, mat=ARC, M=M)
    nervios(p, r + .1, r + .1, 0, H + .3, a=.45)
    for i in range(8):
        ang = PI / 8 + i * TAU / 8
        contrafuerte(p, R(ang - PI / 2) @ T(0, r, 0), 0, .6, 1.3, H + 1.0)
    # cúpula con ranura para el telescopio (hacia -X, +Y)
    dome = [(r * .98 * math.cos(k * PI / 2 / 8), H + 6.2 * math.sin(k * PI / 2 / 8)) for k in range(8)]
    dome.append((.9, H + 6.2))
    giro = math.radians(150)
    arco = TAU - math.radians(34)
    p.torno(dome, seg=22, mat=TEJ, M=R(giro), jit=0, arco=arco, tapas=False, cantos=False)
    p.torno([(q - .25, z - .12) for q, z in dome][::-1], seg=22, mat=MURO, M=R(giro), jit=0, arco=arco,
            tapas=False, cantos=False)
    for k in range(9):
        ang = giro + arco * k / 8
        p.tubo([((q + .06) * math.cos(ang), (q + .06) * math.sin(ang), z) for q, z in dome],
               .17 if k in (0, 8) else .09, seg=4, mat="bronce" if k in (0, 8) else MAR)
    moldura(p, r - .25, H - .05, .35, .35, mat=MAR)
    anillo(p, (0, 0, H + 6.25), .95, .16, mat="bronce")
    cristal(p, (0, 0, H + 7.8), .4, 1.8)
    ang = giro - math.radians(17)
    u = Vector((math.cos(ang), math.sin(ang), 0))
    a0, a1 = u * 2.2 + Vector((0, 0, H + 1.6)), u * 9.6 + Vector((0, 0, H + 7.6))
    p.tubo([a0, a0.lerp(a1, .5), a0.lerp(a1, .52), a1], [.55, .55, .72, .72], seg=10, mat="bronce")
    p.tubo([a1, a1.lerp(a0, -.03)], [.8, .8], seg=10, mat="oro")
    C.tabla(p, (0, 0, H - .2), a0.lerp(a1, .12), .35, .35, mat="bronce", bisel=0, jit=0)
    C.tabla(p, (-a + .3, 0, H - .3), (a - .3, 0, H - .3), .3, .35, mat="madera_viga", jit=0)
    # agujas satélite
    for s in (-1, 1):
        cx, cy = s * 8.6, 3.6
        prisma_n(p, 1.15, 1.0, 0, 12.0, MURO, cx=cx, cy=cy)
        nervios(p, 1.18, 1.03, 0, 12.2, a=.18, cx=cx, cy=cy)
        moldura(p, 1.0, 12.0, .45, .3, cx=cx, cy=cy)
        for i in (0, 1, 2) if s > 0 else (1, 2, 3):
            vano(p, cara(i, 1.05, cx=cx, cy=cy), 0, 8.2, .36, 2.8, luz=ARC, parteluz=False, n=5)
        aguja_cono(p, 1.15, 12.4, 8.0, cursos=9, cx=cx, cy=cy)
        p.col_caja((cx, cy, 6), (1.9, 1.9, 12))
    # planetario (orrery)
    prisma_n(p, 1.3, 1.15, .1, .6, MAR)
    p.torno([(.3, .6), (.14, .9), (.1, 2.6), (.2, 2.75)], seg=8, mat="bronce", jit=0)
    cristal(p, (0, 0, 3.15), .36, .85, mat=LUZ)
    for k, (q, z, inc) in enumerate(((1.0, 2.9, .12), (1.7, 3.1, -.18), (2.45, 2.85, .1), (3.2, 3.3, -.08))):
        anillo(p, (0, 0, z), q, .035, incl=(inc, inc * .6), mat="bronce" if k % 2 else "oro", n=36, seg=4)
        ang = k * 2.1 + .5
        pos = (T(0, 0, z) @ R(inc, "X") @ R(inc * .6, "Y")) @ Vector((q * math.cos(ang), q * math.sin(ang), 0))
        p.torno([(.01, -.2), (.15, -.12), (.2, 0), (.15, .12), (.01, .2)], seg=8,
                mat=("hierro", ARC, "bronce", MAR)[k], M=T(*pos), jit=0)
        C.tabla(p, (0, 0, 1.3 + k * .25), pos, .05, .05, mat="bronce", bisel=0, jit=0)
    p.col_caja((0, 0, 1.0), (2.4, 2.4, 2.0))
    mesa_(p, -4.2, -3.4, 2.2, 1.2, z=.1)
    p.torno([(.01, .99), (.55, .99), (.55, 1.01)], seg=16, mat=ARC, M=T(-4.2, -3.4, 0), jit=0)
    for i in (3, 4, 6):
        M = cara(i, r - t / math.cos(PI / 8))
        for z in (.6, 1.3, 2.0):
            p.caja((0, -.22, z), (3.6, .4, .08), bisel=.01, mat="madera_tabla", M=M)
            for k in range(16):
                p.caja((-1.6 + k * .21, -.22, z + .27), (.13, .26, p.rng.uniform(.3, .48)), bisel=0,
                       mat=("cuero", "tela", "madera_viga")[(k + i) % 3], M=M)
        for s in (-1.85, 1.85):
            p.caja((s, -.22, 1.3), (.1, .44, 2.6), bisel=.02, mat="madera_viga", M=M)
    p.marca("mueble_mesa", (-4.2, -3.4, .1))
    p.marca("mueble_orrery", (0, 0, .1))
    p.marca("spot_mesa", (-4.2, -2.2, .1))
    p.marca("spot_puerta", (0, a + 1.5, 0))
    p.marca("luz_orrery", (0, 0, 3.9))
    p.marca("luz_cupula", (0, 0, H + 2.5))
    p.marca("luz_puerta", (0, a + .8, 3.6))
    return p, dict(musgo=.2)


@pieza
def sede_liga():
    p = Pieza("sede_liga", 33)
    w, d, H, t, alto = 13.0, 11.0, 6.6, .6, 4.6
    piso(p, w - .2, d - .2, .08)
    for k, L, a in ((0, w, 0), (1, d - 2 * t, -PI / 2), (2, w, PI), (3, d - 2 * t, PI / 2)):
        M = R(a) @ T(0, (d if k % 2 == 0 else w) / 2, 0)
        if k == 0:
            muro_vano(p, M, L, 0, H, 3.0, 2.7, 1.2, t)
        else:
            p.caja((0, -t / 2, H / 2), (L, t, H), bisel=0, mat=SIL, M=M)
            p.col_caja((0, -t / 2, H / 2), (L, t, H), M=M)
        p.caja((0, .1, H - .15), (L + .2, .3, .35), bisel=.05, mat="madera_viga", M=M)
        if k:
            p.caja((0, .09, 3.9), (L, .12, .22), bisel=.03, mat="bronce", M=M)
        xs = [-L / 2 + .25 + (L - .5) / 4 * i for i in range(5)]
        for i, x in enumerate(xs):
            if k == 0 and i == 2:
                continue
            contrafuerte(p, M, x, .5, .7, H - .2, pisos=2, remate=False)
        for i, x in enumerate((-L * .31, L * .31)):
            vano(p, M, x, 1.4, 1.4, 2.3)
            vano(p, M @ T(0, -t, 0) @ R(PI), -x, 1.4, 1.4, 2.3, sale=.06)
            vano(p, M, x, 4.4, .9, 1.6, parteluz=False)
    front = T(0, d / 2, 0)
    banda(p, _u_apuntada(1.72, 0, 2.7, 1.55, 10), _u_apuntada(2.05, 0, 2.7, 1.95, 10), -.02, .3, "bronce", front)
    # frontón con gran engranaje
    for s in (-1, 1):
        y = s * (d / 2 - .25)
        p.prisma([(-w / 2, H), (w / 2, H), (0, H + alto)], y - .25, y + .25, bisel=0, mat=SIL)
        for k in (-1, 1):
            C.tabla(p, (k * (w / 2 + .2), s * (d / 2 + .1), H + .1), (0, s * (d / 2 + .1), H + alto + .25), .45, .3,
                    mat="bronce", bisel=.04, jit=0)
        pinaculo(p, (0, s * d / 2, H + alto + .1), .25, 2.2, mat="bronce")
    for s in (-1, 1):
        pizarra(p, -d / 2 + .4, d / 2 - .4, w / 2 + .35, H, alto, lado_=s, cursos=11, M=R(PI / 2))
    engranaje(p, T(0, d / 2 + .02, H + 1.4), 1.7, 16, .3)
    p.torno([(.01, .02), (1.05, .02), (1.05, .04)], seg=16, mat=LUZ, M=T(0, d / 2, H + 1.4) @ R(-PI / 2, "X"), jit=0)
    engranaje(p, T(2.2, d / 2 + .05, H + .25) @ R(.2, "Y"), .9, 11, .2)
    engranaje(p, T(-4.2, d / 2 + .1, 5.6), .7, 9, .18)
    # chimeneas de cobre
    for x, y, h in ((-4.6, -3.0, 13.5), (-3.3, -3.4, 11.8)):
        p.torno([(.5, H - .5), (.42, h - .8), (.55, h - .6), (.45, h - .4), (.5, h)], seg=10, mat="bronce",
                M=T(x, y, 0), jit=0, tapas=False)
        for z in (H + 2.6, H + 4.0):
            anillo(p, (x, y, z), .47, .07, mat="hierro", n=12, seg=4)
        p.marca("humo_%d" % int(h), (x, y, h + .2))
    # grúa lateral (+X)
    cx, cy = w / 2 + 1.8, 1.5
    p.caja((cx, cy, .35), (1.8, 1.8, .7), bisel=.08, mat=SIL)
    for sx in (-.3, .3):
        for sy in (-.3, .3):
            C.tabla(p, (cx + sx, cy + sy, .6), (cx + sx * .6, cy + sy * .6, 10.0), .18, .18)
    for i in range(8):
        z = .9 + i * 1.1
        s = .3 - .1 * z / 10
        for dy in (-s, s):
            C.tabla(p, (cx - s, cy + dy, z), (cx + s, cy + dy, z + 1.0), .08, .08, bisel=0)
    tip, cola = Vector((cx + 1.0, cy + 6.2, 11.4)), Vector((cx - .4, cy - 2.4, 9.6))
    C.tabla(p, cola, tip, .3, .34)
    C.tabla(p, (cx, cy, 12.2), tip, .1, .1, mat="hierro", bisel=0)
    C.tabla(p, (cx, cy, 12.2), cola, .1, .1, mat="hierro", bisel=0)
    C.tabla(p, (cx, cy, 9.8), (cx, cy, 12.3), .28, .28)
    p.caja(cola - Vector((0, 0, .65)), (1.0, 1.0, 1.0), bisel=.06, mat=SIL)
    engranaje(p, T(cx + .35, cy, 2.0) @ R(-PI / 2), .8, 11, .2)
    p.cadena(tip, (tip.x, tip.y, 4.6), eslabon=.28, grosor=.04)
    p.tubo([(tip.x, tip.y, 4.6), (tip.x, tip.y, 4.1), (tip.x + .22, tip.y, 3.9), (tip.x + .38, tip.y, 4.15)],
           .07, seg=6, mat="hierro")
    for sx in (-.5, .5):
        p.cadena((tip.x, tip.y, 3.95), (tip.x + sx, tip.y, 3.0), eslabon=.16, grosor=.022)
    p.caja((tip.x, tip.y, 2.55), (1.4, 1.1, .9), bisel=.04, mat="madera_tabla")
    p.col_caja((cx, cy, 2), (1.8, 1.8, 4))
    # interior: vigas, fragua, bancos, engranajes
    for y in (-3.2, 0, 3.2):
        C.torcida(p, (-w / 2 + t, y, H - .5), (w / 2 - t, y, H - .5), .3, .34, comba=.02, n=3, eje=(0, 0, 1))
        for s in (-1, 1):
            C.tabla(p, (s * (w / 2 - t - .05), y, H - 2.0), (s * (w / 2 - t - 1.4), y, H - .6), .2, .2)
    yb = -d / 2 + t
    for s in (-1, 1):
        p.caja((s * 1.25, yb + .55, .8), (.6, 1.1, 1.5), bisel=.07, mat=SIL)
    p.caja((0, yb + .55, 1.7), (3.3, 1.2, .35), bisel=.07, mat=SIL)
    p.prisma([(-1.6, 1.85), (1.6, 1.85), (.55, 4.2), (-.55, 4.2)], yb, yb + .9, bisel=.05, mat="bronce")
    p.caja((0, yb + .5, .55), (1.9, .9, 1.0), bisel=.05, mat="piedra_rustica")
    for i in range(12):
        p.roca((p.rng.uniform(-.7, .7), yb + p.rng.uniform(.3, .85), 1.08), .14, mat="brasa")
    p.col_caja((0, yb + .6, 1.0), (3.2, 1.2, 2.0))
    mesa_(p, -4.3, -.5, 1.3, 3.2, z=.08)
    mesa_(p, 4.3, .6, 1.3, 2.8, z=.08)
    for k in range(7):
        engranaje(p, T(-4.3 + p.rng.uniform(-.3, .3), -1.7 + k * .4, 1.02 + k * .004) @ R(PI / 2, "X"),
                  p.rng.uniform(.12, .24), 8, .06, mat=("bronce", "hierro")[k % 2])
    for x, z, r_ in ((-3.6, 3.6, 1.1), (-2.2, 4.5, .65), (3.8, 3.3, .9)):
        engranaje(p, T(x, yb + .05, z), r_, 12, .18)
    for x, y, s in ((4.6, -3.9, 1.0), (3.4, -4.1, .8), (4.7, -2.7, .7)):
        p.caja((x, y, .08 + s / 2), (s, s, s), bisel=.05, mat="madera_tabla")
        p.col_caja((x, y, .08 + s / 2), (s, s, s))
    p.marca("mueble_banco", (-4.3, -.5, .08))
    p.marca("mueble_mesa", (4.3, .6, .08))
    p.marca("spot_banco", (-3.1, -.5, .08))
    p.marca("spot_fragua", (0, yb + 1.9, .08))
    p.marca("spot_puerta", (0, d / 2 + 1.5, 0))
    p.marca("luz_fragua", (0, yb + 1.6, 1.6))
    p.marca("luz_taller", (0, 1.0, 4.6))
    p.marca("luz_puerta", (0, d / 2 + .8, 4.2))
    return p, dict(musgo=.35)


# ------------------------------------------------------------------ murallas
def almenas(p, x0, x1, y, z, paso=1.5, prof=.5):
    n = round((x1 - x0) / paso)
    a = (x1 - x0) / n
    for i in range(n):
        x = x0 + a * (i + .5)
        p.caja((x, y, z + .45), (a * .58, prof, .9), bisel=.05, mat=MAR)
        p.prisma([(x - a * .33, z + .88), (x + a * .33, z + .88), (x, z + 1.35)], y - prof / 2 - .04,
                 y + prof / 2 + .04, bisel=0, mat=MAR)
    p.caja(((x0 + x1) / 2, y, z - .35), (x1 - x0, prof, .7), bisel=.04, mat=MAR)


@pieza
def muralla():
    p = Pieza("muralla", 41)
    L, e, zc = 12.0, 3.0, 8.6
    for z0, z1 in ((0, 2.9), (2.9, 5.8), (5.8, zc - .2)):
        p.caja((0, 0, (z0 + z1) / 2), (L, e, z1 - z0), bisel=0, mat=SIL)
    p.caja((0, 0, zc - .1), (L, e + .1, .2), bisel=0, mat="losa")
    p.prisma([(e / 2, 0), (e / 2 + .7, 0), (e / 2, 2.2)], -L / 2, L / 2, bisel=0, mat=SIL, eje="x")  # talud
    p.caja((0, e / 2 + .1, 6.6), (L, .25, .3), bisel=.05, mat=MAR)
    p.caja((0, e / 2 + .2, zc - .4), (L, .45, .4), bisel=.06, mat=MAR)
    for i in range(12):  # matacanes
        x = -L / 2 + i + .5
        p.prisma([(e / 2, zc - 1.2), (e / 2 + .4, zc - .55), (e / 2, zc - .55)], x - .16, x + .16, bisel=.02,
                 mat=MAR, eje="x")
    almenas(p, -L / 2, L / 2, e / 2 + .15, zc + .6)
    p.caja((0, -e / 2 + .15, zc + .35), (L, .3, .7), bisel=.04, mat=MAR)
    front = T(0, e / 2, 0)
    for x in (-3, 3):
        banda(p, _u_apuntada(2.1, 1.2, 3.6, 2.2, 10), _u_apuntada(2.4, 1.2, 3.6, 2.6, 10), -.02, .25, MAR,
              front @ T(x, 0, 0))
        p.caja((x, e / 2 + .03, 4.4), (.3, .08, 1.5), bisel=0, mat=OSC, ao=.3)
    for x in (-L / 2 + .3, 0, L / 2 - .3):
        contrafuerte(p, front, x, .6, 1.2, 7.4)
    for x in (-3.5, 2.5):  # fondo
        banda(p, _u_apuntada(1.6, 0, 3.0, 1.8, 8), _u_apuntada(1.95, 0, 3.0, 2.2, 8), -.02, .2, MAR,
              R(PI) @ T(x, e / 2, 0))
    p.col_caja((0, 0, zc / 2), (L, e, zc))
    p.col_caja((0, e / 2 + .15, zc + .7), (L, .5, 1.4))
    p.col_caja((0, -e / 2 + .15, zc + .5), (L, .3, 1.0))
    return p, dict(musgo=.6)


@pieza
def muralla_torre():
    p = Pieza("muralla_torre", 42)
    zc, r = 8.6, 4.2
    for z0, z1, a, b in ((0, 3, 4.7, 4.4), (3, 6, 4.4, 4.3), (6, zc - .2, 4.3, r)):
        prisma_n(p, a, b, z0, z1, SIL)
    prisma_n(p, r + .05, r + .05, zc - .2, zc, "losa")
    moldura(p, r, zc - .65, .6, .4)
    col_prisma(p, r + .1, 0, zc)
    # piso de paso: frente y fondo macizos, extremos abiertos en ±X
    for i in range(8):
        M = cara(i, r, zc)
        L = 2 * r * math.sin(PI / 8)
        if i in (3, 7):  # paños ±X
            muro_vano(p, M, L, 0, 4.0, 1.8, 2.2, .9, .6, mat=MAR)
        else:
            p.caja((0, -.3, 2.0), (L, .6, 4.0), bisel=0, mat=MAR, M=M)
            p.col_caja((0, -.3, 2.0), (L, .6, 4.0), M=M)
            vano(p, M, 0, 1.2, .5, 2.2, luz=LUZ if i in (0, 2) else OSC, parteluz=False, n=5)
    prisma_n(p, r, r, zc + 4.0, zc + 6.6, MAR)
    moldura(p, r - .05, zc + 4.0, .4, .25)
    for i in range(8):
        for x in (-.55, .55):
            vano(p, cara(i, r, zc), x, 4.6, .4, 1.6, luz=LUZ if (i + (x > 0)) % 3 == 0 else OSC,
                 parteluz=False, n=5, alfeizar=False)
    moldura(p, r, zc + 6.6, .7, .6)
    nervios(p, 4.75, r + .1, 0, zc + 6.8, a=.4)
    for i in range(8):
        a = PI / 8 + i * TAU / 8
        pinaculo(p, ((r + .3) * math.cos(a), (r + .3) * math.sin(a), zc + 7.0), .24, 3.0)
    aguja_cono(p, r + .1, zc + 7.2, 10.5, cursos=12)
    for a in (-PI / 4, 0, PI / 4):
        contrafuerte(p, R(a) @ T(0, 4.3, 0), 0, .7, 1.4, 8.0)
    p.marca("luz_paso", (0, 0, zc + 2.8))
    return p, dict(musgo=.5)


def torre_puerta(p, cx):
    for z0, z1, a, b in ((0, 4, 3.9, 3.55), (4, 9, 3.55, 3.45), (9, 14.5, 3.45, 3.3)):
        prisma_n(p, a, b, z0, z1, SIL if z0 == 0 else MAR, cx=cx)
    nervios(p, 3.8, 3.35, 0, 14.7, a=.35, cx=cx)
    moldura(p, 3.5, 4.0, .4, .25, cx=cx)
    moldura(p, 3.45, 9.0, .4, .25, cx=cx)
    moldura(p, 3.3, 14.5, .8, .6, cx=cx)
    for i in (0, 1, 2, 3, 7):
        vano(p, cara(i, 3.5, cx=cx), 0, 5.2, .55, 3.0, luz=OSC if i % 2 else LUZ, parteluz=False, n=5)
        vano(p, cara(i, 3.38, cx=cx), 0, 10.4, .9, 3.4, luz=LUZ if i % 2 else OSC, n=6)
    for i in range(8):
        a = PI / 8 + i * TAU / 8
        pinaculo(p, (cx + 3.55 * math.cos(a), 3.55 * math.sin(a), 15.0), .25, 3.4)
    aguja_cono(p, 3.4, 15.2, 10.0, cursos=12, cx=cx)
    col_prisma(p, 3.7, 0, 14.5, cx=cx)


@pieza
def puerta_ciudad():
    p = Pieza("puerta_ciudad", 43)
    A, zs, fl, e = 5.0, 4.6, 2.6, 4.0
    for s in (-1, 1):
        torre_puerta(p, s * 6.4)
    front = T(0, e / 2, 0)
    muro_vano(p, front, 6.6, 0, 11.0, A, zs, fl, e, mat=SIL)
    for k in range(2):
        a, b = A / 2 + .22 + k * .28, A / 2 + .5 + k * .28
        for M in (front, R(PI) @ T(0, e / 2, 0)):
            banda(p, _u_apuntada(a, 0, zs, fl + .3 + k * .34, 12), _u_apuntada(b, 0, zs, fl + .64 + k * .34, 12),
                  -.02, .2 + k * .18, MAR, M)
    p.caja((0, 0, 11.2), (6.8, e + .4, .4), bisel=.06, mat=MAR)
    for x in (-1.9, -.65, .65, 1.9):
        vano(p, front, x, 8.4, .6, 2.3, parteluz=False, n=5)
    almenas(p, -3.3, 3.3, e / 2 + .1, 11.95, paso=1.3)
    almenas(p, -3.3, 3.3, -e / 2 - .1, 11.95, paso=1.3)
    gablete(p, front, 0, 7.6, 4.6, 3.0, sale=.35)
    cristal(p, (0, e / 2 + .5, 8.65), .28, .9)
    for s in (-1, 1):
        p.tela((s * 3.0, e / 2 + .55, 9.0), .9, 4.2, borde="punta", nx=6, nz=8)
    p.marca("luz_clave", (0, e / 2 + 1.0, 8.4))
    p.marca("luz_paso", (0, 0, 5.5))
    p.marca("spot_guardia_o", (-3.2, e / 2 + 1.6, 0))
    p.marca("spot_guardia_e", (3.2, e / 2 + 1.6, 0))
    # rastrillo (nodo aparte)
    q = Pieza("reja", 44)
    for i in range(11):
        x = -2.4 + i * .48
        top = zs + kit.arco_apuntado(abs(x), 2.5, fl) - .08
        q.caja((x, 0, (top + .35) / 2), (.11, .11, top - .35), bisel=.012, mat="hierro")
        q.torno([(.01, 0), (.1, .2), (.055, .36)], seg=4, mat="hierro", M=T(x, 0, 0), jit=0)
    for z in (.8, 1.9, 3.0, 4.1, 5.2, 6.2):
        a = 2.45 if z <= zs else 2.45 * max(.25, 1 - ((z - zs) / fl) ** 1.6)
        q.caja((0, .07, z), (a * 2, .08, .13), bisel=.012, mat="hierro")
    # La ciudad no se cierra nunca: el rastrillo vive arriba, sin choque. (Subirlo desde Godot no se guardaba en la escena.)
    return p, dict(musgo=.5), [(q, T(0, e / 2 - .9, 5.4))]


@pieza
def puente_piedra():
    p = Pieza("puente_piedra", 45)
    L, w = 24.0, 5.6
    alto = lambda y: .55 * math.cos(PI * y / L)
    n = 24
    for i in range(n):  # tablero
        y0, y1 = -L / 2 + L * i / n, -L / 2 + L * (i + 1) / n
        z0, z1 = alto(y0), alto(y1)
        for k in range(5):
            x0 = -w / 2 + w * k / 5
            p.prisma([(y0 + .02, z0 - .5), (y1 - .02, z1 - .5), (y1 - .02, z1), (y0 + .02, z0)],
                     x0 + .01, x0 + w / 5 - .01, bisel=0, mat="losa", eje="x", ao=p.rng.uniform(.8, 1))
        p.col_convexa([(x, y, z) for x in (-w / 2, w / 2) for y, z0_ in ((y0, z0), (y1, z1))
                       for z in (z0_, z0_ - .5)])
    pilas = (-4.2, 4.2)
    vanos = [(-12.0, -5.1), (-3.3, 3.3), (5.1, 12.0)]
    for a, b in vanos:
        s, c = (b - a) / 2, (a + b) / 2
        pts = [(c + s * math.cos(PI - PI * i / 14), -6.0 + 4.6 * math.sin(PI * i / 14) ** .8) for i in range(15)]
        p.prisma(pts + [(b, alto(b) - .45), (c, alto(c) - .45), (a, alto(a) - .45)], -w / 2 + .2, w / 2 - .2,
                 bisel=0, mat=SIL, eje="x")
        for x in (-w / 2 + .2, w / 2 - .2):
            p.tubo([(x, y, z - .05) for y, z in pts], .22, seg=4, mat=MAR)
    for y in pilas:
        p.caja((0, y, (alto(y) - .45 - 9.0) / 2), (w - .4, 1.8, alto(y) - .45 + 9.0), bisel=.05, mat=SIL)
        for s in (-1, 1):  # tajamares
            p.prisma([(s * (w / 2 - .3), y - 1.0), (s * (w / 2 + 1.1), y), (s * (w / 2 - .3), y + 1.0)], -9.0, -1.6,
                     bisel=.06, mat=SIL, eje="z")
            pinaculo(p, (s * (w / 2 + .1), y, -1.7), .5, 2.2)
        p.col_caja((0, y, -4.8), (w, 1.8, 8.4))
    for s in (-1, 1):
        x = s * (w / 2 - .18)
        for i in range(n):
            y0, y1 = -L / 2 + L * i / n, -L / 2 + L * (i + 1) / n
            z0, z1 = alto(y0), alto(y1)
            C.tabla(p, (x, y0, z0 + 1.05), (x, y1, z1 + 1.05), .4, .2, mat=MAR, bisel=.03, jit=0)
            C.tabla(p, (x, y0, z0 + .1), (x, y1, z1 + .1), .36, .22, mat=MAR, bisel=0, jit=0)
            for k in (.25, .75):
                y = y0 + (y1 - y0) * k
                p.caja((x, y, alto(y) + .58), (.18, .2, .8), bisel=.02, mat=MAR)
        for i in range(7):
            y = -L / 2 + .25 + (L - .5) / 6 * i
            p.caja((x, y, alto(y) + .65), (.5, .5, 1.3), bisel=.05, mat=MAR)
            pinaculo(p, (x, y, alto(y) + 1.28), .2, 1.1)
        p.col_caja((x, 0, .85), (.4, L, 1.3))
        for y in (-6.0, 6.0):
            p.marca("spot_farol_%d" % len(p.marcas), (x - s * .6, y, alto(y)))
    return p, dict(suelo=None, musgo=.7)


# ------------------------------------------------------------------ plaza
@pieza
def pozo_abismo():
    p = Pieza("pozo_abismo", 46)
    r = 16.0
    n = 48
    # anillo de losas y brocal, con huecos al frente (ascensor) y a la derecha (balcón)
    hueco = lambda a: abs(a - PI / 2) < math.asin(2.0 / r) or min(a, TAU - a) < math.asin(3.4 / r)
    for i in range(n):
        a = (i + .5) * TAU / n
        a0, a1 = i * TAU / n + .003, (i + 1) * TAU / n - .003
        sector = lambda q0, q1: [(q0 * math.cos(a0), q0 * math.sin(a0)), (q1 * math.cos(a0), q1 * math.sin(a0)),
                                 (q1 * math.cos(a1), q1 * math.sin(a1)), (q0 * math.cos(a1), q0 * math.sin(a1))]
        p.prisma(sector(r, r + 2.6), -.4, .02 + p.rng.uniform(-.008, .008), bisel=.03, mat="losa", eje="z")
        p.col_convexa([(x, y, z) for x, y in sector(r, r + 2.6) for z in (-.4, 0)])
        if not hueco(a):
            p.prisma(sector(r, r + .65), 0, .85, bisel=.06, mat=SIL, eje="z")
            p.prisma(sector(r - .12, r + .77), .85, 1.1, bisel=.05, mat=MAR, eje="z")
            p.col_convexa([(x, y, z) for x, y in sector(r, r + .65) for z in (0, 1.1)])
            if i % 4 == 0:
                x, y = (r + .33) * math.cos(a), (r + .33) * math.sin(a)
                pinaculo(p, (x, y, 1.05), .28, 1.9)
    # fuste: paredes hacia adentro con cornisas
    perfil = [(r, -.4), (r, -3), (r - .5, -3.3), (r - .5, -3.8), (r - .2, -4), (r - .2, -9), (r - .8, -9.3),
              (r - .8, -10), (r - .5, -10.2), (r - .5, -17), (r - 1.3, -17.5), (r - 1.3, -18.3), (r - 1.0, -18.5),
              (r - 1.0, -26)]
    p.torno(perfil[::-1], seg=n, mat=SIL, jit=0, tapas=False)
    for i in range(24):
        a = (i + .5) * TAU / 24
        x, y = (r - .1) * math.cos(a), (r - .1) * math.sin(a)
        M = T(x, y, 0) @ R(a + PI / 2)
        contrafuerte(p, M @ T(0, 0, -9.2), 0, .7, .9, 6.0, pisos=2, remate=False)
        vano(p, M @ T(0, .1, 0), 2.0, -8.2, 1.0, 3.6, luz=LUZ if i % 5 == 0 else OSC, parteluz=False, n=5)
        vano(p, M @ T(0, .45, 0), 0, -16.0, .9, 4.0, luz=ARC if i % 4 == 0 else OSC, parteluz=False, n=5)
    p.torno([(.01, -25.6), (r - 1.0, -25.5)], seg=n, mat="cristal_gravedad", jit=0, tapas=False)
    anillo(p, (0, 0, -21), r - 1.6, .25, mat=ARC, n=64, seg=4)
    for k in range(14):
        a, q = p.rng.uniform(0, TAU), p.rng.uniform(2, 11)
        p.roca((q * math.cos(a), q * math.sin(a), p.rng.uniform(-22, -8)), p.rng.uniform(.4, 1.3), mat="roca")
    # cadenas
    for i, a in enumerate((2.3, 3.2, 4.1, 5.0, 5.7, 1.0)):
        x, y = (r + .2) * math.cos(a), (r + .2) * math.sin(a)
        p.caja((x, y, 1.2), (1.1, 1.1, 1.0), bisel=.12, mat="hierro", M=None)
        if i % 2 == 0:
            p.cadena((x * .97, y * .97, 1.0), (x * .1, y * .1, -12.0), eslabon=.75, grosor=.11, comba=2.0)
        else:
            p.cadena((x * .94, y * .94, .9), (x * .9, y * .9, -13.0), eslabon=.7, grosor=.1)
    # balcón (+X)
    bx = r - 4.2
    pts = [(r + .1, -3.2)] + [(bx - 3.0 * math.sin(PI * i / 10) + 1.0, -3.2 * math.cos(PI * i / 10))
                              for i in range(11)] + [(r + .1, 3.2)]
    p.prisma(pts, -.45, .02, bisel=.06, mat=MAR, eje="z")
    p.col_convexa([(x, y, z) for x, y in pts for z in (-.45, 0)])
    for y in (-2.4, 0, 2.4):
        p.prisma([(r, -.4), (bx + .6, -.4), (r, -3.6)], y - .25, y + .25, bisel=.05, mat=MAR)
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        lon = math.dist((x0, y0), (x1, y1))
        for k in range(max(1, int(lon / .55))):
            u = (k + .5) / max(1, int(lon / .55))
            p.caja((x0 + (x1 - x0) * u, y0 + (y1 - y0) * u, .5), (.16, .16, 1.0), bisel=.02, mat=MAR)
        C.tabla(p, (x0, y0, 1.08), (x1, y1, 1.08), .3, .18, mat=MAR, bisel=.03, jit=0)
        ang = math.atan2(y1 - y0, x1 - x0)
        p.col_caja((0, 0, .6), (lon, .3, 1.2), M=T((x0 + x1) / 2, (y0 + y1) / 2, 0) @ R(ang))
    p.marca("spot_balcon", (bx, 0, 0))
    # pasarela al ascensor (+Y)
    py = r - 6.0
    p.caja((0, (py + 3.0 + r) / 2, -.2), (3.2, r - py - 3.0 + .2, .4), bisel=.05, mat=SIL)
    p.col_caja((0, (py + 3.0 + r) / 2, -.2), (3.2, r - py - 3.0 + .2, .4))
    for s in (-1, 1):
        p.prisma([(r, -.4), (py + 3.4, -.4), (r, -3.4)], s * 1.3 - .2, s * 1.3 + .2, bisel=.04, mat=MAR, eje="x")
        for y in (py + 3.1, r + .3):
            p.caja((s * 1.75, y, .9), (.5, .5, 1.8), bisel=.07, mat=MAR)
            pinaculo(p, (s * 1.75, y, 1.75), .24, 1.5)
            cristal(p, (s * 1.75, y, 3.45), .16, .5)
        p.cadena((s * 1.75, py + 3.1, 1.6), (s * 1.75, r + .3, 1.6), eslabon=.3, grosor=.045, comba=.45)
        p.col_caja((s * 1.75, (py + 3.0 + r) / 2, .6), (.3, r - py - 3.0, 1.2))
    p.marca("spot_ascensor", (0, r + 1.5, 0))
    p.marca("luz_abismo", (0, 0, -12))
    p.marca("luz_ascensor", (0, py, 3.5))
    # plataforma (nodo aparte, pivote en su centro a ras del piso)
    q = Pieza("plataforma", 47)
    q.torno([(.3, -1.6), (1.4, -1.0), (2.9, -.5), (3.1, -.3), (3.1, -.02), (2.9, 0)], seg=12, mat="bronce", jit=0)
    q.torno([(.01, .005), (2.55, .01)], seg=12, mat="losa", jit=0, tapas=False)
    anillo(q, (0, 0, .03), 2.55, .07, mat=ARC, n=36, seg=4)
    anillo(q, (0, 0, .03), 1.1, .05, mat=ARC, n=24, seg=4)
    q.col_caja((0, 0, -.25), (4.6, 4.6, .5))
    for k in range(4):
        a = PI / 4 + k * PI / 2
        x, y = 2.8 * math.cos(a), 2.8 * math.sin(a)
        q.caja((x, y, .65), (.3, .3, 1.3), bisel=.04, mat="bronce")
        cristal(q, (x, y, 1.55), .12, .4)
        q.cadena((x, y, 1.3), (x * .15, y * .15, 7.0), eslabon=.34, grosor=.05)
        q.col_caja((x, y, .65), (.3, .3, 1.3))
    anillo(q, (0, 0, 7.1), .5, .1, mat="hierro", n=14)
    q.cadena((0, 0, 7.4), (0, 0, 16.0), eslabon=.6, grosor=.09)
    return p, dict(suelo=None, musgo=.5, ao_dist=1.2), [(q, T(0, py, 0))]


@pieza
def fuente():
    p = Pieza("fuente", 51)
    prisma_n(p, 3.5, 3.4, 0, .25, SIL)
    for i in range(8):
        M = cara(i, 3.0)
        L = 2 * 3.0 * math.sin(PI / 8)
        p.caja((0, -.18, .55), (L, .36, .65), bisel=.03, mat=MAR, M=M)
        p.caja((0, -.18, .93), (L + .12, .54, .14), bisel=.04, mat=MAR, M=M)
        banda(p, _u_apuntada(.62, .3, .52, .28, 8), _u_apuntada(.72, .3, .52, .4, 8), -.01, .06, MAR, M)
        p.col_caja((0, -.18, .5), (L, .5, 1.0), M=M)
    p.torno([(.01, .74), (2.85, .74)], seg=8, mat="agua", M=R(PI / 8), jit=0, tapas=False)
    prisma_n(p, .75, .6, .25, 1.2)
    p.torno([(.4, 1.2), (.28, 1.6), (.35, 1.75), (1.35, 2.05), (1.45, 2.2), (1.3, 2.22), (.3, 2.05)], seg=16,
            mat=MAR, jit=0)
    p.torno([(.01, 2.16), (1.28, 2.17)], seg=16, mat="agua", jit=0, tapas=False)
    prisma_n(p, .3, .2, 2.0, 3.4)
    nervios(p, .33, .22, 2.0, 3.4, a=.07)
    moldura(p, .2, 3.4, .25, .2)
    for i in range(4):
        a = i * PI / 2
        pinaculo(p, (.34 * math.cos(a), .34 * math.sin(a), 3.55), .07, .75)
    cristal(p, (0, 0, 4.35), .26, 1.05)
    anillo(p, (0, 0, 4.3), .55, .025, incl=(.3, .2), mat="oro", n=24, seg=4)
    for i in range(8):
        a = i * PI / 4
        u = Vector((math.cos(a), math.sin(a), 0))
        p.tubo([u * 1.38 + Vector((0, 0, 2.16)), u * 1.7 + Vector((0, 0, 1.75)), u * 1.95 + Vector((0, 0, .76))],
               [.035, .03, .05], seg=4, mat="agua", tapas=False)
    p.marca("luz_fuente", (0, 0, 4.35))
    return p, dict(musgo=.8)


@pieza
def farol_arcano():
    p = Pieza("farol_arcano", 52)
    prisma_n(p, .34, .3, 0, .3, SIL)
    prisma_n(p, .22, .14, .3, .8, "hierro")
    p.torno([(.1, .8), (.075, 2.0), (.06, 3.2), (.11, 3.3), (.07, 3.4)], seg=8, mat="hierro", jit=0)
    for z in (.82, 2.0, 3.18):
        anillo(p, (0, 0, z), .1, .025, mat="bronce", n=10, seg=4)
    for i in range(4):
        a = i * PI / 2 + PI / 4
        u = Vector((math.cos(a), math.sin(a), 0))
        p.tubo([u * q + Vector((0, 0, z)) for q, z in ((.05, 3.35), (.3, 3.55), (.33, 3.95), (.2, 4.3), (.04, 4.45))],
               [.03, .028, .026, .022, .018], seg=4, mat="hierro")
        p.tubo([u * q + Vector((0, 0, z)) for q, z in ((.07, 2.7), (.3, 2.95), (.38, 3.3), (.28, 3.38))], .016,
               seg=4, mat="hierro")
    cristal(p, (0, 0, 3.9), .17, .68)
    p.torno([(.1, 4.4), (.16, 4.5), (.02, 4.9)], seg=8, mat="hierro", jit=0)
    p.col_caja((0, 0, 1.7), (.3, .3, 3.4))
    p.marca("luz_farol", (0, 0, 3.9))
    return p, dict(musgo=.3)


def baranda(p, x, y0, y1, z0, z1):
    """Baranda de piedra inclinada o recta, de (y0, z0) a (y1, z1) (nivel del piso)."""
    n = max(2, int(abs(y1 - y0) / .5))
    for i in range(n):
        u = (i + .5) / n
        p.caja((x, y0 + (y1 - y0) * u, z0 + (z1 - z0) * u + .5), (.18, .2, 1.0), bisel=.025, mat=MAR)
    C.tabla(p, (x, y0, z0 + 1.07), (x, y1, z1 + 1.07), .36, .2, mat=MAR, bisel=.04, jit=0)
    for y, z in ((y0, z0), (y1, z1)):
        p.caja((x, y, z + .7), (.48, .48, 1.4), bisel=.05, mat=MAR)
        pinaculo(p, (x, y, z + 1.38), .2, .9)


@pieza
def escalinata():
    """Sube 3 m hacia -Y: pie en +Y, descanso arriba en -Y."""
    p = Pieza("escalinata", 53)
    n, h, hu, W = 18, 3.0 / 18, .34, 6.0
    y_pie = (n * hu + 2.0) / 2
    for i in range(n):
        z = h * (i + 1)
        y = y_pie - hu * (i + .5)
        for k in range(4):
            p.bloque((-W / 2 + W / 4 * (k + .5), y, z - .2), (W / 4 - .02, hu + .05, .4), bisel=.025,
                     desorden=.008, mat="losa")
        p.caja((0, y - .03, (z - .4) / 2), (W - .1, hu, max(.02, z - .4)), bisel=0, mat=SIL)
    ya = y_pie - n * hu
    p.caja((0, ya - 1.0, 1.4), (W, 2.0, 2.8), bisel=0, mat=SIL)
    piso(p, W, 2.0, 3.0, cy=ya - 1.0)
    p.col_caja((0, ya - 1.0, 1.4), (W, 2.0, 2.8))
    p.col_convexa([(sx * W / 2, y, z) for sx in (-1, 1) for y, z in ((y_pie, 0), (ya, 3.0), (ya, 0))])
    for s in (-1, 1):
        x = s * (W / 2 + .2)
        p.prisma([(y_pie, 0), (y_pie, .15), (ya, 3.05), (ya - 2.0, 3.05), (ya - 2.0, 0)], x - .22, x + .22,
                 bisel=.04, mat=SIL, eje="x")
        baranda(p, x, y_pie - .2, ya, .1, 3.0)
        baranda(p, x, ya, ya - 1.8, 3.0, 3.0)
        p.col_convexa([(x + dx, y, z) for dx in (-.2, .2) for y, z in
                       ((y_pie, 0), (y_pie, 1.3), (ya, 4.2), (ya - 2.0, 4.2), (ya - 2.0, 0))])
    p.marca("spot_arriba", (0, ya - 1.0, 3.0))
    return p, dict(musgo=.6)


@pieza
def plaza_monumento():
    p = Pieza("plaza_monumento", 54)
    for i, (r, z0, z1) in enumerate(((3.6, 0, .28), (3.0, .28, .56), (2.4, .56, .84))):
        prisma_n(p, r, r - .06, z0, z1, SIL if i == 0 else MAR)
        col_prisma(p, r, z0, z1)
    prisma_n(p, 1.45, 1.35, .84, 2.9)
    nervios(p, 1.5, 1.4, .84, 2.9, a=.2)
    moldura(p, 1.35, 2.9, .5, .35)
    moldura(p, 1.45, .84, .4, .2)
    for i in range(8):
        banda(p, _u_apuntada(.3, 1.4, 2.1, .4, 6), _u_apuntada(.4, 1.4, 2.1, .55, 6), -.02, .08, MAR, cara(i, 1.4))
    col_prisma(p, 1.5, .84, 3.4)
    for i in range(3):
        p.caja((0, 1.33, 1.95 - i * .22), (.7 - i * .12, .03, .05), bisel=0, mat=OSC, ao=.3)
    z = 3.4
    cap, el, U = kit.sd_capsula, kit.sd_elipsoide, kit.sd_union
    np = kit.np

    def pliegues(c, n, amp, z0, z1, fase=0.0):
        def f(q):
            a = np.arctan2(q[:, 1], q[:, 0])
            k = np.clip((z1 - q[:, 2]) / (z1 - z0), 0, 1)
            return c(q) - (np.sin(a * n + fase) + .5 * np.sin(a * n * 2.3 - q[:, 2] * 2)) * amp * k
        return f

    tunica = pliegues(cap((0, 0, z + .3), (0, 0, z + 2.5), .85, .38), 11, .075, z, z + 2.6)
    capa = pliegues(el((0, -.35, z + 1.5), (1.0, .45, 1.8)), 13, .08, z, z + 3.0, 1.0)
    torso = U(el((0, 0, z + 2.75), (.58, .4, .65)), cap((-.55, 0, z + 3.1), (.55, 0, z + 3.1), .24), k=.15)
    brazos = U(cap((.62, 0, z + 3.05), (1.0, .2, z + 2.45), .22, .18), cap((1.0, .2, z + 2.45), (.95, .7, z + 2.9), .18, .13),
               cap((-.62, 0, z + 3.05), (-.8, .25, z + 2.35), .22, .19), cap((-.8, .25, z + 2.35), (-.2, .6, z + 2.4), .19, .12),
               k=.06)
    capucha = U(el((0, -.08, z + 3.72), (.44, .46, .52)), cap((0, -.15, z + 3.9), (0, -.3, z + 4.3), .24, .04), k=.14)
    cabeza = U(capucha, el((0, .15, z + 3.62), (.28, .32, .38)), k=.04)
    cabeza = kit.sd_resta(cabeza, kit.sd_caja((0, .75, z + 3.6), (.34, .42, .36), .05))  # la cara, arrancada
    cuerpo = U(U(tunica, capa, k=.08), U(torso, brazos, k=.08), cabeza, k=.06)
    cuerpo = kit.sd_corte(cuerpo, kit.sd_caja((0, 0, z + 2.5), (1.6, 1.3, 2.5)))
    p.sdf(cuerpo, (-1.4, -1.0, z), (1.4, 1.0, z + 4.45), .035, 9000, mat=MAR)
    for k in range(9):  # golpes de cincel
        x0, z0 = p.rng.uniform(-.22, .12), z + 3.4 + p.rng.uniform(0, .42)
        C.tabla(p, (x0, .345, z0), (x0 + p.rng.uniform(.06, .2), .345, z0 + p.rng.uniform(-.14, .14)), .03, .025,
                mat=OSC, bisel=0)
    for i in range(10):
        p.roca((p.rng.uniform(-1.3, 1.3), p.rng.uniform(1.35, 2.4), .9 if i < 5 else .62), p.rng.uniform(.06, .16),
               mat=MAR)
    p.tubo([(1.0, .75, z), (.96, .75, z + 3.9)], .075, seg=8, mat="bronce")
    p.tubo([(.96 + .36 * math.cos(i * TAU / 16), .75, z + 4.28 + .36 * math.sin(i * TAU / 16)) for i in range(16)],
           .05, seg=5, mat="bronce", cerrado=True)
    cristal(p, (.96, .75, z + 4.28), .12, .46)
    p.marca("luz_monumento", (.96, 1.0, z + 4.28))
    p.marca("spot_placa", (0, 4.4, 0))
    return p, dict(musgo=.7, liso=65)


@pieza
def balcon():
    """Origen en el muro, al nivel del piso del balcón; sale hacia +Y."""
    p = Pieza("balcon", 55)
    pts = [(-1.5, 0), (-1.5, .6), (-.8, 1.1), (.8, 1.1), (1.5, .6), (1.5, 0)]
    p.prisma(pts, -.22, 0, bisel=.05, mat=MAR, eje="z")
    for x in (-1.0, 0, 1.0):
        p.prisma([(-.02, -.22), (.85, -.22), (.5, -.45), (.25, -.55), (-.02, -1.25)], x - .13, x + .13, bisel=.03,
                 mat=MAR, eje="x")
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        lon = math.dist((x0, y0), (x1, y1))
        k = max(2, int(lon / .28))
        for i in range(k):
            u = (i + .5) / k
            p.caja((x0 + (x1 - x0) * u, y0 + (y1 - y0) * u, .45), (.05, .05, .9), bisel=0, mat="hierro")
        C.tabla(p, (x0, y0, .95), (x1, y1, .95), .12, .1, mat="bronce", bisel=.02, jit=0)
        if y0 > 0:
            p.caja((x0, y0, .5), (.14, .14, 1.0), bisel=.02, mat=MAR)
        p.col_caja((0, 0, .5), (lon, .1, 1.0),
                   M=T((x0 + x1) / 2, (y0 + y1) / 2, 0) @ R(math.atan2(y1 - y0, x1 - x0)))
    p.col_convexa([(x, y, z) for x, y in pts for z in (-.22, 0)])
    return p, dict(suelo=None, musgo=.4)


@pieza
def toldo():
    """Origen en el muro a ras del piso; cae hacia +Y."""
    p = Pieza("toldo", 56)
    W, f, z0, z1 = 3.4, 1.7, 3.1, 2.45
    n = 10
    for i in range(n):
        a, b = -W / 2 + W * i / n, -W / 2 + W * (i + 1) / n
        mat = "tela" if i % 2 else "cuero"
        ys = [0, f * .33, f * .66, f]
        zz = [z0, z0 - (z0 - z1) * .33 - .09, z0 - (z0 - z1) * .66 - .09, z1]
        top = [(x, y, z) for y, z in zip(ys, zz) for x in (a, b)]
        faldon_ = [(a, f, z1), (b, f, z1), ((a + b) / 2, f + .03, z1 - .42), (a, f + .02, z1 - .25),
                   (b, f + .02, z1 - .25)]
        for dz, inv in ((0, False), (-.015, True)):  # doble cara
            vs = [(x, y, z + dz) for x, y, z in top] + [(x, y + dz, z) for x, y, z in faldon_]
            caras = [(0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 7, 6), (8, 9, 12, 10, 11)]
            C.poliedro(p, vs, [c[::-1] if not inv else c for c in caras], mat)
    C.tabla(p, (-W / 2, f, z1 + .02), (W / 2, f, z1 + .02), .08, .08)
    C.tabla(p, (-W / 2, .02, z0 + .03), (W / 2, .02, z0 + .03), .1, .1)
    for x in (-W / 2 + .05, W / 2 - .05):
        C.torcida(p, (x, f - .04, 0), (x, f - .04, z1), .1, .1, comba=.02)
        p.col_caja((x, f - .04, 1.2), (.12, .12, 2.4))
    # mostrador con mercancía
    p.caja((0, f * .55, .45), (W - .5, .7, .9), bisel=.04, mat="madera_tabla")
    p.caja((0, f * .55, .94), (W - .35, .85, .09), bisel=.02, mat="madera_viga")
    p.col_caja((0, f * .55, .5), (W - .4, .8, 1.0))
    for i in range(12):
        x = -W / 2 + .5 + i * (W - 1.0) / 11
        if i % 3:
            p.torno([(.06, .98), (.1, 1.08), (.04, 1.2), (.05, 1.26)], seg=7,
                    mat="bronce" if i % 2 else "hueso", M=T(x, f * .55 + p.rng.uniform(-.2, .2), 0), jit=0)
        else:
            p.caja((x, f * .55, 1.06), (.22, .3, .16), bisel=.03, mat="cuero")
    p.marca("spot_mercader", (0, .4, 0))
    p.marca("luz_toldo", (0, f * .7, 2.2))
    return p, dict(musgo=.2)


@pieza
def reja_ornamental():
    """Tramo de 3 m, se repite en X."""
    p = Pieza("reja_ornamental", 57)
    p.caja((0, 0, .2), (3.0, .36, .4), bisel=.05, mat=SIL)
    p.caja((-1.4, 0, 1.0), (.2, .2, 1.9), bisel=.03, mat=MAR)
    pinaculo(p, (-1.4, 0, 1.9), .12, .6)
    n = 13
    for i in range(n):
        x = -1.17 + i * (2.6 / (n - 1))
        h = 1.75 + .22 * math.sin(PI * i / (n - 1))
        p.caja((x, 0, .4 + (h - .4) / 2), (.045, .045, h - .4), bisel=0, mat="hierro")
        p.torno([(.01, h - .02), (.06, h + .07), (.005, h + .24)], seg=4, mat="hierro", M=T(x, 0, 0), jit=0)
    for z in (.55, 1.45):
        p.caja((.05, 0, z), (2.9, .06, .07), bisel=.008, mat="hierro")
    for i in range(n - 1):
        x = -1.17 + (i + .5) * (2.6 / (n - 1))
        s = 2.6 / (n - 1) / 2
        pts = [(x + px, 0, 1.45 + pz) for px, pz in kit.puntos_arco(s, .24, 6)]
        p.tubo(pts, .016, seg=4, mat="hierro", tapas=False)
    p.col_caja((0, 0, 1.0), (3.0, .3, 2.0))
    return p, dict(musgo=.5)


# ------------------------------------------------------------------ salida y previews
CARPETA = os.path.join(C.MODELOS, "ciudad")


def armar(p, nodos=(), **kw):
    """p → GLB; nodos = [(Pieza, matriz)] quedan como hijos con el nombre de la pieza."""
    obj = p.listo(**kw)
    tris = p.tris()
    for h, m in nodos:
        o = h.listo(suelo=None, ao_dist=.4, musgo=.2)
        o.name = h.nombre
        for j, c in enumerate(o.children):
            if c.type == "MESH":
                c.name = f"col_{h.nombre}_{j}-convcolonly"
        o.parent = obj
        o.matrix_local = m
        tris += h.tris()
    kit.exportar(obj, CARPETA, p.nombre)
    return tris


def exportar(nombres):
    total = 0
    for n in nombres or PIEZAS:
        kit.reset()
        r = PIEZAS[n]()
        tris = armar(r[0], r[2] if len(r) > 2 else (), **r[1])
        total += tris
        print(f"TRIS {n} {tris}", flush=True)
    print("TOTAL", total)


def ver(png, nombre):
    kit.reset()
    o = C.traer("ciudad", nombre)
    bpy_ = kit.bpy
    bpy_.context.view_layer.update()
    kit.persona((o.dimensions.x / 2 + .8, o.dimensions.y / 2 + .2, 0))
    C.atardecer(png, objs=[o], res=(1000, 850), muestras=32, vista=(.55, 1.0, .32), lente=55)


def lamina(png, nombre, pos, mira, lente=35):
    """Vista libre de una pieza sin piso (pozo, puente, interiores)."""
    kit.reset()
    o = C.traer("ciudad", nombre)
    C.atardecer(png, cam=(pos, mira, lente), res=(1100, 800), muestras=24, objs=[o], suelo=False,
                luces=[((0, 0, 4.5), "ffb070", 250)], expo=.6)


def calle(png):
    kit.reset()
    tr = lambda n, pos, g=0.0: C.traer("ciudad", n, pos, g)
    # calle a lo largo de Y; cámara en el extremo -Y mirando a +Y
    for lado_, orden in ((-1, ("edificio_b", "edificio_a", "edificio_c", "edificio_b", "edificio_a")),
                         (1, ("edificio_a", "edificio_c", "edificio_b", "edificio_a", "edificio_c"))):
        y = -16.0
        for n in orden:
            w = {"edificio_a": 8, "edificio_b": 9, "edificio_c": 10}[n]
            tr(n, (lado_ * 11.0, y + w / 2, 0), PI / 2 * lado_)
            y += w
    for y in (-8, 6, 20):
        for s in (-1, 1):
            tr("farol_arcano", (s * 4.6, y + s * 2, 0))
    tr("toldo", (-6.4, -1.0, 0), -PI / 2)
    tr("fuente", (0, 21, 0))
    tr("plaza_monumento", (0, 36, 0), PI)
    tr("aguja_a", (-19, 40, 0), PI)
    tr("aguja_b", (24, 56, 0), PI)
    tr("aguja_c", (2, 92, 0), PI)
    tr("aguja_a", (34, 14, 0), PI / 2)
    tr("aguja_b", (-42, 70, 0), PI)
    kit.persona((1.6, -6.0, 0))
    luces = [((s * 4.6, y + s * 2, 3.9), "ff5ac8", 120) for y in (-8, 6, 20) for s in (-1, 1)]
    luces += [((s * 7.6, y, 3.0), "ffa050", 90) for y in (-10, 2, 14) for s in (-1, 1)]
    C.atardecer(png, cam=((.8, -30, 3.2), (0, 20, 14), 24), res=(1400, 900), muestras=40, luces=luces, expo=.3)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--ver"]:
        ver(a[1], a[2])
    elif a[:1] == ["--vista"]:  # --vista out.png pieza x,y,z mx,my,mz [lente]
        lamina(a[1], a[2], [float(v) for v in a[3].split(",")], [float(v) for v in a[4].split(",")],
               *[float(v) for v in a[5:]])
    elif a[:1] == ["--calle"]:
        calle(a[1])
    elif a[:1] == ["--hoja"]:
        C.hoja(a[1], "ciudad", a[2:], muestras=24, res=(1600, 1100), vista=(.45, 1.0, .4))
    else:
        exportar(a)
