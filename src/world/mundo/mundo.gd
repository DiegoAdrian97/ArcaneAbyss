class_name Mundo
extends Node3D
## El mundo abierto: sectores de 256 m que se arman alrededor del jugador (en otro hilo, sin pantalla de carga) y se sueltan
## al alejarse. Las zonas hechas a mano (valle, ciudad, marjal, cordillera) van en su lugar, dentro de los mismos sectores;
## lo que todavía no está armado se ve en la malla lejana.

const DATOS := "res://assets/mundo/mundo.res"
const INFO := "res://data/mundo.json"
const S := 256.0
const LADOS := 32
## Metros más allá de lo que se ve en detalle: se arma antes y se suelta después.
const MARGEN := 40.0
const SOLTAR := 170.0
const BORDE := 150.0 ## metros desde el fin del mapa donde está la pared
## Lugares puestos a mano, además de los que reparte mundo.py (no tocan el relieve: van sobre suelo ya parejo).
## Primer sector poblado del Pantano: la aldea de los barqueros, x -2048…-1792, z 256…512. `e` = enemigos de la guarida.
const FIJOS: Array[Dictionary] = [
	{"t": "aldea_barqueros", "x": -1944, "z": 385, "b": "pantano_almas", "r": 27, "y": 12.3},
	{"t": "muelle_barqueros", "x": -1944, "z": 430, "b": "pantano_almas", "r": 17, "y": 10.6},
	{"t": "jaulas_presas", "x": -2022, "z": 356, "b": "pantano_almas", "r": 13, "y": 13.6},
	{"t": "campanario_ahogado", "x": -1850, "z": 295, "b": "pantano_almas", "r": 13, "y": 11.9},
	{"t": "claro_polillas", "x": -1832, "z": 372, "b": "pantano_almas", "r": 12, "y": 11.0},
	{"t": "orilla_garzas", "x": -1852, "z": 448, "b": "pantano_almas", "r": 12, "y": 10.7},
	{"t": "charco_sanguijuelas", "x": -2022, "z": 436, "b": "pantano_almas", "r": 12, "y": 10.7},
	{"t": "veta", "x": -1893, "z": 292, "b": "pantano_almas", "r": 7, "y": 12.6},
	{"t": "menhires", "x": -1896, "z": 334, "b": "pantano_almas", "r": 9, "y": 12.3},
	{"t": "cofre", "x": -1868, "z": 408, "b": "pantano_almas", "r": 5, "y": 10.9},
	{"t": "tumbas", "x": -1815, "z": 325, "b": "pantano_almas", "r": 10, "y": 11.3},
	{"t": "hongal", "x": -1822, "z": 494, "b": "pantano_almas", "r": 11, "y": 10.9},
	# El Turbal Hondo, sector (-8, 7), al sur de los barqueros.
	{"t": "aldea_turberos", "x": -1884, "z": 1836, "b": "pantano_almas", "r": 24, "y": 11.0},
	{"t": "cortaderos_turba", "x": -1990, "z": 1878, "b": "pantano_almas", "r": 16, "y": 10.5},
	{"t": "relicario_turba", "x": -1955, "z": 2024, "b": "pantano_almas", "r": 14, "y": 10.6},
	{"t": "nido_cirios", "x": -1840, "z": 1948, "b": "pantano_almas", "r": 12, "y": 10.2},
	{"t": "pozo_vejigas", "x": -2020, "z": 1958, "b": "pantano_almas", "r": 12, "y": 10.6},
	{"t": "zanja_anguilas", "x": -1915, "z": 1930, "b": "pantano_almas", "r": 12, "y": 10.6},
	{"t": "juncal_tejedores", "x": -1885, "z": 1988, "b": "pantano_almas", "r": 12, "y": 10.4},
	# La Vidriera del Espejismo, sector (7, 7), en el Desierto de Cristal.
	{"t": "aldea_vidrieros", "x": 1905, "z": 1930, "b": "desierto_cristal", "r": 24, "y": 28.0},
	{"t": "horno_sol", "x": 1985, "z": 1812, "b": "desierto_cristal", "r": 18, "y": 29.0},
	{"t": "osario_cantor", "x": 2010, "z": 2012, "b": "desierto_cristal", "r": 16, "y": 31.0},
	{"t": "aguja_cantora", "x": 1832, "z": 1810, "b": "desierto_cristal", "r": 16, "y": 29.0},
	{"t": "taller_hundido", "x": 1955, "z": 2008, "b": "desierto_cristal", "r": 13, "y": 30.0},
	{"t": "caravana_enterrada", "x": 1830, "z": 1905, "b": "desierto_cristal", "r": 15, "y": 28.0},
	# La Costra Negra, sector (26, 7), en las Tierras Calcinadas.
	{"t": "aldea_fundidores", "x": 2600, "z": -1372, "b": "calcinadas", "r": 26, "y": 33.0},
	{"t": "patio_moldes", "x": 2679, "z": -1465, "b": "calcinadas", "r": 16, "y": 36.5},
	{"t": "yunque_mayor", "x": 2676, "z": -1318, "b": "calcinadas", "r": 18, "y": 31.3},
	{"t": "colada_vieja", "x": 2696, "z": -1395, "b": "calcinadas", "r": 16, "y": 34.0},
	{"t": "fuelles_muertos", "x": 2626, "z": -1436, "b": "calcinadas", "r": 14, "y": 34.5},
	{"t": "cenizal_hondo", "x": 2736, "z": -1440, "b": "calcinadas", "r": 17, "y": 35.6},
	{"t": "escorial", "x": 2776, "z": -1398, "b": "calcinadas", "r": 15, "y": 36.6},
	{"t": "chimeneas_hollin", "x": 2636, "z": -1336, "b": "calcinadas", "r": 12, "y": 32.2},
	{"t": "boca_durmiente", "x": 2784, "z": -1452, "b": "calcinadas", "r": 16, "y": 37.0},
	# La Posta del Eco, sector (4, 5).
	{"t": "posta_eco", "x": -3000, "z": -1870, "b": "valle", "r": 20, "y": 24.3},
	{"t": "carro_eco", "x": -2880, "z": -1870, "b": "valle", "r": 18, "y": 18.6},
	{"t": "torre_eco", "x": -2940, "z": -1970, "b": "valle", "r": 18, "y": 27.0},
	{"t": "archivo_eco", "x": -3032, "z": -2010, "b": "valle", "r": 17, "y": 29.2},
	{"t": "prensa_eco", "x": -3032, "z": -1945, "b": "valle", "r": 17, "y": 26.9},
	{"t": "apiario_eco", "x": -2856, "z": -1945, "b": "valle", "r": 17, "y": 21.8},
	{"t": "corral_eco", "x": -3032, "z": -1819, "b": "valle", "r": 17, "y": 29.1},
	{"t": "duelo_eco", "x": -2944, "z": -1819, "b": "valle", "r": 17, "y": 22.7},
	{"t": "relevo_eco", "x": -2856, "z": -1819, "b": "valle", "r": 17, "y": 17.2},
	{"t": "tribunal_eco", "x": -2856, "z": -2010, "b": "valle", "r": 17, "y": 27.8},
	# Villa Callada, sector (17, 6), en las Cumbres Eternas.
	{"t": "aldea_callados", "x": 334, "z": -1606, "b": "cumbres_eternas", "r": 26, "y": 120.9},
	{"t": "villa_enterrada", "x": 344, "z": -1666, "b": "cumbres_eternas", "r": 18, "y": 122.6},
	{"t": "campanario_callado", "x": 436, "z": -1570, "b": "cumbres_eternas", "r": 14, "y": 123.3},
	{"t": "lengua_alud", "x": 348, "z": -1722, "b": "cumbres_eternas", "r": 17, "y": 125.3},
	{"t": "corral_lana", "x": 440, "z": -1634, "b": "cumbres_eternas", "r": 15, "y": 125.4},
	{"t": "plaza_munecos", "x": 288, "z": -1650, "b": "cumbres_eternas", "r": 13, "y": 123.3},
	{"t": "la_cordada", "x": 495, "z": -1701, "b": "cumbres_eternas", "r": 14, "y": 139.6},
	{"t": "dientes_hielo", "x": 408, "z": -1716, "b": "cumbres_eternas", "r": 14, "y": 127.4},
	{"t": "aliento_alud", "x": 300, "z": -1764, "b": "cumbres_eternas", "r": 14, "y": 135.2},
	# El Astillero Inverso (28, 29)
	{"t": "ai_grada", "x": 3115, "z": 4139, "b": "dimension_vacio", "r": 17, "y": 26},
	{"t": "ai_anclaje", "x": 3200, "z": 4139, "b": "dimension_vacio", "r": 17, "y": 25.1},
	{"t": "ai_puente", "x": 3285, "z": 4139, "b": "dimension_vacio", "r": 17, "y": 20},
	{"t": "ai_rosa", "x": 3115, "z": 4224, "b": "dimension_vacio", "r": 17, "y": 24.4},
	{"t": "ai_astillero", "x": 3200, "z": 4224, "b": "dimension_vacio", "r": 22, "y": 21.6},
	{"t": "ai_campana", "x": 3285, "z": 4224, "b": "dimension_vacio", "r": 17, "y": 19.6},
	{"t": "ai_velamen", "x": 3115, "z": 4309, "b": "dimension_vacio", "r": 17, "y": 30.4},
	{"t": "ai_osario", "x": 3200, "z": 4309, "b": "dimension_vacio", "r": 17, "y": 21.6},
	{"t": "ai_aduana", "x": 3285, "z": 4309, "b": "dimension_vacio", "r": 17, "y": 19.6},
	# Las Salinas del Llanto (1, 27)
	{"t": "sl_eras", "x": -3797, "z": 3627, "b": "sumergido", "r": 17, "y": 7.7},
	{"t": "sl_noria", "x": -3712, "z": 3627, "b": "sumergido", "r": 17, "y": 5.9},
	{"t": "sl_altar", "x": -3627, "z": 3627, "b": "sumergido", "r": 17, "y": 4.3},
	{"t": "sl_loza", "x": -3797, "z": 3712, "b": "sumergido", "r": 17, "y": 7.1},
	{"t": "sl_salinas", "x": -3712, "z": 3712, "b": "sumergido", "r": 22, "y": 4.4},
	{"t": "sl_dedal", "x": -3627, "z": 3712, "b": "sumergido", "r": 17, "y": 3.1},
	{"t": "sl_escuela", "x": -3797, "z": 3797, "b": "sumergido", "r": 17, "y": 7.2},
	{"t": "sl_coro", "x": -3712, "z": 3797, "b": "sumergido", "r": 17, "y": 4.2},
	{"t": "sl_cuentas", "x": -3627, "z": 3797, "b": "sumergido", "r": 17, "y": 3.1},
	# El Teatro de las Sombras (15, 19)
	{"t": "ts_luces", "x": -211, "z": 1604, "b": "ciudad", "r": 17, "y": 12.4},
	{"t": "ts_poleas", "x": -156, "z": 1581, "b": "ciudad", "r": 17, "y": 10.8},
	{"t": "ts_escena", "x": -63, "z": 1588, "b": "ciudad", "r": 17, "y": 7.7},
	{"t": "ts_ropa", "x": -207, "z": 1673, "b": "ciudad", "r": 17, "y": 12.3},
	{"t": "ts_teatro", "x": -121, "z": 1663, "b": "ciudad", "r": 22, "y": 11.9},
	{"t": "ts_foso", "x": -45, "z": 1643, "b": "ciudad", "r": 17, "y": 8.9},
	{"t": "ts_platea", "x": -194, "z": 1747, "b": "ciudad", "r": 17, "y": 11.6},
	{"t": "ts_ensayo", "x": -104, "z": 1743, "b": "ciudad", "r": 17, "y": 11.2},
	{"t": "ts_humo", "x": -44, "z": 1720, "b": "ciudad", "r": 17, "y": 11.1},
	# La Huerta del Trueno (15, 28)
	{"t": "ht_surco", "x": -128, "z": 3888, "b": "archipielago", "r": 17, "y": 21},
	{"t": "ht_cobre", "x": -88, "z": 3908, "b": "archipielago", "r": 17, "y": 21},
	{"t": "ht_silo", "x": -28, "z": 3908, "b": "archipielago", "r": 17, "y": 21},
	{"t": "ht_flor", "x": -188, "z": 3968, "b": "archipielago", "r": 17, "y": 18},
	{"t": "ht_huerta", "x": -88, "z": 3968, "b": "archipielago", "r": 22, "y": 19},
	{"t": "ht_tetera", "x": -28, "z": 3988, "b": "archipielago", "r": 17, "y": 22},
	{"t": "ht_parra", "x": -148, "z": 4048, "b": "archipielago", "r": 17, "y": 18},
	{"t": "ht_riego", "x": -108, "z": 4028, "b": "archipielago", "r": 17, "y": 22},
	{"t": "ht_hilo", "x": -48, "z": 4068, "b": "archipielago", "r": 17, "y": 25},
	# El Batán de la Niebla (12, 14)
	{"t": "bn_esquila", "x": -984, "z": 303, "b": "marjal", "r": 17, "y": 9},
	{"t": "bn_mazos", "x": -896, "z": 303, "b": "marjal", "r": 17, "y": 9.8},
	{"t": "bn_manta", "x": -810, "z": 303, "b": "marjal", "r": 17, "y": 10.7},
	{"t": "bn_lavadero", "x": -984, "z": 384, "b": "marjal", "r": 17, "y": 8.3},
	{"t": "bn_aldea", "x": -896, "z": 384, "b": "marjal", "r": 22, "y": 9.2},
	{"t": "bn_aguja", "x": -810, "z": 384, "b": "marjal", "r": 17, "y": 9.55},
	{"t": "bn_secado", "x": -984, "z": 470, "b": "marjal", "r": 17, "y": 8.5},
	{"t": "bn_nombre", "x": -896, "z": 470, "b": "marjal", "r": 17, "y": 9.2},
	{"t": "bn_trama", "x": -810, "z": 470, "b": "marjal", "r": 17, "y": 8.72},
	# El Pozo de los Minutos (30, 17)
	{"t": "pm_boca", "x": 3628, "z": 1068, "b": "desierto_cristal", "r": 17, "y": 21.4},
	{"t": "pm_balanza", "x": 3712, "z": 1068, "b": "desierto_cristal", "r": 17, "y": 21.7},
	{"t": "pm_reloj", "x": 3796, "z": 1068, "b": "desierto_cristal", "r": 17, "y": 30.3},
	{"t": "pm_jarros", "x": 3628, "z": 1152, "b": "desierto_cristal", "r": 17, "y": 27.8},
	{"t": "pm_pozo", "x": 3712, "z": 1152, "b": "desierto_cristal", "r": 22, "y": 23},
	{"t": "pm_toldos", "x": 3796, "z": 1152, "b": "desierto_cristal", "r": 17, "y": 29.1},
	{"t": "pm_lagar", "x": 3628, "z": 1236, "b": "desierto_cristal", "r": 17, "y": 24.1},
	{"t": "pm_camino", "x": 3712, "z": 1236, "b": "desierto_cristal", "r": 17, "y": 25.6},
	{"t": "pm_ceca", "x": 3796, "z": 1236, "b": "desierto_cristal", "r": 17, "y": 35},
	# El Mirador de las Lentes, sectores (21, 14) a (22, 15), en la Cordillera de Cristal.
	{"t": "ml_aldea", "x": 1356, "z": 280, "b": "cordillera", "r": 24, "y": 50.1},
	{"t": "ml_taller", "x": 1456, "z": 342, "b": "cordillera", "r": 17, "y": 56.9},
	{"t": "ml_cantera", "x": 1314, "z": 410, "b": "cordillera", "r": 17, "y": 43.5},
	{"t": "ml_lago", "x": 1414, "z": 590, "b": "cordillera", "r": 17, "y": 55.6},
	{"t": "ml_lente", "x": 1584, "z": 400, "b": "cordillera", "r": 20, "y": 81.8},
	{"t": "ml_galeria", "x": 1744, "z": 394, "b": "cordillera", "r": 17, "y": 64.3},
	{"t": "ml_pulidero", "x": 1708, "z": 662, "b": "cordillera", "r": 17, "y": 60.1},
	{"t": "ml_nido", "x": 1566, "z": 557, "b": "cordillera", "r": 17, "y": 88.4},
	{"t": "ml_camposanto", "x": 1446, "z": 472, "b": "cordillera", "r": 15, "y": 59.5},
	# El Castillo sin Blasón, bloque (9-10, 8-9), en el Valle de Ceniza.
	{"t": "bl_castillo", "x": -1648, "z": -920, "b": "valle", "r": 46, "y": 36.2},
	{"t": "bl_liza", "x": -1512, "z": -996, "b": "valle", "r": 17, "y": 29.6},
	{"t": "bl_canteria", "x": -1500, "z": -1160, "b": "valle", "r": 16, "y": 32.5},
	{"t": "bl_tumba", "x": -1408, "z": -1072, "b": "valle", "r": 15, "y": 32.4},
	{"t": "bl_tinas", "x": -1488, "z": -884, "b": "valle", "r": 16, "y": 30.2},
	{"t": "bl_yelmos", "x": -1364, "z": -860, "b": "valle", "r": 16, "y": 32.5},
	{"t": "bl_halconera", "x": -1456, "z": -792, "b": "valle", "r": 16, "y": 31.4},
	{"t": "bl_estanque", "x": -1568, "z": -816, "b": "valle", "r": 16, "y": 29.6},
	{"t": "bl_encina", "x": -1632, "z": -1136, "b": "valle", "r": 16, "y": 25.7},
	# El Contrafuerte, sectores (7, 1) a (8, 2), en las Cumbres Eternas.
	{"t": "cf_fuerte", "x": -2092, "z": -2986, "b": "cumbres_eternas", "r": 44, "y": 84.5},
	{"t": "cf_boca", "x": -1856, "z": -3004, "b": "cumbres_eternas", "r": 17, "y": 83.3},
	{"t": "cf_cantera", "x": -1884, "z": -2860, "b": "cumbres_eternas", "r": 17, "y": 85.8},
	{"t": "cf_potrero", "x": -2112, "z": -2836, "b": "cumbres_eternas", "r": 16, "y": 94.1},
	{"t": "cf_garita", "x": -2192, "z": -2752, "b": "cumbres_eternas", "r": 16, "y": 100.0},
	{"t": "cf_polvorin", "x": -2000, "z": -2708, "b": "cumbres_eternas", "r": 16, "y": 86.0},
	{"t": "cf_cuna", "x": -1872, "z": -2702, "b": "cumbres_eternas", "r": 16, "y": 93.1},
	{"t": "cf_caido", "x": -2096, "z": -2650, "b": "cumbres_eternas", "r": 18, "y": 88.1},
	{"t": "cf_botas", "x": -2252, "z": -2634, "b": "cumbres_eternas", "r": 15, "y": 95.8},
	# El Palacio de la Última Pieza, bloque (9-10, 28-29), en el Reino Sumergido.
	{"t": "pu_palacio", "x": -1648, "z": 4044, "b": "sumergido", "r": 46, "y": 2.4},
	{"t": "pu_campamento", "x": -1664, "z": 3900, "b": "sumergido", "r": 20, "y": 3.3},
	{"t": "pu_embarcadero", "x": -1519, "z": 3985, "b": "sumergido", "r": 16, "y": 2.4},
	{"t": "pu_guardarropa", "x": -1404, "z": 3930, "b": "sumergido", "r": 16, "y": 2.75},
	{"t": "pu_barca", "x": -1316, "z": 4008, "b": "sumergido", "r": 16, "y": 2.94},
	{"t": "pu_glorieta", "x": -1444, "z": 4114, "b": "sumergido", "r": 16, "y": 2.95},
	{"t": "pu_colina", "x": -1484, "z": 4250, "b": "sumergido", "r": 16, "y": 3.06},
	{"t": "pu_jardin", "x": -1600, "z": 4216, "b": "sumergido", "r": 16, "y": 3.12},
	{"t": "pu_cocinas", "x": -1724, "z": 4160, "b": "sumergido", "r": 15, "y": 2.95},
	# Mañana Mejora, sectores (19, 2) a (20, 3), en las Cumbres Eternas.
	{"t": "mm_oficina", "x": 920, "z": -2358, "b": "cumbres_eternas", "r": 30, "y": 148.9},
	{"t": "mm_calle", "x": 978, "z": -2444, "b": "cumbres_eternas", "r": 22, "y": 141.2},
	{"t": "mm_terraza", "x": 810, "z": -2342, "b": "cumbres_eternas", "r": 22, "y": 140.8},
	{"t": "mm_fiesta", "x": 810, "z": -2456, "b": "cumbres_eternas", "r": 22, "y": 148.1},
	{"t": "mm_parada", "x": 828, "z": -2588, "b": "cumbres_eternas", "r": 22, "y": 138.5},
	{"t": "mm_globo", "x": 876, "z": -2690, "b": "cumbres_eternas", "r": 22, "y": 153.1},
	{"t": "mm_busqueda", "x": 996, "z": -2720, "b": "cumbres_eternas", "r": 22, "y": 136.5},
	{"t": "mm_ojo", "x": 1150, "z": -2620, "b": "cumbres_eternas", "r": 26, "y": 128.8},
	{"t": "mm_pararrayos", "x": 1200, "z": -2462, "b": "cumbres_eternas", "r": 22, "y": 152.5},
	{"t": "mm_molinos", "x": 1104, "z": -2492, "b": "cumbres_eternas", "r": 22, "y": 136.8},
	# Fuego Viejo, sectores (28, 11) a (29, 12), en las Tierras Calcinadas.
	{"t": "fv_cuartel", "x": 3248, "z": -288, "b": "calcinadas", "r": 30, "y": 35.7},
	{"t": "fv_villa", "x": 3224, "z": -162, "b": "calcinadas", "r": 28, "y": 36.7},
	{"t": "fv_plaza", "x": 3136, "z": -96, "b": "calcinadas", "r": 24, "y": 48.6},
	{"t": "fv_secadero", "x": 3228, "z": -444, "b": "calcinadas", "r": 30, "y": 36.1},
	{"t": "fv_baldes", "x": 3428, "z": -308, "b": "calcinadas", "r": 28, "y": 47.9},
	{"t": "fv_archivo", "x": 3408, "z": -472, "b": "calcinadas", "r": 30, "y": 48.8},
	{"t": "fv_torre", "x": 3552, "z": -444, "b": "calcinadas", "r": 28, "y": 61.1},
	{"t": "fv_tala", "x": 3528, "z": -224, "b": "calcinadas", "r": 26, "y": 60.6},
	{"t": "fv_casa", "x": 3416, "z": -152, "b": "calcinadas", "r": 28, "y": 49.1},
	{"t": "fv_polvorin", "x": 3516, "z": -72, "b": "calcinadas", "r": 26, "y": 60.1},
	# La Kermés de la Última Rifa, sectores (1, 16) a (2, 17), en el Pantano de las Almas.
	{"t": "kr_boleteria", "x": -3366, "z": 818, "b": "pantano_almas", "r": 24, "y": 18.1},
	{"t": "kr_carromatos", "x": -3552, "z": 840, "b": "pantano_almas", "r": 30, "y": 18.4},
	{"t": "kr_calesita", "x": -3666, "z": 992, "b": "pantano_almas", "r": 30, "y": 15.2},
	{"t": "kr_tiro", "x": -3708, "z": 806, "b": "pantano_almas", "r": 24, "y": 14.0},
	{"t": "kr_vuelta", "x": -3440, "z": 936, "b": "pantano_almas", "r": 30, "y": 21.8},
	{"t": "kr_carpa", "x": -3440, "z": 1236, "b": "pantano_almas", "r": 30, "y": 10.8},
	{"t": "kr_autitos", "x": -3534, "z": 1180, "b": "pantano_almas", "r": 28, "y": 11.4},
	{"t": "kr_tunel", "x": -3624, "z": 1090, "b": "pantano_almas", "r": 28, "y": 14.9},
	{"t": "kr_sapo", "x": -3732, "z": 1110, "b": "pantano_almas", "r": 24, "y": 13.3},
	{"t": "kr_deposito", "x": -3410, "z": 1104, "b": "pantano_almas", "r": 22, "y": 13.8},
	# El Vivero de Huecos, sectores (28, 23) a (29, 24), en la Dimensión del Vacío.
	{"t": "vh_vivero", "x": 3258, "z": 2914, "b": "dimension_vacio", "r": 30, "y": 37.1},
	{"t": "vh_almacigos", "x": 3372, "z": 2950, "b": "dimension_vacio", "r": 24, "y": 37.4},
	{"t": "vh_invernadero", "x": 3276, "z": 2758, "b": "dimension_vacio", "r": 30, "y": 45.9},
	{"t": "vh_cerraduras", "x": 3168, "z": 2966, "b": "dimension_vacio", "r": 24, "y": 38.4},
	{"t": "vh_ojalera", "x": 3100, "z": 2750, "b": "dimension_vacio", "r": 28, "y": 47.1},
	{"t": "vh_hoyo", "x": 3390, "z": 2692, "b": "dimension_vacio", "r": 30, "y": 32.6},
	{"t": "vh_brocales", "x": 3534, "z": 2722, "b": "dimension_vacio", "r": 24, "y": 47.6},
	{"t": "vh_tapones", "x": 3474, "z": 2962, "b": "dimension_vacio", "r": 20, "y": 36.6},
	{"t": "vh_compostera", "x": 3104, "z": 2884, "b": "dimension_vacio", "r": 24, "y": 46.8},
	{"t": "vh_canas", "x": 3236, "z": 2644, "b": "dimension_vacio", "r": 22, "y": 45.6},
	# La Andariega, sectores (24, 17) a (25, 18), en el Desierto de Cristal.
	{"t": "an_ciudad", "x": 2156, "z": 1456, "b": "desierto_cristal", "r": 62, "y": 25.7},
	{"t": "an_primera", "x": 2104, "z": 1360, "b": "desierto_cristal", "r": 22, "y": 23.9},
	{"t": "an_rastro", "x": 2330, "z": 1436, "b": "desierto_cristal", "r": 24, "y": 23.6},
	{"t": "an_cementerio", "x": 2438, "z": 1504, "b": "desierto_cristal", "r": 22, "y": 23.6},
	{"t": "an_quedada", "x": 2534, "z": 1402, "b": "desierto_cristal", "r": 20, "y": 21.0},
	{"t": "an_mar", "x": 2502, "z": 1310, "b": "desierto_cristal", "r": 24, "y": 21.3},
	{"t": "an_trastos", "x": 2330, "z": 1100, "b": "desierto_cristal", "r": 24, "y": 21.7},
	{"t": "an_corte", "x": 2360, "z": 1308, "b": "desierto_cristal", "r": 24, "y": 22.9},
	{"t": "an_horno", "x": 2276, "z": 1254, "b": "desierto_cristal", "r": 22, "y": 23.1},
	{"t": "an_cordel", "x": 2076, "z": 1254, "b": "desierto_cristal", "r": 20, "y": 23.9},
	# El Hielo Prometido, sectores (19, 16) a (20, 17), en la Cordillera de Cristal.
	{"t": "hp_pueblo", "x": 886, "z": 988, "b": "cordillera", "r": 30, "y": 46.0},
	{"t": "hp_camara", "x": 1072, "z": 994, "b": "cordillera", "r": 22, "y": 45.5},
	{"t": "hp_laguna", "x": 934, "z": 1120, "b": "cordillera", "r": 24, "y": 21.5},
	{"t": "hp_tranquera", "x": 1054, "z": 1110, "b": "cordillera", "r": 18, "y": 24.0},
	{"t": "hp_lazareto", "x": 1084, "z": 1216, "b": "cordillera", "r": 22, "y": 22.3},
	{"t": "hp_aserrin", "x": 820, "z": 1120, "b": "cordillera", "r": 20, "y": 24.5},
	{"t": "hp_postres", "x": 872, "z": 1230, "b": "cordillera", "r": 20, "y": 23.4},
	{"t": "hp_termometro", "x": 1216, "z": 802, "b": "cordillera", "r": 18, "y": 96.3},
	{"t": "hp_posta", "x": 1162, "z": 934, "b": "cordillera", "r": 18, "y": 63.9},
	{"t": "hp_barranco", "x": 1222, "z": 1078, "b": "cordillera", "r": 22, "y": 42.4},
	# Los Señuelos, sectores (10, 16) a (11, 17), en el Marjal de los Ecos.
	{"t": "sn_pueblo", "x": -1410, "z": 890, "b": "marjal", "r": 30, "y": 8.1},
	{"t": "sn_muelle", "x": -1490, "z": 800, "b": "marjal", "r": 20, "y": 7.7},
	{"t": "sn_puestos", "x": -1258, "z": 808, "b": "marjal", "r": 21, "y": 7.6},
	{"t": "sn_campo", "x": -1148, "z": 872, "b": "marjal", "r": 21, "y": 7.8},
	{"t": "sn_taller", "x": -1303, "z": 1002, "b": "marjal", "r": 20, "y": 8.5},
	{"t": "sn_orilla", "x": -1228, "z": 1066, "b": "marjal", "r": 28, "y": 8.8},
	{"t": "sn_tocones", "x": -1482, "z": 1000, "b": "marjal", "r": 22, "y": 8.4},
	{"t": "sn_reclamo", "x": -1400, "z": 1130, "b": "marjal", "r": 22, "y": 8.4},
	{"t": "sn_descanso", "x": -1482, "z": 1222, "b": "marjal", "r": 20, "y": 8.9},
	{"t": "sn_partida", "x": -1098, "z": 1098, "b": "marjal", "r": 22, "y": 8.0},
	# Punta de Rieles, sectores (18, 22) a (19, 23), en la Ciudad de las Agujas.
	{"t": "pr_punta", "x": 716, "z": 2600, "b": "ciudad", "r": 30, "y": 18.7},
	{"t": "pr_cochera", "x": 850, "z": 2405, "b": "ciudad", "r": 26, "y": 14.6},
	{"t": "pr_agujas", "x": 960, "z": 2500, "b": "ciudad", "r": 24, "y": 15.0},
	{"t": "pr_viaducto", "x": 566, "z": 2452, "b": "ciudad", "r": 26, "y": 19.7},
	{"t": "pr_mesa", "x": 940, "z": 2752, "b": "ciudad", "r": 24, "y": 16.8},
	{"t": "pr_subestacion", "x": 556, "z": 2655, "b": "ciudad", "r": 22, "y": 17.5},
	{"t": "pr_letreros", "x": 636, "z": 2350, "b": "ciudad", "r": 20, "y": 18.7},
	{"t": "pr_durmientes", "x": 812, "z": 2756, "b": "ciudad", "r": 20, "y": 17.2},
	{"t": "pr_oficina", "x": 742, "z": 2332, "b": "ciudad", "r": 20, "y": 15.6},
	{"t": "pr_curva", "x": 640, "z": 2752, "b": "ciudad", "r": 24, "y": 19.5},
	{"t": "pr_cruce", "x": 905, "z": 2588, "b": "ciudad", "r": 18, "y": 15.5},
	# El Alcázar Repartido, sectores (16, 25) a (17, 26), en el Archipiélago Celestial.
	{"t": "rp_indiviso", "x": 235, "z": 3160, "b": "archipielago", "r": 18, "y": 1.3},
	{"t": "rp_norte", "x": 38, "z": 3117, "b": "archipielago", "r": 22, "y": 19.1},
	{"t": "rp_portazo", "x": 384, "z": 3084, "b": "archipielago", "r": 11, "y": 28.7},
	{"t": "rp_noreste", "x": 460, "z": 3092, "b": "archipielago", "r": 20, "y": 29.8},
	{"t": "rp_medio", "x": 118, "z": 3354, "b": "archipielago", "r": 30, "y": 25.9},
	{"t": "rp_sur", "x": 38, "z": 3508, "b": "archipielago", "r": 22, "y": 28.4},
	{"t": "rp_cebolla", "x": 25, "z": 3412, "b": "archipielago", "r": 11, "y": 23.7},
	{"t": "rp_medianera", "x": 334, "z": 3246, "b": "archipielago", "r": 17, "y": 1.4},
	{"t": "rp_restos", "x": 430, "z": 3372, "b": "archipielago", "r": 15, "y": 29.7},
	{"t": "rp_aserradero", "x": 385, "z": 3510, "b": "archipielago", "r": 21, "y": 30.2},
	{"t": "rp_barca", "x": 185, "z": 3471, "b": "archipielago", "r": 15, "y": 2.6},
	# La Aduana del Olvido (21–22, 26–27)
	{"t": "ao_sello", "x": 1344, "z": 3392, "b": "dimension_vacio", "r": 17, "y": 35.3},
	{"t": "ao_llaves", "x": 1600, "z": 3392, "b": "dimension_vacio", "r": 17, "y": 28},
	{"t": "ao_juicio", "x": 1728, "z": 3520, "b": "dimension_vacio", "r": 17, "y": 37.9},
	{"t": "ao_sastre", "x": 1344, "z": 3648, "b": "dimension_vacio", "r": 17, "y": 35.8},
	{"t": "ao_patio", "x": 1472, "z": 3520, "b": "dimension_vacio", "r": 22, "y": 38.5},
	{"t": "ao_discos", "x": 1600, "z": 3648, "b": "dimension_vacio", "r": 17, "y": 42.8},
	{"t": "ao_canal", "x": 1472, "z": 3392, "b": "dimension_vacio", "r": 17, "y": 38.2},
	{"t": "ao_anden", "x": 1472, "z": 3776, "b": "dimension_vacio", "r": 17, "y": 35.5},
	{"t": "ao_paso", "x": 1344, "z": 3520, "b": "dimension_vacio", "r": 17, "y": 30.4},
	{"t": "ao_indice", "x": 1600, "z": 3520, "b": "dimension_vacio", "r": 17, "y": 37.9},
	{"t": "ao_horno", "x": 1728, "z": 3648, "b": "dimension_vacio", "r": 17, "y": 43.4},
	{"t": "ao_perchas", "x": 1472, "z": 3648, "b": "dimension_vacio", "r": 17, "y": 40.6},
	# La Corona de Escoria (29, 1)
	{"t": "ce_sonda", "x": 3392, "z": -2880, "b": "calcinadas", "r": 17, "y": 36.8},
	{"t": "ce_valvula", "x": 3648, "z": -3008, "b": "calcinadas", "r": 17, "y": 36.4},
	{"t": "ce_puerta", "x": 3648, "z": -2880, "b": "calcinadas", "r": 17, "y": 36.4},
	{"t": "ce_puente", "x": 3520, "z": -2752, "b": "calcinadas", "r": 17, "y": 44.5},
	{"t": "ce_corona", "x": 3520, "z": -2880, "b": "calcinadas", "r": 42, "y": 36.5},
	{"t": "ce_senales", "x": 3392, "z": -2752, "b": "calcinadas", "r": 17, "y": 46.5},
	{"t": "ce_mina", "x": 3392, "z": -3008, "b": "calcinadas", "r": 17, "y": 27.5},
	{"t": "ce_chimenea", "x": 3520, "z": -3008, "b": "calcinadas", "r": 17, "y": 34.5},
	{"t": "ce_fosa", "x": 3520, "z": -2624, "b": "calcinadas", "r": 17, "y": 46.3},
	{"t": "ce_torre", "x": 3776, "z": -2880, "b": "calcinadas", "r": 17, "y": 35.8},
	{"t": "ce_filtro", "x": 3648, "z": -2752, "b": "calcinadas", "r": 17, "y": 48},
	{"t": "ce_pozos", "x": 3776, "z": -2752, "b": "calcinadas", "r": 17, "y": 45.6},
	# El Colmenar de las Viudas (4, 9)
	{"t": "cv_cajon", "x": -3008, "z": -832, "b": "valle", "r": 17, "y": 24.2},
	{"t": "cv_velas", "x": -2880, "z": -960, "b": "valle", "r": 17, "y": 28.6},
	{"t": "cv_panal", "x": -2624, "z": -832, "b": "valle", "r": 17, "y": 35.1},
	{"t": "cv_olmo", "x": -2880, "z": -704, "b": "valle", "r": 17, "y": 27.4},
	{"t": "cv_plaza", "x": -2880, "z": -832, "b": "valle", "r": 22, "y": 26.5},
	{"t": "cv_cardal", "x": -2752, "z": -704, "b": "valle", "r": 17, "y": 32.7},
	{"t": "cv_prensa", "x": -3008, "z": -960, "b": "valle", "r": 17, "y": 26.6},
	{"t": "cv_humo", "x": -2752, "z": -960, "b": "valle", "r": 17, "y": 34.6},
	{"t": "cv_tul", "x": -2880, "z": -576, "b": "valle", "r": 17, "y": 23},
	{"t": "cv_frasco", "x": -2752, "z": -832, "b": "valle", "r": 17, "y": 32.1},
	{"t": "cv_brezo", "x": -2624, "z": -704, "b": "valle", "r": 17, "y": 35.2},
	{"t": "cv_careta", "x": -3008, "z": -704, "b": "valle", "r": 17, "y": 23.3},
	# La Imprenta del Revés (12, 22)
	{"t": "ir_quiosco", "x": -960, "z": 2368, "b": "ciudad", "r": 17, "y": 18.6},
	{"t": "ir_censura", "x": -704, "z": 2496, "b": "ciudad", "r": 17, "y": 17.2},
	{"t": "ir_rotativa", "x": -576, "z": 2624, "b": "ciudad", "r": 17, "y": 18.5},
	{"t": "ir_anuncios", "x": -960, "z": 2624, "b": "ciudad", "r": 17, "y": 17.9},
	{"t": "ir_patio", "x": -832, "z": 2496, "b": "ciudad", "r": 22, "y": 17.9},
	{"t": "ir_tinas", "x": -704, "z": 2752, "b": "ciudad", "r": 17, "y": 22.5},
	{"t": "ir_secado", "x": -832, "z": 2368, "b": "ciudad", "r": 17, "y": 17.6},
	{"t": "ir_lomos", "x": -960, "z": 2496, "b": "ciudad", "r": 17, "y": 20.5},
	{"t": "ir_placas", "x": -960, "z": 2752, "b": "ciudad", "r": 17, "y": 18.3},
	{"t": "ir_lupa", "x": -704, "z": 2368, "b": "ciudad", "r": 17, "y": 16.2},
	{"t": "ir_comas", "x": -704, "z": 2624, "b": "ciudad", "r": 17, "y": 19.2},
	{"t": "ir_cierre", "x": -832, "z": 2624, "b": "ciudad", "r": 17, "y": 18.6},
	# El Faro de las Ballenas (5, 24)
	{"t": "fb_oido", "x": -2752, "z": 3008, "b": "sumergido", "r": 17, "y": 3.5},
	{"t": "fb_boyas", "x": -2496, "z": 2880, "b": "sumergido", "r": 17, "y": 3},
	{"t": "fb_varadero", "x": -2368, "z": 3136, "b": "sumergido", "r": 17, "y": 6.6},
	{"t": "fb_socorro", "x": -2752, "z": 3264, "b": "sumergido", "r": 17, "y": 5},
	{"t": "fb_faro", "x": -2624, "z": 3008, "b": "sumergido", "r": 22, "y": 4.8},
	{"t": "fb_coral", "x": -2496, "z": 3264, "b": "sumergido", "r": 17, "y": 5.6},
	{"t": "fb_cabos", "x": -2624, "z": 2880, "b": "sumergido", "r": 17, "y": 3.4},
	{"t": "fb_carta", "x": -2624, "z": 3136, "b": "sumergido", "r": 17, "y": 4.1},
	{"t": "fb_luz", "x": -2752, "z": 3136, "b": "sumergido", "r": 17, "y": 3.2},
	{"t": "fb_tono", "x": -2496, "z": 3008, "b": "sumergido", "r": 17, "y": 2.7},
	{"t": "fb_vela", "x": -2368, "z": 3264, "b": "sumergido", "r": 17, "y": 2.9},
	{"t": "fb_timon", "x": -2624, "z": 3264, "b": "sumergido", "r": 17, "y": 5.9},
	# La Cantera de los Violines (21, 16)
	{"t": "lv_veta", "x": 1344, "z": 960, "b": "cordillera", "r": 17, "y": 75.3},
	{"t": "lv_torno", "x": 1472, "z": 832, "b": "cordillera", "r": 17, "y": 63.6},
	{"t": "lv_foso", "x": 1728, "z": 1088, "b": "cordillera", "r": 17, "y": 44.2},
	{"t": "lv_barniz", "x": 1472, "z": 1216, "b": "cordillera", "r": 17, "y": 64.2},
	{"t": "lv_cantera", "x": 1472, "z": 960, "b": "cordillera", "r": 22, "y": 62.6},
	{"t": "lv_dedal", "x": 1728, "z": 832, "b": "cordillera", "r": 17, "y": 56.2},
	{"t": "lv_arce", "x": 1344, "z": 1088, "b": "cordillera", "r": 17, "y": 53.7},
	{"t": "lv_sierra", "x": 1600, "z": 1088, "b": "cordillera", "r": 17, "y": 53.4},
	{"t": "lv_tiza", "x": 1600, "z": 960, "b": "cordillera", "r": 17, "y": 55.5},
	{"t": "lv_prensa", "x": 1600, "z": 832, "b": "cordillera", "r": 17, "y": 56.2},
	{"t": "lv_caja", "x": 1728, "z": 1216, "b": "cordillera", "r": 17, "y": 45.5},
	{"t": "lv_puente", "x": 1472, "z": 1088, "b": "cordillera", "r": 17, "y": 64.7},
	# El Lavadero de Nubes (12, 26)
	{"t": "ln_anil", "x": -832, "z": 3392, "b": "archipielago", "r": 17, "y": 34},
	{"t": "ln_pinzas", "x": -576, "z": 3392, "b": "archipielago", "r": 17, "y": 19.8},
	{"t": "ln_plancha", "x": -576, "z": 3776, "b": "archipielago", "r": 17, "y": 22.5},
	{"t": "ln_lana", "x": -816, "z": 3488, "b": "archipielago", "r": 17, "y": 26.9},
	{"t": "ln_lavadero", "x": -704, "z": 3520, "b": "archipielago", "r": 22, "y": 19.8},
	{"t": "ln_manga", "x": -576, "z": 3648, "b": "archipielago", "r": 17, "y": 26.4},
	{"t": "ln_sal", "x": -704, "z": 3392, "b": "archipielago", "r": 17, "y": 29.7},
	{"t": "ln_hielo", "x": -704, "z": 3776, "b": "archipielago", "r": 17, "y": 20.1},
	{"t": "ln_vaho", "x": -576, "z": 3520, "b": "archipielago", "r": 17, "y": 18.7},
	{"t": "ln_hilo", "x": -704, "z": 3648, "b": "archipielago", "r": 17, "y": 18.3},
	{"t": "ln_mantel", "x": -960, "z": 3776, "b": "archipielago", "r": 17, "y": 4.6},
	{"t": "ln_rayo", "x": -816, "z": 3776, "b": "archipielago", "r": 17, "y": 19.1},
	# Los Hornos de Junco (10, 14)
	{"t": "nr_cielo", "x": -588, "z": -2852, "b": "cumbres_eternas", "r": 22, "y": 149.2},
	{"t": "nr_criba", "x": -720, "z": -2908, "b": "cumbres_eternas", "r": 17, "y": 201.8},
	{"t": "nr_aguja", "x": -472, "z": -2856, "b": "cumbres_eternas", "r": 17, "y": 153.8},
	{"t": "nr_vidrio", "x": -420, "z": -2980, "b": "cumbres_eternas", "r": 17, "y": 118.0},
	{"t": "nr_foco", "x": -548, "z": -2980, "b": "cumbres_eternas", "r": 17, "y": 127.0},
	{"t": "nr_techo", "x": -292, "z": -2908, "b": "cumbres_eternas", "r": 17, "y": 140.8},
	{"t": "nr_nudo", "x": -568, "z": -2732, "b": "cumbres_eternas", "r": 17, "y": 128.6},
	{"t": "nr_taza", "x": -420, "z": -2732, "b": "cumbres_eternas", "r": 17, "y": 129.4},
	{"t": "nr_plazoleta", "x": -316, "z": -2728, "b": "cumbres_eternas", "r": 17, "y": 138.1},
	{"t": "nr_pozo", "x": -560, "z": -2628, "b": "cumbres_eternas", "r": 17, "y": 124.3},
	{"t": "nr_escala", "x": -456, "z": -2628, "b": "cumbres_eternas", "r": 17, "y": 124.4},
	{"t": "nr_eje", "x": -684, "z": -2604, "b": "cumbres_eternas", "r": 17, "y": 141.6},
	{"t": "hj_greda", "x": -1360, "z": 304, "b": "marjal", "r": 17, "y": 8.7},
	{"t": "hj_pozo", "x": -1088, "z": 304, "b": "marjal", "r": 17, "y": 8.0},
	{"t": "hj_horno", "x": -1192, "z": 672, "b": "marjal", "r": 17, "y": 8.5},
	{"t": "hj_nido", "x": -1472, "z": 560, "b": "marjal", "r": 17, "y": 8.6},
	{"t": "hj_junco", "x": -1472, "z": 432, "b": "marjal", "r": 22, "y": 8.3},
	{"t": "hj_azul", "x": -1096, "z": 544, "b": "marjal", "r": 17, "y": 8.5},
	{"t": "hj_semilla", "x": -1496, "z": 304, "b": "marjal", "r": 17, "y": 10.4},
	{"t": "hj_silbo", "x": -1224, "z": 304, "b": "marjal", "r": 17, "y": 7.5},
	{"t": "hj_hilo", "x": -1360, "z": 432, "b": "marjal", "r": 17, "y": 7.9},
	{"t": "hj_luz", "x": -1360, "z": 560, "b": "marjal", "r": 17, "y": 7.9},
	{"t": "hj_fuelle", "x": -1088, "z": 432, "b": "marjal", "r": 17, "y": 7.3},
	{"t": "hj_sauce", "x": -1360, "z": 672, "b": "marjal", "r": 17, "y": 8.5},
]

static var _datos: MundoData
static var _info: Dictionary = {}
static var _por_sector: Dictionary[Vector2i, Array] = {}

var sectores: Dictionary[Vector2i, Sector] = {}
var map_baking := false
var _hilo: Thread
var _viene: Array[Sector] = []
var _sueltos: Array[Array] = []
var _ocupado := false
var _tick := 0.0
var _mascara: Image
var _mascara_tex: ImageTexture
var _lejos: Array[ShaderMaterial] = []


static func hay() -> bool:
	return ResourceLoader.exists(DATOS)

static func datos() -> MundoData:
	if _datos == null and hay():
		_datos = load(DATOS)
	return _datos

static func info() -> Dictionary:
	if _info.is_empty() and FileAccess.file_exists(INFO):
		_info = JSON.parse_string(FileAccess.get_file_as_string(INFO))
		# Lo hecho a mano manda: se saca lo repartido por mundo.py que se le pise encima.
		_info.lugares = (_info.lugares as Array).filter(func(p: Dictionary) -> bool: return not FIJOS.any(
			func(f: Dictionary) -> bool: return Vector2(f.x - p.x, f.z - p.z).length() < float(f.r) + float(p.r)))
		_info.lugares.append_array(FIJOS)
		for p: Dictionary in _info.lugares:
			(_por_sector.get_or_add(clave(p.x, p.z), []) as Array).append(p)
	return _info

## Id con el que se guarda lo que queda tirado en un sector.
static func ficha(x: float, z: float) -> StringName:
	var k := clave(x, z)
	return StringName("sector_%d_%d" % [k.x, k.y])

static func lugares_de(k: Vector2i) -> Array:
	info()
	return _por_sector.get(k, [])

static var _centros: Dictionary[StringName, Vector2] = {}
## Dónde se escribe el nombre de cada zona en el mapa.
static func centros() -> Dictionary[StringName, Vector2]:
	if _centros.is_empty():
		var many := {}
		for p: Dictionary in info().lugares:
			var id := StringName(p.b)
			_centros[id] = _centros.get(id, Vector2.ZERO) + Vector2(p.x, p.z)
			many[id] = many.get(id, 0) + 1
		for id: StringName in many:
			_centros[id] /= many[id]
		for id in Sector.MANO:
			_centros[id] = Vector2(Sector.MANO[id].x, Sector.MANO[id].y)
	return _centros

static func clave(x: float, z: float) -> Vector2i:
	return Vector2i(floori((x - MundoData.X0) / S), floori((z - MundoData.Z0) / S))

static func centro(k: Vector2i) -> Vector3:
	return Vector3(MundoData.X0 + (k.x + 0.5) * S, 0.0, MundoData.Z0 + (k.y + 0.5) * S)

static func dentro(k: Vector2i) -> bool:
	return k.x >= 0 and k.y >= 0 and k.x < LADOS and k.y < LADOS

## Zonas sin escena propia: existen solo en el mundo abierto.
static func es_zona(id: StringName) -> bool:
	return hay() and String(id) in datos().zonas

## Por dónde se llega a una zona: su santuario más cercano a la ciudad.
static func puerta(id: StringName) -> Vector3:
	var best := Vector3.ZERO
	var least := INF
	for p: Dictionary in info().lugares:
		if p.b == String(id) and p.t in ["santuario", "jefe"]:
			var d := Vector2(p.x, p.z).distance_to(Vector2(0, 928)) + (9000.0 if p.t == "jefe" else 0.0)
			if d < least:
				least = d
				best = Vector3(p.x, p.y, p.z)
	return best + Vector3(0, 0.2, 4)

## Nivel de los enemigos en ese punto: el de la zona; en las tierras de afuera del valle y la ciudad, sube con la distancia.
static func nivel(id: StringName, x: float, z: float) -> Vector2i:
	var def := Database.get_def(&"region", id) as RegionDefinition
	if def == null:
		return Vector2i(1, 5)
	var far := Vector2(x, z).distance_to(Vector2(def.origin.x, def.origin.z))
	match id:
		&"valle": # 8 junto al valle, 22 en el fondo del bosque
			var low := clampi(roundi(remap(far, 400, 2600, 7, 21)), 7, 21)
			return Vector2i(low, low + 2)
		&"ciudad":
			var low := clampi(roundi(remap(far, 600, 1900, 14, 27)), 14, 27)
			return Vector2i(low, low + 3)
		&"marjal", &"cordillera":
			return Vector2i(def.level_min + 2, def.level_max + 1)
	var mid := lerpf(def.level_min, def.level_max, clampf(absf(sin(x * 0.0021) + cos(z * 0.0017)) * 0.5, 0.0, 1.0))
	return Vector2i(maxi(def.level_min, roundi(mid) - 2), mini(def.level_max, roundi(mid) + 2))


func _ready() -> void:
	name = "Mundo"
	_mascara = Image.create_empty(256, 256, false, Image.FORMAT_R8)
	_mascara_tex = ImageTexture.create_from_image(_mascara)
	for wall: Array in [[Vector3(1, 0, 0), MundoData.X0 + MundoData.LADO - BORDE], [Vector3(-1, 0, 0), -(MundoData.X0 + BORDE)],
			[Vector3(0, 0, 1), MundoData.Z0 + MundoData.LADO - BORDE], [Vector3(0, 0, -1), -(MundoData.Z0 + BORDE)]]:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var cs := CollisionShape3D.new()
		var plane := WorldBoundaryShape3D.new()
		plane.plane = Plane(-(wall[0] as Vector3), -float(wall[1]))
		cs.shape = plane
		body.add_child(cs)
		add_child(body)

## La malla lejana no se dibuja donde ya hay suelo de verdad.
func tapar(lejos: Node) -> void:
	for mi: Node in lejos.find_children("*", "MeshInstance3D", true, false):
		var m := (mi as MeshInstance3D).mesh.surface_get_material(0) as ShaderMaterial
		if m and not m in _lejos:
			_lejos.append(m)
			m.set_shader_parameter(&"mascara", _mascara_tex)
			m.set_shader_parameter(&"mapa", Vector4(MundoData.X0, MundoData.Z0, MundoData.LADO, 1.0))
	marcar()

func marcar() -> void:
	_mascara.fill(Color.BLACK)
	for k in sectores:
		_mascara.fill_rect(Rect2i(k * 8, Vector2i(8, 8)), Color.WHITE)
	var land := get_parent() as Continent
	if land:
		for def in Continent.built():
			if Sector.MANO.has(def.id): # sin armar, la zona a mano se ve en la malla lejana aunque el sector de al lado ya esté
				var from := Vector2i(roundi((def.origin.x - def.half - MundoData.X0) / 32.0), roundi((def.origin.z - def.half - MundoData.Z0) / 32.0))
				_mascara.fill_rect(Rect2i(from, Vector2i.ONE * roundi(def.half / 16.0)), Color.WHITE if land.regions.has(def.id) else Color.BLACK)
	_mascara_tex.update(_mascara)

func sector_en(x: float, z: float) -> Sector:
	return sectores.get(clave(x, z))

func height_at(x: float, z: float) -> float:
	var s := sector_en(x, z)
	return s.height_at(x, z) if s else datos().alto_en(x, z)

static func _vista() -> float:
	return clampf(Continent._view() * 0.72, 190.0, 400.0)

static func _hueco(k: Vector2i, at: Vector3) -> float:
	var c := centro(k)
	return maxf(absf(at.x - c.x), absf(at.z - c.z)) - S * 0.5

## [sector que falta más cerca, sector para soltar]; Vector2i(-1, -1) = nada.
static func plan(cargados: Array, at: Vector3, next: Vector3, vista: float) -> Array[Vector2i]:
	var out: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(-1, -1)]
	var least := vista + MARGEN
	var r := ceili((vista + MARGEN) / S) + 1
	for center: Vector2i in [clave(at.x, at.z), clave(next.x, next.z)]:
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var k := center + Vector2i(dx, dz)
				if not dentro(k) or k in cargados or Sector.vacio(k):
					continue
				var d := minf(_hueco(k, at), _hueco(k, next))
				if d < least:
					least = d
					out[0] = k
	var most := vista + SOLTAR
	for k: Vector2i in cargados:
		var d := minf(_hueco(k, at), _hueco(k, next))
		if d > most:
			most = d
			out[1] = k
	return out

## Lo que rodea a `at`, ya: detrás de la pantalla de carga o al viajar.
func alrededor(at: Vector3, reach := 90.0) -> Sector:
	await _modelos()
	while true:
		if not is_inside_tree():
			return null
		var k := plan(sectores.keys(), at, at, reach - MARGEN)[0]
		if k.x < 0:
			break
		while _ocupado:
			await get_tree().process_frame
			if not is_inside_tree():
				return null
		if not sectores.has(k):
			await _traer(k, true)
	return sector_en(at.x, at.z)

func prepare_map_area(area: Rect2) -> bool:
	await _modelos()

	var wanted: Array[Vector2i] = []

	var first := clave(
		area.position.x,
		area.position.y
	)

	var last := clave(
		area.end.x - 0.01,
		area.end.y - 0.01
	)

	for z in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):

			var k := Vector2i(x, z)

			if not dentro(k):
				continue

			if Sector.vacio(k):
				continue

			wanted.append(k)

	while _ocupado:
		await get_tree().process_frame

	# Cargar todos los sectores necesarios.
	for k in wanted:
		if not sectores.has(k):
			await _traer(k, true)

		if not sectores.has(k):
			return false

	# Liberar sectores que ya no necesitamos.
	for key in sectores.keys():

		var k: Vector2i = key

		if k not in wanted:

			if is_instance_valid(World.current):
				if World.current.level_root == sectores[k]:
					continue

			await _soltar(k)

	marcar()

	await get_tree().process_frame

	return true

## Los hilos no pueden pelearse por las cachés de modelos: las especies se cargan antes, de a una.
func _modelos() -> void:
	for plantilla: String in ["plantilla_fuste_8", "plantilla_fuste_14"]:
		Props.mesh(plantilla)
	for species: String in Vegetation.SPECIES:
		if not Vegetation._models.has(species):
			Vegetation.model(species)
			await get_tree().process_frame
			if not is_inside_tree():
				return

func _traer(k: Vector2i, apuro := false) -> void:
	_ocupado = true
	var land := get_parent() as Continent
	while land._worker != null: # un hilo por vez: comparten las cachés de materiales
		await get_tree().process_frame
		if not is_inside_tree():
			return
	var box := _viene
	var d := datos()
	Vegetation.cards = TreeImpostor.done()
	_hilo = Thread.new()
	_hilo.start(func() -> void: box.append(Sector.armar(d, k)))
	while _hilo.is_alive():
		await get_tree().process_frame
		if not is_inside_tree():
			return
	_hilo.wait_to_finish()
	_hilo = null
	Vegetation.cards = {}
	var s := _viene[0]
	var parts := _sueltos
	for p in s.get_children():
		s.remove_child(p)
		parts.append([p, s])
		if p is Terrain or p is Vegetation:
			for piece in p.get_children():
				p.remove_child(piece)
				parts.append([piece, p])
	s.piecemeal = true
	add_child(s)
	_viene.clear()
	parts.reverse()
	while not parts.is_empty():
		var start := Time.get_ticks_usec()
		var budget := 40000.0 if apuro else land._slice()
		while not parts.is_empty() and Time.get_ticks_usec() - start < budget:
			var next: Array = parts.pop_back()
			(next[1] as Node).add_child(next[0])
			if not next[1] is Vegetation and not next[1] is Terrain:
				MaterialLibrary.apply(next[0])
		await get_tree().process_frame
		if not is_inside_tree():
			return
	sectores[k] = s
	land.textures.note(s, s.clave_tex())
	marcar()
	_ocupado = false
	land.region_ready.emit(s.clave_tex())

func _soltar(k: Vector2i) -> void:
	_ocupado = true
	var s := sectores[k]
	sectores.erase(k)
	marcar()
	var land := get_parent() as Continent
	land.textures.forget(s.clave_tex())
	NavTiles.forget(s)
	if is_instance_valid(World.current):
		for drop: Node in World.current.drops.get_children():
			if drop is LootDrop and s.contains((drop as LootDrop).position.x, (drop as LootDrop).position.z):
				drop.queue_free()
	s.hide()
	var parts: Array[Node] = []
	for child in s.get_children():
		parts.append(child)
		if child.get_script() == null or child is Terrain or child is Vegetation: # un enemigo se va entero
			parts.append_array(child.get_children())
	while not parts.is_empty():
		var start := Time.get_ticks_usec()
		var budget := land._slice()
		while not parts.is_empty() and Time.get_ticks_usec() - start < budget:
			var piece: Variant = parts.pop_back()
			if not is_instance_valid(piece):
				continue
			if piece is Vegetation:
				(piece as Vegetation).empty_out()
			(piece as Node).free()
		await get_tree().process_frame
		if not is_inside_tree():
			return
	s.free()
	_ocupado = false

func _exit_tree() -> void:
	if _hilo: # al salir se espera: arma solo datos y nodos sueltos
		var box := _viene
		while _hilo.is_alive():
			RenderingServer.force_sync()
			OS.delay_msec(1)
		_hilo.wait_to_finish()
		_hilo = null
		for s in box:
			s.free()
	for left in _sueltos:
		(left[0] as Node).free()
	_sueltos.clear()
	for s in _viene:
		if is_instance_valid(s) and not s.is_inside_tree():
			s.free()
	_viene.clear()

func _physics_process(delta: float) -> void:
	if map_baking:
		return
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.15
	var p := GameSession.player as Player
	if not is_instance_valid(p) or not p.is_inside_tree():
		return
	_corriente(p, 0.15)
	if _ocupado or not World.stream or p.global_position.y > Continent.SKY:
		return
	var next := plan(sectores.keys(), p.global_position, Continent.ahead(p), _vista())
	if next[0].x >= 0:
		_traer(next[0])
	elif next[1].x >= 0 and World.current.level_root != sectores[next[1]]:
		_soltar(next[1])

# --- Agua honda: a pie no se cruza ---

const HONDO := 1.7
const AGUANTE := 1.3
var _hundido := 0.0
var _orilla := Vector3.INF

func _corriente(p: Player, step: float) -> void:
	var at := p.global_position
	if at.y > Continent.SKY:
		return
	var level := datos().agua_en(at.x, at.z)
	var ground := height_at(at.x, at.z)
	if at.y < ground - 6.0 and sector_en(at.x, at.z) == null and Continent.at_mano(at) == &"": # se adelantó al suelo
		p.place(Transform3D(p.global_basis, Vector3(at.x, ground + 0.3, at.z)))
		return
	if level < -100.0 or Continent.at_mano(at) != &"" or level - ground < HONDO:
		if p.is_on_floor() and (level < -100.0 or level - ground < 0.6):
			_orilla = at
		_hundido = 0.0
		return
	if at.y > level - 0.7 or p.dead:
		_hundido = 0.0
		return
	_hundido += step
	if _hundido < AGUANTE:
		return
	_hundido = 0.0
	p.riding.step_off()
	if p.riding.active():
		p.riding.dismount()
	var back := _orilla if _orilla.is_finite() else Vector3(at.x, level + 1.0, at.z)
	p.place(Transform3D(p.global_basis, back + Vector3.UP * 0.2))
	p.velocity = Vector3.ZERO
	EventBus.toast.emit("La corriente te devolvió a la orilla. Este río se cruza volando.", &"info")
