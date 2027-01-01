extends "res://tests/partida_bot_pasos.gd"

func _run() -> void:
	World.stream = false
	GameSession.new_game(0, "Vida", &"normal")
	GameSession.world.region = &"ciudad"
	await SceneRouter.start_game(0)
	await loaded()
	await frames(60)
	var life := get_tree().root.find_children("VidaAgujas", "CityLife", true, false)[0] as CityLife
	var p := GameSession.player as Player
	p.set_physics_process(false)
	p.global_position = life.global_position + Vector3(33, 1.0, 9)
	var bad := 0
	for m: Node3D in life.get_children().filter(func(n: Node) -> bool: return n is Marker3D):
		var near := life._ground(m.global_position)
		var flat := Vector2(near.x - m.global_position.x, near.z - m.global_position.z).length()
		var way := NavigationServer3D.map_get_path(life.get_world_3d().navigation_map, life._ground(life._strolls[0]), near, true)
		if way.is_empty() or way[-1].distance_to(near) > 0.5:
			bad += 1
			print("FALLA punto ", m.name, " encerrado: no se llega desde la plaza")
		if flat > (1.5 if m.name.begins_with("paseo") else 0.6) or absf(near.y - m.global_position.y) > 0.8:
			bad += 1
			print("FALLA punto ", m.name, " a ", snappedf(near.distance_to(m.global_position), 0.1), " m de lo caminable", m.position)
	for i in 90:
		await get_tree().process_frame
	var visited := {}
	var walked := {}
	var last := {}
	var t0 := Time.get_ticks_msec()
	var total := 30 * 240
	for i in total:
		await get_tree().physics_frame
		for id: String in life._taken:
			var w: Passerby = life._taken[id]
			if w.arrived():
				visited[id] = true
		# Muestrear también durante la marcha, no sólo en la posición final.
		if i % 30 == 0:
			for w in life._walkers:
				if w._speed > 0.0:
					bad += _check_floor(w)
				walked[w] = float(walked.get(w, 0.0)) + (w.global_position.distance_to(last[w]) if last.has(w) else 0.0)
				last[w] = w.global_position
	print("gente ", life._walkers.size(), ", corrillos ", life._groups.size(), ", locales visitados ", visited.size(), "/", life._shops.size(),
		", ", snappedf((Time.get_ticks_msec() - t0) / float(total), 0.01), " ms por cuadro")
	var looks := {}
	var civilians := 0
	for w in life._walkers:
		var near := life._ground(w.global_position)
		if near.distance_to(w.global_position) > 0.9:
			bad += 1
			print("FALLA ", w.body, " fuera de lo caminable, ", snappedf(near.distance_to(w.global_position), 0.1))
		if w.is_physics_processing() and not is_inf(w.busy) and float(walked[w]) < 25.0:
			bad += 1
			print("FALLA ", w.body, " casi no caminó: ", snappedf(walked[w], 0.1), " en ", (w.global_position - life.global_position).snappedf(0.1))
		if w.body != &"guardia": # los guardias van de uniforme: todos con la misma cara
			civilians += 1
			looks["%s/%s/%s" % [w.aspect[&"cara"], w.aspect[&"pelo"], w.aspect[&"color"]]] = true
	if looks.size() < civilians - 1 or visited.size() < 8:
		bad += 1
		print("FALLA caras repetidas o locales sin clientes: ", looks.size(), " ", visited.keys())
	for w in life._walkers: # los pies en el piso, no en la malla de navegación
		bad += _check_floor(w)
	# Adentro de una caja que tapa, el mundo de afuera desaparece: nadie puede estar parado en una.
	var boxes := get_tree().root.find_children("*", "OccluderInstance3D", true, false).filter(func(o: Node) -> bool: return (o as OccluderInstance3D).occluder is BoxOccluder3D)
	for spot: Node3D in get_tree().get_nodes_in_group(&"spots") + get_tree().get_nodes_in_group(&"npcs") + life.get_children():
		for o: OccluderInstance3D in boxes:
			var at := (o.global_transform.affine_inverse() * (spot.global_position + Vector3.UP * 1.65)).abs()
			var half := (o.occluder as BoxOccluder3D).size * 0.5
			if at.x < half.x and at.y < half.y and at.z < half.z:
				bad += 1
				print("FALLA ", spot.name, " queda adentro de una caja que tapa el exterior")
	# Lo mismo en cualquier lugar al que se pueda llegar caminando.
	for x in range(-120, 121, 2):
		for z in range(-116, 117, 2):
			var near := life._ground(life.global_position + Vector3(x, 0, z))
			var eye := near + Vector3.UP * 1.65
			if Vector2(near.x - life.global_position.x - x, near.z - life.global_position.z - z).length() > 0.7:
				continue
			for o: OccluderInstance3D in boxes:
				var at := (o.global_transform.affine_inverse() * eye).abs()
				var half := (o.occluder as BoxOccluder3D).size * 0.5
				if at.x < half.x and at.y < half.y and at.z < half.z and _reached(life._ground(life._strolls[0]), near):
					bad += 1
					print("FALLA se camina adentro de una caja que tapa: ", Vector2(x, z), " ", o.global_position - life.global_position, " ", (o.occluder as BoxOccluder3D).size, " ", o.global_transform.affine_inverse() * eye)
	print("ciudad viva: %d fallas" % bad)
	get_tree().quit(1 if bad else 0)

## Se llega a pie, sin el tope de polígonos.
func _reached(from: Vector3, to: Vector3) -> bool:
	var ask := NavigationPathQueryParameters3D.new()
	ask.map = (get_tree().root.find_children("*", "Node3D", true, false)[0] as Node3D).get_world_3d().navigation_map
	ask.start_position = from
	ask.target_position = to
	ask.path_search_max_polygons = 0
	var out := NavigationPathQueryResult3D.new()
	NavigationServer3D.query_path(ask, out)
	return not out.path.is_empty() and out.path[-1].distance_to(to) < 0.5

func _check_floor(w: Passerby) -> int:
	var from := w.global_position + Vector3.UP * 0.7
	var hit := w.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 1.7, 1, [w.get_rid()]))
	var feet: float = w.global_position.y + w._model.position.y
	if w.is_physics_processing() and not hit.is_empty() and hit.collider is StaticBody3D and absf(feet - hit.position.y) > 0.12:
		print("FALLA ", w.body, " a ", snappedf(feet - hit.position.y, 0.01), " m del piso")
		return 1
	return 0
