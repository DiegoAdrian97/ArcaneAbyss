"""Armas en primera persona: espadas, bastones, varitas, arcos, escudos, flecha, grimorio y orbe.

  flock /tmp/pesado.lock nice -n 5 python tools/arte/armas.py [id ...] [--hoja nombre] [--sin-hoja]
Ejes de trabajo (Blender): agarre en el origen, hoja/astil hacia +Z, filo y frente hacia +Y.
Cada arma lleva su atlas pintado (albedo/normal/ORM) y materiales `runa_<elemento>` / `cristal_<elemento>`
para todo lo que brilla (el juego los reemplaza por el color del elemento).
"""
import argparse
import math
import os
import random
import sys

import bpy
import bmesh
import numpy as np
from mathutils import Matrix, Vector

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, "lib"))
import arma  # noqa: E402

SALIDA = os.path.join(arma.RAIZ, "assets/models/armas")
PREV = "/home/claude/prev/armas"
lin = arma.hexc
ELEMENTOS = {"fuego": "ff7a1a", "hielo": "4fe3ff", "electricidad": "a56bff", "oscuridad": "6a1fb0",
             "arcano": "ff2fb3", "gravedad": "3a3cff"}


def V(*a):
    return np.array(a, float)


def nz(v):
    v = np.asarray(v, float)
    return v / (np.linalg.norm(v) + 1e-12)


# ================================================================ constructores
class Arma(arma.Malla):
    def __init__(self, nombre):
        super().__init__()
        self.nombre = nombre
        self.rng = random.Random(nombre)
        self.marcas = {}
        self.pivotes = {}

    def parte(self, grupo="", pivote=None):
        self.grupo = grupo
        if pivote is not None:
            self.pivotes[grupo] = V(*pivote)

    def anillos(self, aros, kind, attr_u=None, liso=False, tapa0=True, tapa1=True):
        """Loft entre aros cerrados de igual cantidad de puntos. UV en metros."""
        n = len(aros[0])
        P = np.array([p for a in aros for p in a], float)
        per = [float(np.linalg.norm(np.roll(a, -1, 0) - a, axis=1).sum()) for a in np.array(aros)]
        u = np.linspace(0, max(per), n + 1)
        centros = np.array(aros).mean(1)
        v = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(centros, axis=0), axis=1))])
        ou, ov = len(self.f) * .013 % 3, len(self.f) * .007 % 2
        caras, uvs = [], []
        for k in range(len(aros) - 1):
            for i in range(n):
                j = (i + 1) % n
                caras.append([k * n + i, k * n + j, (k + 1) * n + j, (k + 1) * n + i])
                uvs.append([(ou + u[i], ov + v[k]), (ou + u[i + 1], ov + v[k]),
                            (ou + u[i + 1], ov + v[k + 1]), (ou + u[i], ov + v[k + 1])])
        for tapa, k, inv in ((tapa0, 0, True), (tapa1, len(aros) - 1, False)):
            if tapa:
                c = [k * n + i for i in range(n)]
                if inv:
                    c = c[::-1]
                caras.append(c)
                m = P[c].mean(0)
                e1 = nz(P[c[0]] - m)
                nn = nz(np.cross(P[c[0]] - m, P[c[1]] - m))
                e2 = np.cross(nn, e1)
                uvs.append([(5 + ou + (P[i] - m) @ e1, 5 + ov + k + (P[i] - m) @ e2) for i in c])
        attr = np.zeros((len(P), 2))
        attr[:, 0] = attr_u if attr_u is not None else 0
        attr[:, 1] = P[:, 2]
        self.agregar(P, caras, kind, uvs, attr, liso=liso)

    def torno(self, perfil, kind, seg=12, centro=(0, 0, 0), eje=(0, 0, 1), liso=True, aplana=1.0,
              torsion=0.0, deform=None):
        """Revolución de [(radio, z)] alrededor de eje."""
        e = nz(eje)
        x = nz(np.cross(e, (0, 1, 0)) if abs(e[1]) < .9 else np.cross(e, (1, 0, 0)))
        y = np.cross(e, x)
        c = V(*centro)
        aros = []
        for k, (r, z) in enumerate(perfil):
            aro = []
            for i in range(seg):
                a = i / seg * math.tau + torsion * z
                rr = r * (deform(i / seg, z) if deform else 1)
                aro.append(c + x * math.cos(a) * rr * aplana + y * math.sin(a) * rr + e * z)
            aros.append(aro)
        self.anillos(aros, kind, liso=liso)

    def mango(self, z0, z1, r, kind="cuero", vueltas=11, prof=0.0012, seg=12, anillos=34, x_aplana=1.0):
        """Empuñadura con tiento enrollado en hélice."""
        perfil = [(r, z0 + (z1 - z0) * i / anillos) for i in range(anillos + 1)]
        paso = (z1 - z0) / vueltas

        def d(u, z):
            f = ((z - z0) / paso + u) % 1.0
            panza = 1 + .07 * math.sin(math.pi * (z - z0) / (z1 - z0))
            return panza * (1 + (prof / r) * (math.sin(f * math.pi) ** .5 * 2 - 1))
        self.torno(perfil, kind, seg=seg, deform=d, aplana=x_aplana)

    def extrusion(self, poli, grosor, kind, bisel=0.003, x=0.0, plano="yz", M=None, liso=False):
        """Polígono 2D extruido y biselado. plano 'yz': poli en (y,z), espesor en X; 'xz': espesor en Y."""
        bm = bmesh.new()
        if plano == "yz":
            vs = [bm.verts.new((x - grosor / 2, a, b)) for a, b in poli]
            d = Vector((grosor, 0, 0))
        else:
            vs = [bm.verts.new((a, x - grosor / 2, b)) for a, b in poli]
            d = Vector((0, grosor, 0))
        f = bm.faces.new(vs)
        r = bmesh.ops.extrude_face_region(bm, geom=[f])
        bmesh.ops.translate(bm, verts=[v for v in r["geom"] if isinstance(v, bmesh.types.BMVert)], vec=d)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        if bisel:
            bm.normal_update()
            eds = [e for e in bm.edges if e.calc_face_angle(0) > math.radians(38)]
            bmesh.ops.bevel(bm, geom=eds, affect="EDGES", segments=1, profile=.5, offset=bisel,
                            clamp_overlap=True)
        if M is not None:
            bm.transform(M)
        bm.verts.index_update()
        self.agregar([v.co[:] for v in bm.verts], [[v.index for v in f.verts] for f in bm.faces], kind, liso=liso)
        bm.free()

    def cristal(self, base, eje, largo, r, kind, lados=6, punta=.3, cola=.12, giro=0.0):
        e = nz(eje)
        x = nz(np.cross(e, (0.3, 1, 0.2)))
        y = np.cross(e, x)
        b = V(*base)
        aros = []
        for t, rr in ((0, .12), (cola, .82), (1 - punta, 1.0), (1.0, .03)):
            aros.append([b + e * largo * t + (x * math.cos(a) + y * math.sin(a)) * r * rr *
                         (1 + .18 * math.sin(3 * a + giro))
                         for a in (giro + i / lados * math.tau for i in range(lados))])
        self.anillos(aros, kind, liso=False)

    def aro(self, centro, radio, grosor, kind, eje=(0, 0, 1), seg=28, lados=6, aplana=1.0, arco=math.tau,
            inicio=0.0):
        e = nz(eje)
        x = nz(np.cross(e, (0, 1, 0)) if abs(e[1]) < .9 else np.cross(e, (1, 0, 0)))
        y = np.cross(e, x)
        c = V(*centro)
        cerrado = arco >= math.tau - 1e-3
        n = seg if cerrado else seg + 1
        pts = [c + (x * math.cos(a) + y * math.sin(a)) * radio for a in (inicio + arco * i / seg for i in range(n))]
        if not cerrado:
            r = [grosor * (.25 + .75 * math.sin(math.pi * (i + .5) / n) ** .5) for i in range(n)]
        else:
            r = grosor
        self.tubo(pts, r, kind, seg=lados, cerrado=cerrado, aplana=aplana)

    def glifos(self, origen, avance, alto, normal, n, tam, kind, grosor=0.0007, sep=1.35, semilla=1):
        """n runas angulares en fila: origen, dirección de avance, dirección 'alto', normal de la superficie."""
        rng = random.Random(f"{self.nombre}{semilla}")
        a, h, nn = nz(avance), nz(alto), nz(normal)
        o = V(*origen) + nn * grosor * .6
        formas = [
            [((0, -1), (0, 1)), ((0, 1), (.8, .5)), ((.8, .5), (0, 0))],
            [((-.8, -1), (.8, 1)), ((.8, -1), (-.8, 1))],
            [((0, -1), (0, 1)), ((-.8, .7), (0, 0)), ((.8, .7), (0, 0))],
            [((0, -1), (.8, 0)), ((.8, 0), (0, 1)), ((0, 1), (-.8, 0)), ((-.8, 0), (0, -1))],
            [((-.5, -1), (-.5, 1)), ((-.5, 1), (.6, .3)), ((.6, .3), (-.5, -.3))],
            [((0, -1), (0, 1)), ((0, .2), (.8, 1)), ((0, -.4), (.8, .4))],
        ]
        for i in range(n):
            g = rng.choice(formas)
            c = o + a * (i * tam * sep)
            for p, q in g:
                P = c + a * p[0] * tam * .5 + h * p[1] * tam * .62
                Q = c + a * q[0] * tam * .5 + h * q[1] * tam * .62
                self.tubo([P, (P + Q) / 2, Q], [grosor * .45, grosor, grosor * .45], kind, seg=4)

    # ------------------------------------------------------------ hoja
    def hoja(self, z0, z1, ancho, grosor, kind, punta=0.14, canal=(0.06, 0.66), forma=None, mellas=0,
             curva=None, filo_kind=None, n=40, prof_canal=0.55):
        """Hoja de sección rombal con vaceo. forma(t)->(factor_frente, factor_dorso); curva(t)->desvío en Y."""
        rng = self.rng
        largo = z1 - z0
        muescas = {(rng.randrange(3, n - 6), rng.choice((-1, 1))): rng.uniform(.18, .4) for _ in range(mellas)}
        aros = []
        for k in range(n + 1):
            t = k / n
            z = z0 + largo * t
            w = ancho / 2
            tp = max(0.0, (t - (1 - punta)) / punta)
            cierre = max(0.015, (1 - tp ** 1.7)) if t < 1 else 0.015
            ff, fd = forma(t) if forma else (1.0, 1.0)
            wf, wd = w * ff * cierre, w * fd * cierre
            g = grosor / 2 * (1 - .45 * t) * (1 - .5 * tp)
            wf *= 1 - muescas.get((k, 1), 0)
            wd *= 1 - muescas.get((k, -1), 0)
            enc = arma.suave(canal[0] - .03, canal[0] + .03, t) * (1 - arma.suave(canal[1] - .06, canal[1], t))
            fondo = g * (1 - prof_canal * float(enc))
            dy = curva(t) if curva else 0.0
            lado = [(-wd, 0), (-wd * .66, g * .62), (-w * .32 * cierre, g), (-w * .2 * cierre, fondo),
                    (w * .2 * cierre, fondo), (w * .32 * cierre, g), (wf * .66, g * .62), (wf, 0)]
            aro = [V(x, y + dy, z) for y, x in lado] + [V(-x, y + dy, z) for y, x in lado[-2:0:-1]]
            aros.append(aro[::-1])
        self.anillos(aros, kind, liso=False)


# ================================================================ pintura
def metal(base, claro, oscuro, filo, rugo=.38, oxido=0.0, martillo=0.3, damasco=0.0, met=1.0):
    def f(c):
        P = c["P"]
        macro = arma.fbm(P, 0.05, 3, 41)
        col = arma.mix(lin(base), lin(claro), arma.suave(.52, .8, macro))
        col = arma.mix(col, lin(oscuro), arma.suave(.48, .2, macro))
        rug = rugo + .16 * (arma.fbm(P, .012, 2, 43) - .5)
        abol, cid = arma.celdas(P, 0.012, 12)
        h = martillo * 0.0004 * np.minimum(abol * 1.4, 1)
        col = col * (1 - martillo * .12 + martillo * .24 * cid)[:, None]
        if damasco:
            q = P + (arma.fbm(P, .025, 2, 44)[:, None] - .5) * .03
            onda = np.sin(q[:, 2] * 340 + q[:, 1] * 190)
            col = col * (1 + damasco * .22 * arma.suave(.2, .9, onda))[:, None]
        # rayones a lo largo del arma
        ray = arma.suave(.80, .94, arma.ruido(P, (0.0012, 0.0012, 0.022), 51)) * arma.suave(.45, .62, arma.ruido(P, .02, 52))
        col = arma.mix(col, lin(filo), ray * .4)
        h = h - ray * 0.00012
        ch = arma.fbm(P, 0.007, 3, 55)
        canto = arma.suave(.0046, .0008, c["borde"] + (ch - .5) * .006)
        col = arma.mix(col, lin(filo) * (0.82 + .36 * ch)[:, None], canto)
        rug = rug - canto * .14
        m = np.full(len(P), met, np.float32)
        mugre = np.clip(arma.suave(.008, .001, c["hueco"]) + arma.suave(.9, .45, c["ao"]), 0, 1) \
            * arma.suave(.25, .65, arma.fbm(P, .016, 2, 57))
        col = arma.mix(col, lin("241a14"), mugre * .7)
        rug = rug + mugre * .3
        if oxido:
            ox = arma.fbm(P, 0.028, 4, 61) + (1 - c["ao"]) * .25
            mo = arma.suave(.66 - oxido * .2, .72 - oxido * .2, ox) * (1 - canto * .75)
            grano = arma.fbm(P, .003, 2, 62)
            col = arma.mix(col, arma.mix(lin("3d2116"), lin("8a4a24"), arma.suave(.35, .7, grano)), mo)
            rug = rug + mo * (.85 - rug)
            m = m * (1 - .75 * mo)
            h = h + mo * (grano - .7) * 0.0007
        col *= (0.55 + 0.45 * c["ao"])[:, None]
        return dict(c=col, r=np.clip(rug, .2, .9), m=m, h=h)
    return f


def cuero(tono, filo="9a7650"):
    def f(c):
        P = c["P"]
        macro = arma.fbm(P, 0.025, 3, 31)
        g, _ = arma.celdas(P, 0.0022, 8)
        col = arma.mix(lin(tono) * .7, lin(tono) * 1.4, arma.suave(.3, .72, macro))
        col = col * (0.82 + .18 * np.minimum(g * 3, 1))[:, None]
        uso = arma.suave(.55, .8, arma.fbm(P, .012, 2, 33)) * arma.suave(.8, 1.0, c["ao"])
        col = arma.mix(col, lin(filo), uso * .5)
        col *= (0.30 + 0.70 * c["ao"] ** 1.6)[:, None]
        return dict(c=col, r=0.6 - .15 * uso, m=0.0, h=0.0002 * np.minimum(g * 2.5, 1))
    return f


def madera(tono, veta, clara, rugo=.62):
    def f(c):
        P = c["P"]
        q = P + (arma.fbm(P, .09, 2, 15)[:, None] - .5) * .02
        g1 = arma.ruido(q, (0.0035, 0.0035, 0.07), 16)
        g2 = arma.ruido(q, (0.0014, 0.0014, 0.02), 17)
        macro = arma.fbm(P, .06, 3, 18)
        col = arma.mix(lin(tono) * .8, lin(tono) * 1.25, arma.suave(.3, .7, macro))
        col = arma.mix(col, lin(veta), arma.suave(.55, .75, g1) * .8)
        col = arma.mix(col, lin(veta), arma.suave(.66, .8, g2) * .5)
        ch = arma.fbm(P, .009, 2, 19)
        canto = arma.suave(.005, .001, c["borde"] + (ch - .5) * .005)
        col = arma.mix(col, lin(clara), canto * .8)
        h = -0.0006 * arma.suave(.55, .75, g1) - 0.0002 * g2
        col *= (0.35 + 0.65 * c["ao"] ** 1.3)[:, None]
        return dict(c=col, r=rugo, m=0.0, h=h)
    return f


def piedra(base, claro, filo, rugo=.35, met=0.1, grieta=None):
    def f(c):
        P = c["P"]
        macro = arma.fbm(P, .035, 4, 81)
        col = arma.mix(lin(base), lin(claro), arma.suave(.45, .75, macro))
        fac, _ = arma.celdas(P + (arma.fbm(P, .02, 2, 82)[:, None] - .5) * .02, .03, 83)
        veta = arma.suave(.07, .0, fac)
        col = arma.mix(col, lin(grieta or filo), veta * .55)
        canto = arma.suave(.004, .0008, c["borde"] + (arma.fbm(P, .007, 2, 84) - .5) * .005)
        col = arma.mix(col, lin(filo), canto * .9)
        col *= (0.45 + 0.55 * c["ao"])[:, None]
        return dict(c=col, r=rugo + .2 * (1 - macro), m=met, h=-0.0005 * veta + 0.0004 * macro)
    return f


def mate(tono, claro, rugo=.85, grano=.004):
    """Hueso, pergamino, cuerda, tela, plumas."""
    def f(c):
        P = c["P"]
        macro = arma.fbm(P, .03, 3, 91)
        col = arma.mix(lin(tono), lin(claro), arma.suave(.35, .75, macro))
        g = arma.fbm(P, grano, 2, 92)
        col = col * (0.85 + .3 * g)[:, None]
        col = arma.mix(col, lin("2a1d12"), arma.suave(.85, .35, c["ao"]) * .7)
        col = arma.mix(col, lin(claro) * 1.12, arma.suave(.003, .0005, c["borde"]) * .5)
        return dict(c=col, r=rugo, m=0.0, h=0.00025 * g)
    return f


def hoja_escrita(c):
    P = c["P"]
    o = mate("b7a57f", "d8c9a2")(c)
    fila = (P[:, 1] / .0085) % 1.0
    palabra = arma.ruido(np.stack([P[:, 0] / .006, np.floor(P[:, 1] / .0085), P[:, 2] * 0], 1), 1.0, 93)
    trazo = arma.ruido(P, .0016, 94)
    tinta = (np.abs(fila - .5) < .2) * (palabra > .38) * (trazo > .42) * (np.abs(P[:, 0]) > .012)
    o["c"] = arma.mix(o["c"], lin("3a2416"), tinta * .85)
    return o


def brillo(el, nucleo=False):
    base = lin(ELEMENTOS[el])

    def f(c):
        P = c["P"]
        n = arma.fbm(P, .018 if nucleo else .006, 3, 95)
        cal = arma.suave(.42, .72, n)
        col = arma.mix(base * .55, base, arma.suave(.25, .55, n))
        col = arma.mix(col, np.clip(base * .4 + .75, 0, 1), cal * .7)
        if nucleo:
            col = arma.mix(col, np.ones(3, np.float32), arma.suave(.003, .0005, c["borde"]) * .6)
        return dict(c=col, r=0.15, m=0.0, e=col * (0.75 if nucleo else 1.0))
    return f


PINTORES = {
    "oxido": metal("4d4a46", "66605a", "2c2724", "9a958c", .55, oxido=.75, martillo=.7),
    "hierro": metal("5f656f", "7e8591", "3b3f47", "c2c7d0", .42, martillo=.6),
    "acero": metal("8a929e", "aab2bd", "5c636d", "e6ebf2", .28, martillo=.15, damasco=.6),
    "acero_runico": metal("4a5670", "68779a", "2a3146", "b8c8ee", .3, damasco=.5),
    "ceniza_metal": metal("46403e", "625753", "221d1d", "d8a87c", .42, martillo=.9),
    "hierro_negro": metal("2e2f36", "474955", "17171c", "8d90a0", .42, martillo=.6),
    "bronce": metal("8a6635", "ad8648", "4e381d", "efcd86", .36, martillo=.4),
    "oro": metal("b08a36", "d5b055", "6e5220", "ffe9a0", .28, martillo=.25),
    "plata": metal("8e98a8", "b9c4d4", "59626f", "eef6ff", .24, martillo=.2),
    "cuero": cuero("4a2c1c"), "cuero_rojo": cuero("5a1f1c", "a8684a"), "cuero_negro": cuero("221b20", "6a5a5e"),
    "cuero_azul": cuero("1e2c42", "62789a"), "cuero_verde": cuero("2a3622", "7a8a5a"),
    "roble": madera("6e4c2c", "3a2414", "b08a5c"), "tejo": madera("8a4a26", "4a200e", "dc9a5c", .45),
    "madera": madera("5c432c", "2c1d10", "9c7c54", .72), "madera_gris": madera("57504a", "2a2523", "a29788", .75),
    "quemada": madera("2a211e", "0d0a09", "7a6a60", .8), "helada": madera("5a6a7c", "2c3848", "c0d4e6", .5),
    "obsidiana": piedra("17131f", "2c2340", "9a7ad0", .2, .2, grieta="4a2a7a"),
    "hielo": piedra("5a8aa8", "9cd0e4", "e8fbff", .12, 0.0),
    "roca": piedra("3a3836", "565350", "a8a298", .75, 0.0),
    "hueso": mate("9c8a68", "cfc0a0", .6), "cuerda": mate("8a7a5a", "b8a882", .8, .0015),
    "tela": mate("3a1f30", "5a3048", .95), "pluma": mate("6a2a24", "b86a4a", .8, .002),
    "pluma_clara": mate("8a857a", "d8d2c0", .8, .002), "pergamino": hoja_escrita,
}
for _el in ELEMENTOS:
    PINTORES[f"runa_{_el}"] = brillo(_el)
    PINTORES[f"cristal_{_el}"] = brillo(_el, True)


# ================================================================ espadas
def empunadura(m, cuero_k, metal_k, pomo="disco", z0=-0.092, z1=0.066, r=0.0158):
    m.mango(z0, z1, r, cuero_k, vueltas=10, x_aplana=.86)
    for z in (z0, z1):
        m.torno([(r + .0015, z - .006), (r + .0042, z - .002), (r + .0042, z + .002), (r + .0015, z + .006)],
                metal_k, seg=12)
    zp = z0 - .006
    if pomo == "disco":
        m.torno([(.008, zp - .046), (.014, zp - .040), (.0115, zp - .034)], metal_k, seg=10)
        m.torno([(.010, -.017), (.027, -.012), (.031, 0), (.027, .012), (.010, .017)], metal_k, seg=16,
                centro=(0, 0, zp - .018), eje=(1, 0, 0), liso=False)
    elif pomo == "facetado":
        m.torno([(.006, zp - .052), (.022, zp - .038), (.028, zp - .024), (.019, zp - .008), (.012, zp)],
                metal_k, seg=8, liso=False)


def espada_oxidada(m):
    empunadura(m, "cuero", "oxido", "facetado")
    m.extrusion([(-.085, .082), (-.082, .096), (-.02, .094), (0, .10), (.03, .093), (.095, .100), (.10, .086),
                 (.03, .074), (0, .070), (-.03, .074)], .022, "oxido", .004)
    m.hoja(.094, .80, .056, .0105, "oxido", punta=.11, mellas=11, n=40,
           forma=lambda t: (1 - .10 * math.sin(t * 9) ** 2 * .5, 1 - .07 * abs(math.sin(t * 14))))
    for z, a in ((-.02, .2), (.02, -.25)):
        m.aro((0, 0, z), .0175, .0022, "cuerda", eje=(a, .1, 1), seg=14, lados=4)
    return dict(punta=(0, 0, .80), base_hoja=(0, 0, .10))


def espada_hierro(m):
    empunadura(m, "cuero", "hierro", "disco")
    # guarda recta con quillones que se ensanchan
    m.extrusion([(-.118, .074), (-.128, .089), (-.116, .104), (-.104, .094), (-.035, .092), (-.014, .106),
                 (.014, .106), (.035, .092), (.104, .094), (.116, .104), (.128, .089), (.118, .074),
                 (.035, .074), (0, .062), (-.035, .074)], .024, "hierro", .005)
    m.extrusion([(-.022, .078), (0, .068), (.022, .078), (.016, .100), (0, .112), (-.016, .100)], .032, "bronce", .004)
    m.hoja(.096, .885, .062, .0118, "acero", punta=.14, mellas=3, forma=lambda t: (1 - .10 * t, 1 - .10 * t))
    return dict(punta=(0, 0, .885), base_hoja=(0, 0, .10))


def espada_acero(m):
    empunadura(m, "cuero_azul", "plata", "facetado")
    for s in (-1, 1):
        m.tubo([(0, 0, .085), (0, s * .045, .083), (0, s * .092, .098), (0, s * .122, .130)],
               [.014, .0105, .0085, .0055], "plata", seg=8, aplana=1.2)
        m.torno([(.003, -.012), (.0095, 0), (.003, .012)], "bronce", seg=8, centro=(0, s * .124, .136),
                eje=(0, s * .7, 1), liso=False)
    m.extrusion([(-.03, .072), (0, .060), (.03, .072), (.024, .112), (0, .136), (-.024, .112)], .028, "plata", .004)
    m.cristal((.0142, 0, .075), (1, 0, 0), .009, .010, "cristal_hielo", punta=.6)
    m.cristal((-.0142, 0, .075), (-1, 0, 0), .009, .010, "cristal_hielo", punta=.6)
    m.hoja(.11, .94, .058, .0112, "acero", punta=.20, canal=(.04, .72), forma=lambda t: (1 - .2 * t, 1 - .2 * t))
    return dict(punta=(0, 0, .94), base_hoja=(0, 0, .115))


def espada_runica(m):
    empunadura(m, "cuero_azul", "hierro_negro", "facetado")
    for s in (-1, 1):
        m.extrusion([(s * .012, .066), (s * .07, .070), (s * .118, .048), (s * .146, .014), (s * .136, .070),
                     (s * .088, .104), (s * .012, .108)][::s], .020, "hierro_negro", .004)
        m.glifos((.0102, s * .045, .088), (0, s, -.12), (0, 0, 1), (1, 0, 0), 3, .012, "runa_arcano", semilla=s)
    m.extrusion([(-.028, .066), (0, .048), (.028, .066), (.028, .108), (0, .134), (-.028, .108)], .030,
                "hierro_negro", .004)
    for s in (-1, 1):
        m.cristal((s * .013, 0, .088), (s, 0, 0), .012, .013, "cristal_arcano", punta=.55)
    m.hoja(.11, .93, .068, .0128, "acero_runico", punta=.16, canal=(.02, .78), prof_canal=.6,
           forma=lambda t: (1 - .08 * t + .10 * math.sin(math.pi * min(1, t * 1.25)) ** 6,) * 2)
    for s in (-1, 1):
        m.glifos((s * .0024, 0, .17), (0, 0, 1), (0, 1, 0), (s, 0, 0), 11, .019, "runa_arcano", grosor=.0009,
                 sep=2.55, semilla=3)
    return dict(punta=(0, 0, .93), base_hoja=(0, 0, .12))


def espada_ceniza(m):
    empunadura(m, "cuero_rojo", "ceniza_metal", "facetado", z0=-.105)
    m.cristal((0, 0, -.150), (0, 0, -1), .030, .013, "cristal_fuego")
    for s in (-1, 1):
        # guarda de brasas: llamas de metal hacia la hoja
        m.tubo([(0, 0, .082), (0, s * .05, .070), (0, s * .105, .092), (0, s * .120, .145), (0, s * .100, .185)],
               [.018, .015, .012, .008, .0015], "ceniza_metal", seg=8, aplana=.8)
        m.tubo([(0, s * .05, .075), (0, s * .072, .11), (0, s * .060, .155)], [.010, .006, .001], "ceniza_metal",
               seg=6)
    m.extrusion([(-.035, .066), (0, .045), (.035, .066), (.040, .10), (.014, .125), (0, .165), (-.014, .125),
                 (-.040, .10)], .032, "bronce", .005)
    for s in (-1, 1):
        m.cristal((s * .014, 0, .090), (s, 0, 0), .014, .016, "cristal_fuego", punta=.55, giro=.5)
    onda = lambda t: (1 + .16 * math.sin(t * 25) * (1 - t) + .18 * math.sin(math.pi * t) ** 3,
                      1 + .16 * math.sin(t * 25 + 2.6) * (1 - t) + .18 * math.sin(math.pi * t) ** 3)
    m.hoja(.11, .98, .066, .0135, "ceniza_metal", punta=.20, forma=onda, canal=(.03, .74), mellas=4, n=54)
    for s in (-1, 1):  # grieta incandescente en el vaceo
        pts = [V(s * .0036 * (1 - .45 * t), .006 * math.sin(t * 31 + s) * (1 - t) + .002 * math.sin(t * 83),
                 .14 + .60 * t) for t in np.linspace(0, 1, 30)]
        m.tubo(pts, [.0022 * (1 - .75 * i / 29) for i in range(30)], "runa_fuego", seg=4)
        for i in (5, 11, 18):
            m.tubo([pts[i], pts[i] + V(0, .011 * (1 if i % 2 else -1), .022)], [.0012, .0003], "runa_fuego", seg=4)
    for i, (y, z, l) in enumerate(((.070, .40, .050), (-.075, .52, .042), (.060, .70, .032), (-.055, .80, .026))):
        m.parte(f"flota_brasa{i}", (0, y, z))
        m.cristal((0, y, z - l / 2), (0, y * .6, 1), l, l * .18, "cristal_fuego", lados=5, cola=.35, punta=.5)
    m.parte()
    return dict(punta=(0, 0, .98), base_hoja=(0, 0, .12))


def espada_abismo(m):
    empunadura(m, "cuero_negro", "hierro_negro", None, z0=-.10)
    m.cristal((0, 0, -.105), (0, 0, -1), .070, .022, "cristal_oscuridad", punta=.55)
    for s in (-1, 1):
        m.tubo([(0, s * .006, -.098), (0, s * .032, -.125), (0, s * .020, -.162)], [.009, .007, .001],
               "hierro_negro", seg=6)
        # guarda: garras de obsidiana
        m.tubo([(0, 0, .085), (0, s * .060, .100), (0, s * .120, .085), (0, s * .165, .035)],
               [.020, .016, .010, .001], "obsidiana", seg=7, aplana=.75, liso=False)
        m.tubo([(0, s * .045, .095), (0, s * .085, .145), (0, s * .080, .215)], [.012, .008, .001], "obsidiana",
               seg=6, liso=False)
    m.extrusion([(-.042, .062), (0, .040), (.042, .062), (.050, .105), (.016, .150), (0, .128), (-.016, .150),
                 (-.050, .105)], .034, "hierro_negro", .005)
    for s in (-1, 1):
        m.cristal((s * .015, 0, .094), (s, 0, 0), .018, .019, "cristal_oscuridad", punta=.6)
    filo = lambda t: (1.0 + .30 * math.sin(math.pi * t) ** 2 - .34 * (((t * 5) % 1) ** 3) * (t < .72),
                      1.0 + .10 * math.sin(math.pi * t) - .30 * math.exp(-((t - .28) / .09) ** 2))
    m.hoja(.115, 1.05, .082, .0150, "obsidiana", punta=.24, forma=filo, canal=(.02, .80), prof_canal=.7, n=56)
    for s in (-1, 1):
        m.tubo([V(s * .0036, .003 * math.sin(t * 19), .14 + .68 * t) for t in np.linspace(0, 1, 26)],
               [.0030 * (1 - .8 * i / 25) for i in range(26)], "runa_oscuridad", seg=4)
        m.glifos((s * .0062, .019, .19), (0, -.012, 1), (0, 1, 0), (s, 0, 0), 9, .016, "runa_oscuridad",
                 sep=3.1, semilla=5)
    m.parte("gira_anillo", (0, 0, .20))
    m.aro((0, 0, .20), .070, .0042, "hierro_negro", eje=(0, 0, 1), seg=30)
    for i in range(3):
        a = i * math.tau / 3
        m.cristal((.070 * math.cos(a), .070 * math.sin(a), .178), (0, 0, 1), .044, .008, "cristal_oscuridad",
                  cola=.4, punta=.5)
    for i, (y, z, l) in enumerate(((.110, .46, .085), (-.105, .60, .070), (.090, .78, .055), (-.080, .90, .045))):
        m.parte(f"flota_esquirla{i}", (0, y, z))
        m.cristal((0, y, z - l / 2), (0, y * .5, 1), l, l * .16, "obsidiana", lados=4, cola=.4, punta=.5)
        m.cristal((0, y - .014 * math.copysign(1, y), z - l * .2), (0, 0, 1), l * .45, l * .07,
                  "cristal_oscuridad", lados=4, cola=.4, punta=.5)
    m.parte()
    return dict(punta=(0, 0, 1.05), base_hoja=(0, 0, .125))


# ================================================================ bastones y varitas
def astil(m, kind, z0=-.66, z1=.56, r=.019, nudos=1.0, seg=10, n=30, curva=1.0):
    """Palo orgánico que pasa exacto por el agarre."""
    rng = m.rng
    f1, f2 = rng.random() * 6, rng.random() * 6
    pts, rad = [], []
    for i in range(n + 1):
        z = z0 + (z1 - z0) * i / n
        k = min(1.0, abs(z) / .16) * curva
        pts.append((k * .012 * math.sin(z * 7 + f1), k * .012 * math.sin(z * 9 + f2), z))
        nudo = sum(math.exp(-((z - c) / .022) ** 2) for c in (-.42, -.19, .27, .44))
        rad.append(r * (1 + .28 * nudo * nudos + .06 * math.sin(z * 53)) * (1 - .12 * (z - z0) / (z1 - z0)))
    m.tubo(pts, rad, kind, seg=seg)
    return pts


def raices(m, kind, z0, alto, r_ini, r_max, n=4, giro=1.6, grosor=.011, fase=0.0, cierre=.45):
    """Raíces que suben en espiral y abrazan lo que haya en la punta."""
    for i in range(n):
        a0 = fase + i * math.tau / n
        pts, rad = [], []
        for k in range(15):
            t = k / 14
            a = a0 + giro * t
            rr = r_ini + (r_max - r_ini) * math.sin(math.pi * min(1, t * (1 - cierre * .5))) \
                - (r_max - r_ini) * cierre * max(0, t - .65) * 1.6
            rr *= 1 + .10 * math.sin(t * 13 + i * 2)
            pts.append((rr * math.cos(a), rr * math.sin(a), z0 + alto * t * (1 + .06 * math.sin(i * 4))))
            rad.append(grosor * (1 - t) ** .7 + .0016)
        m.tubo(pts, rad, kind, seg=7)


def regaton(m, kind, z=-.66):
    m.torno([(.004, z - .075), (.016, z - .045), (.024, z - .01), (.022, z + .03)], kind, seg=8, liso=False)


def virolas(m, kind, alturas, r=.022):
    for z in alturas:
        m.torno([(r - .003, z - .014), (r + .003, z - .009), (r + .001, z), (r + .003, z + .009), (r - .003, z + .014)],
                kind, seg=12)


def baston_aprendiz(m):
    astil(m, "roble")
    m.mango(-.095, .095, .0215, "cuero", vueltas=9)
    virolas(m, "hierro", (-.11, .11, .50), .023)
    regaton(m, "hierro")
    raices(m, "roble", .52, .235, .014, .056, n=3, giro=2.2, grosor=.0135, cierre=.7)
    m.cristal((0, 0, .600), (.08, .05, 1), .150, .032, "cristal_arcano", cola=.24, punta=.36)
    for i, a in enumerate((.6, 3.4)):
        m.tubo([(.018 * math.cos(a), .018 * math.sin(a), .48), (.030 * math.cos(a), .030 * math.sin(a), .43),
                (.028 * math.cos(a), .028 * math.sin(a), .37)], [.0018, .0016, .0012], "cuerda", seg=5)
        m.cristal((.028 * math.cos(a), .028 * math.sin(a), .372), (0, 0, -1), .034 - i * .006, .008, "hueso", lados=5)
    return dict(punta=(0, 0, .76), base_hoja=(0, 0, .55), boca=(0, 0, .70))


def baston_glacial(m):
    astil(m, "helada", nudos=.6)
    m.mango(-.095, .095, .0215, "cuero_azul", vueltas=9)
    virolas(m, "plata", (-.11, .11, .46, .535), .023)
    regaton(m, "plata")
    m.torno([(.021, .53), (.034, .55), (.030, .575), (.016, .59)], "plata", seg=8, liso=False)
    for s in (-1, 1):  # media luna de plata
        m.tubo([(0, s * .02, .565), (0, s * .082, .60), (0, s * .105, .675), (0, s * .082, .755), (0, s * .048, .80)],
               [.014, .011, .009, .006, .001], "plata", seg=8, aplana=.7)
        m.tubo([(0, s * .08, .60), (0, s * .125, .615), (0, s * .145, .660)], [.007, .005, .0008], "plata", seg=6)
    m.cristal((0, 0, .575), (0, 0, 1), .275, .036, "cristal_hielo", cola=.18, punta=.34)
    for a, inc, l in ((.3, .55, .11), (2.4, .75, .09), (4.3, .45, .13), (5.4, .9, .07), (1.4, .4, .08)):
        m.cristal((.012 * math.cos(a), .012 * math.sin(a), .578),
                  (math.cos(a) * inc, math.sin(a) * inc, 1), l, l * .16, "hielo", lados=5)
    for i, z in enumerate((.50, .42)):
        m.cristal((.02, -.012 * i, z), (.15, 0, -1), .055, .0065, "hielo", lados=5, punta=.7)
    m.glifos((0, .0232, .20), (0, 0, 1), (1, 0, 0), (0, 1, 0), 6, .014, "runa_hielo", sep=2.0)
    return dict(punta=(0, 0, .85), base_hoja=(0, 0, .55), boca=(0, 0, .78))


def baston_ceniza(m):
    astil(m, "quemada", nudos=1.6, r=.020)
    m.mango(-.095, .095, .0222, "cuero_rojo", vueltas=9)
    virolas(m, "ceniza_metal", (-.11, .11, .47), .024)
    regaton(m, "ceniza_metal")
    raices(m, "quemada", .50, .31, .016, .078, n=5, giro=1.2, grosor=.014, cierre=.55)
    # brasero: brasa central y esquirlas de carbón
    m.cristal((0, 0, .60), (0, 0, 1), .125, .048, "cristal_fuego", cola=.4, punta=.45)
    for a, l in ((0, .085), (2.1, .065), (4.2, .10)):
        m.cristal((.018 * math.cos(a), .018 * math.sin(a), .64),
                  (math.cos(a) * .35, math.sin(a) * .35, 1), l, .017, "cristal_fuego", lados=5)
    for i in range(5):
        a = i * 1.26
        m.cristal((.040 * math.cos(a), .040 * math.sin(a), .575), (math.cos(a) * .6, math.sin(a) * .6, 1),
                  .05, .014, "roca", lados=5, punta=.45)
    for i, a in enumerate((.4, 2.5, 4.6)):
        pts = [(.0215 * math.cos(a + t * 3), .0215 * math.sin(a + t * 3), .17 + .28 * t) for t in np.linspace(0, 1, 14)]
        m.tubo(pts, [.0006 + .0016 * math.sin(math.pi * k / 13) for k in range(14)], "runa_fuego", seg=4)
    for s in (-1, 1):
        m.tubo([(0, s * .02, .47), (0, s * .07, .48), (0, s * .10, .55), (0, s * .092, .63)],
               [.010, .008, .006, .001], "ceniza_metal", seg=6)
    return dict(punta=(0, 0, .82), base_hoja=(0, 0, .55), boca=(0, 0, .70))


def baston_vacio(m):
    astil(m, "obsidiana", curva=.5, nudos=.3, seg=7, r=.0185)
    m.mango(-.095, .095, .0212, "cuero_negro", vueltas=10)
    virolas(m, "oro", (-.11, .11, .30, .50), .0225)
    regaton(m, "oro")
    m.torno([(.020, .50), (.038, .53), (.026, .565), (.010, .58)], "oro", seg=8, liso=False)
    for i in range(3):  # tres colmillos de oro que no llegan a tocar el núcleo
        a = i * math.tau / 3 + .5
        d = V(math.cos(a), math.sin(a), 0)
        m.tubo([d * .024 + V(0, 0, .54), d * .085 + V(0, 0, .59), d * .112 + V(0, 0, .68), d * .085 + V(0, 0, .78),
                d * .040 + V(0, 0, .83)], [.014, .011, .009, .006, .0008], "hierro_negro", seg=7, aplana=.7)
        m.tubo([d * .088 + V(0, 0, .60), d * .125 + V(0, 0, .625), d * .140 + V(0, 0, .675)], [.006, .004, .0006],
               "oro", seg=5)
    m.parte("flota_nucleo", (0, 0, .69))
    m.torno([(.004, -.050), (.030, -.038), (.048, -.012), (.048, .012), (.030, .038), (.004, .050)],
            "cristal_gravedad", seg=10, centro=(0, 0, .69), liso=False)
    for nombre, r, eje, c in (("gira_anillo_a", .074, (.35, .2, 1), "oro"), ("gira_anillo_b", .090, (1, -.3, .25), "hierro_negro")):
        m.parte(nombre, (0, 0, .69))
        m.aro((0, 0, .69), r, .0034, c, eje=eje, seg=32, lados=5)
        e = nz(eje)
        x = nz(np.cross(e, (0, 1, 0)))
        for s in (-1, 1):
            m.cristal(V(0, 0, .69) + x * s * r, e, .022, .007, "cristal_gravedad", lados=4, cola=.45, punta=.5)
    for i, (x, y, z, l) in enumerate(((.13, .02, .80, .04), (-.11, -.05, .73, .032), (-.05, .12, .62, .026),
                                      (.04, -.11, .86, .036))):
        m.parte(f"flota_roca{i}", (x, y, z))
        m.cristal((x, y, z - l / 2), (.3, .2, 1), l, l * .34, "obsidiana", lados=5, cola=.35, punta=.45)
    m.parte()
    m.glifos((0, .0215, .135), (0, 0, 1), (1, 0, 0), (0, 1, 0), 5, .012, "runa_gravedad", sep=2.3)
    m.glifos((0, -.0215, -.45), (0, 0, 1), (1, 0, 0), (0, -1, 0), 8, .012, "runa_gravedad", sep=2.3, semilla=2)
    return dict(punta=(0, 0, .84), base_hoja=(0, 0, .55), boca=(0, 0, .69))


def varita_roble(m):
    m.torno([(.004, -.098), (.0145, -.088), (.0165, -.072), (.011, -.062)], "roble", seg=10)
    m.mango(-.060, .058, .0105, "cuero_verde", vueltas=9, prof=.0009, seg=10, anillos=28)
    virolas(m, "bronce", (-.063, .063), .0115)
    pts = [(.0035 * math.sin(z * 38), .0035 * math.sin(z * 27 + 1), z) for z in np.linspace(.07, .315, 26)]
    m.tubo(pts, [.0092 - .0062 * i / 25 + .0016 * math.exp(-((i - 9) / 1.6) ** 2) for i in range(26)], "roble", seg=8)
    m.tubo([pts[8], (pts[8][0] + .012, pts[8][1] + .006, pts[8][2] + .020)], [.0045, .0008], "roble", seg=6)
    pts2 = [(.0095 * math.cos(t * 16) * (1 - t * .6), .0095 * math.sin(t * 16) * (1 - t * .6), .07 + .15 * t)
            for t in np.linspace(0, 1, 40)]
    m.tubo(pts2, [.0020 * (1 - .7 * i / 39) for i in range(40)], "cuerda", seg=4)
    m.cristal((pts[-1][0], pts[-1][1], .310), (0, 0, 1), .030, .0068, "cristal_arcano")
    return dict(punta=(0, 0, .34), base_hoja=(0, 0, .08), boca=(0, 0, .345))


def varita_cristal(m):
    m.cristal((0, 0, -.092), (0, 0, -1), .032, .011, "cristal_arcano", punta=.5)
    m.torno([(.010, -.096), (.0145, -.086), (.010, -.074)], "plata", seg=8, liso=False)
    m.mango(-.072, .060, .0102, "cuero_azul", vueltas=10, prof=.0008, seg=10, anillos=28)
    m.torno([(.010, .060), (.0165, .070), (.012, .083), (.0085, .10)], "plata", seg=8, liso=False)
    for i in range(3):
        a = i * math.tau / 3
        pts = [(.0100 * math.cos(a + t * 3.6), .0100 * math.sin(a + t * 3.6), .085 + .165 * t) for t in np.linspace(0, 1, 20)]
        m.tubo(pts, [.0030 - .0016 * k / 19 for k in range(20)], "plata", seg=5)
    m.torno([(.006, .09), (.0046, .25)], "cristal_arcano", seg=6, liso=False)
    m.torno([(.006, .245), (.0135, .258), (.008, .268)], "plata", seg=8, liso=False)
    m.cristal((0, 0, .262), (0, 0, 1), .082, .0145, "cristal_arcano", punta=.36)
    for i in range(4):
        a = i * math.tau / 4 + .4
        m.cristal((.007 * math.cos(a), .007 * math.sin(a), .263), (math.cos(a) * .6, math.sin(a) * .6, 1), .034, .0052,
                  "cristal_arcano", lados=5)
    return dict(punta=(0, 0, .344), base_hoja=(0, 0, .10), boca=(0, 0, .35))


def varita_tormenta(m):
    m.torno([(.003, -.105), (.012, -.090), (.0165, -.076), (.010, -.064)], "hierro_negro", seg=8, liso=False)
    m.mango(-.062, .058, .0105, "cuero_negro", vueltas=10, prof=.0009, seg=10, anillos=28)
    virolas(m, "bronce", (-.065, .064), .0118)
    zig = [(0, 0, .07), (.0, .010, .115), (0, -.009, .160), (0, .008, .205), (0, -.004, .245), (0, 0, .268)]
    m.tubo(zig, [.0092, .0085, .0074, .0064, .0056, .0052], "hierro_negro", seg=6, liso=False)
    for s in (-1, 1):
        m.tubo([(.0075 * s, p[1], p[2]) for p in zig], .0011, "runa_electricidad", seg=4)
    for i in (1, 2, 3):
        p = V(*zig[i])
        m.aro(p, .0095, .0022, "bronce", eje=(0, 0, 1), seg=12, lados=4)
    for s in (-1, 1):
        m.tubo([(0, 0, .268), (0, s * .024, .295), (0, s * .027, .330), (0, s * .012, .358)],
               [.0065, .0052, .0040, .0006], "bronce", seg=6)
    m.cristal((0, 0, .286), (0, 0, 1), .060, .0105, "cristal_electricidad", cola=.4, punta=.45)
    m.parte("gira_anillo", (0, 0, .315))
    m.aro((0, 0, .315), .036, .0022, "bronce", eje=(0, .15, 1), seg=24, lados=4)
    for s in (-1, 1):
        m.cristal((s * .036, 0, .305), (0, 0, 1), .022, .005, "cristal_electricidad", lados=4, cola=.45, punta=.5)
    m.parte()
    return dict(punta=(0, 0, .36), base_hoja=(0, 0, .09), boca=(0, 0, .365))


# ================================================================ arcos y flecha
def arco(m, madera_k, cuero_k, puntas_k, H=.62, fondo=.17, recurva=.06, grueso=1.0, cuerda_k="cuerda"):
    """Arco: dorso hacia +Y (al frente), cuerda del lado del jugador (-Y)."""
    def curva(t):  # t en [-1, 1] a lo largo del arco
        a = abs(t)
        return V(0, -fondo * a ** 2 + recurva * max(0, a - .72) ** 2 / .08, H * t * (1 - .04 * a ** 3))
    for s in (-1, 1):
        ts = np.linspace(0.11, 1.0, 26) * s
        pts = [curva(t) for t in ts]
        rad = [grueso * (.0205 - .0125 * abs(t)) * (1 + .22 * math.exp(-((abs(t) - .2) / .06) ** 2)) for t in ts]
        m.tubo(pts, rad, madera_k, seg=8, aplana=1.45, normal=lambda i: (1, 0, 0))
        punta = curva(s)
        d = nz(curva(s) - curva(.94 * s))
        m.tubo([punta - d * .03, punta, punta + d * .022, punta + d * .04], [.0095, .0108, .006, .001], puntas_k, seg=8)
        for t in (.30, .62, .86):
            m.aro(curva(s * t), grueso * (.0205 - .0125 * t) * 1.18, .0026, puntas_k,
                  eje=nz(curva(s * (t + .02)) - curva(s * (t - .02))), seg=12, lados=4)
    m.tubo([curva(t) for t in np.linspace(-.12, .12, 7)], .0195 * grueso, madera_k, seg=10, aplana=1.1)
    m.mango(-.062, .058, .0188 * grueso, cuero_k, vueltas=8, seg=12, anillos=26)
    m.extrusion([(-.006, .066), (.022, .076), (-.006, .088)], .050, puntas_k, .003)
    arriba, abajo = curva(1.0) + V(0, -.008, 0), curva(-1.0) + V(0, -.008, 0)
    m.parte("cuerda", (0, arriba[1], 0))
    m.tubo([abajo, (abajo + arriba) / 2 + V(0, -.001, 0), arriba], .0016, cuerda_k, seg=5)
    m.tubo([V(0, arriba[1], -.035), V(0, arriba[1] - .001, .035)], .0030, "cuero_rojo", seg=6)
    m.parte()
    return dict(cuerda_arriba=tuple(arriba), cuerda_abajo=tuple(abajo), punta=tuple(curva(1.0)),
                base_hoja=(0, 0, 0), boca=(0, .03, .05)), curva


def arco_caza(m):
    marcas, curva = arco(m, "madera", "cuero", "hueso")
    for t in (.42, -.46):
        for k in range(4):
            m.aro(curva(t + k * .012), .0165 - .008 * abs(t), .0016, "cuerda",
                  eje=nz(curva(t + .02) - curva(t - .02)), seg=10, lados=4)
    return marcas


def arco_tejo(m):
    marcas, curva = arco(m, "tejo", "cuero_verde", "bronce", H=.68, fondo=.19, recurva=.09, grueso=1.12)
    for s in (-1, 1):
        for k in range(5):  # hojas de bronce sobre el dorso
            t = s * (.20 + .11 * k)
            p, d = curva(t) + V(0, .019 - .009 * abs(t), 0), nz(curva(t + .03 * s) - curva(t))
            for lado in (-1, 1):
                m.tubo([p, p + d * .020 + V(lado * .012, .002, 0), p + d * .042 + V(lado * .006, -.001, 0)],
                       [.0012, .0046, .0004], "bronce", seg=6, aplana=.35, normal=lambda i: (0, 1, 0))
    return marcas


def arco_espectral(m):
    marcas, curva = arco(m, "madera_gris", "cuero_azul", "plata", H=.66, fondo=.16, recurva=.08,
                         cuerda_k="runa_hielo")
    for s in (-1, 1):
        for k, (t, l) in enumerate(((.24, .10), (.40, .13), (.57, .11), (.74, .08))):
            p = curva(s * t) + V(0, .012, 0)
            d = nz(V(0, .75, s * .75))
            m.cristal(p, d, l, l * .13, "cristal_hielo", lados=5, cola=.3, punta=.55)
            m.tubo([p - V(0, .006, .02 * s), p + d * l * .28], [.010, .006], "plata", seg=6)
        m.glifos(curva(s * .16) + V(.0165, 0, 0), (0, -.02, s), (0, 1, 0), (1, 0, 0), 5, .013, "runa_hielo", sep=3.4)
        for i, t in enumerate((.50, .88)):
            p = curva(s * t) + V(0, .085, 0)
            m.parte(f"flota_{'a' if s > 0 else 'b'}{i}", p)
            m.cristal(p - V(0, 0, .028), (0, .35 * s, 1), .056, .009, "cristal_hielo", lados=4, cola=.45, punta=.5)
    m.parte()
    return marcas


def flecha(m):
    m.torno([(.0046, -.35), (.0052, -.1), (.0050, .34)], "roble", seg=8)
    m.torno([(.0064, -.366), (.0070, -.352), (.0058, -.34)], "hueso", seg=8)
    m.torno([(.0062, .325), (.0068, .345), (.0054, .36)], "hierro", seg=8)
    for plano, M in ((0, None), (1, Matrix.Rotation(math.pi / 2, 4, "Z"))):
        m.extrusion([(0, .345), (.017, .340), (.012, .365), (0, .412), (-.012, .365), (-.017, .340)] if not plano else
                    [(0, .355), (.004, .36), (0, .385), (-.004, .36)], .0036, "acero", .0012, M=M)
    for i in range(3):
        a = i * math.tau / 3 + math.pi / 2
        M = Matrix.Rotation(a, 4, "Z")
        m.extrusion([(.004, -.325), (.022, -.305), (.024, -.22), (.016, -.245), (.014, -.225), (.004, -.20)], .0014,
                    "pluma" if i == 0 else "pluma_clara", 0, M=M)
    for z in (-.332, -.193):
        m.aro((0, 0, z), .0054, .0013, "cuerda", seg=10, lados=4)
    return dict(punta=(0, 0, .412), base_hoja=(0, 0, -.35))


# ================================================================ escudos
def escudo(m, R=.235, forma=None, tablas_k="madera", aro_k="hierro", umbo_k="hierro", comba=.028, grosor=.022,
           n_tablas=6, umbo_r=.062, remaches=14):
    """Cara hacia +Y; agarre vertical en el origen; centro del disco en (0, y0, 0.02)."""
    y0, cz = .052, .02
    contorno = forma or (lambda a: 1.0)

    def radio(a):
        return R * contorno(a)

    def yc(x, z):
        return y0 - comba * ((x * x + z * z) / R ** 2)
    ancho = 2 * R / n_tablas
    for i in range(n_tablas):
        x0, x1 = -R + i * ancho + .0016, -R + (i + 1) * ancho - .0016
        cols = 4
        caras = []
        for capa in (0, 1):
            filas = []
            for k in range(cols + 1):
                x = x0 + (x1 - x0) * k / cols
                xr = max(-R * .995, min(R * .995, x))
                h = [math.sqrt(max(0.0, radio(a) ** 2 - xr ** 2)) for a in (math.acos(max(-1, min(1, xr / R))),
                                                                            -math.acos(max(-1, min(1, xr / R))))]
                filas.append([V(x, yc(x, -h[1] + (h[0] + h[1]) * j / 8) - grosor * (1 - capa) + m.rng.uniform(-.001, .001),
                                cz - h[1] + (h[0] + h[1]) * j / 8) for j in range(9)])
            caras.append(filas)
        P = [p for f in caras for fila in f for p in fila]
        idx = lambda c, k, j: c * (cols + 1) * 9 + k * 9 + j
        F = []
        for k in range(cols):
            for j in range(8):
                F.append([idx(1, k, j), idx(1, k, j + 1), idx(1, k + 1, j + 1), idx(1, k + 1, j)])
                F.append([idx(0, k, j), idx(0, k + 1, j), idx(0, k + 1, j + 1), idx(0, k, j + 1)])
        for j in range(8):
            F.append([idx(0, 0, j), idx(0, 0, j + 1), idx(1, 0, j + 1), idx(1, 0, j)])
            F.append([idx(0, cols, j), idx(1, cols, j), idx(1, cols, j + 1), idx(0, cols, j + 1)])
        for k in range(cols):
            F.append([idx(0, k, 0), idx(1, k, 0), idx(1, k + 1, 0), idx(0, k + 1, 0)])
            F.append([idx(0, k, 8), idx(0, k + 1, 8), idx(1, k + 1, 8), idx(1, k, 8)])
        m.agregar(P, F, tablas_k, liso=False)
    n = 48
    borde = []
    for i in range(n):
        a = i / n * math.tau
        x, z = radio(a) * math.cos(a), radio(a) * math.sin(a)
        borde.append(V(x, yc(x, z) - grosor / 2, z + cz))
    m.tubo(borde, grosor * .72, aro_k, seg=8, cerrado=True, aplana=.75, normal=lambda i: (0, 1, 0), liso=False)
    for i in range(remaches):
        a = (i + .5) / remaches * math.tau
        x, z = (radio(a) - .026) * math.cos(a), (radio(a) - .026) * math.sin(a)
        m.domo((x, yc(x, z), z + cz), (0, 1, 0), .0085, .0065, aro_k, seg=7)
    if umbo_r:
        m.torno([(umbo_r * 1.34, 0), (umbo_r * 1.30, .007), (umbo_r, .010), (umbo_r * .9, .030), (umbo_r * .6, .048),
                 (umbo_r * .2, .058), (.002, .060)], umbo_k, seg=16, centro=(0, y0 - .004, cz), eje=(0, 1, 0))
        for i in range(8):
            a = i / 8 * math.tau
            m.domo((umbo_r * 1.16 * math.cos(a), y0 + .004, cz + umbo_r * 1.16 * math.sin(a)), (0, 1, 0), .0055, .0042,
                   aro_k, seg=6)
    # asa trasera
    m.torno([(.0158, -.07), (.017, -.03), (.0162, .03), (.0158, .07)], "cuero", seg=10)
    for z in (-.077, .077):
        m.tubo([(0, -.001, z), (0, .016, z * 1.15), (0, y0 - grosor - .004, z * 1.35)], [.011, .010, .012],
               aro_k, seg=8, aplana=1.3, normal=lambda i: (1, 0, 0))
    for z in (-.12, .14):
        m.extrusion([(-.15, z - .016), (.15, z - .016), (.15, z + .016), (-.15, z + .016)], .006, tablas_k, .002,
                    x=yc(0, z - cz) - grosor - .004, plano="xz")
    return dict(punta=(0, y0 + .06, cz), base_hoja=(0, y0, cz - R), boca=(0, y0 + .07, cz)), y0, cz, yc


def escudo_madera(m):
    marcas, y0, cz, yc = escudo(m, umbo_r=.052, remaches=10)
    for k, (x, z, a) in enumerate(((-.10, .09, .7), (.11, -.07, 1.9), (.06, .13, 1.2))):
        for j in range(3):  # tajos
            dx, dz = math.cos(a) * .045, math.sin(a) * .045
            ox = x + j * .011
            m.tubo([(ox - dx, yc(ox - dx, z - dz) - .0006, cz + z - dz), (ox, yc(ox, z) + .0004, cz + z),
                    (ox + dx, yc(ox + dx, z + dz) - .0006, cz + z + dz)], [.0004, .0018, .0004], "quemada", seg=4)
    return marcas


def escudo_hierro(m):
    marcas, y0, cz, yc = escudo(m, tablas_k="hierro", aro_k="hierro_negro", umbo_k="acero", n_tablas=3, comba=.04,
                                remaches=18, umbo_r=.066)
    for ang in (0, math.pi / 2):
        for s in (-1, 1):
            a = ang + (0 if s > 0 else math.pi)
            pts = [(r * math.cos(a), yc(r * math.cos(a), r * math.sin(a)) + .002, cz + r * math.sin(a))
                   for r in np.linspace(.082, .218, 6)]
            m.tubo(pts, [.020, .017, .014, .013, .015, .019], "hierro_negro", seg=8, aplana=.24,
                   normal=lambda i: (0, 1, 0), liso=False)
            for r in (.11, .19):
                m.domo((r * math.cos(a), yc(r, 0) + .006, cz + r * math.sin(a)), (0, 1, 0), .0065, .005, "bronce", seg=7)
    return marcas


def escudo_runico(m):
    forma = lambda a: 1.0 + .10 * max(0, math.sin(a)) ** 8 + .24 * max(0, -math.sin(a)) ** 5
    marcas, y0, cz, yc = escudo(m, forma=forma, tablas_k="madera_gris", aro_k="acero_runico", umbo_k="acero_runico",
                                n_tablas=6, umbo_r=.050, remaches=12)
    m.cristal((0, y0 + .052, cz), (0, 1, 0), .030, .022, "cristal_arcano", punta=.55, cola=.3)
    for r, g in ((.142, .0075), (.108, .0035)):
        pts = [(r * math.cos(a), yc(r, 0) + .0016, cz + r * math.sin(a)) for a in np.linspace(0, math.tau, 40)[:-1]]
        m.tubo(pts, g, "acero_runico", seg=6, cerrado=True, aplana=.35, normal=lambda i: (0, 1, 0), liso=False)
    for i in range(10):
        a = i / 10 * math.tau + math.tau / 20
        p = V(.172 * math.cos(a), yc(.172, 0) + .002, cz + .172 * math.sin(a))
        m.glifos(p, (-math.sin(a), 0, math.cos(a)), (math.cos(a), 0, math.sin(a)), (0, 1, 0), 1, .030,
                 "runa_arcano", grosor=.0018, semilla=i)
    return marcas


def escudo_custodio(m):
    forma = lambda a: 1.0 + .13 * abs(math.cos(a * 4)) ** 10
    marcas, y0, cz, yc = escudo(m, R=.222, forma=forma, tablas_k="ceniza_metal", aro_k="bronce", umbo_k="bronce",
                                n_tablas=5, comba=.038, umbo_r=.0, remaches=16)
    # rostro del custodio: máscara con ojos y boca de brasa
    m.torno([(.098, 0), (.094, .010), (.082, .016), (.05, .024), (.002, .028)], "bronce", seg=8,
            centro=(0, y0 - .004, cz), eje=(0, 1, 0), liso=False)
    m.extrusion([(-.062, cz + .030), (-.040, cz + .062), (0, cz + .040), (.040, cz + .062), (.062, cz + .030),
                 (.012, cz + .012), (0, cz - .040), (-.012, cz + .012)], .014, "ceniza_metal", .004,
                x=y0 + .026, plano="xz")
    for s in (-1, 1):
        m.cristal((s * .024, y0 + .030, cz + .018), (s * 1, .15, .45), .030, .0075, "cristal_fuego", lados=5,
                  cola=.4, punta=.5)
    m.tubo([(-.034, y0 + .024, cz - .044), (-.016, y0 + .030, cz - .058), (0, y0 + .031, cz - .047),
            (.016, y0 + .030, cz - .058), (.034, y0 + .024, cz - .044)], .0033, "runa_fuego", seg=5)
    for i in range(8):
        a = i / 8 * math.tau + math.tau / 16
        r0, r1 = .112, .196
        pts = [(r * math.cos(a + .06 * math.sin(k * 3)), yc(r, 0) + .0018, cz + r * math.sin(a + .06 * math.sin(k * 3)))
               for k, r in enumerate(np.linspace(r0, r1, 6))]
        m.tubo(pts, [.0034, .003, .0025, .002, .0014, .0005], "runa_fuego", seg=4)
    pts = [(.108 * math.cos(a), yc(.108, 0) + .003, cz + .108 * math.sin(a)) for a in np.linspace(0, math.tau, 36)[:-1]]
    m.tubo(pts, .008, "bronce", seg=6, cerrado=True, aplana=.6, normal=lambda i: (0, 1, 0), liso=False)
    for i in range(3):
        a = math.pi / 2 + i * math.tau / 3
        p = V(.285 * math.cos(a), y0, cz + .285 * math.sin(a))
        m.parte(f"flota_brasa{i}", p)
        m.cristal(p - V(0, 0, .032), (math.cos(a) * .3, 0, 1), .064, .014, "cristal_fuego", lados=5, cola=.4, punta=.5)
    m.parte()
    return marcas


# ================================================================ focos de mano
def grimorio_mano(m):
    """Libro abierto flotando sobre la palma, con hojas sueltas."""
    z = .085

    def hoja_libro(s, u, v, sube=0.0, abre=1.0):
        x = s * (.006 + .118 * u * abre)
        y = -.088 + .176 * v
        alto = .026 * math.sin(math.pi * min(1, u * 1.15)) * (1 - .3 * u) + .034 * u
        return V(x, y, z + alto + sube)

    for s in (-1, 1):
        def tapa(u, v, capa, s=s):
            p = hoja_libro(s, u, v, -.020 + capa * .008)
            p[0] *= 1.08
            p[1] *= 1.07
            return p if s > 0 else V(p[0], p[1], p[2])

        def bloque(u, v, capa, s=s):
            return hoja_libro(s, u, v * .96 + .02, -.012 + capa * (.011 - .004 * u))
        for fn, k, g in ((tapa, "cuero_rojo", .008), (bloque, "pergamino", .010)):
            f = (lambda u, v, c, fn=fn, s=s: fn(u if s > 0 else 1 - u, v, c))
            m.placa(f, 10, 6, g, k, liso=True)
        for v in (0.0, 1.0):
            p = hoja_libro(s, 1.0, v, -.014)
            p[0] *= 1.08
            p[1] *= 1.07
            m.extrusion([(p[0] - s * .022, p[1]), (p[0], p[1] - (v * 2 - 1) * .022), (p[0], p[1])][::(1 if (s > 0) == (v > 0) else -1)],
                        .011, "bronce", .002, x=0, M=Matrix(((0, 1, 0, 0), (0, 0, 1, 0), (1, 0, 0, p[2]), (0, 0, 0, 1))))
    m.tubo([(0, y, z - .018) for y in (-.096, -.03, .03, .096)], .011, "cuero_rojo", seg=8, aplana=1.0)
    for y in (-.06, 0, .06):
        m.aro((0, y, z - .018), .012, .0028, "bronce", eje=(0, 1, 0), seg=12, lados=4)
    m.tubo([(0, .02, z - .006), (.004, -.085, z - .012), (.008, -.10, z - .05), (.006, -.104, z - .085)],
           [.004, .004, .004, .002], "tela", seg=6, aplana=.25, normal=lambda i: (1, 0, 0))
    for s in (-1, 1):
        m.glifos(hoja_libro(s, .5, .40, .0016) - V(.030, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1), 4, .014,
                 "runa_arcano", grosor=.0009, sep=1.5, semilla=s)
    m.parte("gira_sello", (0, 0, z + .085))
    m.aro((0, 0, z + .085), .045, .0017, "runa_arcano", seg=30, lados=4)
    for i in range(3):
        a = i * math.tau / 3 + math.pi / 2
        b = a + math.tau / 3
        m.tubo([(.045 * math.cos(a), .045 * math.sin(a), z + .085), (.045 * math.cos(b), .045 * math.sin(b), z + .085)],
               .0012, "runa_arcano", seg=4)
    for i, (x, y, dz, inc) in enumerate(((-.085, .045, .125, .5), (.095, -.02, .105, -.4), (.035, .085, .165, .25))):
        m.parte(f"flota_hoja{i}", (x, y, z + dz))
        def hoja_suelta(u, v, capa, x=x, y=y, dz=dz, inc=inc):
            return V(x + (u - .5) * .062, y + (v - .5) * .080 * math.cos(inc),
                     z + dz + (v - .5) * .080 * math.sin(inc) + .012 * math.sin(u * 3.4) + capa * .0012)
        m.placa(hoja_suelta, 6, 5, .0012, "pergamino")
    m.parte()
    return dict(punta=(0, 0, z + .09), base_hoja=(0, 0, z), boca=(0, .03, z + .09))


def orbe(m):
    z = .105
    m.torno([(.004, -.052), (.030, -.045), (.048, -.028), (.056, 0), (.048, .028), (.030, .045), (.004, .052)],
            "cristal_arcano", seg=20, centro=(0, 0, z))
    m.torno([(.012, .030), (.026, .040), (.022, .052), (.008, .056)], "bronce", seg=10, liso=False)
    for i in range(4):
        a = i * math.tau / 4 + .5
        d = V(math.cos(a), math.sin(a), 0)
        m.tubo([d * .018 + V(0, 0, .048), d * .052 + V(0, 0, z - .040), d * .064 + V(0, 0, z - .005),
                d * .055 + V(0, 0, z + .030)], [.009, .0065, .0045, .001], "bronce", seg=6)
    for nombre, r, eje, k in (("gira_anillo_a", .075, (.45, .2, 1), "bronce"), ("gira_anillo_b", .089, (-.3, 1, .35), "hierro_negro")):
        m.parte(nombre, (0, 0, z))
        m.aro((0, 0, z), r, .0026, k, eje=eje, seg=32, lados=5)
        x = nz(np.cross(nz(eje), (1, 0, .1)))
        m.cristal(V(0, 0, z) + x * r, nz(eje), .020, .0065, "cristal_arcano", lados=4, cola=.45, punta=.5)
        m.domo(V(0, 0, z) - x * r, -x, .0065, .005, k, seg=8)
    m.parte()
    return dict(punta=(0, 0, z + .06), base_hoja=(0, 0, z - .05), boca=(0, .02, z))


ARMAS = {f.__name__: f for f in (
    espada_oxidada, espada_hierro, espada_acero, espada_runica, espada_ceniza, espada_abismo,
    baston_aprendiz, baston_glacial, baston_ceniza, baston_vacio,
    varita_roble, varita_cristal, varita_tormenta, arco_caza, arco_tejo, arco_espectral,
    escudo_madera, escudo_hierro, escudo_runico, escudo_custodio, flecha, grimorio_mano, orbe)}


# ================================================================ armado y salida
def construir(nombre, tex=1024):
    """Crea el arma en la escena vacía y la pinta. Devuelve la raíz (objeto con el nombre del arma)."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    m = Arma(nombre)
    marcas = ARMAS[nombre](m)
    entero = m.objeto(nombre + "_todo", sharp=42)
    arma.empaquetar(entero, m, margen=.003)
    bpy.data.objects.remove(entero)
    entero = m.objeto(nombre + "_todo", sharp=42)
    glow = sorted({k for k in m.kind if k.startswith(("runa_", "cristal_"))})
    mats = arma.pintar(entero, m, PINTORES, tex, "arma_" + nombre, ao_size=tex // 2,
                       emisivos=[(k, k, 2.5) for k in glow])
    idx = {k: 1 + i for i, k in enumerate(glow)}
    bpy.data.objects.remove(entero)
    raiz = None
    for grupo in sorted(set(m.g)):
        sel = [i for i, g in enumerate(m.g) if g == grupo]
        piv = m.pivotes.get(grupo, V(0, 0, 0))
        usados = sorted({v for i in sel for v in m.f[i]})
        re = {v: k for k, v in enumerate(usados)}
        sub = arma.Malla()
        sub.v = [m.v[v] - piv for v in usados]
        sub.f = [[re[v] for v in m.f[i]] for i in sel]
        sub.uv = [m.uv[i] for i in sel]
        sub.kind = [m.kind[i] for i in sel]
        sub.liso = [m.liso[i] for i in sel]
        ob = sub.objeto(grupo or nombre, sharp=42)
        ob.location = Vector(piv)
        for mt in mats:
            ob.data.materials.append(mt)
        ob.data.polygons.foreach_set("material_index", [idx.get(k, 0) for k in sub.kind])
        # cada nodo lleva solo los materiales que usa
        bpy.context.view_layer.objects.active = ob
        bpy.ops.object.select_all(action="DESELECT")
        ob.select_set(True)
        bpy.ops.object.material_slot_remove_unused()
        if grupo == "":
            raiz = ob
    for ob in [o for o in bpy.data.objects if o.type == "MESH" and o is not raiz]:
        ob.parent = raiz
    for k, pos in marcas.items():
        arma.vacio(k, Vector(pos), raiz)
    return raiz, m.tris()


def hoja_contactos(ids, ruta, col=6, celda=(230, 440)):
    """Miniaturas de los GLB ya exportados, cada uno encuadrado a lo largo."""
    import iconos
    from PIL import Image, ImageDraw
    filas = math.ceil(len(ids) / col)
    hoja = Image.new("RGB", (col * celda[0], filas * celda[1]), (30, 32, 42))
    for i, nombre in enumerate(ids):
        tmp = f"/tmp/hoja_{nombre}.png"
        iconos.render_glb(os.path.join(SALIDA, nombre + ".glb"), tmp, celda, muestras=24, inclinacion=0, contorno=False)
        im = Image.open(tmp).convert("RGBA")
        x, y = (i % col) * celda[0], (i // col) * celda[1]
        hoja.paste(im, (x, y), im)
        ImageDraw.Draw(hoja).text((x + 6, y + 4), nombre, fill=(235, 235, 235))
    hoja.save(ruta)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("ids", nargs="*")
    ap.add_argument("--hoja")
    ap.add_argument("--solo-hoja", action="store_true")
    a = ap.parse_args(sys.argv[1:])
    ids = a.ids or list(ARMAS)
    if not a.solo_hoja:
        for nombre in ids:
            raiz, tris = construir(nombre)
            ruta = arma.exportar([raiz], os.path.join(SALIDA, nombre + ".glb"))
            print(f"ARMA {nombre} tris={tris} kb={os.path.getsize(ruta) // 1024}", flush=True)
    if a.hoja:
        os.makedirs(PREV, exist_ok=True)
        hoja_contactos(ids, os.path.join(PREV, a.hoja + ".png"))


if __name__ == "__main__":
    main()
