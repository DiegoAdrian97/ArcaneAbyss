"""Armas y brazos: ruido, mallas paramétricas, atlas UV propio pintado en numpy, AO de Cycles y GLB.

Convención de trabajo: metros, ejes Blender (Z arriba, +Y = frente de Godot). El GLB sale Y arriba.
Uso: m = arma.Malla(); m.agregar(verts, caras, "cuero", uv=...); obj = m.objeto("nombre");
     arma.pintar(obj, m, {"cuero": fn}, 1024, "fp_nombre"); arma.exportar([obj], ruta)
"""
import math
import os
import tempfile

import bpy
import bmesh
import numpy as np
from mathutils import Vector
from scipy import ndimage
from scipy.spatial import cKDTree

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))


# ---------------------------------------------------------------- color y ruido
def hexc(h):
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)], np.float32)


def mix(a, b, m):
    m = np.asarray(m, np.float32)
    if m.ndim:
        m = m[..., None]
    return a * (1 - m) + b * m


def suave(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def _hash(i, j, k, s):
    h = (i * 374761393 + j * 668265263 + k * 1274126177 + s * 1442695041) & 0xffffffff
    h = ((h ^ (h >> 13)) * 1103515245) & 0xffffffff
    return ((h ^ (h >> 16)) & 0xffff).astype(np.float32) / 65535.0


def ruido(P, escala, semilla=0):
    """Value noise 3D en [0,1]. P (N,3); escala = tamaño de celda en metros (número o por eje)."""
    q = P / np.asarray(escala, np.float32)
    i = np.floor(q).astype(np.int64)
    f = (q - i).astype(np.float32)
    f = f * f * (3 - 2 * f)
    out = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                w = ((f[:, 0] if dx else 1 - f[:, 0]) * (f[:, 1] if dy else 1 - f[:, 1])
                     * (f[:, 2] if dz else 1 - f[:, 2]))
                out = out + w * _hash(i[:, 0] + dx, i[:, 1] + dy, i[:, 2] + dz, semilla)
    return out


def fbm(P, escala, oct=3, semilla=0):
    a, tot, s = 0, 0, 1.0
    for o in range(oct):
        a = a + s * ruido(P, np.asarray(escala) / 2 ** o, semilla + o * 17)
        tot += s
        s *= .5
    return a / tot


def celdas(P, escala, semilla=0):
    """Worley: (F2-F1, id aleatorio de la celda)."""
    q = P / escala
    i = np.floor(q).astype(np.int64)
    f1 = np.full(len(P), 9.0, np.float32)
    f2 = f1.copy()
    cid = np.zeros(len(P), np.float32)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                c = i + (dx, dy, dz)
                p = np.stack([c[:, n] + _hash(c[:, 0], c[:, 1], c[:, 2], semilla + n * 7 + 1) for n in range(3)], 1)
                d = np.linalg.norm(q - p, axis=1).astype(np.float32)
                m = d < f1
                f2 = np.where(m, f1, np.minimum(f2, d))
                cid = np.where(m, _hash(c[:, 0], c[:, 1], c[:, 2], semilla + 99), cid)
                f1 = np.minimum(f1, d)
    return f2 - f1, cid


def dist_segmentos(P, segs):
    """Distancia mínima a una lista de segmentos [(a, b), ...] y la longitud acumulada del pie."""
    mejor = np.full(len(P), 9.0, np.float32)
    largo = np.zeros(len(P), np.float32)
    acum = 0.0
    for a, b in segs:
        a, b = np.asarray(a, np.float32), np.asarray(b, np.float32)
        d = b - a
        L2 = float(d @ d) + 1e-12
        t = np.clip((P - a) @ d / L2, 0, 1)
        e = np.linalg.norm(P - a - t[:, None] * d, axis=1)
        m = e < mejor
        mejor = np.where(m, e, mejor)
        largo = np.where(m, acum + t * math.sqrt(L2), largo)
        acum += math.sqrt(L2)
    return mejor, largo


def puntadas(P, segs, paso=.0045, ancho=.0008, lleno=.68):
    """Máscara [0,1] de puntadas siguiendo polilíneas 3D (bulto redondeado por puntada)."""
    d, s = dist_segmentos(P, segs)
    f = (s / paso) % 1.0
    largo = np.clip(1 - ((f - lleno / 2) / (lleno / 2)) ** 2, 0, 1)
    return np.clip(1 - (d / ancho) ** 2, 0, 1) * np.sqrt(largo)


# ---------------------------------------------------------------- mallas
class Malla:
    """Acumula partes: vértices, caras, UV en metros, material de pintura y atributos por vértice."""

    def __init__(self):
        self.v, self.f, self.uv, self.kind, self.attr, self.w, self.liso = [], [], [], [], [], [], []
        self.g, self.grupo = [], ""  # grupo de cada cara: un objeto (nodo) por grupo

    def agregar(self, verts, caras, kind, uv=None, attr=None, pesos=None, liso=True):
        """uv: lista por cara de [(u,v)...] en metros (None = proyección de caja).
        attr: (nv, 2) coordenadas paramétricas que recibe el pintor. pesos: lista {hueso: w} por vértice."""
        verts = np.asarray(verts, float)
        base = len(self.v)
        self.v.extend(verts)
        self.attr.extend(np.asarray(attr, float) if attr is not None else np.zeros((len(verts), 2)))
        if isinstance(pesos, dict):
            pesos = [pesos] * len(verts)
        self.w.extend(pesos or [{}] * len(verts))
        for i, c in enumerate(caras):
            if uv is None:
                p = verts[list(c)]
                n = np.cross(p[1] - p[0], p[-1] - p[0])
                ax = int(np.argmax(np.abs(n)))
                o = [a for a in range(3) if a != ax]
                sg = 1 if n[ax] > 0 else -1
                uvc = [(float(q[o[0]]) * sg + ax * 3 + sg, float(q[o[1]])) for q in p]
            else:
                uvc = uv[i]
            self.f.append([base + j for j in c])
            self.uv.append([tuple(x) for x in uvc])
            self.kind.append(kind)
            self.liso.append(liso)
            self.g.append(self.grupo)

    def rejilla(self, fn, nu, nv, kind, cerrado_u=False, pesos=None, liso=True, voltear=False,
                medidas=None):
        """Superficie paramétrica fn(u, v) -> xyz con u,v en [0,1]. attr = (u, v)."""
        us = np.linspace(0, 1, nu + 1)
        vs = np.linspace(0, 1, nv + 1)
        cols = nu if cerrado_u else nu + 1
        V = np.array([[fn(us[i], v) for i in range(cols)] for v in vs], float)
        A = [(us[i], v) for v in vs for i in range(cols)]
        lu = medidas[0] if medidas else float(np.linalg.norm(np.diff(V[len(vs) // 2], axis=0), axis=1).sum())
        lv = medidas[1] if medidas else float(np.linalg.norm(np.diff(V[:, cols // 2], axis=0), axis=1).sum())
        caras, uvs = [], []
        ou, ov = len(self.f) * .37 % 7, len(self.f) * .11 % 5
        for k in range(nv):
            for i in range(nu):
                j = (i + 1) % cols
                c = [k * cols + i, k * cols + j, (k + 1) * cols + j, (k + 1) * cols + i]
                u = [(us[i], vs[k]), (us[i + 1], vs[k]), (us[i + 1], vs[k + 1]), (us[i], vs[k + 1])]
                if voltear:
                    c, u = c[::-1], u[::-1]
                caras.append(c)
                uvs.append([(10 + ou + a * lu, 10 + ov + b * lv) for a, b in u])
        P = V.reshape(-1, 3)
        if callable(pesos):
            pesos = [pesos(p) for p in P]
        self.agregar(P, caras, kind, uvs, A, pesos, liso)

    def placa(self, fn, nu, nv, grosor, kind, pesos=None, liso=True):
        """Lámina con espesor: fn(u, v, capa) con capa 1 = exterior, 0 = interior. Cierra los bordes."""
        self.rejilla(lambda u, v: fn(u, v, 1), nu, nv, kind, pesos=pesos, liso=liso)
        self.rejilla(lambda u, v: fn(u, v, 0), nu, nv, kind, pesos=pesos, liso=liso, voltear=True)
        bordes = [(lambda s: (s, 0), nu, True), (lambda s: (1, s), nv, True),
                  (lambda s: (1 - s, 1), nu, True), (lambda s: (0, 1 - s), nv, True)]
        for par, n, _ in bordes:
            self.rejilla(lambda a, b: fn(*par(a), b), n, 1, kind, pesos=pesos, liso=False,
                         medidas=(None or _largo(lambda s: fn(*par(s), 1)), grosor))

    def domo(self, centro, eje, r, alto, kind, seg=8, pesos=None):
        e = Vector(eje).normalized()
        x = e.orthogonal().normalized()
        y = e.cross(x)
        c = Vector(centro)

        def fn(u, v):
            a = u * math.tau
            rr = r * math.cos(v * math.pi / 2 * .93)
            return c + (x * math.cos(a) + y * math.sin(a)) * rr + e * (alto * math.sin(v * math.pi / 2))
        self.rejilla(fn, seg, 2, kind, cerrado_u=True, pesos=pesos)

    def tubo(self, pts, radio, kind, seg=6, cerrado=False, pesos=None, aplana=1.0, normal=None, liso=True):
        """Barrido elíptico. radio número o lista. aplana = relación de eje menor (correas)."""
        P = [Vector(p) for p in pts]
        n = len(P)
        R = radio if isinstance(radio, (list, tuple, np.ndarray)) else [radio] * n
        marcos, ref = [], None
        for i, p in enumerate(P):
            a = P[(i - 1) % n] if cerrado or i else p
            b = P[(i + 1) % n] if cerrado or i < n - 1 else p
            d = (b - a).normalized()
            if normal:
                ref = Vector(normal(i))
            elif ref is None:
                ref = d.orthogonal()
            ref = (ref - d * ref.dot(d)).normalized()
            marcos.append((ref.copy(), d.cross(ref)))
        if cerrado:
            P, marcos, R = P + P[:1], marcos + marcos[:1], list(R) + [R[0]]
            n += 1

        def fn(u, v):
            i = int(round(v * (n - 1)))
            a = u * math.tau
            x, y = marcos[i]
            return P[i] + x * (math.cos(a) * R[i] * aplana) + y * (math.sin(a) * R[i])
        self.rejilla(fn, seg, n - 1, kind, cerrado_u=True, pesos=pesos, liso=liso)

    def tris(self):
        return sum(len(f) - 2 for f in self.f)

    def objeto(self, nombre, desplaz=(0, 0, 0), espejo=False, sharp=50):
        sg = -1 if espejo else 1
        d = np.asarray(desplaz, float)
        V = [(p[0] * sg + d[0], p[1] + d[1], p[2] + d[2]) for p in self.v]
        F = [f[::-1] for f in self.f] if espejo else self.f
        me = bpy.data.meshes.new(nombre)
        me.from_pydata(V, [], F)
        me.polygons.foreach_set("use_smooth", self.liso)
        uvl = me.uv_layers.new(name="UVMap")
        uvl.data.foreach_set("uv", [float(c) for u in self.uv for p in (u[::-1] if espejo else u) for c in p])
        me.update()
        me.set_sharp_from_angle(angle=math.radians(sharp))
        ob = bpy.data.objects.new(nombre, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


def _largo(f, n=12):
    p = [np.asarray(f(i / n)) for i in range(n + 1)]
    return float(sum(np.linalg.norm(b - a) for a, b in zip(p, p[1:])))


# ---------------------------------------------------------------- UV
def empaquetar(obj, m, margen=.004):
    """Normaliza la densidad (UV ya en metros) y empaqueta las islas en [0,1]; actualiza m.uv."""
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.context.scene.tool_settings.use_uv_select_sync = True
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.pack_islands(rotate=True, rotate_method="CARDINAL", margin_method="FRACTION", margin=margen,
                            shape_method="CONCAVE")
    bpy.ops.object.mode_set(mode="OBJECT")
    buf = np.zeros(len(obj.data.loops) * 2, np.float32)
    obj.data.uv_layers[0].data.foreach_get("uv", buf)
    i = 0
    for k, f in enumerate(m.f):
        m.uv[k] = [tuple(buf[2 * (i + j):2 * (i + j) + 2]) for j in range(len(f))]
        i += len(f)


# ---------------------------------------------------------------- texeles
class Texeles:
    """Rasteriza la malla en su atlas: posición, normal suave, tangente, atributo y cara por texel."""

    def __init__(self, obj, m, size):
        self.size = size
        me = obj.data
        cn = np.zeros(len(me.loops) * 3, np.float32)
        me.corner_normals.foreach_get("vector", cn)
        cn = cn.reshape(-1, 3)
        V = np.array([v.co for v in me.vertices], np.float32)
        A = np.array(m.attr, np.float32)
        P = np.zeros((size, size, 3), np.float32)
        N, T, B = P.copy(), P.copy(), P.copy()
        At = np.zeros((size, size, 2), np.float32)
        fid = np.full((size, size), -1, np.int32)
        li = 0
        for k, f in enumerate(m.f):
            uv = np.array(m.uv[k], np.float32) * size - .5
            nl = cn[li:li + len(f)]
            li += len(f)
            for j in range(1, len(f) - 1):
                idx = (0, j, j + 1)
                a, b, c = uv[list(idx)]
                x0, y0 = np.maximum(np.floor(np.minimum(np.minimum(a, b), c)).astype(int) - 1, 0)
                x1, y1 = np.minimum(np.ceil(np.maximum(np.maximum(a, b), c)).astype(int) + 1, size - 1)
                e1, e2 = b - a, c - a
                det = e1[0] * e2[1] - e2[0] * e1[1]
                if abs(det) < 1e-9 or x1 < x0 or y1 < y0:
                    continue
                xs, ys = np.meshgrid(np.arange(x0, x1 + 1, dtype=np.float32) - a[0],
                                     np.arange(y0, y1 + 1, dtype=np.float32) - a[1])
                w1 = (xs * e2[1] - ys * e2[0]) / det
                w2 = (ys * e1[0] - xs * e1[1]) / det
                w0 = 1 - w1 - w2
                tol = -.02
                inn = (w0 >= tol) & (w1 >= tol) & (w2 >= tol)
                yy, xx = np.nonzero(inn)
                if not len(yy):
                    continue
                W = np.stack([w0[inn], w1[inn], w2[inn]], 1)
                yy, xx = yy + y0, xx + x0
                vi = [f[i] for i in idx]
                P[yy, xx] = W @ V[vi]
                N[yy, xx] = W @ nl[list(idx)]
                At[yy, xx] = W @ A[vi]
                dp1, dp2 = V[vi[1]] - V[vi[0]], V[vi[2]] - V[vi[0]]
                T[yy, xx] = (dp1 * e2[1] - dp2 * e1[1]) / det
                B[yy, xx] = (dp2 * e1[0] - dp1 * e2[0]) / det
                fid[yy, xx] = k
        self.mask = fid >= 0
        ys, xs = np.nonzero(self.mask)
        self.ys, self.xs = ys, xs
        self.P, self.A, self.fid = P[ys, xs], At[ys, xs], fid[ys, xs]
        n = N[ys, xs]
        self.N = n / (np.linalg.norm(n, axis=1, keepdims=True) + 1e-9)
        t = T[ys, xs]
        t -= self.N * (t * self.N).sum(1, keepdims=True)
        self.T = t / (np.linalg.norm(t, axis=1, keepdims=True) + 1e-9)
        b = np.cross(self.N, self.T)
        sg = np.sign((b * B[ys, xs]).sum(1, keepdims=True))
        self.B = b * np.where(sg == 0, 1, sg)
        self.kind = np.array(m.kind)[self.fid]
        kinds = sorted(set(m.kind))
        self.kinds = kinds
        _, ind = ndimage.distance_transform_edt(~self.mask, return_indices=True)
        self._pad = (ind[0], ind[1])

    def imagen(self, valores):
        """Vuelve un array por texel a imagen con relleno de borde (fila 0 = v 0)."""
        out = np.zeros((self.size, self.size) + valores.shape[1:], np.float32)
        out[self.ys, self.xs] = valores
        return out[self._pad]

    def normal_de_altura(self, h):
        """Normal tangente OpenGL a partir de la altura (m) por texel."""
        H = self.imagen(h)
        Pi = self.imagen(self.P)
        ys, xs, s = self.ys, self.xs, self.size

        def deriv(dy, dx, eje):
            ya, yb = np.clip(ys + dy, 0, s - 1), np.clip(ys - dy, 0, s - 1)
            xa, xb = np.clip(xs + dx, 0, s - 1), np.clip(xs - dx, 0, s - 1)
            d = Pi[ya, xa] - Pi[yb, xb]
            dist = np.linalg.norm(d, axis=1)
            paso = (d * eje).sum(1)
            ok = (dist < .006) & (np.abs(paso) > 2e-5)
            return np.where(ok, (H[ya, xa] - H[yb, xb]) / np.where(ok, paso, 1), 0)
        du = deriv(0, 1, self.T)
        dv = deriv(1, 0, self.B)
        n = np.stack([-du, -dv, np.ones_like(du)], 1)
        n[:, :2] = np.clip(n[:, :2], -1.6, 1.6)
        return n / np.linalg.norm(n, axis=1, keepdims=True)


def dist_aristas(obj, P, angulo=32, paso=.0015, lejos=.05):
    """Distancia de cada texel a la arista viva convexa / cóncava más cercana."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.normal_update()
    conv, conc = [], []
    for e in bm.edges:
        if len(e.link_faces) != 2:
            continue
        ang = e.calc_face_angle_signed(0)
        if abs(ang) < math.radians(angulo):
            continue
        a, b = e.verts[0].co, e.verts[1].co
        n = max(2, int((b - a).length / paso) + 1)
        (conv if ang > 0 else conc).extend(a.lerp(b, i / (n - 1))[:] for i in range(n))
    bm.free()
    out = []
    for pts in (conv, conc):
        if pts:
            out.append(cKDTree(np.array(pts)).query(P, distance_upper_bound=lejos, workers=-1)[0])
            out[-1] = np.minimum(out[-1], lejos).astype(np.float32)
        else:
            out.append(np.full(len(P), lejos, np.float32))
    return out


def hornear_ao(objs, size, muestras=24, dist=.05):
    """AO de Cycles sobre los atlas de los objetos dados; devuelve lista de arrays (size,size)."""
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = muestras
    w = sc.world or bpy.data.worlds.new("w")
    sc.world = w
    w.light_settings.distance = dist
    res = []
    for ob in objs:
        img = bpy.data.images.new("_ao", size, size, float_buffer=True)
        mat = bpy.data.materials.new("_ao")
        mat.use_nodes = True
        nt = mat.node_tree
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = img
        nt.nodes.active = t
        viejos = list(ob.data.materials)
        idx = np.zeros(len(ob.data.polygons), np.int32)
        ob.data.polygons.foreach_get("material_index", idx)
        ob.data.materials.clear()
        ob.data.materials.append(mat)
        bpy.ops.object.select_all(action="DESELECT")
        ob.select_set(True)
        bpy.context.view_layer.objects.active = ob
        bpy.ops.object.bake(type="AO", margin=8)
        buf = np.zeros(size * size * 4, np.float32)
        img.pixels.foreach_get(buf)
        res.append(buf.reshape(size, size, 4)[..., 0].copy())
        ob.data.materials.clear()
        for v in viejos:
            ob.data.materials.append(v)
        ob.data.polygons.foreach_set("material_index", idx)
        bpy.data.materials.remove(mat)
        bpy.data.images.remove(img)
    return res


def _guardar(arr, nombre, color):
    h, w = arr.shape[:2]
    img = bpy.data.images.new(nombre, w, h, alpha=False)
    if not color:
        img.colorspace_settings.name = "Non-Color"
    rgba = np.ones((h, w, 4), np.float32)
    rgba[..., :3] = np.clip(arr, 0, 1)
    img.pixels.foreach_set(rgba.ravel())
    ruta = os.path.join(tempfile.gettempdir(), "arma_tex", nombre + ".png")
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    img.filepath_raw = ruta
    img.file_format = "PNG"
    img.save()
    img.pack()
    return img


def pintar(obj, m, pintores, size, nombre, ao_size=None, emisivos=()):
    """pintores[kind](ctx) -> dict(c=(N,3) sRGB, r, m, h metros, e=(N,3) opcional).
    ctx: P, N, A (paramétricas), ao, borde (dist arista convexa), hueco (dist cóncava), m (máscara).
    Devuelve materiales: [base] + uno por cada (kind, nombre_material, fuerza) de emisivos."""
    tx = Texeles(obj, m, size)
    ao_img = hornear_ao([obj], ao_size or size // 2)[0]
    f = size // ao_img.shape[0]
    ao_img = ndimage.zoom(ndimage.gaussian_filter(ao_img, .8), f, order=1)
    ao = ao_img[tx.ys, tx.xs]
    borde, hueco = dist_aristas(obj, tx.P)
    n = len(tx.P)
    C = np.zeros((n, 3), np.float32)
    R, M, H = (np.zeros(n, np.float32) for _ in range(3))
    E = np.zeros((n, 3), np.float32)
    for kind in tx.kinds:
        sel = tx.kind == kind
        if not sel.any():
            continue
        ctx = dict(P=tx.P[sel], N=tx.N[sel], A=tx.A[sel], ao=ao[sel], borde=borde[sel], hueco=hueco[sel])
        o = pintores[kind](ctx)
        k = int(sel.sum())
        C[sel] = o["c"]
        R[sel] = np.broadcast_to(o["r"], k)
        M[sel] = np.broadcast_to(o["m"], k)
        H[sel] = np.broadcast_to(o.get("h", 0.0), k)
        if "e" in o:
            E[sel] = o["e"]
    nor = tx.normal_de_altura(H)
    imgs = dict(
        albedo=_guardar(tx.imagen(C), nombre + "_albedo", True),
        normal=_guardar(tx.imagen(nor) * .5 + .5, nombre + "_normal", False),
        orm=_guardar(tx.imagen(np.stack([ao, R, M], 1)), nombre + "_orm", False))
    if E.any():
        imgs["emis"] = _guardar(tx.imagen(E), nombre + "_emisivo", True)
    mats = [material(nombre, imgs)]
    for kind, mname, fuerza in emisivos:
        mats.append(material(mname, imgs, fuerza))
    obj.data.materials.clear()
    for mt in mats:
        obj.data.materials.append(mt)
    slot = {kind: i + 1 for i, (kind, _, _) in enumerate(emisivos)}
    obj.data.polygons.foreach_set("material_index", [slot.get(k, 0) for k in m.kind])
    return mats


def _gltf_occlusion():
    g = bpy.data.node_groups.get("glTF Material Output")
    if not g:
        g = bpy.data.node_groups.new("glTF Material Output", "ShaderNodeTree")
        g.interface.new_socket("Occlusion", in_out="INPUT", socket_type="NodeSocketFloat")
    return g


def material(nombre, imgs, emision=0.0):
    m = bpy.data.materials.new(nombre)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    L = nt.links.new

    def tex(k):
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = imgs[k]
        return t
    L(tex("albedo").outputs[0], bsdf.inputs["Base Color"])
    sep = nt.nodes.new("ShaderNodeSeparateColor")
    L(tex("orm").outputs[0], sep.inputs[0])
    L(sep.outputs[1], bsdf.inputs["Roughness"])
    L(sep.outputs[2], bsdf.inputs["Metallic"])
    gr = nt.nodes.new("ShaderNodeGroup")
    gr.node_tree = _gltf_occlusion()
    L(sep.outputs[0], gr.inputs[0])
    nm = nt.nodes.new("ShaderNodeNormalMap")
    L(tex("normal").outputs[0], nm.inputs["Color"])
    L(nm.outputs[0], bsdf.inputs["Normal"])
    if emision and "emis" in imgs:
        L(tex("emis").outputs[0], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = emision
    return m


def exportar(objs, ruta, animaciones=False, modo="ACTIONS", imagenes="AUTO"):
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        for x in (o, *o.children_recursive):
            x.hide_set(False)
            x.select_set(True)
    kw = dict(filepath=ruta, export_format="GLB", use_selection=True, export_yup=True,
              export_materials="EXPORT", export_extras=False, export_animations=animaciones,
              export_apply=not animaciones, export_image_format=imagenes, export_vertex_color="NONE",
              export_tangents=True)
    if animaciones:
        kw.update(export_animation_mode=modo, export_force_sampling=True,
                  export_optimize_animation_size=False, export_anim_slide_to_zero=True)
    bpy.ops.export_scene.gltf(**kw)
    return ruta


def vacio(nombre, pos, padre=None, rot=None):
    e = bpy.data.objects.new(nombre, None)
    e.empty_display_size = .02
    bpy.context.scene.collection.objects.link(e)
    e.location = pos
    if rot:
        e.rotation_euler = rot
    if padre:
        e.parent = padre
    return e
