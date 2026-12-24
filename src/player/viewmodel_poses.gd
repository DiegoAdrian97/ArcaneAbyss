class_name ViewmodelPoses
extends RefCounted
## Tablas de animación en espacio de cámara (x derecha, y arriba, -z adelante).
## Mano: +Y es el eje del arma, -Z el filo/nudillos. Rotaciones en grados.
## Clave de clip: [t 0..1, curva, posición, rotación, dedos?]. Posición null = pose base del arma.
## "add": las claves son desplazamientos sobre la base. "hold": se queda en la última clave.

## Base por arma: [posición, rotación, dedos].
const BASE := {
	&"": {"r": [Vector3(0.27, -0.33, -0.48), Vector3(-18, 8, 14), &"relajada"], "l": [Vector3(-0.27, -0.33, -0.48), Vector3(-18, -8, -14), &"relajada"]},
	&"espada": {"r": [Vector3(0.27, -0.20, -0.55), Vector3(-42, 8, 18), &"agarre"], "l": [Vector3(-0.30, -0.40, -0.44), Vector3(10, -20, -20), &"relajada"]},
	&"baston": {"r": [Vector3(0.31, -0.29, -0.54), Vector3(-16, 0, 7), &"agarre"], "l": [Vector3(-0.29, -0.37, -0.46), Vector3(20, -20, -25), &"relajada"]},
	&"varita": {"r": [Vector3(0.22, -0.22, -0.46), Vector3(-62, 14, 6), &"varita"], "l": [Vector3(-0.29, -0.37, -0.46), Vector3(20, -20, -25), &"relajada"]},
	&"arco": {"r": [Vector3(0.22, -0.34, -0.40), Vector3(0, 0, 20), &"relajada"], "l": [Vector3(-0.19, -0.23, -0.56), Vector3(-6, 0, -22), &"agarre"]},
}
const SHIELD := [Vector3(-0.34, -0.33, -0.54), Vector3(0, 32, -6), &"escudo"]

const CLIPS := {
	&"slash_1": {"r": [[0.0, "out", null, null], [0.24, "out", Vector3(0.40, -0.10, -0.46), Vector3(2, -25, -58)],
		[0.38, "in", Vector3(0.12, -0.15, -0.60), Vector3(-72, -5, -20)], [0.52, "out", Vector3(-0.20, -0.25, -0.50), Vector3(-86, 55, 35)],
		[0.66, "out", Vector3(-0.27, -0.29, -0.45), Vector3(-90, 75, 55)], [1.0, "inout", null, null]]},
	&"slash_2": {"r": [[0.0, "out", null, null], [0.24, "out", Vector3(-0.14, -0.22, -0.48), Vector3(-30, 45, 70)],
		[0.38, "in", Vector3(0.07, -0.17, -0.60), Vector3(-78, 5, 25)], [0.52, "out", Vector3(0.38, -0.14, -0.50), Vector3(-78, -55, -35)],
		[0.66, "out", Vector3(0.44, -0.13, -0.45), Vector3(-68, -70, -55)], [1.0, "inout", null, null]]},
	&"slash_3": {"r": [[0.0, "out", null, null], [0.27, "out", Vector3(0.20, 0.04, -0.42), Vector3(34, 6, 4)],
		[0.40, "in", Vector3(0.13, -0.05, -0.60), Vector3(-50, 4, 6)], [0.52, "out", Vector3(0.07, -0.30, -0.54), Vector3(-108, 6, 4)],
		[0.68, "out", Vector3(0.07, -0.35, -0.48), Vector3(-118, 8, 2)], [1.0, "inout", null, null]]},
	&"heavy_charge": {"hold": true, "r": [[0.0, "out", null, null], [0.55, "out", Vector3(0.38, -0.05, -0.42), Vector3(8, -30, -52)],
		[1.0, "out", Vector3(0.41, -0.02, -0.40), Vector3(20, -38, -66)]]},
	&"heavy_release": {"r": [[0.0, "out", Vector3(0.41, -0.02, -0.40), Vector3(20, -38, -66)], [0.13, "out", Vector3(0.43, 0.01, -0.38), Vector3(28, -44, -74)],
		[0.24, "in", Vector3(0.10, -0.12, -0.62), Vector3(-80, -8, -10)], [0.37, "out", Vector3(-0.30, -0.28, -0.46), Vector3(-92, 70, 45)],
		[0.58, "out", Vector3(-0.34, -0.33, -0.42), Vector3(-98, 88, 70)], [1.0, "inout", null, null]]},
	&"punch_1": {"r": [[0.0, "out", null, null], [0.22, "out", Vector3(0.28, -0.24, -0.34), Vector3(-10, 5, 20)],
		[0.45, "in", Vector3(0.07, -0.14, -0.72), Vector3(-5, 15, 50)], [1.0, "inout", null, null]]},
	&"punch_2": {"l": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.28, -0.24, -0.34), Vector3(-10, -5, -20)],
		[0.45, "in", Vector3(-0.07, -0.14, -0.72), Vector3(-5, -15, -50)], [1.0, "inout", null, null]]},
	&"punch_3": {"r": [[0.0, "out", null, null], [0.28, "out", Vector3(0.40, -0.14, -0.38), Vector3(-10, -30, 60)],
		[0.48, "in", Vector3(-0.02, -0.12, -0.66), Vector3(-10, 55, 80)], [0.65, "out", Vector3(-0.14, -0.16, -0.58), Vector3(-10, 70, 85)], [1.0, "inout", null, null]]},
	&"guard": {"hold": true, "r": [[0.0, "out", null, null], [1.0, "back", Vector3(0.17, -0.17, -0.46), Vector3(-12, 6, 68)]]},
	&"guard_shield": {"hold": true, "l": [[0.0, "out", null, null], [1.0, "back", Vector3(-0.13, -0.24, -0.56), Vector3(2, 8, -4)]],
		"r": [[0.0, "out", null, null], [1.0, "out", Vector3(0.34, -0.33, -0.48), Vector3(-40, -6, -8)]]},
	&"parry": {"r": [[0.0, "out", Vector3(0.17, -0.17, -0.46), Vector3(-12, 6, 68)], [0.28, "out", Vector3(0.09, -0.08, -0.60), Vector3(-30, -12, 50)],
		[1.0, "inout", Vector3(0.17, -0.17, -0.46), Vector3(-12, 6, 68)]]},
	&"parry_shield": {"l": [[0.0, "out", Vector3(-0.13, -0.24, -0.56), Vector3(2, 8, -4)], [0.25, "out", Vector3(-0.04, -0.16, -0.70), Vector3(-8, -18, 10)],
		[1.0, "inout", Vector3(-0.13, -0.24, -0.56), Vector3(2, 8, -4)]]},
	&"staff_cast": {"r": [[0.0, "out", null, null], [0.14, "out", Vector3(0.33, -0.27, -0.46), Vector3(2, -4, 2)],
		[0.34, "in", Vector3(0.20, -0.21, -0.66), Vector3(-46, 4, 14)], [0.55, "out", Vector3(0.23, -0.23, -0.62), Vector3(-36, 3, 11)], [1.0, "inout", null, null]]},
	&"staff_charge": {"hold": true, "r": [[0.0, "out", null, null], [0.4, "out", Vector3(0.20, -0.27, -0.52), Vector3(-34, 4, 26)],
		[1.0, "out", Vector3(0.17, -0.24, -0.50), Vector3(-30, 4, 32)]],
		"l": [[0.0, "out", null, null], [0.4, "out", Vector3(-0.15, -0.16, -0.54), Vector3(40, 50, -20), &"conjuro"],
		[1.0, "out", Vector3(-0.11, -0.13, -0.52), Vector3(50, 60, -15), &"conjuro"]]},
	&"wand_flick_a": {"r": [[0.0, "out", null, null], [0.16, "out", Vector3(0.24, -0.19, -0.42), Vector3(-34, 4, -10)],
		[0.38, "in", Vector3(0.17, -0.21, -0.54), Vector3(-80, 20, 14)], [1.0, "inout", null, null]]},
	&"wand_flick_b": {"r": [[0.0, "out", null, null], [0.16, "out", Vector3(0.17, -0.22, -0.42), Vector3(-48, 34, 34)],
		[0.38, "in", Vector3(0.23, -0.20, -0.54), Vector3(-78, -4, -12)], [1.0, "inout", null, null]]},
	&"bow_draw": {"hold": true,
		"l": [[0.0, "out", null, null], [0.35, "out", Vector3(-0.10, -0.14, -0.58), Vector3(-2, 0, -10)], [1.0, "out", Vector3(-0.07, -0.11, -0.60), Vector3(0, 0, -7)]],
		"r": [[0.0, "out", null, null], [0.3, "out", Vector3(-0.02, -0.14, -0.52), Vector3(0, 0, 0), &"cuerda"], [1.0, "out", Vector3(0.11, -0.11, -0.30), Vector3(0, 8, -8), &"cuerda"]]},
	&"bow_release": {"l": [[0.0, "out", Vector3(-0.07, -0.11, -0.60), Vector3(0, 0, -7)], [0.18, "out", Vector3(-0.09, -0.14, -0.63), Vector3(-10, 0, -18)], [1.0, "inout", null, null]],
		"r": [[0.0, "out", Vector3(0.11, -0.11, -0.30), Vector3(0, 8, -8), &"cuerda"], [0.2, "out", Vector3(0.20, -0.11, -0.26), Vector3(0, 14, -18), &"abierta"], [1.0, "inout", null, null]]},
	# Carga por elemento (temblor aparte, en TEMBLOR).
	&"spell_charge_fuego": {"hold": true, "l": [[0.0, "out", null, null], [0.45, "out", Vector3(-0.27, -0.22, -0.5), Vector3(10, 30, 40), &"garra"],
		[1.0, "out", Vector3(-0.25, -0.10, -0.46), Vector3(35, 15, -35), &"punio"]]},
	&"spell_charge_hielo": {"hold": true, "l": [[0.0, "out", null, null], [0.45, "out", Vector3(-0.24, -0.17, -0.52), Vector3(60, 20, 0), &"canto"],
		[1.0, "out", Vector3(-0.21, -0.08, -0.48), Vector3(80, 5, 10), &"canto"]]},
	&"spell_charge_electricidad": {"hold": true, "l": [[0.0, "out", null, null], [0.45, "out", Vector3(-0.23, -0.15, -0.52), Vector3(40, 20, 0), &"garra"],
		[1.0, "out", Vector3(-0.21, -0.08, -0.5), Vector3(70, 15, -10), &"apunta"]]},
	&"spell_charge_oscuridad": {"hold": true, "l": [[0.0, "out", null, null], [0.45, "out", Vector3(-0.21, -0.24, -0.54), Vector3(5, 10, 80), &"conjuro"],
		[1.0, "out", Vector3(-0.18, -0.16, -0.46), Vector3(20, 20, 110), &"garra"]]},
	&"spell_charge_arcano": {"hold": true, "l": [[0.0, "out", null, null], [0.45, "out", Vector3(-0.22, -0.15, -0.54), Vector3(55, 25, 0), &"conjuro"],
		[1.0, "out", Vector3(-0.17, -0.09, -0.5), Vector3(70, 20, -10), &"sello"]]},
	&"spell_charge_gravedad": {"hold": true, "l": [[0.0, "out", null, null], [0.45, "out", Vector3(-0.24, -0.24, -0.52), Vector3(15, 20, -90), &"abierta"],
		[1.0, "out", Vector3(-0.2, -0.31, -0.48), Vector3(30, 30, -90), &"garra"]]},
	&"spell_cast_throw": {"l": [[0.0, "out", null, null], [0.20, "out", Vector3(-0.30, -0.12, -0.36), Vector3(20, 20, -30), &"punio"],
		[0.36, "in", Vector3(-0.13, -0.06, -0.62), Vector3(95, -75, 0), &"abierta"], [0.60, "out", Vector3(-0.13, -0.09, -0.60), Vector3(80, -75, 10), &"abierta"], [1.0, "inout", null, null]]},
	# Un gesto por elemento y forma: cast_<elemento>_<forma>.
	&"cast_fuego_proyectil": {"l": [[0.0, "out", null, null], [0.18, "out", Vector3(-0.37, -0.03, -0.38), Vector3(40, 10, -45), &"punio"],
		[0.32, "in", Vector3(-0.13, -0.04, -0.66), Vector3(92, -72, 12), &"abierta"],
		[0.62, "out", Vector3(-0.12, -0.10, -0.64), Vector3(58, -75, 28), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_fuego_rayo": {"l": [[0.0, "out", null, null], [0.16, "out", Vector3(-0.34, -0.2, -0.36), Vector3(0, 20, -30), &"punio"],
		[0.3, "in", Vector3(-0.13, -0.07, -0.68), Vector3(100, -70, -10), &"garra"],
		[0.72, "inout", Vector3(-0.15, -0.09, -0.61), Vector3(92, -62, -22), &"garra"],
		[1.0, "inout", null, null]]},
	&"cast_fuego_area": {"l": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.22, -0.4, -0.56), Vector3(0, 10, 90), &"punio"],
		[0.4, "in", Vector3(-0.23, 0.03, -0.54), Vector3(35, 20, 80), &"abierta"],
		[0.64, "out", Vector3(-0.24, 0.06, -0.52), Vector3(45, 20, 75), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_fuego_escudo": {"l": [[0.0, "out", null, null], [0.2, "out", Vector3(-0.08, -0.08, -0.5), Vector3(30, 30, 45), &"punio"],
		[0.38, "back", Vector3(-0.19, -0.02, -0.58), Vector3(100, -60, -10), &"abierta"],
		[0.72, "inout", Vector3(-0.21, -0.04, -0.57), Vector3(104, -50, -14), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_hielo_proyectil": {"l": [[0.0, "out", null, null], [0.24, "inout", Vector3(-0.4, -0.09, -0.48), Vector3(10, 45, 0), &"canto"],
		[0.34, "in", Vector3(-0.11, -0.13, -0.63), Vector3(0, -24, 0), &"canto"],
		[0.72, "inout", Vector3(-0.11, -0.13, -0.63), Vector3(0, -24, 0), &"canto"],
		[1.0, "inout", null, null]]},
	&"cast_hielo_rayo": {"l": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.28, -0.17, -0.36), Vector3(0, 0, -90), &"canto"],
		[0.32, "in", Vector3(-0.13, -0.11, -0.7), Vector3(3, -14, -90), &"canto"],
		[0.76, "inout", Vector3(-0.13, -0.11, -0.7), Vector3(3, -14, -90), &"canto"],
		[1.0, "inout", null, null]]},
	&"cast_hielo_area": {"l": [[0.0, "out", null, null], [0.24, "out", Vector3(-0.23, 0.07, -0.5), Vector3(80, 0, 0), &"canto"],
		[0.36, "in", Vector3(-0.16, -0.31, -0.6), Vector3(-35, -5, 0), &"canto"],
		[0.7, "inout", Vector3(-0.16, -0.31, -0.6), Vector3(-35, -5, 0), &"canto"],
		[1.0, "inout", null, null]]},
	&"cast_hielo_escudo": {"l": [[0.0, "out", null, null], [0.2, "out", Vector3(-0.34, -0.16, -0.5), Vector3(75, 0, 0), &"canto"],
		[0.34, "in", Vector3(-0.09, -0.13, -0.52), Vector3(65, 0, -50), &"canto"],
		[0.74, "inout", Vector3(-0.09, -0.13, -0.52), Vector3(65, 0, -50), &"canto"],
		[1.0, "inout", null, null]]},
	&"cast_electricidad_proyectil": {"l": [[0.0, "out", null, null], [0.16, "out", Vector3(-0.27, -0.15, -0.42), Vector3(25, 30, 25), &"cuerda"],
		[0.28, "in", Vector3(-0.13, -0.14, -0.68), Vector3(0, -12, -15), &"apunta"],
		[0.38, "out", Vector3(-0.17, -0.05, -0.5), Vector3(32, -6, -30), &"apunta"],
		[0.5, "in", Vector3(-0.14, -0.14, -0.63), Vector3(4, -12, -5), &"apunta"],
		[0.62, "out", Vector3(-0.17, -0.1, -0.55), Vector3(18, -10, -25), &"apunta"],
		[1.0, "inout", null, null]]},
	&"cast_electricidad_rayo": {"l": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.14, -0.12, -0.68), Vector3(2, -14, -40), &"apunta"],
		[0.34, "out", Vector3(-0.17, -0.1, -0.62), Vector3(10, -8, -20), &"apunta"],
		[0.46, "out", Vector3(-0.13, -0.14, -0.67), Vector3(-4, -16, -55), &"apunta"],
		[0.58, "out", Vector3(-0.18, -0.11, -0.61), Vector3(8, -8, -25), &"apunta"],
		[0.72, "out", Vector3(-0.14, -0.13, -0.66), Vector3(0, -14, -45), &"apunta"],
		[1.0, "inout", null, null]]},
	&"cast_electricidad_area": {"l": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.25, 0.05, -0.5), Vector3(85, 20, 0), &"apunta"],
		[0.34, "in", Vector3(-0.15, -0.23, -0.62), Vector3(-42, -5, -35), &"apunta"],
		[0.44, "out", Vector3(-0.18, -0.16, -0.55), Vector3(-20, 0, -30), &"apunta"],
		[0.56, "in", Vector3(-0.15, -0.24, -0.62), Vector3(-44, -5, -35), &"apunta"],
		[1.0, "inout", null, null]]},
	&"cast_electricidad_escudo": {"l": [[0.0, "out", null, null], [0.2, "back", Vector3(-0.12, -0.05, -0.56), Vector3(95, -80, -10), &"abierta"],
		[0.34, "out", Vector3(-0.16, -0.04, -0.54), Vector3(85, -65, -30), &"garra"],
		[0.48, "out", Vector3(-0.11, -0.06, -0.57), Vector3(100, -85, 0), &"abierta"],
		[0.62, "out", Vector3(-0.15, -0.04, -0.55), Vector3(88, -68, -24), &"garra"],
		[0.76, "out", Vector3(-0.12, -0.05, -0.56), Vector3(95, -80, -10), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_oscuridad_proyectil": {"l": [[0.0, "out", null, null], [0.18, "out", Vector3(-0.15, -0.19, -0.68), Vector3(0, -10, 90), &"garra"],
		[0.36, "in", Vector3(-0.32, -0.21, -0.4), Vector3(15, 10, 0), &"garra"],
		[0.56, "out", Vector3(-0.13, -0.11, -0.64), Vector3(20, 35, -95), &"garra"],
		[1.0, "inout", null, null]]},
	&"cast_oscuridad_rayo": {"l": [[0.0, "out", null, null], [0.28, "out", Vector3(-0.13, -0.12, -0.65), Vector3(20, 40, 60), &"garra"],
		[0.52, "inout", Vector3(-0.19, -0.17, -0.5), Vector3(10, 30, -60), &"garra"],
		[0.76, "inout", Vector3(-0.13, -0.13, -0.58), Vector3(22, 35, 30), &"garra"],
		[1.0, "inout", null, null]]},
	&"cast_oscuridad_area": {"l": [[0.0, "out", null, null], [0.2, "out", Vector3(-0.17, -0.36, -0.6), Vector3(-25, 0, -90), &"garra"],
		[0.36, "inout", Vector3(-0.17, -0.33, -0.6), Vector3(-20, 10, -60), &"garra"],
		[0.56, "in", Vector3(-0.24, -0.07, -0.46), Vector3(35, 25, 95), &"punio"],
		[1.0, "inout", null, null]]},
	&"cast_oscuridad_escudo": {"l": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.34, -0.02, -0.54), Vector3(30, -20, 70), &"garra"],
		[0.42, "in", Vector3(-0.08, -0.19, -0.48), Vector3(25, 55, -130), &"garra"],
		[0.72, "inout", Vector3(-0.09, -0.21, -0.47), Vector3(20, 55, -140), &"garra"],
		[1.0, "inout", null, null]]},
	&"cast_arcano_proyectil": {"l": [[0.0, "out", null, null], [0.1, "out", Vector3(-0.31, -0.06, -0.55), Vector3(55, 30, 0), &"sello"],
		[0.19, "inout", Vector3(-0.17, -0.02, -0.56), Vector3(55, 0, 0), &"sello"],
		[0.27, "inout", Vector3(-0.23, -0.21, -0.55), Vector3(20, 15, 0), &"sello"],
		[0.4, "in", Vector3(-0.11, -0.11, -0.68), Vector3(8, -12, 0), &"sello"],
		[0.68, "inout", Vector3(-0.11, -0.12, -0.67), Vector3(8, -12, 0), &"sello"],
		[1.0, "inout", null, null]]},
	&"cast_arcano_rayo": {"l": [[0.0, "out", null, null], [0.14, "out", Vector3(-0.23, -0.01, -0.56), Vector3(55, 15, 0), &"sello"],
		[0.24, "inout", Vector3(-0.34, -0.11, -0.56), Vector3(30, 30, 30), &"sello"],
		[0.34, "inout", Vector3(-0.23, -0.22, -0.56), Vector3(5, 10, 60), &"sello"],
		[0.46, "inout", Vector3(-0.13, -0.12, -0.62), Vector3(35, 0, 0), &"sello"],
		[0.76, "inout", Vector3(-0.13, -0.12, -0.65), Vector3(35, 0, -15), &"sello"],
		[1.0, "inout", null, null]]},
	&"cast_arcano_area": {"l": [[0.0, "out", null, null], [0.18, "out", Vector3(-0.33, -0.18, -0.56), Vector3(-20, 30, -60), &"sello"],
		[0.32, "inout", Vector3(-0.12, -0.18, -0.6), Vector3(-20, -15, -60), &"sello"],
		[0.44, "inout", Vector3(-0.23, -0.02, -0.56), Vector3(50, 10, -30), &"sello"],
		[0.58, "in", Vector3(-0.2, -0.29, -0.6), Vector3(-55, 0, -50), &"sello"],
		[1.0, "inout", null, null]]},
	&"cast_arcano_escudo": {"l": [[0.0, "out", null, null], [0.16, "out", Vector3(-0.14, 0.02, -0.54), Vector3(70, 20, 0), &"sello"],
		[0.28, "inout", Vector3(-0.36, -0.1, -0.54), Vector3(45, 40, 40), &"sello"],
		[0.4, "inout", Vector3(-0.22, -0.27, -0.54), Vector3(10, 20, 80), &"sello"],
		[0.52, "inout", Vector3(-0.09, -0.14, -0.54), Vector3(60, 60, -30), &"sello"],
		[0.74, "inout", Vector3(-0.12, -0.13, -0.52), Vector3(75, 40, 0), &"sello"],
		[1.0, "inout", null, null]]},
	&"cast_gravedad_proyectil": {"l": [[0.0, "out", null, null], [0.2, "inout", Vector3(-0.24, -0.14, -0.44), Vector3(80, -30, -20), &"garra"],
		[0.34, "in", Vector3(-0.12, -0.05, -0.70), Vector3(98, -82, 0), &"abierta"],
		[0.66, "out", Vector3(-0.13, -0.08, -0.66), Vector3(90, -78, 6), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_gravedad_rayo": {"l": [[0.0, "out", null, null], [0.3, "inout", Vector3(-0.13, -0.05, -0.68), Vector3(100, -80, 0), &"abierta"],
		[0.6, "inout", Vector3(-0.17, -0.09, -0.56), Vector3(75, -40, -45), &"garra"],
		[0.78, "inout", Vector3(-0.18, -0.11, -0.53), Vector3(70, -30, -55), &"garra"],
		[1.0, "inout", null, null]]},
	&"cast_gravedad_area": {"l": [[0.0, "out", null, null], [0.24, "inout", Vector3(-0.24, 0.12, -0.56), Vector3(10, 20, -90), &"abierta"],
		[0.42, "in", Vector3(-0.17, -0.16, -0.62), Vector3(-6, 20, -90), &"abierta"],
		[0.7, "out", Vector3(-0.17, -0.19, -0.62), Vector3(-10, 20, -90), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_gravedad_escudo": {"l": [[0.0, "out", null, null], [0.28, "inout", Vector3(-0.17, -0.12, -0.56), Vector3(20, 10, 90), &"abierta"],
		[0.42, "in", Vector3(-0.17, 0.0, -0.58), Vector3(30, 10, 80), &"abierta"],
		[0.76, "inout", Vector3(-0.17, -0.02, -0.58), Vector3(28, 10, 82), &"abierta"],
		[1.0, "inout", null, null]]},
	&"ultimate": {"l": [[0.0, "out", null, null], [0.35, "out", Vector3(-0.22, -0.02, -0.48), Vector3(90, -45, 0), &"conjuro"],
		[0.55, "in", Vector3(-0.12, -0.08, -0.60), Vector3(95, -80, 0), &"abierta"], [1.0, "inout", null, null]],
		"r": [[0.0, "out", null, null], [0.35, "out", Vector3(0.24, -0.02, -0.48), Vector3(15, 0, -10)],
		[0.55, "in", Vector3(0.18, -0.24, -0.60), Vector3(-70, 0, 15)], [1.0, "inout", null, null]]},
	&"drink": {"l": [[0.0, "out", null, null], [0.35, "out", Vector3(-0.10, -0.19, -0.36), Vector3(0, -10, -20), &"agarre"],
		[0.60, "inout", Vector3(-0.05, -0.12, -0.30), Vector3(65, -10, -30), &"agarre"], [0.78, "inout", Vector3(-0.05, -0.11, -0.30), Vector3(80, -10, -30), &"agarre"], [1.0, "inout", null, null]]},
	&"pickup": {"add": true, "l": [[0.0, "out", Vector3.ZERO, Vector3.ZERO], [0.45, "out", Vector3(0.14, 0.16, -0.18), Vector3(-25, -20, 0), &"abierta"], [1.0, "inout", Vector3.ZERO, Vector3.ZERO]]},
	&"equip": {"add": true, "r": [[0.0, "out", Vector3(0.05, -0.36, 0.06), Vector3(-45, 0, 25)], [0.8, "back", Vector3(0, 0.012, 0), Vector3(4, 0, -2)], [1.0, "inout", Vector3.ZERO, Vector3.ZERO]],
		"l": [[0.0, "out", Vector3(-0.05, -0.36, 0.06), Vector3(-45, 0, -25)], [0.8, "back", Vector3(0, 0.012, 0), Vector3(4, 0, 2)], [1.0, "inout", Vector3.ZERO, Vector3.ZERO]]},
	&"unequip": {"add": true, "hold": true, "r": [[0.0, "out", Vector3.ZERO, Vector3.ZERO], [1.0, "in", Vector3(0.05, -0.36, 0.06), Vector3(-45, 0, 25)]],
		"l": [[0.0, "out", Vector3.ZERO, Vector3.ZERO], [1.0, "in", Vector3(-0.05, -0.36, 0.06), Vector3(-45, 0, -25)]]},
}

## Flexión por articulación en grados: [índice, medio, anular, meñique, pulgar].
const FINGERS := {
	&"relajada": [[18, 28, 18], [24, 34, 22], [30, 40, 26], [36, 44, 30], [10, 20, 15]],
	&"agarre": [[38, 82, 62], [42, 86, 62], [44, 86, 62], [46, 86, 62], [30, 40, 35]],
	&"punio": [[58, 92, 70], [60, 94, 70], [62, 94, 70], [64, 94, 70], [40, 55, 45]],
	&"abierta": [[-4, 2, 2], [-2, 2, 2], [0, 4, 4], [2, 6, 6], [-10, 0, 0]],
	&"conjuro": [[4, 20, 30], [22, 40, 40], [38, 55, 45], [14, 24, 24], [0, 20, 20]],
	&"cuerda": [[5, 70, 70], [5, 72, 70], [10, 74, 70], [50, 80, 60], [30, 40, 30]],
	&"varita": [[10, 22, 18], [46, 80, 60], [52, 84, 62], [56, 86, 62], [25, 35, 25]],
	&"escudo": [[50, 80, 55], [52, 82, 55], [54, 82, 55], [56, 82, 55], [35, 45, 35]],
	&"garra": [[2, 62, 55], [4, 66, 55], [6, 68, 55], [8, 70, 55], [0, 40, 40]],
	&"apunta": [[0, 2, 2], [60, 94, 70], [62, 94, 70], [64, 94, 70], [20, 35, 30]],
	&"canto": [[2, 4, 4], [2, 4, 4], [2, 4, 4], [2, 4, 4], [30, 30, 20]],
	&"sello": [[0, 4, 4], [0, 4, 4], [60, 94, 70], [64, 94, 70], [35, 45, 35]],
}

## Poses que el GLB no trae: por dedo (índice..pulgar), [de, hacia, peso nudillo, medio, punta].
const MEZCLAS := {
	&"garra": [["abierta", "punio", 0.05, 0.7, 0.8], ["abierta", "punio", 0.05, 0.7, 0.8], ["abierta", "punio", 0.1, 0.7, 0.8], ["abierta", "punio", 0.15, 0.7, 0.8], ["abierta", "punio", 0.2, 0.7, 0.8]],
	&"apunta": [["abierta", "punio", 0.0, 0.0, 0.0], ["punio", "punio", 0.0, 0.0, 0.0], ["punio", "punio", 0.0, 0.0, 0.0], ["punio", "punio", 0.0, 0.0, 0.0], ["relajada", "punio", 0.5, 0.5, 0.5]],
	&"canto": [["abierta", "relajada", 0.3, 0.2, 0.2], ["abierta", "relajada", 0.2, 0.1, 0.1], ["abierta", "relajada", 0.1, 0.1, 0.1], ["abierta", "relajada", 0.0, 0.0, 0.0], ["relajada", "punio", 0.6, 0.5, 0.4]],
	&"sello": [["abierta", "relajada", 0.3, 0.2, 0.2], ["abierta", "relajada", 0.2, 0.1, 0.1], ["punio", "punio", 0.0, 0.0, 0.0], ["punio", "punio", 0.0, 0.0, 0.0], ["relajada", "punio", 0.7, 0.7, 0.7]],
}

## Temblor de la carga por elemento: (metros, rad/s). Crece con lo cargado.
const TEMBLOR := {&"fuego": Vector2(0.007, 31.0), &"hielo": Vector2(0.0015, 60.0), &"electricidad": Vector2(0.009, 73.0),
	&"oscuridad": Vector2(0.011, 13.0), &"arcano": Vector2(0.008, 7.0), &"gravedad": Vector2(0.012, 3.5)}

## Segunda variante de un gesto (se alternan): la mano sale un poco más alta, abierta y ladeada al revés.
static func variante(keys: Array) -> Array:
	return keys.map(func(k: Array) -> Array:
		if k[2] == null:
			return k
		var out := k.duplicate()
		out[2] += Vector3(-0.025, 0.045, 0.0)
		out[3] += Vector3(-6, -6, -28)
		return out)

static func ease_curve(kind: String, t: float) -> float:
	match kind:
		"in": return t * t * t
		"out": return 1.0 - pow(1.0 - t, 3.0)
		"back": return 1.0 + 2.2 * pow(t - 1.0, 3.0) + 1.2 * pow(t - 1.0, 2.0)
	return t * t * (3.0 - 2.0 * t)

## Devuelve [posición, Quaternion, dedos] del clip en t. base = [posición, rotación, dedos].
static func sample(keys: Array, t: float, base: Array, additive: bool) -> Array:
	var i := 0
	while i < keys.size() - 2 and t > float(keys[i + 1][0]):
		i += 1
	var a: Array = keys[i]
	var b: Array = keys[i + 1]
	var w := ease_curve(b[1], clampf(inverse_lerp(a[0], b[0], t), 0.0, 1.0))
	var pa := _pos(a, base, additive)
	var pb := _pos(b, base, additive)
	var pre := _pos(keys[maxi(i - 1, 0)], base, additive)
	var post := _pos(keys[mini(i + 2, keys.size() - 1)], base, additive)
	# Curva por los puntos vecinos: arcos en vez de segmentos rectos.
	var pos := pa.cubic_interpolate(pb, pre, post, w)
	var rot := _rot(a, base, additive).slerp(_rot(b, base, additive), w)
	var near: Array = b if w > 0.5 else a
	return [pos, rot, near[4] if near.size() > 4 else base[2]]

static func _pos(key: Array, base: Array, additive: bool) -> Vector3:
	if key[2] == null:
		return base[0]
	return base[0] + key[2] if additive else key[2]

static func _rot(key: Array, base: Array, additive: bool) -> Quaternion:
	var deg: Vector3 = base[1] if key[3] == null else (base[1] + key[3] if additive else key[3])
	return Quaternion.from_euler(deg * (PI / 180.0))
