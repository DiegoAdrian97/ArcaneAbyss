extends "res://tests/test_case.gd"
## Marjal de los Ecos: lo que piden sus misiones existe, se llega a pie, nada flota y las misiones se completan.

const SCENE := "res://scenes/regions/marjal.tscn"
const Negra := preload("res://src/world/build/poi_marjal_negra.gd")
const Fatuo := preload("res://src/world/build/poi_marjal_fatuo.gd")
const Jefe := preload("res://src/world/build/poi_marjal_jefe.gd")
const Paso := preload("res://src/world/build/poi_marjal_paso.gd")
const INTERACTS: Array[String] = ["piedra_eco_1", "piedra_eco_2", "piedra_eco_3", "voz_ahogada_1", "voz_ahogada_2", "voz_ahogada_3",
	"serpentin_osario", "reparar_alambique", "nota_11", "nota_12", "nota_13", "capilla_glifos", "lloronas_glifos"]
const REACH: Array[String] = ["palafitos", "arbol_madre", "osario_flotante", "alambique_marjal", "capilla_hundida", "raiz_hueca"]
const SPOTS: Array[String] = ["palafitos_muelle", "palafitos_cocina", "palafitos_hamaca", "palafitos_barca", "palafitos_secadero", "alambique_marjal"]
const NPCS: Array[String] = ["ona", "ciro", "mara", "beno", "rufina"]


func _collect(node: Node, xf: Transform3D, out: Dictionary) -> void:
	if node is Node3D:
		xf = xf * (node as Node3D).transform
	if node is Interactable:
		var uid := String((node as Interactable).uid).trim_prefix("marjal/")
		out.uids[uid] = xf.origin
		if node is Shrine:
			out.shrines[uid] = xf.origin
		if node is Chest and (node as Chest).tier == "oculto":
			out.secrets += 1
		if node is SecretWall:
			out.secrets += 1
	if node is PuzzleGlyphs:
		out.uids[String((node as PuzzleGlyphs).uid).trim_prefix("marjal/")] = xf.origin
	if node is TriggerZone:
		out.reach[String((node as TriggerZone).reach_id)] = xf.origin + Vector3(0, 2, 0)
	if node is EnemySpawner:
		out.spawners[String((node as EnemySpawner).spawner_id)] = xf.origin
		for id in (node as EnemySpawner).enemy_ids:
			out.enemies[id] = true
	if node is Npc:
		out.npcs[String((node as Npc).npc_id)] = xf.origin
	if node is Marker3D and node.is_in_group(&"spots"):
		out.spots[String(node.name)] = xf.origin
	for c in node.get_children():
		_collect(c, xf, out)


func test_region() -> void:
	ok(ResourceLoader.exists(SCENE), "falta la escena: tools/mundo/build.sh marjal")
	var region := (load(SCENE) as PackedScene).instantiate() as Region
	var found := {"uids": {}, "shrines": {}, "secrets": 0, "reach": {}, "spawners": {}, "enemies": {}, "npcs": {}, "spots": {}}
	_collect(region, Transform3D.IDENTITY, found)
	for id in INTERACTS:
		ok(found.uids.has(id), "falta interactuable " + id)
	for id in REACH:
		ok(found.reach.has(id), "falta zona " + id)
	for id in SPOTS:
		ok(found.spots.has(id), "falta spot " + id)
	for id in NPCS:
		ok(found.npcs.has(id), "falta npc " + id)
	for id: StringName in [&"madre_ecos", &"espectro_pantano"]:
		ok(found.enemies.has(id), "falta enemigo %s" % id)
	ok(found.shrines.size() >= 9, "pocos santuarios")
	ok(found.secrets >= 8, "pocos secretos: %d" % found.secrets)
	ok(found.reach.size() >= 12, "pocos lugares")

	var data := (region.get_node(^"Terrain") as Terrain).data
	# Nada enterrado ni flotando: sobre el suelo, o sobre las tablas (8,55) si ahí hay agua.
	for group: Dictionary in [found.uids, found.npcs, found.spots, found.spawners]:
		for id: String in group:
			var at: Vector3 = group[id]
			var floor_y := data.height_at(at.x, at.z)
			var gap := at.y - floor_y
			if gap > 0.7:
				gap = at.y - maxf(floor_y, 8.55)
			ok(gap > -0.6 and gap < 0.7, "%s no apoya (%.2f)" % [id, at.y - floor_y])

	var map := NavigationServer3D.map_create()
	NavigationServer3D.map_set_use_async_iterations(map, false)
	NavigationServer3D.map_set_cell_size(map, 0.4)
	NavigationServer3D.map_set_cell_height(map, 0.2)
	NavigationServer3D.map_set_active(map, true)
	var navs: Array[RID] = []
	for piece: NavigationRegion3D in region.find_children("Navegacion*", "NavigationRegion3D", false, false):
		var nav := NavigationServer3D.region_create()
		NavigationServer3D.region_set_use_async_iterations(nav, false)
		NavigationServer3D.region_set_map(nav, map)
		NavigationServer3D.region_set_navigation_mesh(nav, piece.navigation_mesh)
		navs.append(nav)
	NavigationServer3D.map_force_update(map)
	var start := NavigationServer3D.map_get_closest_point(map, region.entry(&"ciudad").origin)
	var targets: Dictionary = found.reach.duplicate()
	for group: Dictionary in [found.spots, found.spawners, found.shrines]:
		targets.merge(group)
	for id in INTERACTS:
		if found.uids.has(id):
			targets[id] = found.uids[id]
	for id: String in targets:
		var goal: Vector3 = targets[id]
		var query := NavigationPathQueryParameters3D.new()
		query.map = map
		query.start_position = start
		query.target_position = goal
		query.path_search_max_polygons = 0
		var result := NavigationPathQueryResult3D.new()
		NavigationServer3D.query_path(query, result)
		var path := result.path
		var flat := INF if path.is_empty() else Vector2(path[-1].x - goal.x, path[-1].z - goal.z).length()
		ok(flat < 4.0, "sin camino a %s (queda a %.1f m, corta en %s)" % [id, flat, "-" if path.is_empty() else str(path[-1].round())])
	for nav in navs:
		NavigationServer3D.free_rid(nav)
	NavigationServer3D.free_rid(map)

	# Calzada de entrada sin pendientes de más.
	for x in range(150, 250, 4):
		ok(absf(data.height_at(x + 4, 14) - data.height_at(x, 14)) / 4.0 < 0.3 or x < 176, "desfiladero empinado en x=%d" % x)
	# La costura con la Ciudad, cuando la Ciudad ya tiene su desfiladero.
	var city := load("res://assets/regions/ciudad/altura.res") as TerrainData
	if Paso.open_gorge(city.height_at(-543, 14)):
		for z in range(-240, 241, 8):
			ok(absf(city.height_at(-544, z) - data.height_at(256, z)) < 0.05, "costura abierta en z=%d" % z)
	else:
		print("  (costura sin comprobar: la Ciudad todavía no tiene el desfiladero oeste)")
	region.free()


func test_quests() -> void:
	GameSession.set_flag(&"tutorial_pendiente", false)
	var c := GameSession.character
	c.level = 16
	c.quests[&"m6_agujas"] = {&"state": &"completada", &"step": 0, &"progress": 0}
	ok(QuestService.start(&"m7_ecos"), "m7 no arranca")
	ok(not Jefe.called(QuestService.current_step(&"m7_ecos")), "la Madre aparece antes de tiempo")
	QuestService.notify(&"reach", &"marjal")
	QuestService.notify(&"interact", &"piedra_eco", 3)
	ok(Jefe.called(QuestService.current_step(&"m7_ecos")), "la Madre no aparece")
	QuestService.notify(&"boss", &"madre_ecos")
	QuestService.notify(&"interact", &"charla_vera_m7")
	eq(QuestService.state(&"m7_ecos"), &"completada", "m7")
	ok(QuestService.start(&"s6_voces"), "s6 no arranca")
	QuestService.notify(&"interact", &"voz_ahogada", 3)
	QuestService.notify(&"interact", &"charla_ona_voces")
	ok(QuestService.choose(&"s6_voces", &"soltar"), "s6 sin elección")
	eq(QuestService.state(&"s6_voces"), &"completada", "s6")
	ok(QuestService.start(&"s7_alambique"), "s7 no arranca")
	QuestService.notify(&"reach", &"osario_flotante")
	QuestService.notify(&"interact", &"serpentin_osario")
	QuestService.notify(&"kill", &"espectro_pantano", 2)
	QuestService.notify(&"interact", &"reparar_alambique")
	eq(QuestService.state(&"s7_alambique"), &"completada", "s7")


func test_reglas() -> void:
	eq(Fatuo.next_index(0, 3, true, 3.0), 1, "el fuego avanza")
	eq(Fatuo.next_index(0, 3, true, 20.0), 0, "el fuego espera")
	eq(Fatuo.next_index(2, 3, true, 1.0), 2, "el fuego termina")
	ok(Negra.penalty(true, 7.5) < 0.0, "el agua negra frena")
	eq(Negra.penalty(true, 8.6), 0.0, "sobre las tablas no")
	eq(Negra.penalty(false, 7.0), 0.0, "afuera no")
