"""Doce peinados y cuatro barbas propios: tarjetas guiadas sobre el cráneo + casquete + trenza, con nuestro atlas de pelo.

Cada vértice lleva color (R = raíz..punta, G = cobertura, B = luz por capa) y la UV va raíz (arriba) -> punta."""
import math

import numpy as np
from mathutils import Vector

from geo import smooth, vnoise

FRANJA = dict(casquete=0, mechon=1, sueltos=2, barba=3)


class Pelo:
    def __init__(self, cab, seed):
        """cab: caras.Cabeza densa (V, F, N, bvh, marcas)."""
        self.c = cab
        self.rng = np.random.default_rng(seed)
        self.V, self.F, self.UV, self.C, self.NR, self.peso = [], [], [], [], [], []
        self.centro = np.array((0, cab.centro[1], cab.m["ojo_l"][2] + 0.015))

    # ---- utilidades ----
    def cerca(self, p):
        loc, nrm, f, _ = self.c.bvh.find_nearest(Vector(p))
        a, b, c = self.c.F[f]
        n = self.c.N[a] + self.c.N[b] + self.c.N[c]
        return np.array(loc), n / np.linalg.norm(n)

    def vert(self, p, uv, color, n):
        self.V.append(p)
        self.C.append(color)
        self.NR.append(n / (np.linalg.norm(n) + 1e-9))
        return (len(self.V) - 1, uv)

    def tri(self, a, b, c):
        self.F.append((a[0], b[0], c[0]))
        self.UV.append((a[1], b[1], c[1]))

    def quad(self, a, b, c, d):
        self.tri(a, b, c)
        self.tri(a, c, d)

    def cinta(self, path, normals, ancho, franja, capa, raiz=0.0, punta=1.0, cobertura=1.0, sub=None, v0=0.0, v1=1.0):
        """Tarjeta a lo largo de `path`."""
        r = self.rng
        if franja == "casquete":
            sub = sub or r.uniform(0.3, 0.55)
            u0 = (FRANJA[franja] + r.uniform(0, 1 - sub)) * 0.25
            u1 = u0 + sub * 0.25
        else:  # una mecha entera
            u0 = (FRANJA[franja] + r.integers(4) * 0.25) * 0.25 + 0.001
            u1 = u0 + 0.0605
            if r.random() < 0.5:
                u0, u1 = u1, u0
        n = len(path)
        if n >= 5:  # una mecha larga cae en curva: sin los quiebres de ir pegada a la cabeza y después soltarse
            Q = np.array(path)
            for _ in range(10):
                Q[1:-1] = Q[1:-1] * 0.5 + (Q[:-2] + Q[2:]) * 0.25
            path = list(Q)
        fila = []
        for i, (p, nr) in enumerate(zip(path, normals)):
            t = i / (n - 1)
            d = path[min(i + 1, n - 1)] - path[max(i - 1, 0)]
            side = np.cross(d, nr)
            side /= np.linalg.norm(side) + 1e-9
            w = ancho * (1 - 0.45 * t ** 2) * (0.8 + 0.2 * min(t * 4, 1)) / 2
            col = (raiz + (punta - raiz) * t, cobertura, capa)
            ns = nr * 0.55 + self.hacia_fuera(p) * 0.45
            v = v0 + (v1 - v0) * t
            fila.append((self.vert(p - side * w, (u0, v), col, ns), self.vert(p + side * w, (u1, v), col, ns)))
        for (a, b), (c, d) in zip(fila, fila[1:]):
            self.quad(a, b, d, c)

    def hacia_fuera(self, p):
        d = p - self.centro
        return d / (np.linalg.norm(d) + 1e-9)

    def guia(self, raiz, flujo, largo, seg, alto, vuela=0.0, gravedad=0.0, onda=0.0):
        """Recorre la superficie desde `raiz` siguiendo flujo(p) a `alto` metros de la piel."""
        p, n = self.cerca(raiz)
        P, N = [p + n * 0.0015], [n]
        paso = largo / seg
        fase = self.rng.uniform(0, 6.3)
        for i in range(1, seg + 1):
            t = i / seg
            d = flujo(P[-1])
            d = d - n * (d @ n)
            d /= np.linalg.norm(d) + 1e-9
            q = P[-1] + d * paso + np.array((0, 0, -1)) * gravedad * paso * t
            if onda:
                q += np.cross(d, n) * math.sin(t * 7 + fase) * onda
            s, n = self.cerca(q)
            h = (q - s) @ n
            want = 0.0015 + alto * math.sin(math.pi * min(t * 0.8, 1) * 0.75) + vuela * t * t
            if h < want or h < 0.03:
                q = s + n * max(want, h if gravedad else want)
            P.append(q)
            N.append(n)
        return P, N

    def muestrear(self, mascara, n):
        """n puntos repartidos sobre los triángulos cuya máscara(puntos) > 0, separados entre sí."""
        V, F = self.c.V, self.c.F
        cen = V[F].mean(1)
        w = mascara(cen)
        area = np.linalg.norm(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), axis=1) * np.clip(w, 0, 1)
        idx = self.rng.choice(len(F), n * 5, p=area / area.sum())
        r1, r2 = np.sqrt(self.rng.random(n * 5)), self.rng.random(n * 5)
        P = V[F[idx, 0]] * (1 - r1)[:, None] + V[F[idx, 1]] * (r1 * (1 - r2))[:, None] + V[F[idx, 2]] * (r1 * r2)[:, None]
        sel = [0]
        d = np.linalg.norm(P - P[0], axis=1)
        for _ in range(n - 1):
            k = int(np.argmax(d))
            sel.append(k)
            d = np.minimum(d, np.linalg.norm(P - P[k], axis=1))
        return P[sel]

    def casquete(self, linea, flujo_uv, alto, tris, capa=0.55):
        """Base opaca pegada al cráneo, que se deshace en la línea del pelo."""
        import caras
        V, F = self.c.V, self.c.F
        d = V[:, 2] - linea(V)
        usa = (d[F] > -0.012).all(1)
        ids = np.unique(F[usa])
        remap = np.full(len(V), -1)
        remap[ids] = np.arange(len(ids))
        sF = remap[F[usa]]
        sV = V[ids]
        borde = np.exp(-((sV[:, 2] - linea(sV) - 0.004) / 0.012) ** 2)
        keep = caras.reducir(sV, sF, None, tris, 1 + 40 * borde)[0]
        base = len(self.V)
        uniq = np.unique(keep)
        for v in uniq:
            p = sV[v]
            n = self.c.N[ids[v]]
            s = float(p[2] - linea(p[None])[0])
            # el azar deshace la línea del pelo en vez de cortarla recta
            cob = float(smooth(-0.009, 0.026, s + vnoise(p[None], 260, 71)[0] * 0.004))
            h = 0.0028 + alto(p) * float(smooth(0.0, 0.05, s))  # menos de 2,5 mm y los triángulos se hunden en el cráneo
            self.vert(p + n * h, (0, 0), (float(smooth(0, 0.14, s)) * 0.35, cob, capa), n * 0.6 + self.hacia_fuera(p) * 0.4)
        pos = {v: base + i for i, v in enumerate(uniq)}
        for f in keep:
            uv = []
            for v in f:
                u, v_ = flujo_uv(sV[v])
                uv.append((u, v_))
            us = [u for u, _ in uv]
            self.F.append(tuple(pos[v] for v in f))
            self.UV.append(tuple(((FRANJA["casquete"] + 0.04 + 0.92 * u) * 0.25, min(v_, 0.7)) for u, v_ in uv))

    def malla(self):
        return (np.array(self.V), np.array(self.F), np.array(self.UV, float), np.array(self.C, float), np.array(self.NR))


def _pingpong(x):
    x = x % 2.0
    return 2 - x if x > 1 else x


def corto(cab, seed=3):
    """Hombre: corto, peinado hacia adelante y al costado, despeinado. Capas: casquete, mechones, sueltos."""
    P = Pelo(cab, seed)
    m = cab.m
    linea = m["linea_pelo"]
    ez = m["ojo_l"][2]
    corona = P.cerca((0.012, P.centro[1] + 0.035, cab.top + 0.02))[0]

    def flujo(p):
        d = p - corona
        lado = -0.55 if p[0] < 0.028 else 0.5  # raya a la izquierda
        adelante = smooth(-0.02, 0.05, corona[1] - p[1])
        d = d / (np.linalg.norm(d) + 1e-9)
        return d + np.array((lado, -0.5, -0.15)) * adelante + np.array((0, 0, -0.5)) * smooth(0.04, 0.075, abs(p[0]))

    def uv(p):
        d = p - corona
        az = math.atan2(d[0], d[1])
        return _pingpong(az * 2.6), float(np.linalg.norm(d)) / 0.2

    def alto(p):
        return 0.0015 + 0.006 * float(smooth(ez + 0.05, ez + 0.11, p[2]))

    P.casquete(linea, uv, alto, 560)

    def zona(Q):
        return smooth(0.002, 0.014, Q[:, 2] - linea(Q))

    for p in P.muestrear(zona, 420):
        arriba = float(smooth(ez + 0.06, ez + 0.11, p[2]))
        largo = (0.022 + 0.040 * arriba) * P.rng.uniform(0.75, 1.3)
        path, nr = P.guia(p, flujo, largo, 2, 0.003 + 0.008 * arriba, vuela=0.005 * arriba * P.rng.random(), onda=0.0012)
        P.cinta(path, nr, P.rng.uniform(0.009, 0.014), "mechon", P.rng.uniform(0.6, 1.0), punta=0.9)
    for p in P.muestrear(lambda Q: np.exp(-((Q[:, 2] - linea(Q) - 0.003) / 0.006) ** 2), 100):  # borde y patillas
        path, nr = P.guia(p, flujo, P.rng.uniform(0.012, 0.026), 2, 0.0025, vuela=0.002)
        P.cinta(path, nr, 0.009, "sueltos", 0.75, raiz=0.1, punta=0.8, cobertura=0.9, v1=0.9)
    return P.malla()


def trenza(cab, seed=5):
    """Mujer: tirado hacia la nuca y trenza gruesa sobre el hombro izquierdo, con mechones sueltos en la cara."""
    P = Pelo(cab, seed)
    m = cab.m
    linea = m["linea_pelo"]
    ez = m["ojo_l"][2]
    mz = m["menton"][2]
    nudo = P.cerca((0.022, P.centro[1] + 0.13, ez - 0.055))[0]
    nudo = nudo + (0.008, 0.018, 0)

    def flujo(p):
        d = nudo - p
        d = d / (np.linalg.norm(d) + 1e-9)
        atras = smooth(P.centro[1] + 0.03, P.centro[1] - 0.05, p[1])
        lado = 1.0 if p[0] > -0.01 else -1.0
        return d + np.array((lado * 0.5, 0.6, 0.0)) * atras

    def uv(p):
        d = nudo - p
        az = math.atan2(p[0], p[2] - nudo[2])
        return _pingpong(az * 3.0), 0.7 - min(float(np.linalg.norm(d)) / 0.22, 1.0) * 0.7

    def alto(p):
        return 0.004 + 0.006 * float(smooth(ez + 0.05, ez + 0.11, p[2]))

    P.casquete(linea, uv, alto, 620)

    def zona(Q):
        return smooth(0.0, 0.012, Q[:, 2] - linea(Q))

    for p in P.muestrear(zona, 72):
        largo = min(float(np.linalg.norm(nudo - p)) * 1.05, 0.17)
        path, nr = P.guia(p, flujo, max(largo, 0.03), 5, P.rng.uniform(0.004, 0.011))
        P.cinta(path, nr, P.rng.uniform(0.020, 0.030), "mechon", P.rng.uniform(0.55, 1.0), punta=0.7, v1=0.85)
    for p in P.muestrear(lambda Q: np.exp(-((Q[:, 2] - linea(Q) - 0.004) / 0.005) ** 2), 60):
        path, nr = P.guia(p, flujo, P.rng.uniform(0.018, 0.04), 2, 0.002, vuela=0.002)
        P.cinta(path, nr, 0.009, "sueltos", 0.8, raiz=0.0, punta=0.4, cobertura=0.7, v1=0.85)
    # mechones que enmarcan la cara
    for sx, z, ln in ((1, 0.070, 0.12), (-1, 0.066, 0.14)):
        p = m["front"](sx * 0.05, ez + z)
        for k in range(2):
            path, nr = P.guia(p + (sx * 0.004 * k, 0.004 * k, -0.004 * k), lambda q: np.array((sx * 0.55, 0.15, -1.0)),
                              ln * (1 - 0.18 * k), 6, 0.006, vuela=0.012 + 0.006 * k, gravedad=0.5, onda=0.0022)
            P.cinta(path, nr, 0.013 - 0.004 * k, "mechon" if k == 0 else "sueltos", 1.0,  # capa 1 exacta: no da sombra
                     punta=1.0, v1=1.0)

    # trenza: recorrido desde la nuca, por el costado del cuello, al pecho
    cuello = m["menton"]
    trenzar(P, [nudo, (0.062, P.centro[1] + 0.085, mz + 0.01), (0.078, P.centro[1] + 0.01, mz - 0.045),
                (0.083, cuello[1] + 0.028, mz - 0.10), (0.082, cuello[1] - 0.002, mz - 0.17), (0.078, cuello[1] - 0.006, mz - 0.235)])
    return P.malla()


def trenzar(P, puntos, R=0.019, n=46, fina=0.55, paso=0.062, atada=True, mira=(0, -1.0, 0.15)):
    """Trenza de tres cabos a lo largo de `puntos`; con atadura de cuero y penacho si termina suelta."""
    pts = np.array(puntos, float)
    s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1))])
    u = np.linspace(0, s[-1], n)
    path = np.stack([np.interp(u, s, pts[:, k]) for k in range(3)], 1)
    for _ in range(3):
        path[1:-1] = (path[:-2] + path[1:-1] * 2 + path[2:]) / 4
    T = np.gradient(path, axis=0)
    T /= np.linalg.norm(T, axis=1, keepdims=True)
    A = np.cross(T, mira)
    A /= np.linalg.norm(A, axis=1, keepdims=True)
    B = np.cross(A, T)
    taper = np.linspace(1.0, fina, n)
    lados = 6
    for k in range(3):
        ph = u / paso * 2 * math.pi + k * 2 * math.pi / 3
        eje = path + (A * (np.sin(ph) * R * 0.66 * taper)[:, None] + B * (np.sin(2 * ph) * R * 0.34 * taper)[:, None])
        Tk = np.gradient(eje, axis=0)
        Tk /= np.linalg.norm(Tk, axis=1, keepdims=True)
        anillos = []
        for i in range(n):
            a = np.cross(Tk[i], B[i])
            a /= np.linalg.norm(a)
            b = np.cross(Tk[i], a)
            rr = R * 0.60 * taper[i] * (0.9 + 0.1 * math.sin(ph[i] * 2))
            fila = []
            for j in range(lados + 1):
                th = j / lados * 2 * math.pi
                d = a * math.cos(th) + b * math.sin(th)
                fila.append(P.vert(eje[i] + d * rr, ((0.02 + 0.21 * _pingpong(j / lados * 2 + k * 0.3)), 0.05 + 0.6 * ((u[i] * 4.0 + k * 0.33) % 1.0)),
                                   (0.25 + 0.35 * i / n, 1.0, 0.55 + 0.4 * max(0.0, math.cos(ph[i]))), d))
            anillos.append(fila)
        for i in range(n - 1):
            # salto de la V: el anillo siguiente repite la UV del anterior para no estirar la textura
            v0, v1 = anillos[i][0][1][1], anillos[i + 1][0][1][1]
            for j in range(lados):
                q = [anillos[i][j], anillos[i][j + 1], anillos[i + 1][j + 1], anillos[i + 1][j]]
                if v1 < v0:
                    q[2] = (q[2][0], (anillos[i][j + 1][1][0], v0 + 0.05))
                    q[3] = (q[3][0], (anillos[i][j][1][0], v0 + 0.05))
                P.quad(*q)
    if atada:
        atadura(P, path[-1], T[-1], A[-1], B[-1])


def atadura(P, fin, Tf, A, B, r=0.0145, penacho=0.062, n=14):
    for i in range(n):
        a = i / n * 2 * math.pi
        d = A * math.cos(a) + B * math.sin(a)
        q = fin + d * 0.004
        P.cinta([q, q + Tf * penacho * 0.5 + d * 0.010, q + Tf * penacho + d * 0.008], [d, d, d], 0.014, "mechon",
                P.rng.uniform(0.6, 1.0), raiz=0.5, punta=1.0, v0=0.1, v1=1.0)
    for dz in (-0.004, 0.006):
        ring = []
        for j in range(9):
            a = j / 8 * 2 * math.pi
            d = A * math.cos(a) + B * math.sin(a)
            ring.append((P.vert(fin + d * r + Tf * (dz - 0.004), (0.1, 0.1), (0.0, 1.0, 0.12), d),
                         P.vert(fin + d * r + Tf * (dz + 0.003), (0.12, 0.2), (0.0, 1.0, 0.12), d)))
        for (a, b), (c, d) in zip(ring, ring[1:]):
            P.quad(a, b, d, c)


# ---------- los otros peinados ----------
def _uv_corona(corona, k=2.6, largo=0.2):
    def uv(p):
        d = p - corona
        return _pingpong(math.atan2(d[0], d[1]) * k), float(np.linalg.norm(d)) / largo
    return uv


def _zona(linea, a=0.002, b=0.014):
    return lambda Q: smooth(a, b, Q[:, 2] - linea(Q))


def _despeja(P, flujo, raya):
    """En la frente el pelo sale hacia el costado de la raya y no cae como gotas sobre la piel."""
    cy = P.centro[1]

    def f(p):
        k = float(smooth(cy - 0.050, cy - 0.080, p[1]) * smooth(0.060, 0.040, abs(p[0])))
        d = flujo(p)
        return d * (1 - k) + np.array((-1.0 if p[0] < raya else 1.0, 0.45, 0.30)) * k
    return f


def _borde(P, linea, flujo, n, ancho=0.009, largo=(0.012, 0.024), alto=0.0022):
    """Pelitos sobre la línea: la frente termina en pelo y no en un corte."""
    for p in P.muestrear(lambda Q: np.exp(-((Q[:, 2] - linea(Q) - 0.002) / 0.005) ** 2), n):
        path, nr = P.guia(p, flujo, P.rng.uniform(*largo), 2, alto, vuela=0.001)
        P.cinta(path, nr, ancho, "sueltos", P.rng.uniform(0.7, 0.95), raiz=0.05, punta=0.6, cobertura=0.9, v1=0.9)


def rapado(cab, seed=21):
    """Al ras: el casquete pegado y un vello corto que le da textura."""
    P = Pelo(cab, seed)
    linea = cab.m["linea_pelo"]
    corona = P.cerca((0.008, P.centro[1] + 0.035, cab.top + 0.02))[0]
    flujo = lambda p: (p - corona) + np.array((0, -0.01, -0.01))
    P.casquete(linea, _uv_corona(corona), lambda p: 0.0006, 760, capa=0.72)
    for p in P.muestrear(_zona(linea), 420):
        path, nr = P.guia(p, flujo, P.rng.uniform(0.010, 0.016), 2, 0.0012, vuela=0.0012)
        P.cinta(path, nr, 0.012, "barba", P.rng.uniform(0.6, 0.95), punta=0.7, cobertura=0.95, v1=0.8)
    _borde(P, linea, flujo, 130, largo=(0.007, 0.012), alto=0.0012)
    return P.malla()


def de_lado(cab, seed=22):
    """Raya marcada a la izquierda, peinado prolijo hacia el otro lado; corto en la nuca."""
    P = Pelo(cab, seed)
    m, linea = cab.m, cab.m["linea_pelo"]
    ez = m["ojo_l"][2]
    raya = 0.034

    def flujo(p):
        lado = -1.0 if p[0] < raya else 0.9
        arriba = smooth(ez + 0.055, ez + 0.10, p[2])
        atras = smooth(P.centro[1] + 0.01, P.centro[1] + 0.07, p[1])
        return np.array((lado * (0.35 + 0.65 * arriba), 0.25 + 0.6 * (1 - arriba), -0.15 - 0.9 * (1 - arriba) - 0.6 * atras))

    flujo = _despeja(P, flujo, raya)

    def alto(p):
        return 0.002 + 0.010 * float(smooth(ez + 0.05, ez + 0.11, p[2])) * float(smooth(raya, raya - 0.03, p[0]) * 0.7 + 0.3)
    P.casquete(linea, lambda p: (_pingpong(p[1] * 14), 0.15 + abs(p[0] - raya) * 4.0), alto, 640)
    for p in P.muestrear(_zona(linea), 300):
        arriba = float(smooth(ez + 0.055, ez + 0.10, p[2]))
        largo = (0.024 + 0.060 * arriba * (1.0 if p[0] < raya else 0.55)) * P.rng.uniform(0.8, 1.2)
        path, nr = P.guia(p, flujo, largo, 3, 0.003 + 0.010 * arriba, vuela=0.002 * P.rng.random(), onda=0.0006)
        P.cinta(path, nr, P.rng.uniform(0.013, 0.020), "mechon", P.rng.uniform(0.6, 1.0), punta=0.85)
    _borde(P, linea, flujo, 110)
    return P.malla()


def para_atras(cab, seed=23):
    """Todo peinado hacia atrás, largo hasta la nuca."""
    P = Pelo(cab, seed)
    m, linea = cab.m, cab.m["linea_pelo"]
    ez, mz = m["ojo_l"][2], m["menton"][2]

    def flujo(p):
        baja = smooth(P.centro[1] + 0.02, P.centro[1] + 0.09, p[1])
        return np.array((-p[0] * 1.5, 1.0 - 0.7 * baja, -0.25 - 1.3 * baja - 0.5 * smooth(0.05, 0.08, abs(p[0]))))

    P.casquete(linea, lambda p: (_pingpong(p[0] * 13), 0.1 + max(0.0, p[1] - P.centro[1] + 0.1) * 3.0),
               lambda p: 0.003 + 0.008 * float(smooth(ez + 0.05, ez + 0.11, p[2])), 620)
    for p in P.muestrear(_zona(linea), 210):
        largo = (0.075 + 0.05 * P.rng.random())
        path, nr = P.guia(p, flujo, largo, 5, P.rng.uniform(0.004, 0.012), vuela=0.004, onda=0.0008)
        P.cinta(path, nr, P.rng.uniform(0.016, 0.024), "mechon", P.rng.uniform(0.55, 1.0), punta=0.9)
    for p in P.muestrear(lambda Q: smooth(P.centro[1] + 0.05, P.centro[1] + 0.09, Q[:, 1]) * smooth(ez - 0.055, ez - 0.03, Q[:, 2]) * smooth(ez + 0.03, ez, Q[:, 2]), 46):
        path, nr = P.guia(p, lambda q: np.array((q[0] * 0.8, 0.12, -1.0)), P.rng.uniform(0.06, 0.09), 4, 0.008, vuela=0.012, gravedad=0.3)
        P.cinta(path, nr, 0.018, "mechon", P.rng.uniform(0.6, 1.0), punta=1.0)
    _borde(P, linea, flujo, 110, largo=(0.016, 0.03))
    return P.malla()


def rulos(cab, seed=24):
    """Corto y enrulado: tarjetas que se enroscan sobre sí mismas, con volumen parejo."""
    P = Pelo(cab, seed)
    m, linea = cab.m, cab.m["linea_pelo"]
    ez = m["ojo_l"][2]
    corona = P.cerca((0.0, P.centro[1] + 0.03, cab.top + 0.02))[0]
    alto = lambda p: 0.006 + 0.012 * float(smooth(ez + 0.02, ez + 0.09, p[2]))
    P.casquete(linea, _uv_corona(corona, 4.0, 0.12), alto, 620, capa=0.45)
    for p in P.muestrear(_zona(linea, 0.0, 0.010), 330):
        s, n = P.cerca(p)
        t = np.cross(n, P.rng.normal(0, 1, 3))
        t /= np.linalg.norm(t)
        b = np.cross(n, t)
        h = alto(p) * 0.8
        R = P.rng.uniform(0.006, 0.0105)
        giro = P.rng.choice((-1, 1))
        path, nr = [], []
        for i in range(6):
            a = i / 5 * math.pi * 1.7
            q = s + n * (h + R * 0.9 * math.sin(a) + 0.003) + (t * (math.cos(a) - 1) * R + b * giro * i * 0.0012)
            path.append(q)
            nr.append(n * 0.7 + (n * math.sin(a) + t * math.cos(a)) * 0.6)
        P.cinta(path, nr, P.rng.uniform(0.011, 0.016), "mechon", P.rng.uniform(0.5, 1.0), raiz=0.1, punta=0.9)
    _borde(P, linea, lambda p: (p - corona) + P.rng.normal(0, 0.04, 3), 130, largo=(0.008, 0.016), alto=0.003)
    return P.malla()


def _suelto(P, cab, raya, largo, n, onda, por_delante=0.25, ancho=(0.020, 0.030)):
    """Pelo largo suelto: cae desde la raya, pasa por detrás de los hombros y cuelga sin meterse en la espalda."""
    m, linea = cab.m, cab.m["linea_pelo"]
    ez, mz = m["ojo_l"][2], m["menton"][2]
    cy = P.centro[1]

    def flujo(p):
        lado = -1.0 if p[0] < raya else 1.0
        arriba = smooth(ez + 0.03, ez + 0.10, p[2])
        atras = smooth(cy - 0.05, cy + 0.05, p[1])
        cae = 1 - arriba
        return np.array((lado * (1.0 * arriba * (1 - 0.6 * atras) + 0.10 * cae), 0.30 * arriba + 0.55 * atras * arriba + 0.18 * cae, -0.18 - 1.2 * cae))

    flujo = _despeja(P, flujo, raya)
    P.casquete(linea, lambda p: (_pingpong(p[1] * 13), 0.08 + abs(p[0] - raya) * 3.4),
               lambda p: 0.004 + 0.007 * float(smooth(ez + 0.05, ez + 0.11, p[2])), 620)
    for p in P.muestrear(_zona(linea), n):
        ln = largo * P.rng.uniform(0.86, 1.08) + max(0.0, p[2] - ez) * 0.9
        path, nr = P.guia(p, flujo, ln, 9, P.rng.uniform(0.005, 0.014), vuela=0.004, gravedad=0.0, onda=onda)
        delante = p[1] < cy - 0.045 and P.rng.random() < por_delante
        for i, q in enumerate(path):  # hombros y espalda: por fuera de cualquier ropa
            if q[1] < cy - 0.045:  # nada cruza los ojos: los mechones enmarcan la cara
                k = float(smooth(ez + 0.055, ez + 0.030, q[2]))
                q[0] += (math.copysign(max(abs(q[0]), 0.066), q[0]) - q[0]) * k
            baja = float(smooth(mz + 0.01, mz - 0.07, q[2]))
            if baja > 0 and not delante:
                fondo = cy + 0.105 + 0.02 * baja
                q[1] += max(0.0, fondo - q[1]) * baja
                q[0] *= 1 - 0.18 * baja
            elif baja > 0:
                q[0] += math.copysign(max(0.0, 0.072 - abs(q[0])), q[0]) * baja
                q[1] = q[1] * (1 - baja) + min(q[1], m["menton"][1] + 0.03) * baja
        P.cinta(path, nr, P.rng.uniform(*ancho), "mechon", P.rng.uniform(0.5, 1.0), punta=0.95)
    _borde(P, linea, flujo, 100, largo=(0.018, 0.034))
    return flujo


def melena(cab, seed=25):
    """Media melena lacia, raya al medio, hasta los hombros."""
    P = Pelo(cab, seed)
    _suelto(P, cab, 0.004, 0.185, 150, 0.0008, por_delante=0.0)
    return P.malla()


def largo_suelto(cab, seed=26):
    """Largo y ondulado, suelto por la espalda, con algún mechón adelante."""
    P = Pelo(cab, seed)
    _suelto(P, cab, 0.022, 0.33, 160, 0.0016, por_delante=0.3, ancho=(0.024, 0.036))
    return P.malla()


def _tirante(P, cab, nudo, alto, n=84):
    """Todo tirado hacia un nudo."""
    m, linea = cab.m, cab.m["linea_pelo"]

    def flujo(p):
        d = nudo - p
        return d / (np.linalg.norm(d) + 1e-9)

    P.casquete(linea, lambda p: (_pingpong(math.atan2(p[0] - nudo[0], p[2] - nudo[2]) * 3.0), 0.7 - min(float(np.linalg.norm(nudo - p)) / 0.24, 1.0) * 0.7),
               alto, 640)
    for p in P.muestrear(_zona(linea, 0.0, 0.012), n):
        ln = min(float(np.linalg.norm(nudo - p)) * 1.05, 0.19)
        path, nr = P.guia(p, flujo, max(ln, 0.03), 5, P.rng.uniform(0.003, 0.009))
        P.cinta(path, nr, P.rng.uniform(0.020, 0.030), "mechon", P.rng.uniform(0.55, 1.0), punta=0.6, v1=0.85)
    _borde(P, linea, flujo, 100, largo=(0.018, 0.034))
    return flujo


def coleta(cab, seed=27):
    """Cola de caballo alta que cae por la espalda."""
    P = Pelo(cab, seed)
    m = cab.m
    ez, mz = m["ojo_l"][2], m["menton"][2]
    s, n = P.cerca((0.0, P.centro[1] + 0.12, ez + 0.055))
    nudo = s + n * 0.010
    _tirante(P, cab, nudo, lambda p: 0.004 + 0.004 * float(smooth(ez + 0.05, ez + 0.11, p[2])))
    for i in range(46):
        a = P.rng.uniform(0, 2 * math.pi)
        rr = P.rng.uniform(0.0, 0.020)
        ln = P.rng.uniform(0.20, 0.27)
        d0 = np.array((math.cos(a) * rr, 0.0, math.sin(a) * rr))
        path, nr = [], []
        for k in range(8):
            t = k / 7
            y = nudo[1] + 0.012 + 0.050 * math.sin(min(t * 2.2, 1) * math.pi / 2) - 0.012 * t
            z = nudo[2] + 0.018 * math.sin(min(t * 4, 1) * math.pi) - ln * t ** 1.25
            abre = 1 + 1.1 * math.sin(math.pi * min(t * 1.1, 1))
            path.append(np.array((d0[0] * abre + 0.003 * math.sin(t * 6 + a), y + d0[2] * 0.6 * abre, z + d0[2] * (1 - t))))
            nr.append(np.array((math.cos(a), 0.9, 0.15)))
        P.cinta(path, nr, P.rng.uniform(0.018, 0.026), "mechon", P.rng.uniform(0.5, 1.0), raiz=0.25, punta=1.0)
    atadura(P, nudo + (0, 0.012, 0), np.array((0, 1.0, 0.1)), np.array((1.0, 0, 0)), np.array((0, -0.1, 1.0)), r=0.019, penacho=0.02, n=8)
    return P.malla()


def rodete(cab, seed=28):
    """Recogido en un rodete bajo, con dos mechones que enmarcan la cara."""
    P = Pelo(cab, seed)
    m = cab.m
    ez = m["ojo_l"][2]
    s, n = P.cerca((0.0, P.centro[1] + 0.13, ez - 0.012))
    nudo = s + n * 0.008
    _tirante(P, cab, nudo, lambda p: 0.005 + 0.006 * float(smooth(ez + 0.04, ez + 0.10, p[2])))
    c = s + n * 0.030
    b = np.cross(n, (1.0, 0, 0))
    b /= np.linalg.norm(b)
    ax = np.cross(b, n)
    for k in range(3):  # tres vueltas de cabo
        R = 0.030 - k * 0.010
        pts = [c + n * (k * 0.012 - 0.008) + (ax * math.cos(t) + b * math.sin(t)) * R for t in np.linspace(0, 2 * math.pi, 15)]
        trenzar(P, pts, R=0.0135, n=26, fina=1.0, paso=0.05, atada=False, mira=tuple(n))
    P_ = [c + n * 0.022 + (ax * math.cos(t) + b * math.sin(t)) * 0.010 for t in np.linspace(0, 2 * math.pi, 9)]
    trenzar(P, P_, R=0.012, n=14, fina=1.0, paso=0.05, atada=False, mira=tuple(n))
    for sx, ln in ((1, 0.10), (-1, 0.12)):
        p = m["front"](sx * 0.052, ez + 0.060)
        path, nr = P.guia(p, lambda q: np.array((sx * 0.5, 0.12, -1.0)), ln, 6, 0.006, vuela=0.012, gravedad=0.5, onda=0.002)
        P.cinta(path, nr, 0.012, "mechon", 1.0, punta=1.0)
    return P.malla()


def corona(cab, seed=29):
    """Trenza alrededor de la cabeza, como corona, y el resto recogido abajo."""
    P = Pelo(cab, seed)
    m = cab.m
    ez = m["ojo_l"][2]
    s, n = P.cerca((0.0, P.centro[1] + 0.13, ez - 0.02))
    _tirante(P, cab, s + n * 0.008, lambda p: 0.004 + 0.005 * float(smooth(ez + 0.04, ez + 0.10, p[2])), n=70)
    pts = []
    for t in np.linspace(0, 2 * math.pi, 25):  # sube adelante, baja atrás
        d = np.array((math.sin(t), -math.cos(t) * 1.15, 0.0))
        z = ez + 0.070 + 0.020 * math.cos(t)
        q, nq = P.cerca(P.centro + d * 0.2 + (0, 0, z - P.centro[2]))
        pts.append(q + nq * 0.013)
    trenzar(P, pts, R=0.0155, n=88, fina=1.0, paso=0.054, atada=False, mira=(0, 0, 1.0))
    trenzar(P, [s + n * 0.018 + (math.cos(t) * 0.020, 0, math.sin(t) * 0.016) for t in np.linspace(0, 2 * math.pi, 11)], R=0.013, n=18,
            fina=1.0, paso=0.05, atada=False, mira=tuple(n))
    return P.malla()


def costados(cab, seed=30):
    """Costados al ras y arriba largo, echado para atrás."""
    P = Pelo(cab, seed)
    m, linea = cab.m, cab.m["linea_pelo"]
    ez = m["ojo_l"][2]
    cuna = lambda Q: smooth(0.058, 0.044, np.abs(Q[:, 0])) * smooth(ez + 0.035, ez + 0.055, Q[:, 2])
    flujo = lambda p: np.array((-p[0] * 2.0 + 0.25, 1.0, -0.3 * smooth(P.centro[1], P.centro[1] + 0.07, p[1])))
    abajo = lambda p: np.array((p[0] * 0.5, 0.5, -1.0))
    P.casquete(linea, lambda p: (_pingpong(p[0] * 13), 0.1 + max(0.0, p[1] - P.centro[1] + 0.1) * 3.0),
               lambda p: 0.0006 + 0.012 * float(cuna(p[None])[0]), 720, capa=0.66)
    for p in P.muestrear(lambda Q: _zona(linea)(Q) * (1 - cuna(Q)), 240):
        path, nr = P.guia(p, abajo, P.rng.uniform(0.009, 0.014), 2, 0.0012, vuela=0.001)
        P.cinta(path, nr, 0.012, "barba", P.rng.uniform(0.6, 0.95), punta=0.6, cobertura=0.9, v1=0.8)
    for p in P.muestrear(lambda Q: _zona(linea)(Q) * cuna(Q), 130):
        path, nr = P.guia(p, flujo, P.rng.uniform(0.07, 0.11), 5, P.rng.uniform(0.010, 0.020), vuela=0.006, onda=0.001)
        P.cinta(path, nr, P.rng.uniform(0.016, 0.024), "mechon", P.rng.uniform(0.6, 1.0), punta=0.95)
    _borde(P, linea, lambda p: flujo(p) if abs(p[0]) < 0.05 else abajo(p), 110, largo=(0.008, 0.018))
    return P.malla()


def barba(cab, seed=11):
    """Barba corta: tarjetas chicas sobre mandíbula, mentón y bigote."""
    P = Pelo(cab, seed)
    m = cab.m
    mouth, mw = m["boca"], m["boca_w"]
    ch = m["menton"]
    oreja = m["oreja_l"]

    def zona(Q):
        x = np.abs(Q[:, 0])
        top = mouth[2] - 0.010 + smooth(0.022, 0.07, x) * 0.040
        jaw = smooth(top + 0.004, top - 0.008, Q[:, 2]) * smooth(ch[2] - 0.016, ch[2] - 0.004, Q[:, 2] - 0.35 * np.maximum(0.0, Q[:, 1] - ch[1] - 0.03))
        jaw *= smooth(oreja[1] - 0.004, oreja[1] - 0.02, Q[:, 1])
        labios = np.exp(-((x / (mw * 1.15)) ** 4) - ((Q[:, 2] - mouth[2] + 0.002) / 0.011) ** 4)
        return np.clip(jaw * (1 - labios), 0, 1)

    def flujo(p):
        if p[2] > mouth[2] and abs(p[0]) < mw * 1.2:
            return np.array((math.copysign(1.0, p[0]), -0.1, -1.1))
        return np.array((p[0] * 3.0, -0.15, -1.0))

    def tarjeta(p, bigote):
        k = float(zona(p[None])[0])
        menton = math.exp(-((p[0] / 0.03) ** 2) - ((p[2] - ch[2]) / 0.022) ** 2)
        largo = (0.011 if bigote else 0.017 + 0.010 * menton) * P.rng.uniform(0.75, 1.25)
        path, nr = P.guia(p, flujo, largo, 2, 0.0006 + 0.0015 * menton, vuela=0.0008 + 0.0025 * menton)
        P.cinta(path, nr, 0.0055 if bigote else P.rng.uniform(0.0050, 0.0075), "barba", P.rng.uniform(0.6, 1.0), raiz=0.05, punta=0.8,
                cobertura=min(1.0, 0.3 + k) * (0.8 if bigote else 1.0), v1=0.95)

    for p in P.muestrear(zona, 760):
        tarjeta(p, False)

    def labio_sup(Q):
        return np.exp(-((Q[:, 0] / (mw * 1.05)) ** 4) - ((Q[:, 2] - mouth[2] - 0.012) / 0.004) ** 2) * (Q[:, 1] < mouth[1] + 0.022)

    for p in P.muestrear(labio_sup, 90):  # bigote parejo, no en parches
        tarjeta(p, True)
    return P.malla()


def _bigote(P, m, n=90, largo=0.011, cae=1.1):
    mouth, mw = m["boca"], m["boca_w"]

    def zona(Q):
        return np.exp(-((Q[:, 0] / (mw * 1.05)) ** 4) - ((Q[:, 2] - mouth[2] - 0.012) / 0.004) ** 2) * (Q[:, 1] < mouth[1] + 0.022)

    def flujo(p):
        return np.array((math.copysign(1.0, p[0]), -0.1, -cae))

    for p in P.muestrear(zona, n):
        ln = largo * P.rng.uniform(0.75, 1.25)
        path, nr = P.guia(p, flujo, ln, 2, 0.0012, vuela=0.0018)
        P.cinta(path, nr, 0.0068, "barba", P.rng.uniform(0.6, 1.0), raiz=0.05, punta=0.8, cobertura=0.95, v1=0.95)


def bigote(cab, seed=31):
    """Bigote tupido de puntas caídas."""
    P = Pelo(cab, seed)
    m = cab.m
    mouth, mw = m["boca"], m["boca_w"]
    _bigote(P, m, 150, 0.014, 0.8)
    for sx in (1, -1):
        for i in range(12):
            p = m["front"](sx * (mw * P.rng.uniform(0.7, 1.02)), mouth[2] + P.rng.uniform(0.005, 0.012))
            path, nr = P.guia(p, lambda q: np.array((sx * 0.55, -0.05, -1.0)), P.rng.uniform(0.018, 0.030), 3, 0.002, vuela=0.004)
            P.cinta(path, nr, 0.007, "barba", P.rng.uniform(0.6, 1.0), raiz=0.1, punta=0.9, v1=0.95)
    return P.malla()


def candado(cab, seed=32):
    """Bigote y perilla unidos alrededor de la boca; mejillas limpias."""
    P = Pelo(cab, seed)
    m = cab.m
    mouth, mw, ch = m["boca"], m["boca_w"], m["menton"]

    def zona(Q):
        x, z = np.abs(Q[:, 0]), Q[:, 2] - mouth[2]
        lados = np.exp(-((x - mw * 1.12) / 0.0055) ** 2) * smooth(0.012, 0.004, z) * smooth(ch[2] - mouth[2] - 0.012, ch[2] - mouth[2] + 0.004, z)
        perilla = np.exp(-(x / 0.021) ** 4) * smooth(-0.015, -0.022, z) * smooth(ch[2] - mouth[2] - 0.028, ch[2] - mouth[2] - 0.014, z)
        return np.clip(lados + perilla, 0, 1) * (Q[:, 1] < ch[1] + 0.03)

    for p in P.muestrear(zona, 250):
        menton = math.exp(-((p[0] / 0.02) ** 2))
        path, nr = P.guia(p, lambda q: np.array((q[0] * 1.5, -0.2, -1.0)), (0.013 + 0.014 * menton) * P.rng.uniform(0.75, 1.25), 2, 0.001 + 0.002 * menton,
                          vuela=0.001 + 0.004 * menton)
        P.cinta(path, nr, P.rng.uniform(0.0065, 0.009), "barba", P.rng.uniform(0.6, 1.0), raiz=0.05, punta=0.85, v1=0.95)
    _bigote(P, m, 110)
    return P.malla()


def barba_larga(cab, seed=33):
    """Barba larga y llena que cae sobre el pecho."""
    P = Pelo(cab, seed)
    m = cab.m
    mouth, mw, ch, oreja = m["boca"], m["boca_w"], m["menton"], m["oreja_l"]

    def zona(Q):
        x = np.abs(Q[:, 0])
        top = mouth[2] - 0.008 + smooth(0.022, 0.07, x) * 0.046
        k = smooth(top + 0.004, top - 0.008, Q[:, 2]) * smooth(ch[2] - 0.030, ch[2] - 0.014, Q[:, 2]) * smooth(oreja[1] - 0.002, oreja[1] - 0.018, Q[:, 1])
        labios = np.exp(-((x / (mw * 1.1)) ** 4) - ((Q[:, 2] - mouth[2] + 0.002) / 0.011) ** 4)
        return np.clip(k * (1 - labios), 0, 1)

    for p in P.muestrear(zona, 330):
        centro = math.exp(-((p[0] / 0.042) ** 2))
        ln = (0.030 + 0.105 * centro * float(smooth(mouth[2] + 0.02, ch[2] + 0.004, p[2]))) * P.rng.uniform(0.75, 1.15)
        path, nr = P.guia(p, lambda q: np.array((q[0] * 1.2, -0.12, -1.0)), ln, 5, 0.003 + 0.006 * centro, vuela=0.010 + 0.010 * centro, gravedad=0.35, onda=0.0012)
        for q in path:  # por delante del cuello, y se junta abajo
            baja = float(smooth(ch[2] - 0.004, ch[2] - 0.05, q[2]))
            q[1] += min(0.0, (ch[1] + 0.010) - q[1]) * baja
            q[0] *= 1 - 0.45 * baja
        P.cinta(path, nr, P.rng.uniform(0.012, 0.018), "mechon", P.rng.uniform(0.5, 1.0), raiz=0.05, punta=0.9)
    _bigote(P, m, 130, 0.018, 0.9)
    return P.malla()


# id -> (cómo se hace, cara sobre la que se modela)
PEINADOS = dict(
    pelo_corto=(corto, "bruno"), pelo_rapado=(rapado, "bruno"), pelo_lado=(de_lado, "bruno"), pelo_atras=(para_atras, "bruno"),
    pelo_costados=(costados, "bruno"), pelo_rulos=(rulos, "bruno"),
    pelo_melena=(melena, "isela"), pelo_largo=(largo_suelto, "isela"), pelo_coleta=(coleta, "isela"), pelo_rodete=(rodete, "isela"),
    pelo_trenza=(trenza, "isela"), pelo_corona=(corona, "isela"),
    barba_corta=(barba, "bruno"), barba_larga=(barba_larga, "bruno"), barba_candado=(candado, "bruno"), barba_bigote=(bigote, "bruno"))
