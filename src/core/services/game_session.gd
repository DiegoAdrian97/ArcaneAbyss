extends Node
## Autoload GameSession: estado de la partida en curso.

const COMBAT_TIMEOUT := 6.0
## Fracción de recursos no asegurados que se pierde al morir (si la penalidad está activa).
const DEATH_LOSS := 0.5
const DEATH_WEAR := 0.1
## Cada cuántos golpes (dados con arma o recibidos) se pierde 1 de durabilidad.
const HITS_PER_WEAR := 8
const WEAPON_HITS_PER_WEAR := 4
const BLOCKS_PER_WEAR := 2

var character: CharacterState
var world: WorldState
var slot: int = 0
## Player (CharacterBody3D de src/player) o null.
## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var player: CharacterBody3D:
	get:
		return player if is_instance_valid(player) else null
var in_combat: bool = false
var damage := DamageLog.new()
var stats := StatBlock.new()
## Mejoras temporales: id -> {stats: {stat: valor}, left: segundos}. No se guardan.
var buffs: Dictionary = {}
var difficulty: StringName:
	get:
		return StringName(world.flags.get(&"dificultad", &"normal")) if world else &"normal"

var _combat_left: float = 0.0
var _playtime: float = 0.0
var _wear_hits: Dictionary = {}

func _ready() -> void:
	new_game(0, "Sin nombre", &"normal")
	EventBus.equipment_changed.connect(func(_s: StringName) -> void: rebuild_stats())
	EventBus.talents_changed.connect(rebuild_stats)
	EventBus.attributes_changed.connect(rebuild_stats)
	EventBus.actor_damaged.connect(_on_damaged)
	EventBus.actor_died.connect(_on_died)
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.spell_cast.connect(_on_spell_cast)
	EventBus.player_died.connect(func() -> void:
		if Expedition.active():
			world.expedition[&"deaths"] = int(world.expedition.get(&"deaths", 0)) + 1)
	EventBus.player_died.connect(apply_death_penalty)
	EventBus.expedition_ended.connect(func(_d: Dictionary, success: bool) -> void:
		if success:
			secure_resources())
	EventBus.shrine_activated.connect(func(id: StringName) -> void:
		character.last_shrine = id
		world.shrines[id] = true
		secure_resources())

func _process(delta: float) -> void:
	_tick_buffs(delta)
	_playtime += delta
	if _playtime >= 1.0:
		_playtime -= 1.0
		character.stats_log[&"tiempo"] = int(character.stats_log.get(&"tiempo", 0)) + 1
	if in_combat:
		_combat_left -= delta
		if _combat_left <= 0.0:
			set_in_combat(false)

func new_game(new_slot: int, char_name: String, new_difficulty: StringName = &"normal") -> void:
	var c := CharacterState.new()
	c.name = char_name
	var w := WorldState.new()
	w.flags[&"dificultad"] = new_difficulty if Formulas.DIFFICULTIES.has(new_difficulty) else &"normal"
	w.flags[&"furia_cero"] = true # personaje recién creado: el Guerrero aparece sin furia
	load_state(new_slot, c, w)

## Reemplaza la partida (nueva o cargada).
func load_state(new_slot: int, c: CharacterState, w: WorldState) -> void:
	slot = new_slot
	character = c
	world = w
	set_in_combat(false)
	buffs.clear()
	# La partida manda sobre el ajuste guardado (slot 0 = sin partida: se respeta la preferencia).
	if new_slot > 0:
		SettingsService.set_value(&"gameplay", &"difficulty", String(difficulty))
	rebuild_stats()

## Solo fuera de combate.
func set_difficulty(d: StringName) -> bool:
	if in_combat or not Formulas.DIFFICULTIES.has(d):
		return false
	set_flag(&"dificultad", d)
	return true

func rebuild_stats() -> void:
	CharacterStats.build(character, stats)
	for id: StringName in buffs:
		var bonus: Dictionary = buffs[id].stats
		for st: Variant in bonus:
			stats.add_mod(StringName("buff:" + id), StringName(st), float(bonus[st]))
	var c := player_combatant()
	if c:
		c.stats = stats
		c.level = character.level
		c.health = minf(c.health, c.max_health())
		c.mana = minf(c.mana, c.max_mana())
		c.stamina = minf(c.stamina, c.max_stamina())
		c.health_changed.emit(c.health, c.max_health())
		c.resources_changed.emit()

## Volver a aplicar el mismo id renueva la duración (no acumula).
## Con `label` se ve en el HUD; `stacks` son sus cargas.
func add_buff(id: StringName, bonus: Dictionary, seconds: float, label: String = "", stacks: int = 0) -> void:
	var same: bool = buffs.has(id) and buffs[id].stats == bonus
	buffs[id] = {&"stats": bonus, &"left": seconds, &"label": label, &"stacks": stacks}
	if not same: # renovar en cada golpe no rearma las estadísticas
		rebuild_stats()

func buff_stacks(id: StringName) -> int:
	return int(buffs[id].stacks) if buffs.has(id) else 0

func _tick_buffs(delta: float) -> void:
	var expired := false
	for id: StringName in buffs.keys():
		buffs[id].left -= delta
		if buffs[id].left <= 0.0:
			buffs.erase(id)
			expired = true
	if expired:
		rebuild_stats()

func player_combatant() -> Combatant:
	return player.get_node_or_null(^"Combatant") as Combatant if is_instance_valid(player) else null

func grant_xp(n: int) -> void:
	if n > 0 and character.level >= Formulas.MAX_LEVEL:
		var before := int(character.stats_log.get(&"renombre", 0))
		character.stats_log[&"renombre"] = before + n
		if floori(float(before + n) / 10000) > floori(float(before) / 10000):
			EventBus.toast.emit("Renombre %d · Nuevo rango de leyenda" % floori(float(before + n) / 10000), &"bien")
		return
	if n <= 0:
		return
	var total := roundi(n * (1.0 + stats.get_stat(&"xp_pct") / 100.0))
	character.xp += total
	EventBus.xp_gained.emit(total)
	while character.level < Formulas.MAX_LEVEL and character.xp >= Formulas.xp_to_next(character.level):
		character.xp -= Formulas.xp_to_next(character.level)
		character.level += 1
		character.attr_points += Formulas.ATTR_PER_LEVEL
		character.talent_points += Formulas.TALENT_PER_LEVEL
		rebuild_stats()
		var c := player_combatant()
		if c and c.is_alive():
			c.refill()
		EventBus.level_up.emit(character.level)
		if character.level == SpellFactory.Kit.PATH_LEVEL and character.hero_class != "":
			EventBus.toast.emit("Elegí tu especialización en el grimorio", &"info")
		if character.hero_class != "":
			var unlock := SpellFactory.Kit.LEVELS.find(character.level)
			if unlock >= 0:
				EventBus.toast.emit("Nueva técnica · " + SpellFactory.Kit.title(character.hero_class, unlock), &"info")
		for m: MilestoneDefinition in Database.all(&"milestone"):
			if m.level == character.level:
				EventBus.milestone_unlocked.emit(m.id)

func spend_attribute(attr: StringName, points: int = 1) -> bool:
	if not character.attr.has(attr) or points <= 0 or character.attr_points < points:
		return false
	character.attr[attr] += points
	character.attr_points -= points
	EventBus.attributes_changed.emit()
	return true

## secured=false: durante una expedición queda en riesgo hasta asegurarlo.
func add_resource(id: StringName, n: int, secured: bool = false) -> void:
	if n == 0:
		return
	var total: int = maxi(0, int(character.resources.get(id, 0)) + n)
	character.resources[id] = total
	if n > 0 and not secured and world.expedition.get(&"active", false):
		character.unsecured[id] = int(character.unsecured.get(id, 0)) + n
	_clamp_unsecured(id)
	EventBus.resource_changed.emit(id, total, n)

func resource(id: StringName) -> int:
	return int(character.resources.get(id, 0))

func can_afford(cost: Dictionary) -> bool:
	for id: StringName in cost:
		if resource(id) < int(cost[id]):
			return false
	return true

func spend_resources(cost: Dictionary) -> bool:
	if Coop.trade.locked() and cost.has(&"oro"):
		return false
	if not can_afford(cost):
		return false
	for id: StringName in cost:
		add_resource(id, -int(cost[id]))
	return true

func secure_resources() -> void:
	character.unsecured.clear()

func _clamp_unsecured(id: StringName) -> void:
	if character.unsecured.has(id):
		character.unsecured[id] = mini(character.unsecured[id], resource(id))

func apply_death_penalty() -> void:
	character.stats_log[&"muertes"] = int(character.stats_log.get(&"muertes", 0)) + 1
	for slot_id: StringName in character.equipment:
		var it: ItemInstance = character.equipment[slot_id]
		var d := it.definition()
		if d and d.max_durability > 0:
			it.durability = maxi(0, it.durability - ceili(d.max_durability * DEATH_WEAR))
	if SettingsService.get_value(&"gameplay", &"death_penalty"):
		for id: StringName in character.unsecured.keys():
			var lost := ceili(int(character.unsecured[id]) * DEATH_LOSS)
			add_resource(id, -lost)
	secure_resources()
	buffs.clear()
	rebuild_stats()

func set_flag(key: StringName, value: Variant) -> void:
	world.flags[key] = value
	EventBus.world_flag_changed.emit(key, value)

## Lo que es del personaje y no de la campaña (monturas, maestrías): de visita se sigue mirando lo propio.
func own_flag(key: StringName, default: Variant = null) -> Variant:
	return world.flags.get(key, default)

func flag(key: StringName, default: Variant = null) -> Variant:
	if Coop.story.following():
		return Coop.story.flags.get(key,default)
	return world.flags.get(key, default)

func unlock_rune(id: StringName) -> void:
	if not character.runes.has(id):
		character.runes.append(id)
		EventBus.rune_unlocked.emit(id)

## Anota un hechizo en el grimorio la primera vez que se forja o lanza.
func discover_spell(key: StringName) -> void:
	if not character.grimoire.has(key):
		character.grimoire[key] = {&"casts": 0, &"kills": 0, &"discovered_at": int(character.stats_log.get(&"tiempo", 0))}
		EventBus.spell_discovered.emit(key)

func set_in_combat(on: bool) -> void:
	if on:
		_combat_left = COMBAT_TIMEOUT
	if on != in_combat:
		in_combat = on
		if not on:
			damage.end_fight()
		EventBus.combat_state_changed.emit(on)

## Desgaste por uso: arma al pegar, armadura al recibir.
func _wear(slots: Array[StringName], every: int = HITS_PER_WEAR) -> void:
	var worn: Array = slots.filter(func(s: StringName) -> bool: return character.equipment.has(s))
	if worn.is_empty():
		return
	var key: StringName = slots[0]
	_wear_hits[key] = int(_wear_hits.get(key, 0)) + 1
	if _wear_hits[key] < every:
		return
	_wear_hits[key] = 0
	var it: ItemInstance = character.equipment[worn.pick_random()]
	if it.durability > 0:
		it.durability -= 1
		if it.broken():
			EventBus.toast.emit("Se rompió: " + it.display_name(), &"mal")
		for s: StringName in worn:
			if character.equipment[s] == it and it.broken():
				EventBus.equipment_changed.emit(s)

func _on_damaged(target: Combatant, hit: HitInfo, r: HitResult) -> void:
	var src_player: bool = is_instance_valid(hit.source) and hit.source.faction == Combatant.Faction.PLAYER
	if src_player and target.faction == Combatant.Faction.ENEMY:
		# El muñeco sirve para medir, pero no suma al total.
		damage.note(hit, r, player_combatant(), {} if target.has_meta(&"practica") else character.damage_log)
	if src_player and target.faction == Combatant.Faction.ENEMY and Expedition.active():
		world.expedition[&"damage"] = float(world.expedition.get(&"damage", 0.0)) + r.final
	var me := player_combatant()
	if me:
		# Único lugar de desgaste por uso: arma al pegar, escudo/arma al bloquear, armadura al recibir.
		if hit.source == me and hit.tags.has(&"arma"):
			_wear([&"arma_principal"], WEAPON_HITS_PER_WEAR)
		if target == me and r.blocked:
			var guard: Array[StringName] = [&"arma_secundaria" if character.equipment.has(&"arma_secundaria") else &"arma_principal"]
			_wear(guard, BLOCKS_PER_WEAR)
		if target == me and r.final > 0.0 and not hit.tags.has(&"dot"):
			_wear([&"torso", &"cabeza", &"manos", &"piernas", &"botas"])
	if target.has_meta(&"practica") or (is_instance_valid(hit.source) and hit.source.has_meta(&"practica")):
		return
	if (src_player and target.faction == Combatant.Faction.ENEMY) or target.faction == Combatant.Faction.PLAYER:
		set_in_combat(true)

func _on_died(_target: Combatant, hit: HitInfo) -> void:
	var key := hit.spell.key if hit.spell else hit.origin_spell
	if key != &"" and (SpellFactory.Kit.allowed(character, key) or character.runes.has(StringName(String(key).get_slice(".", 0)))) and is_instance_valid(hit.source) and hit.source.faction == Combatant.Faction.PLAYER:
		discover_spell(key)
		character.grimoire[key][&"kills"] += 1

func _on_spell_cast(spec: SpellSpec, caster: Combatant) -> void:
	if caster and caster.faction == Combatant.Faction.PLAYER and not spec.basic and (spec.technique != "" or character.runes.has(spec.element)):
		discover_spell(spec.key)
		character.grimoire[spec.key][&"casts"] += 1

## La XP de las muertes se otorga SOLO acá (los enemigos no llaman a grant_xp).
func _on_enemy_killed(info: Dictionary) -> void:
	character.stats_log[&"enemigos"] = int(character.stats_log.get(&"enemigos", 0)) + 1
	if world.expedition.get(&"active", false):
		world.expedition[&"kills"] = int(world.expedition.get(&"kills", 0)) + 1
	var d := Database.get_def(&"enemy", StringName(info.get("id", ""))) as EnemyDefinition
	if d:
		var mult := 2 if info.get("elite", false) else 1
		grant_xp(Formulas.enemy_xp(d.base_xp, int(info.get("level", 1))) * mult)
