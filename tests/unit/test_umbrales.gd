extends "res://tests/test_case.gd"
## Las siete regiones de los umbrales: arman, se puede caminar hasta el jefe y sus datos existen.

const Realms := preload("res://src/world/umbrales.gd")


func test_datos() -> void:
	for id: StringName in Realms.IDS:
		var def := Database.get_def(&"region", id) as RegionDefinition
		ok(def != null and def.level_min < def.level_max, "%s: región" % id)
		ok(Database.get_def(&"loot", id) != null, "%s: botín" % id)
		ok(ResourceLoader.exists("res://data/region_ambiente/%s.tres" % id), "%s: ambiente" % id)
		for e: Dictionary in def.enemies:
			ok(Database.get_def(&"enemy", StringName(e.id)) != null, "%s: %s" % [id, e.id])
	for id: StringName in Realms.LORDS:
		var lord := Database.get_def(&"enemy", id) as EnemyDefinition
		for a: Dictionary in lord.attacks: # con una forma que no existe el golpe se anuncia pero nunca pega
			ok(StringName(a.shape) in [&"arc", &"area", &"nova"], "%s: %s" % [id, a.shape])
			ok(a.shape != &"nova" or float(a.range) <= float(a.radius) + 0.5, "%s: la onda llega a quien la dispara" % id)
		ok(lord != null and lord.boss and ResourceLoader.exists(lord.scene_path), "%s: jefe con cuerpo" % id)


func test_se_llega_al_jefe() -> void:
	for id: StringName in Realms.IDS:
		GameSession.character.level = 40
		var realm := Realms.new()
		realm.region_id = id
		tree.root.add_child(realm)
		var net: NavigationRegion3D
		for i in 3000:
			net = realm.get_node_or_null(^"Navegacion")
			if net:
				break
			await tree.process_frame
		ok(net != null and net.navigation_mesh.get_polygon_count() > 10, "%s: malla de caminos" % id)
		var map := realm.get_world_3d().navigation_map
		var goal := Vector3(0, 0, -68)
		var way := PackedVector3Array()
		for i in 120: # el mapa se actualiza solo, unos cuadros después
			await tree.physics_frame
			way = NavigationServer3D.map_get_path(map, Vector3(0, 0.2, 76), goal, true)
			if way.size() > 1:
				break
		ok(way.size() > 1 and way[-1].distance_to(goal) < 3.0, "%s: camino hasta el jefe (%s)" % [id, way[-1] if way.size() else "ninguno"])
		realm.free()


func test_correr_no_roba_los_atajos() -> void:
	var c := GameSession.character
	var before := c.loadout.duplicate()
	var input := PlayerInput.new()
	c.loadout.erase(CharacterState.slot_at(22))
	ok(input._equipped(&"rapido_1"), "el 1 siempre")
	ok(not input._equipped(&"tecnica_23"), "Shift+1 vacío deja pasar el 1")
	c.loadout = before
	input.free()
