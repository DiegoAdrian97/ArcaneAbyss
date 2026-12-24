"""SDF sobre grilla (numpy) + mallas directas (telas, tubos, esquirlas). Ejes: Z arriba, frente -Y, izquierda +X."""
import math

import numpy as np
from scipy.ndimage import map_coordinates
from skimage.measure import marching_cubes


def hsh(i, seed=0):
    h = (i[..., 0] * 73856093) ^ (i[..., 1] * 19349663) ^ (i[..., 2] * 83492791) ^ (seed * 2654435761)
    h = (h ^ (h >> 13)) * 1274126177
    return h ^ (h >> 16)


def vnoise(p, scale=1.0, seed=0):
    """Ruido de valor 3D en [-1,1]."""
    q = np.asarray(p, np.float64) * scale + seed * 17.13
    i = np.floor(q).astype(np.int64)
    f = q - i
    f = f * f * (3 - 2 * f)
    out = 0
    for c in range(8):
        o = np.array([c & 1, (c >> 1) & 1, (c >> 2) & 1])
        v = ((hsh(i + o) >> 8) & 0xffff) / 32767.5 - 1
        out = out + v * np.prod(np.where(o, f, 1 - f), axis=-1)
    return out


def worley(p, scale=1.0, seed=0):
    """F2-F1: ~0 en los bordes de celda (grietas)."""
    q = np.asarray(p, np.float64) * scale
    base = np.floor(q - 0.5).astype(np.int64)
    f1 = np.full(len(q), 9.0)
    f2 = np.full(len(q), 9.0)
    for c in range(8):
        cell = base + np.array([c & 1, (c >> 1) & 1, (c >> 2) & 1])
        h = hsh(cell, seed)
        pt = cell + np.stack([(h >> 3) & 1023, (h >> 13) & 1023, (h >> 23) & 1023], -1) / 1023.0
        d = np.linalg.norm(q - pt, axis=1)
        closer = d < f1
        f2 = np.where(closer, f1, np.minimum(f2, d))
        f1 = np.minimum(f1, d)
    return f2 - f1


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def rotm(deg):
    rx, ry, rz = np.radians(deg)
    cx, sx, cy, sy, cz, sz = math.cos(rx), math.sin(rx), math.cos(ry), math.sin(ry), math.cos(rz), math.sin(rz)
    X = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    Y = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Z = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return Z @ Y @ X


class Prim:
    def __init__(self, fn, mn, mx, bone, mat, k, sub):
        self.fn, self.mn, self.mx = fn, np.asarray(mn, float), np.asarray(mx, float)
        self.bone, self.mat, self.k, self.sub = bone, mat, k, sub


class Body:
    """Un grupo de primitivas fundidas -> una malla. rigid=hueso: sin mezcla de pesos."""

    def __init__(self, name, voxel, tris, mat, bone="chest", k=0.03, noise=(), rigid=None, blend=0.05, sharp=55):
        self.name, self.voxel, self.tris, self.mat, self.bone, self.k = name, voxel, tris, mat, bone, k
        self.noise, self.rigid, self.blend, self.sharp = noise, rigid, blend, sharp
        self.prims = []

    def _add(self, fn, mn, mx, bone, mat, k, sub):
        self.prims.append(Prim(fn, mn, mx, bone or self.bone, mat or self.mat, self.k if k is None else k, sub))

    def cap(self, a, b, r1, r2=None, bone=None, mat=None, k=None, sub=False, squash=None):
        """Cápsula de radio variable. squash=(sx,sy,sz) aplasta la sección."""
        a, b = np.array(a, float), np.array(b, float)
        r2 = r1 if r2 is None else r2
        s = np.ones(3) if squash is None else np.array(squash, float)
        d = (b - a) / s
        L = max(d @ d, 1e-9)

        def fn(p):
            q = (p - a) / s
            t = np.clip(q @ d / L, 0, 1)
            return (np.linalg.norm(q - t[:, None] * d, axis=1) - (r1 + (r2 - r1) * t)) * s.min()
        R = max(r1, r2) * s.max()
        self._add(fn, np.minimum(a, b) - R, np.maximum(a, b) + R, bone, mat, k, sub)

    def limb(self, pts, radii, bones=None, **kw):
        for i in range(len(pts) - 1):
            bone = bones[min(i, len(bones) - 1)] if bones else kw.get("bone")
            self.cap(pts[i], pts[i + 1], radii[i], radii[i + 1], **dict(kw, bone=bone))

    def ell(self, c, r, rot=(0, 0, 0), bone=None, mat=None, k=None, sub=False):
        c, r, R = np.array(c, float), np.array(r, float), rotm(rot)

        def fn(p):
            q = (p - c) @ R
            k0 = np.linalg.norm(q / r, axis=1)
            k1 = np.linalg.norm(q / (r * r), axis=1)
            return np.where(k0 < 1e-6, -r.min(), k0 * (k0 - 1) / np.maximum(k1, 1e-9))
        m = np.abs(R) @ r
        self._add(fn, c - m, c + m, bone, mat, k, sub)

    def box(self, c, half, rot=(0, 0, 0), round_=0.02, taper=0.0, bone=None, mat=None, k=None, sub=False, chisel=0, seed=0):
        """Caja redondeada; taper>0 la afina hacia -Z local; chisel=n cortes planos (piedra/metal golpeado)."""
        c, h, R = np.array(c, float), np.array(half, float), rotm(rot)
        rng = np.random.default_rng(seed + int(abs(c).sum() * 1000))
        cuts = []
        for _ in range(chisel):
            n = rng.choice((-1.0, 1.0), 3) * rng.uniform(0.2, 1.0, 3)
            n /= np.linalg.norm(n)
            cuts.append((n, float(np.abs(n) @ h) * rng.uniform(0.80, 0.93)))

        def fn(p):
            q = (p - c) @ R
            hh = h
            if taper:
                f = 1 - taper * np.clip((h[2] - q[:, 2]) / (2 * h[2]), 0, 1)
                hh = np.stack([h[0] * f, h[1] * f, np.full(len(q), h[2])], 1)
            d = np.abs(q) - hh + round_
            out = np.linalg.norm(np.maximum(d, 0), axis=1) + np.minimum(d.max(1), 0) - round_
            for n, off in cuts:
                out = np.maximum(out, q @ n - off)
            return out
        m = np.abs(R) @ h
        self._add(fn, c - m, c + m, bone, mat, k, sub)

    def torus(self, c, R_, r, rot=(0, 0, 0), bone=None, mat=None, k=None, sub=False):
        c, R = np.array(c, float), rotm(rot)

        def fn(p):
            q = (p - c) @ R
            return np.hypot(np.hypot(q[:, 0], q[:, 1]) - R_, q[:, 2]) - r
        m = np.abs(R) @ np.array([R_ + r, R_ + r, r])
        self._add(fn, c - m, c + m, bone, mat, k, sub)

    # ---------------------------------------------------------------- grilla
    def grid(self, voxel=None, pad=None):
        v = voxel or self.voxel
        adds = [p for p in self.prims if not p.sub]
        mn = np.min([p.mn for p in adds], axis=0) - 6 * v - 0.02
        mx = np.max([p.mx for p in adds], axis=0) + 6 * v + 0.02
        dims = np.ceil((mx - mn) / v).astype(int) + 1
        vol = np.full(dims, 1.0, np.float32)
        ax = [mn[i] + np.arange(dims[i]) * v for i in range(3)]
        for pr in self.prims:
            m = (pad if pad is not None else 3 * v) + pr.k
            i0 = np.clip(((pr.mn - m - mn) / v).astype(int), 0, dims - 1)
            i1 = np.clip(((pr.mx + m - mn) / v).astype(int) + 2, 1, dims)
            if (i1 <= i0).any():
                continue
            sl = tuple(slice(i0[i], i1[i]) for i in range(3))
            P = np.stack(np.meshgrid(*[ax[i][sl[i]] for i in range(3)], indexing="ij"), -1).reshape(-1, 3)
            d = pr.fn(P).astype(np.float32).reshape(vol[sl].shape)
            a = vol[sl]
            if pr.sub:
                a, d = a, -d
                k = max(pr.k * 0.5, 1e-4)
                h = np.clip(0.5 + 0.5 * (d - a) / k, 0, 1)
                vol[sl] = -((-d) * h + (-a) * (1 - h) - k * h * (1 - h))
            else:
                k = max(pr.k, 1e-4)
                h = np.clip(0.5 + 0.5 * (a - d) / k, 0, 1)
                vol[sl] = a * (1 - h) + d * h - k * h * (1 - h)
        for amp, scale, seed in self.noise:
            idx = np.nonzero(np.abs(vol) < amp * 2.5 + v)
            for s in range(0, len(idx[0]), 400000):
                ii = tuple(x[s:s + 400000] for x in idx)
                P = np.stack([ax[i][ii[i]] for i in range(3)], 1)
                vol[ii] += (amp * vnoise(P, scale, seed)).astype(np.float32)
        return Grid(vol, mn, v)


class Grid:
    def __init__(self, vol, origin, v):
        self.vol, self.o, self.v = vol, origin, v

    def __call__(self, P):
        c = (np.asarray(P) - self.o) / self.v
        return map_coordinates(self.vol, c.T, order=1, mode="constant", cval=1.0, prefilter=False)

    def grad(self, P, e=None):
        e = e or self.v
        g = np.stack([self(P + o) - self(P - o) for o in np.eye(3) * e], 1)
        return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-9)

    def curv(self, P, e):
        s = sum(self(P + o) + self(P - o) for o in np.eye(3) * e)
        return (s - 6 * self(P)) / e

    def mesh(self):
        V, F, _, _ = marching_cubes(self.vol, 0.0, spacing=(self.v,) * 3)
        return V + self.o, F[:, ::-1]


class Sheet:
    """Malla directa (tela, tubo, esquirla): vértices + caras + pesos por vértice {hueso: w}."""

    def __init__(self, name, V, F, W, mat, smooth_=True, veil=False, edge=None):
        self.name, self.V, self.F = name, np.asarray(V, float), [tuple(f) for f in F]
        self.W, self.mat, self.smooth, self.veil = W, mat, smooth_, veil
        self.edge = np.full(len(self.V), 9.0) if edge is None else np.asarray(edge, float)


def cloth(name, fn, nu, nv, weights, mat, ragged=0.25, seed=0, closed=False, veil=False, holes=0.0):
    """fn(u,v)->xyz, u,v en [0,1], v=0 arriba. ragged recorta el ruedo en jirones; edge=metros al ruedo."""
    rng = np.random.default_rng(seed)
    cut = rng.random(nu + 1) ** 2 * ragged
    cut[1::2] *= 0.35
    if closed:
        cut[-1] = cut[0]
    V, edge = [], []
    for j in range(nv + 1):
        for i in range(nu + 1):
            u = i / nu
            v = j / nv * (1 - cut[i] * (j / nv) ** 2)
            V.append(fn(u, v))
            edge.append(np.linalg.norm(np.subtract(fn(u, 1 - cut[i]), fn(u, v))))
    F = []
    n = nu + 1
    for j in range(nv):
        for i in range(nu):
            if holes and j > nv * 0.45 and rng.random() < holes * (j / nv):
                continue
            a = j * n + i
            F.append((a, a + n, a + n + 1, a + 1))
    V = np.array(V)
    W = [weights(p, (k % n) / nu, (k // n) / nv) for k, p in enumerate(V)]
    return Sheet(name, V, F, W, mat, veil=veil, edge=edge)


def tube(name, path, radii, bone, mat, seg=6, closed=False, smooth_=True):
    """Barrido circular. bone: nombre, o lista por punto."""
    pts = [np.array(p, float) for p in path]
    n = len(pts)
    radii = radii if isinstance(radii, (list, tuple)) else [radii] * n
    V, W, ref = [], [], None
    for i, p in enumerate(pts):
        d = pts[(i + 1) % n if closed else min(i + 1, n - 1)] - pts[(i - 1) % n if closed else max(i - 1, 0)]
        d = d / np.linalg.norm(d)
        if ref is None:
            ref = np.cross(d, (0.3, 0.5, 0.81))
        ref = ref - d * (ref @ d)
        ref /= np.linalg.norm(ref)
        o = np.cross(d, ref)
        b = bone[i] if isinstance(bone, (list, tuple)) else bone
        for k in range(seg):
            a = math.tau * k / seg
            V.append(p + (ref * math.cos(a) + o * math.sin(a)) * radii[i])
            W.append({b: 1.0})
    F = []
    for i in range(n if closed else n - 1):
        j = (i + 1) % n
        for k in range(seg):
            F.append((i * seg + k, i * seg + (k + 1) % seg, j * seg + (k + 1) % seg, j * seg + k))
    if not closed:
        e = (n - 1) * seg
        for k in range(1, seg - 1):  # abanico: las tangentes solo admiten tris/quads
            F.append((0, k + 1, k))
            F.append((e, e + k, e + k + 1))
    return Sheet(name, V, F, W, mat, smooth_)


def chain(name, a, b, bone, mat, link=0.09, thick=0.013, sag=0.0):
    a, b = np.array(a, float), np.array(b, float)
    n = max(1, int((np.linalg.norm(b - a) + sag * 1.3) / (link * 0.72)))
    pos = lambda t: a + (b - a) * t + np.array((0, 0, -4 * sag * t * (1 - t)))
    out = []
    for i in range(n):
        p, q = pos(i / n), pos((i + 1) / n)
        d = (q - p) / np.linalg.norm(q - p)
        x = np.cross(d, (0.31, 0.79, 0.53))
        x /= np.linalg.norm(x)
        if i % 2:
            x = np.cross(d, x)
        c, h = (p + q) / 2, link / 2
        pts = [c + d * math.cos(t) * h + x * math.sin(t) * link * 0.3 for t in np.linspace(0, math.tau, 8)[:-1]]
        bn = bone(i / n) if callable(bone) else bone
        out.append(tube(f"{name}{i}", pts, thick, bn, mat, seg=4, closed=True))
    return out


def shard(name, base, tip, r, bone, mat, seg=4, seed=0):
    """Esquirla facetada (vidrio, cristal, púa)."""
    rng = np.random.default_rng(seed)
    a, b = np.array(base, float), np.array(tip, float)
    d = (b - a) / np.linalg.norm(b - a)
    x = np.cross(d, (0.2, 0.9, 0.4))
    x /= np.linalg.norm(x)
    y = np.cross(d, x)
    V = [a, b]
    for k in range(seg):
        ang = math.tau * k / seg + rng.random() * 0.6
        V.append(a + (b - a) * rng.uniform(0.2, 0.45) + (x * math.cos(ang) + y * math.sin(ang)) * r * rng.uniform(0.6, 1.2))
    F = []
    for k in range(seg):
        i, j = 2 + k, 2 + (k + 1) % seg
        F += [(0, j, i), (i, j, 1)]
    return Sheet(name, V, F, [{bone: 1.0}] * len(V), mat, smooth_=False)
