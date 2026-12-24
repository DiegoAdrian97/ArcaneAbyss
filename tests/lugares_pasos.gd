extends Node
## Cada paso de las misiones del valle tiene que poder señalarse en el mapa.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveService.dir = "user://test/lugares"
	GameSession.new_game(0, "Prueba", &"normal")
	await SceneRouter.start_game(0)
	for i in 5:
		await get_tree().physics_frame
	var bad := 0
	for q: QuestDefinition in Database.all(&"quest"):
		if q.region != &"valle":
			continue
		for k in q.steps.size():
			var s: QuestStep = q.steps[k]
			# Con el paso en curso: los objetos de misión se habilitan recién ahí.
			GameSession.character.quests = {q.id: {&"state": &"activa", &"step": k, &"progress": 0}} as Dictionary[StringName, Dictionary]
			EventBus.quest_updated.emit(q.id)
			var p := QuestPlaces.of_step(s)
			if s.type == &"interact":
				var there := get_tree().get_nodes_in_group(&"interactable").filter(func(n: Node) -> bool: return (n as Interactable).quest_id == s.target or (n as Interactable).uid == s.target)
				if not there.is_empty() and (p.is_empty() or not there.has(p.node)):
					bad += 1
					print("NO MARCA EL OBJETO ", q.id, " ", s.id)
			if p.is_empty() and s.type != &"cast" and s.target != &"madera": # madera: cualquier árbol
				bad += 1
			elif not p.is_empty() and p.name == "":
				bad += 1
				print("SIN NOMBRE ", q.id, " ", s.id)
			var area := QuestPlaces.find(s.marker)
			print("%-22s %-14s -> %s" % [q.id, s.id, "%s %s%s" % [p.name, p.pos.round(), "" if area.is_empty() else "  a %d m del centro del lugar" % roundi((p.pos as Vector2).distance_to(area.pos))] if not p.is_empty() else "SIN LUGAR"])
		print("%-22s entrega        -> %s" % [q.id, QuestPlaces.turn_in(q.id).get("name", "-")])
	bad += _heads()
	GameSession.character.quests[&"m1_despertar"] = {&"state": &"completada", &"step": 11, &"progress": 0}
	print("ofrecen: ", QuestPlaces.offers().map(func(o: Dictionary) -> String: return "%s:%s" % [o.place.name, o.quest]))
	for i in 240:
		await get_tree().physics_frame
	var map := World.current.get_world_3d().navigation_map
	for n: Node in get_tree().get_nodes_in_group(&"interactable"):
		var r := n as ResourceNode
		if r:
			var path := NavigationServer3D.map_get_path(map, GameSession.player.global_position + Vector3(20, 0, -20), r.global_position, true)
			if path.is_empty() or path[-1].distance_to(r.global_position) > 1.8:
				bad += 1
				print("INALCANZABLE ", r.kind, " ", r.global_position.round())
	print("lugares: %d fallas" % bad)
	get_tree().quit(1 if bad else 0)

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
