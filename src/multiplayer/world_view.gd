extends Node3D
## Réplicas de presentación. No generan combatientes, loot ni eventos de muerte.
const RANGE := 110.0 # el alcance del invitado (Party.REACH) y lo que tiene alrededor
var net
var region := ""
var elapsed := 0.0
var expires := 0
var replicas := {}
var hidden := {}
var center := Vector3.ZERO
var latest := {}

func bind(channel: Node) -> void:
	net = channel
	net.world_frame.connect(_frame)
	net.changed.connect(_session)

func _session() -> void:
	if not net.viewing:
		clear()

func tick(zone: String, player: Node3D, delta: float) -> void:
	if region != zone:
		clear()
		region = zone
	if zone.is_empty() or not is_instance_valid(player):
		return
	elapsed += delta
	if net.local_id == 1:
		if elapsed >= 0.125 and not net.viewers.is_empty():
			elapsed = 0
			_publish(player.global_position)
		return
	if not net.viewing or not expires:
		return
	if Time.get_ticks_msec() >= expires or player.global_position.distance_squared_to(center) > net.REACH * net.REACH:
		clear()
		return
	if elapsed >= 0.125:
		elapsed = 0
		_suspend()
	for key: int in replicas:
		var model: Node3D = replicas[key]
		var target: Transform3D = latest[key][3]
		if model.global_position.distance_squared_to(target.origin) > 36:
			model.global_transform = target
		else:
			model.global_transform = model.global_transform.interpolate_with(target,1.0-exp(-20*delta))

func _publish(origin: Vector3) -> void:
	var rows := []
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var e := node as Enemy
		if not e or e.combatant.dead or not e.model or not e.is_visible_in_tree():
			continue
		if origin.distance_squared_to(e.global_position) > RANGE * RANGE:
			continue
		var clip: String = e.anim.current_animation if e.anim else ""
		rows.append([e.get_instance_id(),String(e.def.id),String(e.uid),e.model.global_transform,
			clampf(e.combatant.health/maxf(1,e.combatant.max_health()),0,1),clip])
		if rows.size() > 128:
			return # Si se excede el presupuesto, expira la vista sin ocultar una parte del encuentro.
	net.broadcast_world(region,origin,rows)

func _suspend() -> void:
	var nearby := {}
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var e := node as Enemy
		if not e or e.combatant.dead or e.global_position.distance_squared_to(center) > RANGE * RANGE:
			continue
		var key := e.get_instance_id()
		nearby[key] = true
		if not hidden.has(key):
			hidden[key] = [e,e.visible,e.process_mode]
			e.hide()
			e.combatant.set_meta("coop_suspended",true)
			e.process_mode = Node.PROCESS_MODE_DISABLED
	for key: int in hidden.keys():
		if not nearby.has(key):
			_restore(key)

func _restore(key: int) -> void:
	var saved: Array = hidden[key]
	hidden.erase(key)
	if is_instance_valid(saved[0]):
		saved[0].combatant.remove_meta("coop_suspended")
		saved[0].visible = saved[1]
		saved[0].process_mode = saved[2]

func _frame(_sequence: int, zone: String, origin: Vector3, rows: Array) -> void:
	if zone.is_empty() or zone != region or not net.poses.has(net.local_id) or net.poses[net.local_id][2].distance_squared_to(origin) > net.REACH * net.REACH:
		return
	var next := {}
	for entry: Variant in rows:
		if not entry is Array or entry.size() != 6:
			return
		if not (entry[0] is int and entry[1] is String and entry[2] is String and entry[3] is Transform3D and entry[4] is float and entry[5] is String):
			return
		if not entry[3].is_finite() or entry[3].origin.distance_squared_to(origin) > pow(RANGE + 20.0, 2) or entry[3].basis.determinant() <= 0 or entry[3].basis.get_scale().length() > 100:
			return
		if not is_finite(entry[4]) or entry[4] < 0 or entry[4] > 1 or entry[1].length() > 96 or entry[2].length() > 128 or entry[5].length() > 96:
			return
		var d := Database.get_def(&"enemy",StringName(entry[1])) as EnemyDefinition
		if not d or next.has(entry[0]) or (latest.has(entry[0]) and latest[entry[0]][1] != entry[1]):
			return
		next[entry[0]] = entry
	center = origin
	expires = Time.get_ticks_msec() + 1200
	latest = next
	_suspend()
	for key: int in replicas.keys():
		if not next.has(key):
			_drop(key)
	for key: int in next:
		_apply(key,next[key])

func _apply(key: int, row: Array) -> void:
	if not replicas.has(key):
		var d := Database.get_def(&"enemy",StringName(row[1])) as EnemyDefinition
		var model := EnemyFactory._model(d,1.85)
		preload("res://src/enemies/regalia.gd").weather(model,StringName(row[2]))
		preload("res://src/enemies/variedad.gd").vestir(model,StringName(row[2]))
		add_child(model)
		model.global_transform = row[3]
		var players := model.find_children("*","AnimationPlayer",true,false)
		if players:
			model.set_meta("clip_player",players[0])
		var hp := Label3D.new()
		hp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		hp.position.y = 2.3
		hp.visibility_range_end = 120.0 if d.boss else 28.0
		hp.set_meta("who", d.display_name + " · " if d.boss else "")
		model.add_child(hp)
		model.set_meta("life_label",hp)
		replicas[key] = model
	var actor: Node3D = replicas[key]
	var label: Label3D = actor.get_meta("life_label")
	label.text = "%s%d%%" % [label.get_meta("who"), roundi(row[4]*100)]
	if actor.has_meta("clip_player"):
		var anim: AnimationPlayer = actor.get_meta("clip_player")
		if row[5] != "" and anim.has_animation(row[5]) and anim.current_animation != row[5]:
			anim.play(row[5],0.12)

func _drop(key: int) -> void:
	replicas[key].queue_free()
	replicas.erase(key)

func clear() -> void:
	for key: int in hidden.keys():
		_restore(key)
	for key: int in replicas.keys():
		_drop(key)
	latest.clear()
	expires = 0
