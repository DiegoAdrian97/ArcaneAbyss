"""Ensambla personajes: cuerpo + prendas -> decimado -> UV atlas -> horneado -> assets/models/chars/<id>.glb + texturas."""
import functools
import json
import math
import os
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

import anim
import geo
import mh
import rig
import tex
from kk import TMP
from mh import BONES

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
OUT = f"{ROOT}/assets/models/chars"
META = "/tmp/criaturas/meta"  # formato que lee criaturas/godot_build.gd (se reusa tal cual)
MAX_TRIS = 13700


def mesh_data(name, V, F, UV):
    me = bpy.data.meshes.new(name)
    me.from_pydata(V.tolist(), [], F.tolist())
    uv = me.uv_layers.new(name="UVMap")
    uv.data.foreach_set("uv", UV.reshape(-1).astype(np.float32))
    return me


def read_tris(me):
    n = len(me.polygons)
    V = np.zeros(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", V)
    F = np.zeros(n * 3, np.int32)
    me.polygons.foreach_get("vertices", F)
    UV = np.zeros(n * 6, np.float32)
    me.uv_layers[0].data.foreach_get("uv", UV)
    return V.reshape(-1, 3).astype(float), F.reshape(-1, 3), UV.reshape(-1, 3, 2).astype(float)


def decimate(m):
    """Malla baja de una pieza; pesos y atributos se toman de la densa."""
    if not m.budget or len(m.F) <= m.budget:
        return geo.Mesh(m.name, m.V.copy(), m.F.copy(), m.UV.copy(), m.W.copy(), dict(m.A), m.style, m.imp, None, m.sharp)
    ob = bpy.data.objects.new("d", mesh_data("d", m.V, m.F, m.UV))
    bpy.context.scene.collection.objects.link(ob)
    mod = ob.modifiers.new("d", "DECIMATE")
    mod.ratio = m.budget / len(m.F)
    mod.use_collapse_triangulate = True
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
    V, F, UV = read_tris(me)
    bpy.data.objects.remove(ob)
    bvh = BVHTree.FromPolygons(m.V.tolist(), m.F.tolist())
    W = np.zeros((len(V), m.W.shape[1]))
    for i, p in enumerate(V):
        loc, _, fi, _ = bvh.find_nearest(Vector(p))
        tri = m.F[fi]
        d = 1 / (np.linalg.norm(m.V[tri] - np.array(loc), axis=1) + 1e-5)
        W[i] = (d[:, None] * m.W[tri]).sum(0) / d.sum()
    return geo.Mesh(m.name, V, F, UV, W, {}, m.style, m.imp, None, m.sharp)


# ---------- atlas ----------
def islands(m):
    par = list(range(len(m.F)))

    def find(i):
        while par[i] != i:
            par[i] = par[par[i]]
            i = par[i]
        return i
    seen = {}
    for fi, (f, uv) in enumerate(zip(m.F, m.UV)):
        for v, u in zip(f, uv):
            key = (int(v), int(round(u[0] * 4000)), int(round(u[1] * 4000)))
            if key in seen:
                par[find(fi)] = find(seen[key])
            else:
                seen[key] = fi
    out = {}
    for fi in range(len(m.F)):
        out.setdefault(find(fi), []).append(fi)
    return list(out.values())


def pack(lows, pad=0.004):
    """Devuelve uv en [0,1] por pieza y luv en metros."""
    rects, luvs = [], []
    for pi, m in enumerate(lows):
        luv = m.UV.copy()
        for isl in islands(m):
            T = m.V[m.F[isl]]
            a3 = np.linalg.norm(np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]), axis=1).sum()
            U = m.UV[isl]
            d1, d2 = U[:, 1] - U[:, 0], U[:, 2] - U[:, 0]
            a2 = np.abs(d1[:, 0] * d2[:, 1] - d1[:, 1] * d2[:, 0]).sum()
            k = math.sqrt(a3 / a2) if a2 > 1e-12 else 1.0
            loc = (U - U.reshape(-1, 2).min(0)) * k
            luv[isl] = loc
            size = loc.reshape(-1, 2).max(0)
            imp = m.imp
            rects.append([pi, isl, loc * imp, size * imp, None, False])
        luvs.append(luv)

    def place(scale):
        x = y = row = 0.0
        for r in order:
            w, h = r[3] * scale
            rot = h > w
            if rot:
                w, h = h, w
            w, h = w + pad, h + pad
            if w > 1:
                return False
            if x + w > 1:
                x, y, row = 0.0, y + row, 0.0
            r[4], r[5] = (x + pad / 2, y + pad / 2), rot
            x, row = x + w, max(row, h)
        return y + row <= 1

    order = sorted(rects, key=lambda r: -min(r[3]))
    lo, hi = 0.01, 20.0
    for _ in range(32):
        mid = (lo + hi) / 2
        if place(mid):
            lo = mid
        else:
            hi = mid
    place(lo)
    uvs = [np.zeros_like(m.UV) for m in lows]
    rots = [np.zeros(len(m.F), bool) for m in lows]
    for pi, isl, loc, size, off, rot in rects:
        q = loc * lo
        if rot:
            q = np.stack([size[1] * lo - q[..., 1], q[..., 0]], -1)
        uvs[pi][isl] = q + off
        rots[pi][isl] = rot
    return uvs, luvs, rots


def assemble(cid, lows, uvs, J, extra):
    """Objeto único con armadura, normales y tangentes MikkTSpace."""
    off, Fs, sharp = 0, [], []
    for m in lows:
        Fs.append(m.F + off)
        off += len(m.V)
    V = np.vstack([m.V for m in lows])
    W = np.vstack([m.W for m in lows])
    me = mesh_data(cid, V, np.vstack(Fs), np.concatenate(uvs))
    me.shade_smooth()
    me.set_sharp_from_angle(angle=math.radians(62))
    me.materials.append(bpy.data.materials.new(f"char_{cid}"))
    ob = bpy.data.objects.new(cid, me)
    bpy.context.scene.collection.objects.link(ob)
    arm = rig.armature(J, extra)
    names = list(arm.data.bones.keys())
    groups = {n: ob.vertex_groups.new(name=n) for n in names}
    # máx. 4 influencias
    idx = np.argsort(-W, axis=1)[:, :4]
    val = np.take_along_axis(W, idx, 1)
    val /= val.sum(1, keepdims=True)
    for i in range(len(V)):
        for j, w in zip(idx[i], val[i]):
            if w > 0.004:
                groups[BONES[j]].add([i], float(w), "REPLACE")
    ob.parent = arm
    mod = ob.modifiers.new("arm", "ARMATURE")
    mod.object = arm
    return ob, arm


def loop_data(ob, uvs, luvs, rots):
    me = ob.data
    me.calc_tangents(uvmap="UVMap")
    n = len(me.loops)

    def get(attr, k):
        a = np.zeros(n * k, np.float32)
        me.loops.foreach_get(attr, a)
        return a.reshape(-1, 3, k).astype(float)
    V = np.array([v.co for v in me.vertices])
    vi = np.zeros(n, np.int32)
    me.loops.foreach_get("vertex_index", vi)
    sign = np.zeros(n, np.float32)
    me.loops.foreach_get("bitangent_sign", sign)
    low = dict(pos=V[vi].reshape(-1, 3, 3), nrm=get("normal", 3), tan=get("tangent", 3), sign=sign[::3],
               uv=np.concatenate(uvs), luv=np.concatenate(luvs), rot=np.concatenate(rots),
               part=np.concatenate([np.full(len(u), i) for i, u in enumerate(uvs)]))
    me.free_tangents()
    return low


@functools.lru_cache(None)
def clips():
    path = f"{TMP}/anim.json"
    if not os.path.exists(path):
        subprocess.run([sys.executable, anim.__file__], check=True)
    return json.load(open(path))


def make(cid, spec, tex_size=1024, paint_size=2048):
    """Devuelve (objeto, armadura, meta) ya horneado, en ejes de construcción (frente -Y)."""
    t0 = time.time()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    morph = dict(spec["morph"])
    # Mirada en reposo: el párpado tapa el borde del iris y la boca cierra. Más abiertos parecen asustados.
    ex = "expression/units/caucasian/"
    morph["detail"] = {"eyes/eye-scale-incr": 0.2, ex + "eye-left-closure": 0.22, ex + "eye-right-closure": 0.22,
                       ex + "mouth-compression": 0.25, **morph.get("detail", {})}
    V = mh.morph(**morph)
    V, J, Wm, Wmh = rig.build(V, spec["height"], **spec.get("rig", {}))
    ctx = geo.Ctx(V, J, Wm, Wmh, detail_seed=spec.get("seed", 1))
    ctx.extra_bones = {}
    ctx.clips = clips()
    spec["fn"](ctx)
    for m in ctx.parts:
        if m.style.get("kind") == "skin":
            m.style["face"] = dict(mouth=ctx.mouth.tolist(), eyes={s: ctx.eye[s][0].tolist() for s in "lr"},
                                   chin=float(ctx.chin), age=spec.get("wrinkles", spec["morph"].get("old", 0)),
                                   **spec.get("face", {}))
        if "edge" not in m.A:
            m.edge_distance()
    tex.vertex_ao(ctx.parts)
    # presupuesto global: achica lo decimable para entrar en MAX_TRIS (la cabeza se toca menos: caras legibles)
    fixed = sum(len(m.F) for m in ctx.parts if not m.budget)
    dec = [m for m in ctx.parts if m.budget]
    want = sum(min(len(m.F), m.budget) for m in dec if m.name != "head")
    head = sum(min(len(m.F), m.budget) for m in dec if m.name == "head")
    k = min(1.0, (MAX_TRIS - fixed - min(head, 2800)) / max(want, 1))
    for m in dec:
        m.budget = min(len(m.F), 2800) if m.name == "head" else max(int(min(len(m.F), m.budget) * k), 40)
    lows = [decimate(m) for m in ctx.parts]
    if os.environ.get("CHAR_STATS"):
        agg = {}
        for m in lows:
            agg[m.name] = agg.get(m.name, 0) + len(m.F)
        print(sorted(agg.items(), key=lambda x: -x[1]))
    uvs, luvs, rots = pack(lows)
    ob, arm = assemble(cid, lows, uvs, J, ctx.extra_bones)
    low = loop_data(ob, uvs, luvs, rots)
    height = float(max(m.V[:, 2].max() for m in ctx.parts))
    maps = tex.bake(low, ctx.parts, paint_size, height,
                    dict(albedo=tex_size, normal=tex_size, orm=tex_size // 2, emis=tex_size // 2))
    tris = len(ob.data.polygons)
    body = [m for m in ctx.parts if not m.name.startswith("eye")]
    opening = anim.arm_opening(J, clips(), np.vstack([m.V for m in body]), np.vstack([m.W for m in body]), BONES)
    print(f"{cid}: brazos {math.degrees(opening):.0f}° más abiertos por la ropa")
    meta = dict(id=cid, tris=tris, height=height, hips=float(J["hips"][2]), maps=sorted(maps),
                bones=list(arm.data.bones.keys()), mouth=ctx.mouth.tolist(), chest_z=float(J["chest"][2]) + 0.1,
                anims=spec.get("anims", {}), springs=[b for b in ctx.extra_bones], tex=tex_size,
                clips=anim.char_clips(J, clips(), spec.get("anims"), spec.get("enemy", False), opening))
    print(f"{cid}: {tris} tris, {len(ctx.parts)} piezas, {time.time() - t0:.0f}s")
    return ob, arm, maps, meta


def write_import(path, normal):
    rel = os.path.relpath(path, ROOT)
    if os.path.exists(path + ".import"):
        return
    open(path + ".import", "w").write(
        '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]\n\n'
        'compress/mode=2\ncompress/high_quality=true\nmipmaps/generate=true\ncompress/normal_map=%d\n'
        'detect_3d/compress_to=0\n' % (rel, 1 if normal else 2))


def export(cid, ob, arm, maps, meta):
    os.makedirs(OUT, exist_ok=True)
    for k, img in maps.items():
        p = f"{OUT}/{cid}_{k}.png"
        tex.save(p, img)
        write_import(p, k == "normal")
    # frente -Y -> +Y (Godot -Z)
    R = Matrix.Rotation(math.pi, 4, "Z")
    ob.data.transform(R)
    arm.data.transform(R)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    arm.select_set(True)
    bpy.ops.export_scene.gltf(filepath=f"{OUT}/{cid}.glb", use_selection=True, export_format="GLB",
                              export_tangents=True, export_animations=False, export_materials="EXPORT",
                              export_image_format="NONE", export_def_bones=False, export_skins=True)
    # ejes de Godot: frente -Z, Y arriba
    g = lambda x, y, z: [round(float(-x), 4), round(float(z), 4), round(float(y), 4)]
    mx, my, mz = meta["mouth"]
    meta.update(hands=["handslot.r", "handslot.l"], mouth=g(mx, my - 0.03, mz), centre=g(0, 0, meta["chest_z"]),
                core=None, veil=None, emis=2.0)
    os.makedirs(META, exist_ok=True)
    json.dump(meta, open(f"{META}/{cid}.json", "w"))


def registry():
    import npcs
    chars = dict(npcs.CHARS)
    for extra in filter(None, os.environ.get("CHAR_MODULES", "").split(",")):
        chars.update(__import__(extra).CHARS)
    return chars


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    prev = "--preview" in sys.argv
    chars = registry()
    for cid in args or chars:
        ob, arm, maps, meta = make(cid, chars[cid])
        if prev:
            import preview
            (preview.stills if "--full" in sys.argv else preview.mini)(cid, ob, arm, maps, meta)
        export(cid, ob, arm, maps, meta)
