class_name Mounts
extends RefCounted
## Las monturas: qué hace distinta a cada una. Se consiguen por misión y dejan el flag `montura_<id>`.

## Las que se consiguen hoy. El buey y la pantera están hechos y esperan su lugar más adelante en la historia.
const IDS: Array[StringName] = [&"caballo", &"grifo", &"buey", &"pantera"]
const ART := "res://data/monturas_arte.json" ## asiento y metros por ciclo de cada animación (tools/arte/criaturas)
const SCENE := "res://assets/models/chars/%s.tscn"

## `speed`: a cuánto va por tierra (una sola marcha, sin botón de correr), en m/s: apenas más que vos corriendo; `turn`, grados por segundo a esa velocidad.
## `special`: lo que hace la tecla de esquivar.
const DEFS := {
	&"caballo": {"name": "Zaino", "kind": "Caballo", "speed": 6.6, "turn": 120.0, "accel": 8.0,
		"jump": 6.6, "slope": 48.0, "noise": 14.0, "radius": 0.6, "special": &"embestida", "special_cd": 4.0,
		"text": "El más parejo por tierra, y salta cercas.",
		"trick": "Embestida: un empujón corto hacia adelante.",
		"how": "Lo perdió Jacinta, la del establo de Rescoldo."},
	&"buey": {"name": "Aniceto", "kind": "Buey", "speed": 5.8, "turn": 70.0, "accel": 7.0,
		"jump": 4.6, "slope": 52.0, "noise": 12.0, "radius": 0.75, "special": &"embestida", "special_cd": 7.0,
		"text": "El más tranquilo, y no hay cuesta que lo pare. Lleva tu baúl en las alforjas.",
		"trick": "Empujón: baja la cabeza y apura el paso un momento.",
		"how": "Se obtiene de élites de la Cordillera o del Vigía de la Luna."},
	&"pantera": {"name": "Noche", "kind": "Pantera negra", "speed": 6.4, "turn": 190.0, "accel": 12.0,
		"jump": 10.5, "slope": 62.0, "noise": 1.5, "radius": 0.5, "special": &"zarpazo", "special_cd": 4.0,
		"text": "Casi no hace ruido, trepa donde nadie trepa y cae siempre parada.",
		"trick": "Salto largo: cruza zanjas y sube a las rocas.",
		"how": "Puede aparecer al derrotar élites del Marjal."},
	&"grifo": {"name": "Heraldo", "kind": "Grifo", "speed": 6.2, "turn": 110.0, "accel": 8.0,
		"jump": 7.0, "slope": 50.0, "noise": 8.0, "radius": 0.65, "special": &"embestida", "special_cd": 4.0,
		"text": "El único que vuela: de El Abismo a las Agujas sin pisar el camino.",
		"trick": "En vuelo, avanzá y mantené Correr para planear. Apuntá hacia abajo para lanzarte en picada.",
		"how": "También puede caer del Devorador de Estrellas. Anida en los Altos del Pardo. Vuelve cuando el valle esté a salvo."},
}
const FLY := 12.0 ## una sola velocidad también en el aire
const FLY_CLIMB := 6.0
const DASH := 15.0 ## m/s de la embestida, y cuánto dura
const DASH_TIME := 0.38
const CEILING := 170.0 ## metros sobre el valle

static var _art: Dictionary = {}

static func flag(id: StringName) -> StringName:
	return StringName("montura_%s" % id)

static func owned(id: StringName) -> bool:
	return bool(GameSession.own_flag(flag(id), false))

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
