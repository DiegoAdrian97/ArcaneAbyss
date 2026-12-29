class_name ViewmodelPoses
extends RefCounted

# Desplazamiento lateral hacia el centro, altura y extensión de cada gesto.
const STROKES := {
	"seed": Vector3(0.14,-0.09,0.64), "bloom": Vector3(0.2,0.04,0.48),
	"bark": Vector3(0.24,-0.08,0.42), "grove": Vector3(0.15,-0.28,0.6), "roar": Vector3(-0.04,0.03,0.56),
	"slash": Vector3(0.34, -0.12, 0.62), "quake": Vector3(0.19, -0.34, 0.64),
	"guard": Vector3(0.22, -0.03, 0.48), "stun": Vector3(0.12, -0.22, 0.69),
	"ring": Vector3(0.41, -0.02, 0.57), "cut": Vector3(0.25, -0.16, 0.68),
	"ricochet": Vector3(0.30, -0.04, 0.64), "fang": Vector3(0.11, 0.02, 0.69),
	"toxin": Vector3(0.17, -0.09, 0.61), "execute": Vector3(0.28, -0.26, 0.65),
	"star": Vector3(0.31, -0.12, 0.62), "veil": Vector3(0.26, 0.02, 0.42),
	"bomb": Vector3(0.1, 0.04, 0.63), "ambush": Vector3(0.18, -0.06, 0.71),
	"trap": Vector3(0.09, -0.33, 0.60), "orb": Vector3(0.18, -0.1, 0.65),
	"chain": Vector3(0.26, -0.06, 0.67), "ward": Vector3(0.12, 0.03, 0.51),
	"stream": Vector3(0.15, -0.12, 0.70), "nova": Vector3(-0.04, 0.07, 0.57),
	"pulse": Vector3(0.14, -0.08, 0.69), "mind": Vector3(0.12, 0.09, 0.52),
	"echo": Vector3(0.26, 0.01, 0.56), "mindguard": Vector3(0.22, 0.06, 0.44),
	"collapse": Vector3(0.24, -0.24, 0.47)
}
static var gestures := {}
## Cuatro preparaciones bien distintas [mano, muñeca]: por arriba, al costado, desde abajo y cruzada al pecho.
## Dos técnicas vecinas de una clase nunca caen en la misma.
const VARIANTS := [
	[Vector3(-0.04, 0.16, 0.02), Vector3(48, 0, 0)], [Vector3(0.14, 0.02, 0.0), Vector3(0, 46, 24)],
	[Vector3(-0.02, -0.12, -0.06), Vector3(-42, -12, 0)], [Vector3(-0.3, 0.06, 0.06), Vector3(14, -30, -58)]]

static func variant_of(idx: int) -> int:
	return posmod(idx, VARIANTS.size())

static func lookup(clip: StringName) -> Dictionary:
	return gestures.get(clip, CLIPS.get(clip, {}))

static func gesture(s: SpellSpec, charging := false) -> StringName:
	var prefix := "spell_charge_" if charging else "cast_"
	var own := Firma.gesto(s)
	if not own.is_empty():
		return _firma(s, own, prefix, charging)
	if not STROKES.has(s.technique):
		return StringName(prefix + String(s.element) if charging else CombatController.CAST_CLIPS % [s.element, s.form])
	var clip := StringName(prefix + String(s.element) + "_" + String(s.key))
	if gestures.has(clip):
		return clip
	var blade := s.technique in ["slash","quake","stun","ring","cut","fang","execute","ambush"]
	var side := 1.0 if blade or s.role == "Ninja" else -1.0
	var path: Vector3 = STROKES[s.technique]
	var idx := int(String(s.key).get_slice("_", 2))
	var tilt := (idx % 6 - 2.5) * 5.0 + floorf(idx / 6.0) * 0.8
	var heavy := s.technique in ["quake", "stun", "execute", "nova", "collapse", "ring", "trap"]
	var high := s.technique in ["quake","stun","execute","bomb","collapse"]
	var start := Vector3(side * 0.32, 0.06 if high else -0.26, -0.38)
	var end := Vector3(side * (0.29 - path.x), path.y + tilt * 0.002, -path.z)
	var wind := Vector3(28 if high else -12, side * 20, side * (32 + tilt))
	var strike := Vector3(-64 if blade else 14, -side * path.x * 85, side * (tilt - 24))
	var grip := &"agarre" if blade else (&"apunta" if s.form == &"rayo" else &"abierta")
	var keys := [[0.0, "out", null, null]]
	if charging:
		keys.append([1.0, "out", start, wind, grip])
	else:
		keys.append([0.12, "inout", start, wind, grip])
		keys.append([0.36 if heavy else 0.28, "out", end, strike, grip])
		keys.append([0.63, "inout", end + Vector3(-side * 0.035, -0.035, 0.055), strike * 0.8, grip])
		keys.append([1.0, "inout", null, null])
	var v: Array = VARIANTS[variant_of(idx)]
	start += Vector3(side * (v[0] as Vector3).x, (v[0] as Vector3).y, (v[0] as Vector3).z)
	wind += Vector3((v[1] as Vector3).x, side * (v[1] as Vector3).y, side * (v[1] as Vector3).z)
	keys[keys.size() - 1][2] = start if charging else null
	keys[keys.size() - 1][3] = wind if charging else null
	if not charging:
		keys[1][2] = start
		keys[1][3] = wind
	gestures[clip] = {"hold": charging}
	gestures[clip]["r" if side > 0 else "l"] = keys
	return clip
## Gesto propio de una técnica con firma (Firma.armar_gesto).
static func _firma(s: SpellSpec, own: Dictionary, prefix: String, charging: bool) -> StringName:
	var clip := StringName("%sfirma_%s" % [prefix, s.key])
	if not gestures.has(clip):
		var keys: Array = own["carga" if charging else "golpe"]
		var other := Firma.espejar(keys)
		var data := {"hold": charging, "firma": true, "contacto": own.contacto}
		match own.lado:
			"l": data.l = other
			"ambas", "pie":
				data.r = keys
				data.l = other
				data.dos = true
			"escudo":
				data.l = other
				data.sin_escudo = keys
			_: data.r = keys
		data.lib = StringName(Firma.clip(s) + ("__carga" if charging else ""))
		gestures[clip] = data
	# La maestría y la especialización agrandan el gesto y apuran la recuperación; el contacto no se mueve.
	var rama := 1.0 if s.path != "" else 0.0
	gestures[clip].amp = 1.0 + 0.035 * s.mastery + 0.04 * rama
	gestures[clip].vel = 1.0 + 0.08 * s.mastery + 0.06 * rama
	return clip

## Tablas de animación en espacio de cámara (x derecha, y arriba, -z adelante).
## Mano: +Y es el eje del arma, -Z el filo/nudillos. Rotaciones en grados.
## Clave de clip: [t 0..1, curva, posición, rotación, dedos?]. Posición null = pose base del arma.
## "add": las claves son desplazamientos sobre la base. "hold": se queda en la última clave.

## Base por arma: [posición, rotación, dedos].
const BASE := {
	&"": {"r": [Vector3(0.215, -0.245, -0.47), Vector3(20, 14, 28), &"suelta"], "l": [Vector3(-0.215, -0.245, -0.47), Vector3(20, -14, -28), &"suelta"]},
	&"espada": {"r": [Vector3(0.27, -0.20, -0.55), Vector3(-28, 8, 20), &"agarre"], "l": [Vector3(-0.30, -0.40, -0.44), Vector3(10, -20, -20), &"relajada"]},
	&"baston": {"r": [Vector3(0.31, -0.29, -0.54), Vector3(-16, 0, 7), &"agarre"], "l": [Vector3(-0.29, -0.37, -0.46), Vector3(20, -20, -25), &"relajada"]},
	&"varita": {"r": [Vector3(0.22, -0.22, -0.46), Vector3(-62, 14, 6), &"varita"], "l": [Vector3(-0.29, -0.37, -0.46), Vector3(20, -20, -25), &"relajada"]},
	&"arco": {"r": [Vector3(0.22, -0.34, -0.40), Vector3(0, 0, 20), &"relajada"], "l": [Vector3(-0.19, -0.23, -0.56), Vector3(-6, 0, -22), &"agarre"]},
}
## Guardia propia de cada clase, sumada a la base. r/l: [metros, grados, dedos]; l solo si la mano está libre.
## weight: cuánto pesa el arma al atrasarse; sway/bob: cuánto se mueve; breath: [rad/s, metros]; float: palmas que flotan.
const STANCE := {
	"Guerrero": {"r": [Vector3(0.015, -0.05, 0.02), Vector3(10, 0, 12)], "l": [Vector3(0.0, -0.02, 0.02), Vector3(8, 0, 0)], "weight": 1.5, "sway": 0.8, "bob": 1.15, "breath": Vector2(1.2, 0.005), "float": 0.0},
	"Asesino": {"r": [Vector3(-0.03, -0.055, -0.02), Vector3(-34, 8, 14)], "l": [Vector3(0.03, -0.035, -0.02), Vector3(-34, -8, -14)], "weight": 0.7, "sway": 1.0, "bob": 0.8, "breath": Vector2(1.8, 0.003), "float": 0.0},
	"Ninja": {"r": [Vector3(-0.14, 0.015, -0.04), Vector3(-16, -6, -22)], "l": [Vector3(0.13, 0.11, -0.06), Vector3(-10, 8, 0), &"agarre"], "weight": 0.8, "sway": 0.25, "bob": 0.35, "breath": Vector2(1.1, 0.0015), "float": 0.0},
	"Arcano": {"r": [Vector3(0.0, 0.025, 0.0), Vector3(-6, 0, -4)], "l": [Vector3(0.05, 0.19, -0.07), Vector3(24, 24, 58), &"abierta"], "weight": 1.1, "sway": 0.6, "bob": 0.7, "breath": Vector2(1.0, 0.004), "float": 0.004},
	"Mentalista": {"r": [Vector3(-0.02, 0.045, 0.0), Vector3(6, 0, -6), &"relajada"], "l": [Vector3(0.05, 0.17, -0.06), Vector3(30, 22, 44), &"abierta"], "weight": 0.8, "sway": 0.7, "bob": 0.3, "breath": Vector2(1.4, 0.004), "float": 0.016},
	"Druida": {"r": [Vector3(0.02, -0.01, 0.0), Vector3(4, 0, 8)], "l": [Vector3(0.02, 0.11, -0.04), Vector3(16, 10, 22), &"garra"], "weight": 1.2, "sway": 1.8, "bob": 1.35, "breath": Vector2(0.9, 0.009), "float": 0.0},
}
const NO_STANCE := {"r": [Vector3.ZERO, Vector3.ZERO], "l": [Vector3.ZERO, Vector3.ZERO], "weight": 1.0, "sway": 1.0, "bob": 1.0, "breath": Vector2(1.6, 0.0035), "float": 0.0}
## Cuánto pesa cada arma en la mano (atraso, retroceso y pausa de impacto).
const WEIGHT := {&"daga": 0.6, &"katana": 0.9, &"espada": 1.0, &"mandoble": 1.8, &"baston": 1.3, &"varita": 0.6, &"arco": 1.0}

const SHIELD := [Vector3(-0.34, -0.33, -0.54), Vector3(0, 32, -6), &"escudo"]

## La mano que no pega, mientras tanto, cubre la cara.
const GUARDIA_R := [[0, "out", null, null, &"punio"], [0.3, "out", Vector3(0.16, -0.2, -0.42), Vector3(34, 14, 24), &"punio"], [0.62, "inout", Vector3(0.16, -0.2, -0.42), Vector3(34, 14, 24), &"punio"], [1, "inout", null, null, &"suelta"]]
const GUARDIA_L := [[0, "out", null, null, &"punio"], [0.3, "out", Vector3(-0.16, -0.2, -0.42), Vector3(34, -14, -24), &"punio"], [0.62, "inout", Vector3(-0.16, -0.2, -0.42), Vector3(34, -14, -24), &"punio"], [1, "inout", null, null, &"suelta"]]
## Lo que cambia sin nada en las manos.
const A_MANO := {&"heavy_charge": &"punch_charge", &"heavy_release": &"punch_heavy", &"guard": &"guard_fists", &"parry": &"parry_fists"}

const CLIPS := {
	&"slash_1": {"r": [[0.0, "out", null, null], [0.22, "out", Vector3(0.44, -0.07, -0.44), Vector3(8, -30, -62)],
		[0.30, "inout", Vector3(0.46, -0.06, -0.43), Vector3(12, -34, -68)], [0.42, "in", Vector3(0.08, -0.14, -0.66), Vector3(-76, -5, -20)],
		[0.55, "out", Vector3(-0.30, -0.26, -0.48), Vector3(-90, 62, 40)], [0.68, "out", Vector3(-0.38, -0.31, -0.42), Vector3(-94, 80, 60)], [1.0, "inout", null, null]]},
	&"dual_cut": {"l": [[0.0, "out", null, null], [0.2, "out", Vector3(-0.40,-0.16,-0.40), Vector3(-20,55,-32)],
		[0.48, "inout", Vector3(-0.04,-0.14,-0.72), Vector3(-76,12,-50)], [0.67, "out", Vector3(0.14,-0.22,-0.57), Vector3(-55,-45,-40)], [1.0, "inout", null, null]]},
	&"slash_2": {"r": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.24, -0.24, -0.46), Vector3(-30, 52, 76)],
		[0.30, "inout", Vector3(-0.27, -0.25, -0.44), Vector3(-30, 56, 82)], [0.42, "in", Vector3(0.08, -0.14, -0.66), Vector3(-80, 5, 25)],
		[0.55, "out", Vector3(0.45, -0.08, -0.50), Vector3(-72, -62, -40)], [0.68, "out", Vector3(0.50, -0.06, -0.44), Vector3(-60, -76, -60)], [1.0, "inout", null, null]]},
	&"slash_3": {"r": [[0.0, "out", null, null], [0.24, "out", Vector3(0.20, 0.08, -0.42), Vector3(40, 6, 4)],
		[0.34, "inout", Vector3(0.20, 0.11, -0.40), Vector3(52, 6, 4)], [0.45, "in", Vector3(0.11, -0.05, -0.68), Vector3(-55, 4, 6)],
		[0.57, "out", Vector3(0.05, -0.33, -0.55), Vector3(-112, 6, 4)], [0.72, "out", Vector3(0.05, -0.38, -0.48), Vector3(-122, 8, 2)], [1.0, "inout", null, null]]},
	&"heavy_charge": {"hold": true, "r": [[0.0, "out", null, null], [0.55, "out", Vector3(0.38, -0.05, -0.42), Vector3(8, -30, -52)],
		[1.0, "out", Vector3(0.41, -0.02, -0.40), Vector3(20, -38, -66)]]},
	&"heavy_release": {"r": [[0.0, "out", Vector3(0.41, -0.02, -0.40), Vector3(20, -38, -66)], [0.13, "out", Vector3(0.43, 0.01, -0.38), Vector3(28, -44, -74)],
		[0.24, "in", Vector3(0.10, -0.12, -0.62), Vector3(-80, -8, -10)], [0.37, "out", Vector3(-0.30, -0.28, -0.46), Vector3(-92, 70, 45)],
		[0.58, "out", Vector3(-0.34, -0.33, -0.42), Vector3(-98, 88, 70)], [1.0, "inout", null, null]]},
	# A mano limpia pegan los dos lados: uno sale derecho desde el hombro y el otro cubre.
	&"punch_1": {"r": [[0, "out", null, null, &"punio"], [0.2, "out", Vector3(0.23, -0.21, -0.36), Vector3(16, 14, 34), &"punio"], [0.42, "in", Vector3(0.06, -0.105, -0.69), Vector3(32, -18, 72), &"punio"], [0.52, "out", Vector3(0.065, -0.11, -0.675), Vector3(31, -17, 70), &"punio"], [1, "inout", null, null, &"suelta"]],
		"l": GUARDIA_L},
	&"punch_2": {"l": [[0, "out", null, null, &"punio"], [0.2, "out", Vector3(-0.23, -0.21, -0.36), Vector3(16, -14, -34), &"punio"], [0.42, "in", Vector3(-0.06, -0.105, -0.69), Vector3(32, 18, -72), &"punio"], [0.52, "out", Vector3(-0.065, -0.11, -0.675), Vector3(31, 17, -70), &"punio"], [1, "inout", null, null, &"suelta"]],
		"r": GUARDIA_R},
	&"punch_3": {"r": [[0, "out", null, null, &"punio"], [0.27, "out", Vector3(0.31, -0.2, -0.38), Vector3(10, 10, 46), &"punio"], [0.46, "in", Vector3(0.04, -0.09, -0.6), Vector3(30, 8, 70), &"punio"], [0.62, "out", Vector3(-0.07, -0.12, -0.55), Vector3(28, 24, 68), &"punio"], [1, "inout", null, null, &"suelta"]],
		"l": GUARDIA_L},
	&"punch_charge": {"hold": true, "r": [[0, "out", null, null, &"punio"], [0.55, "out", Vector3(0.26, -0.2, -0.35), Vector3(18, 12, 38), &"punio"], [1, "out", Vector3(0.28, -0.19, -0.31), Vector3(20, 10, 42), &"punio"]],
		"l": [[0, "out", null, null, &"punio"], [0.5, "out", Vector3(-0.12, -0.16, -0.5), Vector3(36, -16, -24), &"punio"], [1, "out", Vector3(-0.11, -0.15, -0.51), Vector3(38, -16, -24), &"punio"]]},
	&"punch_heavy": {"r": [[0, "out", Vector3(0.28, -0.19, -0.31), Vector3(20, 10, 42), &"punio"], [0.12, "out", Vector3(0.29, -0.19, -0.29), Vector3(20, 8, 44), &"punio"], [0.28, "in", Vector3(0.03, -0.085, -0.72), Vector3(32, -16, 74), &"punio"], [0.46, "out", Vector3(0.04, -0.1, -0.7), Vector3(31, -15, 72), &"punio"], [1, "inout", null, null, &"suelta"]],
		"l": GUARDIA_L},
	&"guard_fists": {"hold": true, "r": [[0, "out", null, null, &"punio"], [1, "back", Vector3(0.09, -0.12, -0.42), Vector3(62, 16, 10), &"punio"]],
		"l": [[0, "out", null, null, &"punio"], [1, "back", Vector3(-0.09, -0.12, -0.42), Vector3(62, -16, -10), &"punio"]]},
	&"parry_fists": {"r": [[0, "out", Vector3(0.09, -0.12, -0.42), Vector3(62, 16, 10), &"punio"], [0.28, "out", Vector3(0.05, -0.085, -0.54), Vector3(50, 22, 20), &"punio"], [1, "inout", Vector3(0.09, -0.12, -0.42), Vector3(62, 16, 10), &"punio"]],
		"l": [[0, "out", Vector3(-0.09, -0.12, -0.42), Vector3(62, -16, -10), &"punio"], [1, "inout", Vector3(-0.09, -0.12, -0.42), Vector3(62, -16, -10), &"punio"]]},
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
		"l": [[0.0, "out", null, null], [0.4, "out", Vector3(-0.15, -0.16, -0.54), Vector3(40, 50, 160), &"conjuro"],
		[1.0, "out", Vector3(-0.11, -0.13, -0.52), Vector3(50, 60, 165), &"conjuro"]]},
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
	&"spell_charge_fuego": {"hold": true, "l": [[0.0, "inout", null, null], [0.55, "inout", Vector3(-0.27, -0.22, -0.5), Vector3(24, -8, 23), &"garra"],
		[1.0, "inout", Vector3(-0.25, -0.10, -0.46), Vector3(32, -12, 52), &"punio"]]},
	&"spell_charge_hielo": {"hold": true, "l": [[0.0, "inout", null, null], [0.55, "inout", Vector3(-0.24, -0.17, -0.52), Vector3(21, -12, 8), &"canto"],
		[1.0, "inout", Vector3(-0.21, -0.08, -0.48), Vector3(35, -16, 22), &"canto"]]},
	&"spell_charge_electricidad": {"hold": true, "l": [[0.0, "inout", null, null], [0.55, "inout", Vector3(-0.23, -0.15, -0.52), Vector3(22, -12, 16), &"garra"],
		[1.0, "inout", Vector3(-0.21, -0.08, -0.5), Vector3(20, -16, 31), &"apunta"]]},
	&"spell_charge_oscuridad": {"hold": true, "l": [[0.0, "inout", null, null], [0.55, "inout", Vector3(-0.21, -0.24, -0.54), Vector3(18, -7, 32), &"conjuro"],
		[1.0, "inout", Vector3(-0.18, -0.16, -0.46), Vector3(29, -17, 61), &"garra"]]},
	&"spell_charge_arcano": {"hold": true, "l": [[0.0, "inout", null, null], [0.55, "inout", Vector3(-0.22, -0.15, -0.54), Vector3(24, -8, 20), &"conjuro"],
		[1.0, "inout", Vector3(-0.17, -0.09, -0.5), Vector3(31, -17, 43), &"sello"]]},
	&"spell_charge_gravedad": {"hold": true, "l": [[0.0, "inout", null, null], [0.55, "inout", Vector3(-0.24, -0.24, -0.52), Vector3(14, -8, 38), &"abierta"],
		[1.0, "inout", Vector3(-0.2, -0.31, -0.48), Vector3(15, -13, 68), &"garra"]]},
	&"spell_cast_throw": {"l": [[0.0, "out", null, null], [0.20, "out", Vector3(-0.30, -0.12, -0.36), Vector3(20, 20, 150), &"punio"],
		[0.36, "in", Vector3(-0.13, -0.06, -0.62), Vector3(95, -75, 180), &"abierta"], [0.60, "out", Vector3(-0.13, -0.09, -0.60), Vector3(80, -75, -170), &"abierta"], [1.0, "inout", null, null]]},
	# Un gesto por elemento y forma: cast_<elemento>_<forma>.
	&"cast_fuego_proyectil": {"l": [[0.0, "out", null, null], [0.18, "out", Vector3(-0.37, -0.03, -0.38), Vector3(37, 6, 38), &"punio"],
		[0.32, "in", Vector3(-0.13, -0.04, -0.66), Vector3(27, -18, 15), &"abierta"],
		[0.62, "out", Vector3(-0.12, -0.10, -0.64), Vector3(19, -16, 10), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_fuego_rayo": {"l": [[0.0, "out", null, null], [0.16, "out", Vector3(-0.34, -0.2, -0.36), Vector3(22, 6, 41), &"punio"],
		[0.3, "in", Vector3(-0.13, -0.07, -0.68), Vector3(26, -20, 13), &"garra"],
		[0.72, "inout", Vector3(-0.15, -0.09, -0.61), Vector3(23, -18, 11), &"garra"],
		[1.0, "inout", null, null]]},
	&"cast_fuego_area": {"l": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.22, -0.4, -0.56), Vector3(8, -5, 55), &"punio"],
		[0.4, "in", Vector3(-0.23, 0.03, -0.54), Vector3(32, -16, 64), &"abierta"],
		[0.64, "out", Vector3(-0.24, 0.06, -0.52), Vector3(40, -17, 67), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_fuego_escudo": {"l": [[0.0, "out", null, null], [0.2, "out", Vector3(-0.08, -0.08, -0.5), Vector3(26, -18, 27), &"punio"],
		[0.38, "back", Vector3(-0.19, -0.02, -0.58), Vector3(42, -8, 12), &"abierta"],
		[0.72, "inout", Vector3(-0.21, -0.04, -0.57), Vector3(38, -7, 10), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_hielo_proyectil": {"l": [[0.0, "out", null, null], [0.24, "inout", Vector3(-0.4, -0.09, -0.48), Vector3(14, 5, 24), &"canto"],
		[0.34, "in", Vector3(-0.11, -0.13, -0.63), Vector3(7, -19, 5), &"canto"],
		[0.72, "inout", Vector3(-0.11, -0.13, -0.63), Vector3(6, -18, 4), &"canto"],
		[1.0, "inout", null, null]]},
	&"cast_hielo_rayo": {"l": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.28, -0.17, -0.36), Vector3(9, -14, 52), &"canto"],
		[0.32, "in", Vector3(-0.13, -0.11, -0.7), Vector3(8, -16, 44), &"canto"],
		[0.76, "inout", Vector3(-0.13, -0.11, -0.7), Vector3(7, -16, 42), &"canto"],
		[1.0, "inout", null, null]]},
	&"cast_hielo_area": {"l": [[0.0, "out", null, null], [0.24, "out", Vector3(-0.23, 0.07, -0.5), Vector3(42, -10, 18), &"canto"],
		[0.36, "in", Vector3(-0.16, -0.31, -0.6), Vector3(-17, -13, 8), &"canto"],
		[0.7, "inout", Vector3(-0.16, -0.31, -0.6), Vector3(-14, -14, 9), &"canto"],
		[1.0, "inout", null, null]]},
	&"cast_hielo_escudo": {"l": [[0.0, "out", null, null], [0.2, "out", Vector3(-0.34, -0.16, -0.5), Vector3(42, -8, 14), &"canto"],
		[0.34, "in", Vector3(-0.09, -0.13, -0.52), Vector3(33, -10, 22), &"canto"],
		[0.74, "inout", Vector3(-0.09, -0.13, -0.52), Vector3(32, -10, 22), &"canto"],
		[1.0, "inout", null, null]]},
	&"cast_electricidad_proyectil": {"l": [[0.0, "out", null, null], [0.16, "out", Vector3(-0.27, -0.15, -0.42), Vector3(24, 6, 29), &"cuerda"],
		[0.28, "in", Vector3(-0.13, -0.14, -0.68), Vector3(9, -14, 9), &"apunta"],
		[0.38, "out", Vector3(-0.17, -0.05, -0.5), Vector3(25, -9, 17), &"apunta"],
		[0.5, "in", Vector3(-0.14, -0.14, -0.63), Vector3(8, -14, 8), &"apunta"],
		[0.62, "out", Vector3(-0.17, -0.1, -0.55), Vector3(17, -12, 14), &"apunta"],
		[1.0, "inout", null, null]]},
	&"cast_electricidad_rayo": {"l": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.14, -0.12, -0.68), Vector3(8, -13, 9), &"apunta"],
		[0.34, "out", Vector3(-0.17, -0.1, -0.62), Vector3(13, -9, 20), &"apunta"],
		[0.46, "out", Vector3(-0.13, -0.14, -0.67), Vector3(4, -16, 3), &"apunta"],
		[0.58, "out", Vector3(-0.18, -0.11, -0.61), Vector3(12, -9, 17), &"apunta"],
		[0.72, "out", Vector3(-0.14, -0.13, -0.66), Vector3(6, -14, 8), &"apunta"],
		[1.0, "inout", null, null]]},
	&"cast_electricidad_area": {"l": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.25, 0.05, -0.5), Vector3(44, -3, 25), &"apunta"],
		[0.34, "in", Vector3(-0.15, -0.23, -0.62), Vector3(-16, -9, 12), &"apunta"],
		[0.44, "out", Vector3(-0.18, -0.16, -0.55), Vector3(-6, -8, 17), &"apunta"],
		[0.56, "in", Vector3(-0.15, -0.24, -0.62), Vector3(-18, -12, 11), &"apunta"],
		[1.0, "inout", null, null]]},
	&"cast_electricidad_escudo": {"l": [[0.0, "out", null, null], [0.2, "back", Vector3(-0.12, -0.05, -0.56), Vector3(39, -14, 13), &"abierta"],
		[0.34, "out", Vector3(-0.16, -0.04, -0.54), Vector3(32, -9, 23), &"garra"],
		[0.48, "out", Vector3(-0.11, -0.06, -0.57), Vector3(43, -17, 8), &"abierta"],
		[0.62, "out", Vector3(-0.15, -0.04, -0.55), Vector3(33, -10, 21), &"garra"],
		[0.76, "out", Vector3(-0.12, -0.05, -0.56), Vector3(38, -14, 13), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_oscuridad_proyectil": {"l": [[0.0, "out", null, null], [0.18, "out", Vector3(-0.15, -0.19, -0.68), Vector3(14, -10, 56), &"garra"],
		[0.36, "in", Vector3(-0.32, -0.21, -0.4), Vector3(26, -12, 39), &"garra"],
		[0.56, "out", Vector3(-0.13, -0.11, -0.64), Vector3(22, -15, 30), &"garra"],
		[1.0, "inout", null, null]]},
	&"cast_oscuridad_rayo": {"l": [[0.0, "out", null, null], [0.28, "out", Vector3(-0.13, -0.12, -0.65), Vector3(23, -4, 42), &"garra"],
		[0.52, "inout", Vector3(-0.19, -0.17, -0.5), Vector3(18, -12, 55), &"garra"],
		[0.76, "inout", Vector3(-0.13, -0.13, -0.58), Vector3(26, -13, 39), &"garra"],
		[1.0, "inout", null, null]]},
	&"cast_oscuridad_area": {"l": [[0.0, "out", null, null], [0.2, "out", Vector3(-0.17, -0.36, -0.6), Vector3(-12, -6, 53), &"garra"],
		[0.36, "inout", Vector3(-0.17, -0.33, -0.6), Vector3(-8, 4, 61), &"garra"],
		[0.56, "in", Vector3(-0.24, -0.07, -0.46), Vector3(31, -15, 44), &"punio"],
		[1.0, "inout", null, null]]},
	&"cast_oscuridad_escudo": {"l": [[0.0, "out", null, null], [0.22, "out", Vector3(-0.34, -0.02, -0.54), Vector3(31, -18, 32), &"garra"],
		[0.42, "in", Vector3(-0.08, -0.19, -0.48), Vector3(29, 6, 49), &"garra"],
		[0.72, "inout", Vector3(-0.09, -0.21, -0.47), Vector3(26, 4, 42), &"garra"],
		[1.0, "inout", null, null]]},
	&"cast_arcano_proyectil": {"l": [[0.0, "out", null, null], [0.1, "out", Vector3(-0.31, -0.06, -0.55), Vector3(33, 4, 27), &"sello"],
		[0.19, "inout", Vector3(-0.17, -0.02, -0.56), Vector3(33, -12, 32), &"sello"],
		[0.27, "inout", Vector3(-0.23, -0.21, -0.55), Vector3(22, -7, 23), &"sello"],
		[0.4, "in", Vector3(-0.11, -0.11, -0.68), Vector3(12, -16, 11), &"sello"],
		[0.68, "inout", Vector3(-0.11, -0.12, -0.67), Vector3(11, -16, 10), &"sello"],
		[1.0, "inout", null, null]]},
	&"cast_arcano_rayo": {"l": [[0.0, "out", null, null], [0.14, "out", Vector3(-0.23, -0.01, -0.56), Vector3(35, -9, 22), &"sello"],
		[0.24, "inout", Vector3(-0.34, -0.11, -0.56), Vector3(24, 6, 34), &"sello"],
		[0.34, "inout", Vector3(-0.23, -0.22, -0.56), Vector3(10, -7, 49), &"sello"],
		[0.46, "inout", Vector3(-0.13, -0.12, -0.62), Vector3(27, -18, 26), &"sello"],
		[0.76, "inout", Vector3(-0.13, -0.12, -0.65), Vector3(26, -17, 22), &"sello"],
		[1.0, "inout", null, null]]},
	&"cast_arcano_area": {"l": [[0.0, "out", null, null], [0.18, "out", Vector3(-0.33, -0.18, -0.56), Vector3(-11, 6, 28), &"sello"],
		[0.32, "inout", Vector3(-0.12, -0.18, -0.6), Vector3(-9, -21, 34), &"sello"],
		[0.44, "inout", Vector3(-0.23, -0.02, -0.56), Vector3(34, -10, 39), &"sello"],
		[0.58, "in", Vector3(-0.2, -0.29, -0.6), Vector3(-19, -9, 26), &"sello"],
		[1.0, "inout", null, null]]},
	&"cast_arcano_escudo": {"l": [[0.0, "out", null, null], [0.16, "out", Vector3(-0.14, 0.02, -0.54), Vector3(42, -9, 18), &"sello"],
		[0.28, "inout", Vector3(-0.36, -0.1, -0.54), Vector3(31, 9, 35), &"sello"],
		[0.4, "inout", Vector3(-0.22, -0.27, -0.54), Vector3(12, -7, 46), &"sello"],
		[0.52, "inout", Vector3(-0.09, -0.14, -0.54), Vector3(38, -22, 23), &"sello"],
		[0.74, "inout", Vector3(-0.12, -0.13, -0.52), Vector3(43, -13, 16), &"sello"],
		[1.0, "inout", null, null]]},
	&"cast_gravedad_proyectil": {"l": [[0.0, "out", null, null], [0.2, "inout", Vector3(-0.24, -0.14, -0.44), Vector3(34, -9, 49), &"garra"],
		[0.34, "in", Vector3(-0.12, -0.05, -0.70), Vector3(29, -19, 23), &"abierta"],
		[0.66, "out", Vector3(-0.13, -0.08, -0.66), Vector3(28, -17, 19), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_gravedad_rayo": {"l": [[0.0, "out", null, null], [0.3, "inout", Vector3(-0.13, -0.05, -0.68), Vector3(32, -18, 20), &"abierta"],
		[0.6, "inout", Vector3(-0.17, -0.09, -0.56), Vector3(29, -11, 38), &"garra"],
		[0.78, "inout", Vector3(-0.18, -0.11, -0.53), Vector3(27, -9, 43), &"garra"],
		[1.0, "inout", null, null]]},
	&"cast_gravedad_area": {"l": [[0.0, "out", null, null], [0.24, "inout", Vector3(-0.24, 0.12, -0.56), Vector3(22, -7, 62), &"abierta"],
		[0.42, "in", Vector3(-0.17, -0.16, -0.62), Vector3(9, -15, 58), &"abierta"],
		[0.7, "out", Vector3(-0.17, -0.19, -0.62), Vector3(5, -14, 55), &"abierta"],
		[1.0, "inout", null, null]]},
	&"cast_gravedad_escudo": {"l": [[0.0, "out", null, null], [0.28, "inout", Vector3(-0.17, -0.12, -0.56), Vector3(22, -9, 29), &"abierta"],
		[0.42, "in", Vector3(-0.17, 0.0, -0.58), Vector3(31, -14, 22), &"abierta"],
		[0.76, "inout", Vector3(-0.17, -0.02, -0.58), Vector3(29, -13, 20), &"abierta"],
		[1.0, "inout", null, null]]},
	&"ultimate": {"l": [[0.0, "out", null, null], [0.35, "out", Vector3(-0.22, -0.02, -0.48), Vector3(42, -10, 48), &"conjuro"],
		[0.55, "in", Vector3(-0.12, -0.08, -0.60), Vector3(34, -17, 20), &"abierta"], [1.0, "inout", null, null]],
		"r": [[0.0, "out", null, null], [0.35, "out", Vector3(0.24, -0.02, -0.48), Vector3(15, 0, -10)],
		[0.55, "in", Vector3(0.18, -0.24, -0.60), Vector3(-70, 0, 15)], [1.0, "inout", null, null]]},
	&"drink": {"l": [[0.0, "out", null, null], [0.35, "out", Vector3(-0.10, -0.19, -0.36), Vector3(0, -10, -20), &"agarre"],
		[0.60, "inout", Vector3(-0.05, -0.12, -0.30), Vector3(65, -10, -30), &"agarre"], [0.78, "inout", Vector3(-0.05, -0.11, -0.30), Vector3(80, -10, -30), &"agarre"], [1.0, "inout", null, null]]},
	# La mano baja, cierra y vuelve.
	&"pickup": {"l": [[0.0, "out", null, null], [0.4, "out", Vector3(-0.08, -0.33, -0.60), Vector3(-50, -10, -30), &"abierta"],
		[0.55, "inout", Vector3(-0.08, -0.35, -0.60), Vector3(-52, -10, -30), &"agarre"], [1.0, "inout", null, null]]},
	&"door": {"l": [[0.0, "out", null, null], [0.35, "out", Vector3(-0.12, -0.14, -0.50), Vector3(30, -10, -20), &"abierta"],
		[0.62, "in", Vector3(-0.08, -0.11, -0.72), Vector3(36, -10, -20), &"abierta"], [1.0, "inout", null, null]]},
	&"chest_open": {"r": [[0.0, "out", null, null], [0.25, "out", Vector3(0.14, -0.28, -0.56), Vector3(-20, 10, 20), &"abierta"],
		[0.4, "inout", Vector3(0.13, -0.29, -0.57), Vector3(-22, 10, 20), &"agarre"], [0.7, "out", Vector3(0.15, -0.07, -0.62), Vector3(20, 6, 16), &"abierta"], [1.0, "inout", null, null]],
		"l": [[0.0, "out", null, null], [0.25, "out", Vector3(-0.14, -0.28, -0.56), Vector3(-20, -10, -20), &"abierta"],
		[0.4, "inout", Vector3(-0.13, -0.29, -0.57), Vector3(-22, -10, -20), &"agarre"], [0.7, "out", Vector3(-0.15, -0.07, -0.62), Vector3(20, -6, -16), &"abierta"], [1.0, "inout", null, null]]},
	# Apoyar la mano en el borde al pasar un obstáculo bajo.
	&"vault": {"l": [[0.0, "out", null, null], [0.3, "out", Vector3(-0.22, -0.28, -0.50), Vector3(-70, 0, -10), &"abierta"],
		[0.7, "inout", Vector3(-0.24, -0.38, -0.40), Vector3(-78, 0, -10), &"abierta"], [1.0, "inout", null, null]]},
	&"land": {"add": true, "r": [[0.0, "out", Vector3.ZERO, Vector3.ZERO], [0.2, "out", Vector3(0.02, -0.13, 0.05), Vector3(-18, 0, 10)], [1.0, "inout", Vector3.ZERO, Vector3.ZERO]],
		"l": [[0.0, "out", Vector3.ZERO, Vector3.ZERO], [0.2, "out", Vector3(-0.02, -0.13, 0.05), Vector3(-18, 0, -10)], [1.0, "inout", Vector3.ZERO, Vector3.ZERO]]},
	&"equip": {"add": true, "r": [[0.0, "out", Vector3(0.05, -0.36, 0.06), Vector3(-45, 0, 25)], [0.8, "back", Vector3(0, 0.012, 0), Vector3(4, 0, -2)], [1.0, "inout", Vector3.ZERO, Vector3.ZERO]],
		"l": [[0.0, "out", Vector3(-0.05, -0.36, 0.06), Vector3(-45, 0, -25)], [0.8, "back", Vector3(0, 0.012, 0), Vector3(4, 0, 2)], [1.0, "inout", Vector3.ZERO, Vector3.ZERO]]},
	&"unequip": {"add": true, "hold": true, "r": [[0.0, "out", Vector3.ZERO, Vector3.ZERO], [1.0, "in", Vector3(0.05, -0.36, 0.06), Vector3(-45, 0, 25)]],
		"l": [[0.0, "out", Vector3.ZERO, Vector3.ZERO], [1.0, "in", Vector3(-0.05, -0.36, 0.06), Vector3(-45, 0, -25)]]},
}

## Flexión por articulación en grados: [índice, medio, anular, meñique, pulgar].
const FINGERS := {
	&"relajada": [[18, 28, 18], [24, 34, 22], [30, 40, 26], [36, 44, 30], [10, 20, 15]],
	&"suelta": [[40, 66, 46], [44, 70, 50], [48, 74, 52], [50, 74, 52], [26, 38, 30]],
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
	&"suelta": [["relajada", "punio", 0.5, 0.62, 0.55], ["relajada", "punio", 0.55, 0.66, 0.6], ["relajada", "punio", 0.6, 0.7, 0.62], ["relajada", "punio", 0.62, 0.7, 0.62], ["relajada", "punio", 0.45, 0.5, 0.5]],
	&"garra": [["abierta", "punio", 0.05, 0.7, 0.8], ["abierta", "punio", 0.05, 0.7, 0.8], ["abierta", "punio", 0.1, 0.7, 0.8], ["abierta", "punio", 0.15, 0.7, 0.8], ["abierta", "punio", 0.2, 0.7, 0.8]],
	&"apunta": [["abierta", "punio", 0.0, 0.0, 0.0], ["punio", "punio", 0.0, 0.0, 0.0], ["punio", "punio", 0.0, 0.0, 0.0], ["punio", "punio", 0.0, 0.0, 0.0], ["relajada", "punio", 0.5, 0.5, 0.5]],
	&"canto": [["abierta", "relajada", 0.3, 0.2, 0.2], ["abierta", "relajada", 0.2, 0.1, 0.1], ["abierta", "relajada", 0.1, 0.1, 0.1], ["abierta", "relajada", 0.0, 0.0, 0.0], ["relajada", "punio", 0.6, 0.5, 0.4]],
	&"sello": [["abierta", "relajada", 0.3, 0.2, 0.2], ["abierta", "relajada", 0.2, 0.1, 0.1], ["punio", "punio", 0.0, 0.0, 0.0], ["punio", "punio", 0.0, 0.0, 0.0], ["relajada", "punio", 0.7, 0.7, 0.7]],
}

## Temblor de la carga por elemento: (metros, rad/s). Crece con lo cargado.
const TEMBLOR := {&"fuego": Vector2(0.0025, 14.0), &"hielo": Vector2(0.001, 11.0), &"electricidad": Vector2(0.0035, 23.0),
	&"oscuridad": Vector2(0.003, 8.0), &"arcano": Vector2(0.003, 6.0), &"gravedad": Vector2(0.004, 3.5)}

## Segunda variante de un gesto (se alternan): la mano sale un poco más alta, abierta y ladeada al revés.
static func variante(keys: Array) -> Array:
	return keys.map(func(k: Array) -> Array:
		if k[2] == null:
			return k
		var out := k.duplicate()
		out[2] += Vector3(-0.025, 0.045, 0.0)
		out[3] += Vector3(-4, -4, -10)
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
