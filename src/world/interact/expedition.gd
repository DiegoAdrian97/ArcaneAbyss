class_name Expedition
extends RefCounted
## Flujo de expedición sobre WorldState.expedition. Los recursos quedan en riesgo hasta asegurarlos.

const TIERS := ["Normal", "Heroica", "Pesadilla", "Abismal"]
const RITUALS := [&"", &"devorador_estrellas", &"coloso_lunar"]
const HEALTH := [1.0, 1.25, 1.55, 1.95]
const DAMAGE := [1.0, 1.12, 1.26, 1.45]
const REWARD := [1.0, 1.35, 1.75, 2.25]

static func weekly() -> StringName:
	var pool := [&"contrarreloj", &"elites_adicionales", &"enjambre", &"niebla_arcana", &"resistentes_fuego", &"suelo_inestable"]
	return pool[floori((Time.get_unix_time_from_system() + 259200.0) / 604800.0) % pool.size()]

static func tier() -> int:
	return clampi(int(_data().get(&"tier", 0)), 0, 3) if active() else 0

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
	var total := float(REWARD[tier()])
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

const TITLES := ["Caminante","Custodio del umbral","Voz del bosque","Vigía del eclipse","Heraldo del abismo"]
const RANKS := [0,1,3,6,10]

static func renown_rank() -> int:
	return floori(float(GameSession.character.stats_log.get(&"renombre",0))/10000.0)

static func title_index() -> int:
	var index := clampi(int(GameSession.character.stats_log.get(&"honor",0)),0,TITLES.size()-1)
	return index if RANKS[index] <= renown_rank() else 0

static func change_title() -> void:
	var next := (title_index()+1)%TITLES.size()
	GameSession.character.stats_log[&"honor"] = next if RANKS[next] <= renown_rank() else 0

static func next_floor() -> int:
	return int(GameSession.character.stats_log.get(&"torre", 0)) + 1

static func scaling(floor_id: int, depth: int, rank: int) -> float:
	return 1.0 + 0.08 * floor_id + 0.025 * maxi(0, depth - 1) if rank == 3 else 1.0

static func current_scale() -> float:
	return scaling(int(_data().get(&"floor", 0)), int(_data().get(&"depth", 1)), tier())

static func start(stratum: StringName, depth: int, modifiers: Array, seed_value: int = -1, template: StringName = &"", rank := 0, secret := false, tower := false) -> Dictionary:
	var s := Database.get_def(&"stratum", stratum) as StratumDefinition
	var ids: Array = []
	for m in modifier_defs(modifiers):
		ids.append(m.id)
	var d := _data()
	d.erase(&"back")
	d.merge({&"coop": false, &"floor": next_floor() if tower else 0, &"active": true, &"tier": clampi(rank, 0, 3), &"secret": secret, &"victory": false,
		&"damage": 0.0, &"deaths": 0, &"weekly": weekly(), &"seed": seed_value if seed_value >= 0 else randi() % 1000000000,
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
	var history: Array = GameSession.character.stats_log.get(&"runs", [])
	var cleared := success and bool(out.get(&"victory", false))
	var floor_id := int(out.get(&"floor", 0))
	if cleared and floor_id == next_floor():
		GameSession.character.stats_log[&"torre"] = floor_id
		GameSession.grant_xp(1000 + 100 * floor_id)
		EventBus.toast.emit("Torre · Piso %d conquistado" % floor_id, &"bien")
	var challenge: bool = cleared and tier() > 0 and int(out.get(&"deaths", 0)) == 0 and out.get(&"weekly", &"") in out.get(&"modifiers", []) and out.get("contrarreloj", true)
	history.push_front([String(out.get(&"stratum_id", "")), ("Torre %d" % floor_id if floor_id > 0 else TIERS[tier()]), time, int(out.get(&"deaths", 0)), roundi(out.get(&"damage", 0.0)), cleared, challenge])
	history.resize(mini(20, history.size()))
	GameSession.character.stats_log[&"runs"] = history
	if cleared and tier() == 3 and GameSession.character.level >= 100:
		var chance := minf(0.40,0.12+0.01*int(out.get(&"depth",1))+0.005*floor_id)
		if randf()<chance:
			var relic := LootService.make_set_piece(100,LootService.seeded(randi()),&"",[],LootService.zone_table(),&"cofre",GameSession.character.hero_class)
			if relic:
				if not InventoryService.loot(relic):
					GameSession.character.stash.append(relic)
				EventBus.toast.emit("Recompensa abismal · Pieza de conjunto",&"bien")
	if challenge:
		var prize := LootService.make_item(&"sello_cenit", GameSession.character.level, &"raro")
		if not InventoryService.loot(prize):
			GameSession.character.stash.append(prize)
		EventBus.toast.emit("Desafío semanal · Sello del Cénit", &"bien")
	_data()[&"active"] = false
	EventBus.expedition_ended.emit(out, success)
	return out
