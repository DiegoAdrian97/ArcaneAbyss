"""Layout of Ciudad de las Agujas and its outskirts (x east, z south; north = -Z). Hand-placed data only.

An old town that grew crooked: OUTLINE is the wall, STREETS some twenty streets and passages that cross each other and the
three avenues, and every kerb is lined with houses wall to wall. The south side is the esplanade of the great spire.
BUILDINGS is the plan of the town: the builder raises it and the map draws it."""
import math

SEED = 21
HALF = 544  # the outskirts reach 544 m from the well
Y = 16.0  # level of the whole town
VERTEX, SIDE_MID = 108.0, 108.0 * math.cos(math.radians(15))

# (x, z, radius, height, blend): flat ground for POIs. height None = keep the local mean.
FLATS = {
    "ciudad": (0, 0, 116, Y, 16),
    "ciudad_ne": (70, -66, 58, Y, 16),
    "ciudad_se": (66, 62, 56, Y, 16),
    "ciudad_so": (-62, 60, 54, Y, 14),
    "ciudad_no": (-62, -60, 56, Y, 14),
    "entrada_norte": (0, -516, 10, 17.0, 14),
    "entrada_oeste": (-512, 14, 10, 16.0, 12),
    "entrada_este": (512, -14, 10, 20.0, 12),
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
    # the outer ring
    "vado": (-292, 52, 30, 13.5, 16),
    "molino": (292, 44, 26, 18.5, 16),
    "aserradero": (74, -300, 20, 18.0, 14),
    "bastion": (268, -262, 24, 24.0, 16),
    "atalaya": (-276, -268, 15, 25.0, 14),
    "tumulos": (-280, 268, 24, 15.0, 14),
    "contrabando": (262, 272, 20, 15.5, 14),
    "embarcadero": (36, 268, 14, 10.8, 12),
    "ermitano": (-90, 318, 12, 17.0, 12),
    # the far country
    "catarata": (-136, -446, 16, 17.6, 12),
    "villa": (-430, -230, 30, 20.0, 20),
    "faro": (446, -424, 14, 37.0, 26),
    "canada": (206, -446, 22, 21.0, 16),
    "termas": (424, 52, 18, 17.5, 14),
    "invernadero": (420, 152, 24, 16.0, 16),
    "cristal": (444, 278, 30, 16.5, 20),
    "barcos": (404, 412, 32, 8.0, 18),
    "arena": (-20, 436, 36, 15.0, 18),
    "circo": (-334, 404, 30, 13.5, 18),
    "agujas_hundidas": (-176, 452, 24, 14.0, 16),
    "reyes": (-452, 40, 12, None, 10),
    "posta": (-404, -14, 14, 16.4, 12),
    "ribera": (-452, 212, 12, 13.8, 10),
    "arcadas": (-300, -392, 10, None, 10),
    "mirador_este": (330, -346, 12, 30.0, 26),
    "ofrendas": (-214, -200, 11, None, 10),
    "banos": (74, -226, 10, None, 10),
    "picota": (60, 118, 7, None, 8),
}
# Extra hills: (x, z, radius, height)
HILLS = [(215, -80, 30, 12), (120, -200, 34, 12), (-215, -140, 34, 12), (210, 150, 34, 10), (-215, 130, 32, 9),
         (60, -200, 26, 6), (-60, -210, 28, 7), (160, -20, 22, 4), (150, 80, 26, 5), (-190, -40, 28, 5), (40, 216, 30, 7),
         (268, -270, 46, 9), (-276, -276, 44, 11), (-150, -300, 40, 8), (170, -310, 38, 7), (330, -110, 36, 10), (-330, -110, 38, 9),
         (332, 170, 36, 10), (-330, 190, 34, 8), (-190, 330, 38, 9), (150, 326, 36, 7), (-90, 326, 26, 5), (310, 110, 24, 5), (-60, -290, 26, 6),
         (446, -424, 70, 22), (330, -346, 44, 14), (-480, -330, 50, 14), (-360, -160, 40, 9), (480, 90, 40, 9), (-240, 380, 40, 8), (90, 470, 44, 10), (-480, 340, 44, 12),
         (200, 470, 34, 7), (360, 220, 36, 9), (-100, -480, 30, 8), (380, -90, 34, 8), (300, 350, 30, 5), (-400, 80, 26, 4)]
# Tablelands: (outline, height, width of the cliff). Four waters fall off them.
PLATEAUS = [([(-300, -600), (-262, -500), (-222, -470), (-150, -462), (-96, -480), (-70, -600)], 41.0, 7),
            ([(80, -600), (104, -500), (140, -474), (196, -486), (230, -600)], 35.0, 7),
            ([(600, -330), (520, -300), (482, -262), (476, -210), (510, -170), (600, -150)], 34.0, 7),
            ([(-600, -160), (-520, -130), (-476, -100), (-470, -50), (-510, -20), (-600, -10)], 32.0, 7)]
NORTH_RISE = 3.0
BASE = 14.0  # mean ground
SPARSE = 0.16

# Playable basin (walls rise outside it).
BASIN = [(-490, -430), (-380, -490), (-60, -506), (-14, -530), (14, -530), (60, -506), (380, -494), (494, -440),
         (508, -90), (528, -28), (528, 0), (508, 60), (500, 380), (400, 500), (60, 508), (-240, 504), (-420, 470),
         (-498, 360), (-508, 60), (-528, 28), (-528, 0), (-508, -60)]

# River, N -> SE around the west and south of the wall: (x, z, water level)
RIVER = [(-200, -580, 41.5), (-190, -510, 40.8), (-178, -464, 40.0, 16.8), (-168, -432, 16.4), (-150, -396, 15.8), (-128, -326, 15.2), (-140, -264, 14.6), (-152, -205, 14.0), (-146, -140, 13.4), (-142, -70, 12.8), (-146, 8, 12.2),
         (-150, 70, 11.6), (-130, 132, 11.0), (-84, 186, 10.4), (-20, 212, 10.0), (60, 208, 9.6), (120, 214, 9.2), (176, 252, 8.9),
         (214, 310, 8.4), (250, 398, 7.4), (326, 470, 6.6), (420, 580, 5.8)]
STREAMS = [
    # Arroyo del Norte: off the tableland by the gorge, under the north road and into the river
    (2.0, [(160, -580, 36.0), (152, -510, 34.6), (146, -472, 34.0, 18.4), (128, -424, 17.8), (84, -386, 17.2), (30, -352, 16.4), (-50, -336, 15.8), (-128, -326, 15.2)]),
    # Arroyo de la Mina: from the eastern heights all the way round the fort to the river
    (2.2, [(580, -250, 35.0), (520, -244, 33.8), (478, -236, 33.2, 19.0), (420, -210, 18.4), (350, -186, 17.6), (290, -128, 16.8), (258, -66, 15.9), (238, -8, 15.2),
           (236, 46, 14.4), (244, 104, 13.1), (246, 158, 11.8), (218, 200, 10.2), (180, 220, 9.5), (144, 228, 9.05)]),
    # Arroyo Espejo: down the west to the lake
    (2.0, [(-580, -80, 33.0), (-520, -76, 31.8), (-472, -72, 31.2, 16.6), (-430, -46, 16.1), (-384, 20, 15.2), (-376, 96, 14.2), (-392, 156, 13.4), (-404, 190, 13.0)]),
]
# A quiet pond south of the river: (x, z, radius, level, depth, bank)
POOLS = [(36, 296, 21, 9.9, 1.1, 10), (-404, 206, 42, 13.0, 2.0, 12), (424, 34, 9, 17.2, 0.7, 4)]
RIVER_HALF = 4.5
BRIDGE = (-146, 8, 0.0, 24.0, 6.0)  # x, z, yaw, length (along x), width
BRIDGE_ALONG_X = True
# north into the valley, east up to the Cordillera, west down to the Marjal
PASOS = [(0, -516, 17.0, 0, -545, 15.0, 6.5), (506, -14, 20.0, 546, -14, 20.0, 6.5), (-512, 14, 16.0, -545, 14, 16.0, 6.5)]
COSTURAS = {"N": "valle"}

SHRINES = [(13.5, 27.5), (11, -166), (-176, 0), (150, 41), (76, 140), (-184, 60), (166, -56),
           (-292, 78), (292, 18), (12, -300), (22, 240),
           (-116, -426), (-404, -206), (428, -396), (446, 252), (8, 404), (-300, 382), (456, 26), (-432, 252)]

# name: (half width, points)
ROADS = {
    "norte": (2.4, [(0, -100), (0, -130), (-5, -165), (4, -200), (0, -232), (-6, -270), (5, -312), (0, -356), (-4, -410), (3, -466), (0, -516), (0, -550)]),
    "oeste": (2.2, [(-98, 0), (-122, 4), (-134, 8), (-158, 8), (-180, 6), (-206, 4), (-232, 8), (-262, 22), (-300, 26), (-330, 16), (-362, 14), (-408, 4), (-460, 16), (-512, 14), (-540, 14)]),
    "este": (2.2, [(98, 0), (125, -2), (165, -12), (200, -6), (232, -8), (262, 6), (298, 8), (330, -10), (362, -14), (410, -6), (460, -16), (512, -14), (540, -14)]),
    "sur": (2.2, [(0, 98), (2, 122), (-2, 146), (-6, 172)]),
    "ronda_ne": (1.4, [(-4, -162), (52, -160), (112, -172), (148, -140), (156, -108), (156, -64), (165, -12)]),
    "ronda_se": (1.4, [(165, -12), (150, 30), (142, 78), (130, 120), (104, 158), (60, 152), (0, 150)]),
    "ronda_no": (1.3, [(-4, -170), (-50, -180), (-92, -186), (-112, -150), (-118, -90), (-122, -40), (-122, 4)]),
    "ronda_so": (1.3, [(-122, 4), (-124, 50), (-108, 100), (-66, 138), (-2, 146)]),
    "grieta_este": (1.1, [(148, -140), (174, -158), (196, -166)]),
    "grieta_sur": (1.1, [(130, 120), (160, 118), (190, 112)]),
    "fortin": (1.4, [(156, -82), (170, -78), (184, -76)]),
    "granja": (1.3, [(-180, 6), (-188, 34), (-192, 56), (-198, 76)]),
    "observatorio": (1.3, [(-180, 6), (-186, -30), (-196, -70), (-192, -100), (-196, -122)]),
    # the outer ring road and what hangs from it
    "gran_ronda_ne": (1.5, [(4, -300), (74, -290), (150, -276), (214, -256), (252, -226), (276, -170), (296, -110), (306, -50), (300, 6)]),
    "gran_ronda_se": (1.5, [(300, 10), (296, 60), (304, 130), (292, 200), (258, 246), (220, 236), (194, 236), (160, 268), (108, 258), (22, 246)]),
    "gran_ronda_so": (1.5, [(22, 246), (-50, 254), (-104, 276), (-170, 268), (-240, 250), (-290, 210), (-306, 140), (-296, 70), (-296, 28)]),
    "gran_ronda_no": (1.5, [(-296, 24), (-310, -40), (-304, -110), (-292, -180), (-262, -240), (-200, -262), (-150, -284), (-80, -292), (0, -300)]),
    "sur_lejos": (1.4, [(-6, 172), (4, 200), (18, 222), (22, 246)]),
    "bastion": (1.3, [(252, -226), (262, -240), (268, -250)]),
    "atalaya": (1.2, [(-262, -240), (-272, -254), (-276, -262)]),
    "tumulos": (1.2, [(-262, 240), (-274, 254), (-280, 264)]),
    "contrabando": (1.2, [(252, 252), (258, 262), (262, 270)]),
    "ermitano": (1.1, [(-104, 276), (-98, 296), (-90, 312)]),
    "puente_granja": (1.1, [(-198, 76), (-236, 70), (-270, 60), (-292, 52)]),
    "grieta_a_ronda": (1.1, [(196, -166), (230, -176), (270, -178)]),
    # the road of the far country: a day's ride round the city
    "mayor_no": (1.5, [(-2, -436), (-60, -430), (-116, -418), (-160, -408), (-220, -404), (-300, -382), (-370, -330), (-408, -276), (-430, -230), (-446, -160), (-442, -90), (-432, -30), (-440, 12)]),
    "mayor_so": (1.5, [(-440, 12), (-462, 80), (-470, 150), (-466, 214), (-440, 276), (-396, 334), (-380, 384), (-352, 438), (-300, 456), (-246, 446), (-200, 426), (-150, 424), (-104, 430), (-62, 402), (-20, 393)]),
    "mayor_se": (1.5, [(-20, 393), (32, 398), (80, 426), (150, 428), (220, 424), (286, 414), (346, 404), (404, 406), (436, 346), (444, 278), (436, 210), (420, 150), (444, 90), (450, 30), (440, -12)]),
    "mayor_ne": (1.5, [(440, -12), (452, -80), (440, -150), (424, -216), (438, -290), (420, -352), (356, -396), (280, -434), (206, -446), (150, -436), (92, -424), (40, -432), (-2, -436)]),
    "faro": (1.6, [(420, -352), (450, -356), (468, -380), (452, -402), (446, -420)]),
    "villa_ronda": (1.2, [(-292, -180), (-340, -190), (-390, -214), (-430, -230)]),
    "circo_tumulos": (1.2, [(-262, 242), (-262, 280), (-290, 326), (-314, 372)]),
    "arena": (1.6, [(32, 398), (30, 420), (18, 436)]),
    "ermitano_arena": (1.1, [(-98, 296), (-74, 312), (-52, 356), (-20, 393)]),
    "contrabando_barcos": (1.2, [(258, 246), (288, 262), (324, 318), (372, 372), (404, 406)]),
    "mirador_este": (1.1, [(252, -226), (240, -252), (244, -284), (276, -314), (308, -338), (330, -368), (356, -396)]),
    "invernadero": (1.2, [(304, 130), (350, 142), (392, 146), (420, 150)]),
}

# Sight corridors kept clear of trees: (from, to, width_from, width_to)
VISTAS = [((0, -360), (0, 0), 12, 60), ((-350, 14), (0, 0), 12, 60), ((350, -14), (0, 0), 12, 60), ((-292, 52), (0, 0), 20, 40),
          ((-276, -262), (0, 0), 16, 40), ((262, 262), (0, 0), 14, 36), ((-6, 172), (0, 60), 20, 40),
          ((166, -60), (184, -76), 10, 20), ((104, 158), (0, 0), 14, 40), ((-198, 76), (0, 0), 12, 50), ((-196, -122), (0, 0), 14, 50), ((-136, -430), (-178, -464), 20, 30), ((446, -424), (200, -200), 14, 40), ((-466, 214), (-404, 206), 20, 60),
          ((-430, -230), (-292, -180), 24, 24), ((0, -516), (0, -360), 12, 20), ((-512, 14), (-350, 14), 12, 20), ((512, -14), (350, -14), 12, 20)]
MEADOWS = [(-60, -150, 26), (60, -214, 30), (150, -60, 26), (-230, 120, 34), (-160, -240, 28), (230, 20, 30), (60, 200, 26), (-60, 230, 30), (240, 190, 26), (-250, -100, 30), (150, 330, 34), (-160, 330, 32),
           (330, -40, 30), (-330, 0, 34), (150, -350, 30), (-430, -230, 60), (-404, 206, 80), (420, 60, 44), (-20, 436, 56), (-334, 404, 46), (404, 412, 50), (90, -440, 40), (-300, -390, 36), (340, -430, 36),
           (440, -110, 34), (-450, 330, 34), (250, 460, 36), (-420, -70, 34), (330, 300, 30), (210, -400, 26), (-200, 200, 26), (-90, 470, 30)]
WOODS = [(-150, -440, 90, ["pino_a", "pino_b", "arbol_bosque_c"]), (440, -420, 100, ["pino_b", "pino_a"]), (300, -340, 90, ["arbol_dorado", "pino_a"]), (-430, -230, 100, ["arbol_dorado", "arbol_otono"]),
         (-404, 206, 110, ["cerezo", "sauce", "arbol_bosque_a"]), (420, 130, 80, ["cerezo", "arbol_dorado"]), (-334, 404, 90, ["arbol_otono", "arbol_bosque_c"]), (-20, 436, 90, ["arbol_dorado", "arbol_bosque_a"]),
         (404, 412, 90, ["arbol_bosque_c", "sauce"]), (-220, 60, 70, ["arbol_otono", "arbol_bosque_a"]), (-196, -122, 60, ["pino_a", "pino_b"]), (150, 300, 70, ["arbol_otono", "arbol_dorado"]),
         (268, -262, 60, ["pino_a", "arbol_bosque_b"]), (60, 200, 50, ["cerezo", "arbol_bosque_b"]), (-90, 318, 50, ["arbol_dorado", "arbol_bosque_a"]), (292, 44, 60, ["arbol_otono", "arbol_dorado"])]
FIELDS = [("trigo", 330, 62, 34, 40, 0.1, 0.95), ("girasol", 268, 86, 26, 18, -0.2, 1.25), ("lavanda", -470, -254, 34, 30, 0.2, 0.85), ("arbusto_b", -392, -262, 40, 34, 0.35, 2.4), ("arbusto_b", -470, -200, 30, 36, 0.2, 2.4),
          ("arbusto_b", -398, -166, 34, 24, -0.1, 2.4), ("trigo", -228, 100, 24, 22, 0.2, 0.95), ("girasol", -170, 96, 18, 16, 0.0, 1.25), ("lavanda", 384, 186, 26, 20, 0.0, 0.85), ("trigo", -262, 92, 20, 18, 0.0, 0.95)]
PATCHES = [("cristal_c", 444, 278, 40, 40, 0.8, 2.2), ("cristal_a", 444, 278, 42, 50, 0.7, 1.8), ("cristal_b", 444, 278, 42, 34, 0.8, 2.0), ("cristal_gigante", 444, 278, 38, 7, 0.5, 0.9), ("hongo_gigante", -214, -200, 18, 8, 0.6, 1.2),
           ("roca_f", -178, -464, 30, 16, 0.9, 1.9), ("roca_f", 146, -472, 20, 9, 0.7, 1.4), ("roca_f", 478, -236, 20, 9, 0.7, 1.5), ("roca_f", -472, -72, 20, 9, 0.7, 1.5),
           ("cristal_a", 196, -166, 20, 14, 0.6, 1.3), ("cristal_a", -92, -186, 20, 14, 0.6, 1.3)]

# Extra tree-free discs (x, z, r)
CLEARINGS = [(0, 0, 128), (0, -516, 16), (-512, 14, 16), (512, -14, 16), (-292, 52, 36), (292, 44, 32), (74, -300, 24), (268, -262, 28),
             (-276, -268, 18), (-280, 268, 28), (262, 272, 24), (36, 268, 18), (36, 296, 24), (-90, 318, 14), (-292, 78, 7), (292, 18, 7), (12, -300, 7), (22, 240, 7), (112, -172, 21), (184, -76, 31), (-92, -186, 18),
             (196, -166, 18), (190, 112, 18), (104, 158, 28), (-198, 76, 23), (-196, -122, 26), (-6, 172, 28), (150, 34, 14),
             (11, -166, 7), (-176, 0, 7), (76, 140, 7), (-184, 60, 7), (166, -56, 7), (-146, 8, 14),
             (-136, -446, 20), (-430, -230, 32), (446, -424, 18), (206, -446, 24), (424, 48, 24), (420, 152, 27), (444, 278, 14), (404, 412, 30), (-20, 436, 42), (-334, 404, 34),
             (-176, 452, 26), (-452, 40, 14), (-404, -14, 17), (-452, 212, 14), (-300, -392, 14), (330, -346, 14), (-214, -200, 10), (74, -226, 12), (60, 118, 8),
             (-116, -426, 7), (-404, -206, 7), (428, -396, 7), (446, 252, 7), (8, 404, 7), (-300, 382, 7), (456, 26, 7), (-432, 252, 7)]

FRAMING = [(-12, -206, 1.6), (13, -210, 1.5), (-15, -150, 1.4), (16, -146, 1.45), (-206, 16, 1.5), (-204, -8, 1.4),
           (206, 4, 1.5), (208, -20, 1.4), (-24, 150, 1.4), (26, 172, 1.5), (142, -36, 1.4), (84, 172, 1.4),
           (-13, -336, 1.6), (14, -332, 1.5), (-332, 26, 1.5), (-330, 2, 1.4), (332, -2, 1.5), (330, -26, 1.4), (60, 252, 1.4), (-14, 262, 1.5)]

ASH = [(404, 412, 14, 14), (-92, -186, 12, 12), (196, -166, 12, 12), (190, 112, 12, 12)]
COBBLE_DISC = (0, 0, 40)  # and all of the town inside the wall (OUTLINE)
COBBLE_STREETS = [(3.4, [(0, -98), (0, -126)]), (3.2, [(-98, 0), (-126, 4)]), (3.2, [(98, 0), (126, -2)]), (3.2, [(0, 98), (2, 124)])]
PAVED = [(184, -76, 17, 6, 1.6), (104, 158, 9, 5, 1.6)]
# Earth and grass inside the walls: (x, z, radius)
HOLES = [(0, 0, 17.0, Y - 29.0)]  # x, z, radius, floor: the shaft of the well


# ------------------------------------------------------------------ the town plan
GATE = 104.32  # distance of the four gates from the well
# Axis of the wall, clockwise from the north gate. The four long straight sides hold the gates.
OUTLINE = [(-30, -GATE), (30, -GATE), (64, -114), (101, -101), (113, -66), (GATE, -30), (GATE, 30), (115, 60), (100, 97), (64, 108), (30, GATE), (-30, GATE),
           (-58, 110), (-90, 95), (-101, 60), (-GATE, 30), (-GATE, -30), (-111, -58), (-93, -94), (-58, -108)]


def _bend(x, z):
    """Nobody laid these streets with a ruler."""
    return x + 2.4 * math.sin(z / 17.0 + 0.6) * min(1, abs(z) / 30) + 1.0 * math.sin(z / 7.3), z + 2.4 * math.sin(x / 19.0 + 2.0) * min(1, abs(x) / 30) + 1.0 * math.sin(x / 8.1 + 1.0)


def _way(ax, az, bx, bz, step=9.0):
    n = max(1, round(math.hypot(bx - ax, bz - az) / step))
    return [tuple(round(v, 2) for v in _bend(ax + (bx - ax) * i / n, az + (bz - az) * i / n)) for i in range(n + 1)]


def _ring(inset):
    """The wall's outline, that much further in."""
    out = []
    n = len(OUTLINE)
    for i in range(n):
        (px, pz), (x, z), (qx, qz) = OUTLINE[i - 1], OUTLINE[i], OUTLINE[(i + 1) % n]
        a, b = math.hypot(x - px, z - pz), math.hypot(qx - x, qz - z)
        n1, n2 = (-(z - pz) / a, (x - px) / a), (-(qz - z) / b, (qx - x) / b)  # inwards
        k = inset / (1 + n1[0] * n2[0] + n1[1] * n2[1])
        out.append((round(x + (n1[0] + n2[0]) * k, 2), round(z + (n1[1] + n2[1]) * k, 2)))
    return out


RONDA = _ring(15.4)
# name: (half width, points). They bend, meet and cross the avenues; nothing is ever built on them.
STREETS = {
    "avenida_norte": (6.6, [(0, -36), (0, -100)]),
    "calle_oficios": (6.6, [(36, 0), (100, 0)]),
    "calle_vidrieras": (6.6, [(-36, 0), (-100, 0)]),
    "explanada_oeste": (4.0, [(-11, 36), (-13.5, 60), (-13.5, 90)]),
    "explanada_este": (4.0, [(11, 36), (13.5, 60), (13.5, 90)]),
    "puerta_sur": (7.5, [(0, 82), (0, 104)]),
    "plaza_del_pozo": (3.6, [(33 * math.sin(math.radians(a)), -33 * math.cos(math.radians(a))) for a in range(0, 361, 15)]),
    # under the wall, all the way round, in four stretches
    "ronda_norte": (2.9, RONDA[18:] + RONDA[:4]),
    "ronda_este": (2.9, RONDA[3:9]),
    "ronda_sur": (2.9, RONDA[8:14]),
    "ronda_oeste": (2.9, RONDA[13:19]),
    # the quarter of the Order (blue)
    "cuesta_del_sello": (2.7, _way(-29.8, -38, -29.8, -89)),
    "calle_del_clavo": (2.7, _way(-54.5, -6, -54.5, -92)),
    "pasaje_mudo": (2.5, _way(-56, -29.6, -92, -29.6)),
    "calle_de_la_cera": (2.7, _way(-6, -54.5, -96, -54.5)),
    "cortada_del_vidriero": (2.3, _way(-71, -54, -71, -88)),
    "pasaje_de_los_ciegos": (2.3, _way(-30, -71.5, -90, -71.5)),
    # the quarter of the Circle (violet)
    "calle_violeta": (2.7, _way(29.8, -40, 29.8, -89)),
    "calle_del_eclipse": (2.7, _way(54.5, -6, 54.5, -94)),
    "pasaje_del_compas": (2.5, _way(56, -29.6, 90, -29.6)),
    "calle_de_las_lentes": (2.7, _way(6, -54.5, 96, -54.5)),
    "cortada_de_la_tinta": (2.3, _way(73, -54, 73, -92)),
    "pasaje_del_reflejo": (2.3, _way(30, -72, 94, -72)),
    # the quarter of the League (green)
    "calle_del_fuelle": (2.7, _way(-54.5, 6, -54.5, 94)),
    "pasaje_del_yunque": (2.5, _way(-56, 29.6, -90, 29.6)),
    "calle_de_los_engranajes": (2.7, _way(-14, 56, -88, 56)),
    "calle_larga": (2.5, _way(-14, 74, -84, 74)),
    "cortada_del_carbon": (2.3, _way(-31, 58, -31, 92)),
    "pasaje_de_la_rueda": (2.3, _way(-71, 30, -71, 82)),
    # the market quarter (red)
    "calle_del_pan": (2.7, _way(54.5, 6, 54.5, 94)),
    "pasaje_de_la_escama": (2.5, _way(38, 28, 90, 28)),
    "calle_de_los_toneles": (2.7, _way(14, 62, 98, 62)),
    "calle_ancha": (2.5, _way(14, 78, 92, 78)),
    "cortada_del_molinillo": (2.3, _way(32, 62, 32, 92)),
    "pasaje_de_los_gatos": (2.3, _way(76, 28, 76, 88)),
}


def face(x, z, tx, tz):
    """Yaw so that the front (-Z) looks at (tx, tz), like RegionKit.face."""
    return math.atan2(x - tx, z - tz)


SPIRES = [("aguja_b", -80, -62.5), ("aguja_a", 81, -80), ("aguja_b", 85, 44), ("aguja_a", -80, 65), ("aguja_a", 23, 84), ("aguja_a", -22.5, 82)]


def _plan():
    out = []

    def put(model, x, z, yaw):
        out.append([model, round(x, 2), round(z, 2), round(yaw, 4)])

    width = {"edificio_a": 8.3, "edificio_b": 9.2, "edificio_c": 10.3}
    depth = {"edificio_a": 9.8, "edificio_b": 9.9, "edificio_c": 11.0}
    # Avenues: two terraces each, arcades on the kerb.
    rows = {"n": "acab", "w": "cbab", "e": "cabc"}
    CROSS = {"n": 51.2, "w": 51.2, "e": 51.2}  # where a street cuts through the terrace
    for way, pattern in rows.items():
        for side in (-1, 1):
            t = 39.0
            for ch in (pattern if side < 0 else pattern[::-1]):
                m = "edificio_" + ch
                if t < CROSS[way] + 6.6 and t + width[m] > CROSS[way]:
                    t = CROSS[way] + 6.6
                along, off = t + width[m] / 2, side * (7.0 + depth[m] / 2)
                t += width[m]
                if way == "n":
                    put(m, off, -along, face(off, 0, 0, 0))
                elif way == "w":
                    put(m, -along, off, face(0, off, 0, 0))
                else:
                    put(m, along, off, face(0, off, 0, 0))
    for b in (113, 122, 131):  # the tavern's corner of the market
        x, z = 85.0 * math.sin(math.radians(b)), -85.0 * math.cos(math.radians(b))
        put({113: "edificio_a", 122: "edificio_b", 131: "edificio_c"}[b], x, z, face(x, z, 0, 0))
    # Guild halls and spires
    for m, x, z in (("sede_orden", -43, -39), ("sede_circulo", 42, -41), ("sede_liga", -43, 37), ("aguja_c", 0, 72)):
        put(m, x, z, face(x, z, 0, 0))
    for m, x, z in SPIRES:
        put(m, x, z, face(x, z, 0, 0))
    return out


def _patios(count=26):
    """The little squares the houses left between them: (x, z, free radius). A tree, a well or a bench goes in each."""
    spots = []
    for ix in range(-108, 109, 2):
        for iz in range(-104, 105, 2):
            if not _inside(ix, iz) or math.hypot(ix, iz) < 42:
                continue
            free = 9.0
            for m, x, z, yaw in BUILDINGS:
                c, s = math.cos(yaw), math.sin(yaw)
                a, b = (ix - x) * c - (iz - z) * s, (ix - x) * s + (iz - z) * c
                free = min(free, math.hypot(max(abs(a) - FOOT[m][0] / 2, 0), max(abs(b) - FOOT[m][1] / 2, 0)))
            for half, pts in STREETS.values():
                for (ax, az), (bx, bz) in zip(pts, pts[1:]):
                    L2 = (bx - ax) ** 2 + (bz - az) ** 2
                    u = max(0, min(1, ((ix - ax) * (bx - ax) + (iz - az) * (bz - az)) / L2))
                    free = min(free, math.hypot(ix - ax - (bx - ax) * u, iz - az - (bz - az) * u) - half + 0.8)
            for fx, fz, r in FIXED:
                free = min(free, math.hypot(ix - fx, iz - fz) - r)
            for i, (ax, az) in enumerate(OUTLINE):
                bx, bz = OUTLINE[(i + 1) % len(OUTLINE)]
                L2 = (bx - ax) ** 2 + (bz - az) ** 2
                u = max(0, min(1, ((ix - ax) * (bx - ax) + (iz - az) * (bz - az)) / L2))
                free = min(free, math.hypot(ix - ax - (bx - ax) * u, iz - az - (bz - az) * u) - 2.0)
            if free > 2.2:
                spots.append((round(free, 1), ix, iz))
    out = []
    for r, x, z in sorted(spots, reverse=True):
        if len(out) < count and all(math.hypot(x - q[0], z - q[1]) > 11 for q in out):
            out.append([x, z, min(r, 4.0)])
    return out


def _wall():
    """[piece, x, z, yaw]: a tower on every vertex, stretches between them, a gate in the middle of the four straight sides."""
    out = []
    n = len(OUTLINE)
    for i, (ax, az) in enumerate(OUTLINE):
        bx, bz = OUTLINE[(i + 1) % n]
        L = math.hypot(bx - ax, bz - az)
        tx, tz = (bx - ax) / L, (bz - az) / L
        yaw = round(math.atan2(-tz, tx), 4)  # front (-Z) outwards, clockwise
        at = lambda d: (round((ax + bx) / 2 + tx * d, 2), round((az + bz) / 2 + tz * d, 2))
        if abs(L - 60) < 0.01 and (abs(ax) == GATE and ax == bx or abs(az) == GATE and az == bz):
            out.append(["puerta_ciudad", *at(0), yaw])
            for sd in (-1, 1):
                out.append(["muralla", *at(sd * 16.1), yaw])
                out.append(["muralla", *at(sd * 23.5), yaw])
        else:
            k = max(1, math.ceil((L - 4) / 11.6))
            for j in range(k):
                out.append(["muralla", *at((j - (k - 1) / 2) * (L / k)), yaw])
        px, pz = OUTLINE[i - 1]
        m = math.hypot(ax - px, az - pz)
        ox, oz = (tz + (az - pz) / m), -(tx + (ax - px) / m)  # bisector, outwards
        out.append(["muralla_torre", ax, az, round(math.atan2(-ox, -oz), 4)])
    return out


# What stands between the houses and has to stay reachable: (x, z, radius). From src/world/build/poi_ciudad.gd, poi_comercios.gd (vida) and gente.
FIXED = [(-24.5, -71, 2.2), (25, -66, 2.2), (0, 55, 14), (-28, -58, 2.2), (-62, 30, 2.4), (68, 27, 2.4), (58, -52, 2.4), (-52, -57, 2.4),
         (30, -36.4, 3), (40.2, -31.4, 3), (-38.7, 37.8, 3), (-43.5, 30.2, 3), (-35.5, 28.2, 2), (-38.3, -23.1, 2), (-26.7, -35.8, 2), (-24.7, -35.4, 2.2),
         (45, 43, 14), (62.5, 49, 8), (54.5, 38, 4), (47.5, 33, 4), (42, 54, 4), (50, 55, 4), (44.5, 58, 2.5), (4, 92, 3), (0, 60, 9)]
STREET = 3.0  # free ground in front of any door


def _corners(x, z, yaw, w, d, dz=0.0):
    """Footprint, front towards local -Z. dz moves it along the local Z."""
    c, s = math.cos(yaw), math.sin(yaw)
    return [(x + a * c + b * s, z - a * s + b * c) for a, b in ((-w / 2, dz - d / 2), (w / 2, dz - d / 2), (w / 2, dz + d / 2), (-w / 2, dz + d / 2))]


def _cross(P, Q, slack=0.0):
    """Do two convex quads overlap by more than `slack`?"""
    for A in (P, Q):
        for i in range(4):
            ex, ez = A[(i + 1) % 4][0] - A[i][0], A[(i + 1) % 4][1] - A[i][1]
            n = math.hypot(ex, ez)
            nx, nz = -ez / n, ex / n
            p = [q[0] * nx + q[1] * nz for q in P]
            o = [q[0] * nx + q[1] * nz for q in Q]
            if min(max(p), max(o)) - max(min(p), min(o)) <= slack:
                return False
    return True


def _infill(plan):
    """The town between the avenues: terraces along lanes and squares, house against house, until there is no room left.

    Each lane is a line with houses on both kerbs. A house stays if its walls clash with nothing, its doorstep and everybody
    else's stay free, and (checked at the end, over the whole town) you can walk to it from the square."""
    size = {"edificio_a": (8.05, 9.4), "edificio_b": (9.05, 9.4), "edificio_c": (10.05, 9.6), "edificio_d": (6.55, 9.2), "edificio_e": (8.55, 9.2)}
    solid = [_corners(x, z, y, *(size.get(m) or SIZES[m])) for m, x, z, y in plan]
    doors = [_corners(x, z, y, (size.get(m) or SIZES[m])[0] - 1.0, STREET + 1.0, -(size.get(m) or SIZES[m])[1] / 2 - STREET / 2) for m, x, z, y in plan]
    out = []

    def fits(m, x, z, yaw):
        w, d = size[m]
        A = _corners(x, z, yaw, w, d)
        F = _corners(x, z, yaw, w - 1.0, STREET, -d / 2 - STREET / 2)
        if not all(_inside(cx, cz) for cx, cz in A):
            return False
        for (ax, az), (bx, bz) in zip(OUTLINE, OUTLINE[1:] + OUTLINE[:1]):
            L2 = (bx - ax) ** 2 + (bz - az) ** 2
            for cx, cz in A:
                u = max(0, min(1, ((cx - ax) * (bx - ax) + (cz - az) * (bz - az)) / L2))
                if math.hypot(cx - ax - (bx - ax) * u, cz - az - (bz - az) * u) < 2.2:
                    return False
            if math.hypot(x - ax, z - az) < 8.8:  # towers
                return False
        if any(_cross(A, P, 0.35) for P, _h in lanes):
            return False
        if any(math.hypot(cx, cz) < 36.0 for cx, cz in A + [(x, z)]):
            return False
        for fx, fz, r in FIXED:
            c, s = math.cos(yaw), math.sin(yaw)
            lx, lz = (fx - x) * c - (fz - z) * s, (fx - x) * s + (fz - z) * c
            if math.hypot(max(abs(lx) - w / 2, 0), max(abs(lz) - d / 2, 0)) < r:
                return False
        if any(_cross(A, P, 0.3) for P in solid) or any(_cross(A, P, 0.25) for P in doors) or any(_cross(F, P, 0.25) for P in solid):
            return False
        solid.append(A)
        doors.append(F)
        out.append([m, round(x, 2), round(z, 2), round(yaw, 4)])
        return True

    lanes = []
    for half, pts in STREETS.values():
        for (ax, az), (bx, bz) in zip(pts, pts[1:]):
            L = math.hypot(bx - ax, bz - az)
            lanes.append((_corners((ax + bx) / 2, (az + bz) / 2, math.atan2(-(bz - az), bx - ax), L + half, half * 2), half))
    order = "badcebadeacbd"
    n = 0

    def line(ax, az, bx, bz, half, side):
        """Houses along one kerb, wall to wall, facing the street."""
        nonlocal n
        L = math.hypot(bx - ax, bz - az)
        tx, tz = (bx - ax) / L, (bz - az) / L
        nx, nz = -tz * side, tx * side
        t = -4.0
        while t < L + 4.0:
            for k in range(5):
                m = "edificio_" + order[(n + k) % len(order)]
                w, d = size[m]
                x, z = ax + tx * (t + w / 2) + nx * (half + d / 2), az + tz * (t + w / 2) + nz * (half + d / 2)
                if fits(m, x, z, face(x, z, x - nx, z - nz)):
                    t += w
                    n += 1
                    break
            else:
                t += 0.4

    names = ["plaza_del_pozo"] + sorted((k for k in STREETS if k not in ("plaza_del_pozo", "puerta_sur") and k not in ("avenida_norte", "calle_oficios", "calle_vidrieras")), key=lambda k: -STREETS[k][0])
    for name in names:
        half, pts = STREETS[name]
        for side in (-1, 1):
            for (ax, az), (bx, bz) in zip(pts, pts[1:]):
                line(ax, az, bx, bz, half + 0.15, side)
    for m0, x, z, yaw in list(out) + [h for h in plan if h[0].startswith("edificio")]:  # and every terrace grows sideways while it can
        for sd in (-1, 1):
            for k in range(5):
                m = "edificio_" + order[(n + k) % len(order)]
                w = (size[m0][0] + size[m][0]) / 2 + 0.05
                if fits(m, x + math.cos(yaw) * w * sd, z - math.sin(yaw) * w * sd, yaw):
                    n += 1
                    break
    return out


def _inside(x, z):
    """Within the walls (the outline is not convex everywhere)."""
    odd = False
    for (ax, az), (bx, bz) in zip(OUTLINE, OUTLINE[1:] + OUTLINE[:1]):
        if (az > z) != (bz > z) and x < (bx - ax) * (z - az) / (bz - az) + ax:
            odd = not odd
    return odd


def _reach(plan, more):
    """Drop the new houses nobody can walk to (0.5 m grid, half a metre of shoulder)."""
    G, S = 0.5, 250
    N = 2 * S
    while True:
        wall = bytearray(N * N)
        for m, x, z, yaw in plan + more:
            w, d = FOOT[m]
            c, s = math.cos(yaw), math.sin(yaw)
            r = math.hypot(w, d) / 2 + 1
            for iz in range(max(0, int((z - r) / G) + S), min(N, int((z + r) / G) + S)):
                for ix in range(max(0, int((x - r) / G) + S), min(N, int((x + r) / G) + S)):
                    dx, dz = (ix - S) * G - x, (iz - S) * G - z
                    if abs(dx * c - dz * s) < w / 2 + .45 and abs(dx * s + dz * c) < d / 2 + .45:
                        wall[iz * N + ix] = 1
        seen = bytearray(N * N)
        start = (S + int(28 / G)) * N + S
        todo = [start]
        seen[start] = 1
        while todo:
            q = todo.pop()
            ix, iz = q % N, q // N
            for jx, jz in ((ix + 1, iz), (ix - 1, iz), (ix, iz + 1), (ix, iz - 1)):
                if 0 <= jx < N and 0 <= jz < N and _inside((jx - S) * G, (jz - S) * G):
                    j = jz * N + jx
                    if not seen[j] and not wall[j]:
                        seen[j] = 1
                        todo.append(j)
        bad = [h for h in more if not seen[(int(round((h[2] - math.cos(h[3]) * (FOOT[h[0]][1] / 2 + 1.4)) / G)) + S) * N
                                           + int(round((h[1] - math.sin(h[3]) * (FOOT[h[0]][1] / 2 + 1.4)) / G)) + S]]
        if not bad:
            return more
        more = [h for h in more if h not in bad]


SIZES = {"edificio_a": (8.2, 9.8), "edificio_b": (9.1, 9.9), "edificio_c": (10.2, 11.0), "edificio_d": (6.6, 9.4), "edificio_e": (8.6, 9.4), "sede_orden": (13.6, 18.4), "sede_circulo": (16, 16),
         "sede_liga": (13, 11), "aguja_a": (9, 9), "aguja_b": (11, 11), "aguja_c": (17, 17), "puerta_ciudad": (20, 7), "muralla": (12.2, 3.4),
         "machon": (3, 3.4), "muralla_torre": (8, 8)}
FOOT = dict(SIZES, edificio_a=(8.05, 9.0), edificio_b=(9.05, 9.0), edificio_c=(10.05, 9.0), edificio_d=(6.55, 9.0), edificio_e=(8.55, 9.0))
BUILDINGS = _plan()
BUILDINGS += _reach(BUILDINGS, _infill(BUILDINGS))
PATIOS = _patios()
GARDENS = [(x, z, r * 0.7) for x, z, r in PATIOS]  # earth and grass inside the walls
WALL = _wall()
