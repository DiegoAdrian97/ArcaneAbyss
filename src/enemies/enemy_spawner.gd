class_name EnemySpawner
extends Node3D
## Grupo de enemigos de una zona. Persiste muertes en WorldState.killed_unique[uid] = día.

signal cleared

## El grupo existe solo cerca del jugador: el valle puede tener muchos sin que cada uno cueste siempre.
const NEAR := 90.0
const CLOSE := 50.0
const CROWD := 55 ## con tantos a la vez, los grupos de lejos esperan
const FAR := 120.0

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
## Solo mientras esta misión está activa (vacío = siempre).
@export var only_quest: StringName
## El grupo se va para siempre cuando este flag está puesto (vacío = nunca).
@export var until_flag: StringName

var alive: Array[Enemy] = []
var _quest_step := ""
var _wait := 0.0

func _ready() -> void:
	if spawner_id == &"":
		spawner_id = StringName("%s@%d,%d" % [name, roundi(position.x), roundi(position.z)])
	EventBus.shrine_activated.connect(_on_rest)
	EventBus.player_respawned.connect(func() -> void: _on_rest(&""))
	add_to_group(&"spawners")
	if only_quest != &"" and count == 1: # el que tiene nombre muere una sola vez, aunque descanses antes de cobrar
		respawn = "never"
	_wait = randf_range(0.05, 0.5) # no todos en el mismo cuadro
	for s: Signal in [EventBus.quest_started, EventBus.quest_updated]:
		s.connect(func(_id: StringName) -> void: _ensure_quest_targets())
	EventBus.quest_completed.connect(func(_id: StringName) -> void: _quest_step = "") # un contrato repetido vuelve a poblar
	_ensure_quest_targets.call_deferred()

## Un paso "matar" nunca queda sin blancos: si no alcanzan los vivos, el grupo vuelve.
func _ensure_quest_targets() -> void:
	for q: StringName in QuestService.active_quests():
		var step := QuestService.current_step(q)
		if step == null or not step.type in [&"kill", &"boss"] or not step.target in enemy_ids:
			continue
		var key := "%s/%s" % [q, step.id]
		if key == _quest_step:
			return
		_quest_step = key
		if range(count).filter(func(i: int) -> bool: return not is_dead_slot(i) and _pick(i, _slot_rng(i)) == step.target).size() < step.count - QuestService.progress(q):
			for i in count:
				GameSession.world.killed_unique.erase(enemy_uid(i))
		return

func enemy_uid(i: int) -> StringName:
	return StringName("%s/%d" % [spawner_id, i])

func _slot_rng(i: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([spawner_id, GameSession.world.day, i])
	return rng

## El primero de la lista siempre está: un grupo mixto no puede salir todo de lo mismo.
func _pick(i: int, rng: RandomNumberGenerator) -> StringName:
	return enemy_ids[i] if i < enemy_ids.size() else enemy_ids[rng.randi() % enemy_ids.size()]

func is_dead_slot(i: int) -> bool:
	var killed: Dictionary = GameSession.world.killed_unique
	var key := enemy_uid(i)
	if not killed.has(key):
		return false
	return respawn == "never" or GameSession.world.day <= int(killed[key])

func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.4
	var p := GameSession.player
	if not is_instance_valid(p):
		return
	alive = alive.filter(func(e: Variant) -> bool: return is_instance_valid(e) and not (e as Enemy).is_dead())
	var far := global_position.distance_to(p.global_position)
	if far < NEAR and wanted() and (far < CLOSE or get_tree().get_node_count_in_group(&"enemies") < CROWD):
		# De a uno por vuelta: armar varios juntos se nota como un tirón.
		for i in count:
			if _spawn_one(i):
				_wait = 0.03
				return
	elif far > FAR:
		for e: Enemy in alive:
			if e.global_position.distance_to(p.global_position) > NEAR:
				e.queue_free()

## Hoy, a esta hora y con estas misiones, ¿tiene que haber grupo?
func wanted() -> bool:
	if until_flag != &"" and GameSession.flag(until_flag, false):
		return false
	return only_quest == &"" or QuestService.state(only_quest) == &"activa"

func spawn_group() -> void:
	if is_inside_tree() and wanted():
		for i in count:
			_spawn_one(i)

## Crea el enemigo del puesto `i` si falta. Lo que toca en cada puesto sale siempre igual en el día.
func _spawn_one(i: int) -> bool:
	var uid := enemy_uid(i)
	if enemy_ids.is_empty() or is_dead_slot(i) or alive.any(func(e: Variant) -> bool: return is_instance_valid(e) and (e as Enemy).uid == uid and not (e as Enemy).is_queued_for_deletion()):
		return false
	var rng := _slot_rng(i)
	var id := _pick(i, rng)
	var level := EnemyFactory.level_for(rng.randi_range(level_min, maxi(level_min, level_max)), rng.randi_range(-1, 1))
	var elite := rng.randf() < elite_chance
	var variant := StringName("%s_%s" % [id, SUFFIX.get(region_tag, region_tag)])
	if region_tag != &"" and Database.get_def(&"enemy", variant):
		id = variant
	var pos := _free_place(TAU * i / count + rng.randf(), rng.randf_range(radius * 0.3, radius))
	var e := EnemyFactory.spawn(id, level, pos, {"parent": get_parent(), "group": spawner_id, "uid": uid, "elite": elite})
	if e == null:
		return false
	alive.append(e)
	e.combatant.died.connect(_on_enemy_died.bind(uid, e))
	return true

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
	for e: Variant in alive:
		if is_instance_valid(e) and not (e as Enemy).is_dead():
			(e as Enemy).queue_free()
	alive.clear()
