class_name DungeonEncounter
extends Node3D
## Enemigos de una sala: aparecen cuando el jugador se acerca y avisan al quedar limpia.

signal cleared()

var ids: Array[StringName] = []
var elites: int = 0
var level: int = 1
var points: Dictionary = {}
var mods: ExpeditionModifiers
var boss: bool = false
var activated: bool = false
var alive: Array[Enemy] = []

func activate(parent: Node) -> void:
	if activated:
		return
	activated = true
	var used: Dictionary = {}
	for i in ids.size():
		var role: StringName = &"boss" if boss else (&"elite" if i < elites else DungeonPopulation.MARK.get(ids[i], &"melee"))
		var pool: Array = points.get(role, points.get(&"melee", []))
		if pool.is_empty():
			pool = [global_position]
		var k := int(used.get(role, 0))
		used[role] = k + 1
		# Si sobran enemigos para los puestos, se corren al costado.
		var pos: Vector3 = pool[k % pool.size()]
		if k >= pool.size():
			pos = EnemyFx.free_spot(get_world_3d(), pos, pos + Vector3(k / pool.size() * 1.2, 0, 0))
		pos.y += 0.1
		var opts := {"parent": parent, "group": StringName(name), "elite": i < elites}
		if boss:
			opts.arena_radius = 11.0
		var e := EnemyFactory.spawn(ids[i], level, pos, opts)
		if e == null:
			continue
		if mods:
			mods.apply_to(e)
		alive.append(e)
		e.combatant.died.connect(func(_h: HitInfo) -> void:
			alive.erase(e)
			if alive.is_empty():
				cleared.emit())
	if alive.is_empty():
		cleared.emit()
