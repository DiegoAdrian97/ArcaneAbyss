class_name EnemySpawner
extends Node3D
## Grupo de enemigos de una zona. Persiste muertes en WorldState.killed_unique[uid] = día.

signal cleared

## Región canónica -> sufijo de variante.
const SUFFIX := {&"marjal": "pantano", &"cordillera": "hielo", &"abismo": "vacio"}

@export var spawner_id: StringName
@export var enemy_ids: Array[StringName] = []
@export var count: int = 3
@export var level_min: int = 1
@export var level_max: int = 3
## Región (marjal, cordillera, abismo) o sufijo directo (pantano, hielo, vacio): usa la variante si existe.
@export var region_tag: StringName
@export_range(0.0, 1.0) var elite_chance: float = 0.06
## rest = vuelve al descansar en un santuario; day = al cambiar de día; never = único.
@export_enum("rest", "day", "never") var respawn: String = "rest"
@export var radius: float = 6.0

var alive: Array[Enemy] = []
var _quest_step := ""

func _ready() -> void:
	if spawner_id == &"":
		spawner_id = StringName("%s@%d,%d" % [name, roundi(position.x), roundi(position.z)])
	EventBus.shrine_activated.connect(_on_rest)
	EventBus.player_respawned.connect(func() -> void: _on_rest(&""))
	_spawn_when_ready()
	for s: Signal in [EventBus.quest_started, EventBus.quest_updated]:
		s.connect(func(_id: StringName) -> void: _ensure_quest_targets())
	EventBus.quest_completed.connect(func(_id: StringName) -> void: _quest_step = "") # un contrato repetido vuelve a poblar
	_ensure_quest_targets.call_deferred()

## Un paso "matar" nunca queda sin blancos: si no alcanzan los vivos, el grupo vuelve.
func _ensure_quest_targets() -> void:
	for q: StringName in QuestService.active_quests():
		var step := QuestService.current_step(q)
		if step == null or step.type != &"kill" or not step.target in enemy_ids:
			continue
		var key := "%s/%s" % [q, step.id]
		if key == _quest_step:
			return
		_quest_step = key
		alive = alive.filter(func(e: Variant) -> bool: return is_instance_valid(e) and not (e as Enemy).is_dead())
		if alive.size() < step.count - QuestService.progress(q):
			for i in count:
				GameSession.world.killed_unique.erase(enemy_uid(i))
			spawn_group.call_deferred()
		return

func enemy_uid(i: int) -> StringName:
	return StringName("%s/%d" % [spawner_id, i])

func is_dead_slot(i: int) -> bool:
	var killed: Dictionary = GameSession.world.killed_unique
	var key := enemy_uid(i)
	if not killed.has(key):
		return false
	return respawn != "day" or GameSession.world.day <= int(killed[key])

## Recién cargada la región, la física todavía no conoce el suelo ni las paredes.
func _spawn_when_ready() -> void:
	for i in 2:
		await get_tree().physics_frame
	spawn_group()

func spawn_group() -> void:
	if enemy_ids.is_empty() or not is_inside_tree():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([spawner_id, GameSession.world.day])
	for i in count:
		# Se consumen los azares aunque el puesto esté muerto: el grupo es estable.
		var id := enemy_ids[rng.randi() % enemy_ids.size()]
		var level := rng.randi_range(level_min, maxi(level_min, level_max))
		var elite := rng.randf() < elite_chance
		var angle := TAU * i / count + rng.randf()
		var dist := rng.randf_range(radius * 0.3, radius)
		var uid := enemy_uid(i)
		if is_dead_slot(i) or alive.any(func(e: Enemy) -> bool: return is_instance_valid(e) and e.uid == uid):
			continue
		var variant := StringName("%s_%s" % [id, SUFFIX.get(region_tag, region_tag)])
		if region_tag != &"" and Database.get_def(&"enemy", variant):
			id = variant
		var pos := _free_place(angle, dist)
		var e := EnemyFactory.spawn(id, level, pos, {"parent": get_parent(), "group": spawner_id, "uid": uid, "elite": elite})
		if e == null:
			continue
		alive.append(e)
		e.combatant.died.connect(_on_enemy_died.bind(uid, e))

## Con piso y sin nada encima (roca, tronco, casa). Si todo está tapado, el centro del grupo.
func _free_place(angle: float, dist: float) -> Vector3:
	var space := get_world_3d().direct_space_state
	var ball := SphereShape3D.new()
	ball.radius = 0.45
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = ball
	q.collision_mask = 1
	for i in 8:
		var a := angle + i * TAU / 8.0
		var pos := EnemyFx.ground_point(get_world_3d(), global_position + Vector3(cos(a) * dist, 0, sin(a) * dist))
		q.transform.origin = pos + Vector3.UP * 1.1
		if space.intersect_shape(q, 1).is_empty():
			return pos
	return EnemyFx.ground_point(get_world_3d(), global_position)

func _on_enemy_died(_hit: HitInfo, uid: StringName, e: Enemy) -> void:
	GameSession.world.killed_unique[uid] = GameSession.world.day
	alive.erase(e)
	if alive.is_empty():
		cleared.emit()

func _on_rest(_shrine: StringName) -> void:
	if respawn != "rest":
		return
	for i in count:
		GameSession.world.killed_unique.erase(enemy_uid(i))
	# Los vivos vuelven a su puesto con la vida llena.
	for e: Enemy in alive:
		if is_instance_valid(e) and not e.is_dead():
			e.queue_free()
	alive.clear()
	spawn_group.call_deferred()
