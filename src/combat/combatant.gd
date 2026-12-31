class_name Combatant
extends Node
## Vida, recursos y estados de un actor. Hijo del nodo del actor.

signal health_changed(cur: float, max_value: float)
signal damaged(hit: HitInfo, result: HitResult)
signal died(hit: HitInfo)
signal status_added(id: StringName)
signal status_removed(id: StringName)
signal shield_changed(v: float)
signal resources_changed()
## Micro-corte (electricidad) o tambaleo forzado: interrumpir la acción en curso.
signal interrupted()

enum Faction { PLAYER, ENEMY, NEUTRAL }
var hero_class := ""

static var _next_uid: int = 1

@export var faction: Faction = Faction.ENEMY
@export var level: int = 1
@export var boss: bool = false

var uid: int
# El signo indica el próximo impacto premiado: positivo técnica, negativo básico.
var weave_target := 0
var weave_until := 0.0
var stats: StatBlock
var health: float = 0.0
var mana: float = 0.0
var stamina: float = 0.0
var shield: float = 0.0
var dead: bool = false
## Segundos de invulnerabilidad de esquiva restantes (lo fija quien esquiva).
var benchmark_protected := false
var dodge_time: float = 0.0
var blocking: bool = false
var block_started: float = -100.0
## Reloj propio (avanza con CombatResolver.tick).
var clock: float = 0.0
var last_mana_spend: float = -100.0
var last_hurt: float = -100.0
var last_stamina_spend: float = -100.0
## id -> {time, potency, source, acc, position}
var statuses: Dictionary[StringName, Dictionary] = {}
## Momentos de controles recibidos (rendimientos decrecientes).
var control_log: Array[float] = []
var control_immune_until: float = 0.0
## Cooldowns internos de efectos legendarios: flag -> clock.
var procs: Dictionary[StringName, float] = {}
## Conjuntos puestos que cambian lo que se pega y se recibe; null si no hay ninguno.
var gear: SetEffects

func _init() -> void:
	uid = _next_uid
	_next_uid += 1

func _ready() -> void:
	add_to_group(&"combatants")
	if stats == null:
		stats = StatBlock.new()
		stats.set_base(&"vida_max", 100.0)
	if health <= 0.0 and not dead:
		refill()

## Asigna stats/nivel/bando y llena recursos.
func setup(new_stats: StatBlock, new_level: int, new_faction: Faction) -> void:
	stats = new_stats
	level = new_level
	faction = new_faction
	refill()

func refill() -> void:
	weave_target = 0
	weave_until = 0.0
	dead = false
	clear_statuses()
	control_log.clear()
	control_immune_until = 0.0
	health = max_health()
	mana = max_mana()
	stamina = max_stamina()
	health_changed.emit(health, max_health())
	resources_changed.emit()

var peer_character: CharacterState
var peer_id := 0
var peer_buffs := {}

func sheet_owner() -> CharacterState:
	return peer_character if peer_character else GameSession.character

func active_buffs() -> Dictionary:
	return peer_buffs if peer_character else GameSession.buffs

func grant_buff(id: StringName, bonus: Dictionary, seconds: float, label := "", stacks := 0) -> void:
	if not peer_character:
		GameSession.add_buff(id,bonus,seconds,label,stacks)
		return
	var same: bool = peer_buffs.has(id) and peer_buffs[id].stats == bonus
	peer_buffs[id] = {"stats":bonus,"left":seconds,"stacks":stacks}
	if not same:
		rebuild_peer()

func rebuild_peer() -> void:
	CharacterStats.build(peer_character,stats)
	for id: StringName in peer_buffs:
		for key: Variant in peer_buffs[id].stats:
			stats.add_mod(StringName("buff:"+id),StringName(key),float(peer_buffs[id].stats[key]))
	health = minf(health,max_health())
	mana = minf(mana,max_mana())
	stamina = minf(stamina,max_stamina())

func _physics_process(delta: float) -> void:
	if peer_character and not peer_buffs.is_empty():
		var dirty := false
		for id: StringName in peer_buffs.keys():
			peer_buffs[id].left -= delta
			if peer_buffs[id].left <= 0:
				peer_buffs.erase(id)
				dirty = true
		if dirty:
			rebuild_peer()
	CombatResolver.tick(self, delta)

## Entera, como la que se muestra: con decimales la barra decía 241 / 240.
func max_health() -> float:
	return maxf(1.0, roundf(stats.get_stat(&"vida_max")))

func max_mana() -> float:
	return roundf(stats.get_stat(&"mana_max"))

func max_stamina() -> float:
	return stats.get_stat(&"resistencia_max")

func is_alive() -> bool:
	return not dead and not has_meta("coop_downed")

func body() -> Node3D:
	return get_parent() as Node3D

func world_position() -> Vector3:
	var b := body()
	return b.global_position if b and b.is_inside_tree() else (b.position if b else Vector3.ZERO)

func aim_point() -> Vector3:
	var b := body()
	if b:
		var m := b.get_node_or_null(^"centro") as Node3D
		if m and m.is_inside_tree():
			return m.global_position
	return world_position() + Vector3.UP

func forward() -> Vector3:
	var b := body()
	return -b.global_basis.z if b and b.is_inside_tree() else Vector3.FORWARD

func receive(hit: HitInfo) -> HitResult:
	hit.target = self
	# En duelo el anfitrión conserva ambas vidas y decide el golpe final.
	# Solo los golpes de mundo se delegan a la PC del invitado.
	if peer_id and Coop.duel.fighting(peer_id):
		if not Coop.duel.allowed(hit.source,self):
			return HitResult.new()
		return CombatResolver.resolve(hit)
	if peer_id:
		EventBus.peer_hit.emit(peer_id, hit)
		return HitResult.new()
	return CombatResolver.resolve(hit)

func heal(n: float) -> float:
	if dead or has_meta("coop_downed") or n <= 0.0:
		return 0.0
	var before := health
	health = minf(max_health(), health + n)
	if health > before:
		if peer_id:
			EventBus.peer_gain.emit(peer_id,health-before,0.0)
		health_changed.emit(health, max_health())
		CombatResolver.emit_event(&"heal", self, self, health - before)
	if gear and n > health - before:
		gear.overheal(n - (health - before))
	return health - before

func add_shield(amount: float) -> void:
	shield = maxf(0.0, shield + amount)
	shield_changed.emit(shield)

func spend_mana(v: float) -> bool:
	if mana < v:
		return false
	mana -= v
	last_mana_spend = clock
	resources_changed.emit()
	return true

func restore_mana(v: float) -> void:
	if peer_id and v > 0:
		EventBus.peer_gain.emit(peer_id,0.0,minf(v,max_mana()-mana))
	mana = minf(max_mana(), mana + v)
	resources_changed.emit()

func spend_stamina(v: float) -> bool:
	if stamina < v:
		return false
	stamina -= v
	last_stamina_spend = clock
	resources_changed.emit()
	return true

func set_blocking(on: bool) -> void:
	if on and not blocking:
		block_started = clock
	blocking = on

func apply_status(id: StringName, seconds: float = 0.0, potency: float = 0.0, source: Combatant = null) -> bool:
	return CombatResolver.apply_status(self, id, seconds, potency, source)

func remove_status(id: StringName) -> void:
	if statuses.erase(id):
		status_removed.emit(id)

func clear_statuses() -> void:
	for id: StringName in statuses.keys():
		remove_status(id)

func has_status(id: StringName) -> bool:
	return statuses.has(id)

## Factor de movimiento/animación por estados (0 = inmovilizado).
func speed_mult() -> float:
	if clock < procs.get(&"prision", 0.0):
		return 0.0
	var m := 0.65 if clock < procs.get(&"lesion", 0.0) else 1.0
	for id: StringName in statuses:
		var d := Database.get_def(&"status", id) as StatusDefinition
		if d == null:
			continue
		if id == &"helado":
			m *= 1.0 - 0.5 * clampf(statuses[id].potency / 100.0, 0.0, 1.0)
		else:
			m *= d.speed_mult
	return m
