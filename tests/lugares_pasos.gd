extends Node
## Cada paso de las misiones de una región tiene que poder señalarse en el mapa: lugares.gd [-- ciudad]
var region: StringName = &"valle"
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveService.dir = "user://test/lugares"
	if OS.get_cmdline_user_args().has("ciudad"):
		region = &"ciudad"
	GameSession.new_game(0, "Prueba", &"normal")
	GameSession.world.region = region
	await SceneRouter.start_game(0)
	for i in 5:
		await get_tree().physics_frame
	var bad := 0
	for q: QuestDefinition in Database.all(&"quest"):
		if q.region != region:
			continue
		if String(q.giver).begins_with("instructor_"):
			await _instructor(q.giver)
		for k in q.steps.size():
			var s: QuestStep = q.steps[k]
			# Con el paso en curso: los objetos de misión se habilitan recién ahí.
			GameSession.character.quests = {q.id: {&"state": &"activa", &"step": k, &"progress": 0}} as Dictionary[StringName, Dictionary]
			EventBus.quest_updated.emit(q.id)
			var p := QuestPlaces.of_step(s)
			if s.type == &"interact" and s.target != &"heraldo_nido": # el grifo recién está cuando termina de llegar volando
				var there := get_tree().get_nodes_in_group(&"interactable").filter(func(n: Node) -> bool: return (n as Interactable).quest_id == s.target or (n as Interactable).uid == s.target)
				if not there.is_empty() and (p.is_empty() or not there.has(p.node)):
					bad += 1
					print("NO MARCA EL OBJETO ", q.id, " ", s.id)
			if p.is_empty() and s.type != &"cast" and not s.target in [&"madera", region]: # madera: cualquier árbol
				bad += 1
			elif not p.is_empty() and p.name == "":
				bad += 1
				print("SIN NOMBRE ", q.id, " ", s.id)
			var area := QuestPlaces.find(s.marker)
			print("%-22s %-14s -> %s" % [q.id, s.id, "%s %s%s" % [p.name, p.pos.round(), "" if area.is_empty() else "  a %d m del centro del lugar" % roundi((p.pos as Vector2).distance_to(area.pos))] if not p.is_empty() else "SIN LUGAR"])
		print("%-22s entrega        -> %s" % [q.id, QuestPlaces.turn_in(q.id).get("name", "-")])
	if region == &"valle":
		bad += _heads()
	GameSession.character.quests[&"m1_despertar"] = {&"state": &"completada", &"step": 11, &"progress": 0}
	print("ofrecen: ", QuestPlaces.offers().map(func(o: Dictionary) -> String: return "%s:%s" % [o.place.name, o.quest]))
	for i in 240:
		await get_tree().physics_frame
	var map := World.current.get_world_3d().navigation_map
	var since := Time.get_ticks_msec()
	for i in 2000: # la malla de caminar se publica en otro hilo
		OS.delay_msec(10)
		if NavigationServer3D.map_get_closest_point(map, GameSession.player.global_position).distance_to(GameSession.player.global_position) < 4.0:
			break
		await get_tree().process_frame
	var from := NavigationServer3D.map_get_closest_point(map, GameSession.player.global_position + (Vector3(20, 0, -20) if region == &"valle" else Vector3.ZERO))
	print("la malla tardó %d ms más" % (Time.get_ticks_msec() - since))
	var goals := get_tree().get_nodes_in_group(&"interactable")
	if region != &"valle":
		goals.append_array(get_tree().get_nodes_in_group(&"spawners") + get_tree().get_nodes_in_group(&"npcs"))
	for n: Node in goals:
		if (region == &"valle" and not n is ResourceNode) or Region.id_of(n) != region: # la vecina puede estar cargada
			continue
		if Region.of(n) is Sector: # la tierra de alrededor tiene su grilla aparte, sin unir a la navmesh de la zona
			continue
		var ask := NavigationPathQueryParameters3D.new() # sin el tope de polígonos: cruza el mapa entero
		ask.map = map
		ask.start_position = from
		ask.target_position = (n as Node3D).global_position
		ask.path_search_max_polygons = 0
		var answer := NavigationPathQueryResult3D.new()
		NavigationServer3D.query_path(ask, answer)
		var path := answer.path
		var at := (n as Node3D).global_position
		var short := INF if path.is_empty() else Vector2(path[-1].x - at.x, path[-1].z - at.z).length()
		if short > (1.8 if region == &"valle" else 2.4):
			bad += 1
			print("INALCANZABLE ", n.name, " ", at.round(), " queda a %.1f, en %s" % [short, "-" if path.is_empty() else str(path[-1])])
	print("lugares: %d fallas" % bad)
	get_tree().quit(1 if bad else 0)

## En el mundo solo está el instructor de la clase del jugador: se cambia de clase para marcar sus misiones.
func _instructor(id: StringName) -> void:
	var trial := get_tree().get_first_node_in_group(&"class_trial") as ClassTrial
	if is_instance_valid(trial.instructor):
		if trial.instructor.npc_id == id:
			return
		trial.instructor.free()
		trial._dummy.free()
	GameSession.character.hero_class = String(id).trim_prefix("instructor_").capitalize()
	trial._spawn_instructor()
	await get_tree().physics_frame
	QuestPlaces.forget()

## Las tres cabezas con precio, una por una: muerta una, la marca pasa a otra que siga viva.
func _heads() -> int:
	GameSession.character.quests = {&"v7_cabezas": {&"state": &"activa", &"step": 0, &"progress": 0}} as Dictionary[StringName, Dictionary]
	var step := QuestService.current_step(&"v7_cabezas")
	var seen := {}
	for i in 3:
		var sp := QuestPlaces.of_step(step).get("node") as EnemySpawner
		if sp == null or sp.elite_chance < 1.0 or seen.has(sp):
			print("CABEZA MAL MARCADA ", i, " ", sp.spawner_id if sp else &"-")
			return 1
		seen[sp] = true
		GameSession.world.killed_unique[sp.enemy_uid(0)] = GameSession.world.day
	GameSession.world.killed_unique.clear()
	return 0
