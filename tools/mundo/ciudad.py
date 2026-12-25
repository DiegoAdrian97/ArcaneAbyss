"""Layout of Ciudad de las Agujas and its outskirts (x east, z south; north = -Z). Hand-placed data only.

A twelve-sided wall around the well. Avenues N, W and E are lined with houses; the south side is the esplanade of the
great spire. BUILDINGS is the plan of the town: the builder raises it and the map draws it."""
import math

SEED = 21
Y = 16.0  # level of the whole town
VERTEX, SIDE_MID = 108.0, 108.0 * math.cos(math.radians(15))

# (x, z, radius, height, blend): flat ground for POIs. height None = keep the local mean.
FLATS = {
    "ciudad": (0, 0, 116, Y, 16),
    "entrada_norte": (0, -228, 10, 17.0, 14),
    "entrada_oeste": (-228, 8, 10, 14.0, 12),
    "entrada_este": (228, -8, 10, 19.0, 12),
    "cantera": (112, -172, 17, 18.0, 12),
    "fortin": (184, -76, 27, 22.0, 18),
    "grieta_norte": (-92, -186, 14, 17.5, 12),
    "grieta_este": (196, -166, 14, 21.0, 12),
    "grieta_sur": (190, 112, 14, 15.0, 12),
    "callados": (104, 158, 25, 13.5, 14),
    "granja": (-198, 76, 20, 13.0, 12),
    "observatorio": (-196, -122, 23, 19.0, 16),
    "aguja_caida": (-6, 172, 24, 13.0, 14),
    "parador": (150, 30, 11, 17.0, 10),
}
# Extra hills: (x, z, radius, height)
HILLS = [(215, -80, 30, 12), (120, -200, 34, 12), (-215, -140, 34, 12), (210, 150, 34, 10), (-215, 130, 32, 9),
         (60, -200, 26, 6), (-60, -210, 28, 7), (160, -20, 22, 4), (150, 80, 26, 5), (-190, -40, 28, 5), (40, 216, 30, 7)]
NORTH_RISE = 3.0
SPARSE = 0.16

# Playable basin (walls rise outside it).
BASIN = [(-226, -190), (-150, -226), (-40, -232), (-14, -240), (14, -240), (40, -232), (150, -226), (222, -190),
         (232, -60), (240, -22), (240, 6), (232, 40), (226, 160), (150, 226), (40, 232), (-60, 226), (-170, 214),
         (-226, 150), (-232, 40), (-240, 22), (-240, -6), (-232, -40)]

# River, N -> SE around the west and south of the wall: (x, z, water level)
RIVER = [(-140, -264, 14.6), (-152, -205, 14.0), (-146, -140, 13.4), (-142, -70, 12.8), (-146, 8, 12.2),
         (-150, 70, 11.6), (-130, 132, 11.0), (-84, 186, 10.4), (-20, 212, 10.0), (60, 208, 9.6), (120, 214, 9.2), (176, 262, 8.8)]
RIVER_HALF = 4.5
BRIDGE = (-146, 8, 0.0, 24.0, 6.0)  # x, z, yaw, length (along x), width
BRIDGE_ALONG_X = True
PASOS = [(0, -228, 17.0, 0, -257, 15.0, 6.5)]  # the north gorge, into the valley
COSTURAS = {"N": "valle"}

SHRINES = [(13.5, 27.5), (11, -166), (-176, 0), (150, 41), (76, 140), (-184, 60), (166, -56)]

# name: (half width, points)
ROADS = {
    "norte": (2.4, [(0, -100), (0, -130), (-5, -165), (4, -200), (0, -232), (0, -262)]),
    "oeste": (2.2, [(-98, 0), (-122, 4), (-134, 8), (-158, 8), (-180, 6), (-206, 4), (-232, 8), (-250, 8)]),
    "este": (2.2, [(98, 0), (125, -2), (165, -12), (200, -6), (232, -8), (250, -8)]),
    "sur": (2.2, [(0, 98), (2, 122), (-2, 146), (-6, 172)]),
    "ronda_ne": (1.4, [(-4, -162), (52, -160), (112, -172), (150, -140), (166, -108), (166, -60), (165, -12)]),
    "ronda_se": (1.4, [(165, -12), (150, 30), (142, 78), (130, 120), (104, 158), (60, 152), (0, 150)]),
    "ronda_no": (1.3, [(-4, -170), (-50, -180), (-92, -186), (-112, -150), (-118, -90), (-122, -40), (-122, 4)]),
    "ronda_so": (1.3, [(-122, 4), (-124, 50), (-108, 100), (-66, 138), (-2, 146)]),
    "grieta_este": (1.1, [(150, -140), (174, -158), (196, -166)]),
    "grieta_sur": (1.1, [(130, 120), (160, 118), (190, 112)]),
    "fortin": (1.4, [(166, -80), (176, -78), (184, -76)]),
    "granja": (1.3, [(-180, 6), (-188, 34), (-192, 56), (-198, 76)]),
    "observatorio": (1.3, [(-180, 6), (-186, -30), (-196, -70), (-192, -100), (-196, -122)]),
}

# Sight corridors kept clear of trees: (from, to, width_from, width_to)
VISTAS = [((0, -232), (0, 0), 14, 60), ((-232, 8), (0, 0), 12, 60), ((232, -8), (0, 0), 12, 60), ((-6, 172), (0, 60), 20, 40),
          ((166, -60), (184, -76), 10, 20), ((104, 158), (0, 0), 14, 40), ((-198, 76), (0, 0), 12, 50), ((-196, -122), (0, 0), 14, 50)]

# Extra tree-free discs (x, z, r)
CLEARINGS = [(0, 0, 122), (0, -228, 16), (-228, 8, 16), (228, -8, 16), (112, -172, 21), (184, -76, 31), (-92, -186, 18),
             (196, -166, 18), (190, 112, 18), (104, 158, 28), (-198, 76, 23), (-196, -122, 26), (-6, 172, 28), (150, 34, 14),
             (11, -166, 7), (-176, 0, 7), (76, 140, 7), (-184, 60, 7), (166, -56, 7), (-146, 8, 14)]

FRAMING = [(-12, -206, 1.6), (13, -210, 1.5), (-15, -150, 1.4), (16, -146, 1.45), (-206, 16, 1.5), (-204, -8, 1.4),
           (206, 4, 1.5), (208, -20, 1.4), (-24, 150, 1.4), (26, 172, 1.5), (142, -36, 1.4), (84, 172, 1.4)]

ASH = [(-92, -186, 12, 12), (196, -166, 12, 12), (190, 112, 12, 12)]
COBBLE_DISC = (0, 0, 101)
COBBLE_STREETS = [(3.4, [(0, -98), (0, -126)]), (3.2, [(-98, 0), (-126, 4)]), (3.2, [(98, 0), (126, -2)]), (3.2, [(0, 98), (2, 124)])]
PAVED = [(184, -76, 17, 6, 1.6), (104, 158, 9, 5, 1.6)]
# Earth and grass inside the walls: (x, z, radius)
GARDENS = [(-40, -58, 7), (-72, -44, 6), (-60, -72, 6), (32, 62, 6), (-32, 62, 6), (38, -66, 5), (70, -34, 5), (-68, 34, 5),
           (-30, 90, 6), (30, 90, 6), (-90, 24, 4), (90, 24, 4), (-90, -24, 4), (90, -24, 4), (-24, -90, 4), (24, -90, 4)]
HOLES = [(0, 0, 17.0, Y - 29.0)]  # x, z, radius, floor: the shaft of the well


# ------------------------------------------------------------------ the town plan
def face(x, z, tx, tz):
    """Yaw so that the front (-Z) looks at (tx, tz), like RegionKit.face."""
    return math.atan2(x - tx, z - tz)


SPIRES = {(270, 41): "aguja_b", (90, 49): "aguja_b", (0, 49): "aguja_a", (180, 58): "aguja_a"}  # (quarter, bearing) taken by a spire


def _plan():
    out = []

    def put(model, x, z, yaw):
        out.append([model, round(x, 2), round(z, 2), round(yaw, 4)])

    width = {"edificio_a": 8.3, "edificio_b": 9.2, "edificio_c": 10.3}
    depth = {"edificio_a": 9.8, "edificio_b": 9.9, "edificio_c": 11.0}
    # Avenues: two terraces each, arcades on the kerb.
    rows = {"n": "acbabc", "w": "bcacab", "e": "cabcba"}
    for way, pattern in rows.items():
        for side in (-1, 1):
            t = 39.0
            for ch in (pattern if side < 0 else pattern[::-1]):
                m = "edificio_" + ch
                along, off = t + width[m] / 2, side * (7.0 + depth[m] / 2)
                t += width[m]
                if way == "n":
                    put(m, off, -along, face(off, 0, 0, 0))
                elif way == "w":
                    put(m, -along, off, face(0, off, 0, 0))
                else:
                    put(m, along, off, face(0, off, 0, 0))
    # Ring street: houses with their back to the wall.
    k = 0
    for quarter in (0, 90, 180, 270):
        for b in (23, 32, 41, 49, 58, 67):
            bearing = quarter + b
            if 148 < bearing < 212:
                continue
            if (quarter, b) in SPIRES:
                x, z = 89.0 * math.sin(math.radians(bearing)), -89.0 * math.cos(math.radians(bearing))
                put(SPIRES[quarter, b], x, z, face(x, z, 0, 0))
                continue
            r = 85.0
            x, z = r * math.sin(math.radians(bearing)), -r * math.cos(math.radians(bearing))
            put("edificio_" + "abcacb"[(k * 5 + k // 3) % 6], x, z, face(x, z, 0, 0))
            k += 1
    for x, z in ((-22, 54), (22, 54)):
        put("edificio_c", x, z, face(x, z, 0, 60))
    # Guild halls and spires
    for m, x, z in (("sede_orden", -43, -39), ("sede_circulo", 42, -41), ("sede_liga", -43, 37), ("aguja_c", 0, 72)):
        put(m, x, z, face(x, z, 0, 0))
    for x, z in ((34, 84), (-34, 84)):
        put("aguja_a", x, z, 0.0)
    return out


def _wall():
    """[piece, x, z, yaw]: towers on the vertices, four stretches per side, a gate on the four winds."""
    out = []
    for k in range(12):
        b = math.radians(30 * k)
        n = (math.sin(b), -math.cos(b))
        t = (math.cos(b), math.sin(b))
        yaw = math.atan2(-n[0], -n[1])
        at = lambda d: (round(n[0] * SIDE_MID + t[0] * d, 2), round(n[1] * SIDE_MID + t[1] * d, 2))
        if k % 3 == 0:
            out.append(["puerta_ciudad", *at(0), round(yaw, 4)])
            for s in (-1, 1):
                out.append(["muralla", *at(s * 16.1), round(yaw, 4)])
                out.append(["machon", *at(s * 23.2), round(yaw, 4)])
        else:
            for d in (-18, -6, 6, 18):
                out.append(["muralla", *at(d * .99), round(yaw, 4)])
        v = math.radians(30 * k + 15)
        out.append(["muralla_torre", round(VERTEX * math.sin(v), 2), round(-VERTEX * math.cos(v), 2), round(math.atan2(-math.sin(v), math.cos(v)), 4)])
    return out


BUILDINGS = _plan()
WALL = _wall()
SIZES = {"edificio_a": (8.2, 9.8), "edificio_b": (9.1, 9.9), "edificio_c": (10.2, 11.0), "sede_orden": (13.6, 18.4), "sede_circulo": (16, 16),
         "sede_liga": (13, 11), "aguja_a": (9, 9), "aguja_b": (11, 11), "aguja_c": (17, 17), "puerta_ciudad": (20, 7), "muralla": (12.2, 3.4),
         "machon": (3, 3.4), "muralla_torre": (8, 8)}
