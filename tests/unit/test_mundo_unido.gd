extends "res://tests/test_case.gd"
## El mundo unido: costuras sin escalón en las bocas, navmesh de una región a la otra y carga de las cinco.

const IDS: Array[String] = ["valle", "ciudad", "marjal", "cordillera"]
## Bocas: [región, x, z, región vecina, ancho a cada lado, sobre qué eje corre la costura]; metros del mundo.
const BOCAS: Array = [
	["valle", 0, 384, "ciudad", 8, "x"],
	["ciudad", -544, 942, "marjal", 8, "z"],
	["ciudad", 544, 914, "cordillera", 8, "z"],
]


func _data(id: String) -> TerrainData:
	return load("res://assets/regions/%s/altura.res" % id) as TerrainData


func test_costuras_en_las_bocas() -> void:
	for b: Array in BOCAS:
		var a := _data(b[0])
		var c := _data(b[3])
		var ao := Continent.origin_of(StringName(b[0]))
		var co := Continent.origin_of(StringName(b[3]))
		var worst := 0.0
		for k in range(-int(b[4]), int(b[4]) + 1):
			var at := Vector2(b[1] + k, b[2]) if b[5] == "x" else Vector2(b[1], b[2] + k)
			worst = maxf(worst, absf(a.height_at(at.x - ao.x, at.y - ao.z) - c.height_at(at.x - co.x, at.y - co.z)))
		ok(worst <= 0.02, "%s-%s: escalón de %.3f m" % [b[0], b[3], worst])
		print("    costura %s-%s: %.4f m" % [b[0], b[3], worst])


func test_navmesh_de_region_a_region() -> void:
	var map := NavigationServer3D.map_create()
	NavigationServer3D.map_set_use_async_iterations(map, false)
	NavigationServer3D.map_set_cell_size(map, 0.4)
	NavigationServer3D.map_set_cell_height(map, 0.2)
	NavigationServer3D.map_set_active(map, true)
	var rids: Array[RID] = []
	var entries := {}
	for id in IDS:
		var region := (load("res://scenes/regions/%s.tscn" % id) as PackedScene).instantiate() as Region
		var origin := Continent.origin_of(StringName(id))
		for piece: NavigationRegion3D in region.find_children("Navegacion*", "NavigationRegion3D", false, false):
			var nav := NavigationServer3D.region_create()
			NavigationServer3D.region_set_use_async_iterations(nav, false)
			NavigationServer3D.region_set_use_edge_connections(nav, piece.use_edge_connections)
			NavigationServer3D.region_set_transform(nav, Transform3D(Basis.IDENTITY, origin))
			NavigationServer3D.region_set_navigation_mesh(nav, piece.navigation_mesh)
			NavigationServer3D.region_set_map(nav, map)
			rids.append(nav)
		for marker: Node3D in region.get_node(^"Entradas").get_children():
			entries["%s/%s" % [id, marker.name]] = origin + marker.position
		region.free()
	NavigationServer3D.map_force_update(map)
	for way: Array in [["valle/inicio", "ciudad/inicio"], ["ciudad/inicio", "marjal/ciudad"], ["ciudad/inicio", "cordillera/ciudad"]]:
		var goal: Vector3 = entries[way[1]]
		var query := NavigationPathQueryParameters3D.new()
		query.map = map
		query.start_position = NavigationServer3D.map_get_closest_point(map, entries[way[0]])
		query.target_position = goal
		query.path_search_max_polygons = 0
		var result := NavigationPathQueryResult3D.new()
		NavigationServer3D.query_path(query, result)
		var path := result.path
		var left := INF if path.is_empty() else Vector2(path[-1].x - goal.x, path[-1].z - goal.z).length()
		ok(left < 4.0, "de %s a %s: corta a %.1f m en %s" % [way[0], way[1], left, "-" if path.is_empty() else str(path[-1].round())])
		print("    %s -> %s: %d puntos, llega a %.2f m" % [way[0], way[1], path.size(), left])
	for nav in rids:
		NavigationServer3D.free_rid(nav)
	NavigationServer3D.free_rid(map)


func test_carga_y_suelta_las_cinco() -> void:
	var defs := Continent.built()
	eq(defs.size(), 5, "regiones construidas")
	for def in defs:
		var here := def.origin
		eq(Continent.plan(defs, [], &"", here, 400.0)[0], def.id, "no carga " + def.id)
		eq(Continent.plan(defs, [def.id], &"", here + Vector3(9000, 0, 9000), 400.0)[1], def.id, "no suelta " + def.id)
