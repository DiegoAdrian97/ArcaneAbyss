"""Kit bpy compartido para modelar escenarios (bloques, arcos, telas, SDF, horneado, GLB, preview).

Ejes Blender: Z arriba; el frente de Godot (-Z) es +Y de Blender. Metros. UV: 1 unidad = UV_M metros.
Uso:
    import kit; kit.reset(); p = kit.Pieza("muro", seed=1)
    p.bloque((x,y,z), (dx,dy,dz), mat="piedra_tallada"); p.col_caja(centro, dim)
    obj = p.listo(); kit.exportar(obj, carpeta); kit.preview([obj], png)
"""
import math
import os
import random

import bpy  # antes que bmesh/mathutils: los registra
import bmesh
import numpy as np
from mathutils import Matrix, Vector, noise
from mathutils.bvhtree import BVHTree

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
PBR = os.path.join(RAIZ, "assets/textures/pbr")
UV_M = 2.0

# color de reserva para preview (sRGB), rugosidad, metal
PALETA = {
    "piedra_tallada": ("66625c", .85, 0), "piedra_sillar": ("5b5a58", .85, 0),
    "piedra_rustica": ("5b5a58", .9, 0), "losa": ("58544e", .8, 0), "roca": ("45474a", .9, 0),
    "ladrillo_oscuro": ("34333a", .9, 0), "obsidiana": ("1c1a22", .25, 0),
    "madera_viga": ("5a442f", .8, 0), "madera_tabla": ("6a5440", .8, 0),
    "hierro": ("3d4046", .45, 1), "bronce": ("7a5c34", .4, 1), "oro": ("b08a3c", .35, 1),
    "tela": ("4a2226", .95, 0), "cuero": ("4a3324", .7, 0), "hueso": ("b8ab8e", .7, 0),
    "cera": ("cdbf9c", .5, 0), "paja": ("8a7440", .9, 0),
    "emisivo_fuego": ("ff7a1a", .5, 0), "emisivo_arcano": ("ff2fb3", .5, 0),
}
MORTERO = "ladrillo_oscuro"


def lin(hexa):
    c = [int(hexa[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4 for v in c]


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def material(nombre):
    return bpy.data.materials.get(nombre) or bpy.data.materials.new(nombre)


def T(x=0.0, y=0.0, z=0.0):
    return Matrix.Translation((x, y, z))


def R(ang, eje="Z"):
    return Matrix.Rotation(ang, 4, eje)


def arco_apuntado(u, semi=2.0, flecha=1.8, k=0.7):
    """Altura del arco apuntado en u∈[-semi, semi] (Bézier: tangente vertical en el arranque)."""
    u = min(abs(u), semi) / semi
    lo, hi = 0.0, 1.0
    for _ in range(30):  # x(t) = 1 - t^2 con control (1, k)
        t = (lo + hi) / 2
        x = (1 - t) ** 2 + 2 * (1 - t) * t
        lo, hi = (t, hi) if x > u else (lo, t)
    t = (lo + hi) / 2
    return flecha * (2 * (1 - t) * t * k + t * t)


def puntos_arco(semi, flecha, n, k=0.7):
    """Puntos (x, z) de izquierda a derecha, repartidos parejos sobre la curva."""
    fino = [(-semi * math.cos(math.pi * i / 400), 0) for i in range(401)]
    fino = [(x, arco_apuntado(x, semi, flecha, k)) for x, _ in fino]
    largo = [0.0]
    for a, b in zip(fino, fino[1:]):
        largo.append(largo[-1] + math.dist(a, b))
    xs = np.interp(np.linspace(0, largo[-1], n + 1), largo, [p[0] for p in fino])
    zs = np.interp(np.linspace(0, largo[-1], n + 1), largo, [p[1] for p in fino])
    return list(zip(xs.tolist(), zs.tolist()))


class Pieza:
    """Acumula elementos (cada uno con material, UV propia y marcas de canto) y arma un único mesh."""

    def __init__(self, nombre, seed=0):
        self.nombre = nombre
        self.rng = random.Random(f"{nombre}:{seed}")
        self.v, self.f, self.fm, self.uv, self.desg, self.ao_f = [], [], [], [], [], []
        self.mats = []
        self.cols = []
        self.marcas = []  # (nombre, pos) → Node3D en el GLB

    # ---------------------------------------------------------------- núcleo
    def add(self, bm, mat="piedra_tallada", M=None, rot_uv=True, uv_dir=None, desgaste=None, ao=1.0):
        """Vuelca un bmesh. Caras con capa int 'canto'=1 reciben desgaste B.
        rot_uv gira la UV 0/90/180/270; uv_dir=vector alinea U a la veta (madera)."""
        if M is not None:
            bm.transform(M)
        bm.normal_update()
        if mat not in self.mats:
            self.mats.append(mat)
        mi = self.mats.index(mat)
        capa = bm.faces.layers.int.get("canto")
        off = (self.rng.random(), self.rng.random())
        giro = self.rng.randrange(4) * math.pi / 2 if rot_uv and uv_dir is None else 0.0
        c, s = math.cos(giro), math.sin(giro)
        base = len(self.v)
        bm.verts.index_update()
        self.v.extend(v.co.copy() for v in bm.verts)
        for f in bm.faces:
            n = f.normal
            uvs = []
            for lp in f.loops:
                p = lp.vert.co
                ax = max(range(3), key=lambda i: abs(n[i]))
                if ax == 0:
                    u, w = (p.y if n.x > 0 else -p.y), p.z
                elif ax == 1:
                    u, w = (-p.x if n.y > 0 else p.x), p.z
                else:
                    u, w = p.x, (p.y if n.z > 0 else -p.y)
                if uv_dir is not None:
                    d = Vector(uv_dir).normalized()
                    lado = n.cross(d)
                    u, w = p.dot(d), p.dot(lado) if lado.length > .1 else p.dot(d.orthogonal())
                uvs.append(((u * c - w * s) / UV_M + off[0], (u * s + w * c) / UV_M + off[1]))
            self.f.append([base + lp.vert.index for lp in f.loops])
            self.uv.append(uvs)
            self.fm.append(mi)
            canto = bool(capa and f[capa])
            self.desg.append(desgaste if desgaste is not None else (1.0 if canto else 0.0))
            self.ao_f.append(ao)
        bm.free()

    # ---------------------------------------------------------------- primitivas
    def bloque(self, pos, dim, bisel=0.03, desorden=0.012, astillas=0.3, mat="piedra_tallada",
               M=None, fijo=(), **kw):
        """Piedra labrada centrada en pos. fijo: ejes/lados sin desorden, p.ej. ('-x','+x')."""
        rng = self.rng
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts:
            signo = [1 if v.co[i] > 0 else -1 for i in range(3)]
            for i in range(3):
                lado = ("+" if signo[i] > 0 else "-") + "xyz"[i]
                j = 0.0 if lado in fijo else rng.uniform(-desorden, desorden * .4)
                v.co[i] = signo[i] * (dim[i] / 2 + j)
        capa = bm.faces.layers.int.new("canto")
        menor = min(dim)
        bm.verts.ensure_lookup_table()
        if astillas and rng.random() < astillas:
            vs = rng.sample(list(bm.verts), rng.choice((1, 1, 2)))
            res = bmesh.ops.bevel(bm, geom=vs, affect="VERTICES", segments=1, profile=.5,
                                  offset=min(menor * .45, rng.uniform(2.0, 4.5) * bisel),
                                  clamp_overlap=True)
            for f in res["faces"]:
                f[capa] = 1
        if bisel:
            res = bmesh.ops.bevel(bm, geom=bm.edges[:], affect="EDGES", segments=1, profile=.5,
                                  offset=min(bisel * rng.uniform(.85, 1.6), menor * .3),
                                  clamp_overlap=True)
            for f in res["faces"]:
                f[capa] = 1
            for v in bm.verts:  # el canto nunca queda parejo (sin tocar los lados fijos)
                for i in range(3):
                    lado = ("+" if v.co[i] > 0 else "-") + "xyz"[i]
                    if lado not in fijo:
                        v.co[i] += rng.uniform(-1, 1) * bisel * .2
        self.add(bm, mat, (M or Matrix()) @ T(*pos), **kw)

    def caja(self, pos, dim, bisel=0.015, mat="piedra_tallada", M=None, **kw):
        kw.setdefault("desorden", 0.0)
        kw.setdefault("astillas", 0.0)
        self.bloque(pos, dim, bisel=bisel, mat=mat, M=M, **kw)

    def prisma(self, poli, y0, y1, bisel=0.025, mat="piedra_tallada", M=None, eje="y", jit=0.0, **kw):
        """Extruye un polígono 2D. eje='y': poli en (x,z); 'z': (x,y); 'x': (y,z)."""
        P = {"y": lambda a, b, t: (a, t, b), "z": lambda a, b, t: (a, b, t),
             "x": lambda a, b, t: (t, a, b)}[eje]
        rng = self.rng
        bm = bmesh.new()
        capa = bm.faces.layers.int.new("canto")
        a = [bm.verts.new(P(x + rng.uniform(-jit, jit), z + rng.uniform(-jit, jit), y0)) for x, z in poli]
        b = [bm.verts.new(P(x + rng.uniform(-jit, jit), z + rng.uniform(-jit, jit), y1)) for x, z in poli]
        n = len(poli)
        bm.faces.new(a)
        bm.faces.new(b[::-1])
        for i in range(n):
            bm.faces.new((a[i], b[i], b[(i + 1) % n], a[(i + 1) % n]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        if bisel:
            bm.normal_update()
            eds = [e for e in bm.edges if e.calc_face_angle(0) > math.radians(30)]
            res = bmesh.ops.bevel(bm, geom=eds, affect="EDGES", segments=1, profile=.5,
                                  offset=bisel, clamp_overlap=True)
            for f in res["faces"]:
                f[capa] = 1
        self.add(bm, mat, M, **kw)

    def torno(self, perfil, seg=16, mat="piedra_tallada", M=None, estrias=0, prof=0.03,
              rango_estrias=None, jit=0.004, tapas=True, arco=math.tau, cantos=True, **kw):
        """Revolución de [(radio, z)...]. estrias>0 talla acanaladuras (dentro de rango_estrias z)."""
        rng = self.rng
        if estrias:
            seg = estrias * 3
        cerrado = arco >= math.tau - 1e-3
        cols = seg if cerrado else seg + 1
        bm = bmesh.new()
        capa = bm.faces.layers.int.new("canto")
        aros = []
        for r, z in perfil:
            aro = []
            for i in range(cols):
                t = arco * i / seg
                rr = r
                if estrias and (rango_estrias is None or rango_estrias[0] <= z <= rango_estrias[1]):
                    rr -= prof if i % 3 else 0.0
                j = rng.uniform(-jit, jit)
                aro.append(bm.verts.new(((rr + j) * math.cos(t), (rr + j) * math.sin(t), z + j)))
            aros.append(aro)
        for k in range(len(aros) - 1):
            (r0, z0), (r1, z1) = perfil[k], perfil[k + 1]
            escalon = math.atan2(abs(r1 - r0), abs(z1 - z0))
            for i in range(seg):
                j = (i + 1) % cols
                f = bm.faces.new((aros[k][i], aros[k][j], aros[k + 1][j], aros[k + 1][i]))
                if cantos and math.hypot(r1 - r0, z1 - z0) < .06 and .3 < escalon < 1.3:
                    f[capa] = 1
        if tapas and cerrado:
            if perfil[0][0] > 1e-3:
                bm.faces.new(aros[0][::-1])
            if perfil[-1][0] > 1e-3:
                bm.faces.new(aros[-1])
        self.add(bm, mat, M, **kw)

    def tubo(self, puntos, radio, seg=6, mat="hierro", M=None, cerrado=False, tapas=True, **kw):
        """Barrido circular (cuerdas, ramas, barras curvas). radio: número o lista por punto."""
        pts = [Vector(p) for p in puntos]
        n = len(pts)
        radios = radio if isinstance(radio, (list, tuple)) else [radio] * n
        bm = bmesh.new()
        aros, ref = [], None
        for i, p in enumerate(pts):
            a = pts[(i - 1) % n] if cerrado or i else p
            b = pts[(i + 1) % n] if cerrado or i < n - 1 else p
            d = (b - a).normalized()
            if ref is None:
                ref = d.orthogonal().normalized()
            ref = (ref - d * ref.dot(d)).normalized()
            otro = d.cross(ref)
            aros.append([bm.verts.new(p + (ref * math.cos(math.tau * k / seg) +
                                           otro * math.sin(math.tau * k / seg)) * radios[i])
                         for k in range(seg)])
        for i in range(n if cerrado else n - 1):
            A, B = aros[i], aros[(i + 1) % n]
            for k in range(seg):
                bm.faces.new((A[k], A[(k + 1) % seg], B[(k + 1) % seg], B[k]))
        if tapas and not cerrado:
            bm.faces.new(aros[0][::-1])
            bm.faces.new(aros[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        self.add(bm, mat, M, **kw)

    def cadena(self, a, b, eslabon=0.11, grosor=0.016, comba=0.0, mat="hierro", **kw):
        """Eslabones ovalados alternados de a a b; comba = flecha hacia abajo."""
        a, b = Vector(a), Vector(b)
        largo = (b - a).length + abs(comba) * 1.3
        n = max(1, int(largo / (eslabon * .72)))
        pos = lambda t: a.lerp(b, t) + Vector((0, 0, -4 * comba * t * (1 - t)))
        for i in range(n):
            p, q = pos(i / n), pos((i + 1) / n)
            d = (q - p).normalized()
            x = d.orthogonal().normalized()
            if i % 2:
                x = d.cross(x)
            c, h, w = (p + q) / 2, eslabon / 2, eslabon * .27
            pts = [c + d * u * (h - w) + d * math.cos(t) * w * s + x * math.sin(t) * w
                   for u, s in ((1, 1), (-1, 1))
                   for t in ([-math.pi / 2, 0, math.pi / 2] if u > 0 else [math.pi / 2, math.pi, 3 * math.pi / 2])
                   for u, s in ((u, 1),)]
            self.tubo(pts, grosor, seg=4, mat=mat, cerrado=True, **kw)

    def tela(self, origen, ancho, alto, pliegues=5, fondo=0.09, borde="roto", mat="tela",
             nx=20, nz=14, M=None, **kw):
        """Paño colgante en el plano XZ, origen = centro del borde superior."""
        rng = self.rng
        bm = bmesh.new()
        ox, oy, oz = origen
        fase = rng.random() * 6
        bajos = [rng.uniform(0, .18) if borde == "roto" else 0 for _ in range(nx + 1)]
        g = []
        for k in range(nz + 1):
            t = k / nz
            fila = []
            for i in range(nx + 1):
                s = i / nx - .5
                largo = alto - bajos[i] * alto
                if borde == "punta":
                    largo = alto - abs(s) * alto * .35
                x = ox + s * ancho * (1 - .07 * math.sin(t * math.pi))
                y = oy + fondo * (.25 + t) * math.sin(s * pliegues * math.tau + fase + t * 1.3) \
                    + fondo * .3 * math.sin(s * 23 + t * 7)
                fila.append(bm.verts.new((x, y, oz - t * largo)))
            g.append(fila)
        for k in range(nz):
            for i in range(nx):
                bm.faces.new((g[k][i], g[k + 1][i], g[k + 1][i + 1], g[k][i + 1]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        # doble cara: Godot culea el dorso
        dorso = bmesh.ops.duplicate(bm, geom=bm.faces[:])["geom"]
        fs = [e for e in dorso if isinstance(e, bmesh.types.BMFace)]
        bmesh.ops.reverse_faces(bm, faces=fs)
        for v in [e for e in dorso if isinstance(e, bmesh.types.BMVert)]:
            v.co.y -= .006
        self.add(bm, mat, M, rot_uv=False, **kw)

    def viga(self, a, b, ancho, alto, bisel=0.018, mat="madera_viga", curva=0.0, **kw):
        """Viga/tabla de a a b: cantos gastados, puntas irregulares, veta a lo largo."""
        a, b = Vector(a), Vector(b)
        d = b - a
        q = d.to_track_quat("X", "Z")
        M = Matrix.Translation((a + b) / 2) @ q.to_matrix().to_4x4()
        kw.setdefault("uv_dir", d)
        kw.setdefault("astillas", .6)
        self.bloque((0, 0, 0), (d.length, ancho, alto), bisel=bisel, desorden=.008,
                    mat=mat, M=M, **kw)

    def sdf(self, campo, mn, mx, voxel, tris, mat="piedra_tallada", M=None, **kw):
        """Malla de un campo SDF (función de array (N,3)) por marching cubes + decimate."""
        from skimage.measure import marching_cubes
        ejes = [np.arange(mn[i] - voxel, mx[i] + 2 * voxel, voxel) for i in range(3)]
        G = np.stack(np.meshgrid(*ejes, indexing="ij"), -1)
        vol = np.concatenate([campo(c.reshape(-1, 3)) for c in np.array_split(G, max(1, len(ejes[0]) // 8))])
        vol = vol.reshape(G.shape[:3])
        vs, fs, _, _ = marching_cubes(vol, 0.0, spacing=(voxel,) * 3)
        vs += [e[0] for e in ejes]
        me = bpy.data.meshes.new("sdf")
        me.from_pydata(vs.tolist(), [], fs[:, ::-1].tolist())
        ob = bpy.data.objects.new("sdf", me)
        bpy.context.scene.collection.objects.link(ob)
        mod = ob.modifiers.new("d", "DECIMATE")
        mod.ratio = min(1.0, tris / max(1, len(fs)))
        ev = ob.evaluated_get(bpy.context.evaluated_depsgraph_get())
        bm = bmesh.new()
        bm.from_mesh(ev.to_mesh())
        ev.to_mesh_clear()
        bpy.data.objects.remove(ob)
        bpy.data.meshes.remove(me)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        kw.setdefault("rot_uv", False)
        self.add(bm, mat, M, **kw)

    def roca(self, pos, r, escala=(1, 1, 1), ruido=0.3, sub=1, mat="piedra_tallada", M=None, **kw):
        """Cascote/piedra irregular."""
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
        for v in bm.verts:
            v.co *= 1 + self.rng.uniform(-ruido, ruido)
            v.co = Vector([v.co[i] * escala[i] for i in range(3)])
        rz = R(self.rng.random() * 6.3) @ R(self.rng.uniform(-.4, .4), "X")
        self.add(bm, mat, (M or Matrix()) @ T(*pos) @ rz, **kw)

    def grabar(self, ancho, alto, trazos, M, grosor=0.05, prof=0.026, ancho_t=0.03,
               mat="piedra_tallada", mat_fondo=None, contorno=None):
        """Placa con surcos tallados. Local: plano XY, cara hacia +Z (M la orienta).
        trazos: polilíneas [(x, y), ...] en metros. contorno: polígono exterior (def. rectángulo)."""
        from mathutils.geometry import delaunay_2d_cdt
        hw, hh = ancho / 2, alto / 2
        borde = contorno or [(-hw, -hh), (hw, -hh), (hw, hh), (-hw, hh)]
        pts, caras = [Vector(p) for p in borde], [list(range(len(borde)))]
        for linea in trazos:
            for a, b in zip(linea, linea[1:]):
                a, b = Vector(a), Vector(b)
                d = (b - a).normalized() * ancho_t / 2
                n = Vector((-d.y, d.x))
                i = len(pts)
                pts += [a - d - n, b + d - n, b + d + n, a - d + n]
                caras.append([i, i + 1, i + 2, i + 3])
        vs, _, fs, _, _, orig = delaunay_2d_cdt(pts, [], caras, 1, 1e-5)
        surco = [any(j > 0 for j in o) for o in orig]
        lados = {}
        for fi, f in enumerate(fs):
            for i in range(len(f)):
                lados.setdefault(frozenset((f[i], f[(i + 1) % len(f)])), []).append((fi, f[i], f[(i + 1) % len(f)]))
        for fondo in (False, True):
            bm = bmesh.new()
            cache = {}

            def v(i, z):
                if (i, z) not in cache:
                    cache[i, z] = bm.verts.new((vs[i].x, vs[i].y, z))
                return cache[i, z]
            for fi, f in enumerate(fs):
                if surco[fi] == fondo:
                    bm.faces.new([v(i, -prof if fondo else 0.0) for i in f])
            for usos in lados.values():
                if len(usos) == 1 and not fondo:  # faldón exterior
                    _, a, b = usos[0]
                    bm.faces.new((v(b, 0.0), v(a, 0.0), v(a, -grosor), v(b, -grosor)))
                elif len(usos) == 2 and surco[usos[0][0]] != surco[usos[1][0]] and fondo:
                    fi, a, b = usos[0] if surco[usos[0][0]] else usos[1]
                    bm.faces.new((v(a, -prof), v(b, -prof), v(b, 0.0), v(a, 0.0)))
            if not fondo:
                bmesh.ops.dissolve_limit(bm, angle_limit=.02, verts=bm.verts[:], edges=bm.edges[:])
            if bm.faces:
                self.add(bm, (mat_fondo or mat) if fondo else mat, M, ao=.4 if fondo else 1.0)
            else:
                bm.free()

    # ---------------------------------------------------------------- mampostería
    def muro_bloques(self, x0, x1, z0, z1, espesor, hilada=0.55, largo=(0.7, 1.35), junta=0.018,
                     prof=0.035, faltan=0.0, rajas=0.0, hueco=None, bisel=0.032, y=0.0,
                     M=None, mat="piedra_tallada", nucleo=True, filas=None, astillas=0.3, partidas=0.0):
        """Hiladas con juntas trabadas en el plano XZ (extremos x0/x1 a ras).
        hueco(x, z)->True deja vacío (vanos). filas: alturas explícitas [z0, ..., z1]."""
        rng = self.rng
        if filas is None:
            n = max(1, round((z1 - z0) / hilada))
            alturas = [rng.uniform(.82, 1.18) for _ in range(n)]
            esc = (z1 - z0) / sum(alturas)
            filas = [z0]
            for h in alturas:
                filas.append(filas[-1] + h * esc)
        previos = []
        for a, b in zip(filas, filas[1:]):
            for _ in range(30):
                xs = [x0]
                while x1 - xs[-1] > largo[1]:
                    xs.append(xs[-1] + rng.uniform(*largo))
                if x1 - xs[-1] < largo[0] * .6 and len(xs) > 1:
                    xs.pop()
                xs.append(x1)
                if all(abs(c - p) > .16 for c in xs[1:-1] for p in previos):
                    break
            previos = xs[1:-1]
            for i, (p, q) in enumerate(zip(xs, xs[1:])):
                cx, cz = (p + q) / 2, (a + b) / 2
                if hueco and hueco(cx, cz):
                    continue
                falta = faltan and x0 < p and q < x1 and rng.random() < faltan
                sal = rng.uniform(-prof, 0)
                e = espesor + 2 * sal - (espesor * .5 if falta else 0)
                pa = p + (0 if p == x0 else junta / 2)
                qb = q - (0 if q == x1 else junta / 2)
                fijo = [k for k, v in (("-x", p == x0), ("+x", q == x1)) if v]
                dim = (qb - pa, e, b - a - junta)
                centro = ((pa + qb) / 2, y + rng.uniform(-prof, prof) * .25, cz)
                if rajas and not falta and dim[0] > .6 and rng.random() < rajas:
                    c = pa + dim[0] * rng.uniform(.35, .65)
                    s = rng.uniform(-.09, .09)
                    h0, h1 = a + junta / 2, b - junta / 2
                    for poli in ([(pa, h0), (c - s - .008, h0), (c + s - .008, h1), (pa, h1)],
                                 [(c - s + .008, h0), (qb, h0), (qb, h1), (c + s + .008, h1)]):
                        self.prisma(poli, y - e / 2 + rng.uniform(-.012, .012), y + e / 2,
                                    bisel=bisel * .8, mat=mat, M=M, jit=.008)
                elif partidas and not falta and b - a > .5 and rng.random() < partidas:
                    h = (b - a) * rng.uniform(.4, .6)
                    for z0_, z1_ in ((a, a + h), (a + h, b)):
                        self.bloque((centro[0], centro[1] + rng.uniform(-prof, prof) * .3, (z0_ + z1_) / 2),
                                    (dim[0], e + rng.uniform(-prof, 0), z1_ - z0_ - junta), bisel=bisel,
                                    astillas=astillas, fijo=fijo, mat=mat, M=M)
                else:
                    self.bloque(centro, dim, bisel=bisel, astillas=astillas, fijo=fijo, mat=mat, M=M)
        if nucleo:
            self.nucleo(x0, x1, z0, z1, espesor - 2 * (prof + .045), hueco, y, M)
        return filas

    def nucleo(self, x0, x1, z0, z1, espesor, hueco=None, y=0.0, M=None, paso=0.4):
        """Alma de mortero oscuro detrás de las juntas (respeta vanos)."""
        if not hueco:
            self.caja(((x0 + x1) / 2, y, (z0 + z1) / 2), (x1 - x0 - .02, espesor, z1 - z0 - .02),
                      bisel=0, mat=MORTERO, M=M, ao=.6)
            return
        nx, nz = max(1, round((x1 - x0) / paso)), max(1, round((z1 - z0) / paso))
        dx, dz = (x1 - x0) / nx, (z1 - z0) / nz
        for k in range(nz):
            i = 0
            while i < nx:
                j = i
                while j < nx and not hueco(x0 + (j + .5) * dx, z0 + (k + .5) * dz):
                    j += 1
                if j > i:
                    self.caja((x0 + (i + j) * dx / 2, y, z0 + (k + .5) * dz),
                              ((j - i) * dx, espesor, dz), bisel=0, mat=MORTERO, M=M, ao=.6)
                i = j + 1

    def dovelas(self, cx, z0, semi, flecha, canto, fondo, n=11, y=0.0, k=0.7, junta=0.014,
                bisel=0.028, M=None, mat="piedra_tallada", salto=()):
        """Arco apuntado de dovelas: intradós (semi, flecha) desde z0; canto = alto radial."""
        dentro = puntos_arco(semi, flecha, n * 2, k)
        fuera = puntos_arco(semi + canto, flecha + canto * 1.15, n * 2, k)
        for i in range(n):
            if i in salto:
                continue
            a, m, b = dentro[2 * i:2 * i + 3]
            d, e, f = fuera[2 * i:2 * i + 3]
            poli = [a, m, b, f, e, d]
            c = Vector((sum(p[0] for p in poli) / 6, sum(p[1] for p in poli) / 6))
            poli = [c + (Vector(p) - c) * (1 - junta / max(.1, (Vector(p) - c).length)) for p in poli]
            poli = [(p.x + cx, p.y + z0) for p in poli]
            fd = fondo / 2 + self.rng.uniform(-.012, .006)
            self.prisma(poli, y - fd, y + fd, bisel=bisel, mat=mat, M=M, jit=.006)

    # ---------------------------------------------------------------- colisión y salida
    def col_caja(self, centro, dim, M=None):
        hx, hy, hz = (d / 2 for d in dim)
        vs = [Vector((sx * hx, sy * hy, sz * hz)) + Vector(centro)
              for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
        self.col_convexa([M @ v for v in vs] if M else vs)

    def col_convexa(self, puntos):
        self.cols.append([Vector(p) for p in puntos])

    def marca(self, nombre, pos):
        self.marcas.append((nombre, pos))

    def tris(self):
        return sum(len(f) - 2 for f in self.f)

    def listo(self, suelo=0.0, ao_dist=0.7, musgo=1.0, pivote=None, liso=55):
        """Crea el objeto: UV, materiales, colores de vértice horneados y normales ponderadas.
        suelo: z del plano que ocluye (None = sin suelo). pivote: punto que pasa a ser el origen."""
        me = bpy.data.meshes.new(self.nombre)
        me.from_pydata([tuple(v) for v in self.v], [], self.f)
        for m in self.mats:
            me.materials.append(material(m))
        me.polygons.foreach_set("material_index", self.fm)
        me.polygons.foreach_set("use_smooth", [True] * len(self.f))
        uvl = me.uv_layers.new(name="UVMap")
        uvl.data.foreach_set("uv", [c for f in self.uv for p in f for c in p])
        me.update()
        col = self._hornear(me, suelo, ao_dist, musgo)
        atr = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        atr.data.foreach_set("color", col)
        me.color_attributes.active_color = atr
        me.color_attributes.render_color_index = 0
        me.set_sharp_from_angle(angle=math.radians(liso))
        piv = Vector(pivote or (0, 0, 0))
        me.transform(T(*-piv))
        ob = bpy.data.objects.new(self.nombre, me)
        bpy.context.scene.collection.objects.link(ob)
        wn = ob.modifiers.new("wn", "WEIGHTED_NORMAL")
        wn.keep_sharp = True
        wn.weight = 80
        ob["extras"] = []
        hijos = []
        for i, pts in enumerate(self.cols):
            bm = bmesh.new()
            for p in pts:
                bm.verts.new(p - piv)
            r = bmesh.ops.convex_hull(bm, input=bm.verts[:])
            bmesh.ops.delete(bm, geom=list(set(r["geom_interior"]) & set(bm.verts)), context="VERTS")
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            cm = bpy.data.meshes.new("col")
            bm.to_mesh(cm)
            bm.free()
            c = bpy.data.objects.new(f"col{i}-convcolonly", cm)
            hijos.append(c)
        for nombre, pos in self.marcas:
            e = bpy.data.objects.new(nombre, None)
            e.location = Vector(pos) - piv
            hijos.append(e)
        for h in hijos:
            bpy.context.scene.collection.objects.link(h)
            h.parent = ob
            h.hide_render = True
        return ob

    def _hornear(self, me, suelo, dist, musgo):
        verts = [v.co.copy() for v in me.vertices]
        polys = [list(p.vertices) for p in me.polygons]
        if suelo is not None:
            n = len(verts)
            verts += [Vector((x, y, suelo - .005)) for x, y in ((-20, -20), (20, -20), (20, 20), (-20, 20))]
            polys = polys + [[n, n + 1, n + 2, n + 3]]
        arbol = BVHTree.FromPolygons(verts, polys)
        rng = random.Random(7)
        N = 28
        dirs = []
        for i in range(N):  # hemisferio coseno estratificado
            r, t = math.sqrt((i + .5) / N), i * 2.399963
            dirs.append((r * math.cos(t), r * math.sin(t), math.sqrt(1 - r * r)))
        vn = [v.normal.copy() for v in me.vertices]
        cache, out = {}, []
        for fi, p in enumerate(me.polygons):
            centro, fn = p.center.copy(), p.normal.copy()
            for vi in p.vertices:
                co = me.vertices[vi].co
                n = vn[vi] if vn[vi].dot(fn) > .75 else fn
                clave = (vi, round(n.x, 1), round(n.y, 1), round(n.z, 1))
                ao = cache.get(clave)
                if ao is None:
                    o = co.lerp(centro, .06) + n * .006
                    t = n.orthogonal().normalized()
                    b = n.cross(t)
                    giro = rng.random() * 6.28
                    c, s = math.cos(giro), math.sin(giro)
                    occ = 0.0
                    for x, y, z in dirs:
                        d = t * (x * c - y * s) + b * (x * s + y * c) + n * z
                        hit = arbol.ray_cast(o, d, dist)
                        if hit[0] is not None:
                            occ += 1 - .5 * hit[3] / dist
                    ao = cache[clave] = max(.12, 1 - occ / N * 1.15)
                r = ao * self.ao_f[fi]
                ruido = noise.noise(co * 2.3) * .5 + noise.noise(co * 6.1) * .25
                arriba = max(0.0, (fn.z - .55) / .45)
                bajo = max(0.0, 1 - (co.z - (suelo or 0)) / .8)
                g = arriba * (.35 + ruido * 1.6) + bajo * (.45 + ruido * 1.5) + (1 - r) * (ruido * 1.4) - .08
                g = min(1.0, max(0.0, g * musgo))
                bb = self.desg[fi]
                bb = min(1.0, max(0.0, bb * (.65 + ruido * .9) * (.4 + .6 * r)))
                out.extend((r, g, bb, 0.0))
        return out


# -------------------------------------------------------------------- SDF
def sd_esfera(c, r):
    c = np.array(c)
    return lambda p: np.linalg.norm(p - c, axis=1) - r


def sd_elipsoide(c, r):
    c, r = np.array(c), np.array(r)

    def f(p):
        q = (p - c) / r
        k0 = np.linalg.norm(q, axis=1)
        k1 = np.linalg.norm(q / r, axis=1)
        return k0 * (k0 - 1) / np.maximum(k1, 1e-6)
    return f


def sd_capsula(a, b, ra, rb=None):
    a, b = np.array(a, float), np.array(b, float)
    rb = ra if rb is None else rb
    ab = b - a

    def f(p):
        t = np.clip((p - a) @ ab / (ab @ ab), 0, 1)
        return np.linalg.norm(p - a - t[:, None] * ab, axis=1) - (ra + (rb - ra) * t)
    return f


def sd_caja(c, semi, r=0.0):
    c, semi = np.array(c), np.array(semi)

    def f(p):
        q = np.abs(p - c) - semi + r
        return np.linalg.norm(np.maximum(q, 0), axis=1) + np.minimum(q.max(1), 0) - r
    return f


def sd_union(*fs, k=0.0):
    def f(p):
        d = fs[0](p)
        for g in fs[1:]:
            e = g(p)
            if k:
                h = np.clip(.5 + .5 * (e - d) / k, 0, 1)
                d = e + (d - e) * h - k * h * (1 - h)
            else:
                d = np.minimum(d, e)
        return d
    return f


def sd_resta(a, b, k=0.0):
    def f(p):
        d, e = a(p), -b(p)
        if not k:
            return np.maximum(d, e)
        h = np.clip(.5 - .5 * (d - e) / k, 0, 1)
        return d + (e - d) * h + k * h * (1 - h)
    return f


def sd_corte(a, b):
    return lambda p: np.maximum(a(p), b(p))


# -------------------------------------------------------------------- salida
def importar(ruta):
    """Carga un GLB para preview; devuelve la raíz (colisiones ocultas, color renombrado a Col)."""
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=ruta)
    nuevos = [o for o in bpy.data.objects if o not in antes]
    for o in nuevos:
        if "colonly" in o.name:
            bpy.data.objects.remove(o)
        elif o.type == "MESH" and o.data.color_attributes:
            o.data.color_attributes[0].name = "Col"
    return next(o for o in bpy.data.objects if o not in antes and o.parent is None and o.type == "MESH")


def exportar(obj, carpeta, nombre=None):
    """GLB con el objeto y sus colisiones/marcas. Llamar antes de preview()."""
    os.makedirs(carpeta, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in (obj, *obj.children_recursive):
        o.hide_set(False)
        o.select_set(True)
    ruta = os.path.join(carpeta, (nombre or obj.name) + ".glb")
    bpy.ops.export_scene.gltf(
        filepath=ruta, export_format="GLB", use_selection=True, export_yup=True, export_apply=True,
        export_materials="EXPORT", export_vertex_color="ACTIVE",
        export_active_vertex_color_when_no_material=True, export_extras=False,
        export_animations=False)
    import caras_afuera
    caras_afuera.arreglar(ruta)
    return ruta


def _mat_preview(m):
    nom = m.name.split(".")[0]
    hexa, rug, met = PALETA.get(nom, ("6f6a63", .8, 0))
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    N, L = nt.nodes.new, nt.links.new
    out = N("ShaderNodeOutputMaterial")
    bsdf = N("ShaderNodeBsdfPrincipled")
    L(bsdf.outputs[0], out.inputs[0])
    if nom.startswith("emisivo"):
        bsdf.inputs["Emission Color"].default_value = (*lin(hexa), 1)
        bsdf.inputs["Emission Strength"].default_value = 5
        return

    def mezcla(a, b, fac, modo="MIX"):
        n = N("ShaderNodeMix")
        n.data_type = "RGBA"
        n.blend_type = modo
        for i, v in ((0, fac), (6, a), (7, b)):
            if isinstance(v, bpy.types.NodeSocket):
                L(v, n.inputs[i])
            else:
                n.inputs[i].default_value = v
        return n.outputs[2]

    def img(sufijo, color):
        ruta = os.path.join(PBR, f"{nom}_{sufijo}.png")
        if not os.path.exists(ruta):
            return None
        t = N("ShaderNodeTexImage")
        t.image = bpy.data.images.load(ruta, check_existing=True)
        if not color:
            t.image.colorspace_settings.name = "Non-Color"
        return t

    vc = N("ShaderNodeAttribute")
    vc.attribute_name = "Col"
    sep = N("ShaderNodeSeparateColor")
    L(vc.outputs["Color"], sep.inputs[0])
    alb = img("albedo", True)
    if alb:
        base = alb.outputs[0]
    else:
        tc = N("ShaderNodeTexCoord")
        nz = N("ShaderNodeTexNoise")
        nz.inputs["Scale"].default_value = 3.5
        nz.inputs["Detail"].default_value = 6
        L(tc.outputs["Object"], nz.inputs["Vector"])
        r = N("ShaderNodeMapRange")
        r.inputs[1].default_value, r.inputs[2].default_value = .3, .7
        L(nz.outputs[0], r.inputs[0])
        base = mezcla([c * .65 for c in lin(hexa)] + [1], [min(1, c * 1.35) for c in lin(hexa)] + [1], r.outputs[0])
        bump = N("ShaderNodeBump")
        bump.inputs["Strength"].default_value = .35
        bump.inputs["Distance"].default_value = .03
        L(nz.outputs[0], bump.inputs["Height"])
        L(bump.outputs[0], bsdf.inputs["Normal"])
    # aproximación del shader del juego: musgo G, canto B, cavidad R
    musgo = N("ShaderNodeMath")
    musgo.operation = "MULTIPLY"
    musgo.inputs[1].default_value = .0 if met else .75
    L(sep.outputs[1], musgo.inputs[0])
    base = mezcla(base, [*lin("4b5433"), 1], musgo.outputs[0])
    canto = N("ShaderNodeMath")
    canto.operation = "MULTIPLY"
    canto.inputs[1].default_value = .55
    L(sep.outputs[2], canto.inputs[0])
    base = mezcla(base, [*lin("aaa294"), 1], canto.outputs[0], "SCREEN" if met else "MIX")
    cav = N("ShaderNodeMapRange")
    cav.inputs[3].default_value = .2
    L(sep.outputs[0], cav.inputs[0])
    osc = N("ShaderNodeCombineColor")
    for i in range(3):
        L(cav.outputs[0], osc.inputs[i])
    base = mezcla(base, osc.outputs[0], 1.0, "MULTIPLY")
    L(base, bsdf.inputs["Base Color"])
    orm = img("orm", False)
    if orm:
        s2 = N("ShaderNodeSeparateColor")
        L(orm.outputs[0], s2.inputs[0])
        L(s2.outputs[1], bsdf.inputs["Roughness"])
        L(s2.outputs[2], bsdf.inputs["Metallic"])
    else:
        bsdf.inputs["Roughness"].default_value = rug
        bsdf.inputs["Metallic"].default_value = met
    nor = img("normal", False)
    if nor:
        nm = N("ShaderNodeNormalMap")
        L(nor.outputs[0], nm.inputs["Color"])
        L(nm.outputs[0], bsdf.inputs["Normal"])


def persona(pos=(0, 0, 0)):
    """Maniquí de 1.8 m para juzgar escala (solo preview)."""
    p = Pieza("_persona")
    p.torno([(.01, 0), (.2, .02), (.16, .75), (.24, 1.35), (.14, 1.5), (.07, 1.55), (.12, 1.65),
             (.11, 1.76), (.02, 1.8)], seg=10, mat="cuero", jit=0)
    o = p.listo()
    o.location = pos
    return o


def camara(pos, mira, lente=35):
    cam = bpy.data.cameras.new("c")
    cam.lens = lente
    ob = bpy.data.objects.new("c", cam)
    bpy.context.scene.collection.objects.link(ob)
    ob.location = pos
    ob.rotation_euler = (Vector(mira) - Vector(pos)).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.camera = ob
    return ob


def luz(tipo, pos, color, energia, mira=None, radio=0.1):
    l = bpy.data.lights.new("l", tipo)
    l.color = lin(color)
    l.energy = energia
    if tipo == "SUN":
        l.angle = math.radians(4)
    else:
        l.shadow_soft_size = radio
    ob = bpy.data.objects.new("l", l)
    bpy.context.scene.collection.objects.link(ob)
    ob.location = pos
    if mira:
        ob.rotation_euler = (Vector(mira) - Vector(pos)).to_track_quat("-Z", "Y").to_euler()
    return ob


def preview(objs, png, cam=None, res=(1000, 700), muestras=40, luces=True, suelo=True,
            vista=(0.55, -1.0, 0.5), exposicion=0.0, lente=45):
    """Render Cycles CPU. Sin cam encuadra los objetos desde `vista`."""
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = muestras
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 4
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.filepath = png
    sc.view_settings.view_transform = "AgX"
    sc.view_settings.exposure = exposicion
    for m in bpy.data.materials:
        _mat_preview(m)
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    mn = Vector([min(p[i] for p in pts) for i in range(3)])
    mx = Vector([max(p[i] for p in pts) for i in range(3)])
    centro = (mn + mx) / 2
    w = sc.world or bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (*lin("232838"), 1)
    bg.inputs[1].default_value = 1.0
    if luces:
        luz("SUN", (-8, -10, 12), "ffc58a", 4.0, mira=(0, 0, 0))
        luz("SUN", (9, 7, 6), "6f9dff", 3.0, mira=(0, 0, 0))
        luz("SUN", (6, -9, 3), "8c93a8", .7, mira=(0, 0, 0))
    if suelo:
        me = bpy.data.meshes.new("_s")
        me.from_pydata([(-80, -80, mn.z - .02), (80, -80, mn.z - .02), (80, 80, mn.z - .02),
                        (-80, 80, mn.z - .02)], [], [(0, 1, 2, 3)])
        mm = bpy.data.materials.new("_suelo")
        mm.use_nodes = True
        b = mm.node_tree.nodes["Principled BSDF"]
        b.inputs["Base Color"].default_value = (*lin("2a2826"), 1)
        b.inputs["Roughness"].default_value = 1
        me.materials.append(mm)
        sc.collection.objects.link(bpy.data.objects.new("_s", me))
    if cam is None:
        d = Vector(vista).normalized()
        c = camara(centro + d * 10, centro, lente)
        bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get()
        coords = [x for p in pts for x in p]
        loc, _ = c.camera_fit_coords(dg, coords)
        c.location = loc + d * (loc - centro).length * .05
    else:
        camara(*cam)
    bpy.ops.render.render(write_still=True)
