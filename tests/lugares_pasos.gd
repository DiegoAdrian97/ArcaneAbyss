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
	print("lugares: %d fallas" % bad)
	get_tree().quit(1 if bad else 0)
