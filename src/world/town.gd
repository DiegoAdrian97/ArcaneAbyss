class_name Town
extends RefCounted
## Las ciudades son lugar seguro: ningún enemigo entra, y el que te viene siguiendo te pierde en cuanto cruzás la entrada.
## La única excepción son las oleadas de una misión (EncounterDirector), que justamente atacan la aldea.

## Región -> [centro (x, z) respecto de la región, radio en metros]. En la Ciudad de las Agujas, la muralla.
const TOWNS := {&"valle": [Vector2(-20, 150), 52.0], &"ciudad": [Vector2.ZERO, 108.0]}

## Cuánto se mete `pos` en una ciudad: positivo adentro, negativo afuera (-INF si no hay ninguna o es una mazmorra).
static func depth(pos: Vector3) -> float:
	if not is_instance_valid(World.current) or World.current.continent == null:
		return -INF
	return measure(pos)

## Lo mismo sin mirar si hay un mundo cargado.
static func measure(pos: Vector3) -> float:
	var best := -INF
	for id: StringName in TOWNS:
		var at := pos - Continent.origin_of(id)
		best = maxf(best, float(TOWNS[id][1]) - Vector2(at.x, at.z).distance_to(TOWNS[id][0]))
	return best

static func holds(pos: Vector3) -> bool:
	return depth(pos) > 0.0

## Hacia afuera de la ciudad más cercana.
static func outward(pos: Vector3) -> Vector3:
	var best := INF
	var out := Vector3.ZERO
	for id: StringName in TOWNS:
		var at := pos - Continent.origin_of(id)
		var from: Vector2 = Vector2(at.x, at.z) - (TOWNS[id][0] as Vector2)
		if from.length() < best:
			best = from.length()
			out = Vector3(from.x, 0, from.y).normalized()
	return out
