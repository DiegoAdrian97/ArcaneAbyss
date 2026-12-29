"""Control numérico de los cuerpos nuevos, sin renderizar.
Uso: python tools/arte/criaturas/verificar.py <id>...   (geometría + poses; lo de UV/textura si ya está exportado)"""
import importlib
import os
import sys

import build  # antes que core: hay otro build.py en ../personajes

import bpy
import cv2
import numpy as np

import core

SKIP = ("death", "spawn")


def parts_of(names, on=(), off=()):
    out = []
    for i, n in enumerate(names):
        node = n.split(":")[0] if ":" in n else ""
        if node in on or (node not in off and (node == "" or node.startswith("quita") or (node.endswith("_a") and node[:-2] in ("cara", "toca", "barba")))):
            out.append(i)
    return set(out)


def old_profile(model):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=f"{core.OUT}/{model}.glb")
    V = []
    for o in bpy.data.objects:
        if o.type == "MESH" and o.find_armature():
            a = np.zeros(len(o.data.vertices) * 3, np.float32)
            o.data.vertices.foreach_get("co", a)
            m = np.array(o.matrix_world)
            V.append(a.reshape(-1, 3) @ m[:3, :3].T + m[:3, 3])
    return np.vstack(V)


def profile(V, n=8):
    h = V[:, 2].max()
    out = []
    for i in range(n):
        s = V[(V[:, 2] >= h * i / n) & (V[:, 2] <= h * (i + 1) / n)]
        out.append(float(s[:, 0].max() - s[:, 0].min()) if len(s) else 0.0)
    return np.array(out), h


def textures(cid):
    path = f"{core.OUT}/{cid}.glb"
    if not os.path.exists(path):
        return
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    ratio, area = [], []
    for o in bpy.data.objects:
        if o.type != "MESH" or not o.data.uv_layers or not o.find_armature():  # el importador agrega una esfera propia
            continue
        me = o.data
        me.calc_loop_triangles()
        uv = me.uv_layers[0].data
        for t in me.loop_triangles:
            p = [me.vertices[i].co for i in t.vertices]
            a3 = (p[1] - p[0]).cross(p[2] - p[0]).length / 2
            q = [uv[i].uv for i in t.loops]
            a2 = abs((q[1].x - q[0].x) * (q[2].y - q[0].y) - (q[2].x - q[0].x) * (q[1].y - q[0].y)) / 2
            if a3 > 2e-6:
                ratio.append(a2 / a3)
                area.append(a3)
    r, area = np.array(ratio), np.array(area)
    mid = np.median(r)
    bad = float(area[(r < mid / 3) | (r > mid * 3)].sum() / area.sum())
    print(f"  UV: {bad * 100:.1f}% del área con densidad fuera de 1/3..3x")
    for f in sorted(os.listdir(core.OUT)):
        if f.startswith(cid + "_") and f.endswith("albedo.png") and f.count("_") <= cid.count("_") + 2:
            g = cv2.cvtColor(cv2.imread(f"{core.OUT}/{f}"), cv2.COLOR_BGR2GRAY).astype(float) / 255
            used = g[g > 0.001]
            print(f"  {f}: luma media {used.mean():.2f}, desvío {used.std():.2f}, p5 {np.percentile(used, 5):.2f}, p95 {np.percentile(used, 95):.2f}")


def check(cid):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    c = importlib.import_module(build.MODULES[cid]).build(cid)
    ob, grids, part, F, W, V = core.geometry(c)
    names = [b.name for b in c.bodies] + [s.name for s in c.sheets]
    nb = len(c.bodies)
    # vértices de cada parte
    vids = [set() for _ in names]
    for f, p in zip(F, part):
        vids[p].update(f)
    vids = [np.array(sorted(s)) for s in vids]
    print(f"== {cid}")
    for label, on, off in [("base", (), ())] + [(n, tuple(v.get("muestra", [])), tuple(v.get("oculta", []))) for n, v in c.variantes.items()] + [("élite", ("elite",), ())]:
        sel = parts_of(names, on, off)
        print(f"  tris {label}: {sum(len(f) - 2 for f, p in zip(F, part) if p in sel)}")
    base = parts_of(names)
    everything = parts_of(names, ("elite",) + tuple(c.apagados))
    # normales y huecos
    inward, open_edges = [], 0
    for i in range(nb):
        faces = [f for f, p in zip(F, part) if p == i]
        vol, edges = 0.0, {}
        for f in faces:
            a, b, d = V[f[0]], V[f[1]], V[f[2]]
            vol += np.dot(a, np.cross(b, d)) / 6
            for k in range(3):
                e = (min(f[k], f[(k + 1) % 3]), max(f[k], f[(k + 1) % 3]))
                edges[e] = edges.get(e, 0) + 1
        if vol <= 0:
            inward.append(names[i])
        open_edges += sum(1 for n in edges.values() if n == 1)
    print(f"  normales hacia adentro: {len(inward)} {inward[:6]}  aristas abiertas en sólidos: {open_edges}")

    def depth(i, P):
        """distancia de los puntos P al sólido i (negativa = adentro)."""
        return grids[i](P)
    # piezas sueltas: separación de cada sólido con el más cercano
    gaps = []
    for i in range(nb):
        if i not in base:
            continue
        others = [j for j in base if j != i and len(vids[j])]
        P = V[vids[i]]
        d = min(min(float(depth(j, P).min()) if j < nb else float(np.linalg.norm(P[:, None, :] - V[vids[j]][None], axis=2).min()) for j in others), 9)
        d = max(d, 0.0)
        gaps.append((d, names[i]))
    gaps.sort(reverse=True)
    print(f"  separación entre piezas (m): máx {gaps[0][0]:.3f} ({gaps[0][1]}); sueltas >0.02: {sum(1 for d, _ in gaps if d > 0.02)} de {len(gaps)}; >0.20: {[n for d, n in gaps if d > 0.2]}")

    arm = core.armature(c)
    rig = core.Rig(arm)
    c.rig_of["rig"] = rig
    clips = c.clips(rig)

    by_bone = {}
    for k, w in enumerate(W):
        for n, x in w.items():
            by_bone.setdefault(n, np.zeros(len(V)))[k] = x
    vis = np.zeros(len(V), bool)
    for i in base:
        vis[vids[i]] = True
    parent = {n: (rig.names[rig.parent[i]] if rig.parent[i] >= 0 else None) for i, n in enumerate(rig.names)}

    def chain(b):
        out = [b]
        while parent[out[-1]]:
            out.append(parent[out[-1]])
        return out

    def near(a, b):  # mismo hueso o separados por hasta dos articulaciones: se solapan a propósito
        ca, cb = chain(a), chain(b)
        common = next(x for x in ca if x in cb)
        return ca.index(common) + cb.index(common) <= 2
    rigid = [(i, c.bodies[i].rigid) for i in range(nb) if i in everything and c.bodies[i].rigid]
    pairs = [(i, a, j, b) for i, a in rigid for j, b in rigid if i != j and not near(a, b)]
    rest_pen = {}
    for i, a, j, b in pairs:
        rest_pen[i, j] = max(0.0, -float(depth(i, V[vids[j]]).min()))
    worst, floor = {}, {}
    moving = parts_of(names, ("elite",))  # los cruces se miran con la élite puesta
    for name, cl in clips.items():
        lows = []
        for k in range(0, cl["n"], 3):
            D, pos = core.pose_of(rig, cl, k)
            S = core.skinned(rig, V, by_bone, D, pos)
            lows.append(float(S[vis, 2].min()))
            if name in SKIP:
                continue
            inv = {}
            for i, a, j, b in pairs:
                if i not in moving or j not in moving:
                    continue
                ia, ib = rig.ix[a], rig.ix[b]
                P = S[vids[j]]
                q = (P - pos[ia]) @ D[ia] + rig.head[ia]
                if (q.min(0) > V[vids[i]].max(0)).any() or (q.max(0) < V[vids[i]].min(0)).any():
                    continue
                pen = max(0.0, -float(depth(i, q).min())) - rest_pen[i, j]
                if pen > worst.get(name, (0.0,))[0]:
                    worst[name] = (pen, names[i], names[j], k)
        floor[name] = (min(lows), max(lows))
    print("  piso, z mínima (m) por clip [min,max]: " + " ".join(f"{n}[{a:.2f},{b:.2f}]" for n, (a, b) in floor.items()))
    bad = {n: v for n, v in worst.items() if v[0] > 0.03}
    print("  cruces nuevos >3 cm: " + (", ".join(f"{n} {v[0] * 100:.0f}cm {v[1]}x{v[2]} f{v[3]}" for n, v in bad.items()) or "ninguno"))
    return V[vis]


if __name__ == "__main__":
    OLD = dict(fiera_montaraz="fiera", toro_cimarron="toro", salteador_camino="aldeano", arquera_camino="exploradora_nara", bruto_peaje="herrero_bram", guardia_muralla="guardia_orden", vanguardia_laton="guardia_orden", bobinador_carrete="adepto_circulo", saboteador_mecha="adepto_circulo", espectro_velado="espectro", guardian_coloso="guardian", acechador_depredador="acechador", esbirro_rearmado="esbirro_oseo", hechicero_lampara="hechicero", invocador_altar="invocador", viuda_tejedora="invocador", adepto_anillo="adepto_circulo")
    done = {}
    for cid in sys.argv[1:]:
        V = check(cid)
        P, h = profile(V)
        O, oh = profile(old_profile(OLD[cid])) if cid in OLD else (P, h)
        done[cid] = P / h
        print(f"  alto {h:.2f} (antes {oh:.2f}); ancho por octavo de altura, abajo->arriba: {np.round(P, 2).tolist()}")
        print(f"  antes: {np.round(O, 2).tolist()}  diferencia media {np.abs(P - O).mean():.2f} m")
        textures(cid)
    ids = list(done)
    for i, a in enumerate(ids):
        for b in ids[i + 1:]:
            print(f"silueta {a} vs {b}: diferencia media de ancho/alto {np.abs(done[a] - done[b]).mean():.2f}")
