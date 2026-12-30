"""Layout de la Cordillera de Cristal (x este, z sur; norte = -Z; 1 m). La montaña sube del Refugio (20 m) a la
cumbre (128 m) en terrazas; se entra por el oeste, pegada a la puerta este de la Ciudad. Datos puestos a mano."""
import numpy as np

SEED = 33
HALF = 256  # `half` de data/region/cordillera.tres
BASE = 20.0
NORTH_RISE = 0.0
SPARSE = 0.30  # pinar ralo
COSTURAS = {"O": "ciudad"}

# Escalones de norte a sur: (z donde empieza a subir, alto). Entre uno y otro, una ladera que se sube a pie.
TERRAZAS = [(150, 30), (100, 46), (30, 60), (-25, 74), (-70, 88), (-110, 100), (-150, 114)]
ARENA = (0, -200, 24.0, 126.0)  # x, z, radio, alto


def _smooth(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def relieve(h, X, Z, wx, wz, fbm):
    zz = Z + (wz - Z) * 0.6
    lvl = np.full(h.shape, 22.0, np.float32)
    prev = 22.0
    for z0, alto in TERRAZAS:
        lvl += (alto - prev) * _smooth(z0 + 17, z0 - 17, zz)
        prev = alto
    lvl += fbm(60, 201) * 3.0 + fbm(21, 202, 3) * 1.2 + np.clip(fbm(75, 203), 0, 1) * 9.0 * _smooth(150, 60, Z)
    # Los senderos se tallan antes, con su altura en cada cruce: así ninguno pasa del 20 % ni deja escalones.
    d, y = _cerca(X, Z)
    lvl += (y + fbm(20, 205) * 0.3 - lvl) * (1 - _smooth(2.5, 13, d + np.abs(fbm(14, 204, 3)) * 3))
    # La corona: meseta con un anillo de roca que solo se abre al sur.
    ax, az, ar, ay = ARENA
    q = np.hypot(X - ax, Z - az)
    lvl += (ay - lvl) * (1 - _smooth(ar + 10, ar + 22, q))
    door = (1 - _smooth(5.0, 7.0, np.abs(X - ax))) * (Z > az)
    lvl += 16.0 * _smooth(ar + 1.0, ar + 3.5, q) * (1 - _smooth(ar + 9, ar + 13, q)) * (1 - door)
    return lvl.astype(np.float32)


def _cerca(X, Z):
    """Distancia al sendero más cercano (descontado el ancho del cañón de entrada) y la altura que le toca ahí."""
    d = np.full(X.shape, 1e9, np.float32)
    num, den = np.zeros(X.shape), np.zeros(X.shape)  # promedio pesado: en los cruces no queda escalón
    for name, pts, alts in perfiles():
        a = 9.0 if name == "entrada" else 0.0
        curva, hs = _curva(pts, alts)
        for (ax, az), (bx, bz), ay, by in zip(curva, curva[1:], hs, hs[1:]):
            x0, x1 = int(min(ax, bx)) + HALF - 26, int(max(ax, bx)) + HALF + 27
            z0, z1 = int(min(az, bz)) + HALF - 26, int(max(az, bz)) + HALF + 27
            v = (slice(max(z0, 0), z1), slice(max(x0, 0), x1))
            x, z = X[v], Z[v]
            t = np.clip(((x - ax) * (bx - ax) + (z - az) * (bz - az)) / max((bx - ax) ** 2 + (bz - az) ** 2, 1e-6), 0, 1)
            q = np.hypot(x - ax - (bx - ax) * t, z - az - (bz - az) * t) - a
            w = (q + a + 1.0) ** -6.0  # la distancia al eje, sin el ancho del cañón
            num[v] += w * (ay + (by - ay) * t)
            den[v] += w
            d[v] = np.minimum(d[v], q)
    return d, (num / np.maximum(den, 1e-12)).astype(np.float32)


def _curva(pts, alts):
    """La misma curva Catmull-Rom que dibuja terreno.py, con la altura interpolada."""
    p = [np.array(v, float) for v in pts]
    p = [2 * p[0] - p[1]] + p + [2 * p[-1] - p[-2]]
    out, hs = [], []
    for i in range(1, len(p) - 2):
        a, b, c, d = p[i - 1:i + 3]
        n = max(int(np.linalg.norm(c - b) / 3.0), 2)
        for t in np.linspace(0, 1, n, endpoint=False):
            out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
            hs.append(alts[i - 1] + (alts[i] - alts[i - 1]) * t)
    out.append(p[-2])
    hs.append(alts[-1])
    return out, hs


def rematar(h, X, Z):
    d, y = _cerca(X, Z)
    h = h + (y - h) * (1 - _smooth(1.8, 7.0, d))
    # Difusión aislada dentro de la huella: reparte los picos sin traer las paredes. La costura no se toca.
    huella = ((d < 3.0) & (X > -250)).astype(float)
    n = sum(np.roll(huella, k, a) for a in (0, 1) for k in (1, -1))
    for _ in range(250):
        m = sum(np.roll(h * huella, k, a) for a in (0, 1) for k in (1, -1)) / np.maximum(n, 1)
        h = np.where((huella > 0) & (n > 0), m, h).astype(h.dtype)
    return h


# Altura en las puntas (y quiebres) de cada sendero; None = la que ya tiene el sendero del que sale.
ALTOS = {"entrada": {0: 20.0, 1: 20.0, -1: 22.0}, "lago": {0: 22.0, -1: 46.0}, "expedicion": {0: 22.0, -1: 32.0},
         "grave": {0: 22.0, -1: 52.0}, "medio": {0: 46.0, -1: 76.0}, "cairns": {0: None, -1: 56.0}, "agudo": {0: 76.0, -1: 80.0},
         "gruta": {0: 52.0, -1: 74.0}, "ingravido": {0: None, -1: 96.0}, "cumbre": {0: 76.0, -3: 122.0, -2: 126.0, -1: 126.0},
         "ingravido_cumbre": {0: 96.0, -1: None}, "mirador": {0: None, -1: 110.0},
         "caravana": {0: None, -1: None}, "cuencos": {0: None, -1: 36.0}, "afinadores": {0: None, -1: 102.0}}
_perfiles = []


def perfiles():
    """[(nombre, puntos, altura de cada punto)]: lineal por distancia entre las alturas fijadas."""
    if _perfiles:
        return _perfiles
    for name, (_half, pts) in ROADS.items():
        fixed = {}
        for i, v in ALTOS[name].items():
            i %= len(pts)
            if v is None:  # el punto más cercano de un sendero ya trazado
                p = np.array(pts[i], float)
                best = (1e9, 0.0)
                for _n, other, alts in _perfiles:
                    for a, b, ay, by in zip(other, other[1:], alts, alts[1:]):
                        a, b = np.array(a, float), np.array(b, float)
                        t = float(np.clip((p - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1))
                        q = float(np.linalg.norm(p - a - (b - a) * t))
                        if q < best[0]:
                            best = (q, ay + (by - ay) * t)
                v = best[1]
            fixed[i] = v
        at = np.r_[0, np.cumsum([np.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:])])]
        keys = sorted(fixed)
        _perfiles.append((name, pts, [float(v) for v in np.interp(at, at[keys], [fixed[k] for k in keys])]))
    return _perfiles


# (x, z, radio, alto, mezcla): suelo plano para los lugares.
FLATS = {
    "paso_oeste": (-224, -14, 11, 20.0, 8),
    "refugio": (-40, 170, 22, 22.0, 14),
    "lago_espejo": (90, 60, 31, 46.0, 10),
    "cristal_grave": (-150, 40, 13, 52.0, 12),
    "cristal_medio": (30, -40, 14, 76.0, 14),
    "cristal_agudo": (160, -70, 14, 80.0, 12),
    "campo_ingravido": (-120, -110, 27, 96.0, 14),
    "expedicion": (170, 120, 18, 32.0, 14),
    "corona": (0, -200, 24, 126.0, 6),
    "mirador_aurora": (150, -150, 11, 112.0, 14),
    "cuencos": (70, 140, 12, 36.0, 10),
    "gruta_azul": (-186, -60, 12, 74.0, 10),
    "caravana": (-120, 60, 11, None, 12),
    "afinadores": (96, -112, 13, None, 12),
    "campanas": (-70, 90, 11, None, 12),
    "cairns": (186, 20, 11, 56.0, 12),
    "arco_helado": (-62, -38, 10, None, 12),
}
HILLS = [(-90, 20, 36, 9), (60, -150, 30, 12), (-190, -140, 40, 16), (190, -190, 45, 18), (200, 80, 30, 8),
         (30, 100, 24, 7), (-40, -90, 26, 8), (-200, 180, 40, 14), (110, -200, 34, 14), (-100, -210, 40, 18)]

# Cuenca jugable: afuera suben las paredes. El pasillo del oeste llega hasta la costura.
BASIN = [(-226, -40), (-216, -130), (-170, -200), (-80, -232), (70, -234), (170, -214), (222, -150), (230, -40),
         (224, 80), (222, 170), (160, 222), (30, 230), (-100, 226), (-200, 200), (-228, 90), (-232, 20), (-270, 6), (-270, -34)]

# Arroyo helado al sur: no corta ningún camino.
RIVER = [(-150, 238, 19.0), (-120, 240, 18.9), (10, 236, 18.7), (130, 230, 18.5), (270, 236, 18.2)]
RIVER_HALF = 3.0
BRIDGE = (10.0, 236.0, 0.0, 8.0, 3.0)
PASOS = [(-270, -14, 20.0, -230, -14, 20.0, 6.5)]

SHRINES = [(-220, -4), (-140, 100), (-58, 182), (104, 94), (-112, 62), (44, -30), (-104, -96), (140, -66), (8, -160), (148, 108)]

ROADS = {
    "entrada": (2.2, [(-268, -14), (-230, -14), (-200, 14), (-172, 92), (-112, 150), (-64, 170), (-40, 170)]),
    "lago": (1.8, [(-40, 170), (16, 154), (66, 120), (92, 94)]),
    "expedicion": (1.4, [(-40, 170), (26, 188), (100, 168), (150, 138), (170, 120)]),
    "grave": (1.4, [(-40, 170), (-72, 122), (-70, 92), (-108, 72), (-148, 42)]),
    "medio": (1.6, [(92, 94), (128, 68), (130, 26), (100, -4), (64, -6), (34, -38)]),
    "cairns": (1.2, [(128, 68), (160, 46), (186, 22)]),
    "agudo": (1.4, [(34, -38), (78, -54), (120, -52), (158, -68)]),
    "gruta": (1.2, [(-148, 42), (-124, 6), (-156, -26), (-186, -58)]),
    "ingravido": (1.4, [(-124, 6), (-92, -20), (-62, -38), (-66, -64), (-96, -70), (-120, -108)]),
    "cumbre": (1.8, [(34, -38), (-4, -66), (32, -92), (100, -112), (44, -136), (-2, -128), (-40, -146), (-20, -166), (0, -170), (0, -186)]),
    "ingravido_cumbre": (1.2, [(-120, -108), (-88, -132), (-60, -122), (-40, -146)]),
    "mirador": (1.2, [(100, -112), (100, -134), (126, -126), (150, -150)]),
    "caravana": (1.1, [(-108, 72), (-122, 60)]),
    "cuencos": (1.1, [(66, 120), (70, 138)]),
    "afinadores": (1.1, [(88, -109), (96, -110)]),
}

VISTAS = [((-224, -14), (-40, 120), 10, 30), ((-40, 170), (30, -40), 14, 30), ((92, 94), (0, -200), 16, 36), ((-148, 42), (30, -40), 10, 24)]
MEADOWS = [(-60, 120, 18), (40, 60, 22), (-20, 40, 20), (120, -20, 16), (-90, -60, 16), (190, 160, 18), (60, 180, 16)]
WOODS = []
# Cristales creciendo de la roca: cian y violeta, más grandes cerca de la cumbre.
PATCHES = [("cristal_a", -150, 40, 24, 16, 0.8, 1.8), ("cristal_b", 30, -40, 26, 16, 0.8, 2.0), ("cristal_a", 160, -70, 24, 18, 0.8, 2.0),
           ("cristal_b", -186, -60, 20, 22, 0.8, 1.9), ("cristal_c", 90, 60, 44, 40, 0.8, 1.6), ("cristal_a", 0, -200, 40, 30, 1.0, 2.2),
           ("cristal_b", -120, -110, 36, 20, 0.7, 1.6), ("cristal_c", -200, -10, 40, 18, 0.6, 1.3), ("cristal_a", 96, -112, 22, 12, 0.8, 1.6),
           ("cristal_c", -40, -40, 80, 40, 0.6, 1.4), ("cristal_c", 60, 130, 70, 30, 0.6, 1.2)]
CLEARINGS = [(v[0], v[1], v[2] + 3) for v in FLATS.values()] + [(x, z, 6) for x, z in SHRINES]
FRAMING = [(-214, -30, 1.3), (-212, 6, 1.4), (-58, 150, 1.3), (-18, 190, 1.2), (8, -150, 1.2)]
BARE = [(0, 0, 500, 1)]  # ni una mata de pasto: todo es nieve
PAVED = [(90, 60, 29, 3, 1.8), (10, 236, 4, 3, 1.0)]  # el hielo del Lago Espejo
TINTE = ("aeb9c8", "c4cedb", "7b7670", "7fa6bd", "c4cedb", "67727c", "8cb4cc", "7a6c96")

# Otra flora: pinos y roca en lugar de bosque, sin flores ni helechos.
REMAP = {"arbol_bosque_a": ("pino_a", 1), "arbol_bosque_b": ("pino_b", 1), "arbol_bosque_c": ("pino_a", 1), "arbol_otono": ("pino_b", 1),
         "arbol_dorado": ("pino_a", 1), "sauce": ("pino_b", 2), "cerezo": ("pino_a", 2), "helecho": (None, 1), "arbusto_a": ("roca_e", 6),
         "arbusto_b": ("roca_c", 8), "flor_a": (None, 1), "flor_b": (None, 1), "lavanda": (None, 1), "hongo_a": (None, 1), "hongo_b": (None, 1),
         "juncos": ("cristal_c", 9), "nenufar": (None, 1)}
MAPA_NEVADO = True
COSTURA_IRREGULAR = True  # la unión con la ciudad no sigue el cuadrado
COSTURA_PASO = -14
