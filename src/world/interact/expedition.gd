class_name Expedition
extends RefCounted
## Flujo de expedición sobre WorldState.expedition. Los recursos quedan en riesgo hasta asegurarlos.

static func _data() -> Dictionary:
	return GameSession.world.expedition

static func active() -> bool:
	return _data().get(&"active", false)

static func _seconds() -> int:
	return int(GameSession.character.stats_log.get(&"tiempo", 0))

static func elapsed() -> int:
	return _seconds() - int(_data().get(&"started", 0)) if active() else 0

static func modifier_defs(ids: Array) -> Array[ExpeditionModifierDefinition]:
	var out: Array[ExpeditionModifierDefinition] = []
	for id: Variant in ids:
		var m := Database.get_def(&"modifier", StringName(id)) as ExpeditionModifierDefinition
		if m:
			out.append(m)
	return out

static func reward_mult() -> float:
	var total := 1.0
	for m in modifier_defs(_data().get(&"modifiers", [])):
		total += m.reward_mult - 1.0
	return total

## Reglas visibles antes de entrar.
static func rules(stratum: StringName, depth: int, modifiers: Array) -> PackedStringArray:
	var s := Database.get_def(&"stratum", stratum) as StratumDefinition
	var out := PackedStringArray()
	if s:
		out.append("%s · profundidad %d · nivel %d" % [s.display_name, depth, level_for(s, depth)])
	for m in modifier_defs(modifiers):
		out.append("%s: %s" % [m.display_name, m.description])
	out.append("Lo que juntes queda en riesgo hasta que descanses en un santuario o salgas por un portal.")
	return out

static func level_for(s: StratumDefinition, depth: int) -> int:
	return clampi(s.base_level + (depth - 1) * 3, 1, Formulas.MAX_LEVEL)

static func start(stratum: StringName, depth: int, modifiers: Array, seed_value: int = -1, template: StringName = &"") -> Dictionary:
	var s := Database.get_def(&"stratum", stratum) as StratumDefinition
	var ids: Array = []
	for m in modifier_defs(modifiers):
		ids.append(m.id)
	var d := _data()
	d.merge({&"active": true, &"seed": seed_value if seed_value >= 0 else randi() % 1000000000,
		&"stratum": s.index if s else 0, &"stratum_id": stratum, &"template": template, &"depth": maxi(1, depth),
		&"modifiers": ids, &"started": _seconds(), &"standout": false}, true)
	GameSession.character.unsecured.clear()
	var out := d.duplicate(true)
	EventBus.expedition_started.emit(out)
	return out

## Salida con éxito: asegura todo. Devuelve el resumen.
static func extract() -> Dictionary:
	return _end(true)

## Abandono: se pierde parte de lo no asegurado (si la penalidad está activa).
static func abandon() -> Dictionary:
	if active() and SettingsService.get_value(&"gameplay", &"death_penalty"):
		var unsecured := GameSession.character.unsecured
		for id: StringName in unsecured.keys():
			GameSession.add_resource(id, -ceili(int(unsecured[id]) * GameSession.DEATH_LOSS))
		GameSession.secure_resources()
	return _end(false)

static func _end(success: bool) -> Dictionary:
	if not active():
		return {}
	var out := _data().duplicate(true)
	var time := elapsed()
	out["segundos"] = time
	out["recursos"] = GameSession.character.unsecured.duplicate()
	if success:
		if int(out.get(&"stratum", 0)) > 0: # la cripta no es el Abismo
			GameSession.world.max_depth = maxi(GameSession.world.max_depth, int(out.get(&"depth", 1)))
		var limit := 0.0
		for m in modifier_defs(out.get(&"modifiers", [])):
			limit = maxf(limit, m.time_limit)
		if limit > 0.0:
			out["contrarreloj"] = time <= limit
			var key := StringName("mejor_tiempo_%s_%d" % [out.get(&"stratum_id", ""), out.get(&"depth", 1)])
			if time <= limit and time < int(GameSession.character.stats_log.get(key, 1 << 30)):
				GameSession.character.stats_log[key] = time
	_data()[&"active"] = false
	EventBus.expedition_ended.emit(out, success)
	return out
