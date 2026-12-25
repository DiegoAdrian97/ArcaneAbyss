"""Anillos que se ven en el anular en primera persona. Los exporta brazos.py (o solo: python tools/arte/anillos.py).

Sale assets/models/fp/anillos.glb: agujero sobre +Y de Godot, adorno hacia +Z de Godot, radio interior 10 mm,
materiales `metal` y `gema` (la parte que lleva el color del elemento). Aquí en Blender: agujero +Z, adorno -Y.
"""
import math
import os

import bpy
import numpy as np
from mathutils import Matrix, Vector

SALIDA = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../assets/models/fp/anillos.glb"))
R = 0.010
TAU = math.tau


class Obra:
    def __init__(self):
        self.v, self.f, self.m = [], [], []

    def malla(self, P, mat, cu=True, cv=False):
        """P[j][i]: rejilla de puntos; cu/cv cierran cada dirección."""
        base, nv, nu = len(self.v), len(P), len(P[0])
        self.v += [tuple(p) for fila in P for p in fila]
        for j in range(nv if cv else nv - 1):
            for i in range(nu if cu else nu - 1):
                a, b = j * nu + i, j * nu + (i + 1) % nu
                c, d = ((j + 1) % nv) * nu + (i + 1) % nu, ((j + 1) % nv) * nu + i
                self.f.append([base + a, base + b, base + c, base + d])
                self.m.append(mat)

    def banda(self, perfil, n=48, mat=0, mod=None):
        """Revolución de un perfil cerrado [(radio, z)] en torno al agujero."""
        P = []
        for r, z in perfil:
            fila = []
            for i in range(n):
                a = i / n * TAU
                k = mod(a, r, z) if mod else 0
                fila.append(((r + k) * math.cos(a), (r + k) * math.sin(a), z))
            P.append(fila)
        self.malla(P, mat, cv=True)

    def tubo(self, pts, radios, mat=0, seg=6, cerrado=False):
        P = [Vector(p) for p in pts]
        n = len(P)
        ref, filas = None, []
        for i, p in enumerate(P):
            d = (P[(i + 1) % n if cerrado else min(i + 1, n - 1)] - P[i - 1 if cerrado or i else 0]).normalized()
            ref = d.orthogonal() if ref is None else ref
            ref = (ref - d * ref.dot(d)).normalized()
            y = d.cross(ref)
            r = radios[i] if isinstance(radios, (list, tuple)) else radios
            filas.append([p + (ref * math.cos(k / seg * TAU) + y * math.sin(k / seg * TAU)) * r for k in range(seg)])
        self.malla(filas, mat, cv=cerrado)

    def domo(self, c, eje, r, alto, mat=0, seg=8, filas=3):
        e = Vector(eje).normalized()
        x = e.orthogonal().normalized()
        y = e.cross(x)
        c = Vector(c)
        self.malla([[c + (x * math.cos(i / seg * TAU) + y * math.sin(i / seg * TAU)) * (r * math.cos(j / filas * 1.5))
                     + e * (alto * math.sin(j / filas * 1.5)) for i in range(seg)] for j in range(filas + 1)], mat)

    def objeto(self, nombre, mats):
        me = bpy.data.meshes.new(nombre)
        me.from_pydata(self.v, [], self.f)
        for m in mats:
            me.materials.append(m)
        me.polygons.foreach_set("material_index", self.m)
        me.polygons.foreach_set("use_smooth", [True] * len(self.f))
        me.set_sharp_from_angle(angle=math.radians(38))
        import bmesh
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me)
        bm.free()
        ob = bpy.data.objects.new(nombre, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


def perfil_liso(ancho=0.0021, alto=0.0017, filete=True):
    """Media caña con los dos cantos realzados."""
    a = ancho
    p = [(R, -a), (R, a), (R + alto * .8, a)]
    if filete:
        p += [(R + alto, a * .78), (R + alto * .62, a * .58), (R + alto * .9, a * .35), (R + alto * 1.05, 0),
              (R + alto * .9, -a * .35), (R + alto * .62, -a * .58), (R + alto, -a * .78)]
    else:
        p += [(R + alto, a * .5), (R + alto, -a * .5)]
    return p + [(R + alto * .8, -a)]


def aro():
    o = Obra()
    o.banda(perfil_liso(0.0026, 0.0018), 40)
    return o


def aro_gema():
    o = Obra()
    o.banda(perfil_liso(0.0019, 0.0015), 32)
    c = Vector((0, -(R + 0.0024), 0))
    # engaste y piedra facetada
    o.banda_en = None
    n = 8
    anillo = lambda r, y: [c + Vector((r * math.cos(i / n * TAU), -y, r * math.sin(i / n * TAU))) for i in range(n)]
    o.malla([anillo(.0022, -.0012), anillo(.0036, .0006), anillo(.0032, .0010)], 0)
    g = Obra()
    g.malla([anillo(.0031, .0008), anillo(.0030, .0022), anillo(.0017, .0036), anillo(.0001, .0038)], 1)
    base = len(o.v)
    o.v += g.v
    o.f += [[base + i for i in f] for f in g.f]
    o.m += g.m
    o.planas = len(g.f)
    for k in range(4):  # garras
        a = (k + .5) / 4 * TAU
        d = Vector((math.cos(a), 0, math.sin(a)))
        pts = [c + d * .0028 + Vector((0, .0002, 0)), c + d * .0037 + Vector((0, -.0015, 0)), c + d * .0027 + Vector((0, -.0029, 0))]
        o.tubo(pts, [.0008, .00065, .00045], 0, seg=5)
    return o


def aro_sello():
    o = Obra()

    def hombros(a, r, z):
        k = max(0.0, math.cos(a + math.pi / 2)) ** 6
        return (r - R) * k * .5
    o.banda(perfil_liso(0.0030, 0.0016, False), 36, mod=hombros)
    y0, y1 = -(R + .0012), -(R + .0031)
    n = 24

    def ovalo(k, y):
        return [Vector((.0052 * k * math.copysign(abs(math.cos(i / n * TAU)) ** .7, math.cos(i / n * TAU)), y,
                        .0044 * k * math.copysign(abs(math.sin(i / n * TAU)) ** .7, math.sin(i / n * TAU)))) for i in range(n)]
    o.malla([ovalo(.82, y0 + .0004), ovalo(1.0, y1 + .0006), ovalo(.94, y1), ovalo(.80, y1),
             ovalo(.74, y1 + .0005), ovalo(.01, y1 + .0005)], 0)
    # grabado: una moneda con tres trazos (el usurero)
    y = y1 + .0003
    o.tubo([(.0024 * math.cos(i / 16 * TAU), y, .0024 * math.sin(i / 16 * TAU)) for i in range(16)], .0004, 0, 4, True)
    for x in (-.0011, 0, .0011):
        o.tubo([(x, y, -.0013), (x, y, .0013)], .00034, 0, 4)
    o.domo((0, y, 0), (0, -1, 0), .0007, .0007, 1, 8, 2)
    return o


def aro_puas():
    o = Obra()
    o.banda(perfil_liso(0.0022, 0.0017, False), 40)
    for k in range(9):
        a = -math.pi / 2 + (k - 4) * .42
        d = Vector((math.cos(a), math.sin(a), 0))
        largo = .0036 - abs(k - 4) * .00028
        o.tubo([d * (R + .0012), d * (R + .0017 + largo * .55)], [.00115, .00055], 0, 6)
        o.tubo([d * (R + .0017 + largo * .55), d * (R + .0017 + largo)], [.00055, .00004], 1, 6)
    return o


def aro_serpiente():
    o = Obra()
    n = 80
    vueltas = 2.2
    pts, rad = [], []
    for i in range(n):
        t = i / (n - 1)
        a = -math.pi / 2 + (t - 1) * vueltas * TAU
        r = .00045 + .00085 * min(1, t * 2.4) - .0002 * max(0, (t - .9) / .1)
        pts.append(((R + r) * math.cos(a), (R + r) * math.sin(a), -.0031 + .0056 * t))
        rad.append(r * (1 + .09 * (i % 2)))
    o.tubo(pts, rad, 0, 5)
    fin = Vector(pts[-1])
    tang = (fin - Vector(pts[-3])).normalized()
    fuera = Vector((fin.x, fin.y, 0)).normalized()
    lado = tang.cross(fuera).normalized()
    cab = [fin - tang * .0004, fin + tang * .0013 + fuera * .0005, fin + tang * .0030 + fuera * .0006,
           fin + tang * .0044 + fuera * .0004]
    o.tubo(cab, [.0010, .0018, .0013, .0002], 0, 8)
    for s in (-1, 1):
        o.domo(fin + tang * .0019 + lado * s * .0011 + fuera * .0016, fuera + lado * s * .5, .00058, .0006, 1, 6, 2)
    return o


def aro_bobina():
    o = Obra()
    o.banda([(R, -.0024), (R, .0024), (R + .0005, .0024), (R + .0005, -.0024)], 24)
    for s in (-1, 1):  # bridas
        o.banda([(R, s * .0022), (R + .0022, s * .0026), (R, s * .0031)], 24)
    n, v = 68, 13
    pts = []
    for i in range(n):
        a = i / n * TAU
        b = a * v
        r = R + .00115 + .00072 * math.cos(b)
        pts.append((r * math.cos(a), r * math.sin(a), .0016 * math.sin(b)))
    o.tubo(pts, .00048, 1, 3, True)
    return o


def aro_hilo():
    o = Obra()
    o.banda(perfil_liso(0.0019, 0.0015), 24)
    n = 24
    o.tubo([((R + .00175) * math.cos(i / n * TAU), (R + .00175) * math.sin(i / n * TAU), .0002 * math.sin(i * .9))
            for i in range(n)], .00048, 1, 5, True)
    y = -(R + .0021)
    o.domo((.0004, y + .0006, 0), (0, -1, 0), .0011, .0010, 1, 8, 2)  # nudo
    for x, largo in ((-.0006, .0085), (.0012, .0062)):
        pts = [(x * .3, y, 0), (x, y - .0014, -.0012), (x * 1.7, y - .0010, -.0036), (x * 2.2, y - .0002, -largo)]
        o.tubo(pts, [.00046, .00044, .00040, .00030], 1, 4)
    return o


NOMBRES = ("aro", "aro_gema", "aro_sello", "aro_puas", "aro_serpiente", "aro_bobina", "aro_hilo")


def material(nombre, color, rug, metal):
    m = bpy.data.materials.new(nombre)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Roughness"].default_value = rug
    b.inputs["Metallic"].default_value = metal
    return m


def crear():
    mats = [material("metal", (.55, .40, .17), .32, 1.0), material("gema", (.05, .35, .6), .12, 0.0)]
    obs = []
    for n in NOMBRES:
        o = globals()[n]()
        ob = o.objeto(n, mats)
        if getattr(o, "planas", 0):  # piedra: facetas planas
            for p in ob.data.polygons:
                if p.material_index == 1:
                    p.use_smooth = False
        t = sum(len(p.vertices) - 2 for p in ob.data.polygons)
        assert t <= 900, (n, t)
        print("tris", n, t)
        obs.append(ob)
    return obs


def exportar():
    obs = crear()
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=SALIDA, export_format="GLB", use_selection=True, export_yup=True,
                              export_animations=False, export_tangents=False)
    for o in obs:
        o.hide_render = True


def probar(rig, rotulo, radio, foto, d=0.022):
    """Pone cada anillo en el anular derecho (pose actual) y lo fotografía: para la hoja de brazos.py."""
    bpy.context.view_layer.update()
    pb = rig.pose.bones["anular_1.r"]
    M = rig.matrix_world @ pb.matrix
    y = M.col[1].to_3d().normalized()
    dorso = -M.col[2].to_3d().normalized()  # el eje Z del hueso mira a la palma
    dorso = (dorso - y * dorso.dot(y)).normalized()
    pos = M.translation + y * d
    lado = y.cross(dorso)
    rutas = []
    for n in NOMBRES:
        ob = bpy.data.objects[n]
        ob.hide_render = False
        T = Matrix((lado, -dorso, y)).transposed().to_4x4()
        T.translation = pos
        ob.matrix_world = T @ Matrix.Diagonal((radio / R,) * 3 + (1,))
        rutas.append((f"{n} / {rotulo}", foto(f"an_{rotulo}_{n}", pos + dorso * .085 - y * .06 + lado * .045, pos, 32, (300, 300))))
        ob.hide_render = True
    return rutas


if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    exportar()
