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
