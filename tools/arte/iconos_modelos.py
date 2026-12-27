"""Modelitos para los iconos que no tienen GLB (joyas, frascos, materiales, misión) y armaduras desde jugador.glb.

Ejes: se modela de frente a la cámara (-Y), Z arriba, tamaño libre (el render encuadra solo).
"""
import math
import os
import re
import zlib

import bpy
import numpy as np
from mathutils import Matrix, Vector
from PIL import Image

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, "../.."))
CHARS = os.path.join(RAIZ, "assets/models/chars")
TMP = "/tmp/iconos"


# ---------- la paleta vive en set_colors.gd ----------
def _paleta():
    src = open(f"{RAIZ}/src/core/set_colors.gd", encoding="utf-8").read()
    bloques = {}
    for nombre in ("KIND", "COMUN"):
        cuerpo = re.search(r"const %s := \{(.*?)\n\}" % nombre, src, re.S).group(1)
        bloques[nombre] = {k: re.findall(r'"([0-9a-f]{6})"', v) for k, v in re.findall(r'"(\w+)": \[(.*?)\]', cuerpo)}
    return bloques["KIND"], bloques["COMUN"]


KIND, COMUN = _paleta()


def campo(txt, k):
    m = re.search(r'^%s = &?"?([^"\n]*)"?' % k, txt, re.M)
    return m.group(1) if m else ""


def clase_de(txt):
    col = campo(txt, "collection")
    if not col:
        return ""
    f = f"{RAIZ}/data/collection/{col}.tres"
    k = campo(open(f, encoding="utf-8").read(), "kind") if os.path.exists(f) else ""
    return k if k in KIND else ""


# ---------- primitivas ----------
def lin(h):
    return tuple(((int(h[i:i + 2], 16) / 255 + 0.055) / 1.055) ** 2.4 for i in (0, 2, 4))


def mat(color, rough=0.55, metal=0.0, brillo=0.0, vidrio=0.0, color_brillo=None):
    m = bpy.data.materials.new("m")
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = lin(color) + (1,)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if brillo:
        b.inputs["Emission Color"].default_value = lin(color_brillo or color) + (1,)
        b.inputs["Emission Strength"].default_value = brillo
    if vidrio:
        b.inputs["Transmission Weight"].default_value = vidrio
    return m


def malla(V, F, m, suave=True):
    me = bpy.data.meshes.new("p")
    me.from_pydata([tuple(map(float, v)) for v in V], [], [list(map(int, f)) for f in F])
    me.materials.append(m)
    if suave:
        me.shade_smooth()
        me.set_sharp_from_angle(angle=math.radians(40))
    o = bpy.data.objects.new("p", me)
    bpy.context.scene.collection.objects.link(o)
    return o


def torno(perfil, m, n=32, pos=(0, 0, 0), suave=True, escala_y=1.0):
    """Sólido de revolución: perfil [(radio, z)] de abajo arriba."""
    V, F = [], []
    for r, z in perfil:
        for i in range(n):
            a = i * 2 * math.pi / n
            V.append((pos[0] + r * math.cos(a), pos[1] + r * math.sin(a) * escala_y, pos[2] + z))
    for k in range(len(perfil) - 1):
        for i in range(n):
            a, b = k * n + i, k * n + (i + 1) % n
            F.append((a, b, b + n, a + n))
    F.append(tuple(range(n))[::-1])
    F.append(tuple((len(perfil) - 1) * n + i for i in range(n)))
    return malla(V, F, m, suave)


def tubo(pts, radios, m, n=10):
    pts = [Vector(p) for p in pts]
    if not isinstance(radios, (list, tuple)):
        radios = [radios] * len(pts)
    V, F = [], []
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        u = t.cross(Vector((0, 1, 0.001))).normalized()
        w = t.cross(u)
        for k in range(n):
            a = k * 2 * math.pi / n
            V.append(p + (u * math.cos(a) + w * math.sin(a)) * radios[i])
    for i in range(len(pts) - 1):
        for k in range(n):
            a, b = i * n + k, i * n + (k + 1) % n
            F.append((a, b, b + n, a + n))
    F += [tuple(range(n))[::-1], tuple((len(pts) - 1) * n + k for k in range(n))]
    return malla(V, F, m)


def aro(centro, R, r, m, sx=1.0, sz=1.0, n=40, a0=0.0, a1=2 * math.pi):
    pts = [(centro[0] + math.cos(a) * R * sx, centro[1], centro[2] + math.sin(a) * R * sz)
           for a in np.linspace(a0, a1, n)]
    return tubo(pts, r, m)


def bola(c, r, m, sub=3, suave=True, ruido=0.0, semilla=1):
    """Icosfera con radios (x,y,z); ruido la vuelve piedra."""
    import bmesh
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
    rng = np.random.default_rng(semilla)
    V = [v.co.copy() for v in bm.verts]
    F = [[v.index for v in f.verts] for f in bm.faces]
    bm.free()
    k = 1 + rng.uniform(-ruido, ruido, len(V))
    r = (r, r, r) if np.isscalar(r) else r
    return malla([(c[0] + v.x * r[0] * q, c[1] + v.y * r[1] * q, c[2] + v.z * r[2] * q) for v, q in zip(V, k)], F, m, suave)


def cristal(base, punta, r, m, lados=6):
    a, b = Vector(base), Vector(punta)
    d = (b - a)
    u = d.cross(Vector((0, 1, 0.01))).normalized()
    w = d.normalized().cross(u)
    V = []
    for t, k in ((0.0, 0.62), (0.72, 1.0)):
        for i in range(lados):
            g = i * 2 * math.pi / lados
            V.append(a + d * t + (u * math.cos(g) + w * math.sin(g)) * r * k)
    V += [b, a - d * 0.06]
    tip, pie = len(V) - 2, len(V) - 1
    F = []
    for i in range(lados):
        j = (i + 1) % lados
        F += [(i, j, lados + j, lados + i), (lados + i, lados + j, tip), (j, i, pie)]
    return malla(V, F, m, suave=False)


def placa(contorno, grosor, m, y=0.0, bisel=0.02):
    """Extrusión de un contorno (x, z) con bisel."""
    n = len(contorno)
    c = np.array(contorno, float)
    cen = c.mean(0)
    V = []
    for yy, k in ((y + grosor / 2, 1.0), (y - grosor / 2 + bisel, 1.0), (y - grosor / 2, 1 - bisel * 1.5)):
        for p in c:
            q = cen + (p - cen) * k
            V.append((q[0], yy, q[1]))
    F = [(i, (i + 1) % n, (i + 1) % n + s * n, i + s * n) for s in (0,) for i in range(0)]
    for s in (0, 1):
        F += [(s * n + i, s * n + (i + 1) % n, (s + 1) * n + (i + 1) % n, (s + 1) * n + i) for i in range(n)]
    F += [tuple(range(n))[::-1], tuple(2 * n + i for i in range(n))]
    return malla(V, F, m, suave=False)


def caja(c, medio, m, giro=(0, 0, 0), bisel=0.12):
    """Bloque de cantos matados."""
    import bmesh
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * medio[0], v.co.y * medio[1], v.co.z * medio[2]))
    bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(medio) * bisel * 2, segments=2, affect="EDGES")
    R = Matrix.Rotation(giro[2], 3, "Z") @ Matrix.Rotation(giro[1], 3, "Y") @ Matrix.Rotation(giro[0], 3, "X")
    bm.verts.index_update()
    V = [R @ v.co + Vector(c) for v in bm.verts]
    F = [[v.index for v in f.verts] for f in bm.faces]
    bm.free()
    return malla(V, F, m, suave=False)


BRONCE, HIERRO, PLATA, COBRE, ORO = "9a7440", "565a62", "c4ccd6", "b8683c", "d8a83c"
CORCHO, CUERO, MADERA, HUESO = "8a6844", "5a3a26", "6e4c30", "ddd2b4"


# ---------- frascos ----------
FORMAS = {
    "redonda": [(.30, 0), (.52, .10), (.62, .34), (.56, .62), (.30, .84), (.17, .92), (.17, 1.20), (.22, 1.24)],
    "gorda": [(.45, 0), (.72, .12), (.80, .40), (.70, .72), (.34, .92), (.22, .98), (.22, 1.18), (.28, 1.22)],
    "alta": [(.30, 0), (.40, .06), (.40, .90), (.30, 1.05), (.15, 1.14), (.15, 1.42), (.20, 1.46)],
    "conica": [(.62, 0), (.66, .08), (.34, .66), (.18, .92), (.16, 1.24), (.22, 1.28)],
    "gota": [(.12, 0), (.34, .06), (.60, .30), (.56, .55), (.32, .86), (.14, 1.10), (.14, 1.30), (.20, 1.34)],
    "facetada": [(.38, 0), (.62, .28), (.62, .70), (.36, .98), (.18, 1.04), (.18, 1.26), (.24, 1.30)],
}
POCIONES = {
    "pocion_vida": ("redonda", "d0182c", BRONCE, 1), "pocion_vida_grande": ("gorda", "d0182c", BRONCE, 2),
    "pocion_vida_suprema": ("gota", "ff2848", ORO, 3), "pocion_mana": ("redonda", "1c5cd8", BRONCE, 1),
    "pocion_mana_grande": ("gorda", "1c5cd8", PLATA, 2), "pocion_resistencia": ("conica", "38b030", BRONCE, 1),
    "antidoto": ("alta", "a8d820", HIERRO, 1), "elixir_furia": ("facetada", "f0580c", HIERRO, 2),
    "elixir_regeneracion": ("gota", "20c890", PLATA, 2), "elixir_titan": ("facetada", "c89018", ORO, 3),
    "pocion_resist_fuego": ("alta", "ff7a14", COBRE, 2), "pocion_resist_hielo": ("alta", "8ce0ff", PLATA, 2),
    "pocion_resist_electricidad": ("alta", "e8d830", BRONCE, 2), "pocion_resist_oscuridad": ("alta", "7a30c0", HIERRO, 2),
}


def frasco(forma, color, guarnicion, rango):
    p = FORMAS[forma]
    n = 8 if forma == "facetada" else 32
    suave = forma != "facetada"
    alto = p[-1][1]
    lleno = [(r * 0.985, z) for r, z in p if z <= alto * 0.62]
    vidrio = [(r * 0.985, z) for r, z in p if z > alto * 0.62]
    corte = lleno[-1]
    torno(lleno, mat(color, 0.18, brillo=0.45), n, suave=suave)
    torno([corte] + vidrio, mat("8fa8ac", 0.12, 0.35), n, suave=suave)
    metal = mat(guarnicion, 0.35, 0.9)
    r_cuello, z_boca = p[-2]
    torno([(r_cuello * 1.3, z_boca - .05), (r_cuello * 1.45, z_boca + .02), (r_cuello * 1.2, z_boca + .07)], metal)
    torno([(r_cuello * .95, z_boca + .05), (r_cuello * 1.15, z_boca + .24), (r_cuello * .8, z_boca + .28)], mat(CORCHO, 0.9))
    ancho = max(r for r, _ in p)
    z_banda = next(z for r, z in p if r == ancho)
    if rango >= 2:
        torno([(ancho * 1.01, z_banda - .06), (ancho * 1.05, z_banda), (ancho * 1.01, z_banda + .06)], metal, n)
        torno([(ancho * .7, -.02), (p[0][0] * 1.15, .02), (p[0][0], .08)], metal, n)
    if rango >= 3:
        bola((0, -r_cuello * 0.2, z_boca + .36), .11, mat(color, 0.2, brillo=1.6), 1, False)
    # brillo del vidrio
    tubo([(-ancho * .62, -ancho * .75, z_banda + .16), (-ancho * .72, -ancho * .7, z_banda - .04),
          (-ancho * .66, -ancho * .7, z_banda - .18)], [.015, .035, .012], mat("ffffff", 0.2, brillo=1.0))


# ---------- joyas ----------
def amuleto(metal, gema, forma, brillo=1.0):
    mm = mat(metal, 0.32, 0.95)
    g = mat(gema, 0.16, 0.2, brillo)
    cadena = mat(metal, 0.45, 0.9)
    for s in (-1, 1):
        for i, t in enumerate(np.linspace(0, 1, 9)):
            x, z = s * (0.82 - 0.74 * t), 1.55 - 1.0 * t ** 1.25
            aro((x, 0, z), .075, .022, cadena, sx=1.0 if i % 2 else .45, sz=1.0 if i % 2 else 1.25, n=14)
    aro((0, 0, .50), .12, .035, mm, n=18)
    if forma == "disco":
        torno_y = [(math.cos(a) * .52, math.sin(a) * .52 - .12) for a in np.linspace(0, 2 * math.pi, 25)[:-1]]
        placa(torno_y, .14, mm)
        aro((0, -.08, -.12), .38, .035, mm)
        bola((0, -.09, -.12), (.2, .12, .2), g)
    elif forma == "gota":
        bola((0, 0, -.08), (.36, .22, .48), g, 3)
        aro((0, 0, -.08), .5, .06, mm, sx=.76, a0=math.pi * 0.0, a1=math.pi * 2)
        torno([(.20, 0), (.10, .14)], mm, pos=(0, 0, .32))
    elif forma == "prisma":
        cristal((0, 0, .34), (0, 0, -.72), .32, g)
        torno([(.34, 0), (.24, .12), (.08, .2)], mm, pos=(0, 0, .28))
    elif forma == "rombo":
        placa([(0, .45), (.46, -.1), (0, -.72), (-.46, -.1)], .14, mm)
        cristal((0, -.1, -.42), (0, -.1, .2), .19, g, 4)
    elif forma == "colmillo":
        tubo([(0, 0, .40), (.02, 0, .0), (-.06, 0, -.38), (-.28, 0, -.68)], [.17, .15, .09, .012], mat(HUESO, 0.6))
        torno([(.2, 0), (.19, .14), (.1, .2)], mm, pos=(0, 0, .28))
        bola((0, -.18, .35), .08, g, 2)
    elif forma == "luna":
        tubo([(math.cos(a) * .48, 0, math.sin(a) * .48 - .1) for a in np.linspace(.75, 2 * math.pi - .75 + .2, 26)],
             [.02 + .13 * math.sin(math.pi * t) for t in np.linspace(0, 1, 26)], mm)
        bola((.06, -.03, -.1), .2, g, 3)
    elif forma == "ojo":
        placa([(-.6, -.08), (-.3, .25), (0, .34), (.3, .25), (.6, -.08), (.3, -.41), (0, -.5), (-.3, -.41)], .12, mm)
        bola((0, -.08, -.08), (.3, .14, .25), g)
        bola((0, -.21, -.08), (.06, .04, .19), mat("08060a", 0.2))
    else:  # estrella
        for k in range(5):
            a = math.pi / 2 + k * 2 * math.pi / 5
            tubo([(0, 0, -.12), (math.cos(a) * .66, 0, -.12 + math.sin(a) * .66)], [.15, .008], mm, 4)
        bola((0, -.1, -.12), (.2, .13, .2), g, 2, False)


def anillo(metal, gema, forma, brillo=1.0):
    mm = mat(metal, 0.28, 0.95)
    g = mat(gema, 0.12, 0.2, brillo)
    aro((0, 0, 0), .62, .13 if forma != "fino" else .09, mm, n=48)
    if forma == "liso":
        aro((0, -.1, 0), .62, .035, mat(metal, 0.5, 0.9), n=48)
        for k in range(5):
            a = math.pi / 2 + (k - 2) * .32
            bola((math.cos(a) * .62, -.14, math.sin(a) * .62), .04, g, 1, False)
        return
    torno([(.14, -.06), (.27, .06), (.25, .14)], mm, 16, pos=(0, 0, .64))
    if forma == "cabujon":
        bola((0, 0, .84), (.26, .24, .17), g)
    elif forma == "punta":
        cristal((0, 0, .72), (0, 0, 1.22), .2, g)
    else:
        bola((0, 0, .9), (.25, .2, .25), g, 1, False)
    for s in (-1, 1):
        tubo([(s * .22, -.06, .70), (s * .3, -.1, .86), (s * .18, -.12, .96)], [.05, .035, .01], mm, 6)


# ---------- materiales y misión ----------
def oro():
    m = mat(ORO, 0.28, 1.0)
    rng = np.random.default_rng(4)
    for x, y, n in ((-.45, .1, 6), (.35, .25, 9), (.05, -.3, 3)):
        for k in range(n):
            torno([(.30, 0), (.34, .02), (.34, .09), (.30, .11)], m, 24,
                  pos=(x + rng.uniform(-.04, .04), y + rng.uniform(-.04, .04), k * .12))
    aro((-.5, -.55, .34), .3, .055, m)
    torno_c = [(-.5 + math.cos(a) * .28, .34 + math.sin(a) * .28) for a in np.linspace(0, 2 * math.pi, 21)[:-1]]
    placa(torno_c, .08, m, y=-.55)


def tronco(a, b, r):
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    tubo([a, a.lerp(b, .5), b], [r, r * .94, r * .97], mat("4e3420", 0.95), 14)
    for k, col in ((1.0, "c89a62"), (.66, "a87c48"), (.34, "c89a62")):
        for p, s in ((a, -1), (b, 1)):
            tubo([p + d * s * (.005 + (1 - k) * .03), p + d * s * (.02 + (1 - k) * .03)], r * .84 * k, mat(col, 0.8), 14)


def madera():
    tronco((-.9, -.1, 0), (.55, -.5, .1), .3)
    tronco((-.55, .35, .02), (.95, -.02, .02), .3)
    tronco((-.8, .05, .5), (.7, -.2, .58), .28)


def mineral():
    bola((-.1, 0, 0), (.75, .55, .6), mat("5a5c68", 0.8, 0.2), 2, False, .22, 3)
    bola((.62, -.2, -.28), (.34, .32, .3), mat("66626c", 0.8, 0.2), 1, False, .2, 8)
    veta = mat("c8d4e8", 0.22, 1.0, 0.25)
    for p, s in (((-.45, -.45, .2), .2), ((.1, -.55, -.05), .24), ((.25, -.35, .4), .16), ((-.25, -.4, -.35), .13),
                 ((.66, -.45, -.2), .12)):
        bola(p, s, veta, 1, False, .25, int(s * 100))


def hoja_verde(base, ang, largo, m, y=0.0):
    d = Vector((math.cos(ang), 0, math.sin(ang)))
    u = Vector((-d.z, 0, d.x))
    b = Vector(base)
    pts = [b + d * largo * t + u * largo * w for t, w in
           ((0, 0), (.25, .16), (.55, .22), (.8, .14), (1.0, 0), (.8, -.14), (.55, -.22), (.25, -.16))]
    placa([(p.x, p.z) for p in pts], .05, m, y)
    tubo([(b.x, y - .05, b.z), tuple(b + d * largo * .85 + Vector((0, y - .05, 0)))], [.02, .005], mat("b8d880", 0.7), 6)


def hierba():
    for i, (a, l, col) in enumerate(((1.9, 1.3, "4c8a30"), (1.2, 1.35, "5ea03a"), (1.55, 1.6, "74b848"),
                                     (2.45, 1.0, "3e7426"), (.65, 1.0, "66a83e"))):
        hoja_verde((0, 0, -.6), a, l, mat(col, 0.65, brillo=0.06), y=i * .06 - .15)
    tubo([(0, 0, -.55), (.02, 0, -.95)], [.09, .07], mat("5c7a2c", 0.8))
    aro((0, -.05, -.62), .11, .045, mat("8a6a40", 0.9), n=16)
    for x, z in ((-.12, .72), (.3, .8), (.12, 1.04)):
        bola((x, -.2, z), .1, mat("e8e890", 0.5, brillo=0.5), 2)


def gemas(color, forma=0):
    m = mat(color, 0.14, 0.15, 0.9)
    juegos = [
        [((0, 0, -.6), (0, 0, .9), .3), ((-.3, -.1, -.6), (-.78, -.1, .3), .2), ((.3, -.1, -.6), (.74, -.1, .42), .22)],
        [((-.1, 0, -.65), (.25, 0, .95), .34), ((.2, -.15, -.5), (.75, -.15, .15), .18)],
        [((0, 0, -.5), (0, 0, .95), .25), ((0, 0, -.5), (-.65, 0, .55), .2), ((0, 0, -.5), (.65, 0, .55), .2),
         ((0, 0, -.5), (-.8, 0, -.25), .15), ((0, 0, -.5), (.8, 0, -.25), .15)],
    ]
    for a, b, r in juegos[forma % len(juegos)]:
        cristal(a, b, r, m)
    bola((0, 0, -.66), (.55, .4, .22), mat("3a3640", 0.9), 2, False, .2, 5)


def fragmento_runa():
    placa([(-.55, -.7), (.35, -.82), (.68, -.25), (.5, .55), (.05, .85), (-.3, .6), (-.62, .68), (-.7, -.05)], .28,
          mat("77726c", 0.85), bisel=.06)
    luz = mat("ff6ad0", 0.4, brillo=3.0)
    for pts in ([(-.05, .55), (-.05, -.5)], [(-.05, .3), (.3, .05), (-.05, -.15)], [(-.05, -.15), (-.38, -.45)]):
        tubo([(x, -.19, z) for x, z in pts], .05, luz, 6)


def libro(tapa, filete):
    caja((0, 0, 0), (.6, .16, .8), mat(tapa, 0.7))
    caja((.05, 0, 0), (.58, .11, .74), mat("e0d2ac", 0.9), bisel=.02)
    caja((-.02, -.15, 0), (.56, .04, .78), mat(tapa, 0.6))
    tubo([(-.56, -.16, -.78), (-.56, -.16, .78)], .08, mat(CUERO, 0.6))
    mm = mat(filete, 0.35, 0.9)
    for x in (-.3, .42):
        for z in (-.62, .62):
            bola((x, -.2, z), .075, mm, 2)
    aro((.07, -.2, .05), .24, .03, mm, n=24)
    cristal((.07, -.21, -.14), (.07, -.21, .26), .08, mat("70d8c0", 0.2, brillo=1.2), 4)
    caja((.56, -.12, -.05), (.14, .08, .07), mm)


def medio_sello(lado):
    """lado -1/1: mitad izquierda o derecha; 0: entero y rajado."""
    m = mat("8a8494", 0.6, 0.55)
    luz = mat("e040c8", 0.4, brillo=2.0)
    corte = [(.06, .9), (-.1, .45), (.14, .12), (-.08, -.3), (.08, -.62), (-.02, -.9)]
    mitades = (-1, 1) if lado == 0 else (lado,)
    for s in mitades:
        arco = [(s * math.sin(t) * .9, math.cos(t) * .9) for t in np.linspace(0.12, math.pi - .12, 12)]
        dx = s * .07 if lado == 0 else 0
        cont = arco + corte[::-1]
        placa([(x + dx, z) for x, z in (cont if s > 0 else cont[::-1])], .2, m, bisel=.05)
        aro((dx, -.13, 0), .62, .045, m, n=18, a0=(-1.25 if s > 0 else 1.9), a1=(1.25 if s > 0 else 4.4))
        tubo([(dx + s * .12, -.13, .3), (dx + s * .42, -.13, 0), (dx + s * .16, -.13, -.32)], .05, luz, 6)
    tubo([(x, -.11, z * .92) for x, z in corte], .028, luz, 6)


def rollo_piel():
    piel = mat("4a3a5a", 0.95)
    placa([(-.75, -.55), (-.35, -.42), (0, -.62), (.45, -.45), (.8, -.66), (.7, .1), (.92, .5), (.45, .42), (.2, .75),
           (-.3, .48), (-.85, .62), (-.66, .05)], .14, piel, bisel=.05)
    for x, z, a in ((-.3, .1, 1.2), (.15, -.1, 1.5), (.45, .15, 1.9), (-.05, .3, 1.4), (-.4, -.2, 1.0)):
        tubo([(x, -.1, z), (x + math.cos(a) * .2, -.14, z + math.sin(a) * .2), (x + math.cos(a) * .34, -.09, z + math.sin(a) * .36)],
             [.06, .045, .006], mat("8a68b0", 0.9), 6)


def misc(k):
    costra, miga = mat("b06a24", 0.7), mat("e8c890", 0.85)
    if k == "pan_casero":
        bola((0, 0, 0), (.95, .55, .48), costra, 4, True, .04, 3)
        for x in (-.45, 0, .45):
            tubo([(x - .16, -.34, .28), (x, -.40, .33), (x + .16, -.34, .30)], [.03, .07, .03], miga, 8)
            tubo([(x - .1, -.1, .44), (x + .06, .1, .45)], [.05, .05], miga, 8)
    elif k == "empanada":
        cont = [(math.cos(a) * .9, math.sin(a) * .62 - .1) for a in np.linspace(0, math.pi, 22)]
        placa(cont, .34, costra, bisel=.12)
        for a in np.linspace(.12, math.pi - .12, 12):
            bola((math.cos(a) * .9, -.05, math.sin(a) * .64 - .1), (.12, .13, .1), mat("c88438", 0.65), 2)
        bola((0, -.17, .16), (.5, .1, .28), mat("c07830", 0.6), 3)
    elif k == "guiso_lentejas":
        barro = mat("6a3a24", 0.6)
        torno([(.3, -.5), (.62, -.42), (.86, -.05), (.88, .18), (.8, .18), (.76, .05)], barro)
        torno([(.02, .06), (.78, .06), (.78, .02)], mat("7a3414", 0.35), 32)
        for i in range(26):
            a, r = i * 2.4, .72 * math.sqrt((i + .5) / 26)
            bola((math.cos(a) * r, math.sin(a) * r, .08), (.09, .09, .045), mat(("8a5a2a", "c8621c", "5a7a2a")[i % 3], 0.5), 2)
        tubo([(.3, .1, .1), (.75, .15, .62), (.95, .17, .82)], [.05, .05, .06], mat("8a6a44", 0.7), 10)
    elif k == "tarta_frutos":
        torno([(.55, -.32), (.86, -.2), (.95, .06), (.86, .1), (.8, .04)], costra, 28)
        torno([(.02, .06), (.8, .06), (.8, .02)], mat("4a1428", 0.25), 32)
        for i in range(24):
            a, r = i * 2.4, .7 * math.sqrt((i + .5) / 24)
            bola((math.cos(a) * r, math.sin(a) * r, .12), .13, mat(("a01838", "30206a", "c83050")[i % 3], 0.18), 2)
    elif k == "vino_alba":
        vid = mat("1c3420", 0.14, 0.2)
        torno([(.34, -.9), (.4, -.84), (.4, .1), (.32, .34), (.14, .52), (.13, .92), (.17, .94), (.17, 1.0), (.11, 1.0)], vid)
        torno([(.408, -.55), (.408, -.05)], mat("e0d0a8", 0.8), 32)
        torno([(.413, -.36), (.413, -.24)], mat("8a1c38", 0.6), 32)
        torno([(.1, .98), (.12, 1.12), (.08, 1.14)], mat(CORCHO, 0.9))
        torno([(.18, .66), (.18, .94)], mat("8a1c38", 0.45), 24)
    elif k in ("pergamino_saber", "pergamino_lucidez", "pergamino_fortuna"):
        tono = {"pergamino_saber": "c03a2a", "pergamino_lucidez": "2f62d0", "pergamino_fortuna": "d8a020"}[k]
        papel, palo = mat("e6d4a4", 0.85), mat("6a4428", 0.5)
        caja((0, .02, 0), (.62, .02, .62), papel)
        for z in (-.68, .68):
            tubo([(-.7, -.04, z), (.7, -.04, z)], [.14, .14], papel, 18)
            tubo([(-.9, -.04, z), (.9, -.04, z)], [.06, .06], palo, 12)
            for x in (-.92, .92):
                bola((x, -.04, z), .1, mat(ORO, 0.3, 0.9), 2)
        for i in range(5):
            tubo([(-.44, -.01, .42 - i * .13), (.44 - (i % 2) * .2, -.01, .42 - i * .13)], [.018, .018], mat("5a4028", 0.8), 6)
        bola((0, -.05, -.36), (.18, .06, .18), mat(tono, 0.35, 0.1, .3), 3)
        cristal((0, -.12, -.46), (0, -.12, -.26), .06, mat("fff0d0", 0.2, 0, 1.4))
    elif k == "clavos":
        m = mat("8a8e98", 0.4, 0.95)
        for x, a, z in ((-.45, .28, 0), (-.05, -.05, .08), (.38, -.35, -.04)):
            d = Vector((math.sin(a), 0, math.cos(a)))
            p = Vector((x, 0, z - .1))
            tubo([p - d * .85, p - d * .55, p + d * .62], [.008, .085, .085], m, 8)
            tubo([p + d * .62, p + d * .74], .2, m, 8)
    elif k == "colmillo_curvo":
        pts = [(.45, .75), (.42, .25), (.2, -.2), (-.18, -.52), (-.68, -.7)]
        tubo([(x, 0, z) for x, z in pts], [.3, .27, .2, .12, .012], mat(HUESO, 0.45), 16)
        tubo([(.46, 0, .72), (.45, 0, .95)], [.32, .24], mat("6a3428", 0.8), 16)
        aro((.45, 0, .74), .31, .04, mat(BRONCE, 0.4, 0.9), sz=.35)
    elif k == "cristal_eco":
        cristal((0, 0, -.55), (0, 0, .95), .3, mat("58c8f0", 0.12, 0.1, 1.2))
        for r in (.62, .86):
            aro((0, 0, .1), r, .025, mat("b0ecff", 0.3, brillo=2.0), a0=-.6, a1=.6)
            aro((0, 0, .1), r, .025, mat("b0ecff", 0.3, brillo=2.0), a0=math.pi - .6, a1=math.pi + .6)
        cristal((-.15, -.1, -.6), (-.5, -.1, .1), .15, mat("3890c8", 0.15, 0.1, 0.8))
    elif k == "diario_expedicion":
        libro("6a4a2c", BRONCE)
    elif k.startswith("fragmento_sello"):
        medio_sello(-1 if k.endswith("1") else 1)
    elif k == "sello_quebrado":
        medio_sello(0)
    elif k == "herramientas_bram":
        tronco_m = mat(MADERA, 0.7)
        hierro = mat("767c86", 0.4, 0.95)
        tubo([(-.55, 0, -.75), (.42, 0, .42)], [.1, .09], tronco_m)
        caja((.5, 0, .52), (.42, .18, .2), hierro, giro=(0, .72, 0))
        for s in (1, -1):
            tubo([(.55 * s, -.12, -.8), (.05 * s, -.2, -.1), (-.22 * s, -.2, .35), (-.42 * s, -.2, .82), (-.2 * s, -.2, .98)],
                 [.065, .07, .06, .08, .03], mat("4c5058", 0.45, 0.9), 8)
        bola((0, -.25, -.14), .09, mat(BRONCE, 0.3, 0.9), 2)
    elif k == "muestra_abismo":
        frasco("alta", "3a1058", HIERRO, 2)
        for x, z, r in ((-.1, .3, .09), (.12, .55, .07), (-.02, .78, .05)):
            bola((x, -.4, z), r, mat("ff3cc8", 0.3, brillo=3.0), 2)
    elif k == "ofrenda_invierno":
        torno([(.3, 0), (.34, .1), (.2, .18), (.22, .26), (.72, .42), (.86, .62), (.78, .64), (.66, .52)],
              mat(PLATA, 0.35, 0.9))
        hielo = mat("a8e4ff", 0.1, 0.1, 0.8)
        for a, b, r in (((0, 0, .45), (0, 0, 1.45), .2), ((-.2, -.1, .45), (-.55, -.1, 1.05), .14),
                        ((.2, -.1, .45), (.52, -.1, 1.12), .15)):
            cristal(a, b, r, hielo)
        for x in (-.4, -.1, .25, .5):
            bola((x, -.55, .66), .11, mat("c82838", 0.35, brillo=0.2), 2)
    elif k == "piel_acechador":
        rollo_piel()
    elif k == "pieza_alambique":
        cu = mat(COBRE, 0.3, 0.95)
        torno([(.3, 0), (.62, .2), (.66, .55), (.45, .85), (.14, 1.0), (.12, 1.2)], cu, pos=(-.3, 0, -.6))
        tubo([(-.3, 0, .55), (-.3, 0, .82), (0, 0, .94), (.35, 0, .76), (.5, 0, .45)], .08, cu)
        for i in range(4):
            aro((.55, 0, .3 - i * .2), .26, .065, cu, sz=.34)
        tubo([(.55, 0, -.36), (.7, 0, -.55), (.95, 0, -.55)], .065, cu)
        for z in (-.38, -.12):
            torno([(.665, 0), (.68, .03), (.665, .06)], mat(BRONCE, 0.4, 0.9), pos=(-.3, 0, z))
    elif k == "pieza_ascensor":
        m = mat(BRONCE, 0.38, 0.9)
        n = 10
        cont = []
        for i in range(n):
            for f, r in ((0, .72), (.18, .95), (.46, .95), (.64, .72)):
                a = (i + f) * 2 * math.pi / n
                cont.append((math.cos(a) * r, math.sin(a) * r))
        placa(cont, .28, m, bisel=.04)
        aro((0, -.16, 0), .5, .07, mat(HIERRO, 0.45, 0.9))
        for k2 in range(4):
            a = k2 * math.pi / 2 + .4
            tubo([(0, -.17, 0), (math.cos(a) * .5, -.17, math.sin(a) * .5)], .06, mat(HIERRO, 0.45, 0.9))
        bola((0, -.2, 0), (.18, .1, .18), mat("18141c", 0.5, 0.5))
    elif k == "placa_guardian":
        placa([(-.62, .72), (-.2, .9), (0, .72), (.2, .9), (.62, .72), (.72, .1), (.38, -.3), (.55, -.45), (0, -.95),
               (-.5, -.3), (-.72, .1)], .2, mat("5c6470", 0.45, 0.9), bisel=.07)
        o = mat(ORO, 0.35, 0.95)
        tubo([(-.55, -.14, .62), (-.62, -.14, .1), (0, -.14, -.8), (.62, -.14, .1), (.55, -.14, .62)], .05, o, 8)
        cristal((0, -.14, -.22), (0, -.14, .48), .17, mat("ff8c28", 0.2, brillo=1.4), 4)
    elif k == "polvo_oseo":
        torno([(.55, 0), (.72, .2), (.62, .55), (.34, .72), (.46, .9), (.52, .94)], mat("7a5a3a", 0.95))
        aro((0, -.05, .72), .36, .05, mat("c8b080", 0.9), sz=.3)
        torno([(.44, 0), (.3, .12), (.05, .22)], mat("f0eadc", 0.95, brillo=0.15), pos=(0, 0, .9))
        for s in (1, -1):
            tubo([(-.75, -.75, .05 - s * .12), (.05, -.75, .05 + s * .2)], .075, mat(HUESO, 0.6))
            bola((.09, -.75, .05 + s * .2), .12, mat(HUESO, 0.6), 2)
        for x, z in ((.35, .06), (.5, .02), (.62, .08), (.45, .14)):
            bola((x, -.7, z - .02), .07, mat("f0eadc", 0.95), 1, False)
    elif k == "sillar":
        piedra = mat("8c857a", 0.95)
        caja((0, 0, 0), (.85, .45, .55), piedra, giro=(0, -.08, .25))
        tubo([(-.3, -.6, .12), (.02, -.55, -.2), (.34, -.45, .2)], .045, mat("3c3832", 0.9), 6)
        aro((.02, -.56, .08), .28, .035, mat("3c3832", 0.9), n=20, a0=.2, a1=2.9)
    elif k == "tablas":
        for i, (dx, g) in enumerate(((-.05, -.06), (.08, .05), (-.02, -.02))):
            caja((dx, -i * .06, -.45 + i * .34), (.98, .28, .13), mat(("8a5f38", "a0743f", "7e5430")[i], 0.85), giro=(0, g, 0),
                 bisel=.06)
            for x in (-.75, .75):
                bola((dx + x, -.36 - i * .06, -.45 + i * .34), .05, mat(HIERRO, 0.4, 0.9), 1)
    elif k == "velo_espectral":
        m = mat("7ae8c8", 0.6, brillo=0.7, color_brillo="3cd8a8")
        V, F = [], []
        nx, nz = 24, 18
        for j in range(nz + 1):
            t = j / nz
            for i in range(nx + 1):
                u = i / nx * 2 - 1
                w = .35 + .65 * t ** .7
                V.append((u * w * .85 + .12 * math.sin(t * 5), .18 * math.sin(u * 9 + t * 3) * t,
                          .85 - t * 1.6 - .22 * abs(math.sin(u * 7)) * t ** 4))
        for j in range(nz):
            for i in range(nx):
                a = j * (nx + 1) + i
                F.append((a, a + 1, a + nx + 2, a + nx + 1))
        malla(V, F, m)
        aro((0, 0, .9), .3, .07, mat(PLATA, 0.3, 0.9), sz=.4)
    elif k == "vidriera":
        cont = [(-.62, -.95), (.62, -.95), (.62, .25)] + \
            [(math.cos(a) * .62, .25 + math.sin(a) * .75) for a in np.linspace(.15, math.pi - .15, 10)] + [(-.62, .25)]
        placa(cont, .06, mat("281c38", 0.3, 0.3), y=.06)
        for x, z, w, h, col in ((-.29, -.6, .25, .28, "d02838"), (.29, -.6, .25, .28, "2860d0"), (-.29, .0, .25, .25, "e0a020"),
                                (.29, .0, .25, .25, "28a058"), (-.24, .52, .2, .2, "2860d0"), (.24, .52, .2, .2, "a030b0"),
                                (0, .82, .12, .12, "e0a020")):
            caja((x, -.01, z), (w, .03, h), mat(col, 0.1, 0.1, 1.0), bisel=.2)
        plomo = mat("3a3c44", 0.4, 0.9)
        tubo([(x, -.02, z) for x, z in cont + cont[:1]], .075, plomo, 8)
        tubo([(0, -.05, -.92), (0, -.05, .95)], .045, plomo, 6)
        for z in (-.3, .3):
            tubo([(-.6, -.05, z), (.6, -.05, z)], .045, plomo, 6)
    elif k == "voz_embotellada":
        torno([(.5, 0), (.66, .12), (.68, .8), (.5, 1.05), (.2, 1.15), (.2, 1.34), (.27, 1.38)],
              mat("46606c", 0.08, 0.5))
        torno([(.24, 1.36), (.28, 1.56), (.2, 1.6)], mat(CORCHO, 0.9))
        aro((0, -.02, 1.24), .23, .05, mat(BRONCE, 0.35, 0.9), sz=.3)
        tubo([(math.cos(t) * (.04 + t * .045), -.72, .55 + math.sin(t) * (.04 + t * .045)) for t in np.linspace(0, 11, 70)],
             .038, mat("ffe8a0", 0.4, brillo=2.6), 6)
    else:
        return False
    return True


ELEMENTOS = {"fuego": "ff6a18", "hielo": "8ce0ff", "electricidad": "f0e040", "oscuridad": "8a38d0", "arcano": "ff50c8",
             "gravedad": "5a78ff"}
MATERIALES = ["oro", "madera", "mineral", "hierba", "esencia", "fragmento_runa"] + [f"fragmento_{e}" for e in ELEMENTOS]
AMULETOS = {"amuleto_ambar": (BRONCE, "f09a18", "gota"), "amuleto_hueso": (CUERO, "c82838", "colmillo"),
            "amuleto_plata": (PLATA, "78b8e8", "disco"), "amuleto_prisma": (PLATA, "d890ff", "prisma")}
ANILLOS = {"anillo_cobre": (COBRE, "e8a070", "liso"), "anillo_hierro_frio": (HIERRO, "a0dcff", "cabujon"),
           "anillo_obsidiana": ("2c2834", "a050e0", "punta"), "anillo_plata": (PLATA, "4888f0", "facetado")}


def construir(k, txt):
    """Arma el modelo de `k` en la escena y devuelve las opciones de render; None si no tiene."""
    slot = campo(txt, "slot")
    clase = clase_de(txt)
    h = zlib.crc32(campo(txt, "collection").encode())
    plano = dict(inclinacion=0.0, giro=-18.0, margen=.86)
    if k in POCIONES:
        frasco(*POCIONES[k])
        return dict(plano, inclinacion=12.0)
    if slot in ("amuleto", "anillo"):
        tabla = AMULETOS if slot == "amuleto" else ANILLOS
        if k in tabla:
            metal, gema, forma = tabla[k]
            brillo = 0.7
        else:
            tela, ribete, luz = KIND.get(clase) or ["6a5a3a", "d8b060", "ffd890"]
            gema = luz if clase in ("animas", "mezcla") else ribete
            metal = {"sangrado": HIERRO, "fuego": COBRE, "hielo": PLATA, "rayo": PLATA, "veneno": BRONCE,
                     "espinas": BRONCE, "animas": "3a3444", "mezcla": "8a8494"}.get(clase, BRONCE)
            formas = ["disco", "gota", "prisma", "rombo", "luna", "ojo", "estrella"] if slot == "amuleto" else \
                ["cabujon", "punta", "facetado"]
            forma = formas[h % len(formas)]
            brillo = 1.3
        (amuleto if slot == "amuleto" else anillo)(metal, gema, forma, brillo)
        return dict(plano, giro=-30.0 if slot == "anillo" else -12.0, inclinacion=0.0 if slot == "amuleto" else -12.0,
                    color_halo=KIND[clase][2] if clase else None)
    if k == "oro":
        oro()
        return dict(margen=.88, inclinacion=0.0, giro=-20.0)
    if k in ("madera", "mineral", "hierba"):
        {"madera": madera, "mineral": mineral, "hierba": hierba}[k]()
        return dict(plano)
    if k == "esencia":
        gemas("b478ff", 2)
        return dict(plano, color_halo="b48cff")
    if k == "fragmento_runa":
        fragmento_runa()
        return dict(plano)
    if k.startswith("fragmento_") and k[10:] in ELEMENTOS:
        gemas(ELEMENTOS[k[10:]], list(ELEMENTOS).index(k[10:]))
        return dict(plano, color_halo=ELEMENTOS[k[10:]])
    if misc(k):
        return dict(plano)
    return None


# ---------- armaduras: las mismas mallas que se ven puestas ----------
def _material_pieza(fam, mascara):
    m = bpy.data.materials.new("p")
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes["Principled BSDF"]

    def img(k, color):
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(f"{CHARS}/jugador_{fam}_{k}.png", check_existing=True)
        if not color:
            n.image.colorspace_settings.name = "Non-Color"
        return n
    if mascara:
        e = nt.nodes.new("ShaderNodeEmission")
        nt.links.new(img("tinte", False).outputs["Color"], e.inputs["Color"])
        nt.links.new(e.outputs["Emission"], nt.nodes["Material Output"].inputs["Surface"])
        return m
    nt.links.new(img("albedo", True).outputs["Color"], b.inputs["Base Color"])
    nm = nt.nodes.new("ShaderNodeNormalMap")
    nt.links.new(img("normal", False).outputs["Color"], nm.inputs["Color"])
    nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    sep = nt.nodes.new("ShaderNodeSeparateColor")
    nt.links.new(img("orm", False).outputs["Color"], sep.inputs["Color"])
    nt.links.new(sep.outputs["Green"], b.inputs["Roughness"])
    k = nt.nodes.new("ShaderNodeMath")
    k.operation = "MULTIPLY"
    k.inputs[1].default_value = 0.6
    nt.links.new(sep.outputs["Blue"], k.inputs[0])
    nt.links.new(k.outputs[0], b.inputs["Metallic"])
    return m


def _pose_pieza(pieza):
    """Importa jugador.glb y deja solo la pieza, posada para el icono."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=f"{CHARS}/jugador.glb")
    sc = bpy.context.scene
    arm = next(o for o in sc.objects if o.type == "ARMATURE")
    slot = pieza.split("_")[1]
    mallas = [o for o in sc.objects if o.type == "MESH" and o.name in (pieza, pieza + "_brazos")]
    if slot == "torso":  # brazos a los costados, como una prenda en una percha
        for nombre, s in (("upperarm.l", 1), ("upperarm.r", -1)):
            pb = arm.pose.bones[nombre]
            x = 1 if (arm.matrix_world @ pb.head).x > 0 else -1
            giro = Matrix.Rotation(x * math.radians(52), 4, "Y")
            t = Matrix.Translation(pb.head)
            pb.matrix = t @ giro @ t.inverted() @ pb.matrix
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    nuevas = []
    for o in mallas:
        me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
        me.transform(Matrix.Rotation(math.pi, 4, "Z") @ o.matrix_world)  # que el frente mire a la cámara
        if slot == "manos":  # cada guante con los dedos hacia abajo, uno al lado del otro
            V = np.array([v.co for v in me.vertices])
            for s in (-1, 1):
                sel = V[:, 0] * s > 0
                c = V[sel].mean(0)
                R = np.array(Matrix.Rotation(s * math.radians(84), 3, "Y"))
                V[sel] = (V[sel] - c) @ R.T + (s * 0.11, 0, 1.0)
            for v, p in zip(me.vertices, V):
                v.co = p
        n = bpy.data.objects.new("i", me)
        sc.collection.objects.link(n)
        nuevas.append(n)
    for o in list(sc.objects):
        if o not in nuevas:
            bpy.data.objects.remove(o)
    return nuevas


def render_pieza(pieza, render_escena):
    """Dos pasadas (color neutro y máscara) que después se componen por conjunto."""
    os.makedirs(TMP, exist_ok=True)
    fam = pieza.split("_")[0]
    slot = pieza.split("_")[1]
    opciones = dict(inclinacion=0.0, giro={"botas": -40.0, "cabeza": -28.0}.get(slot, -14.0), margen=.9, contorno=False,
                    plano=True)
    if slot == "cabeza" and fam != "placas":  # de frente la capucha parece un aro: de tres cuartos se entiende
        opciones.update(giro=-58.0, inclinacion=6.0)
    for mascara in (False, True):
        for o in _pose_pieza(pieza):
            o.data.materials.clear()
            o.data.materials.append(_material_pieza(fam, mascara))
        render_escena(f"{TMP}/{pieza}{'_m' if mascara else ''}.png", (256, 256), muestras=8 if mascara else 32, **opciones)


def _a_lineal(a):
    return np.where(a <= 0.04045, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)


def _a_srgb(a):
    a = np.clip(a, 0, 1)
    return np.where(a <= 0.0031308, a * 12.92, 1.055 * a ** (1 / 2.4) - 0.055)


def componer(pieza, txt, rareza, ruta):
    """Mismo teñido que armadura.gdshader, sobre el render neutro."""
    im = np.asarray(Image.open(f"{TMP}/{pieza}.png").convert("RGBA"), np.float32) / 255
    mk = np.asarray(Image.open(f"{TMP}/{pieza}_m.png").convert("RGBA"), np.float32) / 255
    a = _a_lineal(im[..., :3])
    m = _a_lineal(mk[..., :3])
    clase = clase_de(txt)
    l = (a @ np.array([0.2126, 0.7152, 0.0722]) / 0.2)[..., None]
    fam, _, v = pieza.split("_")
    if clase:
        tela, rib, luz = (np.array(lin(x)) for x in KIND[clase])
        virado, k_vir = (lin("5a5468") if clase == "animas" else rib), 0.45
    else:
        c = COMUN[fam]
        tela, rib, luz = np.array(lin(c[int(v)])), np.array(lin(c[2 + int(v)])), None
        virado, k_vir = (1.0, 1.0, 1.0), 0.0
    if clase == "mezcla":
        y, x = np.mgrid[0:256, 0:256] / 256.0
        iris = 0.5 + 0.5 * np.cos(2 * math.pi * ((x * 1.3 - y * 0.9)[..., None] + np.array((0.0, 0.33, 0.67))))
        rib, luz = iris * 0.6, iris * 0.6
        tela = iris * 0.04 + tela * 0.5
    mr, mg, mb = m[..., 0:1], m[..., 1:2], m[..., 2:3]
    out = a * (1 - mr) + tela * l * mr
    out = out * (1 - mg) + rib * l * mg
    virado = np.array(virado) / max(max(virado), 0.01)
    out = out * (1 - mb * k_vir) + out * virado * mb * k_vir
    if luz is not None:
        out = out + luz * (mg * l * l * 0.45)
    rgba = np.dstack([_a_srgb(out * 1.25), im[..., 3]])
    Image.fromarray((rgba * 255 + 0.5).astype(np.uint8)).save(ruta)
