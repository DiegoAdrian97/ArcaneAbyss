class_name DungeonPopulation
## Presupuesto de enemigos por sala (datos puros). La cripta enseña un arquetipo por vez.

## plantilla -> enemigos, en el orden en que se presentan.
const CRIPTA := {
	&"combate_s1": [&"esbirro_oseo", &"esbirro_oseo", &"esbirro_oseo"],
	&"vista": [&"acechador", &"acechador"],
	&"bifurcacion": [&"esbirro_oseo", &"esbirro_oseo", &"acechador"],
	&"cofre": [&"esbirro_oseo", &"esbirro_oseo"],
	&"osario": [&"esbirro_oseo", &"esbirro_oseo", &"esbirro_oseo", &"espectro"],
	&"combate_m1": [&"hechicero", &"esbirro_oseo", &"esbirro_oseo", &"acechador"],
	&"trampa": [&"acechador", &"acechador"],
	&"biblioteca": [&"hechicero", &"espectro", &"esbirro_oseo"],
	&"combate_l1": [&"guardian", &"esbirro_oseo", &"esbirro_oseo", &"invocador"],
	&"combate_l2": [&"guardian", &"hechicero", &"hechicero", &"acechador", &"esbirro_oseo"],
	&"combate_s2": [&"acechador", &"esbirro_oseo", &"esbirro_oseo"],
	&"combate_m2": [&"hechicero", &"acechador", &"acechador", &"esbirro_oseo"],
	&"elite": [&"guardian", &"espectro", &"esbirro_oseo", &"hechicero"],
}
const SIZES := {&"combate_s": 3, &"combate_m": 5, &"combate_l": 6, &"elite": 4, &"bifurcacion": 3,
	&"cofre": 2, &"osario": 4, &"trampa": 2, &"biblioteca": 3, &"vista": 3, &"acertijo": 2}
const MARK := {&"hechicero": &"ranged", &"invocador": &"ranged", &"guardian": &"heavy"}

## -> {room_id: {"ids": Array[StringName], "elites": int}}. stratum null = cripta.
static func plan(layout: Dictionary, mods: ExpeditionModifiers, difficulty: StringName, depth: int,
		stratum: StratumDefinition = null) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([layout.seed, "poblacion"])
	var out: Dictionary = {}
	var combat: Array[int] = []
	for r: Dictionary in layout.rooms:
		var base: Array = []
		if stratum == null:
			base = (CRIPTA.get(r.template, []) as Array).duplicate()
		else:
			for i in int(SIZES.get(r.role, 0)):
				base.append(_weighted(rng, stratum.enemies))
		if base.is_empty():
			continue
		var n := roundi(base.size() * mods.count_mult) + (depth - 1) / 2
		n += {&"historia": -1 if base.size() > 2 else 0, &"dificil": 1, &"pesadilla": 2}.get(difficulty, 0)
		var ids: Array[StringName] = []
		for i in maxi(1, n):
			ids.append(base[i % base.size()])
		out[r.id] = {"ids": ids, "elites": 1 if r.role == &"elite" else 0}
		if r.role != &"elite":
			combat.append(r.id)
	for i in mini(mods.extra_elites, combat.size()):
		var at := rng.randi() % combat.size()
		out[combat.pop_at(at)].elites = 1
	return out

static func _weighted(rng: RandomNumberGenerator, table: Array[Dictionary]) -> StringName:
	var total := 0.0
	for e in table:
		total += float(e.weight)
	var roll := rng.randf() * total
	for e in table:
		roll -= float(e.weight)
		if roll <= 0.0:
			return StringName(e.id)
	return StringName(table.back().id)
