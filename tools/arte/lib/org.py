"""Mallas orgánicas para jefes, roturas y efectos (bpy, sin renders).

Se modela en ejes de GODOT (Y arriba, -Z al frente); al crear el objeto se pasa a Blender.
UV en convención Godot (v=0 base en las piezas de efectos).
"""
import math
import os
import random

import bpy
import bmesh
from mathutils import Matrix, Vector, noise

import kit

RAIZ = kit.RAIZ
TAU = math.tau


def V(x=0.0, y=0.0, z=0.0):
    return Vector((x, y, z))


def aB(p):
    return Vector((p[0], -p[2], p[1]))


def reset():
    kit.reset()


class Malla:
    """Acumulador de caras. Cada cara: índices, material, uvs (o None = proyección de caja)."""

    def __init__(self):
        self.v, self.f, self.m, self.uv = [], [], [], []

    def cara(self, idx, mat="m", uv=None):
        self.f.append(list(idx))
        self.m.append(mat)
        self.uv.append(uv)

    def punto(self, p):
        self.v.append(Vector(p))
        return len(self.v) - 1

    def suma(self, otra, M=None, mat=None):
        n = len(self.v)
        self.v += [(M @ p) if M else p.copy() for p in otra.v]
        espejo = M is not None and M.determinant() < 0
        for f, m, uv in zip(otra.f, otra.m, otra.uv):
            f = [i + n for i in f]
            if espejo:
                f, uv = f[::-1], uv[::-1] if uv else None
            self.cara(f, mat or m, uv)
        return self

    def mover(self, M):
        self.v = [M @ p for p in self.v]
        return self

    def tris(self):
        return sum(len(f) - 2 for f in self.f)

    def caja(self):
        mn = Vector([min(p[i] for p in self.v) for i in range(3)])
        mx = Vector([max(p[i] for p in self.v) for i in range(3)])
        return mn, mx

    def ajustar(self, mn, mx):
        """Estira la malla para que ocupe exactamente la caja [mn, mx] (conserva medidas del juego)."""
        a, b = self.caja()
        for p in self.v:
            for i in range(3):
                t = (p[i] - a[i]) / max(b[i] - a[i], 1e-6)
                p[i] = mn[i] + t * (mx[i] - mn[i])
        return self


def de_bm(bm, mat="m"):
    s = Malla()
    bm.verts.index_update()
    s.v = [v.co.copy() for v in bm.verts]
    nombres = None
    for f in bm.faces:
        s.cara([v.index for v in f.verts], mat)
    bm.free()
    return s


def a_bm(s):
    bm = bmesh.new()
    vs = [bm.verts.new(p) for p in s.v]
    for f in s.f:
        try:
            bm.faces.new([vs[i] for i in f])
        except ValueError:
            pass
    bm.normal_update()
    return bm


# ------------------------------------------------------------ formas

def curva(pts, t):
    """Catmull-Rom por los puntos dados, t en [0,1]."""
    n = len(pts) - 1
    i = min(int(t * n), n - 1)
    u = t * n - i
    p0, p1, p2, p3 = pts[max(i - 1, 0)], pts[i], pts[i + 1], pts[min(i + 2, n)]
    return .5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u + (-p0 + 3 * p1 - 3 * p2 + p3) * u ** 3)


def tubo(pts, radio, lados=8, tramos=16, mat="m", nudos=0.0, frec=28.0, aplaste=1.0, punta=True, semilla=0,
         cerrado=False):
    """Barrido orgánico: radio(t) con anillos (`nudos`), sección achatada y rugosa. UV: (vuelta, t)."""
    rng = random.Random(semilla)
    pts = [Vector(p) for p in pts]
    s = Malla()
    aros, ref = [], None
    cierra_punta = punta and not cerrado and radio(1.0) < 1e-3
    n_aros = tramos if (cierra_punta or cerrado) else tramos + 1
    for k in range(n_aros):
        t = k / tramos
        p = curva(pts, t)
        d = (curva(pts, min(1.0, t + .01)) - curva(pts, max(0.0, t - .01))).normalized()
        if ref is None:
            ref = d.orthogonal().normalized()
        ref = (ref - d * ref.dot(d)).normalized()
        otro = d.cross(ref)
        r = radio(t) * (1 + nudos * math.sin(t * frec))
        aro = []
        for i in range(lados):
            a = TAU * i / lados
            j = 1 + rng.uniform(-.09, .09)
            aro.append(s.punto(p + (ref * math.cos(a) + otro * math.sin(a) * aplaste) * r * j))
        aros.append(aro)
    total = len(aros) if cerrado else len(aros) - 1
    for k in range(total):
        A, B = aros[k], aros[(k + 1) % len(aros)]
        for i in range(lados):
            j = (i + 1) % lados
            s.cara((A[i], A[j], B[j], B[i]), mat,
                   [(i / lados, k / tramos), ((i + 1) / lados, k / tramos),
                    ((i + 1) / lados, (k + 1) / tramos), (i / lados, (k + 1) / tramos)])
    if not cerrado:
        s.cara(aros[0][::-1], mat)
        if cierra_punta:
            v = s.punto(curva(pts, 1.0))
            A = aros[-1]
            for i in range(lados):
                j = (i + 1) % lados
                s.cara((A[i], A[j], v), mat, [(i / lados, (tramos - 1) / tramos),
                                             ((i + 1) / lados, (tramos - 1) / tramos), ((i + .5) / lados, 1.0)])
        else:
            s.cara(aros[-1], mat)
    return s


def bulto(radio=1.0, sub=2, ruido=.2, semilla=0, escala=(1, 1, 1), mat="m", frec=1.7):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
    off = Vector((semilla * 7.13, semilla * 3.71, semilla * 1.93))
    rng = random.Random(semilla)
    for v in bm.verts:
        k = 1 + ruido * (noise.noise(v.co * frec + off) * 1.6 + rng.uniform(-.35, .35))
        v.co = Vector([v.co[i] * k * radio * escala[i] for i in range(3)])
    return de_bm(bm, mat)


def casco(puntos, mat="m", bisel=0.0, ruido=0.0, semilla=0):
    """Envolvente convexa con bisel: piedras labradas, chapas, gemas."""
    rng = random.Random(semilla)
    bm = bmesh.new()
    for p in puntos:
        bm.verts.new(Vector(p) + Vector([rng.uniform(-ruido, ruido) for _ in range(3)]))
    r = bmesh.ops.convex_hull(bm, input=bm.verts[:])
    sobra = list(set(r["geom_interior"] + r["geom_unused"]))
    bmesh.ops.delete(bm, geom=[e for e in sobra if isinstance(e, bmesh.types.BMVert) and e.is_valid], context="VERTS")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bisel:
        bmesh.ops.bevel(bm, geom=bm.edges[:], affect="EDGES", segments=1, offset=bisel, clamp_overlap=True, profile=.5)
    return de_bm(bm, mat)


def hoja(perfil, grosor, mat="m", filo_mat=None):
    """Cuchilla: perfil [(y, x_lomo, x_filo)] de la base a la punta; nervio levantado y filos curvos."""
    s = Malla()
    anillos = []
    for y, a, b in perfil:
        if abs(b - a) < 1e-4:
            anillos.append([s.punto((a, y, 0))] * 4)
            continue
        m = a + (b - a) * .42
        anillos.append([s.punto((a, y, 0)), s.punto((m, y, grosor)), s.punto((b, y, 0)), s.punto((m, y, -grosor * .8))])
    y0, y1 = perfil[0][0], perfil[-1][0]
    for k in range(len(anillos) - 1):
        A, B = anillos[k], anillos[k + 1]
        v0, v1 = (perfil[k][0] - y0) / (y1 - y0), (perfil[k + 1][0] - y0) / (y1 - y0)
        for i, (u0, u1) in enumerate(((0, .42), (.42, 1), (1, .42), (.42, 0))):
            j = (i + 1) % 4
            idx = [A[i], A[j], B[j], B[i]]
            uv = [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]
            vistos, idx2, uv2 = set(), [], []
            for q, w in zip(idx, uv):
                if q not in vistos:
                    vistos.add(q)
                    idx2.append(q)
                    uv2.append(w)
            if len(idx2) > 2:
                s.cara(idx2[::-1], filo_mat if (filo_mat and i in (1, 2)) else mat, uv2[::-1])
    if len(set(anillos[0])) > 2:
        s.cara(anillos[0], mat)
    if len(set(anillos[-1])) > 2:
        s.cara(anillos[-1][::-1], mat)
    return orientar(s)


def orientar(s):
    """Normales hacia afuera en una malla cerrada (volumen positivo)."""
    vol = 0.0
    for f in s.f:
        a = s.v[f[0]]
        for i in range(1, len(f) - 1):
            vol += a.dot(s.v[f[i]].cross(s.v[f[i + 1]]))
    if vol < 0:
        s.f = [f[::-1] for f in s.f]
        s.uv = [u[::-1] if u else None for u in s.uv]
    return s


def sdf(campo, mn, mx, voxel, tris, mat="m"):
    """Campo SDF (en ejes Godot) -> malla decimada."""
    p = kit.Pieza("_sdf")
    p.sdf(campo, mn, mx, voxel, tris, mat=mat, rot_uv=False)
    s = Malla()
    s.v = list(p.v)
    for f in p.f:
        s.cara(f, mat)
    return orientar(s)


def uv_cilindro(s, y0=None, y1=None):
    """UV = (ángulo/TAU, altura 0..1), como las mallas de efectos del juego."""
    mn, mx = s.caja()
    y0 = mn.y if y0 is None else y0
    y1 = mx.y if y1 is None else y1
    for n, f in enumerate(s.f):
        us = [math.atan2(s.v[i].z, s.v[i].x) / TAU % 1.0 for i in f]
        if max(us) - min(us) > .5:
            us = [u + 1 if u < .5 else u for u in us]
        s.uv[n] = [(u, (s.v[i].y - y0) / max(y1 - y0, 1e-6)) for u, i in zip(us, f)]
    return s


# ------------------------------------------------------------ objetos

class _Horno:
    """Colores de vértice del kit (AO, musgo, desgaste) para materiales del mundo."""


def _colores(me, s):
    h = _Horno()
    h.ao_f = [1.0] * len(s.f)
    h.desg = [.35 if len(f) == 4 else 0.0 for f in s.f]
    col = kit.Pieza._hornear(h, me, None, .5, .35)
    atr = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
    atr.data.foreach_set("color", col)
    me.color_attributes.active_color = atr
    me.color_attributes.render_color_index = 0


def objeto(nombre, s, pos=(0, 0, 0), liso=45, color=False, padre=None):
    """Objeto Blender a partir de una Malla en ejes Godot (origen = `pos`)."""
    me = bpy.data.meshes.new(nombre)
    me.from_pydata([tuple(aB(p)) for p in s.v], [], s.f)
    mats = sorted(set(s.m))
    for m in mats:
        me.materials.append(kit.material(m))
    me.polygons.foreach_set("material_index", [mats.index(m) for m in s.m])
    uvl = me.uv_layers.new(name="UVMap")
    planos = []
    for f, uv in zip(s.f, s.uv):
        if uv is None:  # proyección de caja, 1 unidad = 2 m
            a, b, c = s.v[f[0]], s.v[f[1]], s.v[f[2]]
            n = (b - a).cross(c - a)
            eje = max(range(3), key=lambda i: abs(n[i]))
            i, j = [k for k in range(3) if k != eje]
            uv = [(s.v[q][i] / kit.UV_M, s.v[q][j] / kit.UV_M) for q in f]
        planos += [c for u, v in uv for c in (u, 1.0 - v)]
    uvl.data.foreach_set("uv", planos)
    me.update()
    if liso:
        me.polygons.foreach_set("use_smooth", [True] * len(s.f))
        me.set_sharp_from_angle(angle=math.radians(liso))
    else:
        me.polygons.foreach_set("use_smooth", [False] * len(s.f))
    if color:
        _colores(me, s)
    ob = bpy.data.objects.new(nombre, me)
    bpy.context.scene.collection.objects.link(ob)
    ob.location = aB(pos)
    if padre:
        ob.parent = padre
    if liso:
        wn = ob.modifiers.new("wn", "WEIGHTED_NORMAL")
        wn.keep_sharp = True
    return ob


def exportar(ruta, animado=False):
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=ruta, export_format="GLB", export_yup=True, export_apply=not animado,
        export_materials="EXPORT", export_image_format="NONE", export_vertex_color="ACTIVE",
        export_all_vertex_colors=False, export_animations=animado, export_animation_mode="ACTIONS",
        export_force_sampling=True, export_skins=animado, export_tangents=False, use_selection=False)


def informe(etiqueta, mallas):
    """{nombre: Malla} -> cuenta triángulos y comprueba que no haya caras degeneradas ni UV nulas."""
    total = 0
    for n, s in mallas.items():
        total += s.tris()
        assert all(len(set(f)) == len(f) for f in s.f), n + ": cara repetida"
        mn, mx = s.caja()
        assert all(abs(v) < 1e3 for v in (*mn, *mx)), n
    print(f"{etiqueta}: {len(mallas)} mallas, {total} triángulos "
          f"(mín {min(s.tris() for s in mallas.values())}, máx {max(s.tris() for s in mallas.values())})")
    return total
