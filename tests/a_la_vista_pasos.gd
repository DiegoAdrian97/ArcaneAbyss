extends "res://tests/partida_bot_pasos.gd"
## Ningún enemigo de la cripta puede terminar donde no se lo ve ni se lo alcanza: en una pared, bajo el piso o tapado.
##   T=900 tools/gd run --fixed-fps 60 -s res://tests/a_la_vista.gd

var bad := {}

func _run() -> void:
	GameSession.new_game(0, "Vista", &"dificil")
	await SceneRouter.start_game(0)
	await loaded()
	for s: int in [990016531, 7, 4242]:
		await SceneRouter.goto_dungeon({&"id": &"cripta_fractura", &"active": true, &"seed": s, &"stratum": 0, &"depth": 1, &"modifiers": []})
		await frames(30)
		buff()
		for id: int in dungeon.encounters:
			var enc := dungeon.encounters[id] as DungeonEncounter
			if enc.boss:
				continue
			await teleport(room_center(id))
			enc.activate(World.current.actors)
			# Un invocador extra pegado a cada pared: sus esbirros no pueden nacer del otro lado.
			for p: Vector3 in enc.points.get(&"ranged", []):
				enc.alive.append(EnemyFactory.spawn(&"invocador", 3, p, {"group": StringName(enc.name)}))
			for e: Enemy in enc.alive:
				if is_instance_valid(e):
					e.engage(player.combatant)
			for t in 16:
				var spots: Array = enc.points.get(&"melee", [room_center(id)])
				await teleport(spots[t % spots.size()])
				player.combatant.health = player.combatant.max_health()
				await frames(45)
				for n: Node in get_tree().get_nodes_in_group(&"enemies"):
					_look_at(n as Enemy, enc.name)
			for n: Node in get_tree().get_nodes_in_group(&"enemies"):
				n.queue_free()
			await frames(3)
		print("semilla %d lista" % s)
	for k: String in bad:
		print("FALLA ", k, "  ", bad[k])
	print("a la vista: %d fallas" % bad.size())
	get_tree().quit(1 if bad else 0)

func _look_at(e: Enemy, room: String) -> void:
	if e == null or e.is_dead() or e.global_position.distance_to(player.global_position) > 40.0:
		return
	var why := ""
	var space := e.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.12
	q.shape = ball
	q.collision_mask = 1
	q.transform.origin = e.global_position + Vector3.UP * float(e.get_meta(&"height")) * 0.6
	if not space.intersect_shape(q, 1).is_empty():
		why = "metido en una pared"
		var hits := space.intersect_shape(q, 1)
		if OS.has_environment("DETALLE"):
			print("PARED ", e.def.id, " ", room, " ", e.global_position.snappedf(0.01), " ", e.home.snappedf(0.01), " ", e.state, " ", (hits[0].collider as Node).get_path() if hits else "")
	elif space.intersect_ray(PhysicsRayQueryParameters3D.create(e.global_position + Vector3.UP, e.global_position + Vector3.DOWN * 4.0, 1)).is_empty():
		why = "sin piso debajo"
	# Las caras, tocas y barbas que no tocaron quedan ocultas (Variedad): cuentan solo las mallas que se dibujan.
	var shown := EnemyFx.meshes(e.model).filter(func(m: MeshInstance3D) -> bool: return m.is_visible_in_tree())
	if shown.is_empty():
		why = "invisible (ninguna malla a la vista)"
	for m: MeshInstance3D in shown:
		if m.transparency > 0.5:
			why = "casi invisible (transparencia %.2f)" % m.transparency
	if why != "":
		var key := "%s: %s" % [e.def.id, why]
		if not bad.has(key):
			bad[key] = "%s, en %s, estado %s" % [room, e.global_position.round(), e.state]
