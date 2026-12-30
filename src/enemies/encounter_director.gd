class_name EncounterDirector
extends Node3D
## Oleadas de una arena. La dificultad cambia la composición, no la vida.

signal wave_started(index: int)
signal finished

## [[ids…], …]
@export var waves: Array = []
@export var level: int = 1
@export var radius: float = 10.0
@export var elite_chance: float = 0.0

var wave: int = -1
var running: bool = false
var alive: Array[Enemy] = []

func start() -> void:
	if running or waves.is_empty():
		return
	running = true
	wave = -1
	if not EventBus.player_died.is_connected(reset):
		EventBus.player_died.connect(reset)
	_next_wave()

## Ids de la oleada ya ajustados a la dificultad.
func composition(index: int) -> Array:
	var ids: Array = (waves[index] as Array).duplicate()
	match GameSession.difficulty:
		&"historia":
			if ids.size() > 2:
				ids.pop_back()
		&"dificil":
			ids.append(ids[0])
		&"pesadilla":
			ids.append(ids[0])
			ids.append(ids.back())
	return ids

func _next_wave() -> void:
	if not running:
		return
	wave += 1
	if wave >= waves.size():
		running = false
		finished.emit()
		return
	var ids := composition(wave)
	var target := EnemyAttacks.hostiles(get_tree())
	for i in ids.size():
		var a := TAU * i / ids.size() + wave
		var pos := EnemyFx.ground_point(get_world_3d(), global_position + Vector3(cos(a), 0, sin(a)) * radius * 0.8)
		var e := EnemyFactory.spawn(EnemySpawner.regional_id(GameSession.world.region, StringName(ids[i])), EnemyFactory.level_for(level), pos, {"parent": EnemyFactory.default_parent(), "group": StringName(name),
			"state": &"aparicion", "elite": i == 0 and randf() < elite_chance})
		if e == null:
			continue
		alive.append(e)
		e.raider = true
		e.combatant.died.connect(func(_h: HitInfo) -> void:
			alive.erase(e)
			if alive.is_empty():
				_next_wave.call_deferred())
		if not target.is_empty():
			e.target = target[0]
	wave_started.emit(wave)

func reset() -> void:
	running = false
	wave = -1
	for e: Enemy in alive:
		if is_instance_valid(e):
			e.queue_free()
	alive.clear()
