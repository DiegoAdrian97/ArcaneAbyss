extends "res://tests/test_case.gd"

func cleanup() -> void:
	# Las arenas se destruyen antes de que terminen los avisos sonoros.
	for sound in AudioService.get_children():
		if sound is AudioStreamPlayer3D and sound.stream is AudioStreamWAV:
			sound.stop()
			sound.queue_free()
	super()

func test_tower() -> void:
	GameSession.character.level = 100
	Expedition.start(&"estrato_1", 1, [], 321, &"", 3, false, true)
	var first := Expedition.current_scale()
	Expedition.extract()
	eq(Expedition.next_floor(), 1, "Salir sin jefe")
	Expedition.start(&"estrato_1", 1, [], 321, &"", 3, false, true)
	GameSession.world.expedition[&"victory"] = true
	Expedition.extract()
	eq(Expedition.next_floor(), 2, "Piso conquistado")
	ok(Expedition.scaling(2, 1, 3) > first, "Escala")
	eq(Expedition.current_scale(), 1.0, "Exterior")

func test_weekly_run() -> void:
	var weekly := Expedition.weekly()
	Expedition.start(&"estrato_1", 1, [weekly], 321, &"", 2, true)
	eq(Expedition.tier(), 2, "Pesadilla")
	ok(Expedition.reward_mult() >= 1.75, "multiplicador")
	GameSession.world.expedition[&"victory"] = true
	Expedition.extract()
	eq(InventoryService.count_of(&"sello_cenit"), 1, "sello")
	Expedition.start(&"estrato_1", 1, [weekly], 442, &"", 1)
	EventBus.player_died.emit()
	GameSession.world.expedition[&"victory"] = true
	Expedition.extract()
	eq(GameSession.character.stats_log[&"runs"][0][3], 1, "muerte registrada")
	eq(InventoryService.count_of(&"sello_cenit"), 1, "sin duplicar premio")
	eq(Expedition.tier(), 0, "restaurar dificultad")

func test_star_eater() -> void:
	var room := Node3D.new()
	tree.root.add_child(room)
	_nodes.append(room)
	var boss := EnemyFactory.spawn(&"devorador_estrellas", 10, Vector3.ZERO, {"parent":room}) as Boss
	var hero := actor(Combatant.Faction.PLAYER, 500, Vector3(2,0,1))
	boss.start_fight(hero)
	eq(boss.get("plates").size(), 4, "plataformas")
	for i in 3:
		boss.combatant.health = boss.combatant.max_health() * (0.75 - 0.25 * i)
		boss.tick_extra(1.5)
		eq(boss.phase, i + 2, "fase")
		if i == 0:
			ok(is_instance_valid(boss.get("core")), "núcleo")
	eq(boss.get("plates").size(), 0, "derrumbe")
	boss.reset_fight()
	eq(boss.phase, 1, "reinicio")

func test_outdoor_sites_and_river() -> void:
	var events := (load("res://src/world/outdoor_events.gd") as GDScript).new() as Node3D
	tree.root.add_child(events)
	_nodes.append(events)
	events.call("_ruin", Vector3.ZERO, 3)
	events.call("_ruin", Vector3(20,0,0), 5)
	var cave := events.get_child(0)
	var wall := cave.find_children("*", "SecretWall", false, false)
	ok(not wall.is_empty(), "entrada oculta")
	var river := RiverVoice.new()
	river.points = PackedVector3Array([Vector3(0,3,0), Vector3(0,2,4)])
	events.add_child(river)
	ok(river.current_at(Vector3.ZERO).z > 0.9, "corriente en escena existente")
	var land := Region.new()
	GameSession.world.day = 22
	GameSession.world.hour = 12
	events.call("_seasonal_weather", land)
	eq(GameSession.world.weather, &"nieve", "invierno")
	land.free()

func test_lunar_boss() -> void:
	var room := Node3D.new()
	tree.root.add_child(room)
	_nodes.append(room)
	var boss := EnemyFactory.spawn(&"coloso_lunar", 10, Vector3.ZERO, {"parent":room}) as BossColoso
	var hero := actor(Combatant.Faction.PLAYER, 500, Vector3(2,0,1))
	boss.start_fight(hero)
	ok(boss.intact_plates() > 0, "placas del vigía")
	boss.combatant.health = boss.combatant.max_health() * 0.74
	boss.tick_extra(1.5)
	eq(boss.phase, 2, "marea lunar")
	boss.reset_fight()

func test_crypt_500_seeds() -> void:
	_many(&"cripta", 500)

func test_abyss_500_seeds() -> void:
	_many(&"abismo", 500)

func _many(template: StringName, n: int) -> void:
	var worst := 0
	var bad: Array = []
	for s in n:
		var t := Time.get_ticks_usec()
		var l := DungeonGenerator.generate(template, s, 7, 3)
		worst = maxi(worst, Time.get_ticks_usec() - t)
		if l.is_empty() or not DungeonGenerator.validate(l).is_empty():
			bad.append(s)
	ok(bad.is_empty(), "semillas inválidas: %s" % str(bad.slice(0, 10)))
	ok(worst < 200000, "peor generación %d us" % worst)
	print("  %s: peor %.1f ms" % [template, worst / 1000.0])

func test_same_seed_same_layout() -> void:
	eq(var_to_str(DungeonGenerator.generate(&"cripta", 7)), var_to_str(DungeonGenerator.generate(&"cripta", 7)), "determinista")

func test_crypt_graph() -> void:
	var l := DungeonGenerator.generate(&"cripta", 3)
	var roles := {}
	for r: Dictionary in l.rooms:
		roles[r.role] = int(roles.get(r.role, 0)) + 1
	for role: StringName in [&"entrada", &"bifurcacion", &"cofre", &"santuario", &"elite", &"arena"]:
		eq(int(roles.get(role, 0)), 1, String(role))

func test_validator_detects_broken() -> void:
	var l := DungeonGenerator.generate(&"cripta", 1)
	l.rooms[1].cell = l.rooms[0].cell
	ok(not DungeonGenerator.validate(l).is_empty(), "detecta solape")

func test_room_scenes_match_catalog() -> void:
	for id: StringName in RoomCatalog.ROOMS:
		var def: Dictionary = RoomCatalog.ROOMS[id]
		ok(ResourceLoader.exists(RoomCatalog.PATH % id), "falta escena %s" % id)
		var room := RoomCatalog.scene(id).instantiate() as RoomTemplate
		eq(room.size, def.size, "%s huella" % id)
		eq(room.sockets().size(), (def.sockets as Array).size(), "%s bocas" % id)
		for s in room.sockets():
			var d: Array = def.sockets[s.index]
			eq([s.cell.x, s.cell.y, s.dir, s.level], d, "%s boca %d" % [id, s.index])
		if def.role != &"pasillo" and def.role != &"entrada":
			ok(not room.markers(&"centro").is_empty(), "%s sin centro" % id)
		room.free()

## Un puesto metido en una tarima o una columna deja al enemigo escondido y a cubierto de todos los golpes.
func test_spawn_points_are_clear() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	for id: StringName in RoomCatalog.ROOMS:
		var room := RoomCatalog.scene(id).instantiate() as RoomTemplate
		tree.root.add_child(room)
		room.assemble([])
		await tree.physics_frame
		await tree.physics_frame
		var space := room.get_world_3d().direct_space_state
		for x in room.size.x:
			for z in room.size.y:
				var top := Vector3((x + 0.5) * RoomTemplate.CELL, room.height, (z + 0.5) * RoomTemplate.CELL)
				var ray := PhysicsRayQueryParameters3D.create(top - Vector3.UP, top + Vector3.UP, 1)
				ok(not space.intersect_ray(ray).is_empty(), "%s: techo abierto en %s" % [id, top])
				for side in DungeonGenerator.DIRS:
					var neighbor := Vector2i(x, z) + (side as Vector2i)
					if Rect2i(Vector2i.ZERO, room.size).has_point(neighbor):
						continue
					var edge := Vector3(side.x, 0, side.y) * RoomTemplate.CELL * 0.5
					for y: float in [1.1, room.height - 0.5]:
						var start := Vector3(top.x, y, top.z)
						var wall := PhysicsRayQueryParameters3D.create(start, start + edge * 1.2, 1)
						ok(not space.intersect_ray(wall).is_empty(), "%s: pared abierta %s %s" % [id, start, side])
		for role: StringName in [&"melee", &"ranged", &"heavy", &"elite", &"boss"]:
			for m in room.markers(role):
				var q := PhysicsShapeQueryParameters3D.new()
				var body := CapsuleShape3D.new()
				body.radius = 0.5
				body.height = 1.7
				q.shape = body
				q.collision_mask = 1
				q.transform.origin = m.global_position + Vector3.UP * 1.05
				ok(space.intersect_shape(q, 1).is_empty(), "%s: puesto %s tapado en %s" % [id, role, m.position])
				var floor_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(m.global_position + Vector3.UP, m.global_position + Vector3.DOWN * 0.5, 1))
				ok(not floor_hit.is_empty(), "%s: puesto %s sin piso en %s" % [id, role, m.position])
		room.free()

func test_gravedad_normal() -> void:
	ok(Expedition.modifier_defs([&"gravedad_baja"]).is_empty(), "ignora modificador retirado")
