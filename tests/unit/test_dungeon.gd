extends "res://tests/test_case.gd"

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
