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
	&"spell_charge": {"hold": true, "l": [[0.0, "out", null, null], [0.45, "out", Vector3(-0.20, -0.17, -0.50), Vector3(55, 55, -10), &"conjuro"],
		[1.0, "out", Vector3(-0.17, -0.14, -0.46), Vector3(65, 65, -5), &"conjuro"]]},
	&"spell_cast_throw": {"l": [[0.0, "out", null, null], [0.20, "out", Vector3(-0.30, -0.12, -0.36), Vector3(20, 20, -30), &"punio"],
		[0.36, "in", Vector3(-0.11, -0.13, -0.62), Vector3(70, 90, 0), &"abierta"], [0.60, "out", Vector3(-0.12, -0.16, -0.60), Vector3(55, 90, 5), &"abierta"], [1.0, "inout", null, null]]},
	&"spell_cast_beam": {"l": [[0.0, "out", null, null], [0.28, "back", Vector3(-0.11, -0.12, -0.60), Vector3(75, 90, 0), &"abierta"],
		[0.72, "inout", Vector3(-0.11, -0.13, -0.58), Vector3(72, 90, 4), &"abierta"], [1.0, "inout", null, null]]},
	&"spell_cast_ground": {"l": [[0.0, "out", null, null], [0.24, "out", Vector3(-0.22, 0.03, -0.50), Vector3(100, 50, 0), &"conjuro"],
		[0.42, "in", Vector3(-0.14, -0.30, -0.56), Vector3(0, 30, -70), &"abierta"], [0.65, "out", Vector3(-0.14, -0.31, -0.55), Vector3(0, 30, -70), &"abierta"], [1.0, "inout", null, null]]},
	&"spell_cast_shield": {"l": [[0.0, "out", null, null], [0.28, "back", Vector3(-0.05, -0.14, -0.50), Vector3(30, 90, -55), &"escudo"],
		[0.70, "inout", Vector3(-0.06, -0.15, -0.51), Vector3(30, 90, -52), &"escudo"], [1.0, "inout", null, null]]},
	&"ultimate": {"l": [[0.0, "out", null, null], [0.35, "out", Vector3(-0.22, -0.02, -0.48), Vector3(90, 70, 20), &"conjuro"],
		[0.55, "in", Vector3(-0.12, -0.18, -0.60), Vector3(60, 90, 0), &"abierta"], [1.0, "inout", null, null]],
		"r": [[0.0, "out", null, null], [0.35, "out", Vector3(0.24, -0.02, -0.48), Vector3(15, 0, -10)],
		[0.55, "in", Vector3(0.18, -0.24, -0.60), Vector3(-70, 0, 15)], [1.0, "inout", null, null]]},
	&"drink": {"l": [[0.0, "out", null, null], [0.35, "out", Vector3(-0.10, -0.19, -0.36), Vector3(0, -10, -20), &"agarre"],
		[0.60, "inout", Vector3(-0.05, -0.12, -0.30), Vector3(65, -10, -30), &"agarre"], [0.78, "inout", Vector3(-0.05, -0.11, -0.30), Vector3(80, -10, -30), &"agarre"], [1.0, "inout", null, null]]},
	&"pickup": {"add": true, "l": [[0.0, "out", Vector3.ZERO, Vector3.ZERO], [0.45, "out", Vector3(0.14, -0.02, -0.16), Vector3(-25, -20, 0), &"abierta"], [1.0, "inout", Vector3.ZERO, Vector3.ZERO]]},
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
}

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
