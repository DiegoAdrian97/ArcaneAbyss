"""Piel, cejas, barba rala, ojos y atlas de pelo NUESTROS: todo pintado por fórmula, sin fotos ajenas.

La cara se pinta por texel con su posición 3D (mapa de posiciones) y los pelos se trazan uno a uno sobre la UV.
"""
import math

import cv2
import numpy as np
from mathutils import Vector

import geo
from geo import smooth, vnoise
from tex import col, dilate, mix, rasterize, seg_dist

S = 2048  # lienzo de pintado; la piel se entrega a 1024


def fbm(p, scale, seed, oct=3):
    return sum(vnoise(p, scale * 2.1 ** i, seed + i) * 0.55 ** i for i in range(oct)) / sum(0.55 ** i for i in range(oct))


def cells(p, scale, seed):
    """Distancia al centro celular más cercano (poros, pecas)."""
    if geo._C is not None:
        q = np.ascontiguousarray(np.asarray(p, np.float64) * scale + seed * 7.31)
        out = np.empty(len(q))
        geo._C.cells(q, len(q), out)
        return out
    q = np.asarray(p, np.float32) * scale + seed * 7.31
    i = np.floor(q)
    best = np.full(len(q), 9.0, np.float32)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                k = i + (dx, dy, dz)
                h = np.abs(np.sin(k @ np.array([[127.1, 269.5, 113.5], [311.7, 183.3, 271.9], [74.7, 246.1, 124.6]],
                                              np.float32)) * 43758.5453) % 1
                best = np.minimum(best, ((k + h - q) ** 2).sum(1))
    return np.sqrt(best)


def poly_dist(p, pts):
    """Distancia a una polilínea 3D y parámetro 0..1 a lo largo."""
    d = np.full(len(p), 9.0)
    s = np.zeros(len(p))
    n = len(pts) - 1
    for i in range(n):
        di, t = seg_dist(p, pts[i], pts[i + 1])
        m = di < d
        d[m], s[m] = di[m], (i + t[m]) / n
    return d, s


class Lienzo:
    """Superficie de la cabeza densa en la UV propia."""

    def __init__(self, V, F, UV, N, ao, bvh):
        self.V, self.F, self.UV, self.bvh = V, F, UV, bvh
        tid, bar = rasterize(UV, S)
        self.mask = tid >= 0
        t, b = tid[self.mask], bar[self.mask]
        self.p = (V[F[t]] * b[..., None]).sum(1)
        self.n = (N[F[t]] * b[..., None]).sum(1)
        self.ao = (ao[F[t]] * b).sum(1)
        self.tri = t

    def uv(self, P):
        """Punto 3D -> píxel del lienzo (por el triángulo más cercano)."""
        out = np.zeros((len(P), 2))
        for i, p in enumerate(P):
            loc, _, f, _ = self.bvh.find_nearest(Vector(p))
            a, b, c = self.V[self.F[f]]
            v0, v1, v2 = b - a, c - a, np.array(loc) - a
            d00, d01, d11, d20, d21 = v0 @ v0, v0 @ v1, v1 @ v1, v2 @ v0, v2 @ v1
            den = d00 * d11 - d01 * d01 or 1e-12
            w1, w2 = (d11 * d20 - d01 * d21) / den, (d00 * d21 - d01 * d20) / den
            out[i] = ((1 - w1 - w2) * self.UV[f, 0] + w1 * self.UV[f, 1] + w2 * self.UV[f, 2]) * S
        return out

    def trazos(self, lineas, alfa, grosor=1):
        """Pelos: cada línea es una lista de puntos 3D. Devuelve la máscara en los texels válidos."""
        img = np.zeros((S, S), np.uint8)
        pts = self.uv(np.array([p for l in lineas for p in l]))
        i = 0
        for l, a in zip(lineas, alfa):
            q = pts[i:i + len(l)]
            i += len(l)
            if np.abs(np.diff(q, axis=0)).max() > 60:  # cruzó una costura
                continue
            cv2.polylines(img, [np.round(q * 8).astype(np.int32)], False, int(a * 255), grosor, cv2.LINE_AA, 3)
        return img[self.mask] / 255.0


def pintar(L, m, ficha, rng):
    """m: marcas anatómicas (ver caras.marcas). Devuelve albedo, normal, rugosidad (1024/1024/512)."""
    p, n = L.p, L.n
    ez = m["ojo_l"][2]
    mouth, mw = m["boca"], m["boca_w"]
    male = ficha["sexo"] == "m"
    base = col(ficha["melanina"])

    def G(c, r):
        return np.exp(-(((p - c) / r) ** 2).sum(1))

    def G2(c, r, k=(1.0, 0.8)):  # par izquierda/derecha, desparejo
        return G(c, r) * k[0] + G(c * (-1, 1, 1), r) * k[1]

    def front(x, z):
        return m["front"](x, z)

    ruido = fbm(p, 38, 1)
    ruido2 = fbm(p, 120, 5)
    manchas = fbm(p, 75, 11)
    c = base * (1 + (fbm(p, 17, 2) * 0.055 + ruido2 * 0.035)[:, None])
    c = c * (1 + np.stack([manchas * 0.035, manchas * 0.005, -manchas * 0.012], 1))
    # amarillo en la frente y sienes
    frente = smooth(ez + 0.02, ez + 0.05, p[:, 2])
    c = mix(c, base * (1.03, 1.01, 0.86), frente * 0.45)
    # sangre: rojez rota por ruido (nariz, pómulos, orejas, párpados, mentón)
    sang = (G(m["nariz"], (0.016, 0.02, 0.014)) * 0.9 + G2(front(0.043, ez - 0.033), (0.026, 0.035, 0.022)) * 0.55
            + G2(m["oreja_l"], (0.022, 0.03, 0.035)) * 0.8 + G2(m["ojo_l"] + (0, -0.012, 0.006), (0.017, 0.02, 0.006)) * 0.55
            + G(m["menton"], (0.022, 0.02, 0.018)) * 0.35)
    sang = np.clip(sang * (0.75 + 0.7 * fbm(p, 190, 3)), 0, 1) * ficha.get("sangre", 1.0)
    c = mix(c, base * (1.02, 0.70, 0.68), sang * 0.6)
    # azulado bajo los ojos y en la zona de barba
    ojera = G2(m["ojo_l"] + (-0.004, -0.008, -0.0135), (0.014, 0.022, 0.006), (1.0, 0.85))
    c = mix(c, base * (0.80, 0.68, 0.74), np.clip(ojera * (1 + ruido * 0.4), 0, 1) * ficha.get("ojeras", 0.5))
    x = np.abs(p[:, 0])
    tope_barba = mouth[2] - 0.008 + smooth(0.02, 0.07, x) * 0.042
    zbarba = smooth(tope_barba + 0.006, tope_barba - 0.008, p[:, 2]) * smooth(m["menton"][2] - 0.045, m["menton"][2] - 0.02, p[:, 2])
    bigote = G(mouth + (0, -0.006, 0.012), (mw * 1.1, 0.03, 0.006))
    zbarba = np.clip(zbarba + bigote, 0, 1) * smooth(m["oreja_l"][1] + 0.0, m["oreja_l"][1] - 0.025, p[:, 1])
    if male:
        c = mix(c, base * (0.74, 0.70, 0.69), zbarba * 0.55 * ficha.get("sombra_barba", 1.0))

    h = np.zeros(len(p))
    rough = 0.58 + ruido2 * 0.05
    rough -= (G(front(0, ez + 0.045), (0.035, 0.05, 0.025)) + G(m["nariz"], (0.016, 0.025, 0.02))) * 0.16

    # manchas, pecas, lunares, capilares
    edad = ficha["edad"]
    pc = cells(p, 260, 4)
    sel = smooth(0.15, 0.55, fbm(p, 55, 21))
    c = mix(c, base * (0.74, 0.62, 0.52), smooth(0.34, 0.16, pc) * sel * (0.25 + 0.5 * edad))
    if ficha.get("pecas"):
        zona = np.clip(G(m["puente"] + (0, 0, -0.018), (0.05, 0.05, 0.02)) + G2(front(0.04, ez - 0.028), (0.02, 0.04, 0.016)), 0, 1)
        d = cells(p, 420, 9)
        c = mix(c, base * (0.72, 0.52, 0.38), smooth(0.36, 0.18, d) * zona * smooth(-0.35, 0.2, fbm(p, 300, 8))
                * ficha["pecas"])
    for (lx, lz, r) in ficha.get("lunares", []):
        q = front(lx, mouth[2] + lz)
        d = np.linalg.norm(p - q, axis=1) + fbm(p, 900, 30) * r * 0.25
        k = smooth(r, r * 0.6, d)
        c = mix(c, col("5a3527"), k * 0.85)
        h += k * r * 0.25
    cap = smooth(0.09, 0.0, np.abs(fbm(p, 210, 13))) * np.clip(G(m["nariz"], (0.028, 0.03, 0.022))
                                                               + G2(front(0.035, ez - 0.035), (0.018, 0.03, 0.018)), 0, 1)
    c = mix(c, col("9c4a44"), cap * 0.3 * edad)

    # poros por zona
    poro = cells(p, 700, 2)
    zporo = 0.35 + np.clip(G(m["nariz"], (0.025, 0.03, 0.022)) + G2(front(0.035, ez - 0.03), (0.025, 0.04, 0.025)), 0, 1) * 1.3
    hoyo = smooth(0.42, 0.1, poro) * zporo * (0.4 + edad)
    h -= hoyo * 0.00006
    c = c * (1 - hoyo * 0.035)[:, None]
    h += fbm(p, 420, 17, 2) * (0.00004 + 0.00009 * edad)
    c = c * (1 + (vnoise(p, 900, 31) * 0.028)[:, None])

    # arrugas trazadas siguiendo los músculos: (puntos, hondo, ancho)
    lineas = []
    for i, (dz, amp) in enumerate(((0.036, 1.0), (0.047, 0.85), (0.058, 0.55))):
        xs = np.linspace(-0.045 + i * 0.005, 0.047 - i * 0.008, 9)
        lineas.append(([front(a, ez + dz + 0.0025 * math.cos(a * 60) + rng.uniform(-0.001, 0.001)) for a in xs],
                       amp * ficha.get("frente", edad), 0.0013))
    for sx, k in ((1, 1.0), (-1, 0.8)):
        lineas.append(([front(sx * 0.0075, ez + 0.012), front(sx * 0.0095, ez + 0.022), front(sx * 0.009, ez + 0.033)],
                       k * ficha.get("entrecejo", edad), 0.0011))
        ex = m["ojo_l"][0]
        for a, l in ((0.35, 0.010), (0.0, 0.013), (-0.4, 0.011)):
            x0, z0 = sx * (ex + 0.0185), ez + a * 0.006
            lineas.append(([front(x0, z0), front(x0 + sx * l * 0.6, z0 + a * l * 0.7), front(x0 + sx * l, z0 + a * l * 1.3)],
                           k * edad * 0.8, 0.0007))
        lineas.append(([front(sx * (ex - 0.014), ez - 0.010), front(sx * ex, ez - 0.0165), front(sx * (ex + 0.015), ez - 0.012)],
                       0.25 + edad * 0.55, 0.0011))
        lineas.append(([front(sx * (ex - 0.012), ez + 0.0115), front(sx * ex, ez + 0.0140), front(sx * (ex + 0.014), ez + 0.0100)],
                       0.55, 0.0008))  # pliegue del párpado
        lineas.append(([front(sx * 0.0185, m["nariz"][2] + 0.004), front(sx * 0.026, m["nariz"][2] - 0.010),
                        front(sx * (mw + 0.007), mouth[2] + 0.002), front(sx * (mw + 0.009), mouth[2] - 0.012)],
                       (0.25 + edad) * (1.0 if sx > 0 else 0.85), 0.0017))
    for dz, amp in ((-0.052, 0.9), (-0.068, 0.7)):
        xs = np.linspace(-0.04, 0.038, 7)
        lineas.append(([front(a, m["menton"][2] + dz + 0.02 + a * a * 4) for a in xs], amp * edad, 0.0015))
    for pts, amp, w in lineas:
        if amp <= 0.02:
            continue
        d, s = poly_dist(p, pts)
        d = d + fbm(p, 260, 23, 2) * w * 0.6
        k = np.exp(-(d / w) ** 2) * np.sin(math.pi * np.clip(s * 0.86 + 0.07, 0, 1)) ** 0.6
        k *= np.clip(0.85 + 0.6 * fbm(p, 90, 24), 0, 1)
        h -= k * amp * 0.00045
        h += np.exp(-((d - 1.8 * w) / w) ** 2) * amp * 0.00008
        c = mix(c, c * (0.82, 0.70, 0.68), k * min(amp, 1) * 0.5)

    # labios
    xx = (p[:, 0] - mouth[0]) / mw
    arco = np.maximum(1 - xx * xx, 0)
    zl = mouth[2] + 0.0009 * np.cos(xx * math.pi) - 0.0006
    up = (ficha.get("labio_sup", 0.0075)) * arco ** 0.65 * (1 - 0.28 * np.exp(-(xx / 0.16) ** 2))
    dn = (ficha.get("labio_inf", 0.0095)) * arco ** 0.8
    dz = p[:, 2] - zl
    borde = fbm(p, 600, 25) * 0.0005
    front_m = smooth(mouth[1] + 0.028, mouth[1] + 0.012, p[:, 1])
    lab = smooth(up + 0.0009, up - 0.0009, dz + borde) * smooth(-dn - 0.0009, -dn + 0.0009, dz + borde) \
        * smooth(1.05, 0.85, np.abs(xx)) * front_m
    lc = col(ficha["labios"]) * (1 + (fbm(p, 420, 26) * 0.09)[:, None])
    lc = mix(lc, lc * 0.86, smooth(0, 0.003, dz))  # el superior queda más oscuro
    surco = smooth(0.25, 0.0, np.abs(vnoise(p * (1, 0.15, 0.12), 640, 27) + vnoise(p, 300, 28) * 0.25))
    lc = mix(lc, lc * 0.72, surco * 0.6)
    c = mix(c, lc, lab * 0.88)
    h -= lab * surco * 0.00014
    h += lab * np.clip(np.sin(math.pi * np.clip(np.where(dz > 0, dz / np.maximum(up, 1e-5), -dz / np.maximum(dn, 1e-5)), 0, 1)), 0, 1) * 0.00015
    linea = np.exp(-((dz + 0.0001) / 0.0007) ** 2) * smooth(1.08, 0.9, np.abs(xx)) * front_m
    c = mix(c, col("3d1f1b"), linea * 0.75)
    rough = mix_s(rough, 0.34, lab * (1 - surco * 0.5))

    # oclusión propia y suciedad
    c = c * (0.62 + 0.38 * smooth(0.25, 0.9, L.ao))[:, None] * (1, 1, 1)
    sucio = smooth(0.05, 0.6, fbm(p, 30, 41) + fbm(p, 140, 42) * 0.5) * ficha.get("mugre", 0.3)
    c = mix(c, c * (0.72, 0.66, 0.58), sucio * 0.55)

    # nariz por dentro, borde del párpado
    for sx in (1, -1):
        c = mix(c, col("3a1a16"), G(m["narina"] * (sx, 1, 1), (0.0035, 0.005, 0.0022)) * smooth(-0.1, -0.6, n[:, 2]) * 0.8)
    for rim in m["parpados"]:
        d, _ = poly_dist(p, rim)
        c = mix(c, col("7d3f3a"), np.exp(-(d / 0.0012) ** 2) * 0.55)
        c = mix(c, col("241512"), np.exp(-(d / 0.0009) ** 2) * (p[:, 2] > ez) * (0.8 if male else 0.95))

    # cicatrices con relieve y color
    cic = np.zeros(len(p))
    for pts2, ancho, hondo in ficha.get("cicatrices", []):
        pts = [front(a, ez + b) for a, b in pts2]
        d, s = poly_dist(p, pts)
        d = d + fbm(p, 420, 33, 2) * ancho * 0.7
        k = smooth(ancho, ancho * 0.25, d) * np.sin(math.pi * np.clip(s * 0.92 + 0.04, 0, 1)) ** 0.35
        c = mix(c, np.minimum(base * (1.14, 0.93, 0.92), 1), k * 0.75)
        c = mix(c, c * (0.82, 0.62, 0.62), np.exp(-((d - ancho) / (ancho * 0.6)) ** 2) * 0.4)
        h += -k * hondo + np.exp(-((d - ancho * 1.3) / (ancho * 0.8)) ** 2) * hondo * 0.5
        rough = mix_s(rough, 0.4, k)
        cic = np.maximum(cic, k)

    # cuero cabelludo: sombra y raíces bajo el pelo
    cuero = smooth(-0.004, 0.012, p[:, 2] - m["linea_pelo"](p) + fbm(p, 160, 35) * 0.006)
    punto = smooth(0.55, 0.2, cells(p, 620, 36))
    # Nada de esto se pinta en la piel: sale como máscara y el juego la tiñe del color del pelo elegido.
    # Pelitos sueltos que cruzan la línea: sin ellos la frente termina en un borde recortado.
    linea = p[:, 2] - m["linea_pelo"](p)
    cerca = np.nonzero((linea > -0.007) & (linea < 0.012) & (p[:, 2] > ez - 0.03))[0]
    cerca = rng.choice(cerca, min(len(cerca), 5200), replace=False)
    bello, fuerza = [], []
    arriba = np.array((0.0, m["centro_y"] + 0.02, ez + 0.10))
    for i in cerca:
        d = arriba - p[i] + rng.normal(0, 0.02, 3)
        d = d - n[i] * (d @ n[i])
        d /= np.linalg.norm(d) + 1e-9
        bello.append([p[i], p[i] + d * 0.004, p[i] + d * rng.uniform(0.006, 0.013)])
        fuerza.append(float(np.clip(0.35 + linea[i] / 0.012 * 0.5, 0.12, 0.85)) * rng.uniform(0.6, 1.0))
    pelusa = L.trazos(bello, fuerza, 2)
    masc_cuero = np.clip(np.maximum(cuero * (0.62 + 0.3 * punto), pelusa * 0.8), 0, 1)
    masc_pelo = np.zeros(len(p))
    rough = mix_s(rough, 0.75, cuero)

    # ---- pelo por pelo: cejas y barba rala ----
    pelos, alfa = [], []
    cejc = col(ficha["ceja"])
    g = ficha["ceja_grosor"]
    arco_c = ficha["ceja_arco"]
    for sx in (1, -1):
        ex = m["ojo_l"][0]
        eje = [(ex - 0.020, 0.0165), (ex - 0.006, 0.0210 + arco_c * 0.4), (ex + 0.009, 0.0222 + arco_c),
               (ex + 0.0265, 0.0165 + arco_c * 0.2)]
        eje = np.array(eje)
        t_ = np.linspace(0, 1, len(eje))
        for i in range(int(480 * ficha.get("ceja_densidad", 1.0))):
            t = rng.random() ** 1.05
            cx, cz = np.interp(t, t_, eje[:, 0]), np.interp(t, t_, eje[:, 1])
            gr = g * (1 - 0.6 * t ** 2) * (0.75 + 0.25 * min(t * 4, 1))
            off = rng.triangular(-1, 0, 1)
            a0 = front(sx * cx, ez + cz + off * gr)
            ang = math.radians(np.interp(t, (0, 0.18, 0.5, 1), (82, 45, 12, -28)) - off * 16 + rng.normal(0, 9))
            ln = rng.uniform(0.0045, 0.0085) * (1 - 0.3 * t)
            mid = (cx + math.cos(ang) * ln * 0.55, cz + off * gr + math.sin(ang) * ln * 0.55)
            end = (cx + math.cos(ang - 0.25) * ln, cz + off * gr + math.sin(ang - 0.25) * ln)
            if any(math.hypot(mid[0] - a, mid[1] - b) < 0.0028 for a, b in ficha.get("corte_ceja", {}).get(sx, [])):
                continue
            pelos.append([a0, front(sx * mid[0], ez + mid[1]), front(sx * end[0], ez + end[1])])
            alfa.append(rng.uniform(0.45, 0.95))
    cejas = L.trazos(pelos, alfa, 2)
    sombra = np.zeros(len(p))
    for sx in (1, -1):
        ex = m["ojo_l"][0]
        d, s = poly_dist(p, [front(sx * (ex - 0.019), ez + 0.0172), front(sx * (ex + 0.004), ez + 0.0215 + arco_c),
                             front(sx * (ex + 0.025), ez + 0.0170)])
        sombra = np.maximum(sombra, np.exp(-(d / (g * 0.9)) ** 2) * (1 - 0.4 * s))
    masc_pelo = np.maximum(masc_pelo, np.clip(sombra * 0.30 + cejas * 0.92, 0, 1))
    h += cejas * 0.00018

    if male:
        idx = np.nonzero((zbarba > 0.25) & (lab < 0.1) & (cic < 0.3))[0]
        idx = rng.choice(idx, min(len(idx), 9000), replace=False)
        idx = idx[rng.random(len(idx)) < zbarba[idx]]
        pelos, alfa = [], []
        for i in idx:
            d = np.array((p[i, 0] * 3.0, 0, -1.0)) + rng.normal(0, 0.35, 3)
            d -= n[i] * (d @ n[i])
            d /= np.linalg.norm(d) + 1e-9
            pelos.append([p[i], p[i] + d * rng.uniform(0.0009, 0.0022)])
            alfa.append(rng.uniform(0.4, 0.9))
        st = L.trazos(pelos, alfa, 2)
        masc_pelo = np.maximum(masc_pelo, st * 0.8 * ficha.get("sombra_barba", 1.0))
        h += st * 0.00012

    # interior de la boca y fondo de las cuencas
    boca_int = np.isin(L.tri, m["tris_boca"])
    c = mix(c, col("5a221e") * (0.45 + 0.55 * smooth(0.0, 0.6, L.ao))[:, None], boca_int * 0.95)
    c = mix(c, col("8a4c46"), np.isin(L.tri, m["tris_cuencas"]) * 0.6)
    rough = mix_s(rough, 0.3, boca_int)

    # ---- salida ----
    def img(v, ch=3):
        a = np.zeros((S, S, ch), np.float32) if ch > 1 else np.zeros((S, S), np.float32)
        a[L.mask] = v
        a, _ = dilate(a, L.mask, 14)
        return a

    albedo = cv2.resize(img(np.clip(c, 0, 1)), (1024, 1024), interpolation=cv2.INTER_AREA)
    # relieve (metros) -> normal en tangente, con el tamaño real de cada texel
    P = img(p)
    H = cv2.GaussianBlur(img(h, 1), (0, 0), 0.8)

    def paso(a, ax):
        d = np.roll(a, -1, ax) - np.roll(a, 1, ax)
        return d

    du = np.clip(np.linalg.norm(paso(P, 1), axis=2), 2e-4, 3e-3)
    dv = np.clip(np.linalg.norm(paso(P, 0), axis=2), 2e-4, 3e-3)
    nx = -paso(H, 1) / du
    ny = paso(H, 0) / dv  # +Y = arriba en la textura (OpenGL)
    N = np.stack([nx, ny, np.ones_like(nx)], 2)
    N /= np.linalg.norm(N, axis=2, keepdims=True)
    normal = cv2.resize(N * 0.5 + 0.5, (1024, 1024), interpolation=cv2.INTER_AREA)
    # R rugosidad, G cuero cabelludo, B cejas y barba rala
    r = cv2.resize(img(np.stack([np.clip(rough, 0.2, 0.95), masc_cuero, masc_pelo], 1).astype(np.float32)), (1024, 1024), interpolation=cv2.INTER_AREA)
    return albedo, normal, r


def mix_s(a, b, k):
    return a * (1 - k) + b * k


# ---------- ojo ----------
def ojo(iris_hex, seed=1):
    """512x512: mitad izquierda ojo (proyección frontal, radio del globo = 0.5 de la celda), derecha marfil para dientes."""
    n = 512
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:n, 0:n].astype(np.float32)
    u, v = (x + 0.5) / n * 2 - 1, (y + 0.5) / n * 2 - 1
    d = np.sqrt(u * u + v * v)
    th = np.arctan2(v, u)
    P = np.stack([u, v, u * 0], -1).reshape(-1, 3)
    ns = fbm(P, 7, 51).reshape(n, n)
    c = np.tile(col("c2b6ac"), (n, n, 1)).astype(np.float32)
    c = mix(c, col("a98f86"), smooth(0.55, 1.0, d) * 0.75)
    c *= (1 + ns * 0.05)[..., None]
    ven = np.zeros((n, n), np.uint8)
    for _ in range(46):  # venitas: desde el borde hacia el iris
        a = rng.uniform(0, 2 * math.pi)
        r = rng.uniform(0.85, 1.0)
        pts = []
        for i in range(rng.integers(6, 14)):
            pts.append((int((math.cos(a) * r + 1) * n / 2), int((math.sin(a) * r + 1) * n / 2)))
            a += rng.normal(0, 0.07)
            r -= rng.uniform(0.02, 0.045)
            if r < 0.6:
                break
        cv2.polylines(ven, [np.array(pts)], False, int(rng.uniform(60, 150)), 1, cv2.LINE_AA)
    c = mix(c, col("9a3f38"), ven / 255.0 * 0.8)
    ri = 0.47
    ir = col(iris_hex)
    fib = vnoise(np.stack([th * 17, d * 3.5, d * 0], -1), 1.0, 53) * 0.65 + vnoise(np.stack([th * 41, d * 9, d * 0], -1), 1.0, 54) * 0.35
    fib = np.where(np.abs(th) > math.pi - 0.06, fib * 0.3, fib)
    ic = ir * (1.0 + fib * 0.75)[..., None]
    ic = mix(ic, np.minimum(ir * (1.7, 1.35, 0.8), 1), smooth(0.26, 0.16, d + fib * 0.03) * 0.75)  # collarete
    ic = mix(ic, ic * 1.45, smooth(-0.1, 0.45, v) * smooth(0.2, 0.3, d) * smooth(0.45, 0.35, d))  # luz abajo
    ic = mix(ic, ir * 0.28, smooth(ri * 0.74, ri * 0.98, d + fib * 0.012))  # anillo limbal
    c = mix(c, np.clip(ic, 0, 1), smooth(ri + 0.022, ri - 0.012, d))
    c = mix(c, col("070505"), smooth(0.175, 0.145, d + fib * 0.006))
    img = np.zeros((n, n * 2, 3), np.float32)
    img[:, :n] = c
    img[:, n:] = col("d8cbb0")
    return img


# ---------- atlas de pelo propio (compartido por todo el pelo, cejas aparte) ----------
def atlas_pelo(seed=7):
    """1024x1024 RGBA, 4 franjas de 256 (raíz arriba, punta abajo): casquete, mechón, sueltos, barba.
    R = tono de la hebra, G = azar por hebra (canas), B = profundidad, A = cobertura."""
    rng = np.random.default_rng(seed)
    K = 2
    W, H = 256 * K, 1024 * K
    franjas = []
    # hebras, mechas (0 = base pareja), dispersión en la raíz, largo (min,max), grosor, onda
    # cada mecha ocupa su cuarto de franja y se junta en la punta: una tarjeta = un mechón puntiagudo, no un rectángulo
    specs = [(1500, 0, 0, (0.88, 1.0), 2, 2.5, True),
             (150, 4, 13.0, (0.55, 1.0), 2, 4.0, False),
             (32, 4, 12.0, (0.45, 1.0), 2, 8.0, False),
             (68, 4, 13.0, (0.55, 1.0), 2, 7.0, False)]
    for si, (n, grupos, gw, (l0, l1), grosor, onda, fondo) in enumerate(specs):
        rgb = np.zeros((H, W, 3), np.uint8)
        a = np.zeros((H, W), np.uint8)
        if fondo:  # base casi opaca que se deshilacha en la punta
            a[:int(H * 0.72)] = 235
        rgb[:] = (110, 128, 60)
        centros = [((g + 0.5) / max(grupos, 1), rng.uniform(0, 6.3)) for g in range(max(grupos, 1))]
        orden = np.sort(rng.random(n))  # profundidad: las de atrás primero, más oscuras
        for i in range(n):
            prof = orden[i]
            if grupos:
                cx, fase = centros[i % grupos]
                x0 = cx * W + float(np.clip(rng.normal(0, gw * K), -27 * K, 27 * K))
                xt = cx * W + rng.normal(0, gw * K * 0.22)  # se juntan en la punta
            else:
                x0 = rng.uniform(4, W - 4)
                xt, fase = x0 + rng.normal(0, 9 * K), rng.uniform(0, 6.3)
            ln = rng.uniform(l0, l1) * H * 0.98
            y0 = rng.uniform(0, H * 0.04) if si != 3 else rng.uniform(0, H * 0.12)
            t = np.linspace(0, 1, 40)
            amp = onda * K * rng.uniform(0.4, 1.4)
            xs = x0 + (xt - x0) * t ** 1.3 + np.sin(t * rng.uniform(4, 9) + fase + rng.normal(0, 0.3)) * amp * t
            ys = y0 + np.minimum(ln, H - y0 - 2) * t
            tono = float(np.clip(rng.normal(0.52, 0.18) * (0.6 + 0.55 * prof), 0.08, 1.0))
            color = (int(tono * 255), int(rng.random() * 255), int(prof * 255))
            pts = np.stack([xs, ys], 1)
            for k0, k1, f in ((0, 24, 1.0), (23, 33, 0.6), (32, 40, 0.3)):  # punta que se afina
                seg = np.round(pts[k0:k1] * 8).astype(np.int32)
                th = max(1, int(round(grosor * K * (0.5 + 0.5 * f))))
                cv2.polylines(rgb, [seg], False, color, th + 1, cv2.LINE_AA, 3)
                cv2.polylines(a, [seg], False, int(255 * (0.55 + 0.45 * f)), th, cv2.LINE_AA, 3)
        out = np.dstack([rgb, a])
        franjas.append(cv2.resize(out, (256, 1024), interpolation=cv2.INTER_AREA))
    return np.concatenate(franjas, 1).astype(np.float32) / 255


def atlas_pestanas(seed=9):
    """512x128 RGBA: flequillo de pestañas, raíz arriba."""
    rng = np.random.default_rng(seed)
    a = np.zeros((256, 1024), np.uint8)
    for i in range(150):
        x = rng.uniform(8, 1016)
        ln = rng.uniform(110, 235) * (0.55 + 0.45 * math.sin(math.pi * x / 1024))
        t = np.linspace(0, 1, 14)
        lean = (x / 1024 - 0.5) * 150 + rng.normal(0, 18)
        pts = np.stack([x + lean * t ** 2, 4 + ln * t], 1)
        for k0, k1, th in ((0, 8, 6), (7, 11, 4), (10, 14, 2)):
            cv2.polylines(a, [np.round(pts[k0:k1] * 8).astype(np.int32)], False, 255, th, cv2.LINE_AA, 3)
    a = cv2.resize(a, (512, 128), interpolation=cv2.INTER_AREA).astype(np.float32) / 255
    return np.dstack([np.full((128, 512, 3), 0.5, np.float32), a])
