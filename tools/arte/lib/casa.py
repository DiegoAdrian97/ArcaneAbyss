"""Helpers de aldea y ruinas sobre kit.py: paredes de entramado, techos, ventanas, puertas, preview al atardecer.

Muros en coordenadas locales: x a lo largo, +y hacia AFUERA, z arriba. lado(w, d, k, t) da la matriz.
"""
import math
import os
import sys

import kit
from kit import R, T, Matrix, Pieza, Vector, bmesh, bpy, noise

PI = math.pi
MODELOS = os.path.join(kit.RAIZ, "assets/models/env")
OSCURO = "ladrillo_oscuro"

kit.PALETA.update({
    "revoque": ("8a8273", .95, 0), "teja": ("45474f", .7, 0), "paja": ("7d6a3c", .95, 0),
    "musgo": ("4b5433", .95, 0), "corteza": ("4a3a2c", .95, 0), "cristal": ("5a7a80", .15, 0), "vidrio_luz": ("ffb45e", .2, 0), "cristal_arcano": ("ff2fb3", .3, 0),
})
_base_mat = kit._mat_preview
_EMISION = {"vidrio_luz": ("ff8a2a", 1.5), "cristal_arcano": ("ff2fb3", 7.0),
            "emisivo_arcano": ("ff3fc0", 6.0), "emisivo_fuego": ("ff6a12", 6.0)}


def _mat(m):
    nom = m.name.split(".")[0]
    if nom not in _EMISION:
        return _base_mat(m)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    b = nt.nodes.new("ShaderNodeBsdfPrincipled")
    nt.links.new(b.outputs[0], out.inputs[0])
    col, f = _EMISION[nom]
    b.inputs["Base Color"].default_value = (*[c * .15 for c in kit.lin(col)], 1)
    b.inputs["Emission Color"].default_value = (*kit.lin(col), 1)
    b.inputs["Emission Strength"].default_value = f


kit._mat_preview = _mat


# ------------------------------------------------------------------ primitivas baratas
def poliedro(p, verts, caras, mat, M=None, **kw):
    bm = bmesh.new()
    vs = [bm.verts.new(v) for v in verts]
    for c in caras:
        bm.faces.new([vs[i] for i in c])
    bm.normal_update()
    p.add(bm, mat, M, **kw)


def tabla(p, a, b, ancho, alto, mat="madera_viga", M=None, bisel=0.012, jit=0.008, **kw):
    """Viga de a a b (coords locales de M): sección achaflanada (28 tris) o recta si bisel=0 (12)."""
    a, b = Vector(a), Vector(b)
    d = b - a
    mm = (M or Matrix()) @ T(*((a + b) / 2)) @ d.to_track_quat("X", "Z").to_matrix().to_4x4()
    rng = p.rng
    h, w, L = ancho / 2, alto / 2, d.length / 2
    c = min(bisel * 1.8, h * .5, w * .5)
    sec = ([(-h + c, -w), (h - c, -w), (h, -w + c), (h, w - c), (h - c, w), (-h + c, w), (-h, w - c), (-h, -w + c)]
           if c else [(-h, -w), (h, -w), (h, w), (-h, w)])
    n = len(sec)
    bm = bmesh.new()
    capa = bm.faces.layers.int.new("canto")
    aros = [[bm.verts.new((x + rng.uniform(-.02, .02) * bool(bisel), y + rng.uniform(-jit, jit),
                           z + rng.uniform(-jit, jit))) for y, z in sec] for x in (-L, L)]
    for i in range(n):
        j = (i + 1) % n
        f = bm.faces.new((aros[0][i], aros[0][j], aros[1][j], aros[1][i]))
        if c and i % 2:
            f[capa] = 1
    bm.faces.new(aros[0][::-1])
    bm.faces.new(aros[1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    p.add(bm, mat, mm, uv_dir=(M.to_3x3() @ d) if M else d, **kw)


def sillar(p, pos, dim, M=None, bisel=0.045, mat="piedra_tallada", doble=False):
    """Bloque barato (18 tris): cara +y achaflanada, sin dorso. doble=True achaflana ambas caras."""
    rng = p.rng
    x, y, z = (d / 2 for d in dim)
    j = lambda: rng.uniform(-.018, .012)
    bm = bmesh.new()
    capa = bm.faces.layers.int.new("canto")
    aro = lambda yy, m: [bm.verts.new((sx * (x - m) + j(), yy + j() * .6, sz * (z - m) + j()))
                         for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    aros = [aro(y, bisel), aro(y - bisel, 0)]
    aros += [aro(-y + bisel, 0), aro(-y, bisel)] if doble else [aro(-y, 0)]
    bm.faces.new(aros[0])
    if doble:
        bm.faces.new(aros[-1])
    for k, (u, v) in enumerate(zip(aros, aros[1:])):
        for i in range(4):
            f = bm.faces.new((u[i], v[i], v[(i + 1) % 4], u[(i + 1) % 4]))
            if k == 0 or (doble and k == 2):
                f[capa] = 1
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    p.add(bm, mat, (M or Matrix()) @ T(*pos))


def hiladas(p, L, z0, z1, grosor, M, hilada=.34, largo=(.5, 1.0), hueco=None, doble=False, prof=.05):
    rng = p.rng
    n = max(1, round((z1 - z0) / hilada))
    h = (z1 - z0) / n
    for k in range(n):
        x = -L / 2
        while x < L / 2 - .01:
            w = rng.uniform(*largo)
            if L / 2 - x - w < largo[0] * .7:
                w = L / 2 - x
            partes = [(x, x + w)]
            if hueco:  # recorta el bloque contra los vanos
                for hx, ha, hz, *hz0 in hueco:
                    if z0 + k * h < hz - .05 and z0 + (k + 1) * h > (hz0[0] if hz0 else -9) + .05:
                        nuevas = []
                        for a, b in partes:
                            nuevas += [(a, min(b, hx - ha / 2)), (max(a, hx + ha / 2), b)]
                        partes = [(a, b) for a, b in nuevas if b - a > .09]
            for a, b in partes:
                sillar(p, ((a + b) / 2, rng.uniform(-prof, 0), z0 + (k + .5) * h),
                       (b - a - .02, grosor, h - .018 + rng.uniform(-.015, .01)), M, doble=doble)
            x += w


def torcida(p, a, b, ancho, alto, comba=0.05, n=3, M=None, eje=(1, 0, 0), **kw):
    """Viga con panza: n tramos; eje = dirección de la comba."""
    a, b, e = Vector(a), Vector(b), Vector(eje)
    fase = p.rng.choice((-1, 1)) * comba
    pts = [a.lerp(b, i / n) + e * fase * math.sin(PI * i / n) for i in range(n + 1)]
    for u, v in zip(pts, pts[1:]):
        d = (v - u).normalized() * .03
        tabla(p, u - d, v + d, ancho, alto, M=M, **kw)


def clavija(p, pos, M=None, r=0.035, mat="madera_viga", largo=0.05):
    """Taco saliendo hacia +y local."""
    p.torno([(r, 0), (r * .85, largo)], seg=4, mat=mat, jit=0,
            M=(M or Matrix()) @ T(*pos) @ R(-PI / 2, "X"))


def lado(w, d, k, t=0.3):
    """Matriz del muro k (0 frente +Y, 1 derecha +X, 2 fondo, 3 izquierda). Devuelve (M, largo)."""
    if k in (0, 2):
        return R(PI * (k == 2)) @ T(0, d / 2 - t / 2, 0), w
    return R(-PI / 2 if k == 1 else PI / 2) @ T(0, w / 2 - t / 2, 0), d


# ------------------------------------------------------------------ piedra
def zocalo(p, L, z1, M, grosor=0.42, huecos=(), largo=(.55, 1.05), hilada=.38, z0=0.0, doble=False):
    """Hiladas de piedra; huecos = [(x, ancho, z_hasta)]."""
    hiladas(p, L, z0, z1, grosor, M, hilada=hilada, largo=largo, hueco=huecos, doble=doble)
    x = -L / 2
    for hx, ha, hz, *_ in sorted(huecos) + [(L / 2, 0, 0)]:
        x1 = hx - ha / 2
        if x1 - x > .1:
            p.caja(((x + x1) / 2, 0, (z0 + z1) / 2), (x1 - x, grosor * .55, z1 - z0 - .04), bisel=0,
                   mat=OSCURO, M=M, ao=.5)
        x = hx + ha / 2


def escalones(p, x, y, n, ancho, huella, alto, M=None, colision=True, mat="losa"):
    """n escalones que bajan hacia +y desde (x, y, n*alto). Colisión en rampa."""
    for i in range(n):
        z = alto * (n - i)
        xs = [-ancho / 2, p.rng.uniform(-ancho * .15, ancho * .15), ancho / 2]
        for a, b in zip(xs, xs[1:]):
            p.bloque((x + (a + b) / 2, y + huella * (i + .5), z / 2), (b - a - .015, huella + .03, z - .004 * i),
                     bisel=.035, desorden=.015, astillas=.6, mat=mat, M=M)
    if colision:
        p.col_convexa([(M or Matrix()) @ Vector((x + sx * ancho / 2, yy, zz)) for sx in (-1, 1)
                       for yy, zz in ((y, 0), (y + n * huella, 0), (y, n * alto))])


# ------------------------------------------------------------------ entramado
def grieta_listones(p, xa, xb, za, zb, t, M):
    """Revoque caído: alma oscura, listones a la vista y bordes rotos."""
    rng = p.rng
    p.caja(((xa + xb) / 2, -.05, (za + zb) / 2), (xb - xa, t * .35, zb - za), bisel=0, mat=OSCURO, M=M, ao=.45)
    n = int((zb - za) / .14)
    for i in range(n):
        z = za + (i + .6) * (zb - za) / n
        tabla(p, (xa, .03, z + rng.uniform(-.015, .015)), (xb, .03, z + rng.uniform(-.015, .015)),
              .03, .055, M=M, bisel=0)
    f = t / 2 - .04
    cx, cz = xa + (xb - xa) * rng.uniform(.3, .7), za + (zb - za) * rng.uniform(.3, .7)
    bordes = [[(xa, za), (xb, za), (xb, za + (cz - za) * .5), (cx + .08, za + (cz - za) * .7),
               (cx - .15, za + (cz - za) * .3), (xa, za + (cz - za) * .6)],
              [(xa, zb), (xa, zb - (zb - cz) * .8), (cx - .1, zb - (zb - cz) * .4),
               (cx + .12, zb - (zb - cz) * .75), (xb, zb - (zb - cz) * .3), (xb, zb)]]
    for poli in bordes:
        p.prisma(poli, -t / 2 + .06, f, bisel=.012, mat="revoque", M=M, jit=.012)


def panel(p, xa, xb, za, zb, t, M, roto=0.0):
    if xb - xa < .08 or zb - za < .08:
        return
    rng = p.rng
    if rng.random() < roto and xb - xa > .45 and zb - za > .5:
        return grieta_listones(p, xa, xb, za, zb, t, M)
    f = t / 2 - .045 - rng.uniform(0, .02)
    p.prisma([(xa, za), (xb, za), (xb, zb), (xa, zb)], -t / 2 + .045, f, bisel=0, mat="revoque", M=M)
    if rng.random() < .35 and zb - za > .7:  # rajadura
        x, z = rng.uniform(xa + .1, xb - .1), zb - .02
        pts = [(x, f + .002, z)]
        while z > za + (zb - za) * rng.uniform(.3, .6):
            z -= rng.uniform(.1, .2)
            x = min(xb - .03, max(xa + .03, x + rng.uniform(-.1, .1)))
            pts.append((x, f + .002, z))
        if len(pts) > 2:
            p.tubo(pts, [.012] * (len(pts) - 1) + [.003], seg=3, mat=OSCURO, M=M, tapas=False, ao=.35)


def muro_entramado(p, L, z0, z1, M, abre=(), t=0.3, paso=1.5, roto=0.1, riostras=True, medio=True,
                   postes=True):
    """abre = [(x, z_abajo, ancho, alto, tipo)] con tipo 'vent'|'puerta'|'hueco' (z absoluta)."""
    rng = p.rng
    xs = [-L / 2 + .11, L / 2 - .11]
    for x, _, a, _, _ in abre:
        xs += [x - a / 2 - .07, x + a / 2 + .07]
    xs.sort()
    llenos = [xs[0]]
    for a, b in zip(xs, xs[1:]):
        dentro = any(abs((a + b) / 2 - o[0]) < o[2] / 2 for o in abre)
        n = 1 if dentro else max(1, round((b - a) / paso))
        llenos += [a + (b - a) * i / n + (rng.uniform(-.08, .08) if 0 < i < n else 0) for i in range(1, n + 1)]
    xs = llenos
    # solera y carrera
    cortes = sorted((o[0] - o[2] / 2, o[0] + o[2] / 2) for o in abre if o[1] <= z0 + .05)
    x = -L / 2
    for a, b in cortes + [(L / 2, L / 2)]:
        if a - x > .1:
            tabla(p, (x, .01, z0 + .09), (a, .01, z0 + .09), t + .02, .18, M=M)
        x = b
    torcida(p, (-L / 2 - .04, .02, z1 - .1), (L / 2 + .04, .02, z1 - .1), t + .03, .2, comba=.035,
            n=max(2, int(L / 2.5)), eje=(0, 0, 1), M=M)
    for x in xs:
        if postes:
            ext = x in (xs[0], xs[-1])
            an = .22 if ext else .14
            torcida(p, (x + rng.uniform(-.02, .02), 0, z0), (x + rng.uniform(-.02, .02), 0, z1),
                    t + (.05 if ext else 0), an, comba=rng.uniform(.01, .04), n=2, eje=(1, 0, 0), M=M)
            for z in (z0 + .09, z1 - .1):
                clavija(p, (x, t / 2 + .005, z), M=M)
    bahias = list(zip(xs, xs[1:]))
    for i, (a, b) in enumerate(bahias):
        op = next((o for o in abre if abs((a + b) / 2 - o[0]) < o[2] / 2), None)
        ia, ib = a + .06, b - .06
        if op:
            _, oz, oa, oh, tipo = op
            if oz > z0 + .1:
                panel(p, ia, ib, z0 + .18, oz - .08, t, M, roto)
                tabla(p, (a, 0, oz - .05), (b, 0, oz - .05), t + .03, .1, M=M)
            if oz + oh < z1 - .3:
                tabla(p, (a, 0, oz + oh + .06), (b, 0, oz + oh + .06), t + .04, .13, M=M)
                panel(p, ia, ib, oz + oh + .12, z1 - .2, t, M)
        else:
            diag = riostras and (i == 0 or i == len(bahias) - 1) and b - a > .6
            zm = z0 + (z1 - z0) * (.52 + rng.uniform(-.06, .06))
            if medio and not diag:
                tabla(p, (a, 0, zm + rng.uniform(-.05, .05)), (b, 0, zm + rng.uniform(-.05, .05)), t, .12, M=M)
                clavija(p, (a, t / 2, zm), M=M, r=.028)
                panel(p, ia, ib, z0 + .18, zm - .04, t, M, roto)
                panel(p, ia, ib, zm + .04, z1 - .2, t, M, roto)
            else:
                panel(p, ia, ib, z0 + .18, z1 - .2, t, M)
            if diag:
                s = 1 if i == 0 else -1
                u, v = (a, b) if s > 0 else (b, a)
                torcida(p, (u + s * .03, t / 2 - .06, z0 + .2), (v - s * .06, t / 2 - .06, z1 - .28),
                        .1, .13, comba=.07, eje=(s * .7, 0, -.7), M=M)


def hastial(p, ancho, z0, alto, M, t=0.26, vent=False):
    """Frontón triangular de revoque con pendolón y tornapuntas."""
    h = ancho / 2
    zc = lambda x: z0 + alto * (1 - abs(x) / h)
    n = 3
    xs = [-h, -h * .62, -h * .24, h * .24, h * .62, h] if vent else [-h, -h * .66, -h * .33, 0, h * .33, h * .66, h]
    for a, b in zip(xs, xs[1:]):
        if vent and abs((a + b) / 2) < .1:
            p.prisma([(a, z0), (b, z0), (b, z0 + alto * .2), (a, z0 + alto * .2)], -t / 2 + .05, t / 2 - .05,
                     bisel=0, mat="revoque", M=M)
            zv = z0 + alto * .2 + .85
            p.prisma([(a, zv), (b, zv), (b, zc(b)), (0, z0 + alto), (a, zc(a))], -t / 2 + .05, t / 2 - .05,
                     bisel=0, mat="revoque", M=M)
            continue
        poli = [(a, z0), (b, z0), (b, zc(b) - .001), (a, zc(a) - .001)]
        poli = [q for i, q in enumerate(poli) if q[1] > z0 + .002 or i < 2]
        p.prisma(poli, -t / 2 + .05, t / 2 - .05 - p.rng.uniform(0, .02), bisel=0, mat="revoque", M=M)
    for x in xs[1:-1]:
        tabla(p, (x, .02, z0), (x, .02, zc(x) - .03), t, .13, M=M)
    tabla(p, (-h, .03, z0 + .04), (h, .03, z0 + .04), t + .04, .15, M=M)
    for s in (-1, 1):
        torcida(p, (s * h, .06, z0 + .02), (0, .06, z0 + alto - .02), t, .16, comba=.04,
                eje=(s * .5, 0, .85), M=M)
    if vent:
        ventana(p, 0, z0 + alto * .2, xs[3] - xs[2] - .14, .8, M, t=t, postigos=False)


# ------------------------------------------------------------------ vanos
def ventana(p, x, z0, ancho, alto, M, t=0.3, postigos=True, alfeizar=True, luz=True, doble=False):
    rng = p.rng
    a, b, c, d = x - ancho / 2, x + ancho / 2, z0, z0 + alto
    f = t / 2
    for u, v in (((a, f - .05, c), (a, f - .05, d)), ((b, f - .05, c), (b, f - .05, d)),
                 ((a - .06, f - .04, d), (b + .06, f - .04, d)), ((a - .06, f - .04, c), (b + .06, f - .04, c))):
        tabla(p, u, v, .12, .09, M=M)
    y = f - .12
    poliedro(p, [(a, y, c), (b, y, c), (b, y, d), (a, y, d)], [(0, 3, 2, 1)],
             "vidrio_luz" if luz else OSCURO, M)
    poliedro(p, [(a, y - .04, c), (b, y - .04, c), (b, y - .04, d), (a, y - .04, d)], [(0, 1, 2, 3)],
             "vidrio_luz" if luz else OSCURO, M)
    for s in (y + .014, y - .054) if doble else (y + .014,):
        p.caja((x, s, (c + d) / 2), (.055, .03, alto), bisel=0, mat="madera_viga", M=M)
        p.caja((x, s, c + alto * .62), (ancho, .03, .045), bisel=0, mat="madera_viga", M=M)
        for i in (-1, 1):  # plomos en rombo
            for k in (.2, .55):
                tabla(p, (x + i * ancho / 2, s, c + alto * k), (x, s, c + alto * (k + .25)), .012, .014,
                      mat="hierro", M=M, bisel=0, jit=0)
                tabla(p, (x, s, c + alto * k), (x + i * ancho / 2, s, c + alto * (k + .25)), .012, .014,
                      mat="hierro", M=M, bisel=0, jit=0)
    if alfeizar:
        p.bloque((x, f + .04, c - .07), (ancho + .28, .2, .09), bisel=.02, mat="piedra_tallada", M=M)
    if postigos:
        caido = rng.randrange(6)
        for k, s in enumerate((-1, 1)):
            hx = x + s * (ancho / 2 + .06)
            m = M @ T(hx, f + .035, c) @ R(s * rng.uniform(.05, .3)) @ T(s * ancho / 4, 0, 0)
            if k == caido:
                m = m @ T(0, 0, -.1) @ R(s * .22, "Y")
            w = ancho / 2
            for i in range(3):
                p.caja((-w / 2 + w / 3 * (i + .5), 0, alto / 2 + rng.uniform(-.015, .015)),
                       (w / 3 - .012, .045, alto - .02), bisel=0, mat="madera_tabla", M=m)
            for z in (alto * .2, alto * .78):
                p.caja((0, .032, z), (w - .03, .02, .055), bisel=0, mat="hierro", M=m)


def hoja_puerta(p, ancho, alto, M=None, punta=0.0, grosor=0.09):
    """Tablones con pernios de hierro; origen = bisagra (x=0) abajo, hoja hacia +x."""
    rng = p.rng
    n = max(4, round(ancho / .24))
    w = ancho / n
    top = lambda x: alto + punta * (1 - (2 * x / ancho - 1) ** 2)
    for i in range(n):
        a, b = i * w + .006, (i + 1) * w - .006
        p.prisma([(a, .02), (b, .02 + rng.uniform(0, .025)), (b, top(b)), ((a + b) / 2, top((a + b) / 2)),
                  (a, top(a))], -grosor / 2, grosor / 2 + rng.uniform(-.008, .006), bisel=.012,
                 mat="madera_viga", M=M, uv_dir=(0, 0, 1))
    for z in (.3, alto * .55, alto - .28):
        for s in (-1, 1):
            y = s * (grosor / 2 + .012)
            p.prisma([(0, z - .07), (ancho * .75, z - .04), (ancho * .86, z), (ancho * .75, z + .04), (0, z + .07)],
                     y - .012, y + .012, bisel=.006, mat="hierro", M=M)
            for k in range(4):
                clavija(p, (0, 0, 0), M=(M or Matrix()) @ T(ancho * (.08 + .2 * k), y + s * .008, z) @ R(PI * (s < 0)), r=.024, mat="hierro", largo=.022)
    for s in (-1, 1):
        p.tubo([(ancho * .82 + .08 * math.cos(i * PI / 4), s * (grosor / 2 + .03), alto * .47 + .08 * math.sin(i * PI / 4))
                for i in range(8)], .014, seg=4, mat="hierro", M=M, cerrado=True)


def marco_puerta(p, x, z0, ancho, alto, M, t=0.3, escalon=True, punta=0.0):
    for s in (-1, 1):
        torcida(p, (x + s * (ancho / 2 + .08), .03, z0), (x + s * (ancho / 2 + .08), .03, z0 + alto + .05),
                t + .1, .18, comba=.02, n=2, M=M)
    zt = z0 + alto + .1
    tabla(p, (x - ancho / 2 - .3, .06, zt), (x, .06, zt + .03 + punta), t + .1, .22, M=M)
    tabla(p, (x, .06, zt + .03 + punta), (x + ancho / 2 + .3, .06, zt), t + .1, .22, M=M)
    for s in (-1, 1):
        clavija(p, (x + s * (ancho / 2 + .08), t / 2 + .11, zt), M=M, r=.04)
    if escalon:
        p.bloque((x, t / 2 + .28, z0 / 2), (ancho + .5, .6, z0 + .02), bisel=.05, astillas=.8, desorden=.03,
                 mat="losa", M=M)


def puerta_fija(p, x, z0, ancho, alto, M, t=0.3):
    hoja_puerta(p, ancho, alto, M @ T(x - ancho / 2, t / 2 - .1, z0))
    marco_puerta(p, x, z0, ancho, alto, M, t)


def hoja_suelta(casa, ancho, alto, M, punta=0.0, abierta=0.0):
    """Hoja como nodo aparte `puerta` con pivote en la bisagra. M = muro@T(bisagra)."""
    p = Pieza("puerta", casa.rng.randrange(999))
    hoja_puerta(p, ancho, alto, punta=punta)
    p.col_caja((ancho / 2, 0, alto / 2), (ancho, .1, alto))
    return p, M @ R(abierta)


# ------------------------------------------------------------------ techos
def _sup(w, y0, z0, z1, comba, panza):
    def S(u, v):
        x = -w / 2 + w * u
        s = math.sin(PI * max(0, min(1, u)))
        return Vector((x, y0 * (1 - v),
                       z0 + (z1 - z0) * v - comba * s * (.35 + .65 * v) - panza * math.sin(PI * v) * (.4 + .6 * s)))
    return S


def faldon(p, S, w, M, mat="teja", ancho=.54, expo=.42, grosor=.035, deck=True, faltan=0.02):
    """Hiladas de tejas solapadas sobre la superficie S(u,v). y de S>0 (se espeja con M)."""
    rng = p.rng
    largo = (S(.5, 1) - S(.5, 0)).length
    filas = max(3, round(largo / expo))

    def normal(u, v):
        n = (S(min(1, u + .02), v) - S(max(0, u - .02), v)).cross(S(u, min(1, v + .02)) - S(u, max(0, v - .02)))
        return -n.normalized() if n.z < 0 else n.normalized()

    for k in range(filas):
        v0 = k / filas
        v1 = min(1.0, (k + 1.65) / filas)
        u = -rng.random() * ancho / w
        while u < 1:
            du = ancho * rng.uniform(.7, 1.35) / w
            a, b = max(0, u + .006 / w), min(1, u + du - .006 / w)
            u += du
            if b - a < .08 / w or (rng.random() < faltan and 0 < k < filas - 1):
                continue
            j = lambda: rng.uniform(-.28, .2) / filas
            vs = [(a, v0 + j()), (b, v0 + j()), (b, v1), (a, v1)]
            n = normal((a + b) / 2, v0)
            lev = grosor * rng.uniform(1.3, 2.4)
            top = [S(uu, vv) + n * (lev if i < 2 else .012) for i, (uu, vv) in enumerate(vs)]
            bajo = [q - n * grosor for q in top]
            poliedro(p, top + bajo, [(0, 1, 2, 3), (4, 5, 1, 0), (0, 3, 7, 4) if k % 2 else (2, 1, 5, 6)], mat, M,
                     rot_uv=False, desgaste=0.0, ao=rng.uniform(.75, 1.0))
    if deck:
        nu, nv = 8, 3
        g = [S(i / nu, k / nv) + Vector((0, 0, -.03)) for k in range(nv + 1) for i in range(nu + 1)]
        caras = []
        for k in range(nv):
            for i in range(nu):
                q = k * (nu + 1) + i
                caras.append((q, q + nu + 1, q + nu + 2, q + 1))
        poliedro(p, g, caras, "madera_tabla", M, rot_uv=False, ao=.7)


def paja(p, S, w, M, ancho=.36, expo=.42, deck=True):
    """Haces de paja escalonados, borde inferior deshilachado."""
    rng = p.rng
    largo = (S(.5, 1) - S(.5, 0)).length
    filas = max(3, round(largo / expo))
    for k in range(filas):
        v0 = k / filas
        v1 = min(1.0, (k + 1.7) / filas)
        u = -rng.random() * ancho / w
        while u < 1:
            du = ancho * rng.uniform(.75, 1.3) / w
            a, b = max(-.008, u - .03 / w), min(1.008, u + du + .03 / w)
            u += du
            if b - a < .1 / w:
                continue
            m = (a + b) / 2
            g = rng.uniform(.1, .2)
            n = Vector((0, .6, .8))
            baja = [S(a, v0 + rng.uniform(-.2, .1) / filas), S(a * .7 + m * .3, v0 - rng.uniform(.0, .5) / filas),
                    S(m, v0 + rng.uniform(-.3, .1) / filas), S(m * .3 + b * .7, v0 - rng.uniform(.0, .45) / filas),
                    S(b, v0 + rng.uniform(-.2, .1) / filas)]
            top = [q + n * g * (1.25 if i == 2 else .8) for i, q in enumerate(baja)]
            alto = [S(a, v1) + n * .03, S(m, v1) + n * .06, S(b, v1) + n * .03]
            vs = top + alto + baja
            caras = [(0, 1, 6, 5), (1, 2, 6), (2, 3, 6), (3, 4, 7, 6),
                     (8, 9, 1, 0), (9, 10, 2, 1), (10, 11, 3, 2), (11, 12, 4, 3), (0, 5, 8), (4, 12, 7)]
            poliedro(p, vs, caras, "paja", M, uv_dir=(M.to_3x3() @ (S(m, 1) - S(m, 0))), ao=rng.uniform(.7, 1.0),
                     desgaste=0.0)
    if deck:
        g = [S(i / 8, k / 2) + Vector((0, 0, -.04)) for k in range(3) for i in range(9)]
        poliedro(p, g, [(k * 9 + i, k * 9 + i + 9, k * 9 + i + 10, k * 9 + i + 1) for k in range(2) for i in range(8)],
                 "madera_tabla", M, rot_uv=False, ao=.6)


def techo(p, w, d, z0, alto, M=None, alero=.45, vuelo=.4, comba=.16, panza=.08, tipo="teja",
          asim=0.0, canalon=True, **kw):
    """Dos aguas, cumbrera a lo largo de x. w×d = planta de los muros; z0 = carrera; alto = a la cumbrera."""
    M = M or Matrix()
    W = w + 2 * vuelo
    caida = alto / (d / 2)
    for s in (0, 1):
        al = alero + (asim if s else 0)
        y = d / 2 + al
        S = _sup(W, y, z0 - al * caida + .1, z0 + alto + .1, comba, panza)
        m = M @ R(PI * s)
        (paja if tipo == "paja" else faldon)(p, S, W, m, **kw)
        for x in (0, 1):  # cabios de borde
            pts = [S(x, v) + Vector((.02 if x == 0 else -.02, 0, -.07 if tipo == "teja" else -.03))
                   for v in (-.01, .34, .67, 1.0)]
            for u, v in zip(pts, pts[1:]):
                tabla(p, u, v, .09, .2, M=m)
        n = max(2, round(w / 1.1))
        for i in range(n + 1):  # canes bajo el alero
            u = (vuelo + i * w / n) / W
            a, b = S(u, 0), S(u, al / y * 1.35)
            tabla(p, a + Vector((0, -.04, -.11)), b + Vector((0, 0, -.11)), .11, .13, M=m, bisel=0)
        tabla(p, S(0, .0) + Vector((0, 0, -.04)), S(.5, 0) + Vector((0, 0, -.04)), .06, .1, M=m)
        tabla(p, S(.5, .0) + Vector((0, 0, -.04)), S(1, 0) + Vector((0, 0, -.04)), .06, .1, M=m)
        if canalon and s == 0 and tipo == "teja":
            pts = [S(u, 0) + Vector((0, .07, -.09 - .06 * u)) for u in (0, .25, .5, .75, 1.0)]
            p.tubo(pts, .065, seg=6, mat="hierro", M=m)
            q = pts[-1] + Vector((-.3, 0, 0))
            p.tubo([q, q + Vector((0, -.25, -.3)), Vector((q.x, d / 2 + .12, q.z - .7)),
                    Vector((q.x + .05, d / 2 + .12, .15))], .045, seg=5, mat="hierro", M=m)
    n = max(4, round(W / .5))
    S = _sup(W, 1.0, z0, z0 + alto + .1, comba, 0)
    if tipo == "teja":
        for i in range(n):  # caballetes
            a, b = S(i / n, 1), S((i + 1) / n, 1)
            tabla(p, a + Vector((0, 0, .07)), b + Vector((0, 0, .07 + p.rng.uniform(-.015, .04))), .24, .11,
                  mat="teja", M=M, bisel=.04)
    else:
        pts = [M @ (S(i / 8, 1) + Vector((0, 0, .14))) for i in range(9)]
        p.tubo(pts, [.13, .16, .17, .18, .18, .18, .17, .16, .13], seg=7, mat="paja")
        for i in range(1, 8):
            q = S(i / 8, 1) + Vector((0, 0, .15))
            for s in (-1, 1):
                tabla(p, q + Vector((s * .12, -.26, -.14)), q + Vector((-s * .12, .26, -.14)), .025, .025,
                      M=M @ T(0, 0, .16), bisel=0)


def chimenea(p, x, y, z0, z1, lado_=.7, inclina=.08):
    rng = p.rng
    z, k = z0, 0
    dx, dy = rng.uniform(-1, 1) * inclina, rng.uniform(-1, 1) * inclina * .5
    while z < z1:
        h = rng.uniform(.24, .36)
        t = (z - z0) / max(.1, z1 - z0)
        s = lado_ * (1 - .14 * t)
        cx, cy = x + dx * t, y + dy * t
        e = s * .3
        for i in range(4):
            m = T(cx, cy, z + h / 2) @ R(i * PI / 2 + rng.uniform(-.04, .04))
            sillar(p, (e / 2 * (1 if k % 2 else -1), s / 2 - e / 2, 0), (s - e, e, h - .02), m)
        z += h
        k += 1
    cx, cy = x + dx, y + dy
    p.caja((cx, cy, z - .1), (lado_ * .5, lado_ * .5, .3), bisel=0, mat=OSCURO, ao=.2)
    p.bloque((cx, cy, z + .06), (lado_ * 1.1, lado_ * 1.1, .12), bisel=.04, astillas=.8)
    for s in (-1, 1):
        p.torno([(.1, z + .1), (.085, z + .34), (.11, z + .36), (.11, z + .4)], seg=7, mat="teja",
                M=T(cx + s * .14, cy, 0), tapas=False)
    p.marca("humo", (cx, cy, z + .5))


def cartel_colgante(p, M, simbolo="jarra", largo=1.1):
    """Ménsula de hierro + tabla colgada; origen en el muro, sale hacia +y."""
    p.tubo([(0, 0, .12), (0, largo, .12)], .035, seg=5, M=M)
    p.tubo([(0, 0, -.45), (0, largo * .35, -.3), (0, largo * .7, .1)], .022, seg=5, M=M)
    p.tubo([(0, largo + .06 * math.sin(a), .12 + .08 - .08 * math.cos(a)) for a in [i * .9 for i in range(6)]],
           .016, seg=4, M=M)
    y = largo * .58
    for s in (-.28, .28):
        p.cadena((0, y + s, .1), (0, y + s, -.14), eslabon=.09, grosor=.012, M=M)
    p.prisma([(y - .4, -.14), (y + .4, -.14), (y + .38, -.6), (y, -.72), (y - .38, -.6)], -.035, .035,
             bisel=.02, mat="madera_tabla", M=M, eje="x")
    for s in (-1, 1):
        m = M @ T(s * .04, y, -.4)
        if simbolo == "jarra":
            p.caja((0, -.03, 0), (.02, .2, .26), bisel=.01, mat="bronce", M=m)
            p.tubo([(0, .07, .09), (0, .16, .05), (0, .16, -.05), (0, .07, -.09)], .02, seg=4, mat="bronce", M=m)
        elif simbolo == "yunque":
            p.prisma([(-.2, .04), (-.1, -.02), (-.04, -.02), (-.09, -.13), (.11, -.13), (.06, -.02), (.16, .02),
                      (.16, .1), (-.1, .1)], -.01, .01, bisel=0, mat="hierro", M=m, eje="x")
        else:
            p.torno([(.12, -.01), (.12, .01)], seg=8, mat="bronce", M=m @ R(PI / 2, "Y"))


def torcer(p, desde=0, inclina=(0.0, 0.0), alto=6.0, ruido=.035):
    """Ladea y ondula lo acumulado (nada queda a plomo)."""
    for i in range(desde, len(p.v)):
        v = p.v[i]
        t = max(0.0, v.z / alto) ** 1.4
        n = noise.noise_vector(v * .7)
        k = min(1.0, max(0.0, v.z / .5))
        p.v[i] = Vector((v.x + (inclina[0] * t + n.x * ruido * 2) * k,
                         v.y + (inclina[1] * t + n.y * ruido * 2) * k, v.z + n.z * ruido * k))


# ------------------------------------------------------------------ salida
def armar(p, carpeta, hojas=(), **kw):
    """p → objeto (+ hojas [(Pieza, matriz)] como hijos `puerta`) → GLB. Devuelve (obj, tris)."""
    obj = p.listo(**kw)
    tris = p.tris()
    for i, (h, m) in enumerate(hojas):
        o = h.listo(suelo=None, ao_dist=.3, musgo=.3)
        o.name = "puerta" if i == 0 else f"puerta_{i + 1}"
        for j, c in enumerate(o.children):
            c.name = f"col_p{i}_{j}-convcolonly"
        o.parent = obj
        o.matrix_local = m
        tris += h.tris()
    kit.exportar(obj, os.path.join(MODELOS, carpeta), p.nombre)
    return obj, tris


def traer(carpeta, nombre, pos=(0, 0, 0), giro=0.0):
    o = kit.importar(os.path.join(MODELOS, carpeta, nombre + ".glb"))
    o.rotation_mode = "XYZ"
    o.location = pos
    o.rotation_euler = (0, 0, giro)
    return o


# ------------------------------------------------------------------ preview al atardecer
def atardecer(png, cam=None, res=(1000, 750), muestras=40, objs=None, vista=(.6, 1.0, .35), lente=45,
              suelo=True, luces=(), expo=0.35):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = muestras
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 4
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.filepath = png
    sc.view_settings.view_transform = "AgX"
    sc.view_settings.exposure = expo
    for m in bpy.data.materials:
        _mat(m)
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    nt = w.node_tree
    bg = nt.nodes["Background"]
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sx = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["Generated"], sx.inputs[0])
    rampa = nt.nodes.new("ShaderNodeValToRGB")
    cr = rampa.color_ramp
    cr.elements[0].position, cr.elements[0].color = 0.0, (*kit.lin("8a6450"), 1)
    cr.elements[1].position, cr.elements[1].color = .12, (*kit.lin("6a6478"), 1)
    cr.elements.new(.6).color = (*kit.lin("2c3348"), 1)
    nt.links.new(sx.outputs["Z"], rampa.inputs[0])
    nt.links.new(rampa.outputs[0], bg.inputs[0])
    bg.inputs[1].default_value = .9
    kit.luz("SUN", (9, 6, 5), "ffb070", 3.6, mira=(0, 0, 0))
    kit.luz("SUN", (-10, 3, 8), "7f9dff", 1.6, mira=(0, 0, 0))
    kit.luz("SUN", (-2, -10, 6), "c890ff", 1.1, mira=(0, 0, 0))
    for pos, color, e in luces:
        kit.luz("POINT", pos, color, e, radio=.15)
    bpy.context.view_layer.update()
    if suelo:
        me = bpy.data.meshes.new("_s")
        me.from_pydata([(-200, -200, -.01), (200, -200, -.01), (200, 200, -.01), (-200, 200, -.01)], [],
                       [(0, 1, 2, 3)])
        mm = bpy.data.materials.new("_suelo")
        mm.use_nodes = True
        b = mm.node_tree.nodes["Principled BSDF"]
        b.inputs["Base Color"].default_value = (*kit.lin("3b3732"), 1)
        b.inputs["Roughness"].default_value = 1
        me.materials.append(mm)
        sc.collection.objects.link(bpy.data.objects.new("_s", me))
    if cam:
        kit.camara(*cam)
    else:
        pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
        centro = sum(pts, Vector()) / len(pts)
        d = Vector(vista).normalized()
        c = kit.camara(centro + d * 10, centro, lente)
        bpy.context.view_layer.update()
        loc, _ = c.camera_fit_coords(bpy.context.evaluated_depsgraph_get(), [x for q in pts for x in q])
        c.location = loc + d * (loc - centro).length * .04
    bpy.ops.render.render(write_still=True)


def hoja(png, carpeta, nombres, columnas=None, muestras=20, res=(1400, 1000), vista=(.45, 1.0, .65), persona=True):
    """Hoja de contacto: cada GLB en su celda, con maniquí de 1.8 m."""
    kit.reset()
    columnas = columnas or math.ceil(math.sqrt(len(nombres) * 1.4))
    objs = [traer(carpeta, n) for n in nombres]
    bpy.context.view_layer.update()
    cajas = []
    for o in objs:
        pts = [c.matrix_world @ Vector(q) for c in (o, *o.children) if c.type == "MESH" for q in c.bound_box]
        cajas.append(([min(q[i] for q in pts) for i in range(3)], [max(q[i] for q in pts) for i in range(3)]))
    cw = max(b[0] - a[0] for a, b in cajas) * 1.05 + .5
    ch = max(b[1] - a[1] + (b[2] - a[2]) * .7 for a, b in cajas) + .4
    for i, (o, (a, b)) in enumerate(zip(objs, cajas)):
        o.location = (-(i % columnas) * cw - (a[0] + b[0]) / 2, -(i // columnas) * ch - (a[1] + b[1]) / 2, -a[2])
        if persona:
            kit.persona((-(i % columnas) * cw - cw * .45, -(i // columnas) * ch, 0))
    bpy.context.view_layer.update()
    atardecer(png, objs=objs, res=res, muestras=muestras, vista=vista, lente=75)


def correr(piezas, argv, carpeta):
    """CLI común: nombres (exporta) | --hoja out.png nombres."""
    if argv[:1] == ["--hoja"]:
        return hoja(argv[1], carpeta, argv[2:])
    total = 0
    for n in argv or piezas:
        kit.reset()
        r = piezas[n]()
        _, tris = armar(r[0], carpeta, r[2] if len(r) > 2 else (), **r[1])
        total += tris
        print(f"TRIS {n} {tris}", flush=True)
    print("TOTAL", len(argv or piezas), "piezas", total, "tris")


# ------------------------------------------------------------------ interiores
def piso_tablas(p, w, d, z, ancho=.34, mat="madera_tabla"):
    rng = p.rng
    n = round(w / ancho)
    a = w / n
    for i in range(n):
        x = -w / 2 + a * (i + .5)
        corte = rng.uniform(-d * .3, d * .3)
        for y0, y1 in ((-d / 2, corte), (corte, d / 2)):
            p.caja((x, (y0 + y1) / 2, z - .04 - rng.uniform(0, .008)), (a - .012, y1 - y0 - .012, .08),
                   bisel=0, mat=mat, uv_dir=(0, 1, 0))
    p.col_caja((0, 0, z - .1), (w, d, .2))


def piso_losas(p, w, d, z, paso=.8):
    rng = p.rng
    ny = round(d / paso)
    for k in range(ny):
        x = -w / 2
        while x < w / 2 - .01:
            a = rng.uniform(.6, 1.1)
            if w / 2 - x - a < .45:
                a = w / 2 - x
            p.caja((x + a / 2, -d / 2 + d / ny * (k + .5), z - .05 - rng.uniform(0, .01)),
                   (a - .02, d / ny - .02, .1), bisel=0, mat="losa")
            x += a
    p.col_caja((0, 0, z - .1), (w, d, .2))


def vigas_techo(p, w, d, z, n=4):
    for i in range(n):
        x = -w / 2 + w * (i + .5) / n + p.rng.uniform(-.08, .08)
        torcida(p, (x, -d / 2, z), (x + p.rng.uniform(-.1, .1), d / 2, z), .2, .24, comba=.05, n=3)
    tabla(p, (-w / 2, 0, z + .16), (w / 2, 0, z + .16), .22, .14)


def hogar(p, M, ancho=1.9, alto=3.0, marca="luz_hogar"):
    """Chimenea interior apoyada en un muro; M: origen al pie del muro, +y hacia la sala."""
    for s in (-1, 1):
        for k in range(4):
            sillar(p, (s * (ancho / 2 - .2), .35, .16 + k * .31), (.4 + (k % 2) * .05, .7, .31), M)
    p.bloque((0, .4, 1.44), (ancho + .2, .84, .26), bisel=.05, astillas=.8, M=M)
    p.bloque((0, .46, .08), (ancho + .3, 1.05, .14), bisel=.04, mat="losa", M=M)
    p.prisma([(-ancho / 2, 1.56), (ancho / 2, 1.56), (ancho * .3, alto), (-ancho * .3, alto)], 0, .62,
             bisel=.04, mat="piedra_rustica", M=M)
    p.caja((0, .06, .75), (ancho - .7, .1, 1.3), bisel=0, mat=OSCURO, M=M, ao=.25)
    for i in range(3):
        tabla(p, (-.4, .25 + .13 * i, .2 + .05 * (i == 1)), (.4, .5 - .11 * i, .22 + .05 * (i == 1)), .1, .1, M=M)
    for i in range(9):
        p.roca((p.rng.uniform(-.35, .35), p.rng.uniform(.2, .5), .17), .05, mat="emisivo_fuego", M=M)
    p.marca(marca, M @ Vector((0, .75, .7)))


def col_muros(p, w, d, H, t, puerta_x, puerta_w, puerta_h=2.4, frente=True):
    """Cajas de colisión de los 4 muros con vano en el frente (+Y)."""
    for s in (-1, 1):
        p.col_caja((s * (w / 2 - t / 2), 0, H / 2), (t, d, H))
    p.col_caja((0, -d / 2 + t / 2, H / 2), (w, t, H))
    if frente:
        a, b = puerta_x - puerta_w / 2, puerta_x + puerta_w / 2
        for x0, x1 in ((-w / 2, a), (b, w / 2)):
            p.col_caja(((x0 + x1) / 2, d / 2 - t / 2, H / 2), (x1 - x0, t, H))
        p.col_caja((puerta_x, d / 2 - t / 2, (H + puerta_h) / 2), (puerta_w, t, H - puerta_h))


def arco_vano(p, x, z_arranque, semi, flecha, M, t, canto=.22, n=7):
    """Arco apuntado de dovelas + enjutas sobre un vano rectangular que llega a arranque+flecha."""
    p.dovelas(x, z_arranque, semi, flecha, canto, t + .1, n=n, M=M)
    pts = kit.puntos_arco(semi, flecha, 10)
    for mitad, s in ((pts[:6], -1), (pts[5:], 1)):
        poli = [(x + px, z_arranque + pz) for px, pz in mitad] + [(x + s * semi, z_arranque + flecha)]
        p.prisma(poli, -t / 2 + .03, t / 2 - .03, bisel=0, M=M)
