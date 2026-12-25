class_name Mounts
extends RefCounted
## Las monturas: qué hace distinta a cada una. Se consiguen por misión y dejan el flag `montura_<id>`.

const IDS: Array[StringName] = [&"caballo", &"buey", &"pantera", &"grifo"]
const ART := "res://data/monturas_arte.json" ## asiento y metros por ciclo de cada animación (tools/arte/criaturas)
const SCENE := "res://assets/models/chars/%s.tscn"

## m/s, grados por segundo, segundos de aliento. `special`: lo que hace la tecla de esquivar.
const DEFS := {
	&"caballo": {"name": "Zaino", "kind": "Caballo", "trot": 8.0, "gallop": 15.5, "turn": 150.0, "turn_fast": 75.0, "accel": 9.0,
		"jump": 7.6, "breath": 16.0, "slope": 48.0, "noise": 14.0, "radius": 0.6, "special": &"arranque", "special_cd": 8.0,
		"text": "El más rápido por tierra. Aguanta el galope largo y salta cercas.",
		"trick": "Arranque: tres segundos a toda velocidad, sin gastar aliento.",
		"how": "Lo perdió Jacinta, la del establo de Rescoldo."},
	&"buey": {"name": "Aniceto", "kind": "Buey", "trot": 5.6, "gallop": 9.0, "turn": 85.0, "turn_fast": 48.0, "accel": 5.0,
		"jump": 4.6, "breath": 9.0, "slope": 52.0, "noise": 12.0, "radius": 0.75, "special": &"embestida", "special_cd": 7.0,
		"text": "Lento, pero nadie te baja de encima. Lleva tu baúl en las alforjas.",
		"trick": "Embestida: atropella todo lo que haya adelante.",
		"how": "Jacinta lo da a quien le arregle el corral."},
	&"pantera": {"name": "Noche", "kind": "Pantera negra", "trot": 7.4, "gallop": 13.5, "turn": 280.0, "turn_fast": 190.0, "accel": 16.0,
		"jump": 11.5, "breath": 10.0, "slope": 62.0, "noise": 1.5, "radius": 0.5, "special": &"zarpazo", "special_cd": 4.0,
		"text": "Casi no hace ruido, trepa donde nadie trepa y cae siempre parada.",
		"trick": "Salto de caza: cae sobre el enemigo que mirás.",
		"how": "Nara le sigue el rastro en el bosque."},
	&"grifo": {"name": "Heraldo", "kind": "Grifo", "trot": 6.4, "gallop": 10.0, "turn": 120.0, "turn_fast": 80.0, "accel": 9.0,
		"jump": 7.0, "breath": 12.0, "slope": 50.0, "noise": 8.0, "radius": 0.65, "special": &"rafaga", "special_cd": 6.0,
		"text": "Vuela. De una ciudad a la otra en menos de un minuto.",
		"trick": "En tierra o en el aire: un golpe de alas que empuja y acelera.",
		"how": "Anida arriba, cerca de la Ciudad de las Agujas."},
}
const FLY := 17.0
const FLY_FAST := 27.0
const FLY_CLIMB := 8.0
const CEILING := 170.0 ## metros sobre el valle

static var _art: Dictionary = {}

static func flag(id: StringName) -> StringName:
	return StringName("montura_%s" % id)

static func owned(id: StringName) -> bool:
	return bool(GameSession.flag(flag(id), false))

static func any_owned() -> bool:
	return IDS.any(owned)

## La elegida, o la primera que tenga.
static func chosen() -> StringName:
	var id := GameSession.character.mount
	if id != &"" and owned(id):
		return id
	for other in IDS:
		if owned(other):
			return other
	return &""

static func art(id: StringName) -> Dictionary:
	if _art.is_empty() and FileAccess.file_exists(ART):
		_art = JSON.parse_string(FileAccess.get_file_as_string(ART))
	return _art.get(String(id), {})

## Altura del asiento, en metros.
static func seat(id: StringName) -> Vector3:
	var s: Array = art(id).get("asiento", [0.0, 1.5, 0.0])
	return Vector3(s[0], s[1], s[2])

## Metros que avanza un ciclo de esa animación: la velocidad de las patas sale de ahí.
static func stride(id: StringName, clip: StringName) -> float:
	var a := art(id)
	return float((a.get("metros", a) as Dictionary).get(String(clip), {&"walk": 1.8, &"trot": 3.0, &"run": 5.0}.get(clip, 4.0)))
