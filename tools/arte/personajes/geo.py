"""Geometría en numpy sobre el cuerpo en T: recortes, cáscaras, lofts, tubos, placas. Frente -Y, θ=0 al frente, θ=+π/2 izquierda."""
import heapq
import math

import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

import mh
from mh import BI, BONES


def _ruido_c():
    """ruido.c compilado en /tmp: pintar una cara baja de minutos a segundos. Sin gcc devuelve None."""
    import ctypes
    import os
    import subprocess
    fuente = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ruido.c")
    lib = f"/tmp/personajes/ruido_{int(os.path.getmtime(fuente))}.so"
    try:
        if not os.path.exists(lib):
            os.makedirs("/tmp/personajes", exist_ok=True)
            subprocess.run(["gcc", "-O3", "-march=native", "-shared", "-fPIC", fuente, "-o", f"{lib}.{os.getpid()}", "-lm"], check=True)
            os.replace(f"{lib}.{os.getpid()}", lib)
        c = ctypes.CDLL(lib)
        d = np.ctypeslib.ndpointer(np.float64, flags="C_CONTIGUOUS")
        for f in (c.vnoise, c.cells):
            f.argtypes, f.restype = [d, ctypes.c_long, d], None
        return c
    except (OSError, subprocess.CalledProcessError):
        return None


_C = _ruido_c()


def vnoise(p, scale=1.0, seed=0):
    """Ruido de valor 3D en [-1,1] para arrays (...,3)."""
    q = np.asarray(p) * scale + seed * 17.13
    if _C is not None:
        q = np.ascontiguousarray(q, np.float64)
        out = np.empty(q.shape[:-1])
        _C.vnoise(q.reshape(-1, 3), out.size, out.reshape(-1))
        return out
    i = np.floor(q).astype(np.int64)
    f = q - i
    f = f * f * (3 - 2 * f)
    out = 0
    for c in range(8):
        o = np.array([c & 1, (c >> 1) & 1, (c >> 2) & 1])
        k = i + o
        h = (k[..., 0] * 73856093) ^ (k[..., 1] * 19349663) ^ (k[..., 2] * 83492791)
        h = (h ^ (h >> 13)) * 1274126177
        v = ((h >> 8) & 0xffff) / 32767.5 - 1
        w = np.prod(np.where(o, f, 1 - f), axis=-1)
        out = out + v * w
    return out


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def vnormals(V, F):
    fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
    N = np.zeros_like(V)
    for k in range(3):
        np.add.at(N, F[:, k], fn)
    return N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)


class Mesh:
    def __init__(self, name, V, F, UV, W, A=None, style=None, imp=1.0, budget=None, sharp=60.0):
        self.name, self.V, self.F, self.UV, self.W = name, np.asarray(V, float), np.asarray(F, int), np.asarray(UV, float), W
        self.A = A or {}
        self.style = style or {}
        self.imp, self.budget, self.sharp = imp, budget, sharp

    def normals(self):
        return vnormals(self.V, self.F)

    def clip(self, field):
        """Conserva donde field(V) <= 0, cortando triángulos (dobladillos limpios)."""
        s = field(self.V) if callable(field) else np.asarray(field, float)
        V, W = list(self.V), list(self.W)
        A = {k: list(v) for k, v in self.A.items()}
        cache = {}

        def cut(i, j):
            key = (min(i, j), max(i, j))
            if key not in cache:
                a, b = key
                t = s[a] / (s[a] - s[b])
                cache[key] = len(V)
                V.append(self.V[a] * (1 - t) + self.V[b] * t)
                W.append(self.W[a] * (1 - t) + self.W[b] * t)
                for k in A:
                    A[k].append(self.A[k][a] * (1 - t) + self.A[k][b] * t)
            return cache[key], t_of(i, j)

        def t_of(i, j):
            return s[i] / (s[i] - s[j])

        F, UV = [], []
        inside = s[self.F] <= 0
        for f, uv, ins in zip(self.F, self.UV, inside):
            if ins.all():
                F.append(tuple(f)); UV.append(uv)
                continue
            if not ins.any():
                continue
            poly, puv = [], []
            for k in range(3):
                i, j = f[k], f[(k + 1) % 3]
                if ins[k]:
                    poly.append(i); puv.append(uv[k])
                if ins[k] != ins[(k + 1) % 3]:
                    v, t = cut(i, j)
                    poly.append(v); puv.append(uv[k] * (1 - t) + uv[(k + 1) % 3] * t)
            for k in range(1, len(poly) - 1):
                F.append((poly[0], poly[k], poly[k + 1]))
                UV.append((puv[0], puv[k], puv[k + 1]))
        used = np.unique(np.array(F, int))
        remap = np.zeros(len(V), int)
        remap[used] = np.arange(len(used))
        self.V, self.W = np.array(V)[used], np.array(W)[used]
        self.A = {k: np.array(v)[used] for k, v in A.items()}
        self.F, self.UV = remap[np.array(F, int)], np.array(UV)
        return self

    def subdivide(self, relax=0.5):
        edges = {}
        n = len(self.V)
        mids = []
        F, UV = [], []
        for f, uv in zip(self.F, self.UV):
            m, mu = [], []
            for k in range(3):
                i, j = int(f[k]), int(f[(k + 1) % 3])
                key = (min(i, j), max(i, j))
                if key not in edges:
                    edges[key] = n + len(mids)
                    mids.append(key)
                m.append(edges[key]); mu.append((uv[k] + uv[(k + 1) % 3]) / 2)
            a, b, c = f
            F += [(a, m[0], m[2]), (m[0], b, m[1]), (m[2], m[1], c), (m[0], m[1], m[2])]
            UV += [(uv[0], mu[0], mu[2]), (mu[0], uv[1], mu[1]), (mu[2], mu[1], uv[2]), (mu[0], mu[1], mu[2])]
        a, b = np.array(mids).T
        self.V = np.vstack([self.V, (self.V[a] + self.V[b]) / 2])
        self.W = np.vstack([self.W, (self.W[a] + self.W[b]) / 2])
        self.A = {k: np.concatenate([v, (v[a] + v[b]) / 2]) for k, v in self.A.items()}
        self.F, self.UV = np.array(F), np.array(UV)
        if relax:
            self.relax(1, relax)
        return self

    def boundary(self):
        cnt = {}
        for f in self.F:
            for k in range(3):
                i, j = int(f[k]), int(f[(k + 1) % 3])
                cnt.setdefault((min(i, j), max(i, j)), []).append((i, j, f))
        return [v[0][:2] for v in cnt.values() if len(v) == 1]

    def neighbors(self):
        nb = [set() for _ in self.V]
        for a, b, c in self.F:
            nb[a].update((b, c)); nb[b].update((a, c)); nb[c].update((a, b))
        return nb

    def relax(self, it=1, amount=0.5):
        e = np.vstack([self.F[:, [0, 1]], self.F[:, [1, 2]], self.F[:, [2, 0]]])
        fixed = np.zeros(len(self.V), bool)
        for i, j in self.boundary():
            fixed[i] = fixed[j] = True
        for _ in range(it):
            acc, cnt = np.zeros_like(self.V), np.zeros(len(self.V))
            for a, b in ((0, 1), (1, 0)):
                np.add.at(acc, e[:, a], self.V[e[:, b]])
                np.add.at(cnt, e[:, a], 1)
            new = self.V + (acc / np.maximum(cnt, 1)[:, None] - self.V) * amount
            self.V = np.where(fixed[:, None], self.V, new)
        return self

    def edge_distance(self):
        nb = self.neighbors()
        d = np.full(len(self.V), 9.0)
        heap = []
        for i, j in self.boundary():
            for k in (i, j):
                d[k] = 0
                heap.append((0.0, k))
        heapq.heapify(heap)
        while heap:
            x, i = heapq.heappop(heap)
            if x > d[i] or x > 0.2:
                continue
            for j in nb[i]:
                y = x + float(np.linalg.norm(self.V[i] - self.V[j]))
                if y < d[j]:
                    d[j] = y
                    heapq.heappush(heap, (y, j))
        self.A["edge"] = d
        return d

    def offset(self, amount):
        a = amount(self.V) if callable(amount) else amount
        self.V = self.V + self.normals() * (np.asarray(a)[..., None] if np.ndim(a) else a)
        return self

    def hem(self, depth=0.008, lip=0.003):
        """Vuelve los bordes abiertos hacia adentro (grosor visible) y levanta un labio."""
        if "edge" not in self.A:
            self.edge_distance()
        N = self.normals()
        bnd = self.boundary()
        if not bnd:
            return self
        ids = sorted({k for e in bnd for k in e})
        pos = {k: len(self.V) + n for n, k in enumerate(ids)}
        inner = self.V[ids] - N[ids] * depth
        self.V[ids] += N[ids] * lip
        uvmap = {}
        for f, uv in zip(self.F, self.UV):
            for k in range(3):
                uvmap[(int(f[k]), int(f[(k + 1) % 3]))] = (uv[k], uv[(k + 1) % 3])
        F, UV = [], []
        for i, j in bnd:
            a, b = uvmap[(i, j)]
            F += [(j, i, pos[i]), (j, pos[i], pos[j])]
            d = (a - b)[::-1] * (1, -1)
            d = d / (np.linalg.norm(d) + 1e-12) * depth * 0.5 * min(np.linalg.norm(a - b) / (np.linalg.norm(self.V[i] - self.V[j]) + 1e-9), 5.0)  # aristas colapsadas
            UV += [(b, a, a + d), (b, a + d, b + d)]
        self.V = np.vstack([self.V, inner])
        self.W = np.vstack([self.W, self.W[ids]])
        self.A = {k: np.concatenate([v, v[ids]]) for k, v in self.A.items()}
        self.F, self.UV = np.vstack([self.F, F]), np.concatenate([self.UV, UV])
        return self


def grid(P, closed_u=False, flip=False):
    """P (nv, nu, 3) -> V, F, UV en metros."""
    nv, nu = P.shape[:2]
    V = P.reshape(-1, 3)
    cu = nu + 1 if closed_u else nu
    Q = np.concatenate([P, P[:, :1]], 1) if closed_u else P
    du = np.linalg.norm(np.diff(Q, axis=1), axis=2).mean(0)
    u = np.concatenate([[0], np.cumsum(du)])
    dv = np.linalg.norm(np.diff(P, axis=0), axis=2).mean(1)
    v = np.concatenate([[0], np.cumsum(dv)])
    F, UV = [], []
    for r in range(nv - 1):
        for c in range(cu - 1):
            a, b = r * nu + c, r * nu + (c + 1) % nu
            d, e = a + nu, b + nu
            ua, ub = (u[c], v[r]), (u[c + 1], v[r])
            ud, ue = (u[c], v[r + 1]), (u[c + 1], v[r + 1])
            for tri, t in (((a, b, e), (ua, ub, ue)), ((a, e, d), (ua, ue, ud))):
                F.append(tri[::-1] if flip else tri)
                UV.append(t[::-1] if flip else t)
    return V.copy(), np.array(F), np.array(UV)


def merge(name, meshes, **kw):
    F, off = [], 0
    for m in meshes:
        F.append(m.F + off)
        off += len(m.V)
    keys = set().union(*[m.A.keys() for m in meshes])
    A = {k: np.concatenate([m.A.get(k, np.full(len(m.V), 9.0 if k == "edge" else 0.0)) for m in meshes]) for k in keys}
    return Mesh(name, np.vstack([m.V for m in meshes]), np.vstack(F), np.concatenate([m.UV for m in meshes]),
                np.vstack([m.W for m in meshes]), A, meshes[0].style, **kw)


class Ctx:
    """Cuerpo en T + utilidades para vestirlo. `parts` es la lista de mallas del personaje."""

    def __init__(self, V, J, Wm, Wmh, detail_seed=1):
        self.J = J
        self.rng = np.random.default_rng(detail_seed)
        self.parts = []
        _, VT, groups = mh.base()
        quads = groups["body"]
        ids = np.unique([v for f in quads for v, _ in f])
        remap = np.full(len(V), -1)
        remap[ids] = np.arange(len(ids))
        F, UV = [], []
        for f in quads:
            for k in range(1, len(f) - 1):
                tri = (f[0], f[k], f[k + 1])
                F.append([remap[v] for v, _ in tri])
                UV.append([VT[t] for _, t in tri])
        A = {}
        for name, pre in (("lip", "oris"), ("lid", "orbicularis"), ("jawm", "jaw"), ("tongue", "tongue")):
            w = sum(v for k, v in Wmh.items() if k.startswith(pre))
            A[name] = np.clip(w[ids], 0, 1)
        self.body = Mesh("body", V[ids], np.array(F), np.array(UV), Wm[ids], A)
        hn = mh.base()[2]
        self.eye = {}
        for s in "lr":
            e = np.unique([v for f in hn[f"helper-{s}-eye"] for v, _ in f])
            c = V[e].mean(0)
            self.eye[s] = (c, float(np.linalg.norm(V[e] - c, axis=1).mean()))
        self.N = self.body.normals()
        self.kd = KDTree(len(self.body.V))
        for i, p in enumerate(self.body.V):
            self.kd.insert(p, i)
        self.kd.balance()
        self.bvh = BVHTree.FromPolygons(self.body.V.tolist(), self.body.F.tolist())
        # puntos de referencia
        lip = self.body.A["lip"]
        self.mouth = (self.body.V * lip[:, None]).sum(0) / lip.sum()
        head = self.body.W[:, BI["head"]] > 0.9
        self.top = float(self.body.V[:, 2].max())
        eyes = (self.eye["l"][0] + self.eye["r"][0]) / 2
        self.eyes = eyes
        front = head & (np.abs(self.body.V[:, 0]) < 0.012)
        chin = front & (self.body.V[:, 2] < self.mouth[2] - 0.015) & (self.body.V[:, 1] < self.mouth[1] + 0.02)
        self.chin = self.body.V[chin][:, 2].min() if chin.any() else self.mouth[2] - 0.05
        self.neck_z = float(J["head"][2])
        hv = self.body.V[head & (self.body.V[:, 2] > eyes[2])]
        self.skull = (np.array([0, (hv[:, 1].min() + hv[:, 1].max()) / 2, eyes[2] + 0.01]),
                      np.array([np.abs(hv[:, 0]).max(), (hv[:, 1].max() - hv[:, 1].min()) / 2, self.top - eyes[2] - 0.01]))
        self.shoulder = abs(float(J["upperarm.l"][0]))
        self.elbow = abs(float(J["lowerarm.l"][0]))
        self.wrist = abs(float(J["hand.l"][0]))
        self.hip_z = float(J["upperleg.l"][2])
        self.knee_z = float(J["lowerleg.l"][2])
        self.ankle_z = float(J["foot.l"][2])
        self.waist_z = float(J["spine"][2]) + 0.03
        self.chest_z = float(J["upperarm.l"][2]) - 0.1
        self.sh_z = float(J["upperarm.l"][2])
        torso = sum(self.body.W[:, BI[b]] for b in ("hips", "spine", "chest", "head"))
        legs = sum(self.body.W[:, BI[f"{b}.{s}"]] for b in ("upperleg", "lowerleg", "foot", "toes") for s in "lr")
        self._core = self.body.V[torso + legs > 0.6]

    # ---- pesos ----
    def weights(self, P, k=8):
        W = np.zeros((len(P), len(BONES)))
        for i, p in enumerate(P):
            near = self.kd.find_n(p, k)
            d = np.array([1 / (n[2] ** 2 + 1e-5) for n in near])
            W[i] = (d[:, None] * self.body.W[[n[1] for n in near]]).sum(0) / d.sum()
        return W

    def rigid(self, n, bone):
        W = np.zeros((n, len(BONES)))
        W[:, BI[bone]] = 1
        return W

    def weigh(self, P, w):
        if w is None:
            return self.weights(P)
        if isinstance(w, str):
            return self.rigid(len(P), w)
        if isinstance(w, dict):
            W = np.zeros((len(P), len(BONES)))
            for b, x in w.items():
                W[:, BI[b]] = x
            return W
        return w(P)

    def add(self, m):
        self.parts.append(m)
        return m

    # ---- cáscaras del cuerpo ----
    def shell(self, name, style, field, off=0.008, folds=None, sub=1, hem=0.008, relax=2, budget=900, add=True, **kw):
        """Prenda que sale del cuerpo: recorta por `field` (<=0 adentro), engorda `off` y arruga con `folds`."""
        b = self.body
        m = Mesh(name, b.V.copy(), b.F.copy(), b.UV.copy(), b.W.copy(), {}, style, budget=budget, **kw)
        m.clip(field(m.V))
        if relax:
            m.relax(relax, 0.6)
        m.offset(off)
        for _ in range(sub):
            m.subdivide(0.4)
        if folds:
            m.offset(folds(m.V))
        m.edge_distance()
        if hem:
            m.hem(hem)
        if add:
            self.add(m)
        return m

    # ---- perfiles y lofts ----
    def profile(self, z, pts=None, slab=0.035, n=64, xmax=None):
        """Contorno convexo del cuerpo (sin brazos) a la altura z: (centro xy, radio por θ)."""
        P = self._core if pts is None else pts
        sel = P[np.abs(P[:, 2] - z) < slab]
        if xmax:
            sel = sel[np.abs(sel[:, 0]) < xmax]
        if len(sel) < 6:
            return np.array([0.0, 0.0]), np.full(n, 0.05)
        c = np.array([0.0, (sel[:, 1].min() + sel[:, 1].max()) / 2])
        th = np.arange(n) * 2 * math.pi / n
        d = np.stack([np.sin(th), -np.cos(th)], 1)
        h = (d @ (sel[:, :2] - c).T).max(1)
        cosm = d @ d.T
        with np.errstate(divide="ignore"):
            r = np.where(cosm > 0.25, h[None, :] / np.where(cosm > 0.25, cosm, 1), np.inf).min(1)
        return c, r

    def loft(self, name, style, z0, z1, off=0.02, nz=40, nu=96, theta=None, flare=0.0, folds=0.0, nfold=11,
             w=None, grow=True, thick=0.006, budget=900, xmax=None, shape=None, jag=0.0, add=True, seed=0, **kw):
        """Tubo de tela de z0 (arriba) a z1 (abajo) ajustado al cuerpo. theta=(a,b) en radianes lo abre.
        flare: ensanche al pie (m). folds: profundidad de pliegues al pie. shape(t,th)->radio extra."""
        zs = np.linspace(z0, z1, nz)
        closed = theta is None
        th = np.arange(nu) * 2 * math.pi / nu if closed else np.linspace(theta[0], theta[1], nu)
        P = np.zeros((nz, nu, 3))
        prev = None
        phase = self.rng.uniform(0, 6, 3)
        for k, z in enumerate(zs):
            t = (z0 - z) / max(z0 - z1, 1e-6)
            c, r = self.profile(max(z, self.knee_z) if grow else z, xmax=xmax)
            if grow and prev is not None:
                r = np.maximum(r, prev[1] * 0.995)
                c = prev[0] * 0.6 + c * 0.4
            prev = (c, r)
            rr = np.interp(th, np.arange(65) * 2 * math.pi / 64, np.append(r, r[0]), period=2 * math.pi)
            fold = np.sin(th * nfold + phase[0] + 1.3 * np.sin(th * 3 + phase[1])) * 0.7 + \
                np.sin(th * (nfold * 2 + 1) + phase[2] + t * 3) * 0.3
            rad = rr + off + flare * t ** 1.4 + folds * fold * (0.12 + 0.88 * t)
            if shape:
                rad = rad + shape(t, th)
            zz = z + (jag * t ** 6) * vnoise(np.stack([th * 4, th * 0, th * 0 + seed], 1), 1.6)
            P[k] = np.stack([c[0] + np.sin(th) * rad, c[1] - np.cos(th) * rad, zz if np.ndim(zz) else np.full(nu, zz)], 1)
        V, F, UV = grid(P, closed_u=closed, flip=True)
        m = Mesh(name, V, F, UV, self.weigh(V, w or self.skirt_weights), {}, style, budget=budget, **kw)
        m.edge_distance()
        if thick:
            if closed:
                m.hem(thick * 2.5, 0.0)
            else:
                inner = Mesh(name, m.V - m.normals() * thick, m.F[:, ::-1].copy(), m.UV[:, ::-1].copy() + (m.UV[..., 0].max() + 0.05, 0),
                             m.W.copy(), {k: v.copy() for k, v in m.A.items()}, style)
                bnd = m.boundary()
                nv = len(m.V)
                F2, U2 = [], []
                for i, j in bnd:
                    F2 += [(j, i, i + nv), (j, i + nv, j + nv)]
                    q = np.array([V[i][:2], V[j][:2], V[i][:2] + 0.006])
                    U2 += [q, q]
                m = merge(name, [m, inner], budget=budget * 2 if budget else None, **kw)
                m.F = np.vstack([m.F, F2])
                m.UV = np.concatenate([m.UV, U2])
        if add:
            self.add(m)
        return m

    def skirt_weights(self, P, split=0.11, legk=0.85):
        """Faldas y túnicas: cadera arriba, muslos/canillas según lado y altura."""
        W = self.weights(P)
        below = P[:, 2] < self.waist_z - 0.02
        x = P[below, 0]
        z = P[below, 2]
        legs = smooth(self.hip_z + 0.06, self.knee_z + 0.05, z) * legk
        shin = smooth(self.knee_z + 0.06, self.knee_z - 0.18, z) * 0.55
        left = smooth(-split, split, x)
        nw = np.zeros((below.sum(), len(BONES)))
        hipw = smooth(self.hip_z - 0.02, self.waist_z, z)
        nw[:, BI["spine"]] = hipw * 0.5 * (1 - legs)
        nw[:, BI["hips"]] = (1 - legs) - nw[:, BI["spine"]]
        for s, side in (("l", left), ("r", 1 - left)):
            nw[:, BI[f"upperleg.{s}"]] = legs * side * (1 - shin)
            nw[:, BI[f"lowerleg.{s}"]] = legs * side * shin
        W[below] = nw
        return W

    def band(self, name, style, z, height=0.05, off=0.02, thick=0.012, tilt=0.0, w=None, xmax=None, theta=None, budget=300, pts=None):
        """Cinturón / faja / collar que sigue el contorno a la altura z."""
        c, r = self.profile(z, xmax=xmax, pts=pts)
        closed = theta is None
        nu = 72
        th = np.arange(nu) * 2 * math.pi / nu if closed else np.linspace(*theta, nu)
        rr = np.interp(th, np.arange(64) * 2 * math.pi / 64, r, period=2 * math.pi) + off
        prof = [(-thick * 0.9, height / 2), (0, height / 2), (thick * 0.35, height * 0.36), (thick * 0.35, -height * 0.36),
                (0, -height / 2), (-thick * 0.9, -height / 2)]
        P = np.array([np.stack([c[0] + np.sin(th) * (rr + dr), c[1] - np.cos(th) * (rr + dr),
                                z + dz + tilt * np.cos(th)], 1) for dr, dz in prof])
        V, F, UV = grid(P, closed_u=closed, flip=True)
        return self.add(Mesh(name, V, F, UV, self.weigh(V, w), {}, style, budget=budget))

    def tube(self, name, style, path, radii, n=12, w=None, caps=True, squash=1.0, up=(0, 0, 1), budget=None, add=True,
             twist=0.0, **kw):
        """Tubo por `path` con radio por punto; squash aplasta en la dirección `up` (correas, mechones)."""
        path = np.asarray(path, float)
        radii = np.broadcast_to(np.asarray(radii, float), (len(path),))
        T = np.gradient(path, axis=0)
        T /= np.maximum(np.linalg.norm(T, axis=1, keepdims=True), 1e-9)
        up = np.broadcast_to(np.asarray(up, float), path.shape)
        B = np.cross(T, up)
        bad = np.linalg.norm(B, axis=1) < 1e-4
        B[bad] = np.cross(T[bad], (1, 0, 0))
        B /= np.maximum(np.linalg.norm(B, axis=1, keepdims=True), 1e-9)  # puntos repetidos en la trayectoria
        N = np.cross(B, T)
        a = np.arange(n) * 2 * math.pi / n
        rings = [path[i] + (np.cos(a + twist * i)[:, None] * B[i] + np.sin(a + twist * i)[:, None] * N[i] * squash) * radii[i]
                 for i in range(len(path))]
        if caps:
            rings = [path[0] + (rings[0] - path[0]) * 0.05] + rings + [path[-1] + (rings[-1] - path[-1]) * 0.05]
        V, F, UV = grid(np.array(rings), closed_u=True, flip=False)
        m = Mesh(name, V, F, UV, self.weigh(V, w), {}, style, budget=budget, **kw)
        if add:
            self.add(m)
        return m

    def ellipsoid(self, name, style, c, r, w, rot=None, pow_=1.0, nu=20, nv=12, vmin=-1.0, vmax=1.0, thick=0.0,
                  budget=None, add=True, **kw):
        """(super)elipsoide; vmin/vmax en [-1,1] recorta casquetes (yelmos, hombreras). pow_<1 = caja redondeada."""
        sp = lambda x: np.sign(x) * np.abs(x) ** pow_
        lat = np.linspace(vmin, vmax, nv) * math.pi / 2
        lon = np.arange(nu) * 2 * math.pi / nu
        P = np.stack([sp(np.cos(lat))[:, None] * sp(np.sin(lon))[None, :] * r[0],
                      -sp(np.cos(lat))[:, None] * sp(np.cos(lon))[None, :] * r[1],
                      np.repeat(sp(np.sin(lat))[:, None], nu, 1) * r[2]], -1)
        if rot is not None:
            P = P @ np.asarray(rot).T
        P = P + c
        V, F, UV = grid(P, closed_u=True, flip=False)
        m = Mesh(name, V, F, UV, self.weigh(V, w), {}, style, budget=budget, **kw)
        if thick:
            m.edge_distance()
            m.hem(thick, 0.0)
        if add:
            self.add(m)
        return m

    def box(self, name, style, c, half, w, rot=None, pow_=0.35, **kw):
        return self.ellipsoid(name, style, c, half, w, rot=rot, pow_=pow_, nu=kw.pop("nu", 20), nv=kw.pop("nv", 12), **kw)

    def surface(self, p, off=0.0):
        """Punto del cuerpo más cercano, separado `off` por la normal."""
        loc, n, _, _ = self.bvh.find_nearest(Vector(p))
        return np.array(loc + n * off)

    def ray(self, origin, direction, off=0.0):
        hit = self.bvh.ray_cast(Vector(origin), Vector(direction).normalized())
        if hit[0] is None:
            return None
        return np.array(hit[0] - Vector(direction).normalized() * off)

    def front(self, x, z, off=0.01):
        p = self.ray((x, -1.0, z), (0, 1, 0), off)
        return np.array((x, 0.0, z)) if p is None else p
