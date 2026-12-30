"""Layout del Marjal de los Ecos (x este, z sur; norte = -Z; 1 m). Un pantano llano con el agua quieta a 8 m:
matas de barro, calzadas, y un riscal alrededor. Se entra por el este, pegado a la puerta oeste de la Ciudad."""
import numpy as np

SEED = 51
HALF = 256  # `half` de data/region/marjal.tres
BASE = 8.0
NORTH_RISE = 0.0
SPARSE = 0.12
WATER_LEVEL = 8.0  # el agua está en todo lo que quede por debajo
ROAD_FLOOR = 8.35  # las calzadas van siempre secas
COSTURAS = {"E": "ciudad"}
PASOS = [(176, 14, 8.6, 226, 14, 16.0, 6.5), (239, 14, 16.0, 272, 14, 16.0, 6.5)]  # el desfiladero a la Ciudad


def relieve(h, X, Z, wx, wz, fbm):
    """Barro: matas apenas fuera del agua y pozas de menos de un metro."""
    bed = WATER_LEVEL - 0.28 + fbm(46, 301) * 0.8 + fbm(14, 302, 3) * 0.3
    return np.clip(bed, WATER_LEVEL - 0.95, WATER_LEVEL + 0.8).astype(np.float32)


W = WATER_LEVEL
# (x, z, radio, alto, mezcla)
FLATS = {
    "entrada": (178, 14, 10, W + 0.55, 8),
    "palafitos": (120, 150, 34, W - 0.4, 12),
    "arbol_madre": (0, -130, 30, W + 0.4, 10),
    "eco_1": (-150, 40, 10, W + 0.55, 9),
    "eco_2": (60, -20, 10, W + 0.55, 9),
    "eco_3": (150, -120, 11, W + 0.55, 9),
    "capilla": (-120, -150, 18, W - 0.2, 10),
    "alambique": (-60, 120, 13, W + 0.55, 10),
    "barcas": (-40, 30, 15, W + 0.3, 10),
    "hongal": (-170, -62, 22, W + 0.45, 12),
    "campanario": (44, 84, 11, W - 0.3, 8),
    "raiz_hueca": (-112, 152, 13, W + 0.5, 10),
    "pescadores": (82, -80, 12, W + 0.55, 9),
    "lloronas": (-40, -62, 12, W + 0.45, 10),
    "faro_fatuo": (120, -186, 10, W + 0.6, 10),
}
HILLS = [(-206, -190, 30, 8), (190, 180, 34, 9), (-190, 200, 32, 7), (196, -190, 30, 9), (30, 200, 26, 3)]
BASIN = [(-214, -60), (-228, -170), (-170, -226), (-40, -232), (90, -222), (190, -214), (228, -150), (222, -60),
         (232, -8), (272, -2), (272, 30), (232, 36), (226, 110), (214, 196), (150, 222), (20, 228), (-110, 222),
         (-196, 208), (-228, 130), (-230, 40)]
# Caño Mudo: la única agua honda que corre, al mismo nivel que el resto.
RIVER = [(-120, -300, W), (-200, -130, W), (-214, -20, W), (-188, 92, W), (-134, 188, W), (-60, 240, W), (-40, 300, W)]
RIVER_HALF = 3.5
BRIDGE = (-250.0, -250.0, 0.0, 6.0, 3.0)  # sin puente a mano: los pone cada cruce de calzada
# Pozas negras: (x, z, radio, nivel, hondo, orilla)
POOLS = [(182, 46, 17, W, 1.0, 5), (-86, -40, 16, W, 1.05, 6), (90, 40, 14, W, 1.0, 6)]

# Los mismos puntos que usa poi_marjal.gd.
SHRINES = [(184, 4), (98, 142), (-48, 106), (-138, 46), (26, 4), (-106, -134), (4, -94), (138, -108), (-158, -58)]

ROADS = {
    "entrada": (2.0, [(270, 14), (226, 14), (178, 14), (146, 18), (104, 4), (60, -20)]),
    "palafitos": (1.6, [(146, 18), (142, 66), (132, 102), (122, 124)]),
    "poniente": (1.6, [(60, -20), (24, 0), (-40, 30), (-92, 42), (-148, 42)]),
    "alambique": (1.3, [(-40, 30), (-52, 70), (-60, 118)]),
    "pasarela_sur": (1.2, [(88, 150), (56, 138), (4, 130), (-48, 122)]),
    "madre": (1.8, [(60, -20), (30, -48), (8, -74), (0, -103)]),
    "capilla": (1.2, [(-92, 42), (-116, -16), (-124, -86), (-120, -134)]),
    "eco3": (1.3, [(60, -20), (90, -54), (82, -80), (118, -106), (146, -118)]),
    "hongal": (1.2, [(-116, -16), (-140, -42), (-168, -60)]),
    "raiz": (1.0, [(-60, 118), (-84, 136), (-110, 150)]),
    "lloronas": (1.0, [(24, 0), (-8, -34), (-40, -60)]),
    "campanario": (1.0, [(142, 66), (96, 82), (54, 84)]),
    "osario": (1.0, [(178, 14), (188, 24), (186, 30)]),
    "faro": (1.0, [(146, -118), (136, -156), (122, -182)]),
}

VISTAS = [((178, 14), (60, -20), 8, 18), ((60, -20), (0, -140), 8, 30), ((-40, 30), (0, -140), 8, 24), ((142, 66), (122, 146), 8, 26)]
MEADOWS = [(60, 40, 16), (-60, -10, 18), (40, -140, 14), (-90, 90, 16)]
WOODS = []
CLEARINGS = [(v[0], v[1], v[2] + 2) for v in FLATS.values()] + [(x, z, 6) for x, z in SHRINES] + [(182, 46, 22)]
FRAMING = [(194, -4, 1.3), (196, 30, 1.4), (110, -8, 1.3), (20, -66, 1.5), (-22, -92, 1.6), (26, -94, 1.6)]
PATCHES = [("hongo_gigante", -170, -62, 34, 30, 0.6, 1.8), ("hongo_c", -170, -62, 36, 110, 0.8, 2.2), ("hongo_gigante", -112, 156, 22, 8, 0.5, 1.2),
           ("hongo_c", 0, -130, 44, 70, 0.8, 2.0), ("raiz_a", 0, -130, 40, 22, 1.2, 2.6), ("juncos", 182, 46, 24, 70, 0.8, 1.4),
           ("juncos", -86, -40, 22, 60, 0.8, 1.4), ("juncos", 90, 40, 20, 50, 0.8, 1.4), ("hongo_c", -40, 30, 40, 40, 0.6, 1.4)]
TINTE = ("1f2a17", "35421f", "3b3424", "242016", "34382a", "3a4034", "3f4434", "2f4a26")
# Otra flora: árboles de pantano, muertos y hongos en lugar de bosque y flores.
REMAP = {"arbol_bosque_a": ("arbol_pantano_a", 1), "arbol_bosque_b": ("arbol_pantano_b", 1), "arbol_otono": ("arbol_pantano_a", 2),
         "cerezo": ("arbol_pantano_b", 2), "arbol_bosque_c": ("sauce", 2), "arbol_dorado": ("sauce", 2), "pino_a": ("arbol_muerto_a", 1),
         "pino_b": ("arbol_muerto_b", 1), "flor_a": ("hongo_c", 3), "flor_b": ("hongo_c", 3), "lavanda": ("juncos", 2),
         "girasol": (None, 1), "trigo": (None, 1), "arbusto_b": ("hongo_b", 2)}
COSTURA_IRREGULAR = True  # la unión con la ciudad no sigue el cuadrado
