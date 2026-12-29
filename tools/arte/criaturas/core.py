"""Ensamblado: SDF -> malla baja -> UV -> pesos -> texturas -> GLB + JSON (animaciones/sockets) + preview."""
import json
import math
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "../../.."))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "../personajes"))

import bpy
import cv2
import numpy as np
from mathutils import Matrix, Quaternion, Vector

import paint
import sdf

OUT = f"{ROOT}/assets/models/chars"
PREV = "/home/claude/prev/criaturas"
TMP = "/tmp/criaturas"


class Creature:
    def __init__(self, cid, tex=1024, emis=4.0):
        self.id, self.tex, self.emis_energy = cid, tex, emis
        self.bodies, self.sheets, self.mats = [], [], {}
        self.outward = False                     # True: caras hacia afuera (marching_cubes las da al revés)
        self.J = self.extra = self.bones = None  # humanoide: J+extra; libre: bones {n:(padre, cabeza, cola)}
        self.clips = None                        # fn(rig) -> clips
        self.mouth, self.centre, self.core, self.core_bone = (0, -0.3, 1.5), (0, 0, 1.0), None, "chest"
        self.hands = ("handslot.r", "handslot.l")
        self.veil = None                         # opacidad de las telas etéreas
        self.variant_of = None
        self.attach = {}                         # nodo rígido suelto: nombre -> (hueso, pivote)
        self.offset = (0, 0, 0)                  # se resta al exportar (origen en el aire)
        self.light = None                        # color de la luz del núcleo (hex)
        self.tint = None                         # emisivo en grises teñido desde el material (hex)
        self.anims_of = None                     # variantes: comparten la AnimationLibrary del base
        # cuerpo nuevo: variantes {nombre: {mats, muestra, oculta}} y nodos apagados en la base
        self.variantes, self.apagados, self.propio = {}, [], False

    def body(self, *a, **kw):
        b = sdf.Body(*a, **kw)
        self.bodies.append(b)
        return b

    def sheet(self, *s):
        for x in s:
            self.sheets.extend(x if isinstance(x, list) else [x])


# ------------------------------------------------------------------ geometría
def new_obj(name, V, F):
    me = bpy.data.meshes.new(name)
    me.from_pydata(np.asarray(V).tolist(), [], [list(map(int, f)) for f in F])
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def tri_count(F):
    return sum(len(f) - 2 for f in F)


def decimate(V, F, tris):
    ob = new_obj("d", V, F)
    mod = ob.modifiers.new("d", "DECIMATE")
    mod.ratio = min(1.0, tris / max(1, tri_count(F)))
    mod.use_collapse_triangulate = True
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    V2 = np.zeros(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", V2)
    F2 = np.zeros(len(me.polygons) * 3, np.int32)
    me.polygons.foreach_get("vertices", F2)
    bpy.data.objects.remove(ob)
    return V2.reshape(-1, 3).astype(float), F2.reshape(-1, 3)


def prim_dist(prims, P, margin):
    """Distancia a cada primitiva (inf fuera de su caja ampliada). (n_prims, n)."""
    D = np.full((len(prims), len(P)), 1e3, np.float32)
    for i, pr in enumerate(prims):
        idx = np.nonzero(((P > pr.mn - margin) & (P < pr.mx + margin)).all(1))[0]
        if len(idx):
            D[i, idx] = pr.fn(P[idx])
    return D


def body_weights(b, V):
    if b.rigid:
        return [{b.rigid: 1.0}] * len(V)
    prims = [p for p in b.prims if not p.sub]
    D = prim_dist(prims, V, 0.3)
    names = sorted({p.bone for p in prims})
    DB = np.stack([D[[i for i, p in enumerate(prims) if p.bone == n]].min(0) for n in names])
    W = np.exp(-(DB - DB.min(0)) / b.blend)
    out = []
    for col in W.T:
        top = np.argsort(-col)[:4]
        s = col[top].sum()
        out.append({names[i]: float(col[i] / s) for i in top if col[i] / s > 0.01})
    return out


# ------------------------------------------------------------------ esqueleto
def armature(c):
    if c.J is not None:
        import rig
        return rig.armature(c.J, c.extra or {})
    arm = bpy.data.armatures.new("Armature")
    ob = bpy.data.objects.new("Armature", arm)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    for n, (par, h, t) in c.bones.items():
        eb = arm.edit_bones.new(n)
        eb.head, eb.tail = Vector(h), Vector(t)
        if par:
            eb.parent = arm.edit_bones[par]
    bpy.ops.object.mode_set(mode="OBJECT")
    return ob


class Rig:
    def __init__(self, arm):
        bs = list(arm.data.bones)
        self.names = [b.name for b in bs]
        self.ix = {n: i for i, n in enumerate(self.names)}
        self.parent = [self.ix[b.parent.name] if b.parent else -1 for b in bs]
        self.R = [np.array(b.matrix_local)[:3, :3] for b in bs]
        self.head = [np.array(b.matrix_local)[:3, 3] for b in bs]


# ------------------------------------------------------------------ construcción
def skinned(rig, V, W, D, pos):
    """Malla deformada por una pose (LBS), en espacio de construcción."""
    out = np.zeros_like(V)
    total = np.zeros(len(V))
    for n in rig.names:
        w = np.array([x.get(n, 0.0) for x in W]) if not isinstance(W, dict) else W.get(n)
        if w is None or not w.any():
            continue
        i = rig.ix[n]
        out += w[:, None] * (pos[i] + (V - rig.head[i]) @ D[i].T)
        total += w
    return out / total[:, None]


def pose_of(rig, clip, k):
    """Cuadro k de un clip -> (D en ejes de mundo, posiciones) por hueso."""
    D, pos = [None] * len(rig.names), [None] * len(rig.names)
    for i, n in enumerate(rig.names):
        p = rig.parent[i]
        tr = clip["tracks"][n]
        Rb = np.array(Quaternion(tr["q"][k]).to_matrix())
        Dp = D[p] if p >= 0 else np.eye(3)
        D[i] = Dp @ rig.R[i] @ Rb @ rig.R[i].T
        loc = np.array(tr["p"][k]) if tr.get("p") is not None else np.zeros(3)
        pos[i] = (pos[p] + Dp @ (rig.head[i] - rig.head[p]) if p >= 0 else rig.head[i]) + Dp @ rig.R[i] @ loc
    return D, pos


def geometry(c):
    """SDF -> malla baja + pesos (sin UV ni texturas). -> (ob, grids, part, F, W, V)."""
    V, F, part, W, smooth_f, mslot = [], [], [], [], [], []
    grids = {}
    off = 0
    for bi, b in enumerate(c.bodies):
        g = b.grid()
        grids[bi] = g
        v, f = g.mesh()
        v, f = decimate(v, f, b.tris)
        if c.outward:
            f = f[:, ::-1]
        V.append(v)
        F += [list(x + off) for x in f]
        part += [bi] * len(f)
        W += body_weights(b, v)
        smooth_f += [True] * len(f)
        mslot += [0] * len(f)
        off += len(v)
    nb = len(c.bodies)
    for si, s in enumerate(c.sheets):
        V.append(s.V)
        F += [[i + off for i in f] for f in s.F]
        part += [nb + si] * len(s.F)
        W += s.W
        smooth_f += [s.smooth] * len(s.F)
        mslot += [1 if s.veil else 0] * len(s.F)
        off += len(s.V)
    V = np.vstack(V)
    times = {}                      # el decimado deja aletas dobles (dos caras iguales): se van las dos
    for f in F:
        times[frozenset(f)] = times.get(frozenset(f), 0) + 1
    keep = [i for i, f in enumerate(F) if len(set(f)) == len(f) and times[frozenset(f)] == 1]
    F, part, smooth_f, mslot = ([x[i] for i in keep] for x in (F, part, smooth_f, mslot))

    ob = new_obj(c.id, V, F)
    me = ob.data
    me.materials.append(bpy.data.materials.new(f"char_{c.id}"))
    if any(mslot):
        me.materials.append(bpy.data.materials.new(f"char_{c.id}_velo"))
        me.polygons.foreach_set("material_index", mslot)
    me.polygons.foreach_set("use_smooth", smooth_f)
    me.attributes.new("part", "INT", "FACE").data.foreach_set("value", np.array(part, np.int32))
    me.set_sharp_from_angle(angle=math.radians(58))
    # para apoyar la caída en el piso: la z mínima de lo que se ve en la base, con pesos agrupados por hueso
    shown = np.ones(len(V), bool)
    names = [b.name for b in c.bodies] + [s.name for s in c.sheets]
    for f, p in zip(F, part):
        if ":" in names[p] and not names[p].startswith("quita"):
            shown[f] = False
    idx = np.nonzero(shown)[0][::3]
    sample, sw = V[idx], [W[i] for i in idx]
    by_bone = {}
    for k, w in enumerate(sw):
        for n, x in w.items():
            by_bone.setdefault(n, np.zeros(len(idx)))[k] = x
    rig_of = {}

    def ground(D, pos):
        return float(skinned(rig_of["rig"], sample, by_bone, D, pos)[:, 2].min())
    c.ground, c.rig_of = ground, rig_of
    return ob, grids, np.array(part), F, W, V


def build(c):
    t0 = time.time()
    ob, grids, part, F, W, V = geometry(c)
    me = ob.data
    bpy.context.view_layer.objects.active = ob
    ob.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=0.0025)
    bpy.ops.object.mode_set(mode="OBJECT")

    maps = bake(c, ob, grids, part)
    base = dict(c.mats)
    size = c.tex
    for name, var in c.variantes.items():  # misma malla y UV: solo cambian color y luces
        c.mats = dict(base, **var["mats"])
        c.tex = var.get("tex", size)  # las variantes pueden pintar más chico (memoria)
        other = bake(c, ob, grids, part)
        maps.update({f"{name}_{k}": other[k] for k in ("albedo", "emis") if k in other})
    c.mats, c.tex = base, size
    print(f"  pintado {time.time() - t0:.0f}s", flush=True)

    arm = armature(c)
    groups = {n: ob.vertex_groups.new(name=n) for n in arm.data.bones.keys()}
    for i, w in enumerate(W):
        for n, x in w.items():
            groups[n].add([i], x, "REPLACE")
    ob.parent = arm
    mod = ob.modifiers.new("arm", "ARMATURE")
    mod.object = arm
    tris = tri_count(F)
    print(f"{c.id}: {tris} tris, {time.time() - t0:.0f}s", flush=True)
    split(c, ob)
    return ob, arm, maps, tris


def split(c, ob):
    """Partes con nombre "nodo:algo" quedan como MeshInstance aparte (placas, aro), con el mismo atlas."""
    names = [b.name for b in c.bodies] + [s.name for s in c.sheets]
    nodes = sorted({n.split(":")[0] for n in names if ":" in n})
    c.parts_obj = []
    for node in nodes:
        ids = [i for i, n in enumerate(names) if n.startswith(node + ":")]
        me = ob.data
        a = np.zeros(len(me.polygons), np.int32)
        me.attributes["part"].data.foreach_get("value", a)
        sel = np.isin(a, ids)
        me.vertices.foreach_set("select", np.zeros(len(me.vertices), bool))
        me.edges.foreach_set("select", np.zeros(len(me.edges), bool))
        me.polygons.foreach_set("select", sel)
        bpy.context.view_layer.objects.active = ob
        before = set(bpy.data.objects)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.context.tool_settings.mesh_select_mode = (False, False, True)
        bpy.ops.mesh.separate(type="SELECTED")
        bpy.ops.object.mode_set(mode="OBJECT")
        new = (set(bpy.data.objects) - before).pop()
        new.name = node
        c.parts_obj.append(new)


def bake(c, ob, grids, part):
    me = ob.data
    me.calc_loop_triangles()
    me.calc_tangents(uvmap=me.uv_layers[0].name)
    nl = len(me.loops)

    def loops(attr, k, src=None):
        a = np.zeros(nl * k, np.float32)
        (src or me.loops).foreach_get(attr, a)
        return a.reshape(-1, k).astype(float)
    V = np.zeros(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", V)
    V = V.reshape(-1, 3).astype(float)
    vi = np.zeros(nl, np.int32)
    me.loops.foreach_get("vertex_index", vi)
    uv = loops("uv", 2, me.uv_layers[0].data)
    nrm, tan = loops("normal", 3), loops("tangent", 3)
    sign = np.zeros(nl, np.float32)
    me.loops.foreach_get("bitangent_sign", sign)
    tl = np.array([t.loops for t in me.loop_triangles])
    tpart = part[np.array([t.polygon_index for t in me.loop_triangles])]
    edge_v = np.full(len(V), 9.0)
    off = len(V) - sum(len(s.V) for s in c.sheets)
    for s in c.sheets:
        edge_v[off:off + len(s.V)] = s.edge
        off += len(s.V)
    me.free_tangents()

    # AO desde la unión de todos los cuerpos
    ao_b = sdf.Body("ao", 0.022, 0, "x")
    ao_b.prims = [p for b in c.bodies if ":" not in b.name or b.name.startswith("quita") for p in b.prims
                  if not (p.sub and p.k == 0)]
    ao_g = ao_b.grid(voxel=max(0.018, c.centre[2] / 70), pad=0.25) if ao_b.prims else None

    size = c.tex
    tid, bar = paint.rasterize((uv * (1, -1) + (0, 1))[tl], size)  # fila 0 del PNG = v 1
    mask = tid >= 0
    ys, xs = np.nonzero(mask)
    t = tid[ys, xs]
    bary = bar[ys, xs].astype(float)
    interp = lambda a: np.einsum("ij,ij...->i...", bary, a[t])
    P = interp(V[vi][tl])
    N = interp(nrm[tl])
    N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12
    T = interp(tan[tl])
    T -= N * (T * N).sum(1, keepdims=True)
    T /= np.linalg.norm(T, axis=1, keepdims=True) + 1e-12
    B = np.cross(N, T) * sign[tl][:, 0][t][:, None]
    E = interp(edge_v[vi][tl])
    pid = tpart[t]
    height = float(V[:, 2].max())

    n = len(P)
    alb, nor, orm, emi = (np.zeros((n, 3), np.float32) for _ in range(4))
    nb = len(c.bodies)
    for part_i in np.unique(pid):
        sel_all = np.nonzero(pid == part_i)[0]
        for s0 in range(0, len(sel_all), 250000):
            sel = sel_all[s0:s0 + 250000]
            p, nl_, tt, bb = P[sel], N[sel], T[sel], B[sel]
            if part_i < nb:
                b, g = c.bodies[part_i], grids[part_i]
                q = p.copy()
                for _ in range(3):
                    q -= g.grad(q) * np.clip(g(q), -2 * g.v, 2 * g.v)[:, None]
                far = np.linalg.norm(q - p, axis=1) > 6 * g.v
                q[far] = p[far]
                nh = g.grad(q, g.v * 0.8)
                nh = np.where(((nh * nl_).sum(1) > 0.25)[:, None], nh, nl_)
                curv = np.clip(g.curv(q, g.v * 2.0) * 0.9, -1, 1)
                D = prim_dist(b.prims, q, 0.06)
                for i, pr in enumerate(b.prims):
                    D[i] = np.abs(D[i]) - g.v if pr.sub else D[i]
                names = [pr.mat for pr in b.prims]
                who = D.argmin(0)
                matn = np.array(names)[who]
            else:
                s = c.sheets[part_i - nb]
                q, nh, curv = p, nl_, np.zeros(len(p))
                matn = np.full(len(p), s.mat)
            ao = np.ones(len(p))
            if ao_g is not None:
                occ = 0.0
                for d, w in ((0.02, 0.3), (0.05, 0.3), (0.11, 0.25), (0.22, 0.15)):
                    occ = occ + w * np.clip((d - ao_g(q + nh * d)) / d, 0, 1)
                ao = np.clip(1 - occ * (0.95 if part_i < nb else 0.7), 0.05, 1)
            for mname in np.unique(matn):
                m = c.mats[mname]
                k = np.nonzero(matn == mname)[0]
                col, rough, met, em = paint.surface(m, q[k], nh[k], ao[k], curv[k], E[sel][k], 0.0, height)
                idx = sel[k]
                alb[idx], emi[idx] = col, em
                orm[idx] = np.stack([0.3 + 0.7 * ao[k], rough, met], 1)
                e = 0.0025
                h0 = paint.height_of(m, q[k])
                hT = paint.height_of(m, q[k] + tt[k] * e)
                hB = paint.height_of(m, q[k] + bb[k] * e)
                ts = np.stack([(nh[k] * tt[k]).sum(1), (nh[k] * bb[k]).sum(1),
                               np.maximum((nh[k] * nl_[k]).sum(1), 0.3)], 1)
                flat = "glow" in m
                if not flat:
                    ts[:, 0] -= np.clip((hT - h0) / e, -1.5, 1.5) * ts[:, 2]
                    ts[:, 1] -= np.clip((hB - h0) / e, -1.5, 1.5) * ts[:, 2]
                ts /= np.linalg.norm(ts, axis=1, keepdims=True)
                nor[idx] = ts * 0.5 + 0.5

    out = {}
    for name, data, sz in (("albedo", alb, size), ("normal", nor, getattr(c, "normal_tex", size)), ("orm", orm, size // 2), ("emis", emi, size // 2)):
        if name == "emis" and emi.max() < 0.02:
            continue
        img = np.zeros((size, size, 3), np.float32)
        img[ys, xs] = data
        if name == "normal":
            img[~mask] = (0.5, 0.5, 1.0)
        img, _ = paint.dilate(img, mask, 8)
        out[name] = cv2.resize(img, (sz, sz), interpolation=cv2.INTER_AREA) if sz != size else img
    return out


def save_png(path, img):
    cv2.imwrite(path, (np.clip(img, 0, 1) * 255 + 0.5).astype(np.uint8)[..., ::-1], [cv2.IMWRITE_PNG_COMPRESSION, 7])


def write_import(path, normal, alta=True):
    if os.path.exists(path + ".import"):
        return
    open(path + ".import", "w").write(
        '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]\n\n'
        'compress/mode=2\ncompress/high_quality=%s\nmipmaps/generate=true\ncompress/normal_map=%d\n'
        'detect_3d/compress_to=0\n' % (os.path.relpath(path, ROOT), "true" if alta else "false", 1 if normal else 2))


# ------------------------------------------------------------------ preview
def preview_material(mat, paths, emis_energy, alpha=None):
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]

    def img(key, color):
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(paths[key], check_existing=True)
        if not color:
            n.image.colorspace_settings.name = "Non-Color"
        return n
    nt.links.new(img("albedo", True).outputs["Color"], bsdf.inputs["Base Color"])
    nm = nt.nodes.new("ShaderNodeNormalMap")
    nt.links.new(img("normal", False).outputs["Color"], nm.inputs["Color"])
    nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    sep = nt.nodes.new("ShaderNodeSeparateColor")
    nt.links.new(img("orm", False).outputs["Color"], sep.inputs["Color"])
    nt.links.new(sep.outputs["Green"], bsdf.inputs["Roughness"])
    nt.links.new(sep.outputs["Blue"], bsdf.inputs["Metallic"])
    if "emis" in paths:
        nt.links.new(img("emis", True).outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = emis_energy
    if alpha is not None:
        bsdf.inputs["Alpha"].default_value = alpha


def pose(arm, rig, clip, t):
    k = int(round(t * (clip["n"] - 1)))
    for n in rig.names:
        pb = arm.pose.bones[n]
        pb.rotation_mode = "QUATERNION"
        tr = clip["tracks"].get(n)
        pb.rotation_quaternion = Quaternion(tr["q"][k]) if tr else Quaternion()
        pb.location = Vector(tr["p"][k]) if tr and tr.get("p") is not None else Vector()
    bpy.context.view_layer.update()


def preview(c, ob, arm, maps, clips, poses):
    from PIL import Image
    os.makedirs(PREV, exist_ok=True)
    paths = {}
    for k, img in maps.items():
        paths[k] = f"{TMP}/{c.id}_{k}.png"
        save_png(paths[k], img)
    for i, mat in enumerate(ob.data.materials):
        preview_material(mat, paths, c.emis_energy, c.veil if i else None)
    if c.tint:  # el tinte lo pone el material en Godot
        for mat in ob.data.materials:
            nt = mat.node_tree
            bsdf = nt.nodes["Principled BSDF"]
            src = bsdf.inputs["Emission Color"].links[0].from_socket
            mul = nt.nodes.new("ShaderNodeVectorMath")
            mul.operation = "MULTIPLY"
            nt.links.new(src, mul.inputs[0])
            mul.inputs[1].default_value = [(x / 255) ** 2.2 for x in bytes.fromhex(c.tint)]
            nt.links.new(mul.outputs[0], bsdf.inputs["Emission Color"])
    meshes = [ob] + c.parts_obj
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 24
    sc.cycles.use_denoising = True
    sc.view_settings.view_transform = "AgX"
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    h = max(v.co.z for v in ob.data.vertices)
    ext = max(h, max(abs(v.co.y) for v in ob.data.vertices) * 1.7, max(abs(v.co.x) for v in ob.data.vertices) * 1.5)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    lights = []
    for pos, color, e in (((-2.4, -2.6, 2.6), (1.0, 0.88, 0.74), 170), ((3.0, -1.0, 1.2), (0.6, 0.72, 1.0), 45),
                          ((1.4, 2.6, 2.4), (0.7, 0.8, 1.0), 220)):
        k = ext / 2.0
        li = bpy.data.lights.new("l", "AREA")
        li.energy, li.color, li.size = e * k * k, color, 1.2 * k
        o = bpy.data.objects.new("l", li)
        o.location = Vector(pos) * k
        o.rotation_euler = (Vector((0, 0, h * 0.5)) - o.location).to_track_quat("-Z", "Y").to_euler()
        sc.collection.objects.link(o)
        lights.append(o)
    bpy.ops.mesh.primitive_plane_add(size=60)
    floor = bpy.context.object
    fm = bpy.data.materials.new("floor")
    fm.use_nodes = True
    fm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.09, 0.085, 0.08, 1)
    floor.data.materials.append(fm)
    black = bpy.data.materials.new("black")
    black.use_nodes = True
    nt = black.node_tree
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs[0].default_value = (0, 0, 0, 1)
    nt.links.new(em.outputs[0], nt.nodes["Material Output"].inputs[0])

    def shoot(name, yaw, res, silh=False, zoom=1.0, pitch=8):
        y, p = math.radians(yaw), math.radians(pitch)
        target = Vector((0, 0, h * 0.48))
        dist = ext * 2.25 / zoom
        cam.location = target + Vector((math.sin(y) * math.cos(p), -math.cos(y) * math.cos(p), math.sin(p))) * dist
        cam.data.lens = 70
        cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
        sc.render.resolution_x, sc.render.resolution_y = res
        keep = [list(o.data.materials) for o in meshes]
        if silh:
            for o in meshes:
                for i in range(len(o.data.materials)):
                    o.data.materials[i] = black
            floor.hide_render = True
            bg.inputs[0].default_value = (0.55, 0.57, 0.6, 1)
            sc.view_settings.view_transform = "Standard"
            sc.cycles.samples = 4
        else:
            floor.hide_render = False
            bg.inputs[0].default_value = (0.11, 0.12, 0.15, 1)
            sc.view_settings.view_transform = "AgX"
            sc.cycles.samples = 24
        sc.render.filepath = f"{TMP}/{c.id}_{name}.png"
        bpy.ops.render.render(write_still=True)
        if silh:
            for o, mm in zip(meshes, keep):
                for i, m in enumerate(mm):
                    o.data.materials[i] = m
        return sc.render.filepath

    rig = Rig(arm)
    pose(arm, rig, clips["idle"], 0.0)
    ims = [(shoot("s0", 35, (466, 620), True), (0, 0)), (shoot("l0", 35, (466, 620)), (466, 0)),
           (shoot("l1", 145, (466, 620)), (932, 0))]
    for i, (name, t, yaw) in enumerate(poses):
        pose(arm, rig, clips[name], t)
        ims.append((shoot(f"p{i}", yaw, (350, 440)), (350 * i, 620)))
    sheet = Image.new("RGB", (1400, 1060))
    for path, xy in ims:
        sheet.paste(Image.open(path).convert("RGB"), xy)
    sheet.save(f"{PREV}/{c.id}.png")
    pose(arm, rig, clips["idle"], 0.0)
    for n in rig.names:
        pb = arm.pose.bones[n]
        pb.rotation_quaternion, pb.location = (1, 0, 0, 0), (0, 0, 0)


# ------------------------------------------------------------------ salida
def export(c, ob, arm, maps, clips, tris):
    os.makedirs(OUT, exist_ok=True)
    for k, img in maps.items():
        p = f"{OUT}/{c.id}_{k}.png"
        # c.ligero: normal a la mitad; las variantes van en BC1 y con el brillo a la mitad (memoria de video)
        var = k.split("_")[0] in c.variantes
        if getattr(c, "ligero", False) and (k == "normal" or (var and k.endswith("emis"))):
            img = cv2.resize(img, None, fx=0.5, fy=0.5, interpolation=cv2.INTER_AREA)
        save_png(p, img)
        write_import(p, k.endswith("normal"), not (getattr(c, "ligero", False) and var))
    R = Matrix.Rotation(math.pi, 4, "Z")  # frente -Y -> +Y (Godot -Z)
    off = Vector(c.offset)
    T = R @ Matrix.Translation(-off)
    arm.data.transform(T)
    bpy.ops.object.select_all(action="DESELECT")
    for o in [ob] + c.parts_obj:
        if o.name in c.attach:
            o.modifiers.clear()
            o.vertex_groups.clear()
            o.parent = None
            o.data.transform(R @ Matrix.Translation(-Vector(c.attach[o.name][1])))
            o.name = o.name + "_src"
        else:
            o.data.transform(T)
        o.select_set(True)
    arm.select_set(True)
    bpy.ops.export_scene.gltf(filepath=f"{OUT}/{c.id}.glb", use_selection=True, export_format="GLB",
                              export_tangents=True, export_animations=False, export_materials="EXPORT",
                              export_image_format="NONE", export_def_bones=False, export_skins=True)
    gd = lambda p: [round(float(-p[0]), 4), round(float(p[2]), 4), round(float(p[1]), 4)]  # construcción -> Godot
    attach = {n: [b, gd(Vector(p) - off)] for n, (b, p) in c.attach.items()}
    meta = dict(luces={n: v["luz"] for n, v in c.variantes.items() if "luz" in v}, propio=c.propio, apagados=c.apagados,
                variantes={n: dict(muestra=v.get("muestra", []), oculta=v.get("oculta", [])) for n, v in c.variantes.items()},
                attach=attach, light=c.light, tint=c.tint, anims_of=c.anims_of, id=c.id, tris=tris, emis=c.emis_energy, veil=c.veil, maps=sorted(maps), hands=list(c.hands),
                mouth=gd(Vector(c.mouth) - off), centre=gd(Vector(c.centre) - off),
                core=gd(Vector(c.core) - off) if c.core else None,
                core_bone=c.core_bone if c.core else None,
                clips={n: dict(len=round(cl["len"], 4), loop=cl["loop"], tracks={
                    b: dict(q=np.round(tr["q"], 4).tolist(),
                            p=None if tr.get("p") is None else np.round(tr["p"], 4).tolist())
                    for b, tr in cl["tracks"].items()}) for n, cl in clips.items()})
    os.makedirs(f"{TMP}/meta", exist_ok=True)
    json.dump(meta, open(f"{TMP}/meta/{c.id}.json", "w"), separators=(",", ":"))
