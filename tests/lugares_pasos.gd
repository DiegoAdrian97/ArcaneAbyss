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
		for s in q.steps:
			var p := QuestPlaces.of_step(s)
			if p.is_empty() and s.type != &"cast" and s.target != &"madera": # madera: cualquier árbol
				bad += 1
			print("%-22s %-14s -> %s" % [q.id, s.id, "%s %s" % [p.name, p.pos.round()] if not p.is_empty() else "SIN LUGAR"])
		print("%-22s entrega        -> %s" % [q.id, QuestPlaces.turn_in(q.id).get("name", "-")])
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
